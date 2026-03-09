import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tool_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class ToolAssignmentEditForm extends StatefulWidget {
  final ToolAssignment assignment;

  const ToolAssignmentEditForm({super.key, required this.assignment});

  @override
  State<ToolAssignmentEditForm> createState() => _ToolAssignmentEditFormState();
}

class _ToolAssignmentEditFormState extends State<ToolAssignmentEditForm> {
  final _formKey = GlobalKey<FormState>();
  final _assignmentNotesController = TextEditingController();
  final _returnNotesController = TextEditingController();

  DateTime _assignmentDate = DateTime.now();
  DateTime? _expectedReturnDate;
  DateTime? _actualReturnDate;
  String _conditionAtAssignment = 'good';
  String _conditionAtReturn = 'good';
  String _status = 'active';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _conditionOptions = [
    {'value': 'new', 'label': 'Yeni', 'color': Colors.green},
    {'value': 'good', 'label': 'İyi', 'color': Colors.blue},
    {'value': 'fair', 'label': 'Orta', 'color': Colors.orange},
    {'value': 'poor', 'label': 'Kötü', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _assignmentDate = widget.assignment.assignmentDate;
    _expectedReturnDate = widget.assignment.expectedReturnDate;
    _actualReturnDate = widget.assignment.actualReturnDate;
    _conditionAtAssignment = widget.assignment.conditionAtAssignment ?? 'good';
    _conditionAtReturn = widget.assignment.conditionAtReturn ?? 'good';
    _status = widget.assignment.status;
    _assignmentNotesController.text = widget.assignment.assignmentNotes ?? '';
    _returnNotesController.text = widget.assignment.returnNotes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zimmet Düzenle'),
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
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
                                    widget.assignment.toolName ?? 'Alet',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Zimmet No: ${widget.assignment.id}',
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _assignmentDate,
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
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _expectedReturnDate ?? DateTime.now().add(const Duration(days: 7)),
                            firstDate: _assignmentDate,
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

                      // Veriliş Anındaki Durum
                      const Text(
                        'Veriliş Anındaki Durum',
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
                        label: 'Veriliş Notları',
                        prefixIcon: Icons.note,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),

              // İade Bilgileri (eğer iade edilmişse)
              if (_status == 'returned') ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'İade Bilgileri',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        // İade Tarihi
                        InkWell(
                          onTap: () async {
                            DateTime? date = await FormHelper.selectDate(
                              context,
                              initialDate: _actualReturnDate ?? DateTime.now(),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() {
                                _actualReturnDate = date;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'İade Tarihi',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              prefixIcon: const Icon(Icons.calendar_today),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _actualReturnDate != null
                                      ? '${_actualReturnDate!.day}.${_actualReturnDate!.month}.${_actualReturnDate!.year}'
                                      : 'Tarih seçin',
                                  style: TextStyle(
                                    color: _actualReturnDate != null ? Colors.black : Colors.grey,
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // İade Anındaki Durum
                        const Text(
                          'İade Anındaki Durum',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _conditionOptions.map((option) {
                            bool isSelected = _conditionAtReturn == option['value'];
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _conditionAtReturn = option['value'];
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

                        // İade Notları
                        CustomTextField(
                          controller: _returnNotesController,
                          label: 'İade Notları',
                          prefixIcon: Icons.note,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Güncelle Butonu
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
                    'ZİMMETİ GÜNCELLE',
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

        ToolAssignment updatedAssignment = widget.assignment.copyWith(
          assignmentDate: _assignmentDate,
          expectedReturnDate: _expectedReturnDate,
          actualReturnDate: _actualReturnDate,
          assignmentNotes: _assignmentNotesController.text.isNotEmpty
              ? _assignmentNotesController.text
              : null,
          returnNotes: _returnNotesController.text.isNotEmpty
              ? _returnNotesController.text
              : null,
          conditionAtAssignment: _conditionAtAssignment,
          conditionAtReturn: _conditionAtReturn,
          updatedAt: DateTime.now(),
        );

        bool success = await toolProvider.updateAssignment(updatedAssignment);

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Zimmet kaydı güncellendi'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          if (mounted) {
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
    _assignmentNotesController.dispose();
    _returnNotesController.dispose();
    super.dispose();
  }
}