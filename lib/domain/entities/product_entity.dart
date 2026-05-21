enum SyncStatus { synced, pending, failed, syncing }

class ProductEntity {
  final int id;
  final String name;
  final String? description;
  final double mrp;
  final double? price;
  final String? productImage;
  final bool isFavorite;
  final SyncStatus syncStatus;

  const ProductEntity({
    required this.id,
    required this.name,
    this.description,
    required this.mrp,
    this.price,
    this.productImage,
    this.isFavorite = false,
    this.syncStatus = SyncStatus.synced,
  });

  ProductEntity copyWith({
    int? id,
    String? name,
    String? description,
    double? mrp,
    double? price,
    String? productImage,
    bool? isFavorite,
    SyncStatus? syncStatus,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      mrp: mrp ?? this.mrp,
      price: price ?? this.price,
      productImage: productImage ?? this.productImage,
      isFavorite: isFavorite ?? this.isFavorite,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
