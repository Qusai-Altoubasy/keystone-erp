import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/purchase_models.dart';
import 'purchases_provider.dart';

class PurchaseDetailsDialog extends ConsumerWidget {
  final int purchaseId;

  const PurchaseDetailsDialog({super.key, required this.purchaseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(purchaseDetailsProvider(purchaseId));

    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 550,
        padding: const EdgeInsets.all(28),
        child: detailAsync.when(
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
          data: (purchase) => _buildContent(ref, context, purchase),
        ),
      ),
    );
  }

  // Content
  Widget _buildContent(WidgetRef ref, BuildContext context, PurchaseDetailResponse purchase) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        _buildHeader(context, purchase),

        const SizedBox(height: 24),

        // Gradient Divider
        _buildGradientDivider(),

        const SizedBox(height: 24),

        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: [

                _buildInfoCard(purchase),

                const SizedBox(height: 24),

                _buildItemsSection(context, ref, purchase),

                const SizedBox(height: 24),

                // Gradient Divider
                _buildGradientDivider(),

                const SizedBox(height: 24),

                // Financial
                _buildFinancialSection(purchase.totalCost),

                const SizedBox(height: 24),

                // Gradient Divider
                _buildGradientDivider(),

                const SizedBox(height: 24),

                // Action Toolbar
                _buildActionToolbar(ref, context, purchase.id),

              ],
            ),
          ),
        ),
      ],
    );
  }

  // Header
  Widget _buildHeader(BuildContext context, PurchaseDetailResponse purchase) {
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
                        'تفاصيل الفاتورة #${purchase.id}',
                        style: const TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldAccent,
                        ),
                      ),
                      SizedBox(height: 5,),
                      Text(
                        DateFormat('yyyy/MM/dd - hh:mm a', 'en').format(purchase.date),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontFamily: 'Almarai',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Info Card
  Widget _buildInfoCard(PurchaseDetailResponse purchase){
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
                  Icons.shopping_cart_outlined,
                  color: AppColors.goldAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'معلومات الفاتورة',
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
                    Icons.numbers,
                    "رقم الفاتورة",
                    purchase.id.toString(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoItem(
                    Icons.numbers,
                    "عدد العناصر",
                    purchase.items.length.toString(),
                  ),
                ),
              ],
            )
          ],
        )
    );
  }

  // Items Section
  Widget _buildItemsSection(BuildContext context, WidgetRef ref, PurchaseDetailResponse purchase) {
    final isLast = purchase.items.length == 1;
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
          ],
        ),

        const SizedBox(height: 12),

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
                  'العدد',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
              const Expanded(
                flex: 3,
                child: Text(
                  'السعر',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 7),

        // Items List
        ...purchase.items.asMap().entries.map((entry){
          final index = entry.key;
          final item = entry.value;
          return _buildItemCard(ref, context, item, index, isLast);
        }),


      ],
    );
  }

  // Build Item
  Widget _buildItemCard(WidgetRef ref, BuildContext context, ItemDetail item, int index, bool isLast){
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

          // Quantity
          Expanded(
            flex: 2,
            child: Text(
              item.quantity.toString(),
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontSize: 14,
                fontFamily: 'Ruqaa',
              ),
            ),
          ),

          // Cost
          Expanded(
            flex: 3,
            child: Text(
              item.cost.toString(),
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Almarai',
              ),
            ),
          ),

          // Delete Button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () async {
              final bool confirmed = await AppConfirmDialog.show(
                context: context,
                title: "تأكيد حذف العنصر",
                message: 'هل أنت متأكد من حذف "${item.productName}" من الفاتورة؟',
                confirmLabel: "تأكيد الحذف",
                icon: Icons.delete_outline,
                iconColor: Colors.redAccent,
                confirmBtnColor: Colors.redAccent,
                confirmTextColor: Colors.white,
              ) ??
                  false;

              String ? responseText;
              try{
                if (confirmed && context.mounted) {
                  responseText = await deleteItem(ref, item.id);
                  if (context.mounted) {
                    AppToast.success(context, responseText);
                  }
                  if(isLast && context.mounted){
                    Navigator.pop(context);
                  }
                }
              }catch(e){
                if (context.mounted) {
                  AppToast.error(context, responseText ?? "");
                }
              }

            },
            tooltip: 'حذف المنتج',
          ),

        ],
      ),
    );
  }

  // Financial Section
  Widget _buildFinancialSection(double totalCost) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Container(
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
                  'السعر الأجمالي',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 16,
                    fontFamily: 'Almarai',
                  ),
                ),
              ],
            ),
            Text(
              '${totalCost.toStringAsFixed(3)} د.أ',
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
    );
  }

  Widget _buildActionToolbar(WidgetRef ref, BuildContext context, int purchaseId){
    return Row(
      children: [
        // Delete Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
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

              String ?responseText;
              if (confirmed && context.mounted) {
                responseText=  await deletePurchase(ref, purchaseId);
              }

              if (context.mounted) {
                Navigator.pop(context);
                AppToast.success(context, responseText ?? "");
              }
            },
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
}