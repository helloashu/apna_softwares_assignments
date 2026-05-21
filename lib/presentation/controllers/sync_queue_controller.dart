import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/product_repository.dart';
import '../services/connectivity_service.dart';
import 'product_controller.dart';

class SyncQueueController extends GetxController {
  final ProductRepository repository;
  final ConnectivityService connectivityService;

  SyncQueueController({
    required this.repository,
    required this.connectivityService,
  });

  var queueItems = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadQueue();
    repository.pendingSyncCount.listen((_) {
      loadQueue();
    });
  }

  Future<void> loadQueue() async {
    isLoading.value = true;
    try {
      final items = await repository.getSyncQueue();
      queueItems.assignAll(items);
    } catch (e) {
      debugPrint('Failed to load sync queue: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retryAll() async {
    if (!connectivityService.isOnline) {
      Get.snackbar(
        'Offline',
        'Cannot sync while offline. Please check your connection.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    try {
      Get.snackbar('Syncing', 'Retrying all pending actions...', snackPosition: SnackPosition.BOTTOM);
      await repository.syncPendingActions();
      Get.snackbar(
        'Success',
        'Sync successful',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );
      await Get.find<ProductController>().refreshDisplayedProducts();
      await loadQueue();
    } catch (e) {
      Get.snackbar(
        'Sync Failed',
        'Retry failed: $e',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  Future<void> retryItem(int queueId) async {
    if (!connectivityService.isOnline) {
      Get.snackbar(
        'Offline',
        'Cannot sync while offline.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    try {
      await repository.syncQueueItem(queueId);
      Get.snackbar(
        'Success',
        'Sync successful',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );
      await Get.find<ProductController>().refreshDisplayedProducts();
      await loadQueue();
    } catch (e) {
      Get.snackbar(
        'Sync Failed',
        'Retry failed: $e',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  Future<void> removeItem(int queueId) async {
    try {
      await repository.removeFromSyncQueue(queueId);
      Get.snackbar(
        'Queue Cleared',
        'Action removed from sync queue.',
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
      );
      await Get.find<ProductController>().refreshDisplayedProducts();
      await loadQueue();
    } catch (e) {
      debugPrint('Failed to remove item: $e');
    }
  }
}
