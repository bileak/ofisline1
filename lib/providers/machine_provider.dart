import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../utils/date_helper.dart';

class MachineProvider extends ChangeNotifier {
  List<Machine> _machines = [];
  List<FailureRequest> _failureRequests = [];
  List<MaintenanceRequest> _maintenanceRequests = [];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Machine> get machines => _machines;
  List<FailureRequest> get failureRequests => _failureRequests;
  List<MaintenanceRequest> get maintenanceRequests => _maintenanceRequests;

  // MAKİNE İŞLEMLERİ
  Future<void> loadMachines() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('Kullanıcı girişi yapılmamış');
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

      if (kDebugMode) print('Makineler yükleniyor - Şirket ID: $companyId');

      QuerySnapshot snapshot = await _firestore
          .collection('machines')
          .where('companyId', isEqualTo: companyId)
          .orderBy('machineName')
          .get();

      if (kDebugMode) print('Firestore\'dan ${snapshot.docs.length} makine alındı');

      _machines = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['installationDate'] != null && data['installationDate'] is Timestamp) {
          data['installationDate'] = (data['installationDate'] as Timestamp).toDate();
        }
        if (data['lastMaintenanceDate'] != null && data['lastMaintenanceDate'] is Timestamp) {
          data['lastMaintenanceDate'] = (data['lastMaintenanceDate'] as Timestamp).toDate();
        }
        if (data['nextMaintenanceDate'] != null && data['nextMaintenanceDate'] is Timestamp) {
          data['nextMaintenanceDate'] = (data['nextMaintenanceDate'] as Timestamp).toDate();
        }
        if (data['createdAt'] != null && data['createdAt'] is Timestamp) {
          data['createdAt'] = (data['createdAt'] as Timestamp).toDate();
        }
        if (data['updatedAt'] != null && data['updatedAt'] is Timestamp) {
          data['updatedAt'] = (data['updatedAt'] as Timestamp).toDate();
        }

        return Machine.fromMap(data);
      }).toList();

      if (kDebugMode) print('${_machines.length} makine yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Makineler yüklenirken hata: $e');
    }
  }

  Future<bool> addMachine(Machine machine) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('HATA: Kullanıcı girişi yapılmamış');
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

      if (kDebugMode) print('Makine ekleniyor - Şirket ID: $companyId');

      Map<String, dynamic> machineData = machine.toMap();
      machineData.remove('id');
      machineData.remove('firestoreId');
      machineData['companyId'] = companyId;
      machineData['createdBy'] = userId;
      machineData['createdAt'] = FieldValue.serverTimestamp();
      machineData['updatedAt'] = FieldValue.serverTimestamp();

      if (machine.installationDate != null) {
        machineData['installationDate'] = Timestamp.fromDate(machine.installationDate!);
      }
      if (machine.lastMaintenanceDate != null) {
        machineData['lastMaintenanceDate'] = Timestamp.fromDate(machine.lastMaintenanceDate!);
      }
      if (machine.nextMaintenanceDate != null) {
        machineData['nextMaintenanceDate'] = Timestamp.fromDate(machine.nextMaintenanceDate!);
      }

      if (kDebugMode) print('Firestore\'a gönderilecek veri: $machineData');

      DocumentReference docRef = await _firestore.collection('machines').add(machineData);
      if (kDebugMode) print('Makine eklendi - Firestore ID: ${docRef.id}');

      await loadMachines();
      return true;
    } catch (e) {
      if (kDebugMode) print('Makine eklenirken hata: $e');
      return false;
    }
  }

  Future<bool> updateMachine(Machine machine) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (machine.firestoreId == null) {
        if (kDebugMode) print('Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('Makine güncelleniyor... ID: ${machine.firestoreId}');

      Map<String, dynamic> machineData = machine.toMap();
      machineData.remove('id');
      machineData.remove('firestoreId');
      machineData['updatedAt'] = FieldValue.serverTimestamp();

      if (machine.installationDate != null) {
        machineData['installationDate'] = Timestamp.fromDate(machine.installationDate!);
      }
      if (machine.lastMaintenanceDate != null) {
        machineData['lastMaintenanceDate'] = Timestamp.fromDate(machine.lastMaintenanceDate!);
      }
      if (machine.nextMaintenanceDate != null) {
        machineData['nextMaintenanceDate'] = Timestamp.fromDate(machine.nextMaintenanceDate!);
      }

      await _firestore.collection('machines').doc(machine.firestoreId!).update(machineData);

      if (kDebugMode) print('Makine güncellendi');
      await loadMachines();
      return true;
    } catch (e) {
      if (kDebugMode) print('Makine güncellenirken hata: $e');
      return false;
    }
  }

  Future<bool> deleteMachine(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (kDebugMode) print('Makine siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('machines').doc(firestoreId).delete();

      if (kDebugMode) print('Makine silindi');
      await loadMachines();
      return true;
    } catch (e) {
      if (kDebugMode) print('Makine silinirken hata: $e');
      return false;
    }
  }

  Machine? getMachineById(String id) {
    try {
      return _machines.firstWhere((machine) => machine.id.toString() == id);
    } catch (e) {
      return null;
    }
  }

  // ARIZA TALEPLERİ İŞLEMLERİ
  Future<void> loadFailureRequests() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return;

      if (kDebugMode) print('Arıza talepleri yükleniyor - Şirket ID: $companyId');

      QuerySnapshot snapshot = await _firestore
          .collection('failure_requests')
          .where('companyId', isEqualTo: companyId)
          .orderBy('reportedAt', descending: true)
          .get();

      if (kDebugMode) print('${snapshot.docs.length} arıza talebi alındı');

      _failureRequests = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['machineId'] != null) {
          data['machineId'] = data['machineId'].toString();
        }
        if (data['reportedBy'] != null) {
          data['reportedBy'] = data['reportedBy'].toString();
        }
        if (data['assignedTo'] != null) {
          data['assignedTo'] = data['assignedTo'].toString();
        }

        if (data['reportedAt'] != null) {
          data['reportedAt'] = DateHelper.parseDate(data['reportedAt']);
        }
        if (data['startedAt'] != null) {
          data['startedAt'] = DateHelper.parseDate(data['startedAt']);
        }
        if (data['completedAt'] != null) {
          data['completedAt'] = DateHelper.parseDate(data['completedAt']);
        }
        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }
        if (data['updatedAt'] != null) {
          data['updatedAt'] = DateHelper.parseDate(data['updatedAt']);
        }

        data['machineName'] = _getMachineName(data['machineId']);

        return FailureRequest.fromMap(data);
      }).toList();

      if (kDebugMode) print('${_failureRequests.length} arıza talebi yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Arıza talepleri yüklenirken hata: $e');
    }
  }

  Future<bool> addFailureRequest(FailureRequest request) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('Kullanıcı girişi yapılmamış');
        return false;
      }

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return false;

      request.requestNumber = 'FR${DateTime.now().millisecondsSinceEpoch}';

      Map<String, dynamic> requestData = request.toMap();
      requestData.remove('id');
      requestData.remove('firestoreId');
      requestData.remove('machineName');
      requestData.remove('machineCode');
      requestData.remove('reportedByName');
      requestData.remove('assignedToName');

      requestData['companyId'] = companyId;
      requestData['reportedBy'] = userId;
      requestData['createdAt'] = FieldValue.serverTimestamp();
      requestData['updatedAt'] = FieldValue.serverTimestamp();
      requestData['reportedAt'] = Timestamp.fromDate(request.reportedAt);

      if (request.startedAt != null) {
        requestData['startedAt'] = Timestamp.fromDate(request.startedAt!);
      }
      if (request.completedAt != null) {
        requestData['completedAt'] = Timestamp.fromDate(request.completedAt!);
      }

      DocumentReference docRef = await _firestore.collection('failure_requests').add(requestData);
      if (kDebugMode) print('Arıza talebi eklendi - Firestore ID: ${docRef.id}');

      await loadFailureRequests();
      return true;
    } catch (e) {
      if (kDebugMode) print('Arıza talebi eklenirken hata: $e');
      return false;
    }
  }

  Future<bool> updateFailureRequest(FailureRequest request) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (request.firestoreId == null) {
        if (kDebugMode) print('Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('Arıza talebi güncelleniyor... ID: ${request.firestoreId}');

      Map<String, dynamic> requestData = request.toMap();
      requestData.remove('id');
      requestData.remove('firestoreId');
      requestData.remove('machineName');
      requestData.remove('machineCode');
      requestData.remove('reportedByName');
      requestData.remove('assignedToName');
      requestData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('failure_requests').doc(request.firestoreId!).update(requestData);

      if (kDebugMode) print('Arıza talebi güncellendi');
      await loadFailureRequests();
      return true;
    } catch (e) {
      if (kDebugMode) print('Arıza talebi güncellenirken hata: $e');
      return false;
    }
  }

  Future<bool> deleteFailureRequest(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (kDebugMode) print('Arıza talebi siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('failure_requests').doc(firestoreId).delete();

      if (kDebugMode) print('Arıza talebi silindi');
      await loadFailureRequests();
      return true;
    } catch (e) {
      if (kDebugMode) print('Arıza talebi silinirken hata: $e');
      return false;
    }
  }

  // BAKIM TALEPLERİ İŞLEMLERİ
  Future<void> loadMaintenanceRequests() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return;

      if (kDebugMode) print('Bakım talepleri yükleniyor - Şirket ID: $companyId');

      QuerySnapshot snapshot = await _firestore
          .collection('maintenance_requests')
          .where('companyId', isEqualTo: companyId)
          .orderBy('scheduledDate', descending: true)
          .get();

      if (kDebugMode) print('${snapshot.docs.length} bakım talebi alındı');

      _maintenanceRequests = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['machineId'] != null) {
          data['machineId'] = data['machineId'].toString();
        }
        if (data['requestedBy'] != null) {
          data['requestedBy'] = data['requestedBy'].toString();
        }
        if (data['assignedTo'] != null) {
          data['assignedTo'] = data['assignedTo'].toString();
        }

        if (data['scheduledDate'] != null) {
          data['scheduledDate'] = DateHelper.parseDate(data['scheduledDate']);
        }
        if (data['completedDate'] != null) {
          data['completedDate'] = DateHelper.parseDate(data['completedDate']);
        }
        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }
        if (data['updatedAt'] != null) {
          data['updatedAt'] = DateHelper.parseDate(data['updatedAt']);
        }

        data['machineName'] = _getMachineName(data['machineId']);

        return MaintenanceRequest.fromMap(data);
      }).toList();

      if (kDebugMode) print('${_maintenanceRequests.length} bakım talebi yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Bakım talepleri yüklenirken hata: $e');
    }
  }

  Future<bool> addMaintenanceRequest(MaintenanceRequest request) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('Kullanıcı girişi yapılmamış');
        return false;
      }

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return false;

      request.requestNumber = 'BMT${DateTime.now().millisecondsSinceEpoch}';

      Map<String, dynamic> requestData = request.toMap();
      requestData.remove('id');
      requestData.remove('firestoreId');
      requestData.remove('machineName');
      requestData.remove('machineCode');
      requestData.remove('requestedByName');
      requestData.remove('assignedToName');

      requestData['companyId'] = companyId;
      requestData['requestedBy'] = userId;
      requestData['createdAt'] = FieldValue.serverTimestamp();
      requestData['updatedAt'] = FieldValue.serverTimestamp();

      if (request.scheduledDate != null) {
        requestData['scheduledDate'] = Timestamp.fromDate(request.scheduledDate!);
      }

      DocumentReference docRef = await _firestore.collection('maintenance_requests').add(requestData);
      if (kDebugMode) print('Bakım talebi eklendi - Firestore ID: ${docRef.id}');

      await loadMaintenanceRequests();
      return true;
    } catch (e) {
      if (kDebugMode) print('Bakım talebi eklenirken hata: $e');
      return false;
    }
  }

  Future<bool> updateMaintenanceRequest(MaintenanceRequest request) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (request.firestoreId == null) {
        if (kDebugMode) print('❌ Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('📝 Bakım talebi güncelleniyor... ID: ${request.firestoreId}');

      Map<String, dynamic> requestData = request.toMap();
      requestData.remove('id');
      requestData.remove('firestoreId');
      requestData.remove('machineName');
      requestData.remove('machineCode');
      requestData.remove('requestedByName');
      requestData.remove('assignedToName');
      requestData['updatedAt'] = FieldValue.serverTimestamp();

      if (request.scheduledDate != null) {
        requestData['scheduledDate'] = Timestamp.fromDate(request.scheduledDate!);
      }
      if (request.completedDate != null) {
        requestData['completedDate'] = Timestamp.fromDate(request.completedDate!);
      }

      await _firestore.collection('maintenance_requests').doc(request.firestoreId!).update(requestData);

      if (kDebugMode) print('✅ Bakım talebi güncellendi');
      await loadMaintenanceRequests();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Bakım talebi güncellenirken hata: $e');
        print('Hata tipi: ${e.runtimeType}');
      }
      return false;
    }
  }

  Future<bool> deleteMaintenanceRequest(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (kDebugMode) print('Bakım talebi siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('maintenance_requests').doc(firestoreId).delete();

      if (kDebugMode) print('Bakım talebi silindi');
      await loadMaintenanceRequests();
      return true;
    } catch (e) {
      if (kDebugMode) print('Bakım talebi silinirken hata: $e');
      return false;
    }
  }

  // YARDIMCI METODLAR
  String _getMachineName(String? machineId) {
    if (machineId == null) return 'Bilinmiyor';
    try {
      final machine = _machines.firstWhere(
            (m) => m.id.toString() == machineId || m.machineCode == machineId,
        orElse: () => Machine(
          machineCode: '',
          machineName: 'Bilinmiyor',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      return machine.machineName;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  // İSTATİSTİKLER
  int getActiveFailureCount() {
    return _failureRequests.where((r) => r.status == 'pending' || r.status == 'in_progress').length;
  }

  int getCriticalFailureCount() {
    return _failureRequests.where((r) => r.priority == 'critical' && r.status != 'completed').length;
  }

  int getTotalMachineCount() {
    return _machines.length;
  }

  int getActiveMachineCount() {
    return _machines.where((m) => m.status == 'active').length;
  }

  int getMaintenanceMachineCount() {
    return _machines.where((m) => m.status == 'maintenance').length;
  }

  int getBrokenMachineCount() {
    return _machines.where((m) => m.status == 'broken').length;
  }

  List<FailureRequest> getFailureRequestsByMachine(String machineId) {
    return _failureRequests.where((r) => r.machineId.toString() == machineId).toList();
  }

  List<MaintenanceRequest> getMaintenanceRequestsByMachine(String machineId) {
    return _maintenanceRequests.where((r) => r.machineId.toString() == machineId).toList();
  }
}