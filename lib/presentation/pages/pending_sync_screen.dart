import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sync_queue_controller.dart';
import '../controllers/product_controller.dart';
import '../../domain/entities/product_entity.dart';

class PendingSyncScreen extends StatelessWidget {
  const PendingSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SyncQueueController>();
    final mainController = Get.find<ProductController>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Pending Sync Queue', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Obx(() => controller.queueItems.isNotEmpty
              ? TextButton.icon(
                  onPressed: () => controller.retryAll(),
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: const Text('Retry All', style: TextStyle(fontWeight: FontWeight.bold)),
                )
              : const SizedBox.shrink()),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.queueItems.isEmpty) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 3));
        }
        if (controller.queueItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_done_rounded, size: 64, color: Colors.green.shade300),
                const SizedBox(height: 16),
                Text('All Synced!', style: TextStyle(color: Colors.grey.shade800, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('No pending sync tasks in queue.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: controller.queueItems.length,
          itemBuilder: (context, index) {
            final item = controller.queueItems[index];
            final queueId = item['id'] as int;
            final productId = item['productId'] as int;
            final action = item['action'] as String;
            
            final product = mainController.products.firstWhereOrNull((p) => p.id == productId);
            final name = product?.name ?? 'Product #$productId';
            final status = product?.syncStatus ?? SyncStatus.pending;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade100, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _buildActionIcon(action),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text('ID: #$productId', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                              const SizedBox(width: 8),
                              _buildStatusBadge(status),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.sync_rounded, color: Colors.blue.shade600),
                      tooltip: 'Retry Sync',
                      onPressed: () => controller.retryItem(queueId),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600),
                      tooltip: 'Remove',
                      onPressed: () => controller.removeItem(queueId),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildActionIcon(String action) {
    final isAdd = action == 'FAVORITE_ADD';
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isAdd ? Colors.red.shade50 : Colors.grey.shade100,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isAdd ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isAdd ? Colors.red : Colors.grey.shade600,
        size: 20,
      ),
    );
  }

  Widget _buildStatusBadge(SyncStatus status) {
    Color color;
    String text;
    switch (status) {
      case SyncStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case SyncStatus.failed:
        color = Colors.red;
        text = 'Failed';
        break;
      case SyncStatus.syncing:
        color = Colors.blue;
        text = 'Syncing';
        break;
      case SyncStatus.synced:
        color = Colors.green;
        text = 'Synced';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}
