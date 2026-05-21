import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import 'animated_favorite_button.dart';
import 'product_details_sheet.dart';

class ProductCard extends StatelessWidget {
  final ProductEntity product;
  final ProductController controller = Get.find();

  ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.products.firstWhere((item) => item.id == product.id, orElse: () => product);

      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade100, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Get.bottomSheet(
            ProductDetailsSheet(productId: p.id, initialProduct: p),
            isScrollControlled: true,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildProductImage(p),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, height: 1.2),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          AnimatedFavoriteButton(
                            isFavorite: p.isFavorite,
                            onTap: () => controller.toggleFavorite(p),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('ID: #${p.id}', style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('₹${(p.price ?? p.mrp).toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                          if (p.price != null && p.price! < p.mrp) ...[
                            const SizedBox(width: 6),
                            Text('₹${p.mrp.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade400, decoration: TextDecoration.lineThrough)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(6)),
                            child: Text('Cached', style: TextStyle(color: Colors.blue.shade700, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          _buildSyncStatusBadge(p.syncStatus),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildProductImage(ProductEntity p) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: p.productImage != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p.productImage!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.image_not_supported_outlined, size: 24, color: Colors.grey.shade400),
              ),
            )
          : Icon(Icons.shopping_bag_outlined, size: 28, color: Colors.grey.shade400),
    );
  }

  Widget _buildSyncStatusBadge(SyncStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case SyncStatus.pending:
        color = Colors.orange;
        label = 'Pending Sync';
        icon = Icons.access_time_rounded;
        break;
      case SyncStatus.failed:
        color = Colors.red;
        label = 'Sync Failed';
        icon = Icons.error_outline_rounded;
        break;
      case SyncStatus.synced:
        color = Colors.green;
        label = 'Synced';
        icon = Icons.check_circle_outline_rounded;
        break;
      case SyncStatus.syncing:
        color = Colors.blue;
        label = 'Syncing...';
        icon = Icons.refresh_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
