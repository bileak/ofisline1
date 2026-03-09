import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../utils/snackbar_helper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _departmentController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'standart';

  // SABİT ŞİRKET ID - TÜM KULLANICILAR AYNI ID İLE KAYDOLACAK
  final String _sabitCompanyId = 'company_123456';

  final List<Map<String, dynamic>> _roles = [
    {'value': 'standart', 'label': 'Operatör', 'icon': Icons.person},
    {'value': 'bakim', 'label': 'Bakım Ekibi', 'icon': Icons.build},
    {'value': 'yonetici', 'label': 'Yönetici', 'icon': Icons.admin_panel_settings},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kayıt Ol'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade600,
              Colors.blue.shade400,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo ve Başlık
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.app_registration,
                            size: 40,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Yeni Hesap Oluştur',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bilgilerinizi girerek kayıt olun',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Ad Soyad
                        CustomTextField(
                          controller: _nameController,
                          label: 'Ad Soyad',
                          prefixIcon: Icons.person,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ad Soyad gerekli';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Kullanıcı Adı
                        CustomTextField(
                          controller: _usernameController,
                          label: 'Kullanıcı Adı',
                          prefixIcon: Icons.person_outline,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kullanıcı adı gerekli';
                            }
                            if (value.length < 3) {
                              return 'Kullanıcı adı en az 3 karakter olmalı';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Şifre
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Şifre',
                          prefixIcon: Icons.lock,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Şifre gerekli';
                            }
                            if (value.length < 6) {
                              return 'Şifre en az 6 karakter olmalı';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Şifre Tekrar
                        CustomTextField(
                          controller: _confirmPasswordController,
                          label: 'Şifre Tekrar',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Şifre tekrarı gerekli';
                            }
                            if (value != _passwordController.text) {
                              return 'Şifreler eşleşmiyor';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Personel No
                        CustomTextField(
                          controller: _employeeIdController,
                          label: 'Personel No (Opsiyonel)',
                          prefixIcon: Icons.badge,
                        ),
                        const SizedBox(height: 16),

                        // Departman
                        CustomTextField(
                          controller: _departmentController,
                          label: 'Departman (Opsiyonel)',
                          prefixIcon: Icons.business,
                        ),
                        const SizedBox(height: 16),

                        // Rol Seçimi
                        DropdownButtonFormField<String>(
                          initialValue: _selectedRole,
                          decoration: InputDecoration(
                            labelText: 'Rol',
                            prefixIcon: const Icon(Icons.security),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _roles.map<DropdownMenuItem<String>>((Map<String, dynamic> role) {
                            return DropdownMenuItem<String>(
                              value: role['value'] as String,
                              child: Row(
                                children: [
                                  Icon(role['icon'] as IconData, size: 18, color: _getRoleColor(role['value'] as String)),
                                  const SizedBox(width: 8),
                                  Text(role['label'] as String),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _selectedRole = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 8),

                        // Rol açıklaması
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getRoleColor(_selectedRole).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info,
                                size: 16,
                                color: _getRoleColor(_selectedRole),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _getRoleDescription(_selectedRole),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getRoleColor(_selectedRole),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Kayıt Ol Butonu
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleRegister,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : const Text(
                              'KAYIT OL',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Giriş yap bağlantısı
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Zaten hesabınız var mı?',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Giriş Yap',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'yonetici':
        return Colors.red;
      case 'bakim':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String _getRoleDescription(String role) {
    switch (role) {
      case 'yonetici':
        return 'Tüm sistem yönetimi, kullanıcı ekleme/silme, raporlar';
      case 'bakim':
        return 'Arıza ve bakım taleplerini görüntüleme, atama, tamamlama';
      default:
        return 'Arıza bildirimi, bakım talebi, zimmet işlemleri';
    }
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        if (kDebugMode) {
          print('📝 Kayıt olunuyor - Şirket ID: $_sabitCompanyId');
        }

        // Kullanıcı oluşturma işlemi - SABİT COMPANY ID İLE
        bool success = await authProvider.register(
          username: _usernameController.text,
          password: _passwordController.text,
          fullName: _nameController.text,
          email: '${_usernameController.text}@fabrika.local',
          role: _selectedRole,
          employeeId: _employeeIdController.text.isNotEmpty ? _employeeIdController.text : null,
          department: _departmentController.text.isNotEmpty ? _departmentController.text : null,
          companyId: _sabitCompanyId,
        );

        if (!mounted) {
          setState(() => _isLoading = false);
          return;
        }

        if (success) {
          if (!mounted) return;

          SnackbarHelper.showSuccess(context, 'Kayıt başarılı! Şimdi giriş yapabilirsiniz.');

          // Başarılı kayıttan sonra otomatik giriş yap
          bool loginSuccess = await authProvider.login(
            _usernameController.text,
            _passwordController.text,
          );

          if (!mounted) return;

          if (loginSuccess) {
            Navigator.pushReplacementNamed(context, '/main');
          } else {
            Navigator.pop(context);
          }
        }
      } catch (e) {
        if (mounted) {
          SnackbarHelper.showError(context, e.toString());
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
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _employeeIdController.dispose();
    _departmentController.dispose();
    super.dispose();
  }
}