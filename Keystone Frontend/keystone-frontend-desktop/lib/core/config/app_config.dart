import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';


final appConfigRepoProvider = Provider<AppConfigRepo>((ref) {
  final dio = ref.read(dioProvider);
  return AppConfigRepo(dio);
});


class AppConfigRepo {
  final Dio _dio;

  AppConfigRepo(this._dio);

  Future<List<ProductsLookup>> getProductsLookup()async{
    try{
      final response = await _dio.get('/products/lookup');
      return (response.data as List)
          .map((e)=> ProductsLookup.fromJson(e)).toList();
    } catch (e) {
      throw Exception('فشل اعداد التطبيق : $e');
    }

  }

  Future<List<CustomersLookup>> getCustomersLookup()async{
    try{
      final response = await _dio.get('/customers/lookup');
      return (response.data as List)
          .map((e)=> CustomersLookup.fromJson(e)).toList();
    } catch (e) {
      throw Exception('فشل اعداد التطبيق : $e');
    }

  }
}

class AppInitialData {
  final List<ProductsLookup> products;
  final List<CustomersLookup> customers;
  AppInitialData({required this.products, required this.customers});
}
class CustomersLookup{
  int id;
  String name;

  CustomersLookup(this.id, this.name);

  factory CustomersLookup.fromJson (Map<String, dynamic> json){
    return CustomersLookup(
      json['id'],
      json['name']
    );
  }
}

class ProductsLookup{
  int id;
  String name;

  ProductsLookup(this.id, this.name);

  factory ProductsLookup.fromJson (Map<String, dynamic> json){
    return ProductsLookup(
        json['id'],
        json['name']
    );
  }
}

final appConfigProvider = FutureProvider <AppInitialData>((ref) async {
  final repo = ref.read(appConfigRepoProvider);

  final results = await Future.wait([
    repo.getProductsLookup(),
    repo.getCustomersLookup(),
  ]);

  return AppInitialData(
    products: results[0] as List<ProductsLookup>,
    customers: results[1] as List<CustomersLookup>,
  );

});