import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppGradientDivider extends StatelessWidget {
  final double height;
  final double opacity;

  const AppGradientDivider({
    super.key,
    this.height = 1.5,
    this.opacity = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.goldAccent.withValues(alpha: opacity),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}