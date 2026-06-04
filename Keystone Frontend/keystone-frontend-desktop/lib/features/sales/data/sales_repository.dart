import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/sales_models.dart';

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  final dio = ref.read(dioProvider);
  return SalesRepository(dio);
});

class SalesRepository {
  final Dio _dio;

  SalesRepository(this._dio);

  Future<List<SaleSummary>> getSalesSummary() async {
    try {
      final response = await _dio.get('/sales/summary');
      return (response.data as List)
          .map((e) => SaleSummary.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب ملخص المبيعات: $e');
    }
  }

  Future<List<SaleItemStatus>> getItemsByStatus(String status) async {
    try {
      final response = await _dio.get('/sales/items/by-status/$status');
      return (response.data as List)
          .map((e) => SaleItemStatus.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('فشل جلب المبيعات للحالة $status: $e');
    }
  }

  Future<SaleResponse> getSaleById(int id) async {
    try {
      final response = await _dio.get('/sales/$id');
      return SaleResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل الفاتورة');
    }
  }

  Future<void> deleteSale(int id) async {
    await _dio.delete('/sales/$id');
  }

  Future<void> deleteSaleItem(int itemId) async {
    await _dio.delete('/sales/items/$itemId');
  }

  Future<SaleSummary> updateAllItemsStatus(int saleId, String status) async {
    try {
      final response = await _dio.patch(
        '/sales/$saleId/status',
        queryParameters: {'status': status},
      );
      return SaleSummary.fromJson(response.data);
    } catch (e) {
      throw Exception('فشل تحديث حالة الفاتورة بالكامل: $e');
    }
  }

  Future<SaleItemStatus> updateSingleItemStatus(int itemId, String status) async {
    try {
      final response = await _dio.patch(
        '/sales/items/$itemId/status',
        queryParameters: {'status': status},
      );
      return SaleItemStatus.fromJson(response.data);
    } catch (e) {
      throw Exception('فشل تحديث حالة العنصر: $e');
    }
  }

  Future<SaleSummary> payAmount(int saleId, double amount) async {
    try {
      final response = await _dio.patch(
        '/sales/$saleId/pay',
        queryParameters: {'amount': amount},
      );
      return SaleSummary.fromJson(response.data);
    } catch (e) {
      throw Exception('فشل عملية الدفع: $e');
    }
  }

  Future<SaleSummary> createSale(SaleRequest sale) async {
    try{
      final response = await _dio.post(
        '/sales/create',
        data: sale.toJson()
      );
      return SaleSummary.fromJson(response.data);
    }catch(e){
      throw Exception("فشل عملية البيع");
    }
  }


}