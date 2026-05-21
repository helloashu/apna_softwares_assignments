import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductResponse> getProducts({required int page, int pageSize = 10});
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;
  static const String baseUrl = 'https://app.apnabillbook.com/api/product';
  static const String storeId = '4ad3de84-bcaa-4bb2-9eb9-1846844e3314';

  ProductRemoteDataSourceImpl({required this.dio});

  @override
  Future<ProductResponse> getProducts({required int page, int pageSize = 10}) async {
    debugPrint('Fetching products from remote: page $page, pageSize $pageSize');
    try {
      final response = await dio.get(
        'product',
        queryParameters: {
          'storeId': storeId,
          'page': page,
          'pageSize': pageSize,
        },
      );

      debugPrint('Remote response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        return ProductResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error in getProducts remote: $e');
      rethrow;
    }
  }
}
