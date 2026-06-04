import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';


final productRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return ProductRepository(dio);
});

class ProductRepository {
  final Dio _dio;
  ProductRepository(this._dio);

  Future<List<Product>> getAllProducts() async {
    final response = await _dio.get('/products');
    return (response.data as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }

  Future<Product> updateProduct(Product product) async {
    final response = await _dio.patch(
        "/products/${product.id}",
        queryParameters: {"price": product.price, "qty": product.quantity, "purchasePrice": product.purchasePrice}
    );
    return Product.fromJson(response.data);
  }

  Future<List<SaleItemSummaryDTO>> getSalesItem (int productId) async {
    final response = await _dio.get("/sales/sales-item/$productId");
    return (response.data as List)
        .map((json)=> SaleItemSummaryDTO.fromJson(json)).toList();
  }

  Future<Product> addNewProduct(Product product) async {
    final response = await _dio.post(
      "/products",
      data: product.toJson()
    );
    return Product.fromJson(response.data);
  }

}