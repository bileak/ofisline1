import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/machine_provider.dart';
import '../providers/tool_provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/notification_provider.dart'; // YENİ: NotificationProvider import edildi
import '../widgets/role_based_drawer.dart';
import 'dashboard/dashboard_screen.dart';
import 'machines/machines_screen.dart';
import 'failure_requests/failure_requests_screen.dart';
import 'maintenance/maintenance_requests_screen.dart';
import 'tools/tools_screen.dart';
import 'sensors/sensors_screen.dart';
import 'reports/reports_screen.dart';
import 'admin/admin_panel_screen.dart';
import 'admin/machine_documents_screen.dart';
import 'admin/settings_screen.dart';
import 'failure_requests/failure_request_form.dart';
import 'tools/tool_assignment_form.dart';
import 'machines/machine_form.dart';
import 'sensors/sensor_form.dart';
import 'maintenance/maintenance_request_form.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
    _loadNotifications();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;

    try {
      final machineProvider = Provider.of<MachineProvider>(context, listen: false);
      final toolProvider = Provider.of<ToolProvider>(context, listen: false);
      final sensorProvider = Provider.of<SensorProvider>(context, listen: false);

      await Future.wait([
        machineProvider.loadMachines(),
        machineProvider.loadFailureRequests(),
        machineProvider.loadMaintenanceRequests(),
        toolProvider.loadTools(),
        toolProvider.loadAssignments(),
        sensorProvider.loadSensors(),
      ]);

      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('✅ Tüm veriler başarıyla yüklendi');
        }
      }
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('❌ Veriler yüklenirken hata: $e');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;

    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    await notificationProvider.loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Veriler yükleniyor...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevation: 2,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(child: _buildRoleBadge()),
          ),
          _buildUserInfo(),

          // Bildirim ikonu - Consumer ile gerçek bildirim sayısını göster
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifications').then((_) {
                        // Bildirimler sayfasından dönünce yenile
                        notificationProvider.loadNotifications();
                      });
                    },
                    tooltip: 'Bildirimler',
                  ),
                  if (notificationProvider.unreadCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${notificationProvider.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            onPressed: () => _handleLogout(),
            tooltip: 'Çıkış Yap',
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: RoleBasedDrawer(
        userRole: user?.role ?? 'standart',
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          Navigator.pop(context);
        },
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildRoleBadge() {
    final authProvider = Provider.of<AuthProvider>(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: authProvider.getRoleColor().withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: authProvider.getRoleColor().withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: authProvider.getRoleColor(),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            authProvider.getRoleName(),
            style: TextStyle(
              color: authProvider.getRoleColor(),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: authProvider.getRoleColor().withValues(alpha: 0.2),
            child: Text(
              user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
              style: TextStyle(
                color: authProvider.getRoleColor(),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.fullName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Text(
                '@${user.username}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const MachinesScreen();
      case 2:
        return const FailureRequestsScreen();
      case 3:
        return const MaintenanceRequestsScreen();
      case 4:
        return const ToolsScreen();
      case 5:
        return const SensorsScreen();
      case 6:
        return const ReportsScreen();
      case 7:
        return const MachineDocumentsScreen();
      case 8:
        return const AdminPanelScreen();
      case 9:
        return const SettingsScreen();
      default:
        return const DashboardScreen();
    }
  }

  Widget? _buildFloatingActionButton() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (_selectedIndex == 2 && authProvider.hasPermission('standart')) {
      return FloatingActionButton.extended(
        onPressed: _navigateToFailureRequestForm,
        icon: const Icon(Icons.add_alert),
        label: const Text('Arıza Bildir'),
        backgroundColor: Colors.orange,
      );
    } else if (_selectedIndex == 3 && authProvider.hasPermission('standart')) {
      return FloatingActionButton.extended(
        onPressed: _navigateToMaintenanceRequestForm,
        icon: const Icon(Icons.build),
        label: const Text('Bakım Talep Et'),
        backgroundColor: Colors.blue,
      );
    } else if (_selectedIndex == 4 && authProvider.hasPermission('standart')) {
      return FloatingActionButton.extended(
        onPressed: _navigateToToolAssignment,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Zimmetle'),
        backgroundColor: Colors.blue,
      );
    } else if (_selectedIndex == 1 && authProvider.hasPermission('bakim')) {
      return FloatingActionButton.extended(
        onPressed: _navigateToAddMachine,
        icon: const Icon(Icons.add),
        label: const Text('Makine Ekle'),
        backgroundColor: Colors.green,
      );
    } else if (_selectedIndex == 5 && authProvider.hasPermission('yonetici')) {
      return FloatingActionButton.extended(
        onPressed: _navigateToAddSensor,
        icon: const Icon(Icons.sensors),
        label: const Text('Sensör Ekle'),
        backgroundColor: Colors.green,
      );
    }

    return null;
  }

  String _getAppBarTitle() {
    const titles = [
      'Dashboard',
      'Makineler',
      'Arıza Talepleri',
      'Bakım Talepleri',
      'El Aletleri',
      'Sensörler',
      'Raporlar',
      'Makine Dökümanları',
      'Yönetim Paneli',
      'Ayarlar',
    ];
    return titles[_selectedIndex];
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Oturumunuzu sonlandırmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    // Yükleniyor dialogunu göster
    BuildContext? loadingContext;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        loadingContext = dialogContext;
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();

      if (!mounted) return;

      // Yükleniyor dialogunu kapat
      if (loadingContext != null) {
        Navigator.pop(loadingContext!);
      }

      // Login sayfasına yönlendir
      Navigator.pushReplacementNamed(context, '/login');

    } catch (e) {
      if (!mounted) return;

      // Yükleniyor dialogunu kapat
      if (loadingContext != null) {
        Navigator.pop(loadingContext!);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Çıkış yapılırken hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToFailureRequestForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FailureRequestForm()),
    ).then((value) {
      if (value == true && mounted) {
        Provider.of<MachineProvider>(context, listen: false).loadFailureRequests();
      }
    });
  }

  void _navigateToMaintenanceRequestForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MaintenanceRequestForm()),
    ).then((value) {
      if (value == true && mounted) {
        Provider.of<MachineProvider>(context, listen: false).loadMaintenanceRequests();
      }
    });
  }

  void _navigateToToolAssignment() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ToolAssignmentForm()),
    ).then((value) {
      if (value == true && mounted) {
        Provider.of<ToolProvider>(context, listen: false).loadAssignments();
      }
    });
  }

  void _navigateToAddMachine() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MachineForm()),
    ).then((value) {
      if (value == true && mounted) {
        Provider.of<MachineProvider>(context, listen: false).loadMachines();
      }
    });
  }

  void _navigateToAddSensor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SensorForm()),
    ).then((value) {
      if (value == true && mounted) {
        Provider.of<SensorProvider>(context, listen: false).loadSensors();
      }
    });
  }
}