import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tool_provider.dart';
import '../../models/models.dart';
import '../../utils/form_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';

class ToolForm extends StatefulWidget {
  final Tool? existingTool;

  const ToolForm({super.key, this.existingTool});

  @override
  State<ToolForm> createState() => _ToolFormState();
}

class _ToolFormState extends State<ToolForm> {
  final _formKey = GlobalKey<FormState>();
  final _toolCodeController = TextEditingController();
  final _toolNameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _purchaseDate;
  DateTime? _lastInventoryDate;
  String _currentCondition = 'good';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _conditionOptions = [
    {'value': 'new', 'label': 'Yeni', 'color': Colors.green, 'icon': Icons.fiber_new},
    {'value': 'good', 'label': 'İyi', 'color': Colors.blue, 'icon': Icons.thumb_up},
    {'value': 'fair', 'label': 'Orta', 'color': Colors.orange, 'icon': Icons.thumbs_up_down},
    {'value': 'poor', 'label': 'Kötü', 'color': Colors.deepOrange, 'icon': Icons.thumb_down},
    {'value': 'broken', 'label': 'Bozuk', 'color': Colors.red, 'icon': Icons.build},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingTool != null) {
      // Düzenleme modu
      _toolCodeController.text = widget.existingTool!.toolCode;
      _toolNameController.text = widget.existingTool!.toolName;
      _categoryController.text = widget.existingTool!.category ?? '';
      _brandController.text = widget.existingTool!.brand ?? '';
      _modelController.text = widget.existingTool!.model ?? '';
      _serialNumberController.text = widget.existingTool!.serialNumber ?? '';
      _purchasePriceController.text = widget.existingTool!.purchasePrice?.toString() ?? '';
      _locationController.text = widget.existingTool!.location ?? '';
      _notesController.text = widget.existingTool!.notes ?? '';
      _purchaseDate = widget.existingTool!.purchaseDate;
      _lastInventoryDate = widget.existingTool!.lastInventoryDate;
      _currentCondition = widget.existingTool!.currentCondition;
    }
  }

  @override
  Widget build(BuildContext context) {
    // authProvider'ı build'den kaldırdık, sadece _submitForm'da kullanılacak
    final isEditing = widget.existingTool != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Alet Düzenle' : 'Yeni Alet Ekle'),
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
              // Temel Bilgiler
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Temel Bilgiler',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Alet Kodu
                      CustomTextField(
                        controller: _toolCodeController,
                        label: 'Alet Kodu *',
                        prefixIcon: Icons.qr_code,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Alet kodu gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Alet Adı
                      CustomTextField(
                        controller: _toolNameController,
                        label: 'Alet Adı *',
                        prefixIcon: Icons.handyman,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Alet adı gerekli';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Kategori
                      CustomTextField(
                        controller: _categoryController,
                        label: 'Kategori',
                        prefixIcon: Icons.category,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Marka ve Model
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Marka ve Model',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Marka
                      CustomTextField(
                        controller: _brandController,
                        label: 'Marka',
                        prefixIcon: Icons.branding_watermark,
                      ),
                      const SizedBox(height: 16),

                      // Model
                      CustomTextField(
                        controller: _modelController,
                        label: 'Model',
                        prefixIcon: Icons.model_training,
                      ),
                      const SizedBox(height: 16),

                      // Seri No
                      CustomTextField(
                        controller: _serialNumberController,
                        label: 'Seri No',
                        prefixIcon: Icons.numbers,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Satın Alma Bilgileri
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Satın Alma Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Satın Alma Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _purchaseDate ?? DateTime.now(),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _purchaseDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Satın Alma Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _purchaseDate != null
                                    ? '${_purchaseDate!.day}.${_purchaseDate!.month}.${_purchaseDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _purchaseDate != null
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

                      // Satın Alma Fiyatı
                      CustomTextField(
                        controller: _purchasePriceController,
                        label: 'Satın Alma Fiyatı',
                        prefixIcon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Durum ve Konum
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Durum ve Konum',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Alet Durumu
                      const Text(
                        'Alet Durumu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _conditionOptions.map((option) {
                          bool isSelected = _currentCondition == option['value'];
                          return FilterChip(
                            label: Text(option['label']),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _currentCondition = option['value'];
                              });
                            },
                            backgroundColor: Colors.grey.shade100,
                            selectedColor: (option['color'] as Color).withValues(alpha: 0.2),
                            checkmarkColor: option['color'],
                            labelStyle: TextStyle(
                              color: isSelected ? option['color'] : Colors.black,
                            ),
                            avatar: Icon(
                              option['icon'],
                              color: isSelected ? option['color'] : Colors.grey,
                              size: 18,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Konum
                      CustomTextField(
                        controller: _locationController,
                        label: 'Konum',
                        prefixIcon: Icons.location_on,
                      ),
                      const SizedBox(height: 16),

                      // Son Sayım Tarihi
                      InkWell(
                        onTap: () async {
                          DateTime? date = await FormHelper.selectDate(
                            context,
                            initialDate: _lastInventoryDate ?? DateTime.now(),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _lastInventoryDate = date;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Son Sayım Tarihi',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.inventory),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _lastInventoryDate != null
                                    ? '${_lastInventoryDate!.day}.${_lastInventoryDate!.month}.${_lastInventoryDate!.year}'
                                    : 'Tarih seçin',
                                style: TextStyle(
                                  color: _lastInventoryDate != null
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Notlar
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notlar',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: _notesController,
                        label: 'Notlar',
                        prefixIcon: Icons.note,
                        maxLines: 3,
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
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                      : Text(
                    isEditing ? 'GÜNCELLE' : 'ALET EKLE',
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
        final toolProvider = Provider.of<ToolProvider>(context, listen: false);
        // AuthProvider'ı burada alıyoruz
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Kullanıcı kontrolü
        if (authProvider.currentUser?.id == null) {
          if (mounted) {
            SnackbarHelper.showError(context, 'Kullanıcı bilgisi bulunamadı!');
          }
          setState(() => _isLoading = false);
          return;
        }

        // Fiyat parse et
        double? purchasePrice;
        if (_purchasePriceController.text.isNotEmpty) {
          purchasePrice = double.tryParse(_purchasePriceController.text);
        }

        if (widget.existingTool == null) {
          // Yeni alet
          Tool newTool = Tool(
            toolCode: _toolCodeController.text,
            toolName: _toolNameController.text,
            category: _categoryController.text.isNotEmpty ? _categoryController.text : null,
            brand: _brandController.text.isNotEmpty ? _brandController.text : null,
            model: _modelController.text.isNotEmpty ? _modelController.text : null,
            serialNumber: _serialNumberController.text.isNotEmpty ? _serialNumberController.text : null,
            purchaseDate: _purchaseDate,
            purchasePrice: purchasePrice,
            currentCondition: _currentCondition,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            lastInventoryDate: _lastInventoryDate,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            createdBy: authProvider.currentUser!.id!.toString(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (kDebugMode) {
            print('📤 Yeni alet: ${newTool.toMap()}');
          }

          bool success = await toolProvider.addTool(newTool);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Alet başarıyla eklendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          } else if (mounted) {
            SnackbarHelper.showError(context, 'Alet eklenemedi!');
          }
        } else {
          // Mevcut aleti güncelle
          Tool updatedTool = widget.existingTool!.copyWith(
            toolCode: _toolCodeController.text,
            toolName: _toolNameController.text,
            category: _categoryController.text.isNotEmpty ? _categoryController.text : null,
            brand: _brandController.text.isNotEmpty ? _brandController.text : null,
            model: _modelController.text.isNotEmpty ? _modelController.text : null,
            serialNumber: _serialNumberController.text.isNotEmpty ? _serialNumberController.text : null,
            purchaseDate: _purchaseDate,
            purchasePrice: purchasePrice,
            currentCondition: _currentCondition,
            location: _locationController.text.isNotEmpty ? _locationController.text : null,
            lastInventoryDate: _lastInventoryDate,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            updatedAt: DateTime.now(),
          );

          bool success = await toolProvider.updateTool(updatedTool);

          if (success && mounted) {
            FormHelper.showSuccessDialog(
              context,
              message: 'Alet güncellendi.',
              onOk: () {
                Navigator.pop(context, true);
              },
            );
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Hata: $e');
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
    _toolCodeController.dispose();
    _toolNameController.dispose();
    _categoryController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialNumberController.dispose();
    _purchasePriceController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}