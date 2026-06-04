import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/dashboard/presentation/dashboard_provider.dart';
import '../theme/app_theme.dart';

class ClockWidget extends ConsumerWidget {
  const ClockWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeAsync = ref.watch(timeProvider);

    return timeAsync.when(
      data: (time) {
        String timeStr = DateFormat('hh:mm a', 'en').format(time);
        String dayName = DateFormat('EEEE', 'ar').format(time);
        String dateStr = DateFormat('yyyy/MM/dd', 'en').format(time);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              timeStr,
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontFamily: 'Ruqaa',
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(width: 15),
            Container(width: 1, height: 25, color: AppColors.border),
            const SizedBox(width: 15),
            Text(
              dayName,
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 25,
                fontWeight: FontWeight.bold,
                fontFamily: 'Ruqaa',
              ),
            ),
            const SizedBox(width: 15),
            Container(width: 1, height: 25, color: AppColors.border),
            const SizedBox(width: 15),
            Text(
              dateStr,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 15,
                fontFamily: 'Ruqaa',
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.access_time_filled, color: AppColors.goldAccent, size: 20),
          ],
        );
      },
      loading: () => const SizedBox(),
      error: (_, _) => const SizedBox(),
    );
  }
}