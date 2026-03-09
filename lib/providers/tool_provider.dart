import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../utils/date_helper.dart';

class ToolProvider extends ChangeNotifier {
  List<Tool> _tools = [];
  List<ToolAssignment> _assignments = [];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Tool> get tools => _tools;
  List<ToolAssignment> get assignments => _assignments;

  // ALET İŞLEMLERİ
  Future<void> loadTools() async {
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

      if (companyId == null) {
        companyId = 'company_${DateTime.now().millisecondsSinceEpoch}';
        await _firestore.collection('users').doc(userId).update({
          'companyId': companyId,
        });
      }

      if (kDebugMode) print('📥 Aletler yükleniyor - Şirket ID: $companyId');

      QuerySnapshot snapshot = await _firestore
          .collection('tools')
          .where('companyId', isEqualTo: companyId)
          .get();

      if (kDebugMode) print('📊 Firestore\'dan ${snapshot.docs.length} alet alındı');

      _tools = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['purchaseDate'] != null) {
          data['purchaseDate'] = DateHelper.parseDate(data['purchaseDate']);
        }
        if (data['lastInventoryDate'] != null) {
          data['lastInventoryDate'] = DateHelper.parseDate(data['lastInventoryDate']);
        }
        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }
        if (data['updatedAt'] != null) {
          data['updatedAt'] = DateHelper.parseDate(data['updatedAt']);
        }

        return Tool.fromMap(data, docId: doc.id);
      }).toList();

      _tools.sort((a, b) => a.toolName.compareTo(b.toolName));

      if (kDebugMode) print('✅ ${_tools.length} alet yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Aletler yüklenirken hata: $e');
    }
  }

  // ALET EKLEME METODU - BU EKLENDİ
  Future<bool> addTool(Tool tool) async {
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

      if (companyId == null) {
        companyId = 'company_${DateTime.now().millisecondsSinceEpoch}';
        await _firestore.collection('users').doc(userId).update({
          'companyId': companyId,
        });
      }

      if (kDebugMode) print('📤 Alet ekleniyor: ${tool.toolName}');

      Map<String, dynamic> toolData = tool.toMap();
      toolData.remove('id');
      toolData.remove('firestoreId');
      toolData['companyId'] = companyId;
      toolData['createdBy'] = userId;
      toolData['createdAt'] = FieldValue.serverTimestamp();
      toolData['updatedAt'] = FieldValue.serverTimestamp();

      if (tool.purchaseDate != null) {
        toolData['purchaseDate'] = Timestamp.fromDate(tool.purchaseDate!);
      }
      if (tool.lastInventoryDate != null) {
        toolData['lastInventoryDate'] = Timestamp.fromDate(tool.lastInventoryDate!);
      }

      DocumentReference docRef = await _firestore.collection('tools').add(toolData);

      if (kDebugMode) print('✅ Alet eklendi - Firestore ID: ${docRef.id}');

      await loadTools();
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Alet eklenirken hata: $e');
      return false;
    }
  }

  // ALET GÜNCELLEME METODU
  Future<bool> updateTool(Tool tool) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      if (tool.firestoreId == null) {
        if (kDebugMode) print('❌ Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('📝 Alet güncelleniyor... ID: ${tool.firestoreId}');

      Map<String, dynamic> toolData = tool.toMap();
      toolData.remove('id');
      toolData.remove('firestoreId');
      toolData['updatedAt'] = FieldValue.serverTimestamp();

      if (tool.purchaseDate != null) {
        toolData['purchaseDate'] = Timestamp.fromDate(tool.purchaseDate!);
      }
      if (tool.lastInventoryDate != null) {
        toolData['lastInventoryDate'] = Timestamp.fromDate(tool.lastInventoryDate!);
      }

      await _firestore.collection('tools').doc(tool.firestoreId!).update(toolData);

      if (kDebugMode) print('✅ Alet güncellendi');
      await loadTools();
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Alet güncellenirken hata: $e');
      return false;
    }
  }

  // ALET SİLME METODU
  Future<bool> deleteTool(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      if (kDebugMode) print('🗑️ Alet siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('tools').doc(firestoreId).delete();

      if (kDebugMode) print('✅ Alet silindi');
      await loadTools();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Alet silinirken hata: $e');
      }
      return false;
    }
  }

  // ALET KODU İLE ALET BULMA
  Tool? getToolByCode(String toolCode) {
    try {
      return _tools.firstWhere((tool) => tool.toolCode == toolCode);
    } catch (e) {
      return null;
    }
  }

  // ZİMMET İŞLEMLERİ
  Future<void> loadAssignments() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return;

      if (kDebugMode) print('📥 Zimmetler yükleniyor - Şirket ID: $companyId');

      QuerySnapshot snapshot = await _firestore
          .collection('tool_assignments')
          .where('companyId', isEqualTo: companyId)
          .orderBy('assignmentDate', descending: true)
          .get();

      if (kDebugMode) print('📊 ${snapshot.docs.length} zimmet alındı');

      _assignments = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['assignmentDate'] != null) {
          data['assignmentDate'] = DateHelper.parseDate(data['assignmentDate']);
        }
        if (data['expectedReturnDate'] != null) {
          data['expectedReturnDate'] = DateHelper.parseDate(data['expectedReturnDate']);
        }
        if (data['actualReturnDate'] != null) {
          data['actualReturnDate'] = DateHelper.parseDate(data['actualReturnDate']);
        }
        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }
        if (data['updatedAt'] != null) {
          data['updatedAt'] = DateHelper.parseDate(data['updatedAt']);
        }

        data['toolName'] = _getToolName(data['toolId']);

        return ToolAssignment.fromMap(data);
      }).toList();

      if (kDebugMode) print('✅ ${_assignments.length} zimmet yüklendi');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Zimmetler yüklenirken hata: $e');
    }
  }

  // ZİMMET EKLEME METODU
  Future<bool> addAssignment(ToolAssignment assignment) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      // Kullanıcının şirket ID'sini al
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      String? companyId = userDoc.data()?['companyId'];
      if (companyId == null) return false;

      if (kDebugMode) {
        print('📤 Zimmet ekleniyor...');
        print('Alet ID: ${assignment.toolId}');
        print('Atanan kişi ID: ${assignment.assignedTo}');
      }

      Map<String, dynamic> assignmentData = {
        'toolId': assignment.toolId,
        'assignedTo': assignment.assignedTo,
        'assignedBy': assignment.assignedBy,
        'assignmentDate': Timestamp.fromDate(assignment.assignmentDate),
        'status': assignment.status,
        'conditionAtAssignment': assignment.conditionAtAssignment,
        'assignmentNotes': assignment.assignmentNotes,
        'companyId': companyId,
        'createdBy': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (assignment.expectedReturnDate != null) {
        assignmentData['expectedReturnDate'] = Timestamp.fromDate(assignment.expectedReturnDate!);
      }

      DocumentReference docRef = await _firestore.collection('tool_assignments').add(assignmentData);

      if (kDebugMode) print('✅ Zimmet eklendi - Firestore ID: ${docRef.id}');

      await loadAssignments();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Zimmet eklenirken hata: $e');
      }
      return false;
    }
  }

  // ZİMMET GÜNCELLEME METODU
  Future<bool> updateAssignment(ToolAssignment assignment) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      if (assignment.firestoreId == null) {
        if (kDebugMode) print('❌ Firestore ID bulunamadı');
        return false;
      }

      if (kDebugMode) print('📝 Zimmet güncelleniyor... ID: ${assignment.firestoreId}');

      Map<String, dynamic> assignmentData = {
        'toolId': assignment.toolId,
        'assignedTo': assignment.assignedTo,
        'assignedBy': assignment.assignedBy,
        'assignmentDate': Timestamp.fromDate(assignment.assignmentDate),
        'status': assignment.status,
        'conditionAtAssignment': assignment.conditionAtAssignment,
        'assignmentNotes': assignment.assignmentNotes,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (assignment.expectedReturnDate != null) {
        assignmentData['expectedReturnDate'] = Timestamp.fromDate(assignment.expectedReturnDate!);
      }
      if (assignment.actualReturnDate != null) {
        assignmentData['actualReturnDate'] = Timestamp.fromDate(assignment.actualReturnDate!);
      }
      if (assignment.returnNotes != null) {
        assignmentData['returnNotes'] = assignment.returnNotes;
      }
      if (assignment.conditionAtReturn != null) {
        assignmentData['conditionAtReturn'] = assignment.conditionAtReturn;
      }

      await _firestore.collection('tool_assignments').doc(assignment.firestoreId!).update(assignmentData);

      if (kDebugMode) print('✅ Zimmet güncellendi');
      await loadAssignments();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Zimmet güncellenirken hata: $e');
      }
      return false;
    }
  }

  // ZİMMET SİLME METODU
  Future<bool> deleteAssignment(String firestoreId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return false;
      }

      if (kDebugMode) print('🗑️ Zimmet siliniyor... Firestore ID: $firestoreId');

      await _firestore.collection('tool_assignments').doc(firestoreId).delete();

      if (kDebugMode) print('✅ Zimmet silindi');
      await loadAssignments();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Zimmet silinirken hata: $e');
      }
      return false;
    }
  }

  // ALET İSİM BULMA YARDIMCISI
  String _getToolName(String? toolId) {
    if (toolId == null) return 'Bilinmiyor';
    try {
      return _tools.firstWhere((t) => t.id.toString() == toolId).toolName;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  // AKTİF ZİMMETLER
  List<ToolAssignment> getActiveAssignments() {
    return _assignments.where((a) => a.status == 'active').toList();
  }

  // KULLANICIYA GÖRE ZİMMETLER
  List<ToolAssignment> getAssignmentsByUser(String userId) {
    return _assignments.where((a) => a.assignedTo == userId).toList();
  }

  // ALET UYGUN MU?
  bool isToolAvailable(String toolId) {
    return !_assignments.any((a) => a.toolId == toolId && a.status == 'active');
  }
}