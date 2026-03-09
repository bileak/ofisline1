import 'package:flutter/material.dart';

class MachineDocument {
  String? firestoreId;
  String machineId;
  String fileName;
  String fileType; // 'image', 'video', 'pdf', 'doc', etc.
  String fileUrl; // Sunucudaki dosya yolu
  String? thumbnailUrl; // Video/image için küçük resim (nullable)
  String title;
  String? description;
  double fileSize; // Byte cinsinden
  String uploadedBy;
  DateTime uploadedAt;
  bool isPublic; // Herkese açık mı?

  MachineDocument({
    this.firestoreId,
    required this.machineId,
    required this.fileName,
    required this.fileType,
    required this.fileUrl,
    this.thumbnailUrl, // nullable
    required this.title,
    this.description,
    required this.fileSize,
    required this.uploadedBy,
    required this.uploadedAt,
    this.isPublic = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'machineId': machineId,
      'fileName': fileName,
      'fileType': fileType,
      'fileUrl': fileUrl,
      'thumbnailUrl': thumbnailUrl, // nullable olduğu için sorun yok
      'title': title,
      'description': description,
      'fileSize': fileSize,
      'uploadedBy': uploadedBy,
      'uploadedAt': uploadedAt.toIso8601String(),
      'isPublic': isPublic,
    };
  }

  factory MachineDocument.fromMap(Map<String, dynamic> map) {
    return MachineDocument(
      firestoreId: map['firestoreId'],
      machineId: map['machineId'] ?? '',
      fileName: map['fileName'] ?? '',
      fileType: map['fileType'] ?? '',
      fileUrl: map['fileUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'], // nullable
      title: map['title'] ?? '',
      description: map['description'],
      fileSize: (map['fileSize'] is int)
          ? (map['fileSize'] as int).toDouble()
          : (map['fileSize'] as double?) ?? 0,
      uploadedBy: map['uploadedBy'] ?? '',
      uploadedAt: map['uploadedAt'] != null
          ? DateTime.parse(map['uploadedAt'])
          : DateTime.now(),
      isPublic: map['isPublic'] ?? false,
    );
  }

  String getFileSizeText() {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  IconData getFileIcon() {
    switch (fileType) {
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.video_library;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color getFileColor() {
    switch (fileType) {
      case 'image':
        return Colors.green;
      case 'video':
        return Colors.red;
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}