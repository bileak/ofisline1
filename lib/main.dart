import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:io';
import 'providers/auth_provider.dart';
import 'providers/machine_provider.dart';
import 'providers/tool_provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/machine_document_provider.dart';
import 'services/theme_service.dart';
import 'services/notification_service.dart'; // AKTİF
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/admin/backup_screen.dart';
import 'screens/admin/settings_screen.dart';
import 'screens/admin/machine_documents_screen.dart';
import 'screens/failure_requests/failure_request_form.dart';
import 'screens/machines/machine_form.dart';
import 'screens/tools/tool_assignment_form.dart';
import 'screens/sensors/sensor_form.dart';
import 'screens/maintenance/maintenance_request_form.dart';
import 'utils/theme.dart';
import 'firebase_options.dart';

// Arkaplan mesaj handler'ı
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📱 Arkaplan bildirimi: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Arkaplan mesaj handler'ını ayarla
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Bildirim servisini başlat
    await NotificationService().initialize();

    if (kDebugMode) {
      print('Firebase başarıyla başlatıldı');
    }
  } catch (e) {
    if (kDebugMode) {
      print('Firebase başlatma hatası: $e');
    }
  }

  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(1280, 800),
      minimumSize: Size(1024, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MachineProvider()),
        ChangeNotifierProvider(create: (_) => ToolProvider()),
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => MachineDocumentProvider()),
        ChangeNotifierProvider(create: (_) => ThemeService()),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          return MaterialApp(
            title: 'Fabrika Yönetim Sistemi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.themeMode,
            locale: themeService.locale,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('tr', 'TR'),
              Locale('en', 'US'),
            ],
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/main': (context) => const MainScreen(),
              '/notifications': (context) => const NotificationsScreen(),
              '/backup': (context) => const BackupScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/machine_documents': (context) => const MachineDocumentsScreen(),
              '/failure_request_form': (context) => const FailureRequestForm(),
              '/machine_form': (context) => const MachineForm(),
              '/tool_assignment_form': (context) => const ToolAssignmentForm(),
              '/sensor_form': (context) => const SensorForm(),
              '/maintenance_request_form': (context) => const MaintenanceRequestForm(),
            },
          );
        },
      ),
    );
  }
}