import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:keystone_frontend/features/product/presentation/sales_item_dialog.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';

class ProductEditDialog extends ConsumerStatefulWidget {
  final Product product;
  const ProductEditDialog({super.key, required this.product});

  @override
  ConsumerState<ProductEditDialog> createState() => _ProductEditDialogState();
}

class _ProductEditDialogState extends ConsumerState<ProductEditDialog> {
  late TextEditingController qty;
  late TextEditingController price;
  late TextEditingController purchasePrice;

  @override
  void initState() {
    super.initState();
    qty = TextEditingController(text: widget.product.quantity.toString());
    price = TextEditingController(text: widget.product.price.toString());
    purchasePrice = TextEditingController(text: widget.product.purchasePrice.toString());
  }

  @override
  void dispose() {
    qty.dispose();
    price.dispose();
    purchasePrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 650,
        height: 750,
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            // Header
            _buildHeader(context, widget.product.name, widget.product.id),

            const SizedBox(height: 24),

            // Gradient Divider
            _buildGradientDivider(),

            const SizedBox(height: 24),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Info Card
                    _buildProductInfoCard(),

                    const SizedBox(height: 24),

                    // Input Fields Section
                    _buildInputFieldsSection(),

                    const SizedBox(height: 24),

                    // Profit Margin Info
                    _buildProfitMarginCard(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Gradient Divider
            _buildGradientDivider(),

            const SizedBox(height: 20),

            // Save Button
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader(BuildContext context, String name, int id) {
    return Row(
      children: [
        // Close Button
        Container(
          decoration: BoxDecoration(
            color: AppColors.burgundyDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.3),
            ),
          ),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSoftWhite),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'إغلاق',
          ),
        ),

        const SizedBox(width: 16),

        // Title with Icon
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.1),
                  AppColors.burgundyDark.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.goldAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تعديل المنتج',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldAccent,
                        ),
                      ),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          fontFamily: 'Almarai',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Sales History Button
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
            ),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.inventory,
              color: Color(0xFF4CAF50),
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => SalesItemDialog(productId: id),
              );
            },
            tooltip: 'سجل المبيعات',
          ),
        ),
      ],
    );
  }

  // Gradient Divider
  Widget _buildGradientDivider() {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.goldAccent.withValues(alpha: 0.3),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  // Product Info Card
  Widget _buildProductInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.goldAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: AppColors.goldAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'معلومات المنتج الحالية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.inventory_2,
            'الكمية الحالية',
            '${widget.product.quantity} قطعة',
            AppColors.textSoftWhite,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.attach_money,
            'سعر البيع الحالي',
            'د.أ ${widget.product.price.toStringAsFixed(2)}',
            const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.trending_down,
            'سعر الشراء الحالي',
            'د.أ ${widget.product.purchasePrice.toStringAsFixed(2)}',
            AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color valueColor,) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontFamily: 'Almarai',
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  // Input Fields Section
  Widget _buildInputFieldsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'التعديلات الجديدة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.goldAccent,
            fontFamily: 'Almarai',
          ),
        ),
        const SizedBox(height: 16),
        // Quantity Field Card
        _buildInputFieldCard(
          Icons.inventory_2,
          AppColors.goldAccent,
          AppTextField(
            controller: qty,
            hintText: "أدخل الكمية الجديدة",
            label: "الكمية",
            prefixIcon: Icons.format_list_numbered,
            isNumber: true,
          ),
        ),
        const SizedBox(height: 16),
        // Price Field Card
        _buildInputFieldCard(
          Icons.attach_money,
          const Color(0xFF4CAF50),
          AppTextField(
            controller: price,
            hintText: "أدخل سعر البيع",
            label: "سعر البيع",
            prefixIcon: Icons.sell,
            isNumber: true,
          ),
        ),
        const SizedBox(height: 16),
        // Purchase Price Field Card
        _buildInputFieldCard(
          Icons.trending_down,
          const Color(0xFFFF9800),
          AppTextField(
            controller: purchasePrice,
            hintText: "أدخل سعر الشراء",
            label: "سعر الشراء",
            prefixIcon: Icons.shopping_cart,
            isNumber: true,
          ),
        ),
      ],
    );
  }

  Widget _buildInputFieldCard(IconData icon, Color iconColor,Widget child,) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: iconColor.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: child),
        ],
      ),
    );
  }

  // Profit Margin Card
  Widget _buildProfitMarginCard() {
    final priceValue = double.tryParse(price.text) ?? widget.product.price;
    final purchasePriceValue = double.tryParse(purchasePrice.text) ??
        widget.product.purchasePrice;

    final profit = priceValue - purchasePriceValue;
    final profitMargin = purchasePriceValue > 0
        ? ((profit / purchasePriceValue) * 100)
        : 0.0;

    final isProfitable = profit > 0;
    final marginColor = isProfitable
        ? const Color(0xFF4CAF50)
        : Colors.red;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: marginColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: marginColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isProfitable ? Icons.trending_up : Icons.trending_down,
                color: marginColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'هامش الربح المتوقع',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildProfitMetric(
                'الربح',
                'د.أ ${profit.toStringAsFixed(2)}',
                marginColor,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.border.withValues(alpha: 0.3),
              ),
              _buildProfitMetric(
                'النسبة',
                '${profitMargin.toStringAsFixed(1)}%',
                marginColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfitMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            fontFamily: 'Almarai',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  // Save Button
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: HoverButton(
        icon: Icons.save,
        label: "حفظ التعديلات",
        onPressed: () async {
          final updatedProduct = Product(
            widget.product.id,
            widget.product.name,
            double.tryParse(price.text) ?? widget.product.price,
            double.tryParse(purchasePrice.text) ??
                widget.product.purchasePrice,
            int.tryParse(qty.text) ?? widget.product.quantity,
          );

          String message = """
            هل أنت متأكد من حفظ التعديلات التالية؟
            
            📦 المنتج: ${updatedProduct.name}
            -------------------------------------
            🔢 الكمية: ${updatedProduct.quantity} قطعة
            💰 سعر البيع: ${updatedProduct.price.toStringAsFixed(2)} د.أ
            📉 سعر الشراء: ${updatedProduct.purchasePrice.toStringAsFixed(2)} د.أ
            """;

          final bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "تأكيد تعديل المنتج",
            message: message,
            confirmLabel: "نعم، احفظ",
            cancelLabel: "إلغاء",
            icon: Icons.warning_amber_rounded,
            iconColor: Colors.orangeAccent,
            confirmBtnColor: AppColors.goldAccent,
            confirmTextColor: AppColors.burgundyDark,
          ) ??
              false;

          if (confirmed) {
            await patchProduct(ref, updatedProduct);
            if (mounted) Navigator.of(context).pop();
            if (mounted) AppToast.success(context, "تم تعديل المعلومات بنجاح ✓");
          }
        },
      ),
    );
  }
}