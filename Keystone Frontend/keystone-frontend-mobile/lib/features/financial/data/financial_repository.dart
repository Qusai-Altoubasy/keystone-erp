import 'package:keystone_frontend/features/financial/domain/financial_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

final financialRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return FinancialRepository(dio);
});

class FinancialRepository {
  final Dio _dio;

  FinancialRepository(this._dio);

  Future<FinancialResponseDTO> getFinancialStatement({DateTime? start, DateTime? end}) async {
    final response = await _dio.get(
        "/financial",
      queryParameters: {
        if (start != null) 'start': start.toIso8601String(),
        if (end != null) 'end': end.toIso8601String(),
      }
    );
    return FinancialResponseDTO.fromJson(response.data);
  }

  Future<void> payAmount(double amount) async {
    await _dio.post(
        "/financial/createPaymentRecord",
        queryParameters: {"amount": amount}
    );
  }

  Future<String> deleteRecord(int id) async {
    final response = await _dio.delete("/financial/$id");
    return response.data["message"];
  }

  Future<int> getSaleId(int id) async {
    final response = await _dio.get("/financial/details/$id");
    return response.data["saleId"];
  }
}