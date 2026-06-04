import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/theme/app_theme.dart';
import '../domain/product_model.dart';

class SalesItemDialog extends ConsumerWidget {
  final int productId;
  const SalesItemDialog({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(salesItemProvider(productId));

    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 650,
        height: 700,
        padding: const EdgeInsets.all(28),
        child: productAsync.when(
          error: (err, _) => Center(
            child: Text(
              "خطأ في تحميل البيانات: $err",
              style: const TextStyle(color: Colors.red),
            ),
          ),
          loading: () => const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.goldAccent,
              ),
            ),
          ),
          data: (salesItems) => _buildDataState(context, salesItems),
        ),
      ),
    );
  }

  Widget _buildDataState(BuildContext context, List<SaleItemSummaryDTO> salesItems) {
    return Column(
      children: [
        // Header
        _buildHeader(context, salesItems.length),
        const SizedBox(height: 24),

        // Statistics Cards
        _buildStatisticsRow(salesItems),
        const SizedBox(height: 24),

        // Divider
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.goldAccent.withValues(alpha: 0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Sales List
        Expanded(
          child: salesItems.isEmpty
              ? _buildEmptyState()
              : _buildSalesList(salesItems),
        ),
      ],
    );
  }

  // Header
  Widget _buildHeader(BuildContext context, int count) {
    return Row(
      children: [
        // Close Button
        Container(
          decoration: BoxDecoration(
            color: AppColors.burgundyDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.3),
            ),
          ),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSoftWhite),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'إغلاق',
          ),
        ),

        const SizedBox(width: 16),

        // Title with Icon
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.1),
                  AppColors.burgundyDark.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.analytics_outlined,
                    color: AppColors.goldAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تفاصيل المبيعات',
                      style: TextStyle(
                        fontFamily: 'Ruqaa',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.goldAccent,
                      ),
                    ),
                    Text(
                      '$count عملية بيع',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontFamily: 'Almarai',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Statistics Row
  Widget _buildStatisticsRow(List<SaleItemSummaryDTO> salesItems) {
    final totalQuantity = salesItems.fold<int>(
      0,
          (sum, item) => sum + item.quantity,
    );

    final avgQuantity = salesItems.isEmpty
        ? 0
        : (totalQuantity / salesItems.length).round();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.shopping_cart_outlined,
            label: 'إجمالي الكمية',
            value: '$totalQuantity قطعة',
            color: const Color(0xFF4CAF50),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.insights_outlined,
            label: 'متوسط الكمية',
            value: '$avgQuantity قطعة',
            color: AppColors.goldAccent,
          ),
        ),
      ],
    );
  }

  // Statistic Card
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontFamily: 'Almarai',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.inventory_2_outlined,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 60,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد مبيعات',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textSoftWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لم يتم تسجيل أي عملية بيع لهذا المنتج بعد',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontFamily: 'Almarai',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Sales List
  Widget _buildSalesList(List<SaleItemSummaryDTO> salesItems) {
    final sortedItems = List<SaleItemSummaryDTO>.from(salesItems)
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView.builder(
      itemCount: sortedItems.length,
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        return _buildSaleCard(item, index);
      },
    );
  }

  // Sale Card
  Widget _buildSaleCard(SaleItemSummaryDTO item, int index) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'ar');
    final timeFormat = DateFormat('hh:mm a', 'ar');
    final formattedDate = dateFormat.format(item.date);
    final formattedTime = timeFormat.format(item.date);

    final isHighQuantity = item.quantity >= 1000;
    final cardColor = isHighQuantity
        ? const Color(0xFF2E7D32).withValues(alpha: 0.2)
        : AppColors.burgundyDark.withValues(alpha: 0.5);
    final accentColor = isHighQuantity
        ? const Color(0xFF4CAF50)
        : AppColors.goldAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Index Badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accentColor,
                    accentColor.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.label_outline,
                        color: accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            color: AppColors.textSoftWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Almarai',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: AppColors.textMuted,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontFamily: 'Almarai',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.access_time,
                        color: AppColors.textMuted,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formattedTime,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Quantity Badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2,
                    color: accentColor,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.quantity}',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'قطعة',
                    style: TextStyle(
                      color: accentColor.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontFamily: 'Almarai',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}