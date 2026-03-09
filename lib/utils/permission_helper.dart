import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class PermissionHelper {
  static Future<bool> requestCameraPermission() async {
    if (Platform.isAndroid) {
      try {
        if (kDebugMode) print('📷 Kamera izni kontrol ediliyor...');

        PermissionStatus status = await Permission.camera.status;

        if (status.isGranted) {
          if (kDebugMode) print('✅ Kamera izni zaten var');
          return true;
        }

        if (status.isPermanentlyDenied) {
          if (kDebugMode) print('❌ Kamera izni kalıcı olarak reddedilmiş');
          await openAppSettings();
          return false;
        }

        if (kDebugMode) print('📷 Kamera izni isteniyor...');
        status = await Permission.camera.request();

        if (status.isGranted) {
          if (kDebugMode) print('✅ Kamera izni verildi');
          return true;
        } else {
          if (kDebugMode) print('❌ Kamera izni reddedildi');
          return false;
        }
      } catch (e) {
        if (kDebugMode) print('❌ Kamera izni hatası: $e');
        return false;
      }
    }
    return true;
  }

  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      try {
        if (kDebugMode) print('📁 Depolama izni kontrol ediliyor...');

        if (await Permission.manageExternalStorage.isGranted) {
          if (kDebugMode) print('✅ MANAGE_EXTERNAL_STORAGE izni zaten var');
          return true;
        }

        if (await Permission.storage.isGranted) {
          if (kDebugMode) print('✅ Storage izni zaten var');
          return true;
        }

        if (kDebugMode) print('📁 Depolama izni isteniyor...');

        PermissionStatus manageStatus = await Permission.manageExternalStorage.request();
        if (manageStatus.isGranted) {
          if (kDebugMode) print('✅ MANAGE_EXTERNAL_STORAGE izni verildi');
          return true;
        }

        PermissionStatus storageStatus = await Permission.storage.request();
        if (storageStatus.isGranted) {
          if (kDebugMode) print('✅ Storage izni verildi');
          return true;
        }

        if (kDebugMode) print('❌ Depolama izni reddedildi');
        return false;

      } catch (e) {
        if (kDebugMode) print('❌ İzin hatası: $e');
        return false;
      }
    }
    return true;
  }
}