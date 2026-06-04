import 'package:keystone_frontend/features/customer/domain/customer_model.dart';
import 'package:keystone_frontend/features/customer/presentation/add_customer_dialog.dart';
import 'package:keystone_frontend/features/customer/presentation/customer_statement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import 'customer_provider.dart';

class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final customersAsync = ref.watch(filteredCustomersProvider);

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
              _buildHeaderSection(context, ref, customersAsync, selectedTab),

              const SizedBox(height: 30),

              // Customers Grid
              Expanded(
                child: customersAsync.when(
                  data: (customers) => customers.isEmpty
                      ? _buildEmptyState(context)
                      : _buildCustomersGrid(context, customers),
                  loading: () => _buildLoadingState(),
                  error: (err, stack) => _buildErrorState(err.toString()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header Section
  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, AsyncValue<List<Customer>> customersAsync, String currentTab) {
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
                      Icons.people,
                      color: AppColors.burgundyDark,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "الزبائن",
                        style: TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSoftWhite,
                        ),
                      ),
                      SizedBox(height: 15,),
                      Text(
                        "تتبع وإدارة الزبائن والحسابات",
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

              // Customers Count Badge
              customersAsync.when(
                data: (customers) => Container(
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
                        Icons.people_outline,
                        color: AppColors.goldAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${customers.length} زبون',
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

          // Search Bar & Add Button Row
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
                    ref.read(searchProvider.notifier).state = val,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: "ابحث عن زبون...",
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

              // Add Customer Button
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
                        builder: (context) => AddCustomerDialog(),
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
                            Icons.person_add,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "زبون جديد",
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

          _buildTabs(ref, currentTab)
        ],
      ),
    );
  }

  // Tabs Section
  Widget _buildTabs(WidgetRef ref, String currentTab) {
    final tabs = [
      {'label': 'الكل', 'id': 'الكل'},
      {'label': 'الزرقاء', 'id': 'الزرقاء'},
      {'label': 'ماركا', 'id': 'ماركا'},
      {'label': 'اربد', 'id': 'اربد'},
      {'label': 'المفرق', 'id': 'المفرق'},
      {'label': 'الرمثا', 'id': 'الرمثا'},
      {'label': 'جرش', 'id': 'جرش'},
      {'label': 'الكرك', 'id': 'الكرك'},
      {'label': 'العقبة', 'id': 'العقبة'},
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
                          color:
                          AppColors.goldAccent.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(
                              Icons.location_on,
                              color: AppColors.burgundyDark,
                              size: 18,
                            ),
                          ),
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

  // Customers Grid
  Widget _buildCustomersGrid(BuildContext context, List<Customer> customers) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisExtent: 300,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];
        return _buildCustomerCard(context, customer);
      },
    );
  }

  // Customer Card
  Widget _buildCustomerCard(BuildContext context, Customer customer) {
    final hasDebt = customer.currentBalance > 0;
    final debtColor = hasDebt ? const Color(0xFFFF5252) : const Color(0xFF4CAF50);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.burgundyLight.withValues(alpha: 0.4),
            AppColors.burgundyDark.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => CustomerStatement(customerId: customer.id),
            );
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: AppColors.goldAccent.withValues(alpha: 0.1),
          highlightColor: AppColors.goldAccent.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Name + Icon)
                Row(
                  children: [
                    // Customer Icon
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.goldAccent.withValues(alpha: 0.3),
                            AppColors.goldAccent.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.goldAccent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: AppColors.goldAccent,
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Customer Name
                    Expanded(
                      child: Text(
                        customer.name,
                        style: const TextStyle(
                          color: AppColors.goldAccent,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Ruqaa',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Contact Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.burgundyDark.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_android,
                            color: AppColors.textMuted,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            customer.phoneNumber,
                            style: const TextStyle(
                              color: AppColors.textSoftWhite,
                              fontSize: 14,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: AppColors.goldAccent.withValues(alpha: 0.7),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              customer.address,
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                                fontFamily: 'Almarai',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.border.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Balance Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        debtColor.withValues(alpha: 0.15),
                        debtColor.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: debtColor.withValues(alpha: 0.3),
                      width: 1.5,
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
                            color: debtColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hasDebt ? "الرصيد المستحق" : "لا يوجد رصيد",
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              fontFamily: 'Almarai',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${customer.currentBalance.toStringAsFixed(2)} د.أ",
                        style: TextStyle(
                          color: debtColor,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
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

  // Loading State
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.3),
                  AppColors.goldAccent.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.goldAccent,
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'جاري تحميل الزبائن...',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 16,
              fontFamily: 'Almarai',
            ),
          ),
        ],
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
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
                Icons.people_outline,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 70,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'لا يوجد زبائن',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.goldAccent,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'قم بإضافة زبائن جدد لعرضهم هنا',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 16,
              fontFamily: 'Almarai',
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
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AddCustomerDialog(),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_add,
                        color: AppColors.burgundyDark,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "أضف زبونك الأول",
                        style: TextStyle(
                          color: AppColors.burgundyDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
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
    );
  }

  // Error State
  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.red.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 60,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'حدث خطأ في تحميل الزبائن',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red,
              fontFamily: 'Almarai',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            error,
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
}