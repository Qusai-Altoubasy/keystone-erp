import 'package:keystone_frontend/features/analytics/presentation/sales_chart_widget.dart';
import 'package:keystone_frontend/shared/widgets/app_section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../domain/analytics_model.dart';
import 'analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.burgundyDark,
      body: analyticsAsync.when(
        error: (err, stack) => AppErrorView(error: err),
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.goldAccent,
          ),
        ),
        data: (mainAnalytics) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                AppColors.burgundyDark,
                AppColors.burgundyMid.withValues(alpha: 0.8),
                AppColors.burgundyDark,
              ],
            ),
          ),
          child: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await HapticFeedback.vibrate();
                return await ref.refresh(analyticsProvider.future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: [
                  _buildWelcomeHeader(),
                  _buildQuickStats(mainAnalytics),
                  AppSectionTitle(title: "حركة مبيعات آخر 30 يوم"),
                  _buildSalesChart(mainAnalytics.last30DaysSales),
                  AppSectionTitle(title: "تنبيهات المخزون"),
                  ...mainAnalytics.products.map((product) => _buildProductRiskItem(product)),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "أهلاً بك في كيستون",
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: AppColors.textSoftWhite,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 0),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(MainAnalyticsResponse data) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildMainCard(
            title: "إجمالي قيمة مبيعات اليوم",
            value: data.totalSalesAmount.toStringAsFixed(2),
            icon: Icons.account_balance_wallet_rounded,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSecondaryCard(
                  "الأرباح الصافية",
                  data.totalSalesProfit.toStringAsFixed(2),
                  Icons.trending_up_rounded,
                  Colors.greenAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSecondaryCard(
                  "عدد الطلبات",
                  "${data.salesCount}",
                  Icons.local_mall_rounded,
                  AppColors.goldAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard({required String title, required String value, required IconData icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.goldAccent.withValues(alpha: 0.15),
            AppColors.burgundyLight.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontFamily: 'Almarai',
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "$value د.أ",
                  style: const TextStyle(
                    color: AppColors.textSoftWhite,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: AppColors.goldAccent, size: 50),
        ],
      ),
    );
  }

  Widget _buildSecondaryCard(String title, String value, IconData icon, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.3),
          width: 1.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.burgundyDark,
            AppColors.burgundyMid,
            AppColors.burgundyDark,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor, size: 24),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textSoftWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontFamily: 'Almarai',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductRiskItem(ProductsRiskDTO product) {
    final isCritical = product.riskLevel == 'CRITICAL';
    final statusColor = isCritical ? Colors.redAccent : AppColors.goldAccent;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.burgundyLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(color: AppColors.textSoftWhite, fontWeight: FontWeight.bold),
                ),
                Text(
                  product.daysOfStockLeft.isInfinite || product.daysOfStockLeft.isNaN
                      ? "يكفي لـ 0 أيام تقريباً"
                      : "يكفي لـ ${product.daysOfStockLeft.toInt()} أيام تقريباً",
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                product.riskLevel,
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
              if (isCritical)
                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSalesChart(List<double> sales) {
    return SalesChartWidget(
      sales: sales,
    );
  }
}