import 'package:keystone_frontend/features/customer/domain/customer_model.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../sales/presentation/sale_details_dialog.dart';
import 'customer_provider.dart';

class CustomerStatement extends ConsumerWidget {
  final int customerId;

  const CustomerStatement({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statement = ref.watch(customerStatementProvider(customerId));

    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 700,
        height: 750,
        padding: const EdgeInsets.all(28),
        child: statement.when(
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
          data: (info) => SizedBox(
            height: 800,
            child: Column(
              children: [
                _buildHeader(context, info.customerName),
                const SizedBox(height: 24),
                Expanded(
                    child: ListView(
                      children: [
                        _buildStatCard(info.currentBalance),
                        const SizedBox(height: 15),
                        _buildGradientDivider(),
                        const SizedBox(height: 20),
                        _buildTransactionsHeader(),
                        const SizedBox(height: 12),
                        if(info.transactions.isEmpty)
                          _buildEmptyState()
                        else
                          ...info.transactions.map(
                              (transaction) =>
                                  _buildTransactionCard(context, ref, transaction),
                          )
                      ],
                    )
                ),
                _buildGradientDivider(),
                const SizedBox(height: 16),
                _buildPaymentField(ref, context, customerId),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader(BuildContext context, String name) {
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
                    Icons.receipt_long_outlined,
                    color: AppColors.goldAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'كشف حساب   -   $name',
                    style: const TextStyle(
                      fontFamily: 'Ruqaa',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldAccent,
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

  // STATISTICS CARD - Current balance
  Widget _buildStatCard(double currentBalance) {
    final hasDebt = currentBalance > 0;
    final balanceColor = hasDebt
        ? const Color(0xFFFF5252)
        : const Color(0xFF4CAF50);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: balanceColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasDebt
                    ? Icons.account_balance_wallet
                    : Icons.check_circle_outline,
                color: balanceColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                hasDebt ? 'الرصيد الحالي المستحق' : 'لا يوجد رصيد مستحق',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${currentBalance.toStringAsFixed(3)} د.أ',
            style: TextStyle(
              color: balanceColor,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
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

  // TRANSACTIONS HEADER
  Widget _buildTransactionsHeader() {
    return const Align(
      alignment: Alignment.centerRight,
      child: Text(
        'تاريخ الحساب',
        style: TextStyle(
          color: AppColors.textSoftWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // EMPTY STATE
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
                Icons.receipt_outlined,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 60,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد معاملات',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textSoftWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لم يتم تسجيل أي عملية لهذا الزبون بعد',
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

  // TRANSACTION CARD
  Widget _buildTransactionCard(BuildContext context, WidgetRef ref, TransactionDTO transaction) {
    final isSale = transaction.type == 'SALE';
    final isPayment = transaction.type == 'PAYMENT';

    // Colors based on type
    final cardColor = isPayment
        ? AppColors.burgundyLight.withValues(alpha: 0.5)
        : AppColors.burgundyDark.withValues(alpha: 0.5);

    final badgeColor = isSale ? AppColors.goldAccent : Colors.green;

    final badgeText = !isSale ? 'دفعة رقم : ${transaction.referenceId}' : 'فاتورة رقم : ${transaction.referenceId}';

    // Date formatting
    final dateFormat = DateFormat('d / M / y   hh:mm a', 'ar');
    final formattedDate = dateFormat.format(transaction.dateTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          // Long press to delete payment OR to show sale details
          onLongPress: isPayment
              ? () async {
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

            if (confirmed) {
              try {
                await retrievePayment(ref, transaction.referenceId);
                if (context.mounted) {
                  ref.invalidate(customerStatementProvider(customerId));
                  AppToast.success(context, "تم حذف الدفعة بنجاح");
                }
              } catch (e) {
                if (context.mounted) {
                  AppToast.error(context, "فشل حذف الدفعة");
                }
              }
            }
          }
              : () {
            showDialog(
              context: context,
              builder: (context) => SaleDetailsDialog(saleId: transaction.referenceId),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type Badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  badgeText,
                                  style: TextStyle(
                                    color: badgeColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isPayment)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Tooltip(
                                message: 'اضغط مطولاً للحذف',
                                child: Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Tooltip(
                                message: 'اضغط مطولاً لرؤية التفاصيل',
                                child: Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            )
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Date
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
                        ],
                      ),

                      // Items (if sale)
                      if (isSale && transaction.items.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Divider(
                          color: AppColors.border,
                          height: 1,
                        ),
                        const SizedBox(height: 8),
                        ...transaction.items.map(
                              (item) =>
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 4, right: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.arrow_left,
                                      size: 16,
                                      color: AppColors.goldAccent,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: const TextStyle(
                                          color: AppColors.textSoftWhite,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Amount Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        isSale ? Icons.shopping_basket : Icons.payments,
                        color: badgeColor,
                        size: 20,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        transaction.amount.toStringAsFixed(3),
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        'د.أ',
                        style: TextStyle(
                          color: badgeColor.withValues(alpha: 0.8),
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
        ),
      ),
    );
  }

  // PAYMENT FIELD
  Widget _buildPaymentField(WidgetRef ref, BuildContext context, int customerId) {
    final TextEditingController amountController = TextEditingController();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: amountController,
                  hintText: 'تسجيل دفعة جديدة',
                  prefixIcon: Icons.attach_money,
                  isNumber: true,
                  autofocus: false,
                ),
              ),
              const SizedBox(width: 12),
              HoverButton(
                  icon: Icons.monetization_on,
                  label: "تسجيل",
                  onPressed: () async {
                    final amountText = amountController.text.trim();
                    if (amountText.isEmpty) {
                      AppToast.error(context, 'الرجاء إدخال المبلغ');
                      return;
                    }

                    final amount = double.tryParse(amountText);
                    if (amount == null || amount <= 0) {
                      AppToast.error(context, 'الرجاء إدخال مبلغ صحيح');
                      return;
                    }

                    await payAmount(ref, customerId, amount);
                    if (context.mounted) {
                      AppToast.success(
                          context, 'تم تسجيل الدفعة بنجاح');
                    }
                  }
              ),
            ],
          ),
        ],
      ),
    );
  }
}