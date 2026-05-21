import 'package:flutter_test/flutter_test.dart';
import 'package:apna_softwares_assignments/data/models/product_model.dart';
import 'package:apna_softwares_assignments/domain/entities/product_entity.dart';

void main() {
  group('ProductModel Tests', () {
    test('should parse ProductModel from JSON correctly', () {
      final json = {
        'id': 123,
        'name': 'Test Product',
        'description': 'Test Description',
        'mrp': 100.0,
        'price': 80.0,
        'productImage': 'http://image.url',
        'isFavorite': 1,
        'syncStatus': 0,
      };

      final model = ProductModel.fromJson(json);

      expect(model.id, 123);
      expect(model.name, 'Test Product');
      expect(model.description, 'Test Description');
      expect(model.mrp, 100.0);
      expect(model.price, 80.0);
      expect(model.productImage, 'http://image.url');
      expect(model.isFavorite, true);
      expect(model.syncStatus, SyncStatus.synced);
    });

    test('should convert ProductModel to JSON correctly', () {
      const model = ProductModel(
        id: 123,
        name: 'Test Product',
        description: 'Test Description',
        mrp: 100.0,
        price: 80.0,
        productImage: 'http://image.url',
        isFavorite: true,
        syncStatus: SyncStatus.pending,
      );

      final json = model.toJson();

      expect(json['id'], 123);
      expect(json['name'], 'Test Product');
      expect(json['description'], 'Test Description');
      expect(json['mrp'], 100.0);
      expect(json['price'], 80.0);
      expect(json['productImage'], 'http://image.url');
      expect(json['isFavorite'], 1);
      expect(json['syncStatus'], SyncStatus.pending.index);
    });
  });
}
