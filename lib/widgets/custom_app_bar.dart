import 'package:flutter/material.dart';
import '../models/models.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final AppUser? user;
  final VoidCallback onLogout;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      elevation: 2,
      actions: [
        // Kullanıcı bilgisi
        if (user != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getRoleColor(user!.role).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getRoleName(user!.role),
                    style: TextStyle(
                      color: _getRoleColor(user!.role),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(
                    user!.fullName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user!.fullName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      user!.username,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

        // Bildirim ikonu
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                // Bildirimler sayfasına git
              },
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),

        // Çıkış butonu
        IconButton(
          icon: const Icon(Icons.exit_to_app),
          onPressed: onLogout,
          tooltip: 'Çıkış Yap',
        ),

        const SizedBox(width: 8),
      ],
    );
  }

  String _getRoleName(String role) {
    switch (role) {
      case 'yonetici':
        return 'Yönetici';
      case 'bakim':
        return 'Bakım Ekibi';
      case 'standart':
        return 'Operatör';
      default:
        return 'Kullanıcı';
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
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

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}