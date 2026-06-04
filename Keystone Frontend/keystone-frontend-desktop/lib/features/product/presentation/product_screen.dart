import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:keystone_frontend/features/product/presentation/add_new_product.dart';
import 'package:keystone_frontend/features/product/presentation/product_edit_dialog.dart';
import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(filteredProductsProvider);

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
              // Header & Action Bar Combined
              _buildHeaderSection(context, ref),

              const SizedBox(height: 30),

              // Products Grid
              Expanded(
                child: productsAsync.when(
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
                  data: (products) => products.isEmpty
                      ? _buildEmptyState(context)
                      : _buildProductsGrid(context, products),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header Section (Combined Header + Action Bar)
  Widget _buildHeaderSection(BuildContext context, WidgetRef ref) {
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
                      Icons.inventory_2,
                      color: AppColors.burgundyDark,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "المستودع",
                        style: TextStyle(
                          fontFamily: 'Ruqaa',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSoftWhite,
                        ),
                      ),
                      SizedBox(height: 15,),
                      Text(
                        "مراقبة المنتجات وإدارة المخزون",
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

              // Products Count Badge
              ref.watch(filteredProductsProvider).when(
                data: (products) => Container(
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
                        Icons.apps,
                        color: AppColors.goldAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${products.length} منتج',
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
                      hintText: "ابحث عن منتج...",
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

              // Add Product Button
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
                        builder: (context) => AddNewProduct(),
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
                            Icons.add_circle_outline,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "منتج جديد",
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
        ],
      ),
    );
  }

  // Products Grid
  Widget _buildProductsGrid(BuildContext context, List<Product> products) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisExtent: 280,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(context, product, index);
      },
    );
  }

  // Product Card
  Widget _buildProductCard(BuildContext context, Product product, int index) {
    // Stock status
    final isLowStock = product.quantity < 1000;
    final stockColor = isLowStock
        ? const Color(0xFFFF5252)
        : product.quantity < 2000
        ? const Color(0xFFFF9800)
        : const Color(0xFF4CAF50);

    // Profit calculation
    final profit = product.price - product.purchasePrice;
    final profitMargin = product.purchasePrice > 0
        ? ((profit / product.purchasePrice) * 100)
        : 0.0;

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
              builder: (context) => ProductEditDialog(product: product),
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
                // Header Row (Name + Icon)
                Row(
                  children: [
                    // Product Name
                    Expanded(
                      child: Text(
                        product.name,
                        style: TextStyle(
                          color: AppColors.textSoftWhite,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Ruqaa',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Product Icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: stockColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textMuted,
                        ),
                      ),
                      child: Icon(
                        Icons.inventory_2,
                        color: AppColors.textMuted,
                        size: 26,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Stock Quantity Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: stockColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: stockColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory,
                        color: stockColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'الكمية: ',
                        style: TextStyle(
                          color: stockColor,
                          fontSize: 13,
                          fontFamily: 'Almarai',
                        ),
                      ),
                      Text(
                        '${product.quantity}',
                        style: TextStyle(
                          color: stockColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        ' قطعة',
                        style: TextStyle(
                          color: stockColor.withValues(alpha: 0.8),
                          fontSize: 13,
                          fontFamily: 'Almarai',
                        ),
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
                // Price Details
                _buildPriceRow(
                  Icons.sell,
                  'سعر البيع',
                  'د.أ ${product.price.toStringAsFixed(2)}',
                  AppColors.textSoftWhite,
                ),
                const SizedBox(height: 10),
                _buildPriceRow(
                  Icons.shopping_cart,
                  'سعر الشراء',
                  'د.أ ${product.purchasePrice.toStringAsFixed(2)}',
                  AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                // Profit Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: profit > 0
                        ? const Color(0xFF4CAF50).withValues(alpha: 0.15)
                        : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: profit > 0
                          ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                          : Colors.red.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            profit > 0
                                ? Icons.trending_up
                                : Icons.trending_down,
                            color:
                            profit > 0 ? const Color(0xFF4CAF50) : Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'الربح',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontFamily: 'Almarai',
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${profitMargin.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color:
                          profit > 0 ? const Color(0xFF4CAF50) : Colors.red,
                          fontSize: 14,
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

  Widget _buildPriceRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color.withValues(alpha: 0.7), size: 18),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontFamily: 'Almarai',
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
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
                Icons.inventory_2_outlined,
                color: AppColors.goldAccent.withValues(alpha: 0.5),
                size: 70,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'لا توجد منتجات',
            style: TextStyle(
              fontFamily: 'Ruqaa',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.goldAccent,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'قم بإضافة منتجات جديدة لعرضها هنا',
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
                    builder: (context) => AddNewProduct(),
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
                        Icons.add_circle,
                        color: AppColors.burgundyDark,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "أضف منتجك الأول",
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
}