import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find();
    return Obx(() {
      if (controller.connectivityService.isOnline) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        color: Colors.orange.shade800,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 16, color: Colors.white),
            SizedBox(width: 8),
            Text('⚠ You are offline. Showing cached products.', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    });
  }
}
