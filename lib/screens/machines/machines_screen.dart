import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import 'machine_form.dart';

class MachinesScreen extends StatefulWidget {
  const MachinesScreen({super.key});

  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Tümü';
  bool _isLoading = false;

  final List<String> _filters = ['Tümü', 'Aktif', 'Bakımda', 'Arızalı', 'Pasif'];

  @override
  void initState() {
    super.initState();
    _loadMachines();
  }

  Future<void> _loadMachines() async {
    if (!mounted) return; // Başlangıçta mounted kontrolü
    setState(() => _isLoading = true);

    try {
      final machineProvider = Provider.of<MachineProvider>(context, listen: false);
      await machineProvider.loadMachines();

      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Makineler yüklendi, sayı: ${machineProvider.machines.length}');
        }
      }
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Makineler yüklenirken hata: $e');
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
    final canEdit = authProvider.hasPermission('bakim');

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
                    hintText: 'Makine ara (kod, isim, model)...',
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
              if (canEdit) ...[
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddMachine(),
                  icon: const Icon(Icons.add),
                  label: const Text('Makine Ekle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Makine Listesi
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : machineProvider.machines.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.precision_manufacturing,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz makine bulunmuyor',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _navigateToAddMachine(),
                    icon: const Icon(Icons.add),
                    label: const Text('Makine Ekle'),
                  ),
                ],
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: machineProvider.machines.length,
            itemBuilder: (context, index) {
              final machine = machineProvider.machines[index];
              return _buildMachineCard(machine, canEdit);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMachineCard(Machine machine, bool canEdit) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showMachineDetails(context, machine),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: machine.getStatusColor(),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.machineName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Kod: ${machine.machineCode}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(width: 16),
                            if (machine.model != null)
                              Text(
                                'Model: ${machine.model}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: machine.getStatusColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      machine.getStatusText(),
                      style: TextStyle(
                        color: machine.getStatusColor(),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    machine.location ?? 'Konum belirtilmemiş',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(width: 24),
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    machine.lastMaintenanceDate != null
                        ? 'Son Bakım: ${_formatDate(machine.lastMaintenanceDate!)}'
                        : 'Bakım kaydı yok',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              if (canEdit) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _showEditMachineDialog(context, machine),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Düzenle'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => _showDeleteMachineDialog(context, machine),
                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                      label: const Text(
                        'Sil',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showMachineDetails(BuildContext context, Machine machine) {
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
                    width: 8,
                    height: 50,
                    decoration: BoxDecoration(
                      color: machine.getStatusColor(),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.machineName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Kod: ${machine.machineCode}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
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
              _buildDetailRow('Tip', machine.machineType ?? 'Belirtilmemiş'),
              _buildDetailRow('Model', machine.model ?? 'Belirtilmemiş'),
              _buildDetailRow('Seri No', machine.serialNumber ?? 'Belirtilmemiş'),
              _buildDetailRow('Üretici', machine.manufacturer ?? 'Belirtilmemiş'),
              _buildDetailRow('Konum', machine.location ?? 'Belirtilmemiş'),
              _buildDetailRow(
                'Kurulum Tarihi',
                machine.installationDate != null
                    ? _formatDate(machine.installationDate!)
                    : 'Belirtilmemiş',
              ),
              _buildDetailRow(
                'Son Bakım',
                machine.lastMaintenanceDate != null
                    ? _formatDate(machine.lastMaintenanceDate!)
                    : 'Yapılmamış',
              ),
              _buildDetailRow(
                'Sonraki Bakım',
                machine.nextMaintenanceDate != null
                    ? _formatDate(machine.nextMaintenanceDate!)
                    : 'Planlanmamış',
              ),
              if (machine.notes != null && machine.notes!.isNotEmpty) ...[
                const Divider(height: 32),
                const Text(
                  'Notlar:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(machine.notes!),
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

  void _navigateToAddMachine() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MachineForm(),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadMachines();
      }
    });
  }

  void _showEditMachineDialog(BuildContext context, Machine machine) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MachineForm(existingMachine: machine),
      ),
    ).then((value) {
      // mounted kontrolü eklendi
      if (value == true && mounted) {
        _loadMachines();
      }
    });
  }

  void _showDeleteMachineDialog(BuildContext context, Machine machine) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Makine Sil'),
        content: Text('${machine.machineName} kodlu makineyi silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Dialog'u kapat - dialogContext kullanıldı

              if (machine.firestoreId == null) {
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
              bool success = await machineProvider.deleteMachine(machine.firestoreId!);

              // mounted kontrolü eklendi
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${machine.machineName} silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadMachines();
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
}