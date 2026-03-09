import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tool_provider.dart';
import '../../models/models.dart';
import 'tool_assignment_form.dart';
import 'tool_assignment_edit_form.dart';
import 'tool_form.dart';
import 'qr_scanner_screen.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final _searchController = TextEditingController();
  String _selectedTab = 'Aletler';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final toolProvider = Provider.of<ToolProvider>(context, listen: false);
      await toolProvider.loadTools();
      await toolProvider.loadAssignments();
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Veriler yüklenirken hata: $e');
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
    final toolProvider = Provider.of<ToolProvider>(context);

    final canManage = authProvider.hasPermission('bakim');
    final canDelete = authProvider.hasPermission('yonetici');
    final canAssign = authProvider.hasPermission('standart');

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Row(
            children: [
              _buildTab('Aletler'),
              _buildTab('Zimmetler'),
              _buildTab('Zimmet Geçmişi'),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: _selectedTab == 'Aletler'
                        ? 'Alet ara (kod, isim, seri no)...'
                        : 'Zimmet ara...',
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
              if (canManage && _selectedTab == 'Aletler') ...[
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddTool(),
                  icon: const Icon(Icons.add),
                  label: const Text('Alet Ekle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
              ],
              if (_selectedTab == 'Zimmetler' && canAssign) ...[
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _showQRScanner,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('QR ile Zimmetle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
              ],
            ],
          ),
        ),

        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(toolProvider, canManage, canDelete),
        ),
      ],
    );
  }

  Widget _buildTab(String title) {
    final isSelected = _selectedTab == title;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = title;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.blue : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ToolProvider provider, bool canManage, bool canDelete) {
    switch (_selectedTab) {
      case 'Aletler':
        return _buildToolsList(provider.tools, canManage, canDelete);
      case 'Zimmetler':
        return _buildAssignmentsList(provider.assignments, canManage, canDelete);
      case 'Zimmet Geçmişi':
        return _buildHistoryList(provider.assignments, canManage, canDelete);
      default:
        return Container();
    }
  }

  Widget _buildToolsList(List<Tool> tools, bool canManage, bool canDelete) {
    final canAssign = Provider.of<AuthProvider>(context).hasPermission('standart');

    if (tools.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.handyman, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Henüz alet bulunmuyor',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return _buildToolCard(tool, canManage, canDelete, canAssign);
      },
    );
  }

  Widget _buildToolCard(Tool tool, bool canManage, bool canDelete, bool canAssign) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    color: tool.getConditionColor().withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.handyman, color: tool.getConditionColor()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tool.toolName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Kod: ${tool.toolCode}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: tool.getConditionColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tool.getConditionText(),
                    style: TextStyle(
                      color: tool.getConditionColor(),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  tool.location ?? 'Konum belirtilmemiş',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 16),
                Icon(Icons.category, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  tool.category ?? 'Kategori yok',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            if (tool.serialNumber != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.qr_code, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Seri No: ${tool.serialNumber}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canManage)
                  TextButton.icon(
                    onPressed: () => _navigateToEditTool(tool),
                    icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                    label: const Text(
                      'Düzenle',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),

                if (canDelete)
                  TextButton.icon(
                    onPressed: () => _showDeleteToolConfirmation(tool),
                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                    label: const Text(
                      'Sil',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),

                if (canAssign)
                  ElevatedButton.icon(
                    onPressed: () => _navigateToAssignmentWithTool(tool),
                    icon: const Icon(Icons.qr_code_scanner, size: 16),
                    label: const Text('Zimmetle'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(120, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentsList(List<ToolAssignment> assignments, bool canManage, bool canDelete) {
    final activeAssignments = assignments.where((a) => a.status == 'active').toList();

    if (activeAssignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Aktif zimmet bulunmuyor',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: activeAssignments.length,
      itemBuilder: (context, index) {
        final assignment = activeAssignments[index];
        return _buildAssignmentCard(assignment, canManage, canDelete);
      },
    );
  }

  Widget _buildAssignmentCard(ToolAssignment assignment, bool canManage, bool canDelete) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    color: assignment.getStatusColor().withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.handyman, color: assignment.getStatusColor()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assignment.toolName ?? 'Alet',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Zimmet No: ${assignment.id}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: assignment.getStatusColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    assignment.getStatusText(),
                    style: TextStyle(
                      color: assignment.getStatusColor(),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    assignment.assignedToName ?? 'Bilinmiyor',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  'Veriliş: ${_formatDate(assignment.assignmentDate)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (assignment.expectedReturnDate != null) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.event, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Teslim: ${_formatDate(assignment.expectedReturnDate!)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canManage)
                  TextButton.icon(
                    onPressed: () => _navigateToEditAssignment(assignment),
                    icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                    label: const Text(
                      'Düzenle',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),

                if (canDelete)
                  TextButton.icon(
                    onPressed: () => _showDeleteAssignmentConfirmation(assignment),
                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                    label: const Text(
                      'Sil',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),

                if (assignment.status == 'active')
                  ElevatedButton.icon(
                    onPressed: () => _showReturnDialog(assignment),
                    icon: const Icon(Icons.assignment_return, size: 16),
                    label: const Text('Teslim Al'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(100, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList(List<ToolAssignment> assignments, bool canManage, bool canDelete) {
    final history = assignments.where((a) => a.status != 'active').toList();

    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Zimmet geçmişi bulunmuyor',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final assignment = history[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(Icons.history, color: assignment.getStatusColor()),
            title: Text(assignment.toolName ?? 'Alet'),
            subtitle: Text(
              '${assignment.assignedToName} tarafından ${_formatDate(assignment.assignmentDate)} tarihinde alındı',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  assignment.getStatusText(),
                  style: TextStyle(
                    color: assignment.getStatusColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (canDelete) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    onPressed: () => _showDeleteAssignmentConfirmation(assignment),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToEditAssignment(ToolAssignment assignment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ToolAssignmentEditForm(assignment: assignment),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadData();
      }
    });
  }

  void _showDeleteAssignmentConfirmation(ToolAssignment assignment) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Zimmet Kaydını Sil'),
        content: Text('${assignment.toolName} aletinin zimmet kaydını silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (assignment.firestoreId == null) {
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

              final toolProvider = Provider.of<ToolProvider>(context, listen: false);
              bool success = await toolProvider.deleteAssignment(assignment.firestoreId!);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Zimmet kaydı silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadData();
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

  void _showQRScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerScreen(
          onScan: (qrCode) {
            if (kDebugMode) print('✅ QR Kod Okundu: $qrCode');

            final toolProvider = Provider.of<ToolProvider>(context, listen: false);
            final tool = toolProvider.getToolByCode(qrCode);

            if (tool != null) {
              if (kDebugMode) print('✅ Alet bulundu: ${tool.toolName}');

              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ToolAssignmentForm(selectedTool: tool),
                ),
              ).then((value) {
                if (value == true && mounted) { // mounted kontrolü eklendi
                  _loadData();
                }
              });
            } else {
              if (kDebugMode) print('❌ Alet bulunamadı: $qrCode');

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"$qrCode" kodlu alet bulunamadı'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }

  void _navigateToAssignmentWithTool(Tool tool) {
    if (kDebugMode) {
      print('🔄 Zimmet formu açılıyor - Alet: ${tool.toolName} (ID: ${tool.id})');
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ToolAssignmentForm(selectedTool: tool),
      ),
    ).then((value) {
      if (kDebugMode) {
        print('🔄 Zimmet formu kapandı, sonuç: $value');
      }
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadData();
      }
    });
  }

  void _navigateToAddTool() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ToolForm(),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadData();
      }
    });
  }

  void _navigateToEditTool(Tool tool) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ToolForm(existingTool: tool),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadData();
      }
    });
  }

  void _showDeleteToolConfirmation(Tool tool) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Alet Sil'),
        content: Text('${tool.toolName} (${tool.toolCode}) aletini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (tool.firestoreId == null) {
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

              final toolProvider = Provider.of<ToolProvider>(context, listen: false);
              bool success = await toolProvider.deleteTool(tool.firestoreId!);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${tool.toolName} silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadData();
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

  void _showReturnDialog(ToolAssignment assignment) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Alet Teslim Al'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aletin durumunu seçin:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Durum',
                border: OutlineInputBorder(),
              ),
              initialValue: 'good',
              items: const [
                DropdownMenuItem(value: 'new', child: Text('Yeni')),
                DropdownMenuItem(value: 'good', child: Text('İyi')),
                DropdownMenuItem(value: 'fair', child: Text('Orta')),
                DropdownMenuItem(value: 'poor', child: Text('Kötü')),
                DropdownMenuItem(value: 'broken', child: Text('Bozuk')),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Notlar',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext); // dialogContext kullanıldı
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alet teslim alındı')),
                );
              }
            },
            child: const Text('Teslim Al'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}