import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import '../../utils/snackbar_helper.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _isLoading = false; // Bu satır eklendi
  List<Map<String, dynamic>> _backups = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final storage = FirebaseStorage.instance;

      // backups referansını al
      final backupsRef = storage.ref().child('backups');

      // Listeleme işlemi
      final ListResult result = await backupsRef.listAll();

      if (kDebugMode) {
        print('📂 Firebase Storage: ${result.items.length} yedek bulundu');
        for (var item in result.items) {
          print('   - ${item.name}');
        }
      }

      if (!mounted) return;

      // Yedekleri listeye çevir
      final List<Map<String, dynamic>> yedekler = [];

      for (var item in result.items) {
        // Metadata'yı al (oluşturulma tarihi için)
        try {
          final metadata = await item.getMetadata();
          yedekler.add({
            'name': item.name,
            'path': item.fullPath,
            'ref': item,
            'created': metadata.timeCreated,
            'size': metadata.size,
          });
        } catch (e) {
          // Metadata alınamazsa sadece temel bilgilerle ekle
          yedekler.add({
            'name': item.name,
            'path': item.fullPath,
            'ref': item,
            'created': null,
            'size': null,
          });
        }
      }

      // Yedekleri ada göre sırala (en yeni en üstte)
      yedekler.sort((a, b) => b['name'].compareTo(a['name']));

      setState(() {
        _backups = yedekler;
        _isLoading = false;
      });

    } catch (e) {
      if (kDebugMode) {
        print('❌ Yedekler yüklenirken hata: $e');
      }

      if (mounted) {
        setState(() {
          _errorMessage = 'Yedekler yüklenemedi: $e';
          _isLoading = false;
          _backups = []; // Hata durumunda boş liste
        });
      }
    }
  }

  // Yedek dosyasından tarih bilgisini çıkar
  String _formatDate(dynamic date) {
    if (date == null) return 'Tarih bilinmiyor';

    try {
      if (date is DateTime) {
        return '${date.day}.${date.month}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      // Tarih formatlanamazsa dosya adından çıkarmayı dene
    }

    // Dosya adından tarih çıkarma (backup_1741190400000.json)
    final regex = RegExp(r'backup_(\d+)\.json');
    final match = regex.firstMatch(_getFileName(date));

    if (match != null) {
      final timestamp = int.tryParse(match.group(1) ?? '0') ?? 0;
      if (timestamp > 0) {
        final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        return '${dateTime.day}.${dateTime.month}.${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
    }

    return 'Tarih bilinmiyor';
  }

  String _getFileName(dynamic item) {
    if (item is String) return item;
    if (item is Map && item.containsKey('name')) return item['name'];
    return '';
  }

  String _formatFileSize(int? bytes) {
    if (bytes == null) return 'Boyut bilinmiyor';

    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // Firestore verilerini JSON uyumlu hale getir
  Map<String, dynamic> _convertFirestoreData(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final convertedData = <String, dynamic>{};

    data.forEach((key, value) {
      if (value is Timestamp) {
        convertedData[key] = value.toDate().toIso8601String();
      } else if (value is DocumentReference) {
        convertedData[key] = value.path;
      } else if (value is GeoPoint) {
        convertedData[key] = {
          'latitude': value.latitude,
          'longitude': value.longitude,
        };
      } else if (value is List) {
        convertedData[key] = value.map((item) {
          if (item is Timestamp) {
            return item.toDate().toIso8601String();
          } else if (item is DocumentReference) {
            return item.path;
          } else if (item is GeoPoint) {
            return {
              'latitude': item.latitude,
              'longitude': item.longitude,
            };
          }
          return item;
        }).toList();
      } else if (value is Map) {
        final convertedMap = <String, dynamic>{};
        value.forEach((mapKey, mapValue) {
          if (mapValue is Timestamp) {
            convertedMap[mapKey] = mapValue.toDate().toIso8601String();
          } else if (mapValue is DocumentReference) {
            convertedMap[mapKey] = mapValue.path;
          } else if (mapValue is GeoPoint) {
            convertedMap[mapKey] = {
              'latitude': mapValue.latitude,
              'longitude': mapValue.longitude,
            };
          } else {
            convertedMap[mapKey] = mapValue;
          }
        });
        convertedData[key] = convertedMap;
      } else {
        convertedData[key] = value;
      }
    });

    return convertedData;
  }

  // JSON'dan Firestore verilerini geri yükle
  Map<String, dynamic> _restoreFirestoreData(Map<String, dynamic> data) {
    final restoredData = <String, dynamic>{};

    data.forEach((key, value) {
      if (value is String && _isIsoDate(value)) {
        restoredData[key] = Timestamp.fromDate(DateTime.parse(value));
      } else if (value is Map && value.containsKey('latitude') && value.containsKey('longitude')) {
        restoredData[key] = GeoPoint(value['latitude'], value['longitude']);
      } else if (value is List) {
        restoredData[key] = value.map((item) {
          if (item is String && _isIsoDate(item)) {
            return Timestamp.fromDate(DateTime.parse(item));
          } else if (item is Map && item.containsKey('latitude') && item.containsKey('longitude')) {
            return GeoPoint(item['latitude'], item['longitude']);
          }
          return item;
        }).toList();
      } else if (value is Map) {
        final restoredMap = <String, dynamic>{};
        value.forEach((mapKey, mapValue) {
          if (mapValue is String && _isIsoDate(mapValue)) {
            restoredMap[mapKey] = Timestamp.fromDate(DateTime.parse(mapValue));
          } else if (mapValue is Map && mapValue.containsKey('latitude') && mapValue.containsKey('longitude')) {
            restoredMap[mapKey] = GeoPoint(mapValue['latitude'], mapValue['longitude']);
          } else {
            restoredMap[mapKey] = mapValue;
          }
        });
        restoredData[key] = restoredMap;
      } else {
        restoredData[key] = value;
      }
    });

    return restoredData;
  }

  bool _isIsoDate(String str) {
    return RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}.\d{3}Z$').hasMatch(str);
  }

  Future<void> _createBackup() async {
    if (!mounted) return;
    setState(() => _isBackingUp = true);

    try {
      final backup = <String, dynamic>{};
      final collections = [
        'users',
        'machines',
        'failure_requests',
        'maintenance_requests',
        'tools',
        'tool_assignments',
        'sensors',
        'sensor_data',
        'notifications',
        'activity_logs',
      ];

      for (var collection in collections) {
        final snapshot = await FirebaseFirestore.instance.collection(collection).get();
        backup[collection] = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'data': _convertFirestoreData(doc),
          };
        }).toList();
      }

      final tempDir = await getTemporaryDirectory();
      final fileName = 'backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final backupFile = File('${tempDir.path}/$fileName');
      await backupFile.writeAsString(jsonEncode(backup));

      final storage = FirebaseStorage.instance;
      final storagePath = 'backups/$fileName';
      await storage.ref(storagePath).putFile(backupFile);

      await backupFile.delete();

      if (!mounted) return;

      SnackbarHelper.showSuccess(context, 'Yedekleme başarıyla tamamlandı');
      _loadBackups(); // Listeyi yenile
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'Yedekleme hatası: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isBackingUp = false);
      }
    }
  }

  Future<void> _restoreBackup(String fileName, Reference ref) async {
    if (!mounted) return;
    setState(() => _isRestoring = true);

    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$fileName');
      await ref.writeToFile(tempFile);

      final jsonString = await tempFile.readAsString();
      final backup = jsonDecode(jsonString);

      if (!mounted) {
        await tempFile.delete();
        return;
      }

      final confirm = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: const Text('Veritabanını Geri Yükle'),
          content: const Text(
            'Bu işlem mevcut tüm verilerinizi silip yedekteki verilerle değiştirecektir. Devam etmek istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Geri Yükle'),
            ),
          ],
        ),
      );

      if (confirm != true) {
        await tempFile.delete();
        if (!mounted) return;
        setState(() => _isRestoring = false);
        return;
      }

      final firestore = FirebaseFirestore.instance;

      for (var collection in backup.keys) {
        // Mevcut verileri temizle
        final existing = await firestore.collection(collection).get();
        for (var doc in existing.docs) {
          await doc.reference.delete();
        }

        // Yedekteki verileri geri yükle
        for (var item in backup[collection]) {
          final restoredData = _restoreFirestoreData(item['data']);
          await firestore.collection(collection).doc(item['id']).set(restoredData);
        }
      }

      await tempFile.delete();

      if (!mounted) return;

      SnackbarHelper.showSuccess(context, 'Veritabanı başarıyla geri yüklendi');
      _loadBackups();
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'Geri yükleme hatası: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yedekleme ve Geri Yükleme'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBackups,
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: _isBackingUp || _isRestoring || _isLoading // _isLoading eklendi
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
                _isLoading
                    ? 'Yedekler yükleniyor...'
                    : (_isBackingUp ? 'Yedekleniyor...' : 'Geri yükleniyor...')
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Yedekleme Kartı
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.backup, size: 48, color: Colors.blue),
                    const SizedBox(height: 8),
                    const Text(
                      'Veritabanı Yedekleme',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tüm verilerinizin yedeğini alın',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _createBackup,
                      icon: const Icon(Icons.backup),
                      label: const Text('Yedek Al'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Yedek Listesi Kartı
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mevcut Yedekler',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_backups.length} yedek',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Hata mesajı varsa göster
                    if (_errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: Colors.red.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Yedek listesi
                    if (_backups.isEmpty && _errorMessage == null)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 32),
                            Icon(
                              Icons.backup_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Henüz yedek bulunmuyor',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Yedek Al butonuna tıklayarak ilk yedeğinizi oluşturun',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      )
                    else if (_backups.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _backups.length,
                        itemBuilder: (context, index) {
                          final backup = _backups[index];
                          final dateStr = _formatDate(backup['created']);
                          final sizeStr = _formatFileSize(backup['size']);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: Colors.grey.shade50,
                            elevation: 1,
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.backup,
                                  color: Colors.green,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'Yedek ${_backups.length - index}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          dateStr,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.sd_storage,
                                        size: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        sizeStr,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert),
                                onSelected: (value) async {
                                  if (value == 'restore') {
                                    await _restoreBackup(backup['name'], backup['ref']);
                                  } else if (value == 'download') {
                                    SnackbarHelper.showInfo(
                                        context,
                                        'İndirme işlemi başlatıldı: ${backup['name']}'
                                    );
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'restore',
                                    child: Row(
                                      children: [
                                        Icon(Icons.restore, color: Colors.blue),
                                        SizedBox(width: 8),
                                        Text('Geri Yükle'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'download',
                                    child: Row(
                                      children: [
                                        Icon(Icons.download, color: Colors.green),
                                        SizedBox(width: 8),
                                        Text('İndir'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Uyarı Kartı
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Geri yükleme işlemi mevcut tüm verilerinizi siler ve yedekteki verilerle değiştirir.',
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}