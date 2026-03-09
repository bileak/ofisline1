import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class SensorForm extends StatefulWidget {
  final Sensor? existingSensor;

  const SensorForm({super.key, this.existingSensor});

  @override
  State<SensorForm> createState() => _SensorFormState();
}

class _SensorFormState extends State<SensorForm> {
  final _formKey = GlobalKey<FormState>();
  final _sensorIdController = TextEditingController();
  final _sensorNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _unitController = TextEditingController();
  final _minRangeController = TextEditingController();
  final _maxRangeController = TextEditingController();
  final _warningThresholdController = TextEditingController();
  final _criticalThresholdController = TextEditingController();
  final _ipAddressController = TextEditingController();
  final _portController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedMachineId;
  String _sensorType = 'temperature';
  bool _isActive = true;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _sensorTypes = [
    {'value': 'temperature', 'label': 'Sıcaklık', 'icon': Icons.thermostat, 'color': Colors.red, 'unit': '°C'},
    {'value': 'pressure', 'label': 'Basınç', 'icon': Icons.speed, 'color': Colors.blue, 'unit': 'bar'},
    {'value': 'vibration', 'label': 'Titreşim', 'icon': Icons.vibration, 'color': Colors.orange, 'unit': 'mm/s'},
    {'value': 'humidity', 'label': 'Nem', 'icon': Icons.water_drop, 'color': Colors.lightBlue, 'unit': '%'},
    {'value': 'current', 'label': 'Akım', 'icon': Icons.electric_bolt, 'color': Colors.amber, 'unit': 'A'},
    {'value': 'voltage', 'label': 'Gerilim', 'icon': Icons.bolt, 'color': Colors.purple, 'unit': 'V'},
    {'value': 'level', 'label': 'Seviye', 'icon': Icons.height, 'color': Colors.teal, 'unit': 'm'},
    {'value': 'flow', 'label': 'Debi', 'icon': Icons.waves, 'color': Colors.cyan, 'unit': 'm³/s'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingSensor != null) {
      // Düzenleme modu
      _sensorIdController.text = widget.existingSensor!.sensorId;
      _sensorNameController.text = widget.existingSensor!.sensorName;
      _sensorType = widget.existingSensor!.sensorType;
      _selectedMachineId = widget.existingSensor!.machineId;
      _locationController.text = widget.existingSensor!.location ?? '';
      _unitController.text = widget.existingSensor!.unit ?? '';
      _minRangeController.text = widget.existingSensor!.minRange?.toString() ?? '';
      _maxRangeController.text = widget.existingSensor!.maxRange?.toString() ?? '';
      _warningThresholdController.text = widget.existingSensor!.warningThreshold?.toString() ?? '';
      _criticalThresholdController.text = widget.existingSensor!.criticalThreshold?.toString() ?? '';
      _ipAddressController.text = widget.existingSensor!.ipAddress ?? '';
      _portController.text = widget.existingSensor!.port?.toString() ?? '';
      _notesController.text = widget.existingSensor!.notes ?? '';
      _isActive = widget.existingSensor!.isActive;
    } else {
      // Yeni sensör için varsayılan birim
      final defaultType = _sensorTypes.firstWhere((t) => t['value'] == _sensorType);
      _unitController.text = defaultType['unit'] as String;
    }
  }

