import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/machine_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class FailureRequestForm extends StatefulWidget {
  final FailureRequest? existingRequest;

  const FailureRequestForm({super.key, this.existingRequest});

  @override
  State<FailureRequestForm> createState() => _FailureRequestFormState();
}

class _FailureRequestFormState extends State<FailureRequestForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _resolutionNotesController = TextEditingController();
  final _sparePartsController = TextEditingController();

  String? _selectedMachineId;
  String _failureType = 'Mekanik';
  String _priority = 'normal';
  DateTime _reportedAt = DateTime.now();
  bool _isLoading = false;

  final List<String> _failureTypes = [
    'Mekanik',
    'Elektrik',
    'Elektronik',
    'Hidrolik',
    'Pnömatik',
    'Yazılım',
    'Bakım',
    'Diğer',
  ];

  final List<Map<String, dynamic>> _priorityLevels = [
    {'value': 'low', 'label': 'Düşük', 'color': Colors.green, 'icon': Icons.arrow_downward},
    {'value': 'normal', 'label': 'Normal', 'color': Colors.blue, 'icon': Icons.remove},
    {'value': 'high', 'label': 'Yüksek', 'color': Colors.orange, 'icon': Icons.arrow_upward},
    {'value': 'critical', 'label': 'Kritik', 'color': Colors.red, 'icon': Icons.error},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingRequest != null) {
      // Düzenleme modu - machineId String olarak geliyor
      _selectedMachineId = widget.existingRequest!.machineId;
      _failureType = widget.existingRequest!.failureType;
      _priority = widget.existingRequest!.priority;
      _reportedAt = widget.existingRequest!.reportedAt;
      _descriptionController.text = widget.existingRequest!.description;
      _resolutionNotesController.text = widget.existingRequest!.resolutionNotes ?? '';
      _sparePartsController.text = widget.existingRequest!.sparePartsUsed ?? '';

      if (kDebugMode) {
        print('📝 Düzenlenen talep: ${widget.existingRequest!.requestNumber}');
        print('📝 Seçilen makine ID: $_selectedMachineId');
        print('📝 Firestore ID: ${widget.existingRequest!.firestoreId}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final machineProvider = Provider.of<MachineProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final machines = machineProvider.machines;

    // Debug: Tüm makinelerin ID'lerini yazdır
    if (kDebugMode) {
      print('📋 Mevcut makineler:');
      for (var m in machines) {
        print('   - ID: ${m.id}, String ID: ${m.id.toString()}, Kod: ${m.machineCode}, Ad: ${m.machineName}');
      }
      print('📌 Seçili makine ID: $_selectedMachineId');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingRequest == null ? 'Arıza Bildir' : 'Arıza Düzenle'),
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
              // Makine Seçimi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Makine Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Makine dropdown - DÜZELTİLDİ
                      DropdownButtonFormField<String>(
                        initialValue: _selectedMachineId,
                        decoration: InputDecoration(
                          labelText: 'Makine Seçin *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.precision_manufacturing),
                        ),
                        items: machines.map((Machine machine) {
                          return DropdownMenuItem<String>(
                            value: machine.id.toString(),
                            child: Text('${machine.machineCode} - ${machine.machineName}'),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lütfen bir makine seçin';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedMachineId = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Arıza Detayları
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Arıza Detayları',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Arıza Tipi
                      DropdownButtonFormField<String>(
                        initialValue: _failureType,
                        decoration: InputDecoration(
                          labelText: 'Arıza Tipi *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.category),
                        ),
                        items: _failureTypes.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _failureType = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Öncelik Seviyesi
                      const Text(
                        'Öncelik Seviyesi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _priorityLevels.map((level) {
                          bool isSelected = _priority == level['value'];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _priority = level['value'];
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (level['color'] as Color).withValues(alpha: 0.2)
                                      : Colors.grey.shade100,
                                  border: Border.all(
                                    color: isSelected
                                        ? level['color'] as Color
                                        : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      level['icon'] as IconData,
                                      color: isSelected
                                          ? level['color'] as Color
                                          : Colors.grey,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      level['label'] as String,
                                      style: TextStyle(
                                        color: isSelected
                                            ? level['color'] as Color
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
                      const SizedBox(height: 16),

                      // Arıza Açıklaması
                      CustomTextField(
                        controller: _descriptionController,
                        label: 'Arıza Açıklaması *',
                        prefixIcon: Icons.description,
                        maxLines: 3,
                        minLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Arıza açıklaması gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Tarih ve Saat
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _reportedAt,
                          );
                          if (date != null) {
                            setState(() {
                              _reportedAt = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                _reportedAt.hour,
                                _reportedAt.minute,
                              );
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Arıza Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_reportedAt.day}.${_reportedAt.month}.${_reportedAt.year}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bakım Ekibi için ek alanlar (sadece düzenleme modunda)
              if (widget.existingRequest != null && authProvider.hasPermission('bakim')) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bakım Notları',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Çözüm Notları
                        CustomTextField(
                          controller: _resolutionNotesController,
                          label: 'Çözüm Notları',
                          prefixIcon: Icons.note,
                          maxLines: 3,
                          minLines: 2,
                        ),
                        const SizedBox(height: 16),

                        // Kullanılan Yedek Parçalar
                        CustomTextField(
                          controller: _sparePartsController,
                          label: 'Kullanılan Yedek Parçalar',
                          prefixIcon: Icons.inventory,
                          maxLines: 2,
                          minLines: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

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
                    widget.existingRequest == null
                        ? 'ARIZA BİLDİR'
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
        final machineProvider = Provider.of<MachineProvider>(context, listen: false);
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        if (authProvider.currentUser?.id == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Kullanıcı bilgisi bulunamadı!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (_selectedMachineId == null || _selectedMachineId!.isEmpty) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Lütfen bir makine seçin!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (widget.existingRequest == null) {
          // YENİ KAYIT
          FailureRequest newRequest = FailureRequest(
            requestNumber: 'ARZ${DateTime.now().millisecondsSinceEpoch}',
            machineId: _selectedMachineId!,
            reportedBy: authProvider.currentUser!.id!.toString(),
            failureType: _failureType,
            description: _descriptionController.text,
            priority: _priority,
            status: 'pending',
            reportedAt: _reportedAt,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📤 Yeni arıza talebi: ${newRequest.toMap()}');
          }

          bool success = await machineProvider.addFailureRequest(newRequest);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Arıza talebi başarıyla oluşturuldu.',
              onOk: () => Navigator.pop(context, true),
            );
          } else if (mounted) {
            SnackbarHelper.showError(context, 'Kayıt başarısız!');
          }
        } else {
          // DÜZENLEME
          if (widget.existingRequest!.firestoreId == null) {
            if (kDebugMode) print('❌ Firestore ID bulunamadı');
            if (mounted) SnackbarHelper.showError(context, 'Güncelleme için ID bulunamadı');
            setState(() => _isLoading = false);
            return;
          }

          FailureRequest updatedRequest = widget.existingRequest!.copyWith(
            machineId: _selectedMachineId!,
            failureType: _failureType,
            description: _descriptionController.text,
            priority: _priority,
            reportedAt: _reportedAt,
            resolutionNotes: _resolutionNotesController.text.isNotEmpty
                ? _resolutionNotesController.text
                : null,
            sparePartsUsed: _sparePartsController.text.isNotEmpty
                ? _sparePartsController.text
                : null,
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📝 Güncellenen talep: ${updatedRequest.toMap()}');
            print('🔥 Firestore ID: ${widget.existingRequest!.firestoreId}');
          }

          bool success = await machineProvider.updateFailureRequest(updatedRequest);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Arıza talebi güncellendi.',
              onOk: () => Navigator.pop(context, true),
            );
          } else if (mounted) {
            SnackbarHelper.showError(context, 'Güncelleme başarısız!');
          }
        }
      } catch (e) {
        if (kDebugMode) print('❌ Hata: $e');
        if (mounted) SnackbarHelper.showError(context, 'Hata: $e');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _resolutionNotesController.dispose();
    _sparePartsController.dispose();
    super.dispose();
  }
}