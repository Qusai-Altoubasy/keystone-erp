import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../domain/product_model.dart';

class SalesItemScreen extends ConsumerWidget {
  final int productId;
  const SalesItemScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(salesItemProvider(productId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.goldAccent,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'سجل حركة المبيعات',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.burgundyDark,
              AppColors.burgundyMid.withValues(alpha: 0.8),
              AppColors.burgundyDark,
            ],
          ),
        ),
        child: productAsync.when(
            error: (err, stack) => AppErrorView(error: err),
            loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.goldAccent),
          ),
          data: (salesItems) => Column(
            children: [
              AppGradientDivider(),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: _buildStatisticsRow(salesItems),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        color: AppColors.goldAccent, size: 20),
                    SizedBox(width: 7),
                    Text(
                      "تفاصيل العمليات",
                      style: TextStyle(
                        color: AppColors.goldAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Almarai',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Divider(
                        color: AppColors.goldAccent,
                        thickness: 0.1,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: salesItems.isEmpty
                    ? AppEmptyState(icon: Icons.history_toggle_off_rounded, title: "لا توجد مبيعات مسجلة")
                    : _buildSalesList(salesItems),
              ),
            ],
          )
        ),
      ),
    );
  }

  Widget _buildStatisticsRow(List<SaleItemSummaryDTO> salesItems) {
    final totalQuantity = salesItems.fold<int>(0, (sum, item) => sum + item.quantity);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            "إجمالي المبيعات",
            "$totalQuantity",
            Icons.shopping_bag_outlined,
          ),
          Container(
            width: 2,
            height: 30,
            color: AppColors.goldAccent.withValues(alpha: 0.2),
          ),
          _buildStatItem(
            "عدد العمليات",
            "${salesItems.length}",
            Icons.receipt_long_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.goldAccent, size: 20),
        const SizedBox(height: 7),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontFamily: 'Almarai',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildSalesList(List<SaleItemSummaryDTO> salesItems) {

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: salesItems.length,
      itemBuilder: (context, index) => _buildSaleCard(salesItems[index], index),
    );
  }

  Widget _buildSaleCard(SaleItemSummaryDTO item, int index) {
    final formattedDate = DateFormat('yyyy/MM/dd', 'ar').format(item.date);
    final formattedTime = DateFormat('hh:mm a', 'ar').format(item.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.burgundyDark.withValues(alpha: 0.5),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.2)),
          ),
          child: const Icon(
            Icons.subdirectory_arrow_left_rounded,
            color: AppColors.goldAccent,
            size: 22,
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'Almarai',
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              const Icon(Icons.calendar_month, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                formattedDate,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.access_time, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                formattedTime,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.goldAccent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.3)),
          ),
          child: Text(
            "${item.quantity} قطع",
            style: const TextStyle(
              color: AppColors.goldAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ),
    );
  }
}