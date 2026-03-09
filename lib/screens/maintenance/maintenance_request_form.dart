import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/machine_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class MaintenanceRequestForm extends StatefulWidget {
  final MaintenanceRequest? existingRequest;

  const MaintenanceRequestForm({super.key, this.existingRequest});

  @override
  State<MaintenanceRequestForm> createState() => _MaintenanceRequestFormState();
}

class _MaintenanceRequestFormState extends State<MaintenanceRequestForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedMachineId;
  String _maintenanceType = 'preventive';
  String _priority = 'normal';
  DateTime? _scheduledDate;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _maintenanceTypes = [
    {'value': 'preventive', 'label': 'Önleyici Bakım', 'icon': Icons.build_circle, 'color': Colors.blue},
    {'value': 'corrective', 'label': 'Düzeltici Bakım', 'icon': Icons.build, 'color': Colors.orange},
    {'value': 'predictive', 'label': 'Kestirimci Bakım', 'icon': Icons.analytics, 'color': Colors.purple},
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
      // Düzenleme modu
      _selectedMachineId = widget.existingRequest!.machineId;
      _maintenanceType = widget.existingRequest!.maintenanceType;
      _priority = widget.existingRequest!.priority;
      _scheduledDate = widget.existingRequest!.scheduledDate;
      _descriptionController.text = widget.existingRequest!.description;
      _notesController.text = widget.existingRequest!.notes ?? '';

      if (kDebugMode) {
        print('📝 Düzenlenen bakım talebi: ${widget.existingRequest!.requestNumber}');
      }
    } else {
      // Yeni talep için varsayılan tarih (1 hafta sonra)
      _scheduledDate = DateTime.now().add(const Duration(days: 7));
    }
  }

  @override
  Widget build(BuildContext context) {
    final machineProvider = Provider.of<MachineProvider>(context);
    // authProvider'ı build'den kaldırdık, sadece _submitForm'da kullanılacak
    final machines = machineProvider.machines;
    final isEditing = widget.existingRequest != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Bakım Talebi Düzenle' : 'Bakım Talebi Oluştur'),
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
                      // Makine Seçimi Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedMachineId,
                        decoration: InputDecoration(
                          labelText: 'Makine Seçin *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.precision_manufacturing),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Makine Seçin'),
                          ),
                          ...machines.map((Machine machine) {
                            return DropdownMenuItem<String>(
                              value: machine.id.toString(),
                              child: Text('${machine.machineCode} - ${machine.machineName}'),
                            );
                          }),
                        ],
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

              // Bakım Tipi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bakım Tipi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: _maintenanceTypes.map((type) {
                          bool isSelected = _maintenanceType == type['value'];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _maintenanceType = type['value'];
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 12),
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
                                        fontSize: 12,
                                        color: isSelected
                                            ? type['color'] as Color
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

              // Bakım Detayları
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bakım Detayları',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
                                        fontSize: 11,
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

                      // Planlanan Tarih
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _scheduledDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _scheduledDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Planlanan Tarih *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _scheduledDate != null
                                    ? '${_scheduledDate!.day}.${_scheduledDate!.month}.${_scheduledDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _scheduledDate != null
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

                      // Açıklama
                      CustomTextField(
                        controller: _descriptionController,
                        label: 'Açıklama *',
                        prefixIcon: Icons.description,
                        maxLines: 3,
                        minLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Açıklama gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Notlar
                      CustomTextField(
                        controller: _notesController,
                        label: 'Notlar (Opsiyonel)',
                        prefixIcon: Icons.note,
                        maxLines: 2,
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
                    isEditing ? 'GÜNCELLE' : 'TALEP OLUŞTUR',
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
        // AuthProvider'ı burada alıyoruz
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        if (authProvider.currentUser?.id == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Kullanıcı bilgisi bulunamadı!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (_selectedMachineId == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Lütfen bir makine seçin!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (widget.existingRequest == null) {
          // YENİ KAYIT
          MaintenanceRequest newRequest = MaintenanceRequest(
            requestNumber: 'BMT${DateTime.now().millisecondsSinceEpoch}',
            machineId: _selectedMachineId!,
            requestedBy: authProvider.currentUser!.id!.toString(),
            maintenanceType: _maintenanceType,
            description: _descriptionController.text,
            scheduledDate: _scheduledDate,
            priority: _priority,
            status: 'pending',
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📤 Yeni bakım talebi: ${newRequest.toMap()}');
          }

          bool success = await machineProvider.addMaintenanceRequest(newRequest);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Bakım talebi başarıyla oluşturuldu.',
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

          MaintenanceRequest updatedRequest = widget.existingRequest!.copyWith(
            machineId: _selectedMachineId!,
            maintenanceType: _maintenanceType,
            description: _descriptionController.text,
            scheduledDate: _scheduledDate,
            priority: _priority,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📝 Güncellenen bakım talebi: ${updatedRequest.toMap()}');
            print('🔥 Firestore ID: ${widget.existingRequest!.firestoreId}');
          }

          bool success = await machineProvider.updateMaintenanceRequest(updatedRequest);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Bakım talebi güncellendi.',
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
    _notesController.dispose();
    super.dispose();
  }
}