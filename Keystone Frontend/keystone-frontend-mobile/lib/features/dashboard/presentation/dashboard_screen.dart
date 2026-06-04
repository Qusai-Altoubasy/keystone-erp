import 'package:keystone_frontend/features/analytics/presentation/analytics_screen.dart';
import 'package:keystone_frontend/features/customer/presentation/customer_screen.dart';
import 'package:keystone_frontend/features/financial/presentation/financial_screen.dart';
import 'package:keystone_frontend/features/product/presentation/product_screen.dart';
import 'package:keystone_frontend/features/purchase/presentation/purchases_screen.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:keystone_frontend/shared/widgets/app_section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../sales/presentation/sales_screen.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSection = ref.watch(dashboardSectionProvider);
    final pageController = PageController(initialPage: currentSection.index);

    ref.listen(dashboardSectionProvider, (previous, next) {
      if (pageController.hasClients && pageController.page?.round() != next.index) {
        pageController.animateToPage(
          next.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    return PopScope(
      canPop: currentSection.index == 1,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (currentSection.index != 1) {
          ref.read(dashboardSectionProvider.notifier).state = DashboardSection.analytics;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.burgundyMid,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "اللَّهُــمَّ صَلِّ وَسَـــلِّمْ وَبَارِكْ على نَبِيِّنَـــا مُحمَّد",
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textMuted,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(0.5),
            child: Container(
              color: AppColors.border,
              height: 0.5,
            ),
          ),
          iconTheme: const IconThemeData(color: AppColors.goldAccent),
        ),

        drawer: _buildAppDrawer(ref, context),

        body: PageView(
          controller: pageController,
          physics: const ClampingScrollPhysics(),
          onPageChanged: (index) {
            ref.read(dashboardSectionProvider.notifier).state = DashboardSection.values[index];
          },
          children: const [
            SalesScreen(),
            AnalyticsScreen(),
            CustomerScreen(),
            ProductScreen(),
            FinancialScreen(),
            PurchasesScreen(),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }

  Widget _buildAppDrawer(WidgetRef ref, BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.burgundyDark,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
                color: AppColors.burgundyMid,
                border: Border(bottom: BorderSide(color: AppColors.goldAccent, width: 0.5))
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.card_giftcard, color: AppColors.goldAccent, size: 50),
                SizedBox(height: 10),
                Text(
                  "كيستون",
                  style: TextStyle(
                    color: AppColors.textSoftWhite,
                    fontFamily: 'Ruqaa',
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
          AppSectionTitle(title: "التنقلات",icon:  Icons.navigation_outlined),
          _drawerItem(
              Icons.inventory_outlined,
              "المستودع",
                  () {
                    ref.read(dashboardSectionProvider.notifier).state = DashboardSection.inventory;
                    Navigator.pop(context);
                  }
          ),
          _drawerItem(
              Icons.account_balance_wallet_outlined,
              "المالية",
                  () {
                    ref.read(dashboardSectionProvider.notifier).state = DashboardSection.financial;
                    Navigator.pop(context);
                  }
          ),
          _drawerItem(
              Icons.shopping_cart_outlined,
              "المشتريات",
                  () {
                ref.read(dashboardSectionProvider.notifier).state = DashboardSection.purchases;
                Navigator.pop(context);
              }
          ),
          SizedBox(height: 10,),
          AppGradientDivider(),
          AppSectionTitle(title: "طباعة التقارير",icon:  Icons.local_print_shop_outlined),
          _drawerItem(
              Icons.report_gmailerrorred_outlined,
              "الجملة",
                  (){

              }
          ),
          _drawerItem(
              Icons.report_gmailerrorred_outlined,
              "الفيس بوك",
                  (){

              }
          ),
          _drawerItem(
              Icons.report_gmailerrorred_outlined,
              "الفيس بوك مصاحف",
                  (){

              }
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.goldAccent, size: 20),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSoftWhite,
          fontFamily: 'Almarai',
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }

}