import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/notification_service.dart'; // YENİ: NotificationService import edildi

class AuthProvider extends ChangeNotifier {
  firebase_auth.User? _firebaseUser;
  AppUser? _appUser;
  String? _companyId; // Şirket ID'si için yeni alan

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AppUser? get currentUser => _appUser;
  bool get isLoggedIn => _firebaseUser != null;
  String? get companyId => _companyId; // Şirket ID'sini getir

  AuthProvider() {
    // Firebase auth state değişikliklerini dinle
    _auth.authStateChanges().listen((firebase_auth.User? user) async {
      if (kDebugMode) {
        print('Auth state changed: ${user?.uid}');
      }
      if (user != null) {
        _firebaseUser = user;
        await _loadUserData(user.uid);
        await _loadCompanyId(user.uid); // Şirket ID'sini yükle
        await _saveSession();
        await _saveFcmToken(user.uid); // YENİ: FCM token'ı kaydet
      } else {
        if (kDebugMode) {
          print('Kullanıcı çıkış yaptı veya oturum yok');
        }
        _firebaseUser = null;
        _appUser = null;
        _companyId = null;
        await _clearSession();
      }
      notifyListeners();
    });

    // Uygulama başlarken mevcut kullanıcıyı kontrol et
    _checkCurrentUser();
  }

