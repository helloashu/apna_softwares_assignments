import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class DialogUtils {
  static void showClearCacheDialog(ProductController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Cache?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('This will delete all cached products. Your offline favorites will be cleared. Continue?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.clearCache();
              Get.snackbar(
                'Success',
                'Cache cleared successfully',
                backgroundColor: Colors.green.shade100,
                colorText: Colors.green.shade900,
              );
            },
            child: const Text('Clear Cache', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static void showAppInfoDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.shopping_bag_rounded, color: Colors.blue.shade600),
            const SizedBox(width: 8),
            const Text('App Info', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Offline-First Store Products App\n\n'
          'Architecture: Clean Architecture\n'
          'State Management: GetX\n'
          'Database: SQLite (sqflite)\n'
          'Network Client: Dio\n\n'
          'Offline functionality supports local storage, cached rendering, auto-reconnect sync, paginated scrolling, and sync failure recovery.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
