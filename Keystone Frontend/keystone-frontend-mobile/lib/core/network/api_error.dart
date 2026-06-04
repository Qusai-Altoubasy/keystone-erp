import 'package:dio/dio.dart';

class ApiError {
  final DateTime timestamp;
  final int status;
  final String errorType;
  final String message;
  final String path;

  ApiError({
    required this.timestamp,
    required this.status,
    required this.errorType,
    required this.message,
    required this.path,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      timestamp: DateTime.tryParse(json['timestamp']) ?? DateTime.now(),
      status: json['status'] ?? 500,
      errorType: json['error_type'] ?? 'UNKNOWN_ERROR',
      message: json['message'] ?? 'حدث خطأ غير متوقع',
      path: json['path'] ?? '',
    );
  }

  static String getErrorMessage(Object e) {
    if (e is DioException && e.error is ApiException) {
      return (e.error as ApiException).error.message;
    }
    return "حدث خطأ غير متوقع";
  }
}

class ApiException implements Exception {
  final ApiError error;
  ApiException(this.error);
}