  @override
  Widget build(BuildContext context) {
    final machineProvider = Provider.of<MachineProvider>(context);
    // authProvider'ı burada alıyoruz ama _submitForm'da kullanıyoruz
    // Uyarıyı engellemek için Provider.of'u doğrudan _submitForm'da da alabiliriz
    final machines = machineProvider.machines;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingSensor == null ? 'Sensör Ekle' : 'Sensör Düzenle'),
        elevation: 2,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Temel Bilgiler
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Temel Bilgiler',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sensör Tipi
                      const Text(
                        'Sensör Tipi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemCount: _sensorTypes.length,
                        itemBuilder: (context, index) {
                          final type = _sensorTypes[index];
                          final isSelected = _sensorType == type['value'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _sensorType = type['value'] as String;
                                _unitController.text = type['unit'] as String;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (type['color'] as Color).withValues(alpha: 0.2)
                                    : Colors.grey.shade100,
                                border: Border.all(
                                  color: isSelected
                                      ? type['color'] as Color
                                      : Colors.grey.shade300,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    type['icon'] as IconData,
                                    color: isSelected
                                        ? type['color'] as Color
                                        : Colors.grey,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    type['label'] as String,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isSelected
                                          ? type['color'] as Color
                                          : Colors.grey,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Sensör ID
                      CustomTextField(
                        controller: _sensorIdController,
                        label: 'Sensör ID *',
                        prefixIcon: Icons.qr_code,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Sensör ID gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Sensör Adı
                      CustomTextField(
                        controller: _sensorNameController,
                        label: 'Sensör Adı *',
                        prefixIcon: Icons.sensors,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Sensör adı gerekli';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Makine ve Konum
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Makine ve Konum',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Makine Seçimi
                      DropdownButtonFormField<String>(
                        initialValue: _selectedMachineId,
                        decoration: InputDecoration(
                          labelText: 'Bağlı Makine (Opsiyonel)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.precision_manufacturing),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Makine seçilmedi'),
                          ),
                          ...machines.map((Machine machine) {
                            return DropdownMenuItem<String>(
                              value: machine.id.toString(),
                              child: Text('${machine.machineCode} - ${machine.machineName}'),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedMachineId = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Konum
                      CustomTextField(
                        controller: _locationController,
                        label: 'Konum (Opsiyonel)',
                        prefixIcon: Icons.location_on,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Aralık ve Eşik Değerleri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aralık ve Eşik Değerleri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Birim
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _unitController,
                              label: 'Birim *',
                              prefixIcon: Icons.science,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Birim gerekli';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Min ve Max Aralık
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _minRangeController,
                              label: 'Min Değer',
                              prefixIcon: Icons.trending_down,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CustomTextField(
                              controller: _maxRangeController,
                              label: 'Max Değer',
                              prefixIcon: Icons.trending_up,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Uyarı ve Kritik Eşik
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _warningThresholdController,
                              label: 'Uyarı Eşiği',
                              prefixIcon: Icons.warning,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CustomTextField(
                              controller: _criticalThresholdController,
                              label: 'Kritik Eşik',
                              prefixIcon: Icons.error,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Bağlantı Bilgileri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bağlantı Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // IP Adresi
                      CustomTextField(
                        controller: _ipAddressController,
                        label: 'IP Adresi (Opsiyonel)',
                        prefixIcon: Icons.network_check,
                        hintText: 'Örn: 192.168.1.100',
                      ),
                      const SizedBox(height: 16),

                      // Port
                      CustomTextField(
                        controller: _portController,
                        label: 'Port (Opsiyonel)',
                        prefixIcon: Icons.router,
                        keyboardType: TextInputType.number,
                        hintText: 'Örn: 502',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Notlar ve Durum
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notlar ve Durum',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Notlar
                      CustomTextField(
                        controller: _notesController,
                        label: 'Notlar',
                        prefixIcon: Icons.note,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Aktif/Pasif
                      SwitchListTile(
                        title: const Text('Sensör Aktif'),
                        subtitle: Text(
                          _isActive ? 'Sensör aktif ve veri topluyor' : 'Sensör pasif',
                        ),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                        activeThumbColor: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                      : Text(
                    widget.existingSensor == null
                        ? 'SENSÖR EKLE'
                        : 'GÜNCELLE',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
        // AuthProvider'ı burada alalım, build'de almak zorunda değiliz
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Şirket ID'sini kontrol et
        final companyId = authProvider.companyId;
        if (companyId == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Şirket bilgisi bulunamadı!');
          }
          setState(() => _isLoading = false);
          return;
        }

        // Sayısal değerleri parse et
        double? minRange = _minRangeController.text.isNotEmpty
            ? double.tryParse(_minRangeController.text)
            : null;
        double? maxRange = _maxRangeController.text.isNotEmpty
            ? double.tryParse(_maxRangeController.text)
            : null;
        double? warningThreshold = _warningThresholdController.text.isNotEmpty
            ? double.tryParse(_warningThresholdController.text)
            : null;
        double? criticalThreshold = _criticalThresholdController.text.isNotEmpty
            ? double.tryParse(_criticalThresholdController.text)
            : null;
        int? port = _portController.text.isNotEmpty
            ? int.tryParse(_portController.text)
            : null;

        if (widget.existingSensor == null) {
          // Yeni sensör
          Sensor newSensor = Sensor(
            sensorId: _sensorIdController.text,
            sensorName: _sensorNameController.text,
            sensorType: _sensorType,
            machineId: _selectedMachineId,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            unit: _unitController.text,
            minRange: minRange,
            maxRange: maxRange,
            warningThreshold: warningThreshold,
            criticalThreshold: criticalThreshold,
            ipAddress: _ipAddressController.text.isNotEmpty ? _ipAddressController.text : null,
            port: port,
            isActive: _isActive,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            createdBy: authProvider.currentUser?.id?.toString() ?? '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📤 Yeni sensör: ${newSensor.toMap()}');
            print('🏢 Şirket ID: $companyId');
          }

          bool success = await sensorProvider.addSensor(newSensor);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Sensör başarıyla eklendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          } else {
            if (mounted) {
              SnackbarHelper.showError(context, 'Sensör eklenemedi!');
            }
          }
        } else {
          // Mevcut sensörü güncelle
          if (widget.existingSensor!.firestoreId == null) {
            if (kDebugMode) print('❌ Firestore ID bulunamadı');
            if (mounted) SnackbarHelper.showError(context, 'Güncelleme için ID bulunamadı');
            setState(() => _isLoading = false);
            return;
          }

          Sensor updatedSensor = widget.existingSensor!.copyWith(
            sensorId: _sensorIdController.text,
            sensorName: _sensorNameController.text,
            sensorType: _sensorType,
            machineId: _selectedMachineId,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            unit: _unitController.text,
            minRange: minRange,
            maxRange: maxRange,
            warningThreshold: warningThreshold,
            criticalThreshold: criticalThreshold,
            ipAddress: _ipAddressController.text.isNotEmpty ? _ipAddressController.text : null,
            port: port,
            isActive: _isActive,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📝 Güncellenen sensör: ${updatedSensor.toMap()}');
            print('🔥 Firestore ID: ${widget.existingSensor!.firestoreId}');
          }

          bool success = await sensorProvider.updateSensor(updatedSensor);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Sensör güncellendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          } else {
            if (mounted) {
              SnackbarHelper.showError(context, 'Güncelleme başarısız!');
            }
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Hata: $e');
          print('Hata tipi: ${e.runtimeType}');
        }
        if (mounted) {
          SnackbarHelper.showError(context, 'Hata: $e');
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _sensorIdController.dispose();
    _sensorNameController.dispose();
    _locationController.dispose();
    _unitController.dispose();
    _minRangeController.dispose();
    _maxRangeController.dispose();
    _warningThresholdController.dispose();
    _criticalThresholdController.dispose();
    _ipAddressController.dispose();
    _portController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}