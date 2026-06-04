import 'package:keystone_frontend/features/financial/presentation/financial_provider.dart';
import 'package:keystone_frontend/features/sales/presentation/sale_details_dialog.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/financial_model.dart';

class FinancialScreen extends ConsumerWidget{
  const FinancialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financialInfo = ref.watch(financialProvider);
    return Scaffold(
        body: Container(
          decoration: BoxDecoration(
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
        child:financialInfo.when(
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
          data: (financial)=>Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildHeaderSection(context, ref, financial.currentBalance),
                const SizedBox(height: 20),
                _buildFilterSection(context, ref),
                const SizedBox(height: 24),
                Expanded(
                  child: _buildRecordsTable(ref, financial.recordsList),
                ),
              ],
            ),
          )
        ),
        )
    );
  }
  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, double currentBalance) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.burgundyLight.withValues(alpha: 0.3),
            AppColors.burgundyDark.withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.goldAccent,
                          AppColors.goldAccent.withValues(alpha: 0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.money,
                      color: AppColors.burgundyDark,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "المالية",
                        style: TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSoftWhite,
                        ),
                      ),
                      SizedBox(height: 15,),
                      Text(
                        "مراقبة الرصيد الحالية وتاريخ الحركات",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          fontFamily: 'Almarai',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Gradient Divider
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.goldAccent.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Current Balance
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.burgundyLight.withValues(alpha: 0.3),
                  AppColors.burgundyDark.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                    "الرصيد الحالي : ",
                    style: TextStyle(
                      fontSize: 25,
                      color: AppColors.textSoftWhite,
                      fontFamily: 'Ruqaa',
                    ),
                ),
                const SizedBox(width: 25),
                Text(
                  currentBalance.toStringAsFixed(3),
                  style: TextStyle(
                    fontSize: 50,
                    color: AppColors.textSoftWhite,
                  ),
                ),
                Spacer(),
                HoverButton(
                    icon: Icons.monetization_on_outlined,
                  onPressed: () => _showPaymentDialog(context, ref),
                  label: "تسديد مبلغ",
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        children: [
          Expanded(flex: 2, child: _headerText("الوصف")),
          Expanded(flex: 1, child: _headerText("التاريخ")),
          Expanded(flex: 1, child: _headerText("المبلغ")),
        ],
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, WidgetRef ref) {
    final tempStart = ref.watch(tempStartDateProvider);
    final tempEnd = ref.watch(tempEndDateProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt_outlined, color: AppColors.goldAccent),
          const SizedBox(width: 15),

          // Start
          _buildDateTile(
              context,
              "من:",
              tempStart,
                  (date) => ref.read(tempStartDateProvider.notifier).state = date
          ),

          const SizedBox(width: 20),

          // End
          _buildDateTile(
              context,
              "إلى:",
              tempEnd,
                  (date) => ref.read(tempEndDateProvider.notifier).state = date
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldAccent,
              foregroundColor: AppColors.burgundyDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            onPressed: () {
              ref.read(financialStartDateProvider.notifier).state = ref.read(tempStartDateProvider);
              ref.read(financialEndDateProvider.notifier).state = ref.read(tempEndDateProvider);
            },
            child: const Text("تأكيد", style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
          ),
          const Spacer(),

          if (tempStart != null || tempEnd != null)
            IconButton(
              onPressed: () {
                ref.read(tempStartDateProvider.notifier).state = null;
                ref.read(tempEndDateProvider.notifier).state = null;
                ref.read(financialStartDateProvider.notifier).state = null;
                ref.read(financialEndDateProvider.notifier).state = null;
              },
              icon: const Icon(Icons.refresh, color: Colors.redAccent),
              tooltip: "إعادة تعيين",
            ),
        ],
      ),
    );
  }

  Widget _buildDateTile(BuildContext context, String label, DateTime? date, Function(DateTime) onSelected) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppColors.goldAccent,
                  onPrimary: AppColors.burgundyDark,
                  surface: AppColors.burgundyMid,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) onSelected(picked);
      },
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontFamily: 'Almarai')),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.4)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              date != null ? DateFormat('yyyy-MM-dd').format(date) : "اختيار",
              style: const TextStyle(color: AppColors.goldAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.goldAccent,
        fontWeight: FontWeight.bold,
        fontFamily: 'Almarai',
        fontSize: 14,
      ),
    );
  }

  Widget _buildRecordsTable(WidgetRef ref, List<FinancialRecordsDTO> records) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history, color: AppColors.goldAccent, size: 24),
              SizedBox(width: 12),
              Text(
                "سجل الحركات الأخيرة",
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Ruqaa',
                  color: AppColors.goldAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Table Header
          _buildTableHeader(),
          const Divider(color: AppColors.goldAccent, thickness: 0.5),

          // Items
          Expanded(
            child: records.isEmpty
                ? const Center(child: Text("لا توجد حركات مسجلة حالياً", style: TextStyle(color: AppColors.textMuted)))
                : ListView.builder(
              itemCount: records.length,
              key: const PageStorageKey('financials_list_scroll_position'),
              itemExtent: 90,
              itemBuilder: (context, index) {
                final record = records[index];
                return _buildRecordRow(ref, context, record, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordRow(WidgetRef ref, BuildContext context, FinancialRecordsDTO record, int index) {
    final isPayment = record.description.contains("دفعة");
    final color = isPayment ? Colors.greenAccent : Colors.redAccent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        hoverColor: AppColors.goldAccent.withValues(alpha: 0.05),
        splashColor: AppColors.goldAccent.withValues(alpha: 0.1),
        onLongPress: () async {
          if(isPayment){
            final bool confirmed = await AppConfirmDialog.show(
              context: context,
              title: "تأكيد حذف مبلغ سابق",
              message: "هل انت متاكد من حذف مبلغ بقيمة ${record.amount}",
              confirmLabel: "تأكيد الحذف",
              icon: Icons.delete_outline,
              iconColor: Colors.redAccent,
              confirmBtnColor: Colors.redAccent,
              confirmTextColor: Colors.white,
            ) ??
                false;

            if(confirmed){
              final responseText = await deleteRecord(ref, record.id);
              if(context.mounted){
                AppToast.success(context, responseText);
              }
            }
          }else{
            final saleId = await getSaleId(ref, record.id);
            if(context.mounted){
              showDialog(
                context: context,
                builder: (context) => SaleDetailsDialog(saleId: saleId),
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: index.isEven
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              // Description
              Expanded(
                flex: 2,
                child: Text(
                  record.description,
                  style: const TextStyle(color: AppColors.textSoftWhite, fontFamily: 'Almarai'),
                ),
              ),
              // Date
              Expanded(
                flex: 1,
                child: Text(
                  DateFormat('yyyy-MM-dd HH:mm').format(record.date),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              // Amount
              Expanded(
                flex: 1,
                child: Text(
                  "${isPayment ? '-' : '+'}${record.amount.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    final balance = TextEditingController();
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.burgundyDark,
          title: const Text(
              "تسجيل دفعة جديدة",
              style: TextStyle(color: AppColors.goldAccent, fontFamily: 'Ruqaa')
          ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  hintText: "أدخل المبلغ المدفوع",
                  controller: balance,
                  prefixIcon: Icons.attach_money,
                  isNumber: true,
                  autofocus: true,
                ),
              ],
            ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.goldAccent),
              onPressed: () async {
                final amount = double.tryParse(balance.text);
                if (amount != null && amount > 0) {
                  Navigator.pop(context);
                  await payBalance(ref, amount);
                  if(context.mounted) {
                    AppToast.success(context, "تم تسجيل الدفعة");
                  }
                } else {
                  AppToast.error(context, "يرجى إدخال مبلغ صحيح");
                }
              },
              child: const Text("تأكيد الدفع", style: TextStyle(color: Colors.black)),
            ),
          ],
        )
    );
  }
}