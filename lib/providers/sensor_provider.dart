import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../utils/date_helper.dart';

class SensorProvider extends ChangeNotifier {
  List<Sensor> _sensors = [];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Sensor> get sensors => _sensors;

  // SENSÖRLERİ YÜKLE (şirket ID'sine göre)
  Future<void> loadSensors() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return;
      }

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        if (kDebugMode) print('Kullanıcı bilgisi bulunamadı');
        return;
      }

      String? companyId = userDoc.data()?['companyId'];

      // Eğer companyId yoksa, yeni oluştur ve kullanıcıya ekle
      if (companyId == null) {
        companyId = 'company_${DateTime.now().millisecondsSinceEpoch}';
        if (kDebugMode) print('Yeni şirket ID oluşturuldu: $companyId');

        await _firestore.collection('users').doc(userId).update({
          'companyId': companyId,
        });
        if (kDebugMode) print('Kullanıcıya companyId eklendi');
      }

      if (kDebugMode) print('📥 Sensörler yükleniyor - Şirket ID: $companyId');

      // Şirket ID'sine göre filtrele
      QuerySnapshot snapshot = await _firestore
          .collection('sensors')
          .where('companyId', isEqualTo: companyId)
          .get();

      if (kDebugMode) print('📊 Firestore\'dan ${snapshot.docs.length} sensör alındı');

      _sensors = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['lastDataReceived'] != null) {
          data['lastDataReceived'] = DateHelper.parseDate(data['lastDataReceived']);
        }
        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }
        if (data['updatedAt'] != null) {
          data['updatedAt'] = DateHelper.parseDate(data['updatedAt']);
        }
        if (data['lastTimestamp'] != null) {
          data['lastTimestamp'] = DateHelper.parseDate(data['lastTimestamp']);
        }

        return Sensor.fromMap(data);
      }).toList();

      _sensors.sort((a, b) => a.sensorName.compareTo(b.sensorName));

      if (kDebugMode) print('✅ ${_sensors.length} sensör yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Sensörler yüklenirken hata: $e');
    }
  }

  // SENSÖR EKLE
  Future<bool> addSensor(Sensor sensor) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        if (kDebugMode) print('Kullanıcı bilgisi bulunamadı');
        return false;
      }

      String? companyId = userDoc.data()?['companyId'];

      // Eğer companyId yoksa, yeni oluştur ve kullanıcıya ekle
      if (companyId == null) {
        companyId = 'company_${DateTime.now().millisecondsSinceEpoch}';
        if (kDebugMode) print('Yeni şirket ID oluşturuldu: $companyId');

        await _firestore.collection('users').doc(userId).update({
          'companyId': companyId,
        });
        if (kDebugMode) print('Kullanıcıya companyId eklendi');
      }

      if (kDebugMode) print('📤 Sensör ekleniyor - Şirket ID: $companyId');

      Map<String, dynamic> sensorData = sensor.toMap();
      sensorData.remove('id');
      sensorData.remove('firestoreId');
      sensorData['companyId'] = companyId; // Şirket ID'sini ekle
      sensorData['createdBy'] = userId;
      sensorData['createdAt'] = FieldValue.serverTimestamp();
      sensorData['updatedAt'] = FieldValue.serverTimestamp();

      DocumentReference docRef = await _firestore.collection('sensors').add(sensorData);

      if (kDebugMode) print('✅ Sensör eklendi - Firestore ID: ${docRef.id}');

      await loadSensors();
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Sensör eklenirken hata: $e');
      return false;
    }
  }

  // SENSÖR GÜNCELLE
  Future<bool> updateSensor(Sensor sensor) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (sensor.firestoreId == null) {
        if (kDebugMode) print('❌ Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('📝 Sensör güncelleniyor... ID: ${sensor.firestoreId}');

      Map<String, dynamic> sensorData = sensor.toMap();
      sensorData.remove('id');
      sensorData.remove('firestoreId');
      sensorData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('sensors').doc(sensor.firestoreId!).update(sensorData);

      if (kDebugMode) print('✅ Sensör güncellendi');
      await loadSensors();
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Sensör güncellenirken hata: $e');
      return false;
    }
  }

  // SENSÖR SİL
  Future<bool> deleteSensor(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      if (kDebugMode) print('🗑️ Sensör siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('sensors').doc(firestoreId).delete();

      if (kDebugMode) print('✅ Sensör silindi');
      await loadSensors();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sensör silinirken hata: $e');
      }
      return false;
    }
  }

  // SENSÖR GEÇMİŞİ GETİR
  Future<List<SensorData>> getSensorHistory(String sensorId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return [];

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return [];

      if (kDebugMode) print('📊 Sensör geçmişi yükleniyor - Sensor ID: $sensorId');

      QuerySnapshot snapshot = await _firestore
          .collection('sensor_data')
          .where('companyId', isEqualTo: companyId)
          .where('sensorId', isEqualTo: sensorId)
          .orderBy('timestamp', descending: true)
          .limit(100)
          .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;

        if (data['timestamp'] != null) {
          data['timestamp'] = DateHelper.parseDate(data['timestamp']);
        }

        return SensorData.fromMap(data);
      }).toList();
    } catch (e) {
      if (kDebugMode) print('❌ Sensör geçmişi yüklenirken hata: $e');
      return [];
    }
  }

  // SENSÖR VERİSİ EKLE
  Future<void> addSensorData(String sensorId, double value, String unit) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return;

      await _firestore.collection('sensor_data').add({
        'sensorId': sensorId,
        'value': value,
        'unit': unit,
        'timestamp': FieldValue.serverTimestamp(),
        'isAlert': 0,
        'companyId': companyId,
      });

      // Sensörün son veri zamanını güncelle
      QuerySnapshot snapshot = await _firestore
          .collection('sensors')
          .where('companyId', isEqualTo: companyId)
          .where('sensorId', isEqualTo: sensorId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.update({
          'lastDataReceived': FieldValue.serverTimestamp(),
          'lastValue': value,
          'lastTimestamp': FieldValue.serverTimestamp(),
        });
      }

      await loadSensors();
    } catch (e) {
      if (kDebugMode) print('❌ Sensör verisi eklenirken hata: $e');
    }
  }

  // İSTATİSTİKLER
  int getActiveSensorCount() {
    return _sensors.where((s) => s.isActive).length;
  }

  int getAlertCount() {
    return _sensors.where((s) =>
    s.lastValue != null &&
        s.criticalThreshold != null &&
        s.lastValue! >= s.criticalThreshold!
    ).length;
  }

  List<Sensor> getSensorsByMachine(String machineId) {
    return _sensors.where((sensor) => sensor.machineId.toString() == machineId).toList();
  }
}