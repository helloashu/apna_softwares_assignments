import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class FloatingSyncBar extends StatelessWidget {
  const FloatingSyncBar({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find();
    return Obx(() {
      final pending = controller.pendingSyncCount.value;
      final syncing = controller.isSyncing.value;
      final success = controller.syncSuccessTrigger.value;
      if (pending == 0 && !syncing && !success) return const SizedBox.shrink();

      Color bgColor = syncing ? Colors.blue.shade50 : (success ? Colors.green.shade50 : Colors.orange.shade50);
      Widget child;

      if (syncing) {
        child = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue)),
          const SizedBox(width: 8),
          Text('Syncing...', style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 13))
        ]);
      } else if (success) {
        child = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.green.shade700),
          const SizedBox(width: 8),
          Text('All Synced ✓', style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 13))
        ]);
      } else {
        child = Row(children: [
          Icon(Icons.sync_rounded, size: 18, color: Colors.orange.shade700),
          const SizedBox(width: 8),
          Text('Pending Sync: $pending', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, fontSize: 13)),
          const Spacer(),
          if (controller.connectivityService.isOnline)
            TextButton(
              onPressed: () => controller.syncPendingActions(),
              style: TextButton.styleFrom(backgroundColor: Colors.orange.shade100, minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
              child: Text('Sync Now', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, fontSize: 11)),
            )
          else
            Text('Connect to sync', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        ]);
      }

      return Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 4))]),
        child: child,
      );
    });
  }
}
