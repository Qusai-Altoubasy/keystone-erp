import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:keystone_frontend/features/product/presentation/sales_item_screen.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/run_action/run_action.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/utils/app_navigator.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';

class ProductEditScreen extends ConsumerStatefulWidget {
  final Product product;
  const ProductEditScreen({super.key, required this.product});

  @override
  ConsumerState<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends ConsumerState<ProductEditScreen> {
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
    return Scaffold(
      backgroundColor: AppColors.burgundyDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.goldAccent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.product.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.goldAccent),
            onPressed: () => AppNavigator.push(
                context,
                SalesItemScreen(productId: widget.product.id),
                transition: AppTransition.slideFromRight
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.burgundyDark,
              AppColors.burgundyMid.withValues(alpha: 0.8),
              AppColors.burgundyDark,
            ],
          ),
        ),
        child: Column(
          children: [
            AppGradientDivider(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.burgundyMid,
                      child: Icon(Icons.edit_note_rounded, size: 45, color: AppColors.goldAccent),
                    ),

                    SizedBox(height: 20,),
                    _buildCurrentInfoCard(),

                    const SizedBox(height: 24),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.goldAccent, thickness: 0.1)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text("إدخال التعديلات الجديدة", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ),
                        Expanded(child: Divider(color: AppColors.goldAccent, thickness: 0.1)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // 2. حقول التعديل
                    _buildSectionCard(
                      title: 'تحديث المخزون',
                      icon: Icons.inventory_2_outlined,
                      children: [
                        AppTextField(
                          controller: qty,
                          hintText: "الكمية الجديدة",
                          label: "الكمية المتوفرة",
                          prefixIcon: Icons.format_list_numbered_rtl,
                          isNumber: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildSectionCard(
                      title: 'تعديل الأسعار',
                      icon: Icons.payments_outlined,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: price,
                                label: "سعر البيع",
                                isNumber: true,
                                prefixIcon: Icons.sell_outlined,
                                hintText: '0.00',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                controller: purchasePrice,
                                label: "سعر التكلفة",
                                isNumber: true,
                                prefixIcon: Icons.shopping_cart_checkout,
                                hintText: '0.00',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            _buildBottomAction(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.goldAccent, size: 18),
              SizedBox(width: 8),
              Text(
                "بيانات المنتج المسجلة حالياً",
                style: TextStyle(color: AppColors.goldAccent, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSimpleInfoItem("الكمية", "${widget.product.quantity}"),
              _buildSimpleInfoItem("سعر البيع", "${widget.product.price} د.أ"),
              _buildSimpleInfoItem("التكلفة", "${widget.product.purchasePrice} د.أ"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
            label,
            style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11
            )
        ),
        SizedBox(height: 8,),
        Text(
            value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace'
            )
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.goldAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textSoftWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: Divider(color: AppColors.goldAccent, thickness: 0.1),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 10 : MediaQuery.of(context).padding.bottom + 20,
        top: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, -10)
          ),
        ],
      ),
      child: _buildSaveButton(context),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      child: HoverButton(
        icon: Icons.save_rounded,
        label: "حفظ التغييرات الجديدة",
        onPressed: () async {
          final newQty = int.tryParse(qty.text) ?? widget.product.quantity;
          final newPrice = double.tryParse(price.text) ?? widget.product.price;
          final newPPrice = double.tryParse(purchasePrice.text) ?? widget.product.purchasePrice;

          final updatedProduct = Product(
            widget.product.id,
            widget.product.name,
            newPrice,
            newPPrice,
            newQty,
          );

          String comparisonMessage = """
بيانات المنتج: ${updatedProduct.name}

الكمية: ${widget.product.quantity} ← $newQty
سعر البيع: ${widget.product.price} ← $newPrice د.أ
سعر التكلفة: ${widget.product.purchasePrice} ← $newPPrice د.أ

هل أنت متأكد من اعتماد هذه التغييرات؟
""";

          final bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "تأكيد التعديلات",
            message: comparisonMessage,
            confirmLabel: "نعم، حفظ",
            cancelLabel: "تراجع",
            icon: Icons.published_with_changes_rounded,
            iconColor: AppColors.goldAccent,
          ) ?? false;

          if (confirmed && context.mounted) {
            await RunAction.run(
                context,
                action: () async => await ref.read(productActionsProvider).updateProduct(updatedProduct),
                onSuccess: () {
                  Navigator.pop(context);
                  AppToast.success(context, "تم تحديث البيانات بنجاح");
                }
            );
          }
        },
      ),
    );
  }
}