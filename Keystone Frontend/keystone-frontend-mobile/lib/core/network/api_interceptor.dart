import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'api_error.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-API-KEY'] = ApiConfig.apiKey;

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    ApiError apiError;

    if (err.response?.data != null && err.response?.data is Map) {
      apiError = ApiError.fromJson(err.response!.data);
    } else {
      apiError = _handleNetworkError(err);
    }

    return handler.next(
        DioException(
          requestOptions: err.requestOptions,
          error: ApiException(apiError),
          type: DioExceptionType.unknown,
        )
    );
  }

  ApiError _handleNetworkError(DioException err) {
    String msg = "حدث خطأ في الاتصال بالسيرفر";
    if (err.type == DioExceptionType.connectionTimeout) msg = "انتهت مهلة الاتصال";
    if (err.type == DioExceptionType.connectionError) msg = "لا يوجد اتصال بالإنترنت";

    return ApiError(
      status: 0,
      errorType: "NETWORK_ERROR",
      message: msg,
      path: err.requestOptions.path,
      timestamp: DateTime.now(),
    );
  }
}