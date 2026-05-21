import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';

class EmptyState extends StatelessWidget {
  final TextEditingController? searchController;
  const EmptyState({super.key, this.searchController});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find();
    return Obx(() {
      final bool isSearch = controller.isSearching.value;
      final bool isOnline = controller.connectivityService.isOnline;
      final String text = isSearch ? 'No products match search queries' : (isOnline ? 'No products available' : 'Offline empty cache');

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📭', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text('No products found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(text, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
              if (isSearch) ...[
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    searchController?.clear();
                    controller.searchProducts('');
                  },
                  icon: const Icon(Icons.clear_all_rounded, size: 18),
                  label: const Text('Clear Search'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ]
            ],
          ),
        ),
      );
    });
  }
}
