import 'package:keystone_frontend/features/analytics/domain/analytics_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

final analyticsRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AnalyticsRepository(dio);
});


class AnalyticsRepository {
  final Dio _dio;
  AnalyticsRepository(this._dio);

  Future<MainAnalyticsResponse> getMainAnalytics() async {
    final response = await _dio.get("/analytics/main");
    return MainAnalyticsResponse.fromJson(response.data);
  }
}