import 'package:dio/dio.dart';

import '../../../../core/core.dart';
import '../models/product_model.dart';
import 'product_endpoint.dart';

class ProductRemoteDataSource {
  const ProductRemoteDataSource(this._dio);

  final Dio _dio;

  // Get all products
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get<Object?>(ProductEndpoint.products);

      final data = response.data;

      if (data is! List<dynamic>) {
        throw const ApiException(message: 'Invalid products response.');
      }

      return data
          .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on TypeError {
      throw const ApiException(message: 'Invalid product data format.');
    }
  }

  // Get product by ID
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _dio.get<Object?>(ProductEndpoint.productById(id));

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw const ApiException(message: 'Invalid product response.');
      }

      return ProductModel.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on TypeError {
      throw const ApiException(message: 'Invalid product data format.');
    }
  }
}
