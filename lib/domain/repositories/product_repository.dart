import '../../domain/entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({required int page, bool forceRefresh = false});
  Future<void> toggleFavorite(int productId, bool isFavorite);
  Future<void> syncPendingActions();
  Future<List<ProductEntity>> searchProducts(String query);
  Future<List<Map<String, dynamic>>> getSyncQueue();
  Future<void> removeFromSyncQueue(int id);
  Future<void> clearCache();
  Future<List<ProductEntity>> getFavoriteProducts();
  Future<void> syncQueueItem(int queueId);
  Stream<int> get pendingSyncCount;
  Stream<bool> get isSyncing;
  Future<int?> getGlobalLastSyncedAt();
}
