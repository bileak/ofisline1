import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../utils/date_helper.dart';

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  // Bildirimleri yükle
  Future<void> loadNotifications() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) print('❌ Kullanıcı girişi yapılmamış');
        return;
      }

      if (kDebugMode) print('📥 Bildirimler yükleniyor - Kullanıcı ID: $userId');

      QuerySnapshot snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      if (kDebugMode) print('📊 ${snapshot.docs.length} bildirim alındı');

      _notifications = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id.hashCode;
        data['firestoreId'] = doc.id;

        if (data['createdAt'] != null) {
          data['createdAt'] = DateHelper.parseDate(data['createdAt']);
        }

        return AppNotification.fromMap(data);
      }).toList();

      _unreadCount = _notifications.where((n) => !n.isRead).length;

      if (kDebugMode) print('✅ ${_notifications.length} bildirim yüklendi, $_unreadCount okunmamış');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Bildirimler yüklenirken hata: $e');
    }
  }

  // Bildirim ekle
  Future<void> addNotification(AppNotification notification) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      Map<String, dynamic> notificationData = notification.toMap();
      notificationData.remove('id');
      notificationData.remove('firestoreId');
      notificationData['userId'] = userId;
      notificationData['createdAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('notifications').add(notificationData);

      if (kDebugMode) print('✅ Bildirim eklendi');
      await loadNotifications();
    } catch (e) {
      if (kDebugMode) print('❌ Bildirim eklenirken hata: $e');
    }
  }

  // Bildirimi okundu olarak işaretle
  Future<void> markAsRead(String firestoreId) async {
    try {
      await _firestore.collection('notifications').doc(firestoreId).update({
        'isRead': 1,
      });

      await loadNotifications();
    } catch (e) {
      if (kDebugMode) print('❌ Bildirim okundu işaretlenirken hata: $e');
    }
  }

  // Tüm bildirimleri okundu olarak işaretle
  Future<void> markAllAsRead() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      QuerySnapshot snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: 0)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.update({'isRead': 1});
      }

      await loadNotifications();
    } catch (e) {
      if (kDebugMode) print('❌ Tüm bildirimler okundu işaretlenirken hata: $e');
    }
  }

  // Bildirim sil
  Future<bool> deleteNotification(String firestoreId) async {
    try {
      await _firestore.collection('notifications').doc(firestoreId).delete();
      await loadNotifications();
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Bildirim silinirken hata: $e');
      return false;
    }
  }

  // Sistem bildirimi oluştur
  Future<void> createSystemNotification({
    required String title,
    required String message,
    required String type,
    String priority = 'normal',
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final notification = AppNotification(
      userId: userId,
      title: title,
      message: message,
      type: type,
      priority: priority,
      createdAt: DateTime.now(),
    );

    await addNotification(notification);
  }
}