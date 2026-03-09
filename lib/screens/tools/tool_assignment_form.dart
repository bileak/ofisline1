import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tool_provider.dart';
import '../../models/models.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class ToolAssignmentForm extends StatefulWidget {
  final Tool? selectedTool;

  const ToolAssignmentForm({super.key, this.selectedTool});

  @override
  State<ToolAssignmentForm> createState() => _ToolAssignmentFormState();
}

class _ToolAssignmentFormState extends State<ToolAssignmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _assignmentNotesController = TextEditingController();

  String? _selectedToolId; // int? -> String? olarak değiştirildi
  String? _selectedUserId; // int? -> String? olarak değiştirildi
  DateTime _assignmentDate = DateTime.now();
  DateTime? _expectedReturnDate;
  String _conditionAtAssignment = 'good';
  bool _isLoading = false;

  // Örnek kullanıcı listesi - id'ler String olarak değiştirildi
  final List<Map<String, dynamic>> _users = [
    {'id': '1', 'name': 'Ahmet Yılmaz', 'department': 'Üretim'},
    {'id': '2', 'name': 'Mehmet Demir', 'department': 'Bakım'},
    {'id': '3', 'name': 'Ayşe Kaya', 'department': 'Kalite'},
  ];

  List<Tool> _tools = [];

  final List<Map<String, dynamic>> _conditionOptions = [
    {'value': 'new', 'label': 'Yeni', 'color': Colors.green},
    {'value': 'good', 'label': 'İyi', 'color': Colors.blue},
    {'value': 'fair', 'label': 'Orta', 'color': Colors.orange},
    {'value': 'poor', 'label': 'Kötü', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _loadTools();
    if (widget.selectedTool != null) {
      _selectedToolId = widget.selectedTool!.id.toString(); // int -> String
      if (kDebugMode) {
        print('✅ Seçilen alet: ${widget.selectedTool!.toolName} (ID: $_selectedToolId)');
      }
    }
    _expectedReturnDate = DateTime.now().add(const Duration(days: 7));
  }

  Future<void> _loadTools() async {
    final toolProvider = Provider.of<ToolProvider>(context, listen: false);
    await toolProvider.loadTools();
    if (mounted) {
      setState(() {
        _tools = toolProvider.tools;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alet Zimmetle'),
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
              // Alet Bilgileri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alet Bilgileri',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      if (widget.selectedTool != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.handyman, color: Colors.blue.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.selectedTool!.toolName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Kod: ${widget.selectedTool!.toolCode}',
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        DropdownButtonFormField<String>( // String olarak değiştirildi
                          initialValue: _selectedToolId,
                          decoration: InputDecoration(
                            labelText: 'Alet Seçin *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.handyman),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Alet Seçin'),
                            ),
                            ..._tools.map((Tool tool) {
                              return DropdownMenuItem<String>(
                                value: tool.id.toString(), // String'e çevir
                                child: Text('${tool.toolCode} - ${tool.toolName}'),
                              );
                            }),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Lütfen bir alet seçin';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() {
                              _selectedToolId = value;
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Kullanıcı Seçimi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Zimmetlenecek Kişi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>( // String olarak değiştirildi
                        initialValue: _selectedUserId,
                        decoration: InputDecoration(
                          labelText: 'Kullanıcı Seçin *',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Kullanıcı Seçin'),
                          ),
                          ..._users.map((user) {
                            return DropdownMenuItem<String>(
                              value: user['id'].toString(), // String'e çevir
                              child: Text('${user['name']} (${user['department']})'),
                            );
                          }),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lütfen bir kullanıcı seçin';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedUserId = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Zimmet Detayları
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Zimmet Detayları',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      // Veriliş Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await showDatePicker(
                            context: context,
                            initialDate: _assignmentDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() {
                              _assignmentDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Veriliş Tarihi *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_assignmentDate.day}.${_assignmentDate.month}.${_assignmentDate.year}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Beklenen Teslim Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await showDatePicker(
                            context: context,
                            initialDate: _expectedReturnDate ?? DateTime.now().add(const Duration(days: 7)),
                            firstDate: _assignmentDate,
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() {
                              _expectedReturnDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Beklenen Teslim Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.event),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _expectedReturnDate != null
                                    ? '${_expectedReturnDate!.day}.${_expectedReturnDate!.month}.${_expectedReturnDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _expectedReturnDate != null ? Colors.black : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Alet Durumu
                      const Text(
                        'Aletin Durumu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _conditionOptions.map((option) {
                          bool isSelected = _conditionAtAssignment == option['value'];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _conditionAtAssignment = option['value'];
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (option['color'] as Color).withValues(alpha: 0.2)
                                      : Colors.grey.shade100,
                                  border: Border.all(
                                    color: isSelected ? option['color'] as Color : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  option['label'] as String,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected ? option['color'] as Color : Colors.grey,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Notlar
                      CustomTextField(
                        controller: _assignmentNotesController,
                        label: 'Notlar',
                        prefixIcon: Icons.note,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Zimmetle Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                      : const Text(
                    'ZİMMETLE',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
        final toolProvider = Provider.of<ToolProvider>(context, listen: false);
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        if (authProvider.currentUser?.id == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Kullanıcı bilgisi bulunamadı!');
          }
          setState(() => _isLoading = false);
          return;
        }

        // Seçilen aletin ID'sini belirle (String olarak)
        String toolId = widget.selectedTool?.id.toString() ?? _selectedToolId ?? '';

        if (toolId.isEmpty) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Lütfen bir alet seçin!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (_selectedUserId == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Lütfen bir kullanıcı seçin!');
          }
          setState(() => _isLoading = false);
          return;
        }

        if (kDebugMode) {
          print('📝 Zimmet oluşturuluyor:');
          print('  Alet ID: $toolId');
          print('  Kullanıcı ID: $_selectedUserId');
          print('  Tarih: $_assignmentDate');
        }

        ToolAssignment newAssignment = ToolAssignment(
          toolId: toolId, // String
          assignedTo: _selectedUserId!, // String
          assignedBy: authProvider.currentUser!.id!.toString(), // String
          assignmentDate: _assignmentDate,
          expectedReturnDate: _expectedReturnDate,
          assignmentNotes: _assignmentNotesController.text.isNotEmpty
              ? _assignmentNotesController.text
              : null,
          conditionAtAssignment: _conditionAtAssignment,
          status: 'active',
          createdBy: authProvider.currentUser!.id!.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        bool success = await toolProvider.addAssignment(newAssignment);

        if (success && mounted) {
          String toolName = widget.selectedTool?.toolName ??
              _tools.firstWhere((t) => t.id.toString() == toolId).toolName;
          String userName = _users.firstWhere((u) => u['id'] == _selectedUserId)['name'];

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$toolName aleti, $userName kullanıcısına zimmetlendi.'),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context, true);
        } else {
          if (mounted) {
            SnackbarHelper.showError(context, 'Zimmet eklenemedi!');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Zimmet eklenirken hata: $e');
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
    _assignmentNotesController.dispose();
    super.dispose();
  }
}