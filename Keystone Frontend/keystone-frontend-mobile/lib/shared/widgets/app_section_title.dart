import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppSectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;

  const AppSectionTitle({
    super.key,
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.goldAccent,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldAccent.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          if (icon != null) ...[
            Icon(
              icon,
              color: AppColors.goldAccent.withValues(alpha: 0.8),
              size: 20,
            ),
            const SizedBox(width: 10),
          ],

          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontFamily: 'Ruqaa',
              color: AppColors.goldAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}