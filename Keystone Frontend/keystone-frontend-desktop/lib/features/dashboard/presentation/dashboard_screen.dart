import 'package:keystone_frontend/features/customer/presentation/customer_screen.dart';
import 'package:keystone_frontend/features/financial/presentation/financial_screen.dart';
import 'package:keystone_frontend/features/product/presentation/product_screen.dart';
import 'package:keystone_frontend/features/purchase/presentation/purchases_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/clock.dart';
import '../../../shared/widgets/navigation_sidebar.dart';
import '../../sales/presentation/sales_screen.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSection = ref.watch(dashboardSectionProvider);
    final isVisible = ref.watch(isSidebarVisibleProvider);

    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isVisible ? 280 : 0,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              child: const NavigationSidebar(),
            ),
            Expanded(
              child: Column(
                children: [
                  _buildTopHeader(ref, isVisible),
                  Expanded(child: _buildBody(currentSection)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(WidgetRef ref, bool isVisible) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.burgundyMid,
      child: Row(
        children: [
          HoverButton(
            icon:
            isVisible ? Icons.menu_open : Icons.menu,
            onPressed: () {
              ref.read(isSidebarVisibleProvider.notifier).state = !isVisible;
            },
          ),
          SizedBox(width: 20,),
          const Text(
              "اللَّهُــمَّ صَلِّ وَسَـــلِّمْ وَبَارِكْ على نَبِيِّنَـــا مُحمَّد",
              style: TextStyle(
                fontFamily: 'Ruqaa',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
              )
          ),
          const Spacer(),
          const ClockWidget(),
        ],
      ),
    );
  }

  Widget _buildBody(DashboardSection section) {
    switch (section) {
      case DashboardSection.sales:
        return const SalesScreen();
      case DashboardSection.customers:
        return const CustomerScreen();
      case DashboardSection.inventory:
        return const ProductScreen();
      case DashboardSection.purchases:
        return const PurchasesScreen();
      default:
        return const FinancialScreen();
    }
  }

}