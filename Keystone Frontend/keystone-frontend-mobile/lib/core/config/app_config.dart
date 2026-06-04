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

  Future<List<LookupItem>> getProductsLookup()async{
    try{
      final response = await _dio.get('/products/lookup');
      return (response.data as List)
          .map((e)=> LookupItem.fromJson(e)).toList();
    } catch (e) {
      throw Exception('فشل اعداد التطبيق : $e');
    }

  }

  Future<List<LookupItem>> getCustomersLookup()async{
    try{
      final response = await _dio.get('/customers/lookup');
      return (response.data as List)
          .map((e)=> LookupItem.fromJson(e)).toList();
    } catch (e) {
      throw Exception('فشل اعداد التطبيق : $e');
    }

  }
}

class AppInitialData {
  final List<LookupItem> products;
  final List<LookupItem> customers;
  AppInitialData({required this.products, required this.customers});
}
class LookupItem{
  int id;
  String name;

  LookupItem(this.id, this.name);

  factory LookupItem.fromJson (Map<String, dynamic> json){
    return LookupItem(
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
    products: results[0],
    customers: results[1],
  );

});