  // Mevcut kullanıcıyı kontrol et
  Future<void> _checkCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if (kDebugMode) {
          print('Mevcut kullanıcı bulundu: ${user.uid}');
        }
        _firebaseUser = user;
        await _loadUserData(user.uid);
        await _loadCompanyId(user.uid); // Şirket ID'sini yükle
        notifyListeners();
      } else {
        if (kDebugMode) {
          print('Mevcut kullanıcı yok');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Kullanıcı kontrolü hatası: $e');
      }
    }
  }

  // Şirket ID'sini yükle
  Future<void> _loadCompanyId(String uid) async {
    try {
      if (kDebugMode) {
        print('Şirket ID yükleniyor: $uid');
      }

      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _companyId = data['companyId'];
        if (kDebugMode) {
          print('🏢 Şirket ID: $_companyId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Şirket ID yüklenirken hata: $e');
      }
    }
  }

  // YENİ: FCM Token'ı Firestore'a kaydet
  Future<void> _saveFcmToken(String uid) async {
    try {
      String? token = await NotificationService().getToken();
      if (token != null) {
        await _firestore.collection('users').doc(uid).update({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        });
        if (kDebugMode) {
          print('📱 FCM Token kaydedildi: $token');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('📱 FCM Token kaydedilemedi: $e');
      }
    }
  }

  // YENİ: FCM Token'ı sil (çıkış yaparken)
  Future<void> _removeFcmToken(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'fcmToken': FieldValue.delete(),
      });
      if (kDebugMode) {
        print('📱 FCM Token silindi');
      }
    } catch (e) {
      if (kDebugMode) {
        print('📱 FCM Token silinemedi: $e');
      }
    }
  }

  Future<void> _loadUserData(String uid) async {
    try {
      if (kDebugMode) {
        print('📥 Kullanıcı verileri yükleniyor: $uid');
      }

      // Firestore'dan kullanıcı verilerini al
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (kDebugMode) {
          print('📄 Firestore verisi: $data');
          print('🔑 Rol değeri: "${data['role']}" (Tip: ${data['role'].runtimeType})');
        }

        // Rol değerini temizle (boşlukları kaldır)
        String roleValue = data['role'] ?? 'standart';
        roleValue = roleValue.trim();

        _appUser = AppUser(
          id: uid.hashCode,
          username: data['username'] ?? '',
          password: '',
          fullName: data['fullName'] ?? '',
          email: data['email'] ?? '',
          department: data['department'],
          role: roleValue,
          employeeId: data['employeeId'],
          isActive: data['isActive'] ?? true,
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );

        // Şirket ID'sini ata (varsa)
        _companyId = data['companyId'] ?? _companyId;

        if (kDebugMode) {
          print('✅ Kullanıcı rolü: ${_appUser?.role}');
          print('🏢 Şirket ID: $_companyId');
        }

        // Son giriş zamanını güncelle
        await _firestore.collection('users').doc(uid).update({
          'lastLogin': FieldValue.serverTimestamp(),
        });

      } else {
        if (kDebugMode) {
          print('⚠️ Kullanıcı verisi bulunamadı: $uid');
          print('🔄 Firebase Authentication kullanıcısı var ama Firestore kaydı yok');
        }

        // Firestore'da veri yoksa, Firebase Authentication'dan gelen bilgilerle oluştur
        if (_firebaseUser != null) {
          if (kDebugMode) {
            print('🛠️ Yeni Firestore kaydı oluşturuluyor...');
          }

          // Şirket ID'sini belirle (varsa mevcut companyId'yi kullan, yoksa yeni oluştur)
          String finalCompanyId = _companyId ?? 'company_${DateTime.now().millisecondsSinceEpoch}';

          // Kullanıcı adını email'den al
          String username = _firebaseUser!.email?.split('@').first ?? 'kullanici';

          // Firestore'a yeni kullanıcı kaydı ekle
          final userData = {
            'username': username,
            'fullName': _firebaseUser!.displayName ?? username,
            'email': _firebaseUser!.email ?? '',
            'role': 'standart', // Varsayılan rol
            'companyId': finalCompanyId,
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          };

          await _firestore.collection('users').doc(uid).set(userData);

          _companyId = finalCompanyId; // Şirket ID'sini ata

          if (kDebugMode) {
            print('✅ Yeni Firestore kaydı oluşturuldu');
            print('🏢 Şirket ID: $_companyId');
          }

          // Tekrar dene (şimdi var olacak)
          await _loadUserData(uid);
        } else {
          if (kDebugMode) {
            print('❌ Firebase Authentication kullanıcısı da bulunamadı!');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Kullanıcı verileri yüklenirken hata: $e');
        print('Hata tipi: ${e.runtimeType}');
      }
    }
  }

  Future<void> _saveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_user_id', _firebaseUser?.uid ?? '');
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('saved_email', _firebaseUser?.email ?? '');
      if (kDebugMode) {
        print('Oturum kaydedildi: ${_firebaseUser?.uid}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Oturum kaydetme hatası: $e');
      }
    }
  }

  Future<void> _clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_user_id');
      await prefs.remove('saved_email');
      await prefs.setBool('is_logged_in', false);
      if (kDebugMode) {
        print('Oturum temizlendi');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Oturum temizleme hatası: $e');
      }
    }
  }

  // Oturum durumunu kontrol et
  Future<bool> checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUserId = prefs.getString('saved_user_id');
      final isLoggedInPref = prefs.getBool('is_logged_in') ?? false;

      if (kDebugMode) {
        print('SharedPreferences - savedUserId: $savedUserId, isLoggedInPref: $isLoggedInPref');
      }

      // Firebase mevcut kullanıcısını kontrol et
      final currentFirebaseUser = _auth.currentUser;

      if (currentFirebaseUser != null) {
        if (kDebugMode) {
          print('Firebase mevcut kullanıcı: ${currentFirebaseUser.uid}');
        }
        return true;
      }

      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Oturum kontrolü hatası: $e');
      }
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      if (kDebugMode) {
        print('Giriş deneniyor - Kullanıcı: $username');
      }

      // Firebase'de email olarak kullanıcı adını kullan
      String email = '$username@fabrika.local';

      firebase_auth.UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (kDebugMode) {
        print('Giriş başarılı: ${userCredential.user?.uid}');
      }

      // Kullanıcı verilerini yükle
      await _loadUserData(userCredential.user!.uid);
      await _loadCompanyId(userCredential.user!.uid); // Şirket ID'sini yükle
      await _saveFcmToken(userCredential.user!.uid); // YENİ: FCM token'ı kaydet

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Firebase giriş hatası: ${e.code} - ${e.message}');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Beklenmeyen hata: $e');
      }
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String fullName,
    required String email,
    required String role,
    String? employeeId,
    String? department,
    String? companyId, // Şirket ID'si parametresi
  }) async {
    try {
      if (kDebugMode) {
        print('Kayıt deneniyor - Kullanıcı: $username, Rol: $role, Gelen CompanyID: $companyId');
      }

      // Firebase'de email olarak kullanıcı adını kullan
      String firebaseEmail = '$username@fabrika.local';

      firebase_auth.UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: firebaseEmail,
        password: password,
      );

      if (kDebugMode) {
        print('Firebase Authentication kaydı başarılı: ${userCredential.user?.uid}');
      }

      // *** DEĞİŞİKLİK: Eğer companyId null ise HATA VER, asla yeni oluşturma! ***
      if (companyId == null || companyId.isEmpty) {
        throw Exception('Şirket ID zorunludur! Lütfen sistem yöneticinize başvurun.');
      }

      // Firestore'a kullanıcı bilgilerini kaydet
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': username,
        'fullName': fullName,
        'email': firebaseEmail,
        'role': role,
        'employeeId': employeeId,
        'department': department,
        'companyId': companyId, // GÖNDERİLEN companyId KULLANILIR
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _companyId = companyId; // Şirket ID'sini ata

      if (kDebugMode) {
        print('Firestore kaydı başarılı - Rol: $role, Şirket ID: $companyId');
      }

      // YENİ: FCM token'ı kaydet
      await _saveFcmToken(userCredential.user!.uid);

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Firebase kayıt hatası: ${e.code} - ${e.message}');
      }

      if (e.code == 'email-already-in-use') {
        throw Exception('Bu kullanıcı adı zaten kullanılıyor.');
      } else if (e.code == 'weak-password') {
        throw Exception('Şifre çok zayıf. En az 6 karakter olmalı.');
      }
      throw Exception('Kayıt sırasında bir hata oluştu.');
    } catch (e) {
      if (kDebugMode) {
        print('Beklenmeyen hata: $e');
      }
      throw Exception('Kayıt sırasında bir hata oluştu.');
    }
  }

  Future<void> logout() async {
    try {
      if (_firebaseUser != null) {
        // YENİ: FCM token'ı sil
        await _removeFcmToken(_firebaseUser!.uid);
      }

      await _auth.signOut();
      _firebaseUser = null;
      _appUser = null;
      _companyId = null;
      await _clearSession();
      notifyListeners();
      if (kDebugMode) {
        print('Çıkış yapıldı');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Çıkış hatası: $e');
      }
    }
  }

  bool hasPermission(String requiredRole) {
    if (_appUser == null) {
      if (kDebugMode) {
        print('Kullanıcı yok, yetki yok');
      }
      return false; // Burada true değil false olmalı
    }

    if (kDebugMode) {
      print('Yetki kontrolü - Kullanıcı rolü: ${_appUser!.role}, Gereken rol: $requiredRole');
    }

    // Yönetici her şeyi yapabilir
    if (_appUser!.role == 'yonetici') {
      return true;
    }

    switch (requiredRole) {
      case 'yonetici':
        return _appUser!.role == 'yonetici';
      case 'bakim':
        return _appUser!.role == 'bakim'; // DÜZELTİLDİ: 'bakım' değil 'bakim'
      case 'standart':
        return true;
      default:
        return false;
    }
  }

  String getRoleName() {
    if (_appUser == null) {
      if (kDebugMode) print('⚠️ _appUser null, Misafir döndürülüyor');
      return 'Misafir';
    }

    if (kDebugMode) {
      print('🔍 getRoleName() çağrıldı - Rol: ${_appUser!.role}');
    }

    switch (_appUser!.role) {
      case 'yonetici':
        return 'Yönetici';
      case 'bakim':
        return 'Bakımcı';
      case 'standart':
        return 'Operatör';
      default:
        if (kDebugMode) print('⚠️ Bilinmeyen rol: ${_appUser!.role}, Misafir döndürülüyor');
        return 'Misafir';
    }
  }

  Color getRoleColor() {
    if (_appUser == null) return Colors.grey;

    switch (_appUser!.role) {
      case 'yonetici':
        return Colors.red;
      case 'bakim':
        return Colors.orange;
      case 'standart':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }
}