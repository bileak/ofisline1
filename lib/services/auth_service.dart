import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _storage = const FlutterSecureStorage();
  final _dbHelper = DatabaseHelper();

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';

  Future<bool> login(String username, String password) async {
    try {
      var result = await _dbHelper.query(
        'users',
        where: 'username = ? AND password = ? AND isActive = 1',
        whereArgs: [username, password],
      );

      if (result.isNotEmpty) {
        _currentUser = AppUser.fromMap(result.first);

        // Son giriş zamanını güncelle
        await _dbHelper.update(
          'users',
          {'lastLogin': DateTime.now().toIso8601String()},
          'id = ?',
          [_currentUser!.id],
        );

        // Güvenli depolama'ya token kaydet
        await _storage.write(key: _userIdKey, value: _currentUser!.id.toString());
        await _storage.write(key: _tokenKey, value: 'dummy_token_${DateTime.now().millisecondsSinceEpoch}');

        // Aktivite log'u
        await _logActivity('Giriş yaptı', 'Kullanıcı girişi');

        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Login hatası: $e');
      }
      return false;
    }
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      await _logActivity('Çıkış yaptı', 'Kullanıcı çıkışı');
    }

    _currentUser = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
  }

  Future<bool> isLoggedIn() async {
    String? userId = await _storage.read(key: _userIdKey);
    if (userId != null) {
      // Oturumu yeniden yükle
      var result = await _dbHelper.query(
        'users',
        where: 'id = ? AND isActive = 1',
        whereArgs: [int.parse(userId)],
      );

      if (result.isNotEmpty) {
        _currentUser = AppUser.fromMap(result.first);
        return true;
      }
    }
    return false;
  }

  bool hasPermission(String requiredRole) {
    if (_currentUser == null) return false;

    switch (requiredRole) {
      case 'yonetici':
        return _currentUser!.role == 'yonetici';
      case 'bakim':
        return _currentUser!.role == 'bakim' || _currentUser!.role == 'yonetici';
      case 'standart':
        return true; // Herkes en düşük seviyeye erişebilir
      default:
        return false;
    }
  }

  // Kullanıcı yönetimi (sadece yönetici)
  Future<bool> createUser(AppUser user) async {
    if (!hasPermission('yonetici')) return false;

    try {
      user.createdAt = DateTime.now();
      user.updatedAt = DateTime.now();
      await _dbHelper.insert('users', user.toMap());
      await _logActivity('Kullanıcı oluşturdu', 'Yeni kullanıcı: ${user.username}');
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Kullanıcı oluşturma hatası: $e');
      }
      return false;
    }
  }

  Future<List<AppUser>> getAllUsers() async {
    if (!hasPermission('yonetici')) return [];

    var result = await _dbHelper.query('users', orderBy: 'fullName');
    return result.map((map) => AppUser.fromMap(map)).toList();
  }

  Future<bool> updateUser(AppUser user) async {
    if (!hasPermission('yonetici')) return false;

    try {
      user.updatedAt = DateTime.now();
      await _dbHelper.update(
        'users',
        user.toMap(),
        'id = ?',
        [user.id],
      );
      await _logActivity('Kullanıcı güncelledi', 'Kullanıcı ID: ${user.id}');
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Kullanıcı güncelleme hatası: $e');
      }
      return false;
    }
  }

  Future<bool> deleteUser(int userId) async {
    if (!hasPermission('yonetici')) return false;

    try {
      await _dbHelper.delete('users', 'id = ?', [userId]);
      await _logActivity('Kullanıcı sildi', 'Kullanıcı ID: $userId');
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Kullanıcı silme hatası: $e');
      }
      return false;
    }
  }

  Future<void> _logActivity(String action, String details) async {
    if (_currentUser == null) return;

    await _dbHelper.insert('activity_logs', {
      'userId': _currentUser!.id,
      'action': action,
      'details': details,
      'ipAddress': 'localhost', // Gerçek uygulamada IP alınabilir
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}