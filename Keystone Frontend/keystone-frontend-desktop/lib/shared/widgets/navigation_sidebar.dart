import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../features/dashboard/presentation/dashboard_provider.dart';

class NavigationSidebar extends ConsumerWidget {
  const NavigationSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(dashboardSectionProvider);
    final isVisible = ref.watch(isSidebarVisibleProvider);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isVisible ? 1.0 : 0.0,
      child: Container(
        width: 280,
        decoration: const BoxDecoration(
          color: AppColors.burgundyMid,
          border: Border(left: BorderSide(color: AppColors.border)),
        ),
        child: OverflowBox(
          minWidth: 280,
          maxWidth: 280,
          alignment: Alignment.topRight,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  children: [
                    _NavItem(
                      title: 'المبيعات',
                      icon: Icons.bar_chart,
                      isActive: section == DashboardSection.sales,
                      onTap: () => ref.read(dashboardSectionProvider.notifier).state = DashboardSection.sales,
                    ),
                    _NavItem(
                      title: 'الزبائن',
                      icon: Icons.people,
                      isActive: section == DashboardSection.customers,
                      onTap: () => ref.read(dashboardSectionProvider.notifier).state = DashboardSection.customers,
                    ),
                    _NavItem(
                      title: 'المستودع',
                      icon: Icons.inventory_2,
                      isActive: section == DashboardSection.inventory,
                      onTap: () => ref.read(dashboardSectionProvider.notifier).state = DashboardSection.inventory,
                    ),
                    _NavItem(
                      title: 'المالية',
                      icon: Icons.money,
                      isActive: section == DashboardSection.financial,
                      onTap: () => ref.read(dashboardSectionProvider.notifier).state = DashboardSection.financial,
                    ),
                    _NavItem(
                      title: 'المشتريات',
                      icon: Icons.shopping_cart_outlined,
                      isActive: section == DashboardSection.purchases,
                      onTap: () => ref.read(dashboardSectionProvider.notifier).state = DashboardSection.purchases,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.link, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Text("متصل بالسيرفر", style: TextStyle(color: Colors.green, fontSize: 10)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 45, height: 45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.goldAccent, Colors.orange]),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text("KS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(width: 30),
          Column(
            children: [
              Transform.scale(
                scaleX: 1.3,
                scaleY: 1.0,
                alignment: Alignment.centerRight,
                child: const Text(
                    "كيستون",
                    style: TextStyle(
                      fontFamily: 'Ruqaa',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSoftWhite,
                    )
                ),
              ),
              const SizedBox(height: 10,),
              Transform.scale(
                scaleX: 1.3,
                scaleY: 1.2,
                alignment: Alignment.centerRight,
                child: const Text(
                    "لأجمل بطاقات الأفراح",
                    style: TextStyle(
                      fontFamily: 'Ruqaa',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSoftWhite,
                    )
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  final ValueNotifier<bool> _isHoveredNotifier = ValueNotifier(false);

  _NavItem({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _isHoveredNotifier.value = true,
      onExit: (_) => _isHoveredNotifier.value = false,

      child: GestureDetector(
        onTap: onTap,
        child: ValueListenableBuilder<bool>(
          valueListenable: _isHoveredNotifier,
          builder: (context, isHovered, child) {
            final isHighlighted = isActive || isHovered;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              padding: EdgeInsets.symmetric(
                vertical: 12,
                horizontal: isHovered ? 28 : 20,
              ),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white10
                    : (isHovered ? Colors.white.withValues(alpha: 0.05) : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  right: BorderSide(
                      color: isActive ? AppColors.goldAccent : Colors.transparent,
                      width: 4
                  ),
                ),
              ),
              child: Row(
                children: [
                  AnimatedScale(
                    duration: const Duration(milliseconds: 200),
                    scale: isHovered ? 1.1 : 1.0,
                    child: Icon(
                        icon,
                        color: isHighlighted ? AppColors.goldAccent : AppColors.textMuted
                    ),
                  ),
                  const SizedBox(width: 15),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: isHighlighted ? AppColors.textSoftWhite : AppColors.textMuted,
                      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                    ),
                    child: Text(title),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}