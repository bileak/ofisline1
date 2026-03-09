import 'package:flutter/material.dart';
import '../utils/date_helper.dart'; // Yol düzeltildi

class Machine {
  String? firestoreId;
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
    this.firestoreId,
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
      'firestoreId': firestoreId,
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
      firestoreId: map['firestoreId'],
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