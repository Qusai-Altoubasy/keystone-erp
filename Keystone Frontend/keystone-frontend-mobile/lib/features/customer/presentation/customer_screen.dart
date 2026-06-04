import 'package:keystone_frontend/features/customer/domain/customer_model.dart';
import 'package:keystone_frontend/features/customer/presentation/add_customer_screen.dart';
import 'package:keystone_frontend/features/customer/presentation/customer_statement.dart';
import 'package:keystone_frontend/shared/utils/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_view.dart';
import 'customer_provider.dart';

class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final customersAsync = ref.watch(filteredCustomersProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => AppNavigator.push(
            context,
            const AddCustomerScreen(),
            transition: AppTransition.scaleFade
        ),
        backgroundColor: const Color(0xFF00C853),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          "زبون جديد",
          style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold),
        ),
      ),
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
        child: SafeArea(
          child: customersAsync.when(
            error: (err, stack) => AppErrorView(error: err),
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: AppColors.goldAccent,
              ),
            ),
            data: (customers) => RefreshIndicator(
              onRefresh: () async{
                await HapticFeedback.vibrate();
                return await ref.refresh(customersListProvider.future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeaderSection(context, ref, customers.length, selectedTab),
                  ),
                  if (customers.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyState(
                        icon: Icons.people_outline,
                        title: "لا يوجد زبائن حالياً",
                      ),
                    )                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildCustomerCard(context, customers[index]),
                          childCount: customers.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 80),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, int customerCount, String currentTab) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      decoration: _premiumBoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "الزبائن",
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
                  '$customerCount زبون',
                  style: const TextStyle(
                      color: AppColors.goldAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold
                  ),
                ),
              )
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
              onChanged: (val) => ref.read(searchProvider.notifier).state = val,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: "ابحث عن زبون...",
                hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14
                ),
                prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.goldAccent,
                    size: 20
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildTabs(ref, currentTab),
        ],
      ),
    );
  }

  Widget _buildTabs(WidgetRef ref, String currentTab) {
    final tabs = ['الكل', 'الزرقاء', 'ماركا', 'اربد', 'المفرق', 'الرمثا', 'جرش', 'الكرك', 'العقبة'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = currentTab == tab;
          return Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: InkWell(
              onTap: () => ref.read(selectedTabProvider.notifier).state = tab,
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                      colors: [
                        AppColors.goldAccent,
                        AppColors.goldAccent.withValues(alpha: 0.8)
                      ]
                  )
                      : null,
                  color: isSelected
                      ? null
                      : AppColors.burgundyLight.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isSelected ? AppColors.goldAccent : AppColors.border.withValues(alpha: 0.2)),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? AppColors.burgundyDark : AppColors.textSoftWhite,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, Customer customer) {
    final hasDebt = customer.currentBalance > 0;
    final debtColor = hasDebt ? const Color(0xFFFF5252) : const Color(0xFF4CAF50);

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
              CustomerStatement(customerId: customer.id),
              transition: AppTransition.slideFromRight
          ),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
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
                            customer.name,
                            style: const TextStyle(
                              color: AppColors.goldAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Almarai',
                            ),
                          ),
                          Text(
                            customer.phoneNumber,
                            style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                                fontFamily: 'monospace'
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.textMuted,
                        size: 14
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border, thickness: 0.5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.textMuted, size: 14),
                        const SizedBox(width: 4),
                        Text(customer.address, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: debtColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${customer.currentBalance.toStringAsFixed(2)} د.أ",
                        style: TextStyle(
                            color: debtColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            fontFamily: 'monospace'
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