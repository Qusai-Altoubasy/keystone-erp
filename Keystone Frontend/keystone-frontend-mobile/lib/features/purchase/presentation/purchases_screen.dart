import 'package:keystone_frontend/features/purchase/presentation/purchase_details_screen.dart';
import 'package:keystone_frontend/shared/utils/app_navigator.dart';
import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_table_skeleton.dart';
import '../domain/purchase_models.dart';
import 'purchases_provider.dart';
import 'create_purchase_screen.dart';

class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(purchasesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => AppNavigator.push(
            context,
            const CreatePurchaseScreen(),
            transition: AppTransition.scaleFade
        ),
        backgroundColor: const Color(0xFF00C853),
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: Text("فاتورة جديدة", style: _styleAlmarai(bold: true)),
      ),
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
          child: RefreshIndicator(
            onRefresh: () async{
              await HapticFeedback.vibrate();
              return await ref.refresh(purchasesProvider.future);
            },
            color: AppColors.goldAccent,
            backgroundColor: AppColors.burgundyDark,

            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: listAsync.maybeWhen(
                    data: (list) => _buildHeader(context, list.length),
                    orElse: () => _buildHeader(context, 0),
                  ),
                ),

                SliverToBoxAdapter(
                  child: _buildFilterSection(context, ref),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                listAsync.when(
                  loading: () => AppTableSkeleton(),
                  error: (err, stack) => AppErrorView(error: err),
                  data: (list) {
                    if (list.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppEmptyState(icon: Icons.shopping_cart_outlined,
                            title: 'لا توجد فواتير'),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildPurchaseCard(context, list[index]),
                          childCount: list.length,
                        ),
                      ),
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(12),
      decoration: _premiumBoxDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("المشتريات", style: _styleRuqaa(size: 28, bold: true)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.goldAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.3)),
            ),
            child: Text(
                '$count فاتورة',
                style: _styleMonospaceGold(bold: true, size: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, WidgetRef ref) {
    final tempStart = ref.watch(tempStartDateProvider);
    final tempEnd = ref.watch(tempEndDateProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.filter_list, color: AppColors.goldAccent),
        title: Text("تصفية حسب التاريخ", style: _styleAlmarai(size: 14)),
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
                    _buildDateTile(
                      context,
                      "من تاريخ",
                      tempStart,
                          (d) => ref.read(tempStartDateProvider.notifier).state = d,
                    ),
                    const SizedBox(width: 12),
                    _buildDateTile(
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

  Widget _buildDateTile(BuildContext context, String label, DateTime? date, Function(DateTime) onSelected) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppColors.goldAccent,
                  onPrimary: AppColors.burgundyDark,
                  surface: AppColors.burgundyMid,
                ),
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
              style: _styleAlmarai(color: AppColors.textMuted, size: 11),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: AppColors.goldAccent),
                  const SizedBox(width: 8),
                  FittedBox(
                    child: Text(
                      date != null ? DateFormat('yyyy-MM-dd').format(date) : "اختر",
                      style: _styleMonospaceGold(bold: true, size: 12),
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

  Widget _buildPurchaseCard(BuildContext context, PurchaseDetailResponse purchase) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => AppNavigator.push(
              context,
              PurchaseDetailsScreen(purchaseId: purchase.id),
              transition: AppTransition.slideFromRight
          ),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.goldAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text("#${purchase.id}", style: _styleMonospaceGold(bold: true)),
                    ),
                    Text(
                      DateFormat('yyyy/MM/dd HH:mm').format(purchase.date),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border, height: 24, thickness: 0.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.receipt_long, color: AppColors.goldAccent, size: 20),
                        const SizedBox(width: 8),
                        Text("إجمالي الفاتورة", style: _styleAlmarai(size: 14)),
                      ],
                    ),
                    Text(
                      '${purchase.totalCost.toStringAsFixed(2)} د.أ',
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 18, color: AppColors.goldAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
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
              ref.read(purchaseActionsProvider).applyDateFilter();
            },
            child: Text("تطبيق الفلتر", style: _styleAlmarai(bold: true)),
          ),
        ),
        if (hasFilter) ...[
          const SizedBox(width: 10),
          IconButton(
            onPressed: () {
              ref.read(purchaseActionsProvider).resetFilter();
            },
            icon: const Icon(Icons.refresh, color: Colors.redAccent),
          ),
        ],
      ],
    );
  }

  // Text Style Helpers

  TextStyle _styleRuqaa({double size = 14, Color color = AppColors.textSoftWhite, bool bold = false}) =>
      TextStyle(fontFamily: 'Ruqaa', fontSize: size, color: color, fontWeight: bold ? FontWeight.bold : FontWeight.normal);

  TextStyle _styleAlmarai({double size = 14, Color color = AppColors.textSoftWhite, bool bold = false}) =>
      TextStyle(fontFamily: 'Almarai', fontSize: size, color: color, fontWeight: bold ? FontWeight.bold : FontWeight.normal);

  TextStyle _styleMonospaceGold({bool bold = false, double size = 14}) =>
      TextStyle(color: AppColors.goldAccent, fontFamily: 'monospace', fontSize: size, fontWeight: bold ? FontWeight.bold : FontWeight.normal);
}