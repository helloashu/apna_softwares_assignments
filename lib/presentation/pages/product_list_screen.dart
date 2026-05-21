import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../controllers/sync_queue_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/offline_banner.dart';
import '../widgets/connectivity_chip.dart';
import '../widgets/floating_sync_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/app_drawer.dart';
import '../widgets/dialog_utils.dart';
import 'favorites_screen.dart';
import 'pending_sync_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductController controller = Get.find();
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  PopupMenuItem<String> _buildPopupItem(String val, IconData icon, String txt, {Color? iconCol}) =>
      PopupMenuItem(value: val, child: ListTile(leading: Icon(icon, color: iconCol), title: Text(txt), contentPadding: EdgeInsets.zero));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Column(
          children: [
            const Text('Store Products', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Obx(() => Text('Last Synced: ${controller.lastSyncedTimeStr.value}', style: TextStyle(color: Colors.grey.shade500, fontSize: 10))),
          ],
        ),
        actions: [
          const ConnectivityChip(),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              switch (value) {
                case 'refresh': controller.loadProducts(refresh: true); break;
                case 'favorites': Get.to(() => const FavoritesScreen()); break;
                case 'queue': Get.to(() => const PendingSyncScreen()); break;
                case 'retry': Get.find<SyncQueueController>().retryAll(); break;
                case 'clear': DialogUtils.showClearCacheDialog(controller); break;
                case 'info': DialogUtils.showAppInfoDialog(); break;
              }
            },
            itemBuilder: (context) => [
              _buildPopupItem('refresh', Icons.refresh_rounded, 'Refresh Products'),
              _buildPopupItem('favorites', Icons.favorite_rounded, 'View Favorites', iconCol: Colors.red),
              _buildPopupItem('queue', Icons.cloud_queue_rounded, 'Pending Sync Queue'),
              _buildPopupItem('retry', Icons.sync_rounded, 'Retry Failed Sync'),
              _buildPopupItem('clear', Icons.delete_sweep_rounded, 'Clear Cache', iconCol: Colors.red),
              _buildPopupItem('info', Icons.info_outline_rounded, 'App Info'),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          _buildSearchBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.products.isEmpty) {
                return const Center(child: CircularProgressIndicator(strokeWidth: 3));
              }
              if (controller.error.isNotEmpty && controller.products.isEmpty) {
                return const ErrorState();
              }
              final list = controller.displayedProducts;
              if (list.isEmpty) {
                return EmptyState(searchController: searchController);
              }
              return Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => controller.loadProducts(refresh: true),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (!controller.isLoading.value &&
                              scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                            controller.loadProducts();
                          }
                          return true;
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: list.length + (controller.isSearching.value ? 0 : 1),
                          itemBuilder: (context, index) {
                            if (index < list.length) {
                              return ProductCard(product: list[index]);
                            } else {
                              return _buildPaginationLoader();
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const FloatingSyncBar(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400),
          suffixIcon: Obx(() => controller.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () {
                    searchController.clear();
                    controller.searchProducts('');
                  })
              : const SizedBox.shrink()),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.blue.shade200)),
        ),
        onChanged: (val) => controller.searchProducts(val),
      ),
    );
  }

  Widget _buildPaginationLoader() {
    return Obx(() {
      final text = controller.hasMore.value ? 'Loading more products...' : 'No more products';
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (controller.hasMore.value) ...[
                const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey)),
                const SizedBox(width: 10),
              ],
              Text(text, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
    });
  }
}
