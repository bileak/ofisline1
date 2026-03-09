import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  static const String _channelId = 'factory_notifications';
  static const String _channelName = 'Fabrika Bildirimleri';
  static const String _channelDescription = 'Fabrika yönetim sistemi bildirimleri';

  // İlk kurulum
  Future<void> initialize() async {
    // Android ayarları
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS ayarları
    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings();

    // Genel ayarlar
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Bildirimleri başlat
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _handleNotificationTap(response.payload!);
        }
      },
    );

    // Android kanal oluştur
    await _createNotificationChannel();

    // Firebase Messaging ayarları
    await _setupFirebaseMessaging();

    // Token'ı al
    await getToken();
  }

  // Android için bildirim kanalı oluştur
  Future<void> _createNotificationChannel() async {
    final AndroidFlutterLocalNotificationsPlugin? android =
    _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );
      await android.createNotificationChannel(channel);
    }
  }

  // Firebase Messaging ayarları
  Future<void> _setupFirebaseMessaging() async {
    // iOS için izin iste
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (kDebugMode) {
      print('📱 İzin durumu: ${settings.authorizationStatus}');
    }

    // Foreground mesajlarını dinle
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('📱 Foreground bildirim alındı: ${message.notification?.title}');
      }
      _showLocalNotification(message);
    });

    // Arkaplandayken bildirime tıklanınca
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('📱 Bildirime tıklandı (arkaplan): ${message.notification?.title}');
      }
      _handleNotificationTap(jsonEncode(message.data));
    });

    // Token yenilendiğinde
    _firebaseMessaging.onTokenRefresh.listen((String token) {
      if (kDebugMode) {
        print('📱 Token yenilendi: $token');
      }
    });

    // İlk token'ı al
    String? token = await _firebaseMessaging.getToken();
    if (kDebugMode) {
      print('📱 FCM Token: $token');
    }
  }

  // Token'ı al
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      if (kDebugMode) print('📱 Token alınamadı: $e');
      return null;
    }
  }

  // Yerel bildirim göster
  Future<void> _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    if (notification == null) return;

    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    DarwinNotificationDetails iosDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  // Bildirime tıklandığında
  void _handleNotificationTap(String payload) {
    if (kDebugMode) {
      print('📱 Bildirime tıklandı: $payload');
    }
  }

  // Test bildirimi gönder
  Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      'Test Bildirimi',
      'Bu bir test bildirimidir',
      details,
      payload: 'test_payload',
    );
  }

  // Token'ı Firestore'a kaydet
  Future<void> saveTokenToFirestore(String userId) async {
    String? token = await getToken();
    if (token != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .set({'fcmToken': token}, SetOptions(merge: true));
      } catch (e) {
        if (kDebugMode) print('📱 Token kaydedilemedi: $e');
      }
    }
  }

  // Token'ı sil
  Future<void> deleteToken(String userId) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'fcmToken': FieldValue.delete()});
    } catch (e) {
      if (kDebugMode) print('📱 Token silinemedi: $e');
    }
  }
}

// Arkaplan mesaj handler'ı
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📱 Arkaplan bildirimi: ${message.messageId}');
}