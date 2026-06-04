import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/utils/app_navigator.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../pdf_serviece/customer_history.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../sales/presentation/sale_details_screen.dart';
import '../domain/customer_model.dart';
import 'customer_full_details_statement.dart';
import 'customer_provider.dart';

class CustomerStatement extends ConsumerWidget {
  final int customerId;

  const CustomerStatement({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statement = ref.watch(customerStatementProvider(customerId));

    return Scaffold(
      backgroundColor: AppColors.burgundyDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: statement.maybeWhen(
          data: (info) => Text(
            "كشف حساب : ${info.customerName}",
            style: const TextStyle(
              fontFamily: "Ruqaa",
              color: AppColors.goldAccent,
              fontSize: 22,
            ),
          ),
          orElse: () => const Text(
            "جاري التحميل",
            style: TextStyle(
              fontFamily: "Ruqaa",
              color: AppColors.goldAccent,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.goldAccent,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          statement.maybeWhen(
            data: (info) => IconButton(
              icon: const Icon(Icons.print_rounded, color: AppColors.goldAccent),
              tooltip: 'طباعة كشف حساب',
              onPressed: () async {
                await CustomerHistory.printCustomerStatement(info);
              },
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.burgundyDark,
                AppColors.burgundyMid,
                AppColors.burgundyDark,
              ],
            ),
          ),
          child: statement.when(
            error: (err, stack) => AppErrorView(error: err),
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.goldAccent),
            ),
            data: (info) => RefreshIndicator(
              onRefresh: () async {
                await HapticFeedback.vibrate();
                return await ref.refresh(customerStatementProvider(customerId).future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: SafeArea(
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  children: [
                    _buildBalanceHeader(context, info.customerName, info.currentBalance),

                    const SizedBox(height: 8),

                    if (info.transactions.isEmpty)
                      AppEmptyState(icon: Icons.account_balance_wallet_outlined,
                          title: "لا توجد حركات مالية لهذا الزبون")
                    else
                      ...info.transactions.map(
                            (transaction) => _buildTransactionCard(
                          context,
                          ref,
                          transaction,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: statement.maybeWhen(
          data: (statement) => _buildBottomPaymentSheet(ref, context),
          orElse: () => null
      ),
    );
  }

  Widget _buildBalanceHeader(BuildContext context, String customerName, double balance) {
    final isDebt = balance > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16, top: 10),
      color: AppColors.burgundyDark.withValues(alpha: 0.6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onLongPress: () async {
          bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "كشف حساب كامل",
            message: "هل أنت متأكد من أنك تريد رؤية جميع العمليات التي قام بها $customerName ؟ ",
          ) ?? false;
          if(confirmed && context.mounted) {
            await AppNavigator.push(
                context,
                CustomerFullDetailsStatement(customerId: customerId),
                transition: AppTransition.slideFromRight
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.burgundyMid.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.goldAccent.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                isDebt ? "إجمالي المبلغ المستحق" : "الحساب مستوفي",
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontFamily: "Almarai",
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    balance.toStringAsFixed(2),
                    style: TextStyle(
                      color: isDebt ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      fontFamily: "monospace",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "د.أ",
                    style: TextStyle(
                      color: isDebt ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, WidgetRef ref, TransactionDTO transaction) {
    final isSale = transaction.type == "SALE";
    final color = isSale ? AppColors.goldAccent : const Color(0xFF4CAF50);
    final dateFormat = DateFormat('yyyy/MM/dd  •  hh:mm a', 'en');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.burgundyDark.withValues(alpha: 0.6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: !isSale
            ? () => _handleDeletePayment(context, ref, transaction)
            : () => _showSaleDetails(context, transaction.referenceId),
        child: IntrinsicHeight(
          child: Row(
            children: [
              VerticalDivider(
                width: 6,
                thickness: 6,
                color: color,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isSale ? Icons.receipt_long : Icons.verified_user,
                                color: color,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isSale ? "فاتورة مبيعات" : "دفعة نقدية",
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "${transaction.amount.toStringAsFixed(2)} د.أ",
                            style: TextStyle(
                              color: color,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: "monospace",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "الرقم المرجعي: #${transaction.referenceId}",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            dateFormat.format(transaction.dateTime),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      if (isSale && transaction.items.isNotEmpty) ...[
                        const Divider(
                          height: 24,
                          thickness: 0.2,
                          color: AppColors.goldAccent,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...transaction.items.map(
                                  (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: _buildSmallTag(item),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPaymentSheet(WidgetRef ref, BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 20,
        top: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: HoverButton(
          icon: Icons.add_card_rounded,
          label: "تسجيل دفعة جديدة",
          onPressed: (){
            _paymentDialog(ref, context);
          }
      ),
    );
  }

  void _paymentDialog(WidgetRef ref, BuildContext context) {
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
              controller: controller,
              hintText: "أدخل مبلغ الدفعة...",
              prefixIcon: Icons.add_card_rounded,
              isNumber: true,
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () async {
                _handlePayment(ref, context, controller);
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
      )
    );
   }

  Widget _buildSmallTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.goldAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.1),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.goldAccent,
          fontSize: 10,
        ),
      ),
    );
  }

  // Logic Handlers
  void _showSaleDetails(BuildContext context, int saleId) {
    AppNavigator.push(context, SaleDetailsScreen(saleId: saleId), transition: AppTransition.slideFromRight);
  }

  Future<void> _handlePayment(WidgetRef ref, BuildContext context, TextEditingController controller) async {
    final text = controller.text.trim();
    final amount = double.tryParse(text) ?? 0;

    if (amount <= 0) {
      AppToast.error(context, "يرجى إدخال مبلغ صحيح");
      return;
    }

    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد الدفع",
      message: "هل أنت متأكد من تسجيل دفعة بقيمة\n\n $amount📋",
      confirmLabel: "تأكيد الدفع",
      cancelLabel: "إلغاء",
      icon: Icons.money,
      iconColor: AppColors.goldAccent,
    ) ?? false;

    if(confirmed && context.mounted){
      await RunAction.run(
          context,
          action: () async => await ref.read(customerActionsProvider).pay(customerId, amount),
          onSuccess: () {
            AppToast.success(context, "تم تسجيل الدفعة بنجاح");
            Navigator.pop(context);
          }
      );
    }
  }

  Future<void> _handleDeletePayment(BuildContext context, WidgetRef ref, TransactionDTO transaction) async {
    final bool confirmed = await AppConfirmDialog.show(
      context: context,
      title: "تأكيد الحذف",
      message:
      "هل أنت متأكد من حذف هذه الدفعة؟\n\nالمبلغ: ${transaction.amount
          .toStringAsFixed(3)} د.أ",
      confirmLabel: "نعم، احذف",
      cancelLabel: "إلغاء",
      icon: Icons.delete_forever,
      iconColor: Colors.red,
      confirmBtnColor: Colors.red,
      confirmTextColor: Colors.white,
    ) ??
        false;

    if (confirmed && context.mounted) {
      await RunAction.run(
          context,
          action: () async => await ref.read(customerActionsProvider).deletePayment(transaction.referenceId, customerId),
          onSuccess: () => AppToast.success(context, "تم الحذف")
      );
    }
  }
}