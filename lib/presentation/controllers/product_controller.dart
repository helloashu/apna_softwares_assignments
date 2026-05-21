import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import '../services/connectivity_service.dart';

class ProductController extends GetxController {
  final GetProductsUseCase getProductsUseCase;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final SearchProductsUseCase searchProductsUseCase;
  final ConnectivityService connectivityService;

  ProductController({
    required this.getProductsUseCase,
    required this.toggleFavoriteUseCase,
    required this.searchProductsUseCase,
    required this.connectivityService,
  });

  var products = <ProductEntity>[].obs;
  var searchResults = <ProductEntity>[].obs;
  var isSearching = false.obs;
  var searchQuery = ''.obs;
  var isLoading = false.obs;
  var isSyncing = false.obs;
  var pendingSyncCount = 0.obs;
  var syncSuccessTrigger = false.obs;
  var lastSyncedTimeStr = 'Never'.obs;
  var error = ''.obs;
  
  int currentPage = 1;
  var hasMore = true.obs;
  int? lastSyncedTimestamp;
  Timer? _lastSyncedTimer;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
    _subscribeToSyncCount();
    updateLastSyncedTime();

    ever(connectivityService.connectivityStatus, (status) {
      if (connectivityService.isOnline) syncPendingActions();
    });

    _lastSyncedTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshLastSyncedStr());
  }

  @override
  void onClose() {
    _lastSyncedTimer?.cancel();
    super.onClose();
  }

  void _subscribeToSyncCount() {
    final repo = getProductsUseCase.repository;
    repo.pendingSyncCount.listen((count) => pendingSyncCount.value = count);
    repo.isSyncing.listen((status) => isSyncing.value = status);
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      hasMore.value = true;
      products.clear();
      if (connectivityService.isOnline) await syncPendingActions();
    }

    if (isLoading.value || !hasMore.value) return;
    isLoading.value = true;
    error.value = '';
    try {
      final newProducts = await getProductsUseCase.execute(page: currentPage, forceRefresh: refresh);
      if (newProducts.isEmpty) {
        hasMore.value = false;
      } else {
        products.addAll(newProducts);
        currentPage++;
      }
      await updateLastSyncedTime();
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(ProductEntity product) async {
    final newState = !product.isFavorite;
    _updateLocalStatus(product.id, newState, SyncStatus.pending);

    try {
      await toggleFavoriteUseCase.execute(product.id, newState);
      await refreshDisplayedProducts();
    } catch (e) {
      _updateLocalStatus(product.id, newState, SyncStatus.failed);
      Get.snackbar('Error', 'Failed to update favorite: $e');
    }
  }

  void _updateLocalStatus(int id, bool fav, SyncStatus status) {
    final i = products.indexWhere((p) => p.id == id);
    if (i != -1) products[i] = products[i].copyWith(isFavorite: fav, syncStatus: status);
    final si = searchResults.indexWhere((p) => p.id == id);
    if (si != -1) searchResults[si] = searchResults[si].copyWith(isFavorite: fav, syncStatus: status);
  }

  Future<void> searchProducts(String query) async {
    searchQuery.value = query;
    if (query.isEmpty) {
      isSearching.value = false;
      searchResults.clear();
      return;
    }
    isSearching.value = true;
    try {
      final results = await searchProductsUseCase.execute(query);
      searchResults.assignAll(results);
    } catch (e) {
      debugPrint('Search failed: $e');
    }
  }

  Future<void> syncPendingActions() async {
    if (!connectivityService.isOnline) return;
    for (var i = 0; i < products.length; i++) {
      if (products[i].syncStatus == SyncStatus.pending) {
        products[i] = products[i].copyWith(syncStatus: SyncStatus.syncing);
      }
    }
    for (var i = 0; i < searchResults.length; i++) {
      if (searchResults[i].syncStatus == SyncStatus.pending) {
        searchResults[i] = searchResults[i].copyWith(syncStatus: SyncStatus.syncing);
      }
    }
    try {
      await getProductsUseCase.repository.syncPendingActions();
      syncSuccessTrigger.value = true;
      Future.delayed(const Duration(seconds: 3), () => syncSuccessTrigger.value = false);
      await updateLastSyncedTime();
      await refreshDisplayedProducts();
    } catch (e) {
      debugPrint('Sync failed: $e');
    }
  }

  Future<void> refreshDisplayedProducts() async {
    final repo = getProductsUseCase.repository;
    final List<ProductEntity> updatedList = [];
    for (int p = 1; p < currentPage; p++) {
      updatedList.addAll(await repo.getProducts(page: p, forceRefresh: false));
    }
    products.assignAll(updatedList);
    if (isSearching.value && searchQuery.value.isNotEmpty) {
      searchProducts(searchQuery.value);
    }
  }

  Future<void> updateLastSyncedTime() async {
    lastSyncedTimestamp = await getProductsUseCase.repository.getGlobalLastSyncedAt();
    _refreshLastSyncedStr();
  }

  void _refreshLastSyncedStr() {
    if (lastSyncedTimestamp == null) {
      lastSyncedTimeStr.value = 'Never';
      return;
    }
    final diff = DateTime.now().millisecondsSinceEpoch - lastSyncedTimestamp!;
    final mins = diff ~/ 60000;
    if (mins < 1) {
      lastSyncedTimeStr.value = 'Just now';
    } else if (mins < 60) {
      lastSyncedTimeStr.value = '$mins mins ago';
    } else if (mins < 1440) {
      lastSyncedTimeStr.value = '${mins ~/ 60} hrs ago';
    } else {
      lastSyncedTimeStr.value = '${mins ~/ 1440} days ago';
    }
  }

  Future<void> clearCache() async {
    await getProductsUseCase.repository.clearCache();
    products.clear();
    searchResults.clear();
    currentPage = 1;
    hasMore.value = true;
    lastSyncedTimestamp = null;
    lastSyncedTimeStr.value = 'Never';
    await loadProducts(refresh: true);
  }

  List<ProductEntity> get displayedProducts => isSearching.value ? searchResults : products;
}
