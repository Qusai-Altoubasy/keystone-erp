import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

class AppTableSkeleton extends StatelessWidget {
  const AppTableSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) => const _SkeletonRow(),
          childCount: 5,
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final Color baseColor = AppColors.burgundyLight.withValues(alpha: 0.1);
    final Color highlightColor = Colors.white.withValues(alpha: 0.4);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 150),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SkeletonBone(width: MediaQuery.of(context).size.width * 0.4, height: 18),
                const _SkeletonBone(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 12),

            const _SkeletonBone(width: double.infinity, height: 12),
            const SizedBox(height: 8),
            const _SkeletonBone(width: 150, height: 12),

            const Divider(color: AppColors.border, height: 32, thickness: 0.5),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      _SkeletonBone(width: 16, height: 16, borderRadius: 4),
                      SizedBox(width: 8),
                      _SkeletonBone(width: 80, height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBone extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _SkeletonBone({
    required this.width,
    required this.height,
    this.borderRadius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}