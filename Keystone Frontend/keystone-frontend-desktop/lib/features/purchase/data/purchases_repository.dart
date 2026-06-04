import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/purchase_models.dart';

final purchasesRepositoryProvider = Provider<PurchasesRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return PurchasesRepository(dio);
});

class PurchasesRepository {
  final Dio _dio;
  PurchasesRepository(this._dio);

  Future<List<PurchaseDetailResponse>> getHistory({ DateTime? start, DateTime? end }) async {
    try {
      final response = await _dio.get(
        '/purchases/history',
        queryParameters: {
          if (start != null) 'start': start.toIso8601String(),
          if (end != null) 'end': end.toIso8601String(),
        },
      );
      return (response.data as List)
          .map((e) => PurchaseDetailResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب سجل المشتريات: $e');
    }
  }

  Future<PurchaseDetailResponse> getDetails(int id) async {
    try {
      final response = await _dio.get('/purchases/$id/details');
      return PurchaseDetailResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('فشل تحميل تفاصيل الفاتورة: $e');
    }
  }

  Future<void> createPurchase(PurchaseRequest request) async {
    try {
      await _dio.post('/purchases', data: request.toJson());
    } catch (e) {
      throw Exception('فشل إنشاء فاتورة المشتريات: $e');
    }
  }

  Future<String> deletePurchase(int id) async {
    final response = await _dio.delete("/purchases/$id");
    return response.data["message"];
  }

  Future<String> deleteItem(int id) async{
    final response = await _dio.delete("/purchases/item/$id");
    return response.data["message"];
  }



}
