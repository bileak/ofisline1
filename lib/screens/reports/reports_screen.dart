import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/machine_provider.dart';
import '../../providers/tool_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/pdf_helper.dart';
import '../../utils/excel_helper.dart';
import '../../utils/permission_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedReportType = 'Arıza Raporları';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isGenerating = false;

  final List<String> _reportTypes = [
    'Arıza Raporları',
    'Bakım Raporları',
    'Makine Raporları',
    'Zimmet Raporları',
    'Sensör Raporları',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Raporlar',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: _isGenerating
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Rapor oluşturuluyor...'),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Rapor Tipi Seçici
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rapor Tipi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedReportType,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.insert_drive_file),
                      ),
                      items: _reportTypes.map((String type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedReportType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tarih Aralığı
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tarih Aralığı',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Başlangıç',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(_startDate),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bitiş',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(_endDate),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Rapor Butonları
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _generatePDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('PDF Oluştur'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _generateExcel,
                    icon: const Icon(Icons.table_chart),
                    label: const Text('Excel Oluştur'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Bilgi Kartı
            Card(
              color: Colors.blue.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        Platform.isAndroid
                            ? 'Raporlar Android cihazınızın İndirilenler klasörüne kaydedilir.'
                            : 'Raporlar bilgisayarınızın İndirilenler klasörüne kaydedilir.',
                        style: TextStyle(color: Colors.blue.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // İstatistik Kartı
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Consumer<MachineProvider>(
                  builder: (context, machineProvider, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Genel İstatistikler',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              'Toplam Makine',
                              machineProvider.machines.length.toString(),
                              Icons.precision_manufacturing,
                              Colors.blue,
                            ),
                            _buildStatItem(
                              'Arıza Sayısı',
                              machineProvider.failureRequests.length.toString(),
                              Icons.warning,
                              Colors.orange,
                            ),
                            _buildStatItem(
                              'Bakım Sayısı',
                              machineProvider.maintenanceRequests.length.toString(),
                              Icons.build,
                              Colors.green,
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Future<void> _generatePDF() async {
    // Android'de izin kontrolü
    if (Platform.isAndroid) {
      bool hasPermission = await PermissionHelper.requestStoragePermission();
      if (!hasPermission) {
        if (mounted) {
          SnackbarHelper.showError(context, 'Depolama izni gerekli');
        }
        return;
      }
    }

    if (!mounted) return;
    setState(() => _isGenerating = true);

    try {
      // Provider'ları şimdi al, async işlemden sonra değil
      final machineProvider = Provider.of<MachineProvider>(context, listen: false);
      final toolProvider = Provider.of<ToolProvider>(context, listen: false);
      final sensorProvider = Provider.of<SensorProvider>(context, listen: false);

      String filePath;

      switch (_selectedReportType) {
        case 'Arıza Raporları':
          filePath = await PDFHelper.generateFailureReport(
            machineProvider.failureRequests,
            machineProvider.machines,
            _startDate,
            _endDate,
          );
          break;
        case 'Bakım Raporları':
          filePath = await PDFHelper.generateMaintenanceReport(
            machineProvider.maintenanceRequests,
            machineProvider.machines,
            _startDate,
            _endDate,
          );
          break;
        case 'Makine Raporları':
          filePath = await PDFHelper.generateMachineReport(
            machineProvider.machines,
            machineProvider.failureRequests,
            machineProvider.maintenanceRequests,
          );
          break;
        case 'Zimmet Raporları':
          filePath = await PDFHelper.generateToolAssignmentReport(
            toolProvider.assignments,
            toolProvider.tools,
            _startDate,
            _endDate,
          );
          break;
        case 'Sensör Raporları':
          filePath = await PDFHelper.generateSensorReport(
            sensorProvider.sensors,
            _startDate,
            _endDate,
          );
          break;
        default:
          filePath = '';
      }

      if (filePath.isNotEmpty && mounted) {
        SnackbarHelper.showSuccess(
          context,
          'PDF raporu oluşturuldu:\n$filePath',
        );
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'PDF oluşturulamadı: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _generateExcel() async {
    // Android'de izin kontrolü
    if (Platform.isAndroid) {
      bool hasPermission = await PermissionHelper.requestStoragePermission();
      if (!hasPermission) {
        if (mounted) {
          SnackbarHelper.showError(context, 'Depolama izni gerekli');
        }
        return;
      }
    }

    if (!mounted) return;
    setState(() => _isGenerating = true);

    try {
      // Provider'ları şimdi al, async işlemden sonra değil
      final machineProvider = Provider.of<MachineProvider>(context, listen: false);
      final toolProvider = Provider.of<ToolProvider>(context, listen: false);
      final sensorProvider = Provider.of<SensorProvider>(context, listen: false);

      String filePath;

      switch (_selectedReportType) {
        case 'Arıza Raporları':
          filePath = await ExcelHelper.generateFailureReport(
            machineProvider.failureRequests,
            machineProvider.machines,
            _startDate,
            _endDate,
          );
          break;
        case 'Bakım Raporları':
          filePath = await ExcelHelper.generateMaintenanceReport(
            machineProvider.maintenanceRequests,
            machineProvider.machines,
            _startDate,
            _endDate,
          );
          break;
        case 'Makine Raporları':
          filePath = await ExcelHelper.generateMachineReport(
            machineProvider.machines,
            machineProvider.failureRequests,
            machineProvider.maintenanceRequests,
          );
          break;
        case 'Zimmet Raporları':
          filePath = await ExcelHelper.generateToolAssignmentReport(
            toolProvider.assignments,
            toolProvider.tools,
            _startDate,
            _endDate,
          );
          break;
        case 'Sensör Raporları':
          filePath = await ExcelHelper.generateSensorReport(
            sensorProvider.sensors,
            _startDate,
            _endDate,
          );
          break;
        default:
          filePath = '';
      }

      if (filePath.isNotEmpty && mounted) {
        SnackbarHelper.showSuccess(
          context,
          'Excel raporu oluşturuldu:\n$filePath',
        );
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'Excel oluşturulamadı: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}