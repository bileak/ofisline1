import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class ExcelHelper {
  // Arıza Raporu
  static Future<String> generateFailureReport(
      List<FailureRequest> requests,
      List<Machine> machines,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Arıza Raporu'];

    // Başlık satırı
    sheet.appendRow([
      'Talep No',
      'Makine',
      'Arıza Tipi',
      'Öncelik',
      'Durum',
      'Tarih',
      'Açıklama',
    ]);

    // Filtrele ve verileri ekle
    final filteredRequests = requests.where((r) =>
    r.reportedAt.isAfter(startDate) &&
        r.reportedAt.isBefore(endDate.add(const Duration(days: 1)))).toList();

    for (var r in filteredRequests) {
      sheet.appendRow([
        r.requestNumber,
        r.machineName ?? 'Bilinmiyor',
        r.failureType,
        r.getPriorityText(),
        r.getStatusText(),
        DateFormat('dd.MM.yyyy').format(r.reportedAt),
        r.description,
      ]);
    }

    // Özet satırı
    sheet.appendRow([]);
    sheet.appendRow([
      'Toplam Kayit:',
      filteredRequests.length.toString(),
    ]);

    // Sütun genişliklerini ayarla - GÜNCELLENDİ
    sheet.setColumnWidth(0, 20); // Talep No
    sheet.setColumnWidth(1, 25); // Makine
    sheet.setColumnWidth(2, 15); // Arıza Tipi
    sheet.setColumnWidth(3, 10); // Öncelik
    sheet.setColumnWidth(4, 15); // Durum
    sheet.setColumnWidth(5, 15); // Tarih
    sheet.setColumnWidth(6, 40); // Açıklama

    return await _saveExcel('ariza_raporu_${DateTime.now().millisecondsSinceEpoch}.xlsx', excel);
  }

  // Bakım Raporu
  static Future<String> generateMaintenanceReport(
      List<MaintenanceRequest> requests,
      List<Machine> machines,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Bakım Raporu'];

    sheet.appendRow([
      'Talep No',
      'Makine',
      'Bakım Tipi',
      'Öncelik',
      'Durum',
      'Planlanan Tarih',
      'Açıklama',
    ]);

    final filteredRequests = requests.where((r) =>
    (r.scheduledDate != null &&
        r.scheduledDate!.isAfter(startDate) &&
        r.scheduledDate!.isBefore(endDate.add(const Duration(days: 1))))).toList();

    for (var r in filteredRequests) {
      sheet.appendRow([
        r.requestNumber,
        r.machineName ?? 'Bilinmiyor',
        r.getMaintenanceTypeText(),
        r.getPriorityText(),
        r.getStatusText(),
        r.scheduledDate != null ? DateFormat('dd.MM.yyyy').format(r.scheduledDate!) : '',
        r.description,
      ]);
    }

    sheet.appendRow([]);
    sheet.appendRow([
      'Toplam Kayıt:',
      filteredRequests.length.toString(),
    ]);

    // Sütun genişliklerini ayarla - GÜNCELLENDİ
    sheet.setColumnWidth(0, 20); // Talep No
    sheet.setColumnWidth(1, 25); // Makine
    sheet.setColumnWidth(2, 15); // Bakım Tipi
    sheet.setColumnWidth(3, 10); // Öncelik
    sheet.setColumnWidth(4, 15); // Durum
    sheet.setColumnWidth(5, 15); // Planlanan Tarih
    sheet.setColumnWidth(6, 40); // Açıklama

    return await _saveExcel('bakim_raporu_${DateTime.now().millisecondsSinceEpoch}.xlsx', excel);
  }

  // Makine Raporu
  static Future<String> generateMachineReport(
      List<Machine> machines,
      List<FailureRequest> failures,
      List<MaintenanceRequest> maintenances,
      ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Makine Raporu'];

    sheet.appendRow([
      'Makine Kodu',
      'Makine Adı',
      'Tip',
      'Konum',
      'Durum',
      'Son Bakım',
      'Arıza Sayısı',
      'Bakım Sayısı',
    ]);

    for (var m in machines) {
      sheet.appendRow([
        m.machineCode,
        m.machineName,
        m.machineType ?? '',
        m.location ?? '',
        m.getStatusText(),
        m.lastMaintenanceDate != null ? DateFormat('dd.MM.yyyy').format(m.lastMaintenanceDate!) : '',
        failures.where((f) => f.machineId == m.id.toString()).length.toString(),
        maintenances.where((mnt) => mnt.machineId == m.id.toString()).length.toString(),
      ]);
    }

    sheet.appendRow([]);
    sheet.appendRow([
      'Toplam Makine:',
      machines.length.toString(),
    ]);

    // Sütun genişliklerini ayarla - GÜNCELLENDİ
    sheet.setColumnWidth(0, 15); // Makine Kodu
    sheet.setColumnWidth(1, 25); // Makine Adı
    sheet.setColumnWidth(2, 15); // Tip
    sheet.setColumnWidth(3, 20); // Konum
    sheet.setColumnWidth(4, 10); // Durum
    sheet.setColumnWidth(5, 15); // Son Bakım
    sheet.setColumnWidth(6, 12); // Arıza Sayısı
    sheet.setColumnWidth(7, 12); // Bakım Sayısı

    return await _saveExcel('makine_raporu_${DateTime.now().millisecondsSinceEpoch}.xlsx', excel);
  }

  // Zimmet Raporu
  static Future<String> generateToolAssignmentReport(
      List<ToolAssignment> assignments,
      List<Tool> tools,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Zimmet Raporu'];

    sheet.appendRow([
      'Alet Kodu',
      'Alet Adı',
      'Zimmetlenen Kişi',
      'Veriliş Tarihi',
      'Beklenen Teslim',
      'Durum',
      'Notlar',
    ]);

    final filteredAssignments = assignments.where((a) =>
    a.assignmentDate.isAfter(startDate) &&
        a.assignmentDate.isBefore(endDate.add(const Duration(days: 1)))).toList();

    for (var a in filteredAssignments) {
      // Alet bilgilerini bul
      final tool = tools.firstWhere(
            (t) => t.id.toString() == a.toolId,
        orElse: () => Tool(
          toolCode: '',
          toolName: 'Bilinmiyor',
          createdBy: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      sheet.appendRow([
        tool.toolCode,
        tool.toolName,
        a.assignedToName ?? 'Bilinmiyor',
        DateFormat('dd.MM.yyyy').format(a.assignmentDate),
        a.expectedReturnDate != null ? DateFormat('dd.MM.yyyy').format(a.expectedReturnDate!) : '',
        a.getStatusText(),
        a.assignmentNotes ?? '',
      ]);
    }

    sheet.appendRow([]);
    sheet.appendRow([
      'Toplam Zimmet:',
      filteredAssignments.length.toString(),
    ]);

    // Sütun genişliklerini ayarla - GÜNCELLENDİ
    sheet.setColumnWidth(0, 15); // Alet Kodu
    sheet.setColumnWidth(1, 25); // Alet Adı
    sheet.setColumnWidth(2, 25); // Zimmetlenen Kişi
    sheet.setColumnWidth(3, 15); // Veriliş Tarihi
    sheet.setColumnWidth(4, 15); // Beklenen Teslim
    sheet.setColumnWidth(5, 12); // Durum
    sheet.setColumnWidth(6, 30); // Notlar

    return await _saveExcel('zimmet_raporu_${DateTime.now().millisecondsSinceEpoch}.xlsx', excel);
  }

  // Sensör Raporu
  static Future<String> generateSensorReport(
      List<Sensor> sensors,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sensör Raporu'];

    sheet.appendRow([
      'Sensör ID',
      'Sensör Adı',
      'Tip',
      'Makine',
      'Durum',
      'Son Değer',
      'Min',
      'Max',
      'Uyarı Eşiği',
      'Kritik Eşik',
    ]);

    for (var s in sensors) {
      sheet.appendRow([
        s.sensorId,
        s.sensorName,
        s.getSensorTypeText(),
        s.machineName ?? '',
        s.isActive ? 'Aktif' : 'Pasif',
        s.lastValue != null ? '${s.lastValue!.toStringAsFixed(2)} ${s.unit ?? ''}' : '-',
        s.minRange?.toStringAsFixed(2) ?? '',
        s.maxRange?.toStringAsFixed(2) ?? '',
        s.warningThreshold?.toStringAsFixed(2) ?? '',
        s.criticalThreshold?.toStringAsFixed(2) ?? '',
      ]);
    }

    sheet.appendRow([]);
    sheet.appendRow([
      'Toplam Sensör:',
      sensors.length.toString(),
    ]);

    // Sütun genişliklerini ayarla - GÜNCELLENDİ
    sheet.setColumnWidth(0, 15); // Sensör ID
    sheet.setColumnWidth(1, 25); // Sensör Adı
    sheet.setColumnWidth(2, 12); // Tip
    sheet.setColumnWidth(3, 20); // Makine
    sheet.setColumnWidth(4, 10); // Durum
    sheet.setColumnWidth(5, 15); // Son Değer
    sheet.setColumnWidth(6, 10); // Min
    sheet.setColumnWidth(7, 10); // Max
    sheet.setColumnWidth(8, 12); // Uyarı Eşiği
    sheet.setColumnWidth(9, 12); // Kritik Eşik

    return await _saveExcel('sensor_raporu_${DateTime.now().millisecondsSinceEpoch}.xlsx', excel);
  }

  // Excel dosyasını kaydet
  static Future<String> _saveExcel(String fileName, Excel excel) async {
    try {
      // Android için Downloads klasörü
      if (Platform.isAndroid) {
        // Ana Downloads klasörü
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (await downloadsDir.exists()) {
          final filePath = '${downloadsDir.path}/$fileName';
          final file = File(filePath);

          final fileBytes = excel.encode();
          if (fileBytes != null) {
            await file.writeAsBytes(fileBytes);
          }

          if (await file.exists()) {
            if (kDebugMode) print('✅ Excel kaydedildi: $filePath');
            return filePath;
          }
        }

        // Alternatif: External Storage
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final downloadsDir = Directory('${externalDir.path}/Download');
          if (!await downloadsDir.exists()) {
            await downloadsDir.create(recursive: true);
          }
          final filePath = '${downloadsDir.path}/$fileName';
          final file = File(filePath);

          final fileBytes = excel.encode();
          if (fileBytes != null) {
            await file.writeAsBytes(fileBytes);
          }

          if (await file.exists()) {
            if (kDebugMode) print('✅ Excel kaydedildi: $filePath');
            return filePath;
          }
        }
      }

      // Windows için Downloads klasörü
      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          final downloadsDir = Directory('$userProfile\\Downloads');
          if (await downloadsDir.exists()) {
            final filePath = '${downloadsDir.path}\\$fileName';
            final file = File(filePath);

            final fileBytes = excel.encode();
            if (fileBytes != null) {
              await file.writeAsBytes(fileBytes);
            }

            if (await file.exists()) {
              if (kDebugMode) print('✅ Excel kaydedildi: $filePath');
              return filePath;
            }
          }
        }
      }

      // Downloads klasörü bulunamazsa belge klasörünü kullan
      final docsDir = await getApplicationDocumentsDirectory();
      final filePath = '${docsDir.path}/$fileName';
      final file = File(filePath);

      final fileBytes = excel.encode();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);
      }

      if (kDebugMode) print('✅ Excel kaydedildi (docs): $filePath');
      return filePath;

    } catch (e) {
      if (kDebugMode) print('❌ Excel kaydedilirken hata: $e');

      // Son çare: Geçici klasör
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$fileName';
      final file = File(filePath);

      final fileBytes = excel.encode();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);
      }

      if (kDebugMode) print('✅ Excel kaydedildi (temp): $filePath');
      return filePath;
    }
  }
}