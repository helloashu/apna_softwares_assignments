import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/local/product_local_data_source.dart';
import '../../data/datasources/remote/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import '../controllers/product_controller.dart';
import '../controllers/sync_queue_controller.dart';
import '../services/connectivity_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core
    Get.lazyPut(() => Dio(BaseOptions(
      baseUrl: 'https://app.apnabillbook.com/api/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    )));
    Get.lazyPut(() => Connectivity());
    Get.lazyPut(() => AppDatabase());

    // Data Sources
    Get.lazyPut<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(dio: Get.find()),
    );
    Get.lazyPut<ProductLocalDataSource>(
      () => ProductLocalDataSourceImpl(db: Get.find()),
    );

    // Repositories
    Get.lazyPut<ProductRepository>(
      () => ProductRepositoryImpl(
        remoteDataSource: Get.find(),
        localDataSource: Get.find(),
        connectivity: Get.find(),
      ),
    );

    // Use Cases
    Get.lazyPut(() => GetProductsUseCase(Get.find()));
    Get.lazyPut(() => ToggleFavoriteUseCase(Get.find()));
    Get.lazyPut(() => SearchProductsUseCase(Get.find()));

    // Services
    Get.put(ConnectivityService(Get.find()), permanent: true);

    // Controllers
    Get.lazyPut(() => SyncQueueController(
      repository: Get.find(),
      connectivityService: Get.find(),
    ));
    Get.lazyPut(() => ProductController(
      getProductsUseCase: Get.find(),
      toggleFavoriteUseCase: Get.find(),
      searchProductsUseCase: Get.find(),
      connectivityService: Get.find(),
    ));
  }
}
