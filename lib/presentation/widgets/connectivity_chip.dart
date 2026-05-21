import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class ConnectivityChip extends StatelessWidget {
  const ConnectivityChip({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find();
    return Obx(() {
      final isOnline = controller.connectivityService.isOnline;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isOnline ? Colors.green.shade50 : Colors.red.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isOnline ? Colors.green.shade200 : Colors.red.shade200, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: isOnline ? Colors.green : Colors.red)),
            const SizedBox(width: 6),
            Text(isOnline ? 'Online' : 'Offline', style: TextStyle(color: isOnline ? Colors.green.shade800 : Colors.red.shade800, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    });
  }
}
