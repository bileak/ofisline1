import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/machine_document.dart';

class MachineDocumentProvider extends ChangeNotifier {
  List<MachineDocument> _documents = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sunucu ayarları - KENDİ SUNUCUNUZUN ADRESİNİ YAZIN
  static const String _serverUrl = 'http://192.168.1.100:3000'; // Örnek: Yerel ağ IP'si
  // static const String _serverUrl = 'https://api.fabrika.com'; // Gerçek sunucu

  List<MachineDocument> get documents => _documents;

  // Belirli bir makinenin dökümanlarını getir
  List<MachineDocument> getDocumentsByMachine(String machineId) {
    return _documents.where((doc) => doc.machineId == machineId).toList();
  }

  // Tüm dökümanları yükle (Firestore'dan metadata'ları al)
  Future<void> loadDocuments() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final snapshot = await _firestore
          .collection('machine_documents')
          .orderBy('uploadedAt', descending: true)
          .get();

      _documents = snapshot.docs.map((doc) {
        final data = doc.data();
        data['firestoreId'] = doc.id;

        // fileSize değerini double'a çevir
        if (data['fileSize'] is int) {
          data['fileSize'] = (data['fileSize'] as int).toDouble();
        }

        return MachineDocument.fromMap(data);
      }).toList();

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Dökümanlar yüklenirken hata: $e');
    }
  }

  // Belirli bir makinenin dökümanlarını yükle
  Future<void> loadDocumentsForMachine(String machineId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final snapshot = await _firestore
          .collection('machine_documents')
          .where('machineId', isEqualTo: machineId)
          .orderBy('uploadedAt', descending: true)
          .get();

      _documents = snapshot.docs.map((doc) {
        final data = doc.data();
        data['firestoreId'] = doc.id;

        // fileSize değerini double'a çevir
        if (data['fileSize'] is int) {
          data['fileSize'] = (data['fileSize'] as int).toDouble();
        }

        return MachineDocument.fromMap(data);
      }).toList();

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Makine dökümanları yüklenirken hata: $e');
    }
  }

  // Dosya yükle
  Future<bool> uploadDocument({
    required File file,
    required String machineId,
    required String title,
    String? description,
    required String fileType,
    bool isPublic = false,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      // 1. Dosyayı kendi sunucunuza yükle
      final uploadResult = await _uploadFileToServer(file, machineId);

      if (uploadResult == null) {
        throw Exception('Dosya sunucuya yüklenemedi');
      }

      // fileUrl ve thumbnailUrl
      final fileUrl = uploadResult['fileUrl']!; // Bu değer her zaman olmalı
      final thumbnailUrl = uploadResult['thumbnailUrl']; // nullable

      // 2. Firestore'a metadata kaydet
      final document = MachineDocument(
        machineId: machineId,
        fileName: file.path.split('/').last,
        fileType: fileType,
        fileUrl: fileUrl,
        thumbnailUrl: thumbnailUrl,
        title: title,
        description: description,
        fileSize: await file.length().then((size) => size.toDouble()),
        uploadedBy: userId,
        uploadedAt: DateTime.now(),
        isPublic: isPublic,
      );

      await _firestore.collection('machine_documents').add(document.toMap());

      await loadDocumentsForMachine(machineId);
      return true;
    } catch (e) {
      if (kDebugMode) print('Dosya yüklenirken hata: $e');
      return false;
    }
  }

  // Dosyayı kendi sunucunuza yükle (multipart/form-data)
  Future<Map<String, String?>?> _uploadFileToServer(File file, String machineId) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_serverUrl/upload'),
      );

      request.fields['machineId'] = machineId;
      request.fields['uploadedBy'] = _auth.currentUser?.uid ?? '';

      request.files.add(
        await http.MultipartFile.fromPath('file', file.path),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await http.Response.fromStream(response);
        var jsonData = jsonDecode(responseData.body);

        // Null kontrolü yap
        return {
          'fileUrl': jsonData['fileUrl']?.toString() ?? '', // String döndür
          'thumbnailUrl': jsonData['thumbnailUrl']?.toString(), // String? döndür
        };
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Sunucuya yükleme hatası: $e');
      return null;
    }
  }

  // Dosya indir
  Future<File?> downloadDocument(MachineDocument document) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/${document.fileName}';
      final file = File(filePath);

      if (await file.exists()) return file;

      // Sunucudan dosyayı indir
      final response = await http.get(Uri.parse(document.fileUrl));

      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Dosya indirilirken hata: $e');
      return null;
    }
  }

  // Döküman sil
  Future<bool> deleteDocument(String firestoreId, String fileUrl) async {
    try {
      // 1. Sunucudan dosyayı sil
      final response = await http.delete(
        Uri.parse('$_serverUrl/delete'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fileUrl': fileUrl}),
      );

      if (response.statusCode != 200) {
        throw Exception('Sunucudan silme başarısız');
      }

      // 2. Firestore'dan metadata'yı sil
      await _firestore.collection('machine_documents').doc(firestoreId).delete();

      await loadDocuments();
      return true;
    } catch (e) {
      if (kDebugMode) print('Döküman silinirken hata: $e');
      return false;
    }
  }

  // Döküman görüntüleme sayısını artır (opsiyonel)
  Future<void> incrementViewCount(String firestoreId) async {
    try {
      await _firestore
          .collection('machine_documents')
          .doc(firestoreId)
          .update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      if (kDebugMode) print('Görüntüleme sayısı artırılamadı: $e');
    }
  }
}