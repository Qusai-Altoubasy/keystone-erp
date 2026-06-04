import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../pdf_serviece/purchase_invoice.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/purchase_models.dart';
import 'purchases_provider.dart';

class PurchaseDetailsScreen extends ConsumerWidget {
  final int purchaseId;

  const PurchaseDetailsScreen({super.key, required this.purchaseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(purchaseDetailsProvider(purchaseId));

    return Scaffold(
      backgroundColor: AppColors.burgundyDark,
      appBar: AppBar(
        backgroundColor: AppColors.burgundyDark,
        elevation: 0,
        centerTitle: true,
        title: detailAsync.maybeWhen(
          data: (p) => Text(
            'تفاصيل فاتورة',
            style: const TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 22,
              color: AppColors.goldAccent,
            ),
          ),
          orElse: () => const Text(
            'جاري التحميل...',
            style: TextStyle(fontFamily: 'Almarai'),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.goldAccent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          detailAsync.maybeWhen(
            data: (purchase) => IconButton(
              icon: const Icon(Icons.print_rounded, color: AppColors.goldAccent),
              tooltip: 'طباعة الفاتورة',
              onPressed: () async {
                await PurchaseInvoice.printPurchaseInvoice(purchase);
              },
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: AppGradientDivider(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.burgundyDark, AppColors.burgundyMid],
          ),
        ),
        child: detailAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.goldAccent),
          ),
          error: (err, stack) => AppErrorView(error: err),
          data: (purchase) => SafeArea(
            child: RefreshIndicator(
              onRefresh: () async{
                await HapticFeedback.vibrate();
                return await ref.refresh(purchaseDetailsProvider(purchaseId).future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _buildStatusBanner(purchase),
                  const SizedBox(height: 24),
                  _buildItemsSection(context, ref, purchase),
                  const SizedBox(height: 24),
                  _buildFinancialCard(purchase),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        data: (purchase) => _buildBottomActions(context, ref, purchase.id),
        orElse: () => null,
      ),
    );
  }

  Widget _buildStatusBanner(PurchaseDetailResponse purchase) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.goldAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _infoColumn("عدد الأصناف", purchase.items.length.toString()),
          _infoColumn("رقم الفاتورة", purchase.id.toString()),
          _infoColumn("تاريخ التسجيل", DateFormat('yyyy/MM/dd').format(purchase.date)),
        ],
      ),
    );
  }

  Widget _buildItemsSection(BuildContext context, WidgetRef ref, PurchaseDetailResponse purchase) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.inventory_2_outlined, color: AppColors.goldAccent, size: 20),
            SizedBox(width: 8),
            Text(
              "الأصناف المشتراة",
              style: TextStyle(
                fontFamily: 'Ruqaa',
                fontSize: 18,
                color: AppColors.goldAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...purchase.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildProductCard(context, ref, purchase, item, index, purchase.items.length == 1),
          );
        }),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, WidgetRef ref, PurchaseDetailResponse purchase,
      ItemDetail item, int index, bool isLast) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.burgundyLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        leading: CircleAvatar(
          backgroundColor: AppColors.goldAccent,
          radius: 14,
          child: Text(
            "${index + 1}",
            style: const TextStyle(
              color: AppColors.burgundyDark,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          "${item.productName} - ${item.quantity}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${item.cost.toStringAsFixed(2)} د.أ",
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () => _handleDeleteItem(context, ref, item, isLast),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialCard(PurchaseDetailResponse purchase) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.goldAccent.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "إجمالي التكلفة",
            style: TextStyle(
              color: AppColors.burgundyDark,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            "${purchase.totalCost.toStringAsFixed(3)} د.أ",
            style: const TextStyle(
              color: AppColors.burgundyDark,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, WidgetRef ref, int purchaseId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        border: Border(top: BorderSide(color: AppColors.goldAccent.withValues(alpha: 0.1))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: () => _handleDeletePurchase(context, ref, purchaseId),
          icon: const Icon(Icons.delete_forever_rounded),
          label: const Text(
            "حذف الفاتورة بالكامل",
            style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  /// Helpers

  Widget _infoColumn(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  /// Logic

  void _handleDeleteItem(BuildContext context, WidgetRef ref, ItemDetail item, bool isLast) async {
    bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "حذف صنف",
      message: "هل تريد حذف '${item.productName}' من المشتريات؟",
      confirmLabel: "حذف",
      confirmBtnColor: Colors.redAccent,
    ) ?? false;

    if (confirmed && context.mounted) {
      await RunAction.run(
          context,
          action: () async => await ref.read(purchaseActionsProvider).deleteItem(item.id, purchaseId),
          onSuccess: (){
            if (isLast) Navigator.pop(context);
            AppToast.success(context, "تم الحذف بنجاح");
          }
      );
    }
  }

  void _handleDeletePurchase(BuildContext context, WidgetRef ref, int id) async {
    bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تحذير",
      message: "سيتم حذف فاتورة المشتريات نهائياً، هل أنت متأكد؟",
      confirmLabel: "حذف الفاتورة",
      confirmBtnColor: Colors.red,
    ) ?? false;

    if (confirmed && context.mounted) {
      await RunAction.run(
          context,
          action: () async => await ref.read(purchaseActionsProvider).deletePurchase(id),
          onSuccess: (){
            Navigator.pop(context);
            AppToast.success(context, "تم حذف الفاتورة بنجاح");
          }
      );
    }
  }
}