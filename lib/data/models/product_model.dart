import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    super.description,
    required super.mrp,
    super.price,
    super.productImage,
    super.isFavorite = false,
    super.syncStatus = SyncStatus.synced,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      productImage: json['productImage'] as String?,
      isFavorite: (json['isFavorite'] is int) 
          ? (json['isFavorite'] as int) == 1 
          : (json['isFavorite'] ?? false),
      syncStatus: json['syncStatus'] != null 
          ? SyncStatus.values[json['syncStatus'] as int]
          : SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'mrp': mrp,
      'price': price,
      'productImage': productImage,
      'isFavorite': isFavorite ? 1 : 0,
      'syncStatus': syncStatus.index,
    };
  }

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      mrp: entity.mrp,
      price: entity.price,
      productImage: entity.productImage,
      isFavorite: entity.isFavorite,
      syncStatus: entity.syncStatus,
    );
  }
}

class ProductResponse {
  final bool status;
  final String message;
  final ProductDataWrapper data;

  ProductResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: ProductDataWrapper.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class ProductDataWrapper {
  final int totalItems;
  final List<ProductModel> data;
  final int totalPages;
  final int currentPage;
  final String? nextPage;

  ProductDataWrapper({
    required this.totalItems,
    required this.data,
    required this.totalPages,
    required this.currentPage,
    this.nextPage,
  });

  factory ProductDataWrapper.fromJson(Map<String, dynamic> json) {
    return ProductDataWrapper(
      totalItems: json['totalItems'] as int,
      data: (json['data'] as List<dynamic>).map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList(),
      totalPages: json['totalPages'] as int,
      currentPage: json['currentPage'] as int,
      nextPage: json['nextPage'] as String?,
    );
  }
}
