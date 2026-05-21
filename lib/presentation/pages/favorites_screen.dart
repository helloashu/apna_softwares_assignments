import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';

class FavoritesController extends GetxController {
  final ProductRepository repository = Get.find();
  var favorites = <ProductEntity>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    final mainController = Get.find<ProductController>();
    ever(mainController.products, (_) => loadFavorites());
    ever(mainController.syncSuccessTrigger, (_) => loadFavorites());
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    try {
      final list = await repository.getFavoriteProducts();
      favorites.assignAll(list);
    } catch (e) {
      debugPrint('Failed to load favorites: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavoritesController());

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Favorite Products', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.favorites.isEmpty) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 3));
        }
        if (controller.favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border_rounded, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text('No favorites yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Products you mark as favorite will show up here', style: TextStyle(color: Colors.grey.shade400, fontSize: 13), textAlign: TextAlign.center),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 20),
          itemCount: controller.favorites.length,
          itemBuilder: (context, index) {
            final product = controller.favorites[index];
            return ProductCard(product: product);
          },
        );
      }),
    );
  }
}
