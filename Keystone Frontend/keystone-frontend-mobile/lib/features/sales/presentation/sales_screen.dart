import 'package:keystone_frontend/features/sales/presentation/sale_details_screen.dart';
import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../shared/theme/app_theme.dart';
import '../../../shared/utils/app_navigator.dart';
import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/app_table_skeleton.dart';
import '../domain/sales_models.dart';
import 'create_sale_screen.dart';
import 'sales_provider.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final filteredSalesAsync = ref.watch(filteredSalesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => AppNavigator.push(
            context,
            const CreateSaleScreen(),
            transition: AppTransition.scaleFade
        ),
        backgroundColor: const Color(0xFF00C853),
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: const Text(
          "بيع جديدة",
          style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold),
        ),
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
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [

              SliverToBoxAdapter(
                child: filteredSalesAsync.maybeWhen(
                  data: (tableData) => _buildHeader(context, ref, tableData.items.length, selectedTab),
                  orElse: () => _buildHeader(context, ref, 0, selectedTab),
                ),
              ),

              filteredSalesAsync.when(
                loading: () => const AppTableSkeleton(),
                error: (err, stack) => AppErrorView(error: err),
                data: (tableData) {
                  if (tableData.items.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyState(icon: Icons.shopping_bag_outlined,
                          title: "لا توجد مبيعات"),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final item = tableData.items[index];
                          if (item is SaleSummary) {
                            return _buildSummaryCard(context, ref, item);
                          } else {
                            return _buildItemCard(context, ref, item as SaleItemStatus);
                          }
                        },
                        childCount: tableData.items.length,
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
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, int count, String currentTab) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      decoration: _premiumBoxDecoration(),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "المبيعات",
                style: TextStyle(
                  fontFamily: 'Ruqaa',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.goldAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$count عملية',
                  style: const TextStyle(color: AppColors.goldAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
            ),
            child: TextField(
              onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: "بحث عن زبون أو منتج...",
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: AppColors.goldAccent, size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildTabs(ref, currentTab),
          if(currentTab == 'VERIFIED') ...[
            const SizedBox(height: 16,),
            _buildFilterSection(context, ref)
          ]
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, WidgetRef ref, SaleSummary item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.burgundyLight.withValues(alpha: 0.2),
            AppColors.burgundyDark.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.15)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => AppNavigator.push(
              context,
              SaleDetailsScreen(saleId: item.id),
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
                    Text(
                      "#${item.id}",
                      style: const TextStyle(
                        color: AppColors.goldAccent,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Text(
                      DateFormat('yyyy/MM/dd HH:mm').format(item.date),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border, height: 24, thickness: 0.5),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.goldAccent.withValues(alpha: 0.1),
                      child: const Icon(Icons.person, color: AppColors.goldAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.customerName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Ruqaa',
                            ),
                          ),
                          Text(
                            "إجمالي: ${item.totalAmount.toStringAsFixed(2)} د.أ",
                            style: const TextStyle(color: AppColors.goldAccent, fontSize: 14, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: AppColors.textMuted, size: 14),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, WidgetRef ref, SaleItemStatus item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.burgundyLight.withValues(alpha: 0.2),
            AppColors.burgundyDark.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.15)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => AppNavigator.push(
              context,
              SaleDetailsScreen(saleId: item.saleId),
              transition: AppTransition.slideFromRight
          ),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${item.productName} - ${item.qty}",
                        style: const TextStyle(
                            color: AppColors.goldAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            fontFamily: 'Almarai'),
                      ),
                    ),
                    _buildStatusChip(item.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "الزبون: ${item.customerName}",
                  style: const TextStyle(color: Colors.white70, fontFamily: 'Ruqaa', fontSize: 15),
                ),
                if (item.groomName != null)
                  Text(
                    "العريس: ${item.groomName}",
                    style: const TextStyle(color: Colors.white60, fontSize: 13, fontFamily: 'Almarai'),
                  ),
                const Divider(color: AppColors.border, height: 24, thickness: 0.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox.shrink(),
                    InkWell(
                      onTap: () => _showStatusPicker(context, ref, item),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.goldAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 16, color: AppColors.goldAccent),
                            SizedBox(width: 4),
                            Text(
                              "تحديث الحالة",
                              style: TextStyle(color: AppColors.goldAccent, fontSize: 12, fontFamily: 'Almarai'),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildTabs(WidgetRef ref, String currentTab) {
    final tabs = [
      {'label': 'OK', 'id': 'VERIFIED'},
      {'label': 'بانتظار المراجعة', 'id': 'WAITING_FOR_VERIFICATION'},
      {'label': 'التصميم', 'id': 'DESIGN'},
      {'label': 'الواقف', 'id': 'WAITING_APPROVAL'},
      {'label': 'الطباعة', 'id': 'PRINTING'},
      {'label': 'الجاهز', 'id': 'READY'},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY'},
      {'label': 'تم الاستلام', 'id': 'DELIVERED'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = currentTab == tab['id'];
          return Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: InkWell(
              onTap: () => ref.read(selectedTabProvider.notifier).state = tab['id'] as String,
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(colors: [AppColors.goldAccent, Color(0xFFE5B800)])
                      : null,
                  color: isSelected ? null : AppColors.burgundyLight.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: isSelected ? AppColors.goldAccent : AppColors.border.withValues(alpha: 0.2)
                  ),
                ),
                child: Text(
                  tab['label'] as String,
                  style: TextStyle(
                    color: isSelected ? AppColors.burgundyDark : AppColors.textSoftWhite,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                    fontFamily: 'Almarai',
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context, WidgetRef ref) {
    final tempStart = ref.watch(tempStartDateProvider);
    final tempEnd = ref.watch(tempEndDateProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.filter_list, color: AppColors.goldAccent),
        title: Text(
            "تصفية حسب التاريخ",
            style: _styleAlmarai(size: 14)),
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
              ref.read(saleActionsProvider).applyDateFilter();
            },
            child: Text("تطبيق الفلتر", style: _styleAlmarai(bold: true)),
          ),
        ),
        if (hasFilter) ...[
          const SizedBox(width: 10),
          IconButton(
            onPressed: () {
              ref.read(saleActionsProvider).resetFilter();
            },
            icon: const Icon(Icons.refresh, color: Colors.redAccent),
          ),
        ],
      ],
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

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.5)),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
      ),
    );
  }

  TextStyle _styleAlmarai({double size = 14, Color color = AppColors.textSoftWhite, bool bold = false}) =>
      TextStyle(fontFamily: 'Almarai', fontSize: size, color: color, fontWeight: bold ? FontWeight.bold : FontWeight.normal);

  TextStyle _styleMonospaceGold({bool bold = false, double size = 14}) =>
      TextStyle(color: AppColors.goldAccent, fontFamily: 'monospace', fontSize: size, fontWeight: bold ? FontWeight.bold : FontWeight.normal);

  void _showStatusPicker(BuildContext context, WidgetRef ref, SaleItemStatus item) {
    final statuses = [
      {'label': 'التصميم', 'id': 'DESIGN'},
      {'label': 'الواقف', 'id': 'WAITING_APPROVAL'},
      {'label': 'الطباعة', 'id': 'PRINTING'},
      {'label': 'الجاهز', 'id': 'READY'},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY'},
      {'label': 'تم الاستلام', 'id': 'DELIVERED'},
      {'label': 'تمت المراجعة', 'id': 'VERIFIED'}
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.burgundyMid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                "تحديث حالة الطلب",
                style: TextStyle(
                    color: AppColors.goldAccent,
                    fontSize: 18,
                    fontFamily: 'Ruqaa'
                )
            ),
            const Divider(color: AppColors.goldAccent, thickness: 0.1),
            ...statuses.map((s) => ListTile(
              title: Text(
                  s['label']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Almarai'
                  )
              ),
              onTap: () {
                Navigator.pop(context);
                _updateStatus(context, ref, item.saleId, item.saleItemId, s['id']!);
              },
            )),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, int saleId, int itemId, String newStatus) async {
    await RunAction.run(
        context,
        action: () async => await ref.read(saleActionsProvider).updateItemStatus(saleId, itemId, newStatus),
        onSuccess: () {
          if (context.mounted) AppToast.success(context, "تم التحديث");
        }
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'DESIGN': return 'تصميم';
      case 'WAITING_APPROVAL': return 'واقف';
      case 'PRINTING': return 'طباعة';
      case 'READY': return 'جاهز';
      case 'ON_ITS_WAY': return 'في الطريق';
      case 'DELIVERED': return 'تم الاستلام';
      default: return status;
    }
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