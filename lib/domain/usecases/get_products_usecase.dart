import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository repository;

  GetProductsUseCase(this.repository);

  Future<List<ProductEntity>> execute({required int page, bool forceRefresh = false}) {
    return repository.getProducts(page: page, forceRefresh: forceRefresh);
  }
}
