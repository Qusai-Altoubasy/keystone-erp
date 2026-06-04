import 'package:keystone_frontend/features/sales/presentation/sales_provider.dart';
import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../pdf_serviece/sale_invoice.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/sales_models.dart';

class SaleDetailsScreen extends ConsumerWidget {
  final int saleId;
  const SaleDetailsScreen({super.key, required this.saleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(saleDetailsProvider(saleId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.burgundyDark,
        elevation: 0,
        centerTitle: true,
        title: detailsAsync.maybeWhen(
          data: (sale) => Text(
              'تفاصيل فاتورة #  ${sale.id}',
              style: const TextStyle(
                  fontFamily: 'Ruqaa',
                  fontSize: 22,
                  color: AppColors.goldAccent
              )
          ),
          orElse: () => const Text(
              "جاري التحميل...",
              style: TextStyle(fontFamily: 'Almarai')
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.goldAccent),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          detailsAsync.maybeWhen(
            data: (sale) => IconButton(
              icon: const Icon(Icons.print_rounded, color: AppColors.goldAccent),
              tooltip: 'طباعة الفاتورة',
              onPressed: () async {
                await SaleInvoice.printSaleInvoice(sale);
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
            colors: [
              AppColors.burgundyDark,
              AppColors.burgundyMid
            ],
          ),
        ),
        child: detailsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.goldAccent),
          ),
          error: (err, stack) => AppErrorView(error: err),
          data: (sale) => SafeArea(
            child: RefreshIndicator(
              onRefresh: () async{
                await HapticFeedback.vibrate();
                return await ref.refresh(saleDetailsProvider(saleId).future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [

                    _buildStatusBanner(sale),

                    const SizedBox(height: 16),

                    _buildCustomerSection(sale),

                    const SizedBox(height: 24),

                    _buildItemsSection(context, ref, sale),

                    const SizedBox(height: 24),

                    _buildFinancialCard(sale),

                  ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: detailsAsync.maybeWhen(
        data: (sale) => _buildBottomActions(context, ref, sale),
        orElse: () => null,
      ),
    );
  }

  Widget _buildStatusBanner(SaleResponse sale) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sale.gomla ? "جملة" : "مفرق",
                  style: const TextStyle(
                      color: AppColors.goldAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14
                  )
              ),
              SizedBox(height: 5,),
              Text(
                  DateFormat('yyyy/MM/dd - hh:mm a').format(sale.date),
                  style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11
                  )
              ),
            ],
          ),
          if (sale.facebook)
            const Chip(
              label: Text("فيس بوك", style: TextStyle(fontSize: 10, color: Colors.white)),
              backgroundColor: Color(0xFF1877F2),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerSection(SaleResponse sale) {
    return Container(
      decoration: _premiumBoxDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _customerInfoRow(Icons.person, "العميل", sale.customerName ?? "غير محدد"),
            const Divider(color: AppColors.goldAccent, height: 24, thickness: 0.1),
            Row(
              children: [
                Expanded(
                    child: _customerInfoRow(
                        Icons.phone_iphone,
                        "الهاتف",
                        sale.customerPhone ?? "لا يوجد"
                    )
                ),
                Expanded(
                    child: _customerInfoRow(
                        Icons.map, "الوجهة",
                        sale.deliveryTarget == "" ? "استلام" : sale.deliveryTarget??""
                    )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection(BuildContext context, WidgetRef ref, SaleResponse sale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.shopping_bag_outlined, color: AppColors.goldAccent, size: 20),
            SizedBox(width: 8),
            Text(
                "الأصناف المطلوبة",
                style: TextStyle(
                    fontFamily: 'Ruqaa',
                    fontSize: 18,
                    color: AppColors.goldAccent
                )
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...sale.items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildProductCard(context, ref, sale, item, sale.items.length == 1),
          )
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, WidgetRef ref, SaleResponse sale,
      SaleItemResponse item, bool isLast) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.burgundyLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
            "${item.productName} - ${item.quantity}",
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold
            )
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.groomName != null)
              Text("اسم العريس : ${item.groomName}",
                  style: const TextStyle(
                      color: AppColors.textSoftWhite,
                      fontSize: 12,
                      fontFamily: 'Almarai',
                      fontWeight: FontWeight.bold
                  )
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                _badge(
                    _getStatusLabel(item.status),
                    Colors.greenAccent.withValues(alpha: 0.2),
                    textColor: Colors.greenAccent
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
                "${item.price.toStringAsFixed(2)} د.أ",
                style: const TextStyle(
                    color: AppColors.goldAccent,
                    fontWeight: FontWeight.bold
                )
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () =>
                  _confirmDeleteItem(context, ref, sale.id, item.id, item.productName, isLast),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialCard(SaleResponse sale) {
    return Container(
      decoration: _premiumBoxDecoration(isDark: true),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _summaryRow("إجمالي السعر", "${sale.totalAmount + sale.discount
                    - sale.designFee - sale.deliveryFee} د.أ"),
                if (sale.designFee > 0) _summaryRow("أجور تصميم", "${sale.designFee} د.أ"),
                if (sale.deliveryFee > 0) _summaryRow("أجور توصيل", "${sale.deliveryFee} د.أ"),
                if (sale.discount > 0) _summaryRow("الخصم", "- ${sale.discount} د.أ", color: Colors.greenAccent),
                const Divider(color: AppColors.goldAccent, thickness: 0.2, height: 24),
                _summaryRow("الإجمالي النهائي", "${sale.totalAmount} د.أ", isBold: true),
                _summaryRow("المدفوع", "- ${sale.deposit} د.أ", color: Colors.blueAccent),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.goldAccent.withValues(alpha: 0.9),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                    "المبلغ المتبقي",
                    style: TextStyle(
                        color: AppColors.burgundyDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 16
                    )
                ),
                Text("${sale.remainingAmount.toStringAsFixed(2)} د.أ",
                    style: const TextStyle(
                        color: AppColors.burgundyDark,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace'
                    )
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, WidgetRef ref, SaleResponse sale) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        border: Border(top: BorderSide(color: AppColors.goldAccent.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          Expanded(
            child: _actionButton(
                label: "دفع",
                icon: Icons.add_card,
                color: Colors.green,
                onTap: () => _showPaymentDialog(context, ref, sale)
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionButton(
                label: "الحالة",
                icon: Icons.published_with_changes,
                color: AppColors.goldAccent,
                textColor: AppColors.burgundyDark,
                onTap: () => _changeAllStatusDialog(context, ref, sale.id)
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionButton(
                label: "حذف",
                icon: Icons.delete_forever,
                color: Colors.red.withValues(alpha: 0.2),
                textColor: Colors.redAccent,
                onTap: () => _confirmDeleteSale(context, ref, sale.id)
            ),
          ),
        ],
      ),
    );
  }

  // Helpers
  Widget _customerInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.goldAccent),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10
                )
            ),
            SizedBox(height: 5,),
            Text(
                value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13
                )
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
              label,
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13
              )
          ),
          Text(
              value,
              style: TextStyle(
                  color: color ?? Colors.white,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  fontSize: isBold ? 16 : 14
              )
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, {Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _actionButton({required String label, required IconData icon,
    required Color color, Color textColor = Colors.white, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: textColor),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
            ]
          ],
        ),
      ),
    );
  }

  BoxDecoration _premiumBoxDecoration({bool isDark = false}) {
    return BoxDecoration(
      color: isDark ? Colors.black26 : AppColors.burgundyMid.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10, offset: const Offset(0, 4))],
    );
  }

  // --- Logic ---
  String _getStatusLabel(String status) {
    switch (status) {
      case 'DESIGN': return 'تصميم';
      case 'WAITING_APPROVAL': return 'واقف';
      case 'PRINTING': return 'طباعة';
      case 'READY': return 'جاهز';
      case 'ON_ITS_WAY': return 'في الطريق';
      case 'DELIVERED': return 'تم التسليم';
      case 'VERIFIED' : return 'تمت المراجعة';
      default: return status;
    }
  }

  void _confirmDeleteSale(BuildContext context, WidgetRef ref, int saleId) async {
    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد حذف الفاتورة",
      message:
      "هل أنت متأكد من حذف هذه الفاتورة بالكامل؟\nسيتم حذف جميع"
          " العناصر والبيانات المرتبطة بها ولا يمكن التراجع عن هذا الإجراء.",
      confirmLabel: "نعم، احذف الكل",
      cancelLabel: "إلغاء",
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.orangeAccent,
      confirmBtnColor: Colors.redAccent,
      confirmTextColor: Colors.white,
    ) ??
        false;
    if (confirmed && context.mounted) await _deleteSale(context, ref, saleId);
  }

  void _confirmDeleteItem(BuildContext context, WidgetRef ref, int saleId,
      int itemId, String productName, bool isLast) async {
    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد حذف العنصر",
      message: 'هل أنت متأكد من حذف "$productName" من الفاتورة؟',
      confirmLabel: "تأكيد الحذف",
      icon: Icons.delete_outline,
      iconColor: Colors.orangeAccent,
      confirmBtnColor: Colors.redAccent,
      confirmTextColor: Colors.white,
    ) ??
        false;
    if (confirmed && context.mounted) {
      await _deleteItem(context, ref, saleId, itemId, isLast);
    }
  }

  Future<void> _deleteSale(BuildContext context, WidgetRef ref, int saleId) async {
    await RunAction.run(
        context,
        action: () async => await ref.read(saleActionsProvider).deleteSale(saleId),
        onSuccess: (){
          if (context.mounted) {
            Navigator.pop(context);
            AppToast.success(context, "تم حذف الفاتورة");
          }
        }
    );
  }

  Future<void> _deleteItem(BuildContext context, WidgetRef ref, int saleId, int itemId, bool isLast) async {
    await RunAction.run(
        context,
        action: () async => await ref.read(saleActionsProvider).deleteItem(saleId, itemId),
        onSuccess: (){
          if (context.mounted) {
            AppToast.success(context, "تم حذف الصنف");
            if (isLast) Navigator.pop(context);
          }
        }
    );
  }

  void _changeAllStatusDialog(BuildContext context, WidgetRef ref, int saleId) {
    final statuses = [
      {'label': 'التصميم', 'id': 'DESIGN'},
      {'label': 'انتظار الاعتماد', 'id': 'WAITING_APPROVAL'},
      {'label': 'الطباعة', 'id': 'PRINTING'},
      {'label': 'جاهز للاستلام', 'id': 'READY'},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY'},
      {'label': 'تم التسليم', 'id': 'DELIVERED'},
      {'label': 'تمت المراجعة', 'id': 'VERIFIED'}
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.burgundyDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text(
                "تحديث حالة الفاتورة",
                style: TextStyle(
                    color: AppColors.goldAccent,
                    fontFamily: 'Ruqaa',
                    fontSize: 20
                )
            ),
            const Divider(color: AppColors.goldAccent, thickness: 0.1),
            ...statuses.map((status) => ListTile(
              title: Text(
                  status['label']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white
                  )
              ),
              onTap: () async {
                await RunAction.run(
                    context,
                    action: () async => await ref.read(saleActionsProvider).updateSaleStatus(saleId, status['id']!),
                    onSuccess: (){
                      Navigator.pop(context);
                      AppToast.success(context, "تم تحديث الحالة");
                    }
                    );
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref, SaleResponse sale) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.burgundyDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.goldAccent.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const Text(
              "تسجيل دفعة جديدة",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.goldAccent,
                fontSize: 22,
                fontFamily: 'Ruqaa',
              ),
            ),

            const SizedBox(height: 24),

            AppTextField(
              hintText: "أدخل المبلغ (د.أ)",
              controller: controller,
              prefixIcon: Icons.monetization_on,
              isNumber: true,
              autofocus: true,
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () async {
                final amount = double.tryParse(controller.text);
                if (amount != null && amount > 0 && context.mounted) {
                  await RunAction.run(
                      context,
                      action: () async => await ref.read(saleActionsProvider).payInvoice(sale.id, amount),
                      onSuccess: () {
                        Navigator.pop(context);
                        AppToast.success(context, "تم تسجيل الدفعة بنجاح");
                      }
                  );
                } else {
                  AppToast.error(context, "يرجى إدخال مبلغ صحيح");
                }
              },
              icon: const Icon(Icons.check_circle, color: AppColors.burgundyDark, size: 20),
              label: const Text(
                "تأكيد الدفع",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Almarai',
                  color: AppColors.burgundyDark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

}