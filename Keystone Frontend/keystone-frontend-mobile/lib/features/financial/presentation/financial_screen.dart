import 'package:keystone_frontend/features/financial/presentation/financial_provider.dart';
import 'package:keystone_frontend/features/sales/presentation/sale_details_screen.dart';
import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_confirm_dialog.dart';
import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/utils/app_navigator.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/financial_model.dart';

class FinancialScreen extends ConsumerWidget {
  const FinancialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financialAsync = ref.watch(financialProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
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
        child: SafeArea(
          child: financialAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.goldAccent),
            ),
            error: (err, stack) => AppErrorView(error: err),
            data: (financial) => RefreshIndicator(
              onRefresh: () async{
                await HapticFeedback.vibrate();
                return await ref.refresh(financialProvider.future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        _buildBalanceHeader(context, ref, financial.currentBalance),
                        _buildFilterPanel(context, ref),
                      ],
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: _buildSectionTitle("سجل الحركات", Icons.history),
                    ),
                  ),

                  if(financial.recordsList.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyState(icon: Icons.money,
                          title: "لا توجد حركات مسجلة"),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildRecordCard(context, ref, financial.recordsList[index]),
                          childCount: financial.recordsList.length,
                        ),
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceHeader(BuildContext context, WidgetRef ref, double balance) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: _premiumBoxDecoration(),
      child: Column(
        children: [
          const Text(
              "الرصيد الحالي",
              style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textMuted,
                  fontFamily: 'Ruqaa'
              )
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              balance.toStringAsFixed(3),
              style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldAccent,
                  letterSpacing: 1.2,
                  fontFamily: 'monospace'
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildActionButtonStyle(
            label: "تسديد مبلغ",
            icon: Icons.add_card,
            onPressed: () => _showPaymentDialog(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context, WidgetRef ref) {
    final tempStart = ref.watch(tempStartDateProvider);
    final tempEnd = ref.watch(tempEndDateProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.filter_list, color: AppColors.goldAccent),
        title: const Text(
          "تصفية حسب التاريخ",
          style: TextStyle(
              color: AppColors.textSoftWhite,
              fontFamily: 'Almarai',
              fontSize: 14
          ),
        ),
        iconColor: AppColors.goldAccent,
        collapsedIconColor: AppColors.goldAccent,
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildDatePickerTile(
                      context,
                      "من تاريخ",
                      tempStart,
                          (d) => ref.read(tempStartDateProvider.notifier).state = d,
                    ),
                    const SizedBox(width: 12),
                    _buildDatePickerTile(
                      context,
                      "إلى تاريخ",
                      tempEnd,
                          (d) => ref.read(tempEndDateProvider.notifier).state = d,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildFilterActions(ref, tempStart != null || tempEnd != null),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, WidgetRef ref, FinancialRecordsDTO record) {
    final isPayment = record.description.contains("دفعة");

    return Card(
      color: Colors.white.withValues(alpha: 0.03),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: AppColors.border.withValues(alpha: 0.1))),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onLongPress: () => _handleRecordLongPress(context, ref, record, isPayment),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (isPayment ? Colors.green : Colors.red).withValues(alpha: 0.1),
            child: Icon(
                isPayment ? Icons.south_west : Icons.north_east,
                color: isPayment ? Colors.greenAccent : Colors.redAccent,
                size: 18
            ),
          ),
          title: Text(
              record.description,
              style: const TextStyle(
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                  fontSize: 14
              )
          ),
          subtitle: Text(
              DateFormat('yyyy-MM-dd HH:mm').format(record.date),
              style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11
              )
          ),
          trailing: Text(
            "${isPayment ? '-' : '+'}${record.amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: isPayment ? Colors.greenAccent : Colors.redAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRecordLongPress(BuildContext context, WidgetRef ref, FinancialRecordsDTO record, bool isPayment) async {
    if (isPayment) {
      bool confirmed = await AppConfirmDialog.show(
        context: context,
        title: "تأكيد حذف دفعة",
        message: "هل أنت متأكد من حذف دفعة بقيمة ${record.amount} د.أ؟",
        confirmLabel: "تأكيد الحذف",
        icon: Icons.delete_forever,
        iconColor: Colors.redAccent,
        confirmBtnColor: Colors.redAccent,
      ) ?? false;

      if (confirmed && context.mounted) {
        await RunAction.run(
            context,
            action: () async => await ref.read(financialActionsProvider).deleteRecord(record.id),
            onSuccess: () => AppToast.success(context, "تمت عملية الحذف بنجاح")
        );
      }
    } else {
        try{
          final saleId = await ref.read(financialActionsProvider).getSaleId(record.id);
          if (context.mounted) {
            AppNavigator.push(context, SaleDetailsScreen(saleId: saleId), transition: AppTransition.slideFromRight);
          }
        }catch(e){
          if(context.mounted){
            AppToast.error(context, " حدث خطأ ما. أعد المحاولة");
          }
        }
    }
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.burgundyDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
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
                    fontFamily: 'Ruqaa'
                )
            ),

            const SizedBox(height: 24),

            AppTextField(
                hintText: "أدخل المبلغ (د.أ)",
                controller: controller,
                prefixIcon: Icons.monetization_on,
                isNumber: true,
                autofocus: true
            ),

            const SizedBox(height: 24),

            _buildActionButtonStyle(
              label: "تأكيد الدفع",
              icon: Icons.check_circle,
              onPressed: () async {
                final amt = double.tryParse(controller.text);
                if (amt != null && amt > 0 && context.mounted) {
                  await RunAction.run(
                      context,
                      action: () async => await ref.read(financialActionsProvider).pay(amt),
                      onSuccess: (){
                        Navigator.pop(context);
                        AppToast.success(context, "تم تسجيل الدفعة");
                      }
                  );
                } else {
                  AppToast.error(context, "المبلغ غير صحيح");
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtonStyle({required String label, required IconData icon, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.burgundyDark, size: 20),
      label: Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Almarai',
              color: AppColors.burgundyDark
          )
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.goldAccent,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildDatePickerTile(BuildContext context, String label, DateTime? date, Function(DateTime) onSelected) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            builder: (c, child) => Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.dark(
                      primary: AppColors.goldAccent,
                      onPrimary: AppColors.burgundyDark,
                      surface: AppColors.burgundyMid
                  )
              ),
              child: child!,
            ),
          );
          if (picked != null) onSelected(picked);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                label,
                style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontFamily: 'Almarai'
                )
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.15))),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: AppColors.goldAccent),
                  const SizedBox(width: 8),
                  Text(
                      date != null ? DateFormat('yyyy-MM-dd').format(date) : "اختر",
                      style: const TextStyle(
                          color: AppColors.goldAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold
                      )
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterActions(WidgetRef ref, bool hasFilter) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent.withValues(alpha: 0.8),
                foregroundColor: AppColors.burgundyDark,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () {
              ref.read(financialActionsProvider).applyDateFilter();
            },
            child: const Text(
                "تطبيق الفلتر",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Almarai'
                )
            ),
          ),
        ),
        if (hasFilter) ...[
          const SizedBox(width: 10),
          IconButton(
            onPressed: () {
              ref.read(financialActionsProvider).resetFilter();
              },
            icon: const Icon(Icons.refresh_rounded, color: Colors.redAccent),
          ),
        ]
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.goldAccent, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 22, fontFamily: 'Ruqaa', color: AppColors.goldAccent)),
      ],
    );
  }

  // Styling Helpers
  BoxDecoration _premiumBoxDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
          colors: [
            AppColors.burgundyLight.withValues(alpha: 0.3),
            AppColors.burgundyDark.withValues(alpha: 0.8)
          ]
      ),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.4), width: 1.5),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10, offset: const Offset(0, 5)
        )
      ],
    );
  }

}