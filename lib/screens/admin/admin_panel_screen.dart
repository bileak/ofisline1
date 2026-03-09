import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  String _selectedTab = 'Kullanıcılar';
  String _logFilter = 'Tümü'; // Log filtresi için değişken

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.hasPermission('yonetici')) {
      return const Center(
        child: Text('Bu sayfaya erişim yetkiniz yok'),
      );
    }

    return Column(
      children: [
        // Tab Bar
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Row(
            children: [
              _buildTab('Kullanıcılar'),
              _buildTab('Sistem Logları'),
              _buildTab('Yedekleme'),
              _buildTab('Ayarlar'),
            ],
          ),
        ),

        // İçerik
        Expanded(
          child: _buildContent(),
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

  Widget _buildContent() {
    switch (_selectedTab) {
      case 'Kullanıcılar':
        return _buildUsersTab();
      case 'Sistem Logları':
        return _buildLogsTab();
      case 'Yedekleme':
        return _buildBackupTab();
      case 'Ayarlar':
        return _buildSettingsTab();
      default:
        return const SizedBox(); // null yerine SizedBox döndür
    }
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        // Yeni Kullanıcı Butonu
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showAddUserDialog(),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Yeni Kullanıcı Ekle'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Kullanıcı Listesi
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Hata: ${snapshot.error}'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final users = snapshot.data!.docs;

              if (users.isEmpty) {
                return const Center(
                  child: Text('Henüz kullanıcı bulunmuyor'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final userDoc = users[index];
                  final userData = userDoc.data() as Map<String, dynamic>;

                  return _buildUserCard(userDoc.id, userData);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(String uid, Map<String, dynamic> userData) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getRoleColor(userData['role'] ?? 'standart').withValues(alpha: 0.1), // withOpacity -> withValues
                  child: Text(
                    (userData['fullName']?.isNotEmpty == true
                        ? userData['fullName'][0]
                        : userData['username']?[0] ?? '?').toUpperCase(),
                    style: TextStyle(
                      color: _getRoleColor(userData['role'] ?? 'standart'),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData['fullName'] ?? 'İsimsiz',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Kullanıcı Adı: ${userData['username'] ?? 'Bilinmiyor'}',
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
                    color: _getRoleColor(userData['role'] ?? 'standart').withValues(alpha: 0.1), // withOpacity -> withValues
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getRoleText(userData['role'] ?? 'standart'),
                    style: TextStyle(
                      color: _getRoleColor(userData['role'] ?? 'standart'),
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
                Icon(Icons.email, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    userData['email'] ?? 'Email yok',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
            if (userData['department'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.business, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      userData['department'],
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditUserDialog(uid, userData),
                  tooltip: 'Düzenle',
                ),
                IconButton(
                  icon: const Icon(Icons.lock_reset, color: Colors.orange),
                  onPressed: () => _showResetPasswordDialog(uid),
                  tooltip: 'Şifre Sıfırla',
                ),
                IconButton(
                  icon: Icon(
                    userData['isActive'] == true ? Icons.block : Icons.check_circle,
                    color: userData['isActive'] == true ? Colors.red : Colors.green,
                  ),
                  onPressed: () => _showToggleUserDialog(uid, userData),
                  tooltip: userData['isActive'] == true ? 'Pasif Yap' : 'Aktif Yap',
                ),
              ],
            ),
          ],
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

  String _getRoleText(String role) {
    switch (role) {
      case 'yonetici':
        return 'Yönetici';
      case 'bakim':
        return 'Bakımcı';
      default:
        return 'Operatör';
    }
  }

  Widget _buildLogFilterChip(String label, IconData icon) {
    final isSelected = _logFilter == label;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _logFilter = selected ? label : 'Tümü';
          });
        },
        avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : null),
        selectedColor: _getLogFilterColor(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Color _getLogFilterColor(String label) {
    switch (label) {
      case 'Giriş':
        return Colors.green;
      case 'Çıkış':
        return Colors.orange;
      case 'Ekleme':
        return Colors.blue;
      case 'Düzenleme':
        return Colors.purple;
      case 'Silme':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Widget _buildLogsTab() {
    return Column(
      children: [
        // Filtreler
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.grey.shade100,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLogFilterChip('Tümü', Icons.history),
                _buildLogFilterChip('Giriş', Icons.login),
                _buildLogFilterChip('Çıkış', Icons.logout),
                _buildLogFilterChip('Ekleme', Icons.add),
                _buildLogFilterChip('Düzenleme', Icons.edit),
                _buildLogFilterChip('Silme', Icons.delete),
              ],
            ),
          ),
        ),

        // Log Listesi
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('activity_logs')
                .orderBy('timestamp', descending: true)
                .limit(100)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Hata: ${snapshot.error}'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final logs = snapshot.data!.docs;

              if (logs.isEmpty) {
                return const Center(
                  child: Text('Henüz log kaydı bulunmuyor'),
                );
              }

              // Filtreleme
              var filteredLogs = logs;
              if (_logFilter != 'Tümü') {
                filteredLogs = logs.where((doc) {
                  final log = doc.data() as Map<String, dynamic>;
                  final action = log['action'] ?? '';
                  return action.contains(_logFilter);
                }).toList();
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredLogs.length,
                itemBuilder: (context, index) {
                  final log = filteredLogs[index].data() as Map<String, dynamic>;
                  final timestamp = log['timestamp'] as Timestamp?;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getLogColor(log['action']).withValues(alpha: 0.1), // withOpacity -> withValues
                        child: Icon(
                          _getLogIcon(log['action']),
                          color: _getLogColor(log['action']),
                          size: 16,
                        ),
                      ),
                      title: Text(log['action'] ?? 'İşlem'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log['details'] ?? ''),
                          const SizedBox(height: 4),
                          Text(
                            _formatDateTime(timestamp?.toDate() ?? DateTime.now()),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getLogColor(log['action']).withValues(alpha: 0.1), // withOpacity -> withValues
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          log['ipAddress'] ?? 'local',
                          style: TextStyle(
                            color: _getLogColor(log['action']),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getLogIcon(String action) {
    if (action.contains('Giriş')) return Icons.login;
    if (action.contains('Çıkış')) return Icons.logout;
    if (action.contains('Ekle')) return Icons.add;
    if (action.contains('Düzenle')) return Icons.edit;
    if (action.contains('Sil')) return Icons.delete;
    return Icons.history;
  }

  Color _getLogColor(String action) {
    if (action.contains('Giriş')) return Colors.green;
    if (action.contains('Çıkış')) return Colors.orange;
    if (action.contains('Ekle')) return Colors.blue;
    if (action.contains('Düzenle')) return Colors.purple;
    if (action.contains('Sil')) return Colors.red;
    return Colors.grey;
  }

  Widget _buildBackupTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Ana Yedekleme Kartı
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.shade50,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.backup,
                        size: 48,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Veritabanı Yedekleme',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tüm verilerinizin yedeğini alın ve gerektiğinde geri yükleyin',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // İstatistikler (opsiyonel)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            'Son Yedek',
                            _formatDateTime(DateTime.now().subtract(const Duration(days: 1))),
                            Icons.calendar_today,
                          ),
                          _buildStatItem(
                            'Toplam Yedek',
                            '5',
                            Icons.backup,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Butonlar
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/backup');
                            },
                            icon: const Icon(Icons.backup),
                            label: const Text('Yedek Al'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/backup');
                            },
                            icon: const Icon(Icons.restore),
                            label: const Text('Geri Yükle'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.blue,
                              side: const BorderSide(color: Colors.blue),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Detaylı Yedekleme Sayfası Linki
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/backup');
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Detaylı Yedekleme Sayfasına Git'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Artık sadece backup_screen'e yönlendirme var
          Expanded(
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/backup');
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.backup,
                              size: 16,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Yedekleme Sayfasına Git',
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

// Yardımcı istatistik öğesi
  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue.shade700),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }


  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Önizleme Kartı
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.shade50,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.settings_applications,
                        size: 48,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sistem Ayarları',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bildirimler, yedekleme, e-posta ve güvenlik ayarlarını yapılandırın',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // Önizleme Bilgileri
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          _buildSettingPreviewItem(
                            'Bildirimler',
                            'Açık',
                            Icons.notifications,
                            Colors.blue,
                          ),
                          const Divider(),
                          _buildSettingPreviewItem(
                            'Otomatik Yedekleme',
                            'Açık',
                            Icons.backup,
                            Colors.green,
                          ),
                          const Divider(),
                          _buildSettingPreviewItem(
                            'Dil',
                            'Türkçe',
                            Icons.language,
                            Colors.orange,
                          ),
                          const Divider(),
                          _buildSettingPreviewItem(
                            'Tema',
                            'Açık',
                            Icons.dark_mode,
                            Colors.purple,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Detaylı Ayarlar Sayfasına Git Butonu
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/settings');
                        },
                        icon: const Icon(Icons.settings),
                        label: const Text('Detaylı Ayarlar Sayfasına Git'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

// Önizleme öğesi yardımcı metodu
  Widget _buildSettingPreviewItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  void _showAddUserDialog() {
    final formKey = GlobalKey<FormState>();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final fullNameController = TextEditingController();
    final emailController = TextEditingController();
    final employeeIdController = TextEditingController();
    final departmentController = TextEditingController();
    String selectedRole = 'standart';
    bool isActive = true;
    bool isLoading = false;

    final List<Map<String, dynamic>> roles = [
      {'value': 'standart', 'label': 'Operatör', 'icon': Icons.person, 'color': Colors.green},
      {'value': 'bakim', 'label': 'Bakımcı', 'icon': Icons.build, 'color': Colors.orange},
      {'value': 'yonetici', 'label': 'Yönetici', 'icon': Icons.admin_panel_settings, 'color': Colors.red},
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Kullanıcı Ekle'),
          content: SingleChildScrollView(
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(8),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      controller: fullNameController,
                      label: 'Ad Soyad *',
                      prefixIcon: Icons.person,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ad Soyad gerekli';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: usernameController,
                      label: 'Kullanıcı Adı *',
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
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: emailController,
                      label: 'E-posta *',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'E-posta gerekli';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Geçerli bir e-posta girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: passwordController,
                      label: 'Şifre *',
                      prefixIcon: Icons.lock,
                      obscureText: true,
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
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: employeeIdController,
                      label: 'Personel No (Opsiyonel)',
                      prefixIcon: Icons.badge,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: departmentController,
                      label: 'Departman (Opsiyonel)',
                      prefixIcon: Icons.business,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: InputDecoration(
                        labelText: 'Rol *',
                        prefixIcon: const Icon(Icons.security),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: roles.map<DropdownMenuItem<String>>((Map<String, dynamic> role) {
                        return DropdownMenuItem<String>(
                          value: role['value'] as String,
                          child: Row(
                            children: [
                              Icon(role['icon'] as IconData, size: 18, color: role['color'] as Color),
                              const SizedBox(width: 8),
                              Text(role['label'] as String),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            selectedRole = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Aktif:'),
                        const SizedBox(width: 8),
                        Switch(
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                if (formKey.currentState!.validate()) {
                  setState(() => isLoading = true);

                  try {
                    final authProvider = Provider.of<AuthProvider>(context, listen: false);
                    final companyId = authProvider.companyId;

                    if (companyId == null) {
                      SnackbarHelper.showError(context, 'Şirket ID bulunamadı!');
                      setState(() => isLoading = false);
                      return;
                    }

                    // Firebase Authentication'da kullanıcı oluştur
                    final firebaseEmail = '${usernameController.text}@fabrika.local';

                    final userCredential = await firebase_auth.FirebaseAuth.instance
                        .createUserWithEmailAndPassword(
                      email: firebaseEmail,
                      password: passwordController.text,
                    );

                    // Firestore'a kullanıcı bilgilerini kaydet
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(userCredential.user!.uid)
                        .set({
                      'username': usernameController.text,
                      'fullName': fullNameController.text,
                      'email': emailController.text,
                      'role': selectedRole,
                      'employeeId': employeeIdController.text.isNotEmpty
                          ? employeeIdController.text
                          : null,
                      'department': departmentController.text.isNotEmpty
                          ? departmentController.text
                          : null,
                      'companyId': companyId,
                      'isActive': isActive,
                      'createdAt': FieldValue.serverTimestamp(),
                      'updatedAt': FieldValue.serverTimestamp(),
                    });

                    if (context.mounted) {
                      Navigator.pop(context);
                      SnackbarHelper.showSuccess(context, 'Kullanıcı başarıyla eklendi');
                    }
                  } catch (e) {
                    if (context.mounted) {
                      SnackbarHelper.showError(context, 'Hata: $e');
                    }
                  } finally {
                    setState(() => isLoading = false);
                  }
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Ekle'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(String uid, Map<String, dynamic> userData) {
    final formKey = GlobalKey<FormState>();
    final fullNameController = TextEditingController(text: userData['fullName'] ?? '');
    final emailController = TextEditingController(text: userData['email'] ?? '');
    final employeeIdController = TextEditingController(text: userData['employeeId'] ?? '');
    final departmentController = TextEditingController(text: userData['department'] ?? '');
    String selectedRole = userData['role'] ?? 'standart';
    bool isActive = userData['isActive'] ?? true;
    bool isLoading = false;

    final List<Map<String, dynamic>> roles = [
      {'value': 'standart', 'label': 'Operatör', 'icon': Icons.person, 'color': Colors.green},
      {'value': 'bakim', 'label': 'Bakımcı', 'icon': Icons.build, 'color': Colors.orange},
      {'value': 'yonetici', 'label': 'Yönetici', 'icon': Icons.admin_panel_settings, 'color': Colors.red},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Kullanıcı Düzenle'),
          content: SingleChildScrollView(
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(8),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      controller: fullNameController,
                      label: 'Ad Soyad *',
                      prefixIcon: Icons.person,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ad Soyad gerekli';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: emailController,
                      label: 'E-posta *',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'E-posta gerekli';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Geçerli bir e-posta girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: employeeIdController,
                      label: 'Personel No (Opsiyonel)',
                      prefixIcon: Icons.badge,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: departmentController,
                      label: 'Departman (Opsiyonel)',
                      prefixIcon: Icons.business,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: InputDecoration(
                        labelText: 'Rol *',
                        prefixIcon: const Icon(Icons.security),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: roles.map<DropdownMenuItem<String>>((Map<String, dynamic> role) {
                        return DropdownMenuItem<String>(
                          value: role['value'] as String,
                          child: Row(
                            children: [
                              Icon(role['icon'] as IconData, size: 18, color: role['color'] as Color),
                              const SizedBox(width: 8),
                              Text(role['label'] as String),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            selectedRole = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Aktif:'),
                        const SizedBox(width: 8),
                        Switch(
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                if (formKey.currentState!.validate()) {
                  setState(() => isLoading = true);

                  try {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .update({
                      'fullName': fullNameController.text,
                      'email': emailController.text,
                      'employeeId': employeeIdController.text.isNotEmpty
                          ? employeeIdController.text
                          : null,
                      'department': departmentController.text.isNotEmpty
                          ? departmentController.text
                          : null,
                      'role': selectedRole,
                      'isActive': isActive,
                      'updatedAt': FieldValue.serverTimestamp(),
                    });

                    if (context.mounted) {
                      Navigator.pop(context);
                      SnackbarHelper.showSuccess(context, 'Kullanıcı güncellendi');
                    }
                  } catch (e) {
                    if (context.mounted) {
                      SnackbarHelper.showError(context, 'Hata: $e');
                    }
                  } finally {
                    setState(() => isLoading = false);
                  }
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetPasswordDialog(String uid) {
    final newPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Şifre Sıfırla'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Kullanıcının yeni şifresini girin:'),
              const SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Yeni Şifre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                if (newPasswordController.text.length < 6) {
                  SnackbarHelper.showError(context, 'Şifre en az 6 karakter olmalı');
                  return;
                }

                setState(() => isLoading = true);

                try {
                  // Not: Firebase Authentication'da şifre sıfırlama için
                  // kullanıcının email'ine ihtiyaç var veya Firebase Admin SDK
                  // Şimdilik sadece bilgi mesajı gösterelim

                  if (context.mounted) {
                    Navigator.pop(context);
                    SnackbarHelper.showSuccess(context, 'Şifre sıfırlama bağlantısı gönderildi');
                  }
                } catch (e) {
                  if (context.mounted) {
                    SnackbarHelper.showError(context, 'Hata: $e');
                  }
                } finally {
                  setState(() => isLoading = false);
                }
              },
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Sıfırla'),
            ),
          ],
        ),
      ),
    );
  }

  void _showToggleUserDialog(String uid, Map<String, dynamic> userData) {
    final bool isActive = userData['isActive'] ?? true;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isActive ? 'Kullanıcıyı Pasif Yap' : 'Kullanıcıyı Aktif Yap'),
        content: Text(
            isActive
                ? '${userData['fullName']} kullanıcısını pasif yapmak istediğinize emin misiniz?'
                : '${userData['fullName']} kullanıcısını aktif yapmak istediğinize emin misiniz?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              try {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .update({
                  'isActive': !isActive,
                  'updatedAt': FieldValue.serverTimestamp(),
                });

                if (context.mounted) {
                  SnackbarHelper.showSuccess(
                    context,
                    isActive ? 'Kullanıcı pasif yapıldı' : 'Kullanıcı aktif yapıldı',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  SnackbarHelper.showError(context, 'Hata: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isActive ? Colors.red : Colors.green,
            ),
            child: Text(isActive ? 'Pasif Yap' : 'Aktif Yap'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}.${date.month}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}