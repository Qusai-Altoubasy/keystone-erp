import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/network/api_error.dart';
import '../widgets/app_toast.dart';

class RunAction {
  static Future<void> run(
      BuildContext context, {
        required Future<void> Function() action,
        Function()? onSuccess,
      }) async {
    try {
      await action();
      if (onSuccess != null) onSuccess();
    } catch (e) {
      String errorMessage = "حدث خطأ غير متوقع";

      if (e is DioException && e.error is ApiException) {
        errorMessage = (e.error as ApiException).error.message;
      }

      if (context.mounted) {
        AppToast.error(context, errorMessage);
      }

      rethrow;
    }
  }
}