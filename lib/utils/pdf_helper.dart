import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class PDFHelper {
  static pw.Font? _regularFont;
  static pw.Font? _boldFont;

  // Fontları yükle
  static Future<void> _loadFonts() async {
    if (_regularFont == null) {
      try {
        final regularFontData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
        _regularFont = pw.Font.ttf(regularFontData);

        final boldFontData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
        _boldFont = pw.Font.ttf(boldFontData);

        if (kDebugMode) print('✅ Fontlar başarıyla yüklendi');
      } catch (e) {
        if (kDebugMode) print('❌ Font yüklenirken hata: $e');
        // Font yüklenemezse default font kullan
        _regularFont = pw.Font.helvetica();
        _boldFont = pw.Font.helveticaBold();
      }
    }
  }

  static Future<String> generateFailureReport(
      List<FailureRequest> requests,
      List<Machine> machines,
      DateTime startDate,
      DateTime endDate,
      ) async {
    await _loadFonts();

    final pdf = pw.Document();

    // Filtrele
    final filteredRequests = requests.where((r) =>
    r.reportedAt.isAfter(startDate) &&
        r.reportedAt.isBefore(endDate.add(const Duration(days: 1)))).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Text(
            'Arıza Talepleri Raporu',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont, // Türkçe font eklendi
            ),
          ),
        ),
        build: (context) => [
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(
              'Tarih Aralığı: ${DateFormat('dd.MM.yyyy').format(startDate)} - ${DateFormat('dd.MM.yyyy').format(endDate)}',
              style: pw.TextStyle(
                fontSize: 12,
                font: _regularFont, // Türkçe font eklendi
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Toplam Kayıt: ${filteredRequests.length}',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont, // Türkçe font eklendi
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Talep No', 'Makine', 'Arıza Tipi', 'Öncelik', 'Durum', 'Tarih'],
            data: filteredRequests.map((r) => [
              _fixTurkishChars(r.requestNumber),
              _fixTurkishChars(r.machineName ?? 'Bilinmiyor'),
              _fixTurkishChars(r.failureType),
              _fixTurkishChars(r.getPriorityText()),
              _fixTurkishChars(r.getStatusText()),
              _fixTurkishChars(DateFormat('dd.MM.yyyy').format(r.reportedAt)),
            ]).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont, // Türkçe font eklendi
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9,
              font: _regularFont, // Türkçe font eklendi
            ),
          ),
        ],
      ),
    );

    return await _savePDF('ariza_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
  }

  static Future<String> generateMaintenanceReport(
      List<MaintenanceRequest> requests,
      List<Machine> machines,
      DateTime startDate,
      DateTime endDate,
      ) async {
    await _loadFonts();

    final pdf = pw.Document();

    final filteredRequests = requests.where((r) =>
    (r.scheduledDate != null &&
        r.scheduledDate!.isAfter(startDate) &&
        r.scheduledDate!.isBefore(endDate.add(const Duration(days: 1))))).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Text(
            'Bakım Talepleri Raporu',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
        ),
        build: (context) => [
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(
              'Tarih Aralığı: ${DateFormat('dd.MM.yyyy').format(startDate)} - ${DateFormat('dd.MM.yyyy').format(endDate)}',
              style: pw.TextStyle(
                fontSize: 12,
                font: _regularFont,
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Toplam Kayıt: ${filteredRequests.length}',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Talep No', 'Makine', 'Bakım Tipi', 'Öncelik', 'Durum', 'Planlanan Tarih'],
            data: filteredRequests.map((r) => [
              _fixTurkishChars(r.requestNumber),
              _fixTurkishChars(r.machineName ?? 'Bilinmiyor'),
              _fixTurkishChars(r.getMaintenanceTypeText()),
              _fixTurkishChars(r.getPriorityText()),
              _fixTurkishChars(r.getStatusText()),
              r.scheduledDate != null
                  ? _fixTurkishChars(DateFormat('dd.MM.yyyy').format(r.scheduledDate!))
                  : '',
            ]).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9,
              font: _regularFont,
            ),
          ),
        ],
      ),
    );

    return await _savePDF('bakim_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
  }

  static Future<String> generateMachineReport(
      List<Machine> machines,
      List<FailureRequest> failures,
      List<MaintenanceRequest> maintenances,
      ) async {
    await _loadFonts();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Text(
            'Makine Raporu',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Toplam Makine: ${machines.length}',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Makine Kodu', 'Makine Adı', 'Durum', 'Son Bakım', 'Arıza Sayısı', 'Bakım Sayısı'],
            data: machines.map((m) => [
              _fixTurkishChars(m.machineCode),
              _fixTurkishChars(m.machineName),
              _fixTurkishChars(m.getStatusText()),
              m.lastMaintenanceDate != null
                  ? _fixTurkishChars(DateFormat('dd.MM.yyyy').format(m.lastMaintenanceDate!))
                  : '-',
              failures.where((f) => f.machineId == m.id.toString()).length.toString(),
              maintenances.where((mnt) => mnt.machineId == m.id.toString()).length.toString(),
            ]).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9,
              font: _regularFont,
            ),
          ),
        ],
      ),
    );

    return await _savePDF('makine_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
  }

  static Future<String> generateToolAssignmentReport(
      List<ToolAssignment> assignments,
      List<Tool> tools,
      DateTime startDate,
      DateTime endDate,
      ) async {
    await _loadFonts();

    final pdf = pw.Document();

    final filteredAssignments = assignments.where((a) =>
    a.assignmentDate.isAfter(startDate) &&
        a.assignmentDate.isBefore(endDate.add(const Duration(days: 1)))).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Text(
            'Zimmet Raporu',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
        ),
        build: (context) => [
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(
              'Tarih Aralığı: ${DateFormat('dd.MM.yyyy').format(startDate)} - ${DateFormat('dd.MM.yyyy').format(endDate)}',
              style: pw.TextStyle(
                fontSize: 12,
                font: _regularFont,
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Toplam Zimmet: ${filteredAssignments.length}',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Alet', 'Zimmetlenen', 'Veriliş Tarihi', 'Durum'],
            data: filteredAssignments.map((a) => [
              _fixTurkishChars(a.toolName ?? 'Bilinmiyor'),
              _fixTurkishChars(a.assignedToName ?? 'Bilinmiyor'),
              _fixTurkishChars(DateFormat('dd.MM.yyyy').format(a.assignmentDate)),
              _fixTurkishChars(a.getStatusText()),
            ]).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9,
              font: _regularFont,
            ),
          ),
        ],
      ),
    );

    return await _savePDF('zimmet_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
  }

  static Future<String> generateSensorReport(
      List<Sensor> sensors,
      DateTime startDate,
      DateTime endDate,
      ) async {
    await _loadFonts();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Text(
            'Sensör Raporu',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Toplam Sensör: ${sensors.length}',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Sensör ID', 'Sensör Adı', 'Tip', 'Durum', 'Son Değer'],
            data: sensors.map((s) => [
              _fixTurkishChars(s.sensorId),
              _fixTurkishChars(s.sensorName),
              _fixTurkishChars(s.getSensorTypeText()),
              _fixTurkishChars(s.isActive ? 'Aktif' : 'Pasif'),
              s.lastValue != null ? '${s.lastValue} ${s.unit ?? ''}' : '-',
            ]).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              font: _boldFont,
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9,
              font: _regularFont,
            ),
          ),
        ],
      ),
    );

    return await _savePDF('sensor_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
  }

  // Türkçe karakterleri düzelt (PDF için)
  static String _fixTurkishChars(String text) {
    // Bu metod aslında gerekli değil çünkü font yükledik
    // Ancak yine de güvenlik için ekleyelim
    return text;
  }

  static Future<String> _savePDF(String fileName, pw.Document pdf) async {
    try {
      final downloadsDir = await _getDownloadsDirectory();
      String filePath;

      if (downloadsDir != null) {
        filePath = '${downloadsDir.path}/$fileName';
      } else {
        final docsDir = await getApplicationDocumentsDirectory();
        filePath = '${docsDir.path}/$fileName';
      }

      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      if (kDebugMode) print('✅ PDF kaydedildi: $filePath');
      return filePath;
    } catch (e) {
      if (kDebugMode) print('❌ PDF kaydedilirken hata: $e');
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());
      return filePath;
    }
  }

  static Future<Directory?> _getDownloadsDirectory() async {
    try {
      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          final downloadsDir = Directory('$userProfile\\Downloads');
          if (await downloadsDir.exists()) {
            return downloadsDir;
          }
        }
      } else if (Platform.isAndroid) {
        final directory = Directory('/storage/emulated/0/Download');
        if (await directory.exists()) {
          return directory;
        }
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final downloadsDir = Directory('${externalDir.path}/Download');
          if (!await downloadsDir.exists()) {
            await downloadsDir.create(recursive: true);
          }
          return downloadsDir;
        }
      }
    } catch (e) {
      if (kDebugMode) print('Downloads klasörü bulunamadı: $e');
    }
    return null;
  }
}