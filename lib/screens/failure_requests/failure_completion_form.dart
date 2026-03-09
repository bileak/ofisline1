import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/machine_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class FailureCompletionForm extends StatefulWidget {
  final FailureRequest request;

  const FailureCompletionForm({
    super.key,
    required this.request,
  });

  @override
  State<FailureCompletionForm> createState() => _FailureCompletionFormState();
}

class _FailureCompletionFormState extends State<FailureCompletionForm> {
  final _formKey = GlobalKey<FormState>();
  final _resolutionNotesController = TextEditingController();
  final _sparePartsController = TextEditingController();
  final _costController = TextEditingController();

  DateTime _completionDate = DateTime.now();
  int? _downtimeHours;
  int? _downtimeMinutes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Varsayılan olarak şu anki zaman
    _completionDate = DateTime.now();

    // Eğer başlangıç tarihi varsa, downtime hesapla
    if (widget.request.startedAt != null) {
      final duration = _completionDate.difference(widget.request.startedAt!);
      _downtimeHours = duration.inHours;
      _downtimeMinutes = duration.inMinutes.remainder(60);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Sadece atanan kişi veya yöneticiler tamamlayabilir
    final canComplete = authProvider.currentUser?.id.toString() == widget.request.assignedTo ||
        authProvider.hasPermission('yonetici');

    // Eğer yetkisi yoksa, erişim engeli göster
    if (!canComplete) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Arıza Talebi Tamamla'),
          elevation: 2,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(
                'Bu talebi tamamlama yetkiniz yok!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Sadece atanan kişi veya yöneticiler tamamlayabilir.'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arıza Talebi Tamamla'),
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
              // Arıza Bilgileri Özeti
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Arıza Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow('Talep No', widget.request.requestNumber),
                            const SizedBox(height: 8),
                            _buildInfoRow('Makine', widget.request.machineName ?? 'Bilinmiyor'),
                            const SizedBox(height: 8),
                            _buildInfoRow('Arıza Tipi', widget.request.failureType),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Tamamlama Bilgileri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tamamlama Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tamamlanma Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _completionDate,
                            firstDate: widget.request.startedAt ?? DateTime.now().subtract(const Duration(days: 30)),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _completionDate = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                _completionDate.hour,
                                _completionDate.minute,
                              );

                              // Downtime'i yeniden hesapla
                              if (widget.request.startedAt != null) {
                                final duration = _completionDate.difference(widget.request.startedAt!);
                                _downtimeHours = duration.inHours;
                                _downtimeMinutes = duration.inMinutes.remainder(60);
                              }
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Tamamlanma Tarihi *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_completionDate.day}.${_completionDate.month}.${_completionDate.year}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Durma Süresi
                      const Text(
                        'Durma Süresi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _downtimeHours?.toString() ?? '',
                              decoration: const InputDecoration(
                                labelText: 'Saat',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.timer),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                _downtimeHours = int.tryParse(value);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(':'),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: _downtimeMinutes?.toString() ?? '',
                              decoration: const InputDecoration(
                                labelText: 'Dakika',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.timer_outlined),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                _downtimeMinutes = int.tryParse(value);
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Çözüm Notları
                      CustomTextField(
                        controller: _resolutionNotesController,
                        label: 'Çözüm Notları *',
                        prefixIcon: Icons.note,
                        maxLines: 3,
                        minLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Çözüm notları gerekli';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Kullanılan Yedek Parçalar
                      CustomTextField(
                        controller: _sparePartsController,
                        label: 'Kullanılan Yedek Parçalar',
                        prefixIcon: Icons.inventory,
                        maxLines: 2,
                      ),

                      const SizedBox(height: 16),

                      // Maliyet
                      TextFormField(
                        controller: _costController,
                        decoration: const InputDecoration(
                          labelText: 'Maliyet (Opsiyonel)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Tamamla Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitCompletion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                      : const Text(
                    'TALEBİ TAMAMLA',
                    style: TextStyle(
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Future<void> _submitCompletion() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final machineProvider = Provider.of<MachineProvider>(context, listen: false);

        // Downtime hesapla (dakika cinsinden)
        int? downtime;
        if (_downtimeHours != null || _downtimeMinutes != null) {
          downtime = (_downtimeHours ?? 0) * 60 + (_downtimeMinutes ?? 0);
        }

        // Maliyet parse et
        double? cost;
        if (_costController.text.isNotEmpty) {
          cost = double.tryParse(_costController.text);
        }

        if (kDebugMode) {
          print('📤 Arıza talebi tamamlanıyor...');
          print('Talep No: ${widget.request.requestNumber}');
        }

        // Talebi güncelle
        final updatedRequest = widget.request.copyWith(
          status: 'completed',
          completedAt: _completionDate,
          resolutionNotes: _resolutionNotesController.text,
          sparePartsUsed: _sparePartsController.text.isNotEmpty ? _sparePartsController.text : null,
          costEstimate: cost,
          downtime: downtime,
          updatedAt: DateTime.now(),
        );

        bool success = await machineProvider.updateFailureRequest(updatedRequest);

        if (success && mounted) {
          FormHelper.showSuccessDialog(
            context,
            message: 'Arıza talebi başarıyla tamamlandı.',
            onOk: () {
              Navigator.pop(context, true);
            },
          );
        } else {
          if (mounted) {
            SnackbarHelper.showError(context, 'Tamamlama başarısız!');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Tamamlama hatası: $e');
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
}