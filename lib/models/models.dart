import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../utils/date_helper.dart';

// KULLANICI MODELİ
class AppUser {
  int? id;
  String username;
  String password;
  String fullName;
  String? email;
  String? department;
  String role; // 'standart', 'bakim', 'yonetici'
  String? employeeId;
  bool isActive;
  DateTime? lastLogin;
  DateTime createdAt;
  DateTime updatedAt;

  AppUser({
    this.id,
    required this.username,
    required this.password,
    required this.fullName,
    this.email,
    this.department,
    required this.role,
    this.employeeId,
    this.isActive = true,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'fullName': fullName,
      'email': email,
      'department': department,
      'role': role,
      'employeeId': employeeId,
      'isActive': isActive ? 1 : 0,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      fullName: map['fullName'],
      email: map['email'],
      department: map['department'],
      role: map['role'],
      employeeId: map['employeeId'],
      isActive: map['isActive'] == 1,
      lastLogin: map['lastLogin'] != null ? DateTime.parse(map['lastLogin']) : null,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  AppUser copyWith({
    int? id,
    String? username,
    String? password,
    String? fullName,
    String? email,
    String? department,
    String? role,
    String? employeeId,
    bool? isActive,
    DateTime? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      department: department ?? this.department,
      role: role ?? this.role,
      employeeId: employeeId ?? this.employeeId,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// MAKİNE MODELİ
// MAKİNE MODELİ
class Machine {
  String? firestoreId; // Firestore ID'si için yeni alan
  int? id;
  String machineCode;
  String machineName;
  String? machineType;
  String? location;
  DateTime? installationDate;
  String? manufacturer;
  String? model;
  String? serialNumber;
  String status; // 'active', 'maintenance', 'broken', 'inactive'
  DateTime? lastMaintenanceDate;
  DateTime? nextMaintenanceDate;
  String? notes;
  DateTime createdAt;
  DateTime updatedAt;

  Machine({
    this.firestoreId, // Yeni alan eklendi
    this.id,
    required this.machineCode,
    required this.machineName,
    this.machineType,
    this.location,
    this.installationDate,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.status = 'active',
    this.lastMaintenanceDate,
    this.nextMaintenanceDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId, // Firestore ID'si eklendi
      'machineCode': machineCode,
      'machineName': machineName,
      'machineType': machineType,
      'location': location,
      'installationDate': installationDate?.toIso8601String(),
      'manufacturer': manufacturer,
      'model': model,
      'serialNumber': serialNumber,
      'status': status,
      'lastMaintenanceDate': lastMaintenanceDate?.toIso8601String(),
      'nextMaintenanceDate': nextMaintenanceDate?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Machine.fromMap(Map<String, dynamic> map) {
    return Machine(
      firestoreId: map['firestoreId'], // Firestore ID'si eklendi
      id: map['id'],
      machineCode: map['machineCode'] ?? '',
      machineName: map['machineName'] ?? '',
      machineType: map['machineType'],
      location: map['location'],
      installationDate: map['installationDate'] != null
          ? DateHelper.parseDate(map['installationDate'])
          : null,
      manufacturer: map['manufacturer'],
      model: map['model'],
      serialNumber: map['serialNumber'],
      status: map['status'] ?? 'active',
      lastMaintenanceDate: map['lastMaintenanceDate'] != null
          ? DateHelper.parseDate(map['lastMaintenanceDate'])
          : null,
      nextMaintenanceDate: map['nextMaintenanceDate'] != null
          ? DateHelper.parseDate(map['nextMaintenanceDate'])
          : null,
      notes: map['notes'],
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
    );
  }

  String getStatusText() {
    switch (status) {
      case 'active':
        return 'Aktif';
      case 'maintenance':
        return 'Bakımda';
      case 'broken':
        return 'Arızalı';
      case 'inactive':
        return 'Pasif';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getStatusColor() {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'maintenance':
        return Colors.orange;
      case 'broken':
        return Colors.red;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  Machine copyWith({
    String? firestoreId,
    int? id,
    String? machineCode,
    String? machineName,
    String? machineType,
    String? location,
    DateTime? installationDate,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? status,
    DateTime? lastMaintenanceDate,
    DateTime? nextMaintenanceDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Machine(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      machineCode: machineCode ?? this.machineCode,
      machineName: machineName ?? this.machineName,
      machineType: machineType ?? this.machineType,
      location: location ?? this.location,
      installationDate: installationDate ?? this.installationDate,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      status: status ?? this.status,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      nextMaintenanceDate: nextMaintenanceDate ?? this.nextMaintenanceDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// ARIZA TALEBİ MODELİ
class FailureRequest {
  String? firestoreId;
  int? id;
  String requestNumber;
  String machineId;
  String reportedBy;
  String? assignedTo;
  String failureType;
  String description;
  String priority; // 'low', 'normal', 'high', 'critical'
  String status; // 'pending', 'in_progress', 'waiting_parts', 'completed', 'cancelled'
  DateTime reportedAt;
  DateTime? startedAt;
  DateTime? completedAt;
  int? downtime; // dakika cinsinden
  String? resolutionNotes;
  String? sparePartsUsed;
  double? costEstimate;
  String? photos;
  DateTime createdAt;
  DateTime updatedAt;

  // Join sorguları için ek alanlar
  String? machineName;
  String? machineCode;
  String? reportedByName;
  String? assignedToName;

  FailureRequest({
    this.firestoreId,
    this.id,
    required this.requestNumber,
    required this.machineId,
    required this.reportedBy,
    this.assignedTo,
    required this.failureType,
    required this.description,
    this.priority = 'normal',
    this.status = 'pending',
    required this.reportedAt,
    this.startedAt,
    this.completedAt,
    this.downtime,
    this.resolutionNotes,
    this.sparePartsUsed,
    this.costEstimate,
    this.photos,
    required this.createdAt,
    required this.updatedAt,
    this.machineName,
    this.machineCode,
    this.reportedByName,
    this.assignedToName,
  });

  // toMap METODU
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'requestNumber': requestNumber,
      'machineId': machineId,
      'reportedBy': reportedBy,
      'assignedTo': assignedTo,
      'failureType': failureType,
      'description': description,
      'priority': priority,
      'status': status,
      'reportedAt': reportedAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'downtime': downtime,
      'resolutionNotes': resolutionNotes,
      'sparePartsUsed': sparePartsUsed,
      'costEstimate': costEstimate,
      'photos': photos,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // fromMap factory
  factory FailureRequest.fromMap(Map<String, dynamic> map) {
    return FailureRequest(
      firestoreId: map['firestoreId'],
      id: map['id'],
      requestNumber: map['requestNumber'] ?? '',
      machineId: map['machineId']?.toString() ?? '',
      reportedBy: map['reportedBy']?.toString() ?? '',
      assignedTo: map['assignedTo']?.toString(),
      failureType: map['failureType'] ?? '',
      description: map['description'] ?? '',
      priority: map['priority'] ?? 'normal',
      status: map['status'] ?? 'pending',
      reportedAt: map['reportedAt'] != null
          ? DateHelper.parseDate(map['reportedAt'])
          : DateTime.now(),
      startedAt: map['startedAt'] != null
          ? DateHelper.parseDate(map['startedAt'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateHelper.parseDate(map['completedAt'])
          : null,
      downtime: map['downtime'] != null
          ? int.tryParse(map['downtime'].toString())
          : null,
      resolutionNotes: map['resolutionNotes'],
      sparePartsUsed: map['sparePartsUsed'],
      costEstimate: map['costEstimate'] != null
          ? double.tryParse(map['costEstimate'].toString())
          : null,
      photos: map['photos'],
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
      machineName: map['machineName'],
      machineCode: map['machineCode'],
      reportedByName: map['reportedByName'],
      assignedToName: map['assignedToName'],
    );
  }

  // copyWith metodu
  FailureRequest copyWith({
    String? firestoreId,
    int? id,
    String? requestNumber,
    String? machineId,
    String? reportedBy,
    String? assignedTo,
    String? failureType,
    String? description,
    String? priority,
    String? status,
    DateTime? reportedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? downtime,
    String? resolutionNotes,
    String? sparePartsUsed,
    double? costEstimate,
    String? photos,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? machineName,
    String? machineCode,
    String? reportedByName,
    String? assignedToName,
  }) {
    return FailureRequest(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      requestNumber: requestNumber ?? this.requestNumber,
      machineId: machineId ?? this.machineId,
      reportedBy: reportedBy ?? this.reportedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      failureType: failureType ?? this.failureType,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      reportedAt: reportedAt ?? this.reportedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      downtime: downtime ?? this.downtime,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      sparePartsUsed: sparePartsUsed ?? this.sparePartsUsed,
      costEstimate: costEstimate ?? this.costEstimate,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machineName: machineName ?? this.machineName,
      machineCode: machineCode ?? this.machineCode,
      reportedByName: reportedByName ?? this.reportedByName,
      assignedToName: assignedToName ?? this.assignedToName,
    );
  }


  String getPriorityText() {
    switch (priority) {
      case 'critical':
        return 'Kritik';
      case 'high':
        return 'Yüksek';
      case 'normal':
        return 'Normal';
      case 'low':
        return 'Düşük';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getPriorityColor() {
    switch (priority) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'normal':
        return Colors.blue;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getPriorityIcon() {
    switch (priority) {
      case 'critical':
        return Icons.error;
      case 'high':
        return Icons.warning;
      case 'normal':
        return Icons.info;
      case 'low':
        return Icons.arrow_downward;
      default:
        return Icons.help;
    }
  }

  String getStatusText() {
    switch (status) {
      case 'pending':
        return 'Bekliyor';
      case 'in_progress':
        return 'İşlemde';
      case 'waiting_parts':
        return 'Parça Bekliyor';
      case 'completed':
        return 'Tamamlandı';
      case 'cancelled':
        return 'İptal Edildi';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getStatusColor() {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'waiting_parts':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon() {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'in_progress':
        return Icons.build;
      case 'waiting_parts':
        return Icons.inventory;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}

// BAKIM TALEBİ MODELİ
class MaintenanceRequest {
  String? firestoreId;
  int? id;
  String requestNumber;
  String machineId;
  String requestedBy;
  String maintenanceType; // 'preventive', 'corrective', 'predictive'
  String description;
  DateTime? scheduledDate;
  DateTime? completedDate;
  String status; // 'pending', 'approved', 'in_progress', 'completed', 'cancelled'
  String priority; // 'low', 'normal', 'high', 'critical'
  String? assignedTo;
  String? notes;
  DateTime createdAt;
  DateTime updatedAt;

  // Join sorguları için ek alanlar
  String? machineName;
  String? machineCode;
  String? requestedByName;
  String? assignedToName;

  MaintenanceRequest({
    this.firestoreId,
    this.id,
    required this.requestNumber,
    required this.machineId,
    required this.requestedBy,
    required this.maintenanceType,
    required this.description,
    this.scheduledDate,
    this.completedDate,
    this.status = 'pending',
    this.priority = 'normal',
    this.assignedTo,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.machineName,
    this.machineCode,
    this.requestedByName,
    this.assignedToName,
  });

  // toMap METODU
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'requestNumber': requestNumber,
      'machineId': machineId,
      'requestedBy': requestedBy,
      'maintenanceType': maintenanceType,
      'description': description,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'status': status,
      'priority': priority,
      'assignedTo': assignedTo,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // fromMap factory
  factory MaintenanceRequest.fromMap(Map<String, dynamic> map) {
    return MaintenanceRequest(
      firestoreId: map['firestoreId'],
      id: map['id'],
      requestNumber: map['requestNumber'] ?? '',
      machineId: map['machineId']?.toString() ?? '',
      requestedBy: map['requestedBy']?.toString() ?? '',
      maintenanceType: map['maintenanceType'] ?? '',
      description: map['description'] ?? '',
      scheduledDate: map['scheduledDate'] != null
          ? DateHelper.parseDate(map['scheduledDate'])
          : null,
      completedDate: map['completedDate'] != null
          ? DateHelper.parseDate(map['completedDate'])
          : null,
      status: map['status'] ?? 'pending',
      priority: map['priority'] ?? 'normal',
      assignedTo: map['assignedTo']?.toString(),
      notes: map['notes'],
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
      machineName: map['machineName'],
      machineCode: map['machineCode'],
      requestedByName: map['requestedByName'],
      assignedToName: map['assignedToName'],
    );
  }

  // copyWith metodu
  MaintenanceRequest copyWith({
    String? firestoreId,
    int? id,
    String? requestNumber,
    String? machineId,
    String? requestedBy,
    String? maintenanceType,
    String? description,
    DateTime? scheduledDate,
    DateTime? completedDate,
    String? status,
    String? priority,
    String? assignedTo,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? machineName,
    String? machineCode,
    String? requestedByName,
    String? assignedToName,
  }) {
    return MaintenanceRequest(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      requestNumber: requestNumber ?? this.requestNumber,
      machineId: machineId ?? this.machineId,
      requestedBy: requestedBy ?? this.requestedBy,
      maintenanceType: maintenanceType ?? this.maintenanceType,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedDate: completedDate ?? this.completedDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machineName: machineName ?? this.machineName,
      machineCode: machineCode ?? this.machineCode,
      requestedByName: requestedByName ?? this.requestedByName,
      assignedToName: assignedToName ?? this.assignedToName,
    );
  }

  String getMaintenanceTypeText() {
    switch (maintenanceType) {
      case 'preventive':
        return 'Önleyici Bakım';
      case 'corrective':
        return 'Düzeltici Bakım';
      case 'predictive':
        return 'Kestirimci Bakım';
      default:
        return maintenanceType;
    }
  }

  String getPriorityText() {
    switch (priority) {
      case 'critical':
        return 'Kritik';
      case 'high':
        return 'Yüksek';
      case 'normal':
        return 'Normal';
      case 'low':
        return 'Düşük';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getPriorityColor() {
    switch (priority) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'normal':
        return Colors.blue;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (status) {
      case 'pending':
        return 'Bekliyor';
      case 'approved':
        return 'Onaylandı';
      case 'in_progress':
        return 'İşlemde';
      case 'completed':
        return 'Tamamlandı';
      case 'cancelled':
        return 'İptal Edildi';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getStatusColor() {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
// EL ALETİ MODELİ
// EL ALETİ MODELİ
class Tool {
  String? firestoreId;
  int? id;
  String toolCode;
  String toolName;
  String? category;
  String? brand;
  String? model;
  String? serialNumber;
  DateTime? purchaseDate;
  double? purchasePrice;
  String currentCondition; // 'new', 'good', 'fair', 'poor', 'broken'
  String? location;
  DateTime? lastInventoryDate;
  String? notes;
  String createdBy;
  DateTime createdAt;
  DateTime updatedAt;

  Tool({
    this.firestoreId,
    this.id,
    required this.toolCode,
    required this.toolName,
    this.category,
    this.brand,
    this.model,
    this.serialNumber,
    this.purchaseDate,
    this.purchasePrice,
    this.currentCondition = 'good',
    this.location,
    this.lastInventoryDate,
    this.notes,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  // toMap METODU EKLENDİ
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'toolCode': toolCode,
      'toolName': toolName,
      'category': category,
      'brand': brand,
      'model': model,
      'serialNumber': serialNumber,
      'purchaseDate': purchaseDate?.toIso8601String(),
      'purchasePrice': purchasePrice,
      'currentCondition': currentCondition,
      'location': location,
      'lastInventoryDate': lastInventoryDate?.toIso8601String(),
      'notes': notes,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // fromMap factory
  factory Tool.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Tool(
      firestoreId: docId ?? map['firestoreId'],
      id: map['id'],
      toolCode: map['toolCode'] ?? '',
      toolName: map['toolName'] ?? '',
      category: map['category'],
      brand: map['brand'],
      model: map['model'],
      serialNumber: map['serialNumber'],
      purchaseDate: map['purchaseDate'] != null
          ? DateHelper.parseDate(map['purchaseDate'])
          : null,
      purchasePrice: map['purchasePrice'] != null
          ? double.tryParse(map['purchasePrice'].toString())
          : null,
      currentCondition: map['currentCondition'] ?? 'good',
      location: map['location'],
      lastInventoryDate: map['lastInventoryDate'] != null
          ? DateHelper.parseDate(map['lastInventoryDate'])
          : null,
      notes: map['notes'],
      createdBy: map['createdBy']?.toString() ?? '',
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
    );
  }

  // copyWith metodu
  Tool copyWith({
    String? firestoreId,
    int? id,
    String? toolCode,
    String? toolName,
    String? category,
    String? brand,
    String? model,
    String? serialNumber,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? currentCondition,
    String? location,
    DateTime? lastInventoryDate,
    String? notes,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Tool(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      toolCode: toolCode ?? this.toolCode,
      toolName: toolName ?? this.toolName,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      currentCondition: currentCondition ?? this.currentCondition,
      location: location ?? this.location,
      lastInventoryDate: lastInventoryDate ?? this.lastInventoryDate,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Yardımcı metodlar
  String getConditionText() {
    switch (currentCondition) {
      case 'new':
        return 'Yeni';
      case 'good':
        return 'İyi';
      case 'fair':
        return 'Orta';
      case 'poor':
        return 'Kötü';
      case 'broken':
        return 'Bozuk';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getConditionColor() {
    switch (currentCondition) {
      case 'new':
        return Colors.green;
      case 'good':
        return Colors.blue;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.deepOrange;
      case 'broken':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
// ZİMMET KAYDI MODELİ
class ToolAssignment {
  String? firestoreId; // Firestore ID'si için yeni alan
  int? id;
  String toolId;
  String assignedTo;
  String assignedBy;
  DateTime assignmentDate;
  DateTime? expectedReturnDate;
  DateTime? actualReturnDate;
  String? assignmentNotes;
  String? returnNotes;
  String status; // 'active', 'returned', 'overdue', 'lost'
  String? conditionAtAssignment;
  String? conditionAtReturn;
  String createdBy;
  DateTime createdAt;
  DateTime updatedAt;

  // Join sorguları için ek alanlar
  String? toolName;
  String? toolCode;
  String? assignedToName;
  String? assignedByName;

  ToolAssignment({
    this.firestoreId, // Yeni alan
    this.id,
    required this.toolId,
    required this.assignedTo,
    required this.assignedBy,
    required this.assignmentDate,
    this.expectedReturnDate,
    this.actualReturnDate,
    this.assignmentNotes,
    this.returnNotes,
    this.status = 'active',
    this.conditionAtAssignment,
    this.conditionAtReturn,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.toolName,
    this.toolCode,
    this.assignedToName,
    this.assignedByName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'toolId': toolId,
      'assignedTo': assignedTo,
      'assignedBy': assignedBy,
      'assignmentDate': assignmentDate.toIso8601String(),
      'expectedReturnDate': expectedReturnDate?.toIso8601String(),
      'actualReturnDate': actualReturnDate?.toIso8601String(),
      'assignmentNotes': assignmentNotes,
      'returnNotes': returnNotes,
      'status': status,
      'conditionAtAssignment': conditionAtAssignment,
      'conditionAtReturn': conditionAtReturn,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ToolAssignment.fromMap(Map<String, dynamic> map) {
    return ToolAssignment(
      firestoreId: map['firestoreId'],
      id: map['id'],
      toolId: map['toolId']?.toString() ?? '',
      assignedTo: map['assignedTo']?.toString() ?? '',
      assignedBy: map['assignedBy']?.toString() ?? '',
      assignmentDate: map['assignmentDate'] != null
          ? DateHelper.parseDate(map['assignmentDate'])
          : DateTime.now(),
      expectedReturnDate: map['expectedReturnDate'] != null
          ? DateHelper.parseDate(map['expectedReturnDate'])
          : null,
      actualReturnDate: map['actualReturnDate'] != null
          ? DateHelper.parseDate(map['actualReturnDate'])
          : null,
      assignmentNotes: map['assignmentNotes'],
      returnNotes: map['returnNotes'],
      status: map['status'] ?? 'active',
      conditionAtAssignment: map['conditionAtAssignment'],
      conditionAtReturn: map['conditionAtReturn'],
      createdBy: map['createdBy']?.toString() ?? '',
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
      toolName: map['toolName'],
      toolCode: map['toolCode'],
      assignedToName: map['assignedToName'],
      assignedByName: map['assignedByName'],
    );
  }

  // copyWith metodu
  ToolAssignment copyWith({
    String? firestoreId,
    int? id,
    String? toolId,
    String? assignedTo,
    String? assignedBy,
    DateTime? assignmentDate,
    DateTime? expectedReturnDate,
    DateTime? actualReturnDate,
    String? assignmentNotes,
    String? returnNotes,
    String? status,
    String? conditionAtAssignment,
    String? conditionAtReturn,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? toolName,
    String? toolCode,
    String? assignedToName,
    String? assignedByName,
  }) {
    return ToolAssignment(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedBy: assignedBy ?? this.assignedBy,
      assignmentDate: assignmentDate ?? this.assignmentDate,
      expectedReturnDate: expectedReturnDate ?? this.expectedReturnDate,
      actualReturnDate: actualReturnDate ?? this.actualReturnDate,
      assignmentNotes: assignmentNotes ?? this.assignmentNotes,
      returnNotes: returnNotes ?? this.returnNotes,
      status: status ?? this.status,
      conditionAtAssignment: conditionAtAssignment ?? this.conditionAtAssignment,
      conditionAtReturn: conditionAtReturn ?? this.conditionAtReturn,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      toolName: toolName ?? this.toolName,
      toolCode: toolCode ?? this.toolCode,
      assignedToName: assignedToName ?? this.assignedToName,
      assignedByName: assignedByName ?? this.assignedByName,
    );
  }

  String getStatusText() {
    switch (status) {
      case 'active':
        return 'Aktif';
      case 'returned':
        return 'İade Edildi';
      case 'overdue':
        return 'Gecikmiş';
      case 'lost':
        return 'Kayıp';
      default:
        return 'Bilinmiyor';
    }
  }

  Color getStatusColor() {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'returned':
        return Colors.blue;
      case 'overdue':
        return Colors.orange;
      case 'lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
// SENSÖR MODELİ
class Sensor {
  String? firestoreId; // Firestore ID'si için yeni alan EKLENDİ
  int? id;
  String sensorId;
  String sensorName;
  String sensorType;
  String? machineId;
  String? location;
  String? unit;
  double? minRange;
  double? maxRange;
  double? warningThreshold;
  double? criticalThreshold;
  String? ipAddress;
  int? port;
  bool isActive;
  DateTime? lastDataReceived;
  String? notes;
  String createdBy;
  DateTime createdAt;
  DateTime updatedAt;

  // Join sorguları için ek alanlar
  String? machineName;
  double? lastValue;
  DateTime? lastTimestamp;

  Sensor({
    this.firestoreId, // Yeni alan EKLENDİ
    this.id,
    required this.sensorId,
    required this.sensorName,
    required this.sensorType,
    this.machineId,
    this.location,
    this.unit,
    this.minRange,
    this.maxRange,
    this.warningThreshold,
    this.criticalThreshold,
    this.ipAddress,
    this.port,
    this.isActive = true,
    this.lastDataReceived,
    this.notes,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.machineName,
    this.lastValue,
    this.lastTimestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId, // Firestore ID'si EKLENDİ
      'sensorId': sensorId,
      'sensorName': sensorName,
      'sensorType': sensorType,
      'machineId': machineId,
      'location': location,
      'unit': unit,
      'minRange': minRange,
      'maxRange': maxRange,
      'warningThreshold': warningThreshold,
      'criticalThreshold': criticalThreshold,
      'ipAddress': ipAddress,
      'port': port,
      'isActive': isActive ? 1 : 0,
      'lastDataReceived': lastDataReceived?.toIso8601String(),
      'notes': notes,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Sensor.fromMap(Map<String, dynamic> map) {
    return Sensor(
      firestoreId: map['firestoreId'], // Firestore ID'si EKLENDİ
      id: map['id'],
      sensorId: map['sensorId'] ?? '',
      sensorName: map['sensorName'] ?? '',
      sensorType: map['sensorType'] ?? '',
      machineId: map['machineId']?.toString(),
      location: map['location'],
      unit: map['unit'],
      minRange: _parseDouble(map['minRange']),
      maxRange: _parseDouble(map['maxRange']),
      warningThreshold: _parseDouble(map['warningThreshold']),
      criticalThreshold: _parseDouble(map['criticalThreshold']),
      ipAddress: map['ipAddress'],
      port: map['port'] != null ? int.tryParse(map['port'].toString()) : null,
      isActive: map['isActive'] == 1,
      lastDataReceived: map['lastDataReceived'] != null
          ? DateHelper.parseDate(map['lastDataReceived'])
          : null,
      notes: map['notes'],
      createdBy: map['createdBy']?.toString() ?? '',
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateHelper.parseDate(map['updatedAt'])
          : DateTime.now(),
      machineName: map['machineName'],
      lastValue: _parseDouble(map['lastValue']),
      lastTimestamp: map['lastTimestamp'] != null
          ? DateHelper.parseDate(map['lastTimestamp'])
          : null,
    );
  }

  // Yardımcı metod - double parse et
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // copyWith metodu (eğer yoksa ekleyin)
  Sensor copyWith({
    String? firestoreId,
    int? id,
    String? sensorId,
    String? sensorName,
    String? sensorType,
    String? machineId,
    String? location,
    String? unit,
    double? minRange,
    double? maxRange,
    double? warningThreshold,
    double? criticalThreshold,
    String? ipAddress,
    int? port,
    bool? isActive,
    DateTime? lastDataReceived,
    String? notes,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? machineName,
    double? lastValue,
    DateTime? lastTimestamp,
  }) {
    return Sensor(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      sensorId: sensorId ?? this.sensorId,
      sensorName: sensorName ?? this.sensorName,
      sensorType: sensorType ?? this.sensorType,
      machineId: machineId ?? this.machineId,
      location: location ?? this.location,
      unit: unit ?? this.unit,
      minRange: minRange ?? this.minRange,
      maxRange: maxRange ?? this.maxRange,
      warningThreshold: warningThreshold ?? this.warningThreshold,
      criticalThreshold: criticalThreshold ?? this.criticalThreshold,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      isActive: isActive ?? this.isActive,
      lastDataReceived: lastDataReceived ?? this.lastDataReceived,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machineName: machineName ?? this.machineName,
      lastValue: lastValue ?? this.lastValue,
      lastTimestamp: lastTimestamp ?? this.lastTimestamp,
    );
  }

  String getSensorTypeText() {
    switch (sensorType) {
      case 'temperature':
        return 'Sıcaklık';
      case 'pressure':
        return 'Basınç';
      case 'vibration':
        return 'Titreşim';
      case 'humidity':
        return 'Nem';
      case 'current':
        return 'Akım';
      case 'voltage':
        return 'Gerilim';
      default:
        return sensorType;
    }
  }

  String getValueStatus() {
    if (lastValue == null) return 'Veri Yok';
    if (criticalThreshold != null && lastValue! >= criticalThreshold!) {
      return 'Kritik';
    }
    if (warningThreshold != null && lastValue! >= warningThreshold!) {
      return 'Uyarı';
    }
    return 'Normal';
  }

  Color getValueColor() {
    if (lastValue == null) return Colors.grey;
    if (criticalThreshold != null && lastValue! >= criticalThreshold!) {
      return Colors.red;
    }
    if (warningThreshold != null && lastValue! >= warningThreshold!) {
      return Colors.orange;
    }
    return Colors.green;
  }
}

// SENSÖR VERİSİ MODELİ
class SensorData {
  int? id;
  int sensorId;
  double value;
  String? unit;
  DateTime timestamp;
  bool isAlert;
  String? alertMessage;

  SensorData({
    this.id,
    required this.sensorId,
    required this.value,
    this.unit,
    required this.timestamp,
    this.isAlert = false,
    this.alertMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sensorId': sensorId,
      'value': value,
      'unit': unit,
      'timestamp': timestamp.toIso8601String(),
      'isAlert': isAlert ? 1 : 0,
      'alertMessage': alertMessage,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      id: map['id'],
      sensorId: map['sensorId'] ?? 0,
      value: map['value'] ?? 0.0,
      unit: map['unit'],
      timestamp: map['timestamp'] != null
          ? _parseDate(map['timestamp'])
          : DateTime.now(),
      isAlert: map['isAlert'] == 1,
      alertMessage: map['alertMessage'],
    );
  }
  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();

    if (date is DateTime) {
      return date;
    } else if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return DateTime.parse(date);
    } else {
      return DateTime.now();
    }
  }
}

// BİLDİRİM MODELİ
// BİLDİRİM MODELİ
class AppNotification {
  String? firestoreId; // Firestore ID'si için alan
  int? id;
  String userId;
  String title;
  String message;
  String type; // 'info', 'warning', 'error', 'success'
  int? referenceId;
  String? referenceType;
  bool isRead;
  String priority; // 'low', 'normal', 'high', 'critical'
  DateTime createdAt;

  AppNotification({
    this.firestoreId, // Firestore ID'si eklendi
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.referenceId,
    this.referenceType,
    this.isRead = false,
    this.priority = 'normal',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'referenceId': referenceId,
      'referenceType': referenceType,
      'isRead': isRead ? 1 : 0,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      firestoreId: map['firestoreId'],
      id: map['id'],
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'info',
      referenceId: map['referenceId'],
      referenceType: map['referenceType'],
      isRead: map['isRead'] == 1,
      priority: map['priority'] ?? 'normal',
      createdAt: map['createdAt'] != null
          ? DateHelper.parseDate(map['createdAt'])
          : DateTime.now(),
    );
  }

  Color getTypeColor() {
    switch (type) {
      case 'info':
        return Colors.blue;
      case 'warning':
        return Colors.orange;
      case 'error':
        return Colors.red;
      case 'success':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getTypeIcon() {
    switch (type) {
      case 'info':
        return Icons.info;
      case 'warning':
        return Icons.warning;
      case 'error':
        return Icons.error;
      case 'success':
        return Icons.check_circle;
      default:
        return Icons.notifications;
    }
  }

  // copyWith metodu
  AppNotification copyWith({
    String? firestoreId,
    int? id,
    String? userId,
    String? title,
    String? message,
    String? type,
    int? referenceId,
    String? referenceType,
    bool? isRead,
    String? priority,
    DateTime? createdAt,
  }) {
    return AppNotification(
      firestoreId: firestoreId ?? this.firestoreId,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      referenceType: referenceType ?? this.referenceType,
      isRead: isRead ?? this.isRead,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// AKTİVİTE LOG MODELİ
class ActivityLog {
  int? id;
  int userId;
  String action;
  String? details;
  String? ipAddress;
  DateTime timestamp;

  // Join sorguları için ek alanlar
  String? userName;

  ActivityLog({
    this.id,
    required this.userId,
    required this.action,
    this.details,
    this.ipAddress,
    required this.timestamp,
    this.userName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'action': action,
      'details': details,
      'ipAddress': ipAddress,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'],
      userId: map['userId'] ?? 0,
      action: map['action'] ?? '',
      details: map['details'],
      ipAddress: map['ipAddress'],
      timestamp: map['timestamp'] != null
          ? _parseDate(map['timestamp'])
          : DateTime.now(),
      userName: map['userName'],
    );
  }
  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();

    if (date is DateTime) {
      return date;
    } else if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return DateTime.parse(date);
    } else {
      return DateTime.now();
    }
  }
}