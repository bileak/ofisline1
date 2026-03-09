import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/machine_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class FailureAssignmentForm extends StatefulWidget {
  final FailureRequest request;

  const FailureAssignmentForm({
    super.key,
    required this.request,
  });

  @override
  State<FailureAssignmentForm> createState() => _FailureAssignmentFormState();
}

class _FailureAssignmentFormState extends State<FailureAssignmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedUserId;
  DateTime _startDate = DateTime.now();
  bool _isLoading = false;

  // Kullanıcı listesi Firestore'dan çekilecek
  List<Map<String, dynamic>> _users = [];
  bool _isLoadingUsers = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // Sadece bakım ekibi ve yöneticileri yükle
  Future<void> _loadUsers() async {
    setState(() => _isLoadingUsers = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final companyId = authProvider.companyId;

      if (companyId == null) {
        if (kDebugMode) print('Şirket ID bulunamadı');
        setState(() => _isLoadingUsers = false);
        return;
      }

      // Firestore'dan sadece bakim ve yonetici rollerindeki kullanıcıları çek
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('companyId', isEqualTo: companyId)
          .where('role', whereIn: ['bakim', 'yonetici'])
          .where('isActive', isEqualTo: true)
          .orderBy('fullName')
          .get();

      setState(() {
        _users = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['fullName'] ?? 'İsimsiz',
            'role': data['role'] ?? 'standart',
            'department': data['department'] ?? '',
          };
        }).toList();

        _isLoadingUsers = false;
      });

      if (kDebugMode) {
        print('${_users.length} bakım/yönetici kullanıcı yüklendi');
      }

    } catch (e) {
      if (kDebugMode) print('Kullanıcılar yüklenirken hata: $e');
      setState(() => _isLoadingUsers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Kullanılmayan machineProvider değişkeni kaldırıldı

    // Sadece bakım ekibi ve yöneticiler atama yapabilir
    if (!authProvider.hasPermission('bakim')) {
      return const Center(
        child: Text('Bu sayfaya erişim yetkiniz yok'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arıza Talebi Ata'),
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
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow('Talep No', widget.request.requestNumber),
                            const SizedBox(height: 8),
                            _buildInfoRow('Makine', widget.request.machineName ?? 'Bilinmiyor'),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              'Arıza Tipi',
                              widget.request.failureType,
                              color: widget.request.getPriorityColor(),
                            ),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              'Öncelik',
                              widget.request.getPriorityText(),
                              color: widget.request.getPriorityColor(),
                            ),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              'Tarih',
                              '${widget.request.reportedAt.day}.${widget.request.reportedAt.month}.${widget.request.reportedAt.year}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Atama Bilgileri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Atama Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Görevli Seçimi
                      const Text(
                        'Görevli Personel *',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),

                      if (_isLoadingUsers)
                        const Center(child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ))
                      else if (_users.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              'Aktif bakım personeli bulunmuyor',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                      // RadioListTile yerine ListTile kullanarak özel seçim
                        Column(
                          children: _users.map((user) {
                            final roleText = user['role'] == 'yonetici' ? 'Yönetici' : 'Bakımcı';
                            final roleColor = user['role'] == 'yonetici' ? Colors.red : Colors.orange;
                            final isSelected = _selectedUserId == user['id'];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? roleColor : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                color: isSelected ? roleColor.withValues(alpha: 0.05) : null,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: roleColor.withValues(alpha: 0.1),
                                  child: Text(
                                    user['name'][0].toUpperCase(),
                                    style: TextStyle(
                                      color: roleColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(user['name']),
                                subtitle: Text(
                                  '${user['department']} - $roleText',
                                  style: TextStyle(
                                    color: roleColor,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: isSelected
                                    ? Icon(Icons.check_circle, color: roleColor)
                                    : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                                onTap: () {
                                  setState(() {
                                    _selectedUserId = user['id'];
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 16),

                      // Başlangıç Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _startDate,
                            firstDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _startDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Başlangıç Tarihi *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_startDate.day}.${_startDate.month}.${_startDate.year}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Notlar
                      CustomTextField(
                        controller: _notesController,
                        label: 'Notlar (Opsiyonel)',
                        prefixIcon: Icons.note,
                        maxLines: 3,
                        hintText: 'Görevliye iletilecek notlar...',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Ata Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _users.isEmpty ? null : (_isLoading ? null : _submitAssignment),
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
                    'TALEBİ ATA',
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

  Widget _buildInfoRow(String label, String value, {Color? color}) {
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
            style: TextStyle(
              color: color ?? Colors.black87,
              fontWeight: color != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitAssignment() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedUserId == null) {
        SnackbarHelper.showError(context, 'Lütfen bir görevli seçin');
        return;
      }

      setState(() => _isLoading = true);

      try {
        final machineProvider = Provider.of<MachineProvider>(context, listen: false);

        if (kDebugMode) {
          print('📤 Arıza talebi atanıyor...');
          print('Talep No: ${widget.request.requestNumber}');
          print('Atanan Kişi ID: $_selectedUserId');
        }

        // Seçilen kullanıcının adını bul
        final assignedUser = _users.firstWhere((u) => u['id'] == _selectedUserId);

        // Talebi güncelle
        final updatedRequest = widget.request.copyWith(
          assignedTo: _selectedUserId,
          status: 'in_progress',
          startedAt: _startDate,
          updatedAt: DateTime.now(),
        );

        if (kDebugMode) {
          print('Güncellenmiş talep: ${updatedRequest.toMap()}');
        }

        bool success = await machineProvider.updateFailureRequest(updatedRequest);

        if (success && mounted) {
          // Bildirim göster
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Talep ${assignedUser['name']} kişisine atandı'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );

          // Başarılı mesajı göster ve kapat
          FormHelper.showSuccessDialog(
            context,
            message: 'Arıza talebi başarıyla atandı.',
            onOk: () {
              Navigator.pop(context, true);
            },
          );
        } else {
          if (mounted) {
            SnackbarHelper.showError(context, 'Atama başarısız!');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Atama hatası: $e');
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
    _notesController.dispose();
    super.dispose();
  }
}