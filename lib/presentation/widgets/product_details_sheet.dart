import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../controllers/sync_queue_controller.dart';
import 'animated_favorite_button.dart';

class ProductDetailsSheet extends StatelessWidget {
  final int productId;
  final ProductEntity initialProduct;

  const ProductDetailsSheet({
    super.key,
    required this.productId,
    required this.initialProduct,
  });

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Obx(() {
        final product = controller.products.firstWhere(
          (p) => p.id == productId,
          orElse: () => initialProduct,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Product Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                AnimatedFavoriteButton(
                  isFavorite: product.isFavorite,
                  onTap: () => controller.toggleFavorite(product),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Get.back(),
                  style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100, padding: const EdgeInsets.all(8)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (product.productImage != null) ...[
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    product.productImage!,
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (product.description != null && product.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(product.description!, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4), maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow('Product ID', '#${product.id}'),
            _buildDetailRow('MRP', '₹${product.mrp.toStringAsFixed(0)}'),
            _buildDetailRow('Selling Price', '₹${(product.price ?? product.mrp).toStringAsFixed(0)}', col: Colors.green),
            _buildDetailRow('Favorite Status', product.isFavorite ? 'Favorited ❤️' : 'Not Favorited 🤍', col: product.isFavorite ? Colors.red : Colors.grey),
            _buildDetailRow('Cached Status', 'Yes, Cached Locally 💾', col: Colors.blue),
            _buildDetailRow(
              'Sync Status',
              product.syncStatus == SyncStatus.synced
                  ? '✔ Synced'
                  : product.syncStatus == SyncStatus.pending
                      ? '⏳ Pending Sync'
                      : product.syncStatus == SyncStatus.syncing
                          ? '🔄 Syncing...'
                          : '❌ Sync Failed',
              col: product.syncStatus == SyncStatus.synced
                  ? Colors.green
                  : product.syncStatus == SyncStatus.pending
                      ? Colors.orange
                      : product.syncStatus == SyncStatus.syncing
                          ? Colors.blue
                          : Colors.red,
            ),
            _buildDetailRow('Last Synced', controller.lastSyncedTimeStr.value),
            if (product.syncStatus == SyncStatus.failed || product.syncStatus == SyncStatus.pending) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final queueController = Get.find<SyncQueueController>();
                    final queueItem = queueController.queueItems.firstWhereOrNull((item) => item['productId'] == product.id);
                    if (queueItem != null) {
                      queueController.retryItem(queueItem['id'] as int);
                    } else {
                      controller.syncPendingActions();
                    }
                  },
                  icon: const Icon(Icons.sync_rounded),
                  label: const Text('Retry Sync Now', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: product.syncStatus == SyncStatus.failed ? Colors.red.shade600 : Colors.orange.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildDetailRow(String label, String val, {Color? col}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
            Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: col ?? Colors.black87)),
          ],
        ),
      );
}
