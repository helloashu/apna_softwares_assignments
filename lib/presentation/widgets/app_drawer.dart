import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../pages/favorites_screen.dart';
import '../pages/pending_sync_screen.dart';
import '../controllers/sync_queue_controller.dart';
import 'dialog_utils.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildMenuItem(
                  icon: Icons.home_rounded,
                  title: 'Home',
                  onTap: () => Get.back(),
                ),
                _buildMenuItem(
                  icon: Icons.favorite_rounded,
                  title: 'Favorites',
                  iconColor: Colors.red,
                  onTap: () {
                    Get.back();
                    Get.to(() => const FavoritesScreen());
                  },
                ),
                _buildMenuItem(
                  icon: Icons.cloud_queue_rounded,
                  title: 'Pending Sync Queue',
                  onTap: () {
                    Get.back();
                    Get.to(() => const PendingSyncScreen());
                  },
                ),
                _buildMenuItem(
                  icon: Icons.sync_rounded,
                  title: 'Retry Failed Sync',
                  onTap: () {
                    Get.back();
                    Get.find<SyncQueueController>().retryAll();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.settings_rounded,
                  title: 'Settings',
                  onTap: () {
                    Get.back();
                    Get.snackbar(
                      'Settings',
                      'Mock Settings Dialog: Under development',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.blue.shade50,
                      colorText: Colors.blue.shade900,
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.info_outline_rounded,
                  title: 'About App',
                  onTap: () {
                    Get.back();
                    DialogUtils.showAppInfoDialog();
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'v1.0.0 • Clean Architecture',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: const BorderRadius.only(topRight: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag_rounded, size: 36, color: Colors.blue.shade600),
          ),
          const SizedBox(height: 14),
          const Text(
            'Offline Store',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            'Synchronized SQLite App',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.grey.shade600),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      hoverColor: Colors.blue.shade50,
    );
  }
}
