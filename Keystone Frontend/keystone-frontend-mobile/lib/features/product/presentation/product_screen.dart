import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:keystone_frontend/features/product/presentation/add_new_product.dart';
import 'package:keystone_frontend/features/product/presentation/product_edit_screen.dart';
import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:keystone_frontend/pdf_serviece/warehouse_report.dart';
import 'package:keystone_frontend/shared/utils/app_navigator.dart';
import 'package:keystone_frontend/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_error_view.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(filteredProductsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => AppNavigator.push(
            context,
            const AddNewProduct(),
            transition: AppTransition.scaleFade
        ),
        backgroundColor: const Color(0xFF00C853),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text(
          "منتج جديد",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Almarai',
          ),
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
          child: productsAsync.when(
              error: (err, stack) => AppErrorView(error: err),
              loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.goldAccent),
            ),
            data: (products) => RefreshIndicator(
              onRefresh: () async{
                await HapticFeedback.vibrate();
                return await ref.refresh(productsListProvider.future);
              },
              color: AppColors.goldAccent,
              backgroundColor: AppColors.burgundyDark,

              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeaderSection(context, ref, products.length, products),
                  ),
                  if (products.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyState(icon: Icons.inventory_2_outlined,
                          title: 'المستودع فارغ'),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildProductCard(context, products[index]),
                          childCount: products.length
                        )
                      ),
                    ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 80),
                  ),

                ],
              ),
            )
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, WidgetRef ref, int productsCount, List<Product> products) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(12),
      decoration: _premiumBoxDecoration(),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "المستودع",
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
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.5)),
                ),
                child: Center(
                  child: Text(
                    '$productsCount منتج',
                    style: const TextStyle(
                      color: AppColors.goldAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.burgundyDark.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
                  ),
                  child: TextField(
                    onChanged: (val) => ref.read(searchProvider.notifier).state = val,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "ابحث عن منتج...",
                      hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: AppColors.goldAccent, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: MediaQuery.of(context).size.width * 0.01),
              Expanded(
                flex: 1,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.5)),
                  ),
                  child: IconButton(
                      onPressed: () async {
                        await WarehouseReport.printReport(products);
                      },
                      icon: Icon(Icons.print, size: 20, color: AppColors.goldAccent)
                  ),
                ),
              ),

            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final isLowStock = product.quantity < 1000;
    final stockColor = isLowStock
        ? const Color(0xFFFF5252)
        : product.quantity < 2000
        ? const Color(0xFFFF9800)
        : const Color(0xFF4CAF50);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.burgundyLight.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => AppNavigator.push(
            context,
            ProductEditScreen(product: product),
            transition: AppTransition.slideFromRight
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.burgundyDark.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.inventory_2, color: AppColors.goldAccent, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            color: AppColors.textSoftWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Ruqaa',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: stockColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'الكمية: ${product.quantity} قطعة',
                            style: TextStyle(
                              color: stockColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Almarai',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'د.أ ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.goldAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const Text(
                        'سعر البيع',
                        style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontFamily: 'Almarai'
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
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