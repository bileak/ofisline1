import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/machine_document_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart'; // Machine burada tanımlı
import '../../models/machine_document.dart';
import '../../utils/snackbar_helper.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class MachineDocumentsScreen extends StatefulWidget {
  const MachineDocumentsScreen({super.key});

  @override
  State<MachineDocumentsScreen> createState() => _MachineDocumentsScreenState();
}

class _MachineDocumentsScreenState extends State<MachineDocumentsScreen> {
  String? _selectedMachineId;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    final machineProvider = Provider.of<MachineProvider>(context, listen: false);
    await machineProvider.loadMachines();

    final docProvider = Provider.of<MachineDocumentProvider>(context, listen: false);
    await docProvider.loadDocuments();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final machineProvider = Provider.of<MachineProvider>(context);
    final docProvider = Provider.of<MachineDocumentProvider>(context);

    // Sadece yöneticiler erişebilir
    if (!authProvider.hasPermission('yonetici')) {
      return const Center(
        child: Text('Bu sayfaya erişim yetkiniz yok'),
      );
    }

    final documents = _selectedMachineId == null
        ? docProvider.documents
        : docProvider.getDocumentsByMachine(_selectedMachineId!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Makine Dökümanları'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: Column(
        children: [
          // Makine Seçici
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Makine Seçimi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedMachineId,
                      decoration: InputDecoration(
                        hintText: 'Tüm Makineler',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Tüm Makineler'),
                        ),
                        ...machineProvider.machines.map((Machine machine) {
                          return DropdownMenuItem(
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
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _pickAndUploadFile,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Yeni Döküman Yükle'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Döküman Listesi
          Expanded(
            child: _isUploading
                ? const Center(child: CircularProgressIndicator())
                : documents.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Henüz döküman yok',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              itemBuilder: (context, index) {
                final doc = documents[index];
                return _buildDocumentCard(doc);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(MachineDocument doc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: doc.getFileColor().withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            doc.getFileIcon(),
            color: doc.getFileColor(),
          ),
        ),
        title: Text(doc.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(doc.fileName),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  _formatDate(doc.uploadedAt),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 12),
                Icon(Icons.sd_storage, size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  doc.getFileSizeText(),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility, color: Colors.blue),
              onPressed: () => _viewDocument(doc),
              tooltip: 'Görüntüle',
            ),
            IconButton(
              icon: const Icon(Icons.download, color: Colors.green),
              onPressed: () => _downloadDocument(doc),
              tooltip: 'İndir',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteConfirmation(doc),
              tooltip: 'Sil',
            ),
          ],
        ),
        onTap: () => _viewDocument(doc),
      ),
    );
  }

  Future<void> _pickAndUploadFile() async {
    if (_selectedMachineId == null) {
      SnackbarHelper.showError(context, 'Lütfen önce bir makine seçin');
      return;
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'mov', 'pdf', 'doc', 'docx', 'xls', 'xlsx'],
        allowMultiple: false,
      );

      if (result != null) {
        setState(() => _isUploading = true);

        File file = File(result.files.single.path!);
        String fileName = result.files.single.name;
        String fileType = _getFileType(fileName);

        // Başlık için dialog göster
        final titleController = TextEditingController(text: fileName);
        final descriptionController = TextEditingController();

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) => AlertDialog(
            title: const Text('Döküman Bilgileri'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Başlık',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama (Opsiyonel)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('İptal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Yükle'),
              ),
            ],
          ),
        );

        if (!mounted) return;

        if (confirmed == true) {
          final docProvider = Provider.of<MachineDocumentProvider>(context, listen: false);

          bool success = await docProvider.uploadDocument(
            file: file,
            machineId: _selectedMachineId!,
            title: titleController.text,
            description: descriptionController.text.isNotEmpty ? descriptionController.text : null,
            fileType: fileType,
          );

          if (success && mounted) {
            SnackbarHelper.showSuccess(context, 'Döküman başarıyla yüklendi');
            await _loadData();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'Dosya yüklenirken hata: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  String _getFileType(String fileName) {
    String ext = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext)) return 'image';
    if (['mp4', 'mov', 'avi', 'mkv'].contains(ext)) return 'video';
    if (ext == 'pdf') return 'pdf';
    if (['doc', 'docx'].contains(ext)) return 'doc';
    if (['xls', 'xlsx'].contains(ext)) return 'xls';
    return 'other';
  }

  Future<void> _viewDocument(MachineDocument doc) async {
    if (doc.fileType == 'image' || doc.fileType == 'video') {
      if (!mounted) return;
      _showMediaViewer(doc);
    } else {
      await _downloadDocument(doc);
    }
  }

  void _showMediaViewer(MachineDocument doc) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        child: Container(
          width: 800,
          height: 600,
          child: Column(
            children: [
              AppBar(
                title: Text(doc.title),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: doc.fileType == 'image'
                      ? Image.network(doc.fileUrl, fit: BoxFit.contain)
                      : const Text('Video oynatıcı burada olacak'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadDocument(MachineDocument doc) async {
    try {
      final docProvider = Provider.of<MachineDocumentProvider>(context, listen: false);
      final file = await docProvider.downloadDocument(doc);

      if (file != null && mounted) {
        SnackbarHelper.showSuccess(context, 'Dosya indirildi: ${file.path}');
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'İndirme hatası: $e');
      }
    }
  }

  void _showDeleteConfirmation(MachineDocument doc) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Dökümanı Sil'),
        content: Text('"${doc.title}" dökümanını silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              final docProvider = Provider.of<MachineDocumentProvider>(context, listen: false);
              bool success = await docProvider.deleteDocument(doc.firestoreId!, doc.fileUrl);

              if (success && mounted) {
                SnackbarHelper.showSuccess(context, 'Döküman silindi');
                await _loadData();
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