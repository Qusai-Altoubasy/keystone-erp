import 'package:keystone_frontend/features/sales/presentation/sale_details_dialog.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/sales_table_skeleton.dart';
import '../domain/sales_models.dart';
import 'create_sale_dialog.dart';
import 'sales_provider.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final filteredSalesAsync = ref.watch(filteredSalesProvider);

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
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header Section
              _buildHeaderSection(context, ref, selectedTab),

              const SizedBox(height: 30),

              // Data Table
              Expanded(
                child: filteredSalesAsync.when(
                  error: (err, _) => Center(
                    child: Text(
                      "خطأ في تحميل البيانات: $err",
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  loading: () => _buildLoadingState(),
                  data: (tableData) => _buildDataTable(context, ref, tableData),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER SECTION
  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, String currentTab) {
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
                      Icons.point_of_sale,
                      color: AppColors.burgundyDark,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "المبيعات",
                        style: TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSoftWhite,
                        ),
                      ),
                      SizedBox(height: 15,),
                      Text(
                        "تتبع وإدارة عمليات البيع وحالات الطلبات",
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

              // Sales Count Badge
              ref.watch(filteredSalesProvider).when(
                data: (tableData) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.goldAccent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.receipt_long,
                        color: AppColors.goldAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${tableData.items.length} عملية',
                        style: const TextStyle(
                          color: AppColors.goldAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Almarai',
                        ),
                      ),
                    ],
                  ),
                ),
                loading: () => const SizedBox(),
                error: (_, _) => const SizedBox(),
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

          // Search Bar & Add Button
          Row(
            children: [
              // Search Bar
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.burgundyDark.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextField(
                    onChanged: (val) =>
                    ref.read(searchQueryProvider.notifier).state = val,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: "بحث عن عملية بيع (الزبون، العريس، المنتج...)",

                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 15,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.goldAccent,
                        size: 24,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Add Sale Button
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF00C853),
                      const Color(0xFF00C853).withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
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
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => CreateSaleDialog(),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.add_shopping_cart,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "عملية بيع جديدة",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Almarai',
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

          const SizedBox(height: 24),

          _buildTabsSection(ref, currentTab)
        ],
      ),
    );
  }

  // TABS SECTION
  Widget _buildTabsSection(WidgetRef ref, String currentTab) {
    final tabs = [
      {'label': 'الكل', 'id': 'ALL', 'icon': Icons.dashboard},
      {'label': 'التصميم', 'id': 'DESIGN', 'icon': Icons.brush},
      {'label': 'الواقف', 'id': 'WAITING_APPROVAL', 'icon': Icons.hourglass_top},
      {'label': 'الطباعة', 'id': 'PRINTING', 'icon': Icons.print},
      {'label': 'الجاهز', 'id': 'READY', 'icon': Icons.check_circle},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY', 'icon': Icons.delivery_dining},
      {'label': 'تم الاستلام', 'id': 'DELIVERED', 'icon': Icons.inventory},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isSelected = currentTab == tab['id'];
            return Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => ref.read(selectedTabProvider.notifier).state =
                  tab['id'] as String,
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                        colors: [
                          AppColors.goldAccent,
                          AppColors.goldAccent.withValues(alpha: 0.8),
                        ],
                      )
                          : null,
                      color: isSelected
                          ? null
                          : AppColors.burgundyLight.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.goldAccent
                            : AppColors.border.withValues(alpha: 0.4),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: AppColors.goldAccent
                              .withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tab['icon'] as IconData,
                          size: 18,
                          color: isSelected
                              ? AppColors.burgundyDark
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tab['label'] as String,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.burgundyDark
                                : AppColors.textSoftWhite,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontFamily: 'Almarai',
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // DATA TABLE
  Widget _buildDataTable(BuildContext context, WidgetRef ref, SalesTableData tableData,) {
    if (tableData.items.isEmpty) {
      return _buildEmptyState();
    }

    final isSummary = tableData.type == SalesTableType.summary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Fixed Header
          _buildFixedHeader(isSummary),

          // Gradient Divider
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.goldAccent.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Data Rows
          Expanded(
            child: ListView.builder(
              key: const PageStorageKey('sales_list_scroll_position'),
              itemCount: tableData.items.length,
              itemExtent: 90,
              itemBuilder: (context, index) {
                final item = tableData.items[index];
                final dynamic uniqueId = (item is SaleSummary)
                    ? item.id
                    : (item as SaleItemStatus).saleId;

                return _buildRowWrapper(
                  context,
                  uniqueId,
                  index,
                  isSummary
                      ? _buildSummaryRow(context, ref, item as SaleSummary)
                      : _buildItemRow(context, ref, item as SaleItemStatus),
                  key: ValueKey(uniqueId),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // FIXED HEADER
  Widget _buildFixedHeader(bool isSummary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.7),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Row(
        children: isSummary
            ? [
          const Expanded(
            flex: 1,
            child: Text(
              "رقم الفاتورة",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              "التاريخ",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 3,
            child: Text(
              "الزبون",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              "الإجمالي",
              style: _headerStyle,
            ),
          ),
        ]
            : [
          const Expanded(
            flex: 2,
            child: Text(
              "التاريخ",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 3,
            child: Text(
              "الزبون",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 3,
            child: Text(
              "المنتج",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              "الكمية",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 4,
            child: Text(
              "اسم العريس",
              style: _headerStyle,
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              "الإجراءات",
              style: _headerStyle,
            ),
          ),
        ],
      ),
    );
  }

  // SUMMARY ROW
  Widget _buildSummaryRow(BuildContext context, WidgetRef ref, SaleSummary item,) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Invoice Number
          Expanded(
            flex: 1,
            child: Text(
              item.id.toString(),
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Date
          Expanded(
            flex: 2,
            child: Text(
              DateFormat('MM/dd HH:mm').format(item.date),
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 15,
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Customer Name
          Expanded(
            flex: 3,
            child: Text(
              item.customerName,
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                fontFamily: 'Ruqaa',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Total Amount
          Expanded(
            flex: 2,
            child: Text(
              "${item.totalAmount.toStringAsFixed(2)} د.أ",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ITEM ROW
  Widget _buildItemRow(BuildContext context, WidgetRef ref, SaleItemStatus item,) {
    final statusLabel = _getStatusLabel(item.status);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // Date
          Expanded(
            flex: 2,
            child: Text(
              DateFormat('MM/dd HH:mm').format(item.date),
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Customer Name
          Expanded(
            flex: 3,
            child: Text(
              item.customerName,
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 15,
                fontFamily: 'Ruqaa',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Product Name
          Expanded(
            flex: 3,
            child: Text(
              item.productName,
              style: const TextStyle(
                color: AppColors.textSoftWhite,
                fontSize: 14,
                fontFamily: 'Almarai',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Quantity
          Expanded(
            flex: 2,
            child: Text(
              item.qty.toString(),
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Groom Name
          Expanded(
            flex: 4,
            child: Text(
              item.groomName ?? "-",
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Almarai',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Update Button
          Expanded(
            flex: 2,
            child: Row(
              children: [
                HoverButton(
                  icon: Icons.edit,
                  onPressed: () => _showStatusPicker(context, ref, item),
                  label: statusLabel,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ROW WRAPPER
  Widget _buildRowWrapper(BuildContext context, int saleId, int index, Widget child, {Key? key}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: key,
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => SaleDetailsDialog(saleId: saleId),
          );
        },
        hoverColor: Colors.white.withValues(alpha: 0.05),
        child: Container(
          decoration: BoxDecoration(
            color: index.isEven
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.02),
            border: Border(
              bottom: BorderSide(
                color: AppColors.border.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  // STATUS PICKER DIALOG
  void _showStatusPicker(BuildContext context, WidgetRef ref, SaleItemStatus item,) {
    final statuses = [
      {'label': 'التصميم', 'id': 'DESIGN'},
      {'label': 'الواقف', 'id': 'WAITING_APPROVAL'},
      {'label': 'الطباعة', 'id': 'PRINTING'},
      {'label': 'الجاهز', 'id': 'READY'},
      {'label': 'في الطريق', 'id': 'ON_ITS_WAY'},
      {'label': 'تم الاستلام', 'id': 'DELIVERED'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.burgundyMid,
        title: const Text(
          "تحديث حالة العنصر",
          style: TextStyle(
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            final isCurrent = item.status == status['id'];
            final statusColor = _getStatusColor(status['id']!);

            return ListTile(
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(
                status['label']!,
                style: TextStyle(
                  color: isCurrent ? AppColors.goldAccent : Colors.white,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isCurrent
                  ? const Icon(Icons.check, color: AppColors.goldAccent)
                  : null,
              onTap: () async {
                Navigator.pop(context);
                await _updateStatus(
                  context,
                  ref,
                  item.saleId,
                  item.saleItemId,
                  status['id']!,
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, int saleId, int itemId, String newStatus) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.goldAccent),
      ),
    );

    try {
      await ref
          .read(saleActionsProvider)
          .updateItemStatus(saleId, itemId, newStatus);

      if (context.mounted) {
        Navigator.pop(context);
        AppToast.success(context, "تم تحديث الحالة بنجاح");
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        AppToast.error(context, "فشل تحديث الحالة");
      }
    }
  }

  // HELPER FUNCTIONS
  Color _getStatusColor(String status) {
    switch (status) {
      case 'DESIGN':
        return Colors.blue;
      case 'WAITING_APPROVAL':
        return Colors.orange;
      case 'PRINTING':
        return Colors.purple;
      case 'READY':
        return Colors.green;
      case 'ON_ITS_WAY':
        return Colors.teal;
      case 'DELIVERED':
        return const Color(0xFF4CAF50);
      default:
        return AppColors.textMuted;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'DESIGN':
        return 'تصميم';
      case 'WAITING_APPROVAL':
        return 'واقف';
      case 'PRINTING':
        return 'طباعة';
      case 'READY':
        return 'جاهز';
      case 'ON_ITS_WAY':
        return 'في الطريق';
      case 'DELIVERED':
        return 'تم';
      default:
        return status;
    }
  }

  // LOADING STATE
  Widget _buildLoadingState() {
    return const SalesTableSkeleton();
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
                Icons.receipt_long_outlined,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 60,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد عمليات بيع',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textSoftWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ بإضافة عمليات البيع الخاصة بك',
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

  // CONSTANTS
  static const _headerStyle = TextStyle(
    color: AppColors.textMuted,
    fontWeight: FontWeight.bold,
    fontFamily: 'Almarai',
    fontSize: 14,
  );
}