import 'package:sqflite/sqflite.dart';
import '../local/app_database.dart';
import '../../models/product_model.dart';
import '../../../domain/entities/product_entity.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts(int page);
  Future<void> cacheProducts(List<ProductModel> products, int page);
  Future<void> clearCache();
  Future<void> toggleFavorite(int productId, bool isFavorite, {SyncStatus? syncStatus});
  Future<void> addToSyncQueue(int productId, String action);
  Future<List<Map<String, dynamic>>> getSyncQueue();
  Future<void> removeFromSyncQueue(int id);
  Future<void> updateSyncStatus(int productId, SyncStatus status);
  Future<List<ProductModel>> searchProducts(String query);
  Future<int?> getLastFetchedAt(int page);
  Future<void> updateCacheMetadata(int page, int timestamp);
  Future<int?> getGlobalLastSyncedAt();
  Future<List<ProductModel>> getFavoriteProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final AppDatabase db;

  ProductLocalDataSourceImpl({required this.db});

  @override
  Future<List<ProductModel>> getCachedProducts(int page) async {
    final database = await db.database;
    final List<Map<String, dynamic>> maps = await database.query(
      'products',
      where: 'cachedPage = ?',
      whereArgs: [page],
    );

    return maps.map((json) => ProductModel.fromJson(json)).toList();
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products, int page) async {
    final database = await db.database;
    final batch = database.batch();

    for (var product in products) {
      batch.rawInsert('''
        INSERT INTO products (id, name, description, mrp, price, productImage, isFavorite, cachedPage, syncStatus)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(id) DO UPDATE SET
          name = excluded.name,
          description = excluded.description,
          mrp = excluded.mrp,
          price = excluded.price,
          productImage = excluded.productImage,
          cachedPage = excluded.cachedPage,
          syncStatus = CASE WHEN excluded.syncStatus = 0 THEN excluded.syncStatus ELSE syncStatus END
      ''', [
        product.id,
        product.name,
        product.description,
        product.mrp,
        product.price,
        product.productImage,
        product.isFavorite ? 1 : 0,
        page,
        product.syncStatus.index,
      ]);
    }

    await batch.commit(noResult: true);
  }

  @override
  Future<void> clearCache() async {
    final database = await db.database;
    await database.delete('products');
    await database.delete('cache_metadata');
  }

  @override
  Future<void> toggleFavorite(int productId, bool isFavorite, {SyncStatus? syncStatus}) async {
    final database = await db.database;
    final Map<String, dynamic> values = {'isFavorite': isFavorite ? 1 : 0};
    if (syncStatus != null) {
      values['syncStatus'] = syncStatus.index;
    }
    await database.update(
      'products',
      values,
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  @override
  Future<void> updateSyncStatus(int productId, SyncStatus status) async {
    final database = await db.database;
    await database.update(
      'products',
      {'syncStatus': status.index},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final database = await db.database;
    final List<Map<String, dynamic>> maps = await database.query(
      'products',
      where: 'name LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((json) => ProductModel.fromJson(json)).toList();
  }

  @override
  Future<int?> getLastFetchedAt(int page) async {
    final database = await db.database;
    final List<Map<String, dynamic>> maps = await database.query(
      'cache_metadata',
      where: 'page = ?',
      whereArgs: [page],
    );
    if (maps.isEmpty) return null;
    return maps.first['last_fetched_at'] as int;
  }

  @override
  Future<void> updateCacheMetadata(int page, int timestamp) async {
    final database = await db.database;
    await database.insert(
      'cache_metadata',
      {'page': page, 'last_fetched_at': timestamp},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int?> getGlobalLastSyncedAt() async {
    final database = await db.database;
    final List<Map<String, dynamic>> maps = await database.rawQuery(
      'SELECT MAX(last_fetched_at) as max_time FROM cache_metadata'
    );
    if (maps.isEmpty || maps.first['max_time'] == null) return null;
    return maps.first['max_time'] as int;
  }

  @override
  Future<void> addToSyncQueue(int productId, String action) async {
    final database = await db.database;
    await database.insert(
      'sync_queue',
      {
        'productId': productId,
        'action': action,
        'createdAt': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    final database = await db.database;
    return await database.query('sync_queue');
  }

  @override
  Future<void> removeFromSyncQueue(int id) async {
    final database = await db.database;
    await database.delete(
      'sync_queue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<ProductModel>> getFavoriteProducts() async {
    final database = await db.database;
    final List<Map<String, dynamic>> maps = await database.query(
      'products',
      where: 'isFavorite = 1',
    );
    return maps.map((json) => ProductModel.fromJson(json)).toList();
  }
}
