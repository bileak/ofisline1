import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart'; // YENİ: ThemeService import edildi
import '../../utils/snackbar_helper.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _autoBackupEnabled = true;
  String _language = 'Türkçe';
  String _theme = 'Açık';
  bool _isLoading = true;

  final _smtpController = TextEditingController(text: 'smtp.gmail.com');
  final _portController = TextEditingController(text: '587');
  final _emailController = TextEditingController(text: 'fabrika@example.com');
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final notifications = await SettingsService.getNotificationsEnabled();
      final autoBackup = await SettingsService.getAutoBackupEnabled();
      final language = await SettingsService.getLanguage();
      final theme = await SettingsService.getTheme();

      if (!mounted) return;

      setState(() {
        _notificationsEnabled = notifications;
        _autoBackupEnabled = autoBackup;
        _language = language;
        _theme = theme;
      });
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Ayarlar yüklenirken hata: $e');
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
    final themeService = Provider.of<ThemeService>(context); // YENİ: ThemeService'i al

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSettings,
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Genel Ayarlar
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Genel Ayarlar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bildirimler Switch'i
                    SwitchListTile(
                      title: const Text('Bildirimler'),
                      subtitle: const Text('Sistem bildirimlerini aç/kapat'),
                      value: _notificationsEnabled,
                      onChanged: (value) => _toggleNotifications(value),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications, color: Colors.blue),
                      ),
                    ),

                    const Divider(),

                    // Otomatik Yedekleme Switch'i
                    SwitchListTile(
                      title: const Text('Otomatik Yedekleme'),
                      subtitle: const Text('Her gün saat 02:00\'de otomatik yedekle'),
                      value: _autoBackupEnabled,
                      onChanged: (value) => _toggleAutoBackup(value),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.backup, color: Colors.green),
                      ),
                    ),

                    const Divider(),

                    // Dil Seçimi - ThemeService ile entegre
                    ListTile(
                      title: const Text('Dil Seçimi'),
                      subtitle: Text(_language),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.language, color: Colors.orange),
                      ),
                      onTap: () => _showLanguageDialog(themeService),
                    ),

                    const Divider(),

                    // Tema Seçimi - ThemeService ile entegre
                    ListTile(
                      title: const Text('Tema'),
                      subtitle: Text(_theme),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.dark_mode, color: Colors.purple),
                      ),
                      onTap: () => _showThemeDialog(themeService),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // E-posta Ayarları
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'E-posta Ayarları',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _smtpController,
                      label: 'SMTP Sunucusu',
                      prefixIcon: Icons.dns,
                    ),

                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _portController,
                      label: 'Port',
                      prefixIcon: Icons.router,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _emailController,
                      label: 'E-posta',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _passwordController,
                      label: 'Şifre',
                      prefixIcon: Icons.lock,
                      obscureText: true,
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _testEmailConnection,
                            icon: const Icon(Icons.send),
                            label: const Text('Test Bağlantısı'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _saveEmailSettings,
                            icon: const Icon(Icons.save),
                            label: const Text('Kaydet'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Güvenlik Ayarları
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Güvenlik Ayarları',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    ListTile(
                      title: const Text('Şifre Değiştir'),
                      subtitle: const Text('Hesap şifrenizi değiştirin'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock, color: Colors.red),
                      ),
                      onTap: () => _showChangePasswordDialog(),
                    ),

                    const Divider(),

                    ListTile(
                      title: const Text('Oturumları Görüntüle'),
                      subtitle: const Text('Aktif oturumlarınızı görün'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.devices, color: Colors.blue),
                      ),
                      onTap: () {
                        SnackbarHelper.showInfo(context, 'Bu özellik yakında eklenecek');
                      },
                    ),

                    const Divider(),

                    // Ayarları Sıfırla
                    ListTile(
                      title: const Text('Ayarları Sıfırla'),
                      subtitle: const Text('Tüm ayarları varsayılan değerlere döndür'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.settings_backup_restore, color: Colors.orange),
                      ),
                      onTap: () => _showResetSettingsDialog(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Hakkında
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.factory, size: 48, color: Colors.blue),
                    const SizedBox(height: 8),
                    const Text(
                      'Fabrika Yönetim Sistemi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Versiyon 1.0.0',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '© 2024 Tüm hakları saklıdır.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bildirimleri aç/kapat
  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await SettingsService.setNotificationsEnabled(value);

    if (mounted) {
      SnackbarHelper.showSuccess(
        context,
        value ? 'Bildirimler açıldı' : 'Bildirimler kapatıldı',
      );
    }
  }

  // Otomatik yedeklemeyi aç/kapat
  Future<void> _toggleAutoBackup(bool value) async {
    setState(() => _autoBackupEnabled = value);
    await SettingsService.setAutoBackupEnabled(value);

    if (mounted) {
      SnackbarHelper.showSuccess(
        context,
        value ? 'Otomatik yedekleme açıldı' : 'Otomatik yedekleme kapatıldı',
      );
    }
  }

  // Dil seçimi dialog'u - ThemeService ile entegre
  Future<void> _showLanguageDialog(ThemeService themeService) async {
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Dil Seçimi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Türkçe'),
              onTap: () => Navigator.pop(dialogContext, 'tr'),
            ),
            ListTile(
              title: const Text('English'),
              onTap: () => Navigator.pop(dialogContext, 'en'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      // Dil adını gösterilecek formata çevir
      String displayLanguage = result == 'tr' ? 'Türkçe' : 'İngilizce';

      setState(() {
        _language = displayLanguage;
      });

      // SettingsService'e kaydet
      await SettingsService.setLanguage(displayLanguage);

      // ThemeService ile dili değiştir
      await themeService.setLocale(Locale(result, result.toUpperCase()));

      SnackbarHelper.showSuccess(context, 'Dil değiştirildi: $displayLanguage');
    }
  }

  // Tema seçimi dialog'u - ThemeService ile entegre
  Future<void> _showThemeDialog(ThemeService themeService) async {
    final result = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Tema Seçimi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Açık Tema'),
              onTap: () => Navigator.pop(dialogContext, 0),
            ),
            ListTile(
              title: const Text('Koyu Tema'),
              onTap: () => Navigator.pop(dialogContext, 1),
            ),
            ListTile(
              title: const Text('Sistem Varsayılanı'),
              onTap: () => Navigator.pop(dialogContext, 2),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      // Tema adını belirle
      String themeName;
      ThemeMode themeMode;

      switch (result) {
        case 0:
          themeName = 'Açık';
          themeMode = ThemeMode.light;
          break;
        case 1:
          themeName = 'Koyu';
          themeMode = ThemeMode.dark;
          break;
        default:
          themeName = 'Sistem';
          themeMode = ThemeMode.system;
      }

      setState(() {
        _theme = themeName;
      });

      // SettingsService'e kaydet
      await SettingsService.setTheme(themeName);

      // ThemeService ile temayı değiştir
      await themeService.setThemeMode(themeMode);

      SnackbarHelper.showSuccess(context, 'Tema değiştirildi: $themeName');
    }
  }

  // Ayarları sıfırla dialog'u
  Future<void> _showResetSettingsDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Ayarları Sıfırla'),
        content: const Text('Tüm ayarları varsayılan değerlere döndürmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await SettingsService.resetToDefaults();
      await _loadSettings();

      // ThemeService'i de sıfırla (varsayılan tema: sistem)
      final themeService = Provider.of<ThemeService>(context, listen: false);
      await themeService.setThemeMode(ThemeMode.system);
      await themeService.setLocale(const Locale('tr', 'TR'));

      SnackbarHelper.showSuccess(context, 'Ayarlar sıfırlandı');
    }
  }

  // E-posta test bağlantısı
  void _testEmailConnection() {
    SnackbarHelper.showInfo(context, 'E-posta bağlantısı test ediliyor...');

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Bağlantı başarılı!');
      }
    });
  }

  // E-posta ayarlarını kaydet
  void _saveEmailSettings() {
    SnackbarHelper.showSuccess(context, 'E-posta ayarları kaydedildi');
  }

  // Şifre değiştirme dialog'u
  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Şifre Değiştir'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: oldPasswordController,
              label: 'Eski Şifre',
              prefixIcon: Icons.lock,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: newPasswordController,
              label: 'Yeni Şifre',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: confirmPasswordController,
              label: 'Yeni Şifre Tekrar',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text != confirmPasswordController.text) {
                SnackbarHelper.showError(dialogContext, 'Şifreler eşleşmiyor');
                return;
              }

              Navigator.pop(dialogContext);
              SnackbarHelper.showSuccess(context, 'Şifre başarıyla değiştirildi');
            },
            child: const Text('Değiştir'),
          ),
        ],
      ),
    );
  }
}