import 'package:flutter/material.dart';

class RoleBasedDrawer extends StatelessWidget {
  final String userRole;
  final int selectedIndex;
  final Function(int) onItemSelected;

  const RoleBasedDrawer({
    Key? key,
    required this.userRole,
    required this.selectedIndex,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade800,
              Colors.blue.shade700,
            ],
          ),
        ),
        child: Column(
          children: [
            // Drawer Başlığı
            Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.shade900,
                    Colors.blue.shade600,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.factory,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Fabrika Yönetim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getRoleName(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Menü Öğeleri
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8),
                children: _buildMenuItems(context),
              ),
            ),

            // Alt bilgi
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getRoleColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Rol: ${_getRoleName()}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    List<DrawerItem> allItems = [
      DrawerItem(icon: Icons.dashboard, title: 'Dashboard', index: 0),
      DrawerItem(icon: Icons.precision_manufacturing, title: 'Makineler', index: 1),
      DrawerItem(icon: Icons.warning, title: 'Arıza Talepleri', index: 2),
      DrawerItem(icon: Icons.build, title: 'Bakım Talepleri', index: 3),
      DrawerItem(icon: Icons.handyman, title: 'El Aletleri', index: 4),
      DrawerItem(icon: Icons.sensors, title: 'Sensörler', index: 5),
      DrawerItem(icon: Icons.assessment, title: 'Raporlar', index: 6),
      // Makine Dökümanları - Sadece Yöneticiler görebilir (index 7)
      DrawerItem(icon: Icons.folder_special, title: 'Makine Dökümanları', index: 7),
      // Yönetim Paneli - Sadece Yöneticiler (index 8)
      DrawerItem(icon: Icons.admin_panel_settings, title: 'Yönetim Paneli', index: 8),
      DrawerItem(icon: Icons.settings, title: 'Ayarlar', index: 9),
    ];

    List<Widget> items = [];

    for (var item in allItems) {
      // Rol bazlı filtreleme
      if (item.index == 5 && userRole == 'standart') continue; // Sensörler sadece bakim ve yonetici
      if (item.index == 7 && userRole != 'yonetici') continue; // Makine Dökümanları sadece yonetici
      if (item.index == 8 && userRole != 'yonetici') continue; // Yönetim paneli sadece yonetici

      items.add(
        ListTile(
          leading: Icon(
            item.icon,
            color: selectedIndex == item.index
                ? Colors.white
                : Colors.white.withValues(alpha: 0.7),
          ),
          title: Text(
            item.title,
            style: TextStyle(
              color: selectedIndex == item.index
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.7),
              fontWeight: selectedIndex == item.index
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          selected: selectedIndex == item.index,
          selectedTileColor: Colors.white.withValues(alpha: 0.2),
          hoverColor: Colors.white.withValues(alpha: 0.1),
          onTap: () => onItemSelected(item.index),
        ),
      );
    }

    return items;
  }

  String _getRoleName() {
    switch (userRole) {
      case 'yonetici':
        return 'Yönetici';
      case 'bakim':
        return 'Bakımcı';
      case 'standart':
        return 'Operatör';
      default:
        return 'Kullanıcı';
    }
  }

  Color _getRoleColor() {
    switch (userRole) {
      case 'yonetici':
        return Colors.red;
      case 'bakim':
        return Colors.orange;
      case 'standart':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

class DrawerItem {
  final IconData icon;
  final String title;
  final int index;

  DrawerItem({
    required this.icon,
    required this.title,
    required this.index,
  });
}