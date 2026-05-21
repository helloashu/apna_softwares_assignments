import '../../domain/repositories/product_repository.dart';

class ToggleFavoriteUseCase {
  final ProductRepository repository;

  ToggleFavoriteUseCase(this.repository);

  Future<void> execute(int productId, bool isFavorite) {
    return repository.toggleFavorite(productId, isFavorite);
  }
}
