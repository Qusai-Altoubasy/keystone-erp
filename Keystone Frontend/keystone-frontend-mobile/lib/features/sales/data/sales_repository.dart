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

  Future<List<SaleSummary>> getSalesSummaryWithDeliveredStatus() async {
    final response = await _dio.get('/sales/getSalesSummaryWithDeliveredStatus');
    return (response.data as List)
        .map((e) => SaleSummary.fromJson(e))
        .toList();
  }

  Future<List<SaleSummary>> getSalesSummaryWithVerifiedStatus({ DateTime? start, DateTime? end }) async {
    final response = await _dio.get(
        '/sales/getSalesSummaryWithVerifiedStatus',
        queryParameters: {
          if (start != null) 'start': start.toIso8601String(),
          if (end != null) 'end': end.toIso8601String(),
        },
    );
    return (response.data as List)
        .map((e) => SaleSummary.fromJson(e))
        .toList();
  }

  Future<List<SaleItemStatus>> getItemsByStatus(String status) async {
    final response = await _dio.get('/sales/items/by-status/$status');
    return (response.data as List)
        .map((e) => SaleItemStatus.fromJson(e))
        .toList();
  }

  Future<SaleResponse> getSaleById(int id) async {
    final response = await _dio.get('/sales/$id');
    return SaleResponse.fromJson(response.data);
  }

  Future<void> deleteSale(int id) async {
    await _dio.delete('/sales/$id');
  }

  Future<void> deleteSaleItem(int itemId) async {
    await _dio.delete('/sales/items/$itemId');
  }

  Future<SaleSummary> updateAllItemsStatus(int saleId, String status) async {
    final response = await _dio.patch(
      '/sales/$saleId/status',
      queryParameters: {'status': status},
    );
    return SaleSummary.fromJson(response.data);
  }

  Future<SaleItemStatus> updateSingleItemStatus(int itemId, String status) async {
    final response = await _dio.patch(
      '/sales/items/$itemId/status',
      queryParameters: {'status': status},
    );
    return SaleItemStatus.fromJson(response.data);
  }

  Future<SaleSummary> payAmount(int saleId, double amount) async {
    final response = await _dio.patch(
      '/sales/$saleId/pay',
      queryParameters: {'amount': amount},
    );
    return SaleSummary.fromJson(response.data);
  }

  Future<SaleSummary> createSale(SaleRequest sale) async {
    final response = await _dio.post(
        '/sales/create',
        data: sale.toJson()
    );
    return SaleSummary.fromJson(response.data);
  }
}