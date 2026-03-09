import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import 'failure_request_form.dart';
import 'failure_assignment_form.dart';
import 'failure_completion_form.dart';

class FailureRequestsScreen extends StatefulWidget {
  const FailureRequestsScreen({super.key}); // super parameter kullanıldı

  @override
  State<FailureRequestsScreen> createState() => _FailureRequestsScreenState();
}

class _FailureRequestsScreenState extends State<FailureRequestsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Tümü';
  bool _isLoading = false;

  final List<String> _filters = ['Tümü', 'Bekliyor', 'İşlemde', 'Tamamlandı', 'Kritik'];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    final machineProvider = Provider.of<MachineProvider>(context, listen: false);
    await machineProvider.loadFailureRequests();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final machineProvider = Provider.of<MachineProvider>(context);
    final canManage = authProvider.hasPermission('bakim');
    final canDelete = authProvider.hasPermission('yonetici');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Arıza talebi ara...',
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
                  icon: const Icon(Icons.add_alert),
                  label: const Text('Arıza Bildir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              ],
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatsCard(
                  'Bekleyen',
                  machineProvider.getActiveFailureCount().toString(),
                  Colors.orange,
                  Icons.hourglass_empty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatsCard(
                  'Kritik',
                  machineProvider.getCriticalFailureCount().toString(),
                  Colors.red,
                  Icons.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatsCard(
                  'Tamamlanan',
                  machineProvider.failureRequests
                      .where((r) => r.status == 'completed')
                      .length
                      .toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : machineProvider.failureRequests.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aktif arıza talebi bulunmuyor',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddRequest(),
                  icon: const Icon(Icons.add_alert),
                  label: const Text('Arıza Bildir'),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: machineProvider.failureRequests.length,
            itemBuilder: (context, index) {
              final request = machineProvider.failureRequests[index];
              return _buildRequestCard(request, canManage, canDelete);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(FailureRequest request, bool canManage, bool canDelete) {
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
                      color: request.getPriorityColor().withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      request.getPriorityIcon(),
                      color: request.getPriorityColor(),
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
                      color: request.getStatusColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      request.getStatusText(),
                      style: TextStyle(
                        color: request.getStatusColor(),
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
                  Icon(Icons.person, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    request.reportedByName ?? 'Bilinmiyor',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(request.reportedAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (canManage)
                    TextButton.icon(
                      onPressed: () => _navigateToEditRequest(request),
                      icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                      label: const Text(
                        'Düzenle',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),

                  if (canDelete)
                    TextButton.icon(
                      onPressed: () => _showDeleteConfirmation(request),
                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                      label: const Text(
                        'Sil',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  if (canManage && request.status != 'completed') ...[
                    if (request.status == 'pending')
                      TextButton.icon(
                        onPressed: () => _assignRequest(request),
                        icon: const Icon(Icons.person_add, size: 16, color: Colors.orange),
                        label: const Text(
                          'Ata',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    if (request.status == 'in_progress')
                      TextButton.icon(
                        onPressed: () => _completeRequest(request),
                        icon: const Icon(Icons.check_circle, size: 16, color: Colors.green),
                        label: const Text(
                          'Tamamla',
                          style: TextStyle(color: Colors.green),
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

  void _showRequestDetails(BuildContext context, FailureRequest request) {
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
                      color: request.getPriorityColor().withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      request.getPriorityIcon(),
                      color: request.getPriorityColor(),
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
              _buildDetailRow('Arıza Tipi', request.failureType),
              _buildDetailRow('Öncelik', request.getPriorityText()),
              _buildDetailRow('Durum', request.getStatusText()),
              _buildDetailRow('Bildiren', request.reportedByName ?? 'Bilinmiyor'),
              _buildDetailRow('Tarih', _formatDateTime(request.reportedAt)),
              if (request.assignedToName != null)
                _buildDetailRow('Atanan', request.assignedToName!),
              if (request.startedAt != null)
                _buildDetailRow('Başlama', _formatDateTime(request.startedAt!)),
              if (request.completedAt != null)
                _buildDetailRow('Bitiş', _formatDateTime(request.completedAt!)),
              if (request.downtime != null)
                _buildDetailRow('Durma Süresi', '${request.downtime} dakika'),
              const Divider(height: 32),
              const Text(
                'Açıklama:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(request.description),
              if (request.resolutionNotes != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Çözüm Notları:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(request.resolutionNotes!),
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
            width: 100,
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
        builder: (context) => const FailureRequestForm(),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadRequests();
      }
    });
  }

  void _navigateToEditRequest(FailureRequest request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FailureRequestForm(existingRequest: request),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadRequests();
      }
    });
  }

  void _assignRequest(FailureRequest request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FailureAssignmentForm(request: request),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadRequests();
      }
    });
  }

  void _completeRequest(FailureRequest request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FailureCompletionForm(request: request),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadRequests();
      }
    });
  }

  void _showDeleteConfirmation(FailureRequest request) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Arıza Talebini Sil'),
        content: Text('${request.requestNumber} numaralı arıza talebini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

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
              bool success = await machineProvider.deleteFailureRequest(request.firestoreId!);

              // mounted kontrolü eklendi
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

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}.${date.month}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}