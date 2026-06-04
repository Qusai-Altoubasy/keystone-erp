import 'package:keystone_frontend/features/sales/presentation/sales_provider.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/sales_models.dart';

class SaleDetailsDialog extends ConsumerWidget {
  final int saleId;
  const SaleDetailsDialog({super.key, required this.saleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(saleDetailsProvider(saleId));

    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 700,
        height: 850,
        padding: const EdgeInsets.all(28),
        child: detailsAsync.when(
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
          data: (sale) => _buildContent(context, ref, sale),
        ),
      ),
    );
  }

  // MAIN CONTENT
  Widget _buildContent(BuildContext context, WidgetRef ref, SaleResponse sale) {
    return Column(
      children: [
        // Header
        _buildHeader(context, sale),

        const SizedBox(height: 24),

        // Gradient Divider
        _buildGradientDivider(),

        const SizedBox(height: 24),

        // Content
        Expanded(
          child: ListView(
            children: [
              _buildCustomerInfoCard(sale),

              const SizedBox(height: 24),

              // Items Section
              _buildItemsSection(context, ref, sale),

              const SizedBox(height: 24),

              // Gradient Divider
              _buildGradientDivider(),

              const SizedBox(height: 24),

              // Financial Summary
              _buildFinancialSummary(sale),

              const SizedBox(height: 20),

              // Gradient Divider
              _buildGradientDivider(),

              const SizedBox(height: 20),

              // Action Toolbar
              _buildActionToolbar(context, ref, sale),
            ],
          ),
        ),
      ],
    );
  }

  // HEADER
  Widget _buildHeader(BuildContext context, SaleResponse sale) {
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

        // Title Container
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.15),
                  AppColors.burgundyDark.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.goldAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تفاصيل الفاتورة #${sale.id}',
                        style: const TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldAccent,
                        ),
                      ),
                      SizedBox(height: 5,),
                      Text(
                        DateFormat('yyyy/MM/dd - hh:mm a', 'en').format(sale.date),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontFamily: 'Almarai',
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    (sale.gomla ? "جملة" : "مفرق ") + (sale.facebook ? "فيسبوك": ""),
                    style: const TextStyle(
                      color: AppColors.burgundyDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      fontFamily: 'Almarai',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // CUSTOMER INFO CARD
  Widget _buildCustomerInfoCard(SaleResponse sale) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: AppColors.goldAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'معلومات الزبون',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  Icons.person,
                  "اسم الزبون",
                  sale.customerName ?? "غير محدد",
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoItem(
                  Icons.phone_android,
                  "رقم الهاتف",
                  sale.customerPhone ?? "بدون رقم",
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoItem(
                  Icons.location_on,
                  "جهة التوصيل",
                  sale.deliveryTarget ?? "استلام يدوي",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // HELPER METHOD
  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontFamily: 'Almarai',
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textSoftWhite,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'Almarai',
          ),
        ),
      ],
    );
  }

  // ITEMS SECTION
  Widget _buildItemsSection(BuildContext context, WidgetRef ref, SaleResponse sale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.goldAccent,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'المنتجات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textSoftWhite,
                fontFamily: 'Almarai',
              ),
            ),
            const Spacer(),
            Text(
              '${sale.items.length} منتج',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
                fontFamily: 'Almarai',
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.burgundyDark.withValues(alpha: 0.7),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 50),
              const Expanded(
                flex: 3,
                child: Text(
                  'المنتج',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              const Expanded(
                flex: 2,
                child: Text(
                  'اسم العريس',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'الكمية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'السعر',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'الحالة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              const SizedBox(width: 50), // Delete button space
            ],
          ),
        ),

        const SizedBox(height: 7),

        // Items List
        ...sale.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return _buildItemCard(context, ref, sale, item, index);
        }),
      ],
    );
  }

  // Item Card
  Widget _buildItemCard(BuildContext context, WidgetRef ref, SaleResponse sale, SaleItemResponse item, int index) {
    final statusColor = _getStatusColor(item.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.burgundyDark.withValues(alpha: 0.3),
      child: Row(
        children: [
          // Index Badge
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent,
                  AppColors.goldAccent.withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: AppColors.burgundyDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Product Name
          Expanded(
            flex: 3,
            child: Text(
              item.productName,
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Almarai',
              ),
            ),
          ),

          // Groom Name
          Expanded(
            flex: 2,
            child: Text(
              item.groomName ?? "-",
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontSize: 14,
                fontFamily: 'Ruqaa',
              ),
            ),
          ),

          // Quantity
          Expanded(
            flex: 1,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
          // Price
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${item.price.toStringAsFixed(2)} د.أ',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSoftWhite,
                  fontSize: 13,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),

          SizedBox(width: 10,),

          // Status
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _getStatusLabel(item.status),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Almarai',
                ),
              ),
            ),
          ),

          // Delete Button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () => _confirmDeleteItem(
              context,
              ref,
              sale.id,
              item.id,
              item.productName,
              sale.items.length == 1
            ),
            tooltip: 'حذف المنتج',
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'DESIGN':
        return Colors.blue;
      case 'WAITING_APPROVAL':
        return Colors.orange;
      case 'PRINTING':
        return Colors.purple;
      case 'READY':
        return Colors.green;
      case 'ON_ITS_WAY':
        return Colors.teal;
      case 'DELIVERED':
        return const Color(0xFF4CAF50);
      default:
        return AppColors.textMuted;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'DESIGN':
        return 'تصميم';
      case 'WAITING_APPROVAL':
        return 'واقف';
      case 'PRINTING':
        return 'طباعة';
      case 'READY':
        return 'جاهز';
      case 'ON_ITS_WAY':
        return 'في الطريق';
      case 'DELIVERED':
        return 'تم الاستلام';
      default:
        return status;
    }
  }

  // FINANCIAL SUMMARY
  Widget _buildFinancialSummary(SaleResponse sale) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calculate_outlined,
                color: AppColors.goldAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'الملخص المالي',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if(sale.designFee != 0)
          _buildSummaryRow(
              "أجور التصميم", "${sale.designFee.toStringAsFixed(2)} د.أ"
          ),
          if(sale.deliveryFee != 0)
          _buildSummaryRow(
              "أجور التوصيل", "${sale.deliveryFee.toStringAsFixed(2)} د.أ"
          ),
          if(sale.discount != 0)
          _buildSummaryRow(
            "الخصم",
            "- ${sale.discount.toStringAsFixed(2)} د.أ",
            isRed: true,
          ),

          const SizedBox(height: 12),
          _buildGradientDivider(),
          const SizedBox(height: 12),

          _buildSummaryRow(
            "الإجمالي",
            "${sale.totalAmount.toStringAsFixed(2)} د.أ",
            isBold: true,
          ),
          _buildSummaryRow(
            "العربون",
            "- ${sale.deposit.toStringAsFixed(2)} د.أ",
          ),

          const SizedBox(height: 16),

          // Remaining Amount
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.2),
                  AppColors.goldAccent.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: AppColors.goldAccent,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'المتبقي',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        fontFamily: 'Almarai',
                      ),
                    ),
                  ],
                ),
                Text(
                  '${sale.remainingAmount.toStringAsFixed(2)} د.أ',
                  style: const TextStyle(
                    color: AppColors.goldAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false, bool isRed = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Almarai',
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isRed ? Colors.redAccent : AppColors.textSoftWhite,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 18 : 14,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  // ACTION TOOLBAR
  Widget _buildActionToolbar(BuildContext context, WidgetRef ref, SaleResponse sale) {
    return Row(
      children: [
        // Payment Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showPaymentDialog(context, ref, sale),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.payments_outlined, size: 20),
            label: const Text(
              'دفع مبلغ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Almarai',
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Change Status Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _changeAllStatusDialog(context, ref, sale.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldAccent,
              foregroundColor: AppColors.burgundyDark,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.published_with_changes, size: 20),
            label: const Text(
              'تغيير الحالة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Almarai',
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Delete Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _confirmDeleteSale(context, ref, sale.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.delete_forever, size: 20),
            label: const Text(
              'حذف الفاتورة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Almarai',
              ),
            ),
          ),
        ),
      ],
    );
  }

  // GRADIENT DIVIDER
  Widget _buildGradientDivider() {
    return Container(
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
    );
  }

  // DIALOG METHODS
  void _confirmDeleteSale(BuildContext context, WidgetRef ref, int saleId) async {
    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد حذف الفاتورة",
      message:
      "هل أنت متأكد من حذف هذه الفاتورة بالكامل؟\nسيتم حذف جميع العناصر والبيانات المرتبطة بها ولا يمكن التراجع عن هذا الإجراء.",
      confirmLabel: "نعم، احذف الكل",
      cancelLabel: "إلغاء",
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.orangeAccent,
      confirmBtnColor: Colors.redAccent,
      confirmTextColor: Colors.white,
    ) ??
        false;

    if (confirmed && context.mounted) {
      await _deleteSale(context, ref, saleId);
    }
  }

  void _confirmDeleteItem(BuildContext context, WidgetRef ref, int saleId, int itemId, String productName, bool isLast) async {
    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد حذف العنصر",
      message: 'هل أنت متأكد من حذف "$productName" من الفاتورة؟',
      confirmLabel: "تأكيد الحذف",
      icon: Icons.delete_outline,
      iconColor: Colors.redAccent,
      confirmBtnColor: Colors.redAccent,
      confirmTextColor: Colors.white,
    ) ??
        false;

    if (confirmed && context.mounted) {
      await _deleteItem(context, ref, saleId, itemId, isLast);
    }
  }

  Future<void> _deleteSale(BuildContext context, WidgetRef ref, int saleId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.goldAccent),
      ),
    );

    try {
      SaleActions saleActions = ref.read(saleActionsProvider);
      await saleActions.deleteSale(saleId);

      if (!context.mounted) return;

      Navigator.pop(context);
      Navigator.pop(context);

      if (context.mounted) {
        AppToast.success(context, "تم حذف الفاتورة بنجاح");
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);

      if (context.mounted) {
        AppToast.error(context, "تعذر حذف الفاتورة");
      }
    }
  }

  Future<void> _deleteItem(BuildContext context, WidgetRef ref, int saleId, int itemId, bool isLast) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.goldAccent),
      ),
    );

    try {
      SaleActions saleActions = ref.read(saleActionsProvider);
      await saleActions.deleteItem(saleId, itemId);

      if (!context.mounted) return;

      Navigator.pop(context);

      if (context.mounted) {
        AppToast.success(context, "تم حذف العنصر بنجاح");
      }

      if(isLast){
        Navigator.pop(context);

        if (context.mounted) {
          AppToast.success(context, "تم حذف الفاتورة بنجاح");
        }
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);

      if (context.mounted) {
        AppToast.error(context, "تعذر حذف العنصر");
      }
    }
  }

  void _changeAllStatusDialog(BuildContext context, WidgetRef ref, int saleId) {
    final statuses = [
      {'label': 'التصميم', 'id': 'DESIGN'},
      {'label': 'الواقف', 'id': 'WAITING_APPROVAL'},
      {'label': 'الطباعة', 'id': 'PRINTING'},
      {'label': 'الجاهز', 'id': 'READY'},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY'},
      {'label': 'تم الاستلام', 'id': 'DELIVERED'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.burgundyDark,
        title: const Text(
          "تغيير حالة جميع العناصر",
          style: TextStyle(
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            return ListTile(
              title: Text(
                status['label']!,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () async {
                await ref.read(saleActionsProvider).updateSaleStatus(saleId, status['id']!);

                if (context.mounted) {
                  Navigator.pop(context);
                  AppToast.success(context, "تم تحديث حالة الفاتورة بنجاح");
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref, SaleResponse sale) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.burgundyDark,
        title: const Text(
          "تسجيل دفعة جديدة",
          style: TextStyle(
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "المتبقي الحالي: ${sale.remainingAmount.toStringAsFixed(2)} د.أ",
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            AppTextField(
              hintText: "أدخل المبلغ المدفوع",
              controller: controller,
              prefixIcon: Icons.attach_money,
              isNumber: true,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldAccent,
            ),
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                await ref.read(saleActionsProvider).payInvoice(saleId, amount);
                if (context.mounted) {
                  Navigator.pop(context);
                  AppToast.success(context, "تم تسجيل الدفعة بنجاح");
                }
              } else {
                AppToast.error(context, "يرجى إدخال مبلغ صحيح");
              }
            },
            child: const Text(
              "تأكيد الدفع",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}