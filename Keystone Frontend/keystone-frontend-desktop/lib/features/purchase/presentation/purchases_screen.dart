import 'package:keystone_frontend/features/purchase/presentation/purchase_details_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../domain/purchase_models.dart';
import 'purchases_provider.dart';
import 'create_purchase_dialog.dart';

class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        padding: const EdgeInsets.all(24.0),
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
        child: Column(
          children: [
            _buildHeaderSection(context, ref),
            const SizedBox(height: 20),
            _buildFilterSection(context, ref),
            const SizedBox(height: 20),
            Expanded(child: _buildBody(context, ref)),
          ],
        ),
      ),
    );
  }

  // Header
  Widget _buildHeaderSection(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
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
                  Icons.shopping_cart_outlined,
                  color: AppColors.burgundyDark,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'المشتريات',
                    style: TextStyle(
                      fontFamily: 'Ruqaa',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSoftWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'سجل فواتير الشراء من الموردين',
                    style: TextStyle(
                      fontFamily: 'Almarai',
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Add Button
          _buildAddButton(context, ref),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00C853),
            const Color(0xFF00C853).withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00C853).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showDialog(
            context: context,
            builder: (_) => const CreatePurchaseDialog(),
          ),
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                    Icons.add_shopping_cart,
                    color: Colors.white,
                    size: 22
                ),
                SizedBox(width: 10),
                Text(
                  'إضافة مشتريات جديدة',
                  style: TextStyle(
                    fontFamily: 'Almarai',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Body
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(purchasesProvider);

    return listAsync.when(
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
      data: (list) => list.isEmpty
          ? _buildEmptyState(context)
          : _buildTable(context, ref, list),
    );
  }

  // Table
  Widget _buildTable(BuildContext context, WidgetRef ref, List<PurchaseDetailResponse> list) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [

          const Row(
            children: [
              Icon(Icons.history, color: AppColors.goldAccent, size: 24),
              SizedBox(width: 12),
              Text(
                "سجل المشتريات الأخيرة",
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Ruqaa',
                  color: AppColors.goldAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTableHeader(),

          // Divider
          const Divider(color: AppColors.goldAccent, thickness: 0.5),

          Expanded(
            child: ListView.builder(
              key: const PageStorageKey('purchases_list_scroll_position'),
              itemCount: list.length,
              itemExtent: 90,
              itemBuilder: (context, index) =>
                  _buildTableRow(context, ref, list[index], index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        children: [
          _headerCell('رقم الفاتورة', flex: 2),
          _headerCell('التاريخ', flex: 3),
          _headerCell('الإجمالي', flex: 2),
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

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.goldAccent,
          fontWeight: FontWeight.bold,
          fontFamily: 'Almarai',
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, WidgetRef ref, PurchaseDetailResponse purchase, int index) {

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        hoverColor: AppColors.goldAccent.withValues(alpha: 0.05),
        splashColor: AppColors.goldAccent.withValues(alpha: 0.1),
        onTap: () => showDialog(
          context: context,
          builder: (_) =>
              PurchaseDetailsDialog(purchaseId: purchase.id),
        ),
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
              // ID
              Expanded(
                flex: 2,
                child: Text(
                  purchase.id.toString(),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    color: AppColors.goldAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Date
              Expanded(
                flex: 3,
                child: Text(
                  DateFormat('yyyy / MM / dd', 'en').format(purchase.date),
                  style: const TextStyle(
                    fontFamily: 'Almarai',
                    fontSize: 15,
                    color: AppColors.textSoftWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Total Cost
              Expanded(
                flex: 2,
                child: Text(
                  '${purchase.totalCost.toStringAsFixed(3)} د.أ',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    color: AppColors.textSoftWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Empty States
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.burgundyLight.withValues(alpha: 0.3),
                  AppColors.burgundyDark.withValues(alpha: 0.5),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 65,
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'لا توجد مشتريات',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.goldAccent,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'قم بإضافة فاتورة مشتريات جديدة لتظهر هنا',
            style: TextStyle(
              fontFamily: 'Almarai',
              fontSize: 15,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent,
                  AppColors.goldAccent.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldAccent.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const CreatePurchaseDialog(),
                ),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_shopping_cart,
                          color: AppColors.burgundyDark, size: 22),
                      SizedBox(width: 12),
                      Text(
                        'أضف أول فاتورة',
                        style: TextStyle(
                          fontFamily: 'Almarai',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.burgundyDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}