import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class MachineForm extends StatefulWidget {
  final Machine? existingMachine;

  const MachineForm({super.key, this.existingMachine});

  @override
  State<MachineForm> createState() => _MachineFormState();
}

class _MachineFormState extends State<MachineForm> {
  final _formKey = GlobalKey<FormState>();
  final _machineCodeController = TextEditingController();
  final _machineNameController = TextEditingController();
  final _machineTypeController = TextEditingController();
  final _locationController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _installationDate;
  DateTime? _lastMaintenanceDate;
  DateTime? _nextMaintenanceDate;
  String _status = 'active';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _statusOptions = [
    {'value': 'active', 'label': 'Aktif', 'color': Colors.green, 'icon': Icons.check_circle},
    {'value': 'maintenance', 'label': 'Bakımda', 'color': Colors.orange, 'icon': Icons.build},
    {'value': 'broken', 'label': 'Arızalı', 'color': Colors.red, 'icon': Icons.error},
    {'value': 'inactive', 'label': 'Pasif', 'color': Colors.grey, 'icon': Icons.block},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingMachine != null) {
      // Düzenleme modu
      _machineCodeController.text = widget.existingMachine!.machineCode;
      _machineNameController.text = widget.existingMachine!.machineName;
      _machineTypeController.text = widget.existingMachine!.machineType ?? '';
      _locationController.text = widget.existingMachine!.location ?? '';
      _manufacturerController.text = widget.existingMachine!.manufacturer ?? '';
      _modelController.text = widget.existingMachine!.model ?? '';
      _serialNumberController.text = widget.existingMachine!.serialNumber ?? '';
      _notesController.text = widget.existingMachine!.notes ?? '';
      _installationDate = widget.existingMachine!.installationDate;
      _lastMaintenanceDate = widget.existingMachine!.lastMaintenanceDate;
      _nextMaintenanceDate = widget.existingMachine!.nextMaintenanceDate;
      _status = widget.existingMachine!.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Sadece yönetici ve bakım ekibi ekleyebilir
    if (!authProvider.hasPermission('bakim')) {
      return const Center(
        child: Text('Bu sayfaya erişim yetkiniz yok'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingMachine == null ? 'Makine Ekle' : 'Makine Düzenle'),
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

                      // Makine Kodu
                      CustomTextField(
                        controller: _machineCodeController,
                        label: 'Makine Kodu *',
                        prefixIcon: Icons.qr_code,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Makine kodu gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Makine Adı
                      CustomTextField(
                        controller: _machineNameController,
                        label: 'Makine Adı *',
                        prefixIcon: Icons.precision_manufacturing,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Makine adı gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Makine Tipi
                      CustomTextField(
                        controller: _machineTypeController,
                        label: 'Makine Tipi',
                        prefixIcon: Icons.category,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Konum ve Üretici
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Konum ve Üretici',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Konum
                      CustomTextField(
                        controller: _locationController,
                        label: 'Konum',
                        prefixIcon: Icons.location_on,
                      ),
                      const SizedBox(height: 16),

                      // Üretici
                      CustomTextField(
                        controller: _manufacturerController,
                        label: 'Üretici',
                        prefixIcon: Icons.factory,
                      ),
                      const SizedBox(height: 16),

                      // Model
                      CustomTextField(
                        controller: _modelController,
                        label: 'Model',
                        prefixIcon: Icons.model_training,
                      ),
                      const SizedBox(height: 16),

                      // Seri No
                      CustomTextField(
                        controller: _serialNumberController,
                        label: 'Seri No',
                        prefixIcon: Icons.numbers,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Tarihler ve Durum
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tarihler ve Durum',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Kurulum Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _installationDate ?? DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _installationDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Kurulum Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _installationDate != null
                                    ? '${_installationDate!.day}.${_installationDate!.month}.${_installationDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _installationDate != null
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Son Bakım Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _lastMaintenanceDate ?? DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _lastMaintenanceDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Son Bakım Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.build),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _lastMaintenanceDate != null
                                    ? '${_lastMaintenanceDate!.day}.${_lastMaintenanceDate!.month}.${_lastMaintenanceDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _lastMaintenanceDate != null
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sonraki Bakım Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _nextMaintenanceDate ?? DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _nextMaintenanceDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Sonraki Bakım Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_month),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _nextMaintenanceDate != null
                                    ? '${_nextMaintenanceDate!.day}.${_nextMaintenanceDate!.month}.${_nextMaintenanceDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _nextMaintenanceDate != null
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Durum
                      const Text(
                        'Makine Durumu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _statusOptions.map((option) {
                          bool isSelected = _status == option['value'];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _status = option['value'];
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (option['color'] as Color).withValues(alpha: 0.2)
                                      : Colors.grey.shade100,
                                  border: Border.all(
                                    color: isSelected
                                        ? option['color'] as Color
                                        : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      option['icon'] as IconData,
                                      color: isSelected
                                          ? option['color'] as Color
                                          : Colors.grey,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      option['label'] as String,
                                      style: TextStyle(
                                        color: isSelected
                                            ? option['color'] as Color
                                            : Colors.grey,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Notlar
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notlar',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: _notesController,
                        label: 'Notlar',
                        prefixIcon: Icons.note,
                        maxLines: 3,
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
                    widget.existingMachine == null
                        ? 'MAKİNE EKLE'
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
        if (kDebugMode) {
          print('===== MAKİNE KAYIT BAŞLADI =====');
        }
        final machineProvider = Provider.of<MachineProvider>(context, listen: false);
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Kullanıcı kontrolü
        if (kDebugMode) {
          print('Kullanıcı ID: ${authProvider.currentUser?.id}');
        }
        if (kDebugMode) {
          print('Kullanıcı Firebase UID: ${authProvider.currentUser?.username}');
        }

        if (authProvider.currentUser == null) {
          if (kDebugMode) {
            print('HATA: Kullanıcı girişi yapılmamış!');
          }
          if (mounted) {
            SnackbarHelper.showError(context, 'Kullanıcı girişi yapılmamış!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (widget.existingMachine == null) {
          // Yeni makine
          if (kDebugMode) {
            print('Yeni makine ekleniyor...');
          }

          Machine newMachine = Machine(
            machineCode: _machineCodeController.text,
            machineName: _machineNameController.text,
            machineType: _machineTypeController.text.isNotEmpty ? _machineTypeController.text : null,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            installationDate: _installationDate,
            manufacturer: _manufacturerController.text.isNotEmpty ? _manufacturerController.text : null,
            model: _modelController.text.isNotEmpty ? _modelController.text : null,
            serialNumber: _serialNumberController.text.isNotEmpty ? _serialNumberController.text : null,
            status: _status,
            lastMaintenanceDate: _lastMaintenanceDate,
            nextMaintenanceDate: _nextMaintenanceDate,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('Makine verileri: ${newMachine.toMap()}');
          }

          bool success = await machineProvider.addMachine(newMachine);
          if (kDebugMode) {
            print('Kayıt sonucu: $success');
          }

          if (success && mounted) {
            if (kDebugMode) {
              print('Makine başarıyla eklendi!');
            }
            FormHelper.showSuccessDialog(
              context,
              message: 'Makine başarıyla eklendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          } else {
            if (kDebugMode) {
              print('Makine eklenemedi!');
            }
            if (mounted) {
              SnackbarHelper.showError(context, 'Makine eklenemedi!');
            }
          }
        } else {
          // Mevcut makineyi güncelle
          if (kDebugMode) {
            print('Makine güncelleniyor: ${widget.existingMachine!.machineCode}');
          }

          Machine updatedMachine = widget.existingMachine!.copyWith(
            machineCode: _machineCodeController.text,
            machineName: _machineNameController.text,
            machineType: _machineTypeController.text.isNotEmpty ? _machineTypeController.text : null,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            installationDate: _installationDate,
            manufacturer: _manufacturerController.text.isNotEmpty ? _manufacturerController.text : null,
            model: _modelController.text.isNotEmpty ? _modelController.text : null,
            serialNumber: _serialNumberController.text.isNotEmpty ? _serialNumberController.text : null,
            status: _status,
            lastMaintenanceDate: _lastMaintenanceDate,
            nextMaintenanceDate: _nextMaintenanceDate,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('Güncellenmiş makine verileri: ${updatedMachine.toMap()}');
          }

          bool success = await machineProvider.updateMachine(updatedMachine);
          if (kDebugMode) {
            print('Güncelleme sonucu: $success');
          }

          if (success && mounted) {
            if (kDebugMode) {
              print('Makine başarıyla güncellendi!');
            }
            FormHelper.showSuccessDialog(
              context,
              message: 'Makine güncellendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          } else {
            if (kDebugMode) {
              print('Makine güncellenemedi!');
            }
            if (mounted) {
              SnackbarHelper.showError(context, 'Makine güncellenemedi!');
            }
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('HATA: $e');
        }
        if (kDebugMode) {
          print('Hata tipi: ${e.runtimeType}');
        }
        if (kDebugMode) {
          print('Hata stack trace: ${StackTrace.current}');
        }
        if (mounted) {
          SnackbarHelper.showError(context, 'Hata: $e');
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
        if (kDebugMode) {
          print('===== MAKİNE KAYIT BİTTİ =====');
        }
      }
    }
  }

  @override
  void dispose() {
    _machineCodeController.dispose();
    _machineNameController.dispose();
    _machineTypeController.dispose();
    _locationController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _serialNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}