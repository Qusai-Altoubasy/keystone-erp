import 'package:flutter/material.dart';
import '../../core/network/api_error.dart';

class AppErrorView extends StatelessWidget {
  final Object error;

  const AppErrorView({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    final errorMessage = ApiError.getErrorMessage(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "يرجى التحقق من الاتصال أو المحاولة لاحقاً",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}