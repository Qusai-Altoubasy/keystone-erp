import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SalesTableSkeleton extends StatelessWidget {
  final int rows;

  const SalesTableSkeleton({
    super.key,
    this.rows = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SkeletonHeader(),
        const Divider(color: AppColors.border, height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: rows,
            itemBuilder: (_, index) => _SkeletonRow(
              isEven: index.isEven,
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.black12,
      child: const Row(
        children: [
          _SkeletonBox(flex: 1),
          _SkeletonBox(flex: 2),
          _SkeletonBox(flex: 3),
          _SkeletonBox(flex: 2),
          _SkeletonBox(flex: 2),
        ],
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  final bool isEven;

  const _SkeletonRow({required this.isEven});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isEven
            ? Colors.transparent
            : Colors.white.withValues(alpha: 0.02),
        border: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: const Row(
        children: [
          _SkeletonBox(flex: 1),
          _SkeletonBox(flex: 2),
          _SkeletonBox(flex: 3),
          _SkeletonBox(flex: 2),
          _SkeletonBox(flex: 2),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final int flex;

  const _SkeletonBox({required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        height: 14,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
