import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import 'maintenance_request_form.dart';

class MaintenanceRequestsScreen extends StatefulWidget {
  const MaintenanceRequestsScreen({super.key});

  @override
  State<MaintenanceRequestsScreen> createState() => _MaintenanceRequestsScreenState();
}

class _MaintenanceRequestsScreenState extends State<MaintenanceRequestsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Tümü';
  bool _isLoading = false;

  final List<String> _filters = ['Tümü', 'Bekliyor', 'Onaylandı', 'İşlemde', 'Tamamlandı'];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final machineProvider = Provider.of<MachineProvider>(context, listen: false);
      await machineProvider.loadMaintenanceRequests();
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Bakım talepleri yüklenirken hata: $e');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final machineProvider = Provider.of<MachineProvider>(context);
    final canManage = authProvider.hasPermission('bakim');
    final canDelete = authProvider.hasPermission('yonetici');

    return Column(
      children: [
        // Arama ve Filtreleme
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Bakım talebi ara...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  underline: const SizedBox(),
                  items: _filters.map((String filter) {
                    return DropdownMenuItem(
                      value: filter,
                      child: Text(filter),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFilter = value!;
                    });
                  },
                ),
              ),
              if (authProvider.hasPermission('standart')) ...[
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddRequest(),
                  icon: const Icon(Icons.add),
                  label: const Text('Bakım Talep Et'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Bakım Talepleri Listesi
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : machineProvider.maintenanceRequests.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.build_circle_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz bakım talebi bulunmuyor',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddRequest(),
                  icon: const Icon(Icons.add),
                  label: const Text('Bakım Talep Et'),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: machineProvider.maintenanceRequests.length,
            itemBuilder: (context, index) {
              final request = machineProvider.maintenanceRequests[index];
              return _buildRequestCard(request, canManage, canDelete);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(MaintenanceRequest request, bool canManage, bool canDelete) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showRequestDetails(context, request),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTypeColor(request.maintenanceType).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getTypeIcon(request.maintenanceType),
                      color: _getTypeColor(request.maintenanceType),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.requestNumber,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.machineName ?? 'Makine bilinmiyor',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(request.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(request.status),
                      style: TextStyle(
                        color: _getStatusColor(request.status),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade800),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    request.scheduledDate != null
                        ? 'Planlanan: ${_formatDate(request.scheduledDate!)}'
                        : 'Tarih belirtilmemiş',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.person, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    request.requestedByName ?? 'Bilinmiyor',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Düzenle butonu
                  if (canManage)
                    TextButton.icon(
                      onPressed: () => _navigateToEditRequest(request),
                      icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                      label: const Text(
                        'Düzenle',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),

                  // Sil butonu
                  if (canDelete)
                    TextButton.icon(
                      onPressed: () => _showDeleteConfirmation(request),
                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                      label: const Text(
                        'Sil',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  // Duruma göre işlem butonları
                  if (canManage && request.status != 'completed') ...[
                    if (request.status == 'pending')
                      ElevatedButton.icon(
                        onPressed: () => _approveRequest(request),
                        icon: const Icon(Icons.check_circle, size: 16),
                        label: const Text('Onayla'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    if (request.status == 'approved')
                      ElevatedButton.icon(
                        onPressed: () => _startRequest(request),
                        icon: const Icon(Icons.play_arrow, size: 16),
                        label: const Text('Başlat'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    if (request.status == 'in_progress')
                      ElevatedButton.icon(
                        onPressed: () => _completeRequest(request),
                        icon: const Icon(Icons.task_alt, size: 16),
                        label: const Text('Tamamla'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRequestDetails(BuildContext context, MaintenanceRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTypeColor(request.maintenanceType).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getTypeIcon(request.maintenanceType),
                      color: _getTypeColor(request.maintenanceType),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.requestNumber,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          request.machineName ?? 'Makine bilinmiyor',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Bakım Tipi', _getMaintenanceTypeText(request.maintenanceType)),
              _buildDetailRow('Öncelik', _getPriorityText(request.priority)),
              _buildDetailRow('Durum', _getStatusText(request.status)),
              _buildDetailRow('Talep Eden', request.requestedByName ?? 'Bilinmiyor'),
              _buildDetailRow(
                'Planlanan Tarih',
                request.scheduledDate != null
                    ? _formatDate(request.scheduledDate!)
                    : 'Belirtilmemiş',
              ),
              if (request.completedDate != null)
                _buildDetailRow('Tamamlanma Tarihi', _formatDate(request.completedDate!)),
              if (request.assignedToName != null)
                _buildDetailRow('Atanan', request.assignedToName!),
              const Divider(height: 32),
              const Text(
                'Açıklama:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(request.description),
              if (request.notes != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Notlar:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(request.notes!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _navigateToAddRequest() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MaintenanceRequestForm(),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadRequests();
      }
    });
  }

  void _navigateToEditRequest(MaintenanceRequest request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MaintenanceRequestForm(existingRequest: request),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadRequests();
      }
    });
  }

  void _showDeleteConfirmation(MaintenanceRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Bakım Talebini Sil'),
        content: Text('${request.requestNumber} numaralı bakım talebini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (request.firestoreId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Silme işlemi için ID bulunamadı'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              final machineProvider = Provider.of<MachineProvider>(context, listen: false);
              bool success = await machineProvider.deleteMaintenanceRequest(request.firestoreId!);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${request.requestNumber} silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadRequests();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Silme işlemi başarısız'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  // ONAYLAMA METODU
  void _approveRequest(MaintenanceRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Bakım Talebini Onayla'),
        content: Text('${request.requestNumber} numaralı talebi onaylamak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (request.firestoreId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('İşlem için ID bulunamadı'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              // Talebi güncelle
              final updatedRequest = request.copyWith(
                status: 'approved',
                updatedAt: DateTime.now(),
              );

              if (kDebugMode) {
                print('✅ Talep onaylanıyor: ${request.requestNumber}');
                print('📝 Güncel durum: approved');
              }

              final machineProvider = Provider.of<MachineProvider>(context, listen: false);
              bool success = await machineProvider.updateMaintenanceRequest(updatedRequest);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Talep onaylandı'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadRequests();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Onaylama başarısız'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
  }

  // BAŞLATMA METODU
  void _startRequest(MaintenanceRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Bakım Talebini Başlat'),
        content: Text('${request.requestNumber} numaralı talebi başlatmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (request.firestoreId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('İşlem için ID bulunamadı'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              // Talebi güncelle
              final updatedRequest = request.copyWith(
                status: 'in_progress',
                updatedAt: DateTime.now(),
              );

              if (kDebugMode) {
                print('✅ Talep başlatılıyor: ${request.requestNumber}');
                print('📝 Güncel durum: in_progress');
              }

              final machineProvider = Provider.of<MachineProvider>(context, listen: false);
              bool success = await machineProvider.updateMaintenanceRequest(updatedRequest);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Talep başlatıldı'),
                    backgroundColor: Colors.blue,
                  ),
                );
                _loadRequests();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Başlatma başarısız'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Başlat'),
          ),
        ],
      ),
    );
  }

  // TAMAMLAMA METODU
  void _completeRequest(MaintenanceRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Bakım Talebini Tamamla'),
        content: Text('${request.requestNumber} numaralı talebi tamamlamak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (request.firestoreId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('İşlem için ID bulunamadı'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              // Talebi güncelle
              final updatedRequest = request.copyWith(
                status: 'completed',
                completedDate: DateTime.now(),
                updatedAt: DateTime.now(),
              );

              if (kDebugMode) {
                print('✅ Talep tamamlanıyor: ${request.requestNumber}');
                print('📝 Güncel durum: completed');
              }

              final machineProvider = Provider.of<MachineProvider>(context, listen: false);
              bool success = await machineProvider.updateMaintenanceRequest(updatedRequest);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Talep tamamlandı'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadRequests();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Tamamlama başarısız'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Tamamla'),
          ),
        ],
      ),
    );
  }

  // YARDIMCI METODLAR
  Color _getTypeColor(String type) {
    switch (type) {
      case 'preventive':
        return Colors.blue;
      case 'corrective':
        return Colors.orange;
      case 'predictive':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'preventive':
        return Icons.build_circle;
      case 'corrective':
        return Icons.build;
      case 'predictive':
        return Icons.analytics;
      default:
        return Icons.build;
    }
  }

  String _getMaintenanceTypeText(String type) {
    switch (type) {
      case 'preventive':
        return 'Önleyici Bakım';
      case 'corrective':
        return 'Düzeltici Bakım';
      case 'predictive':
        return 'Kestirimci Bakım';
      default:
        return type;
    }
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case 'critical':
        return 'Kritik';
      case 'high':
        return 'Yüksek';
      case 'normal':
        return 'Normal';
      case 'low':
        return 'Düşük';
      default:
        return priority;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Bekliyor';
      case 'approved':
        return 'Onaylandı';
      case 'in_progress':
        return 'İşlemde';
      case 'completed':
        return 'Tamamlandı';
      case 'cancelled':
        return 'İptal';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}