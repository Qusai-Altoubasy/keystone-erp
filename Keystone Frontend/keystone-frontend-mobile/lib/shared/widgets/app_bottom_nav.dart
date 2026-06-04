import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import '../../features/dashboard/presentation/dashboard_provider.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends ConsumerWidget {
  const AppBottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(dashboardSectionProvider);

    int? navIndex;
    if (section == DashboardSection.sales) {
      navIndex = 0;
    }
    else if (section == DashboardSection.analytics) {
      navIndex = 1;
    }
    else if (section == DashboardSection.customers) {
      navIndex = 2;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.burgundyMid,
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withValues(alpha: .3),
          )
        ],
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
          child: GNav(
            tabBorderRadius: 200,
            rippleColor: AppColors.goldAccent.withValues(alpha: .3),
            hoverColor: AppColors.goldAccent.withValues(alpha: .1),
            gap: 8,
            activeColor: AppColors.goldAccent,
            iconSize: 24,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            duration: const Duration(milliseconds: 400),
            tabBackgroundColor: AppColors.goldAccent.withValues(alpha: .1),
            color: AppColors.textMuted,
            selectedIndex: navIndex ?? -1,
            onTabChange: (index) {
              final notifier = ref.read(dashboardSectionProvider.notifier);
              if (index == 0) notifier.state = DashboardSection.sales;
              if (index == 1) notifier.state = DashboardSection.analytics;
              if (index == 2) notifier.state = DashboardSection.customers;
            },
            tabs: const [
              GButton(
                icon: Icons.bar_chart_rounded,
                text: 'المبيعات',
                textStyle: TextStyle(fontFamily: 'Almarai', color: AppColors.goldAccent, fontWeight: FontWeight.bold),
              ),
              GButton(
                icon: Icons.analytics_rounded,
                text: 'الرئيسية',
                textStyle: TextStyle(fontFamily: 'Almarai', color: AppColors.goldAccent, fontWeight: FontWeight.bold),
              ),
              GButton(
                icon: Icons.people_alt_rounded,
                text: 'الزبائن',
                textStyle: TextStyle(fontFamily: 'Almarai', color: AppColors.goldAccent, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}