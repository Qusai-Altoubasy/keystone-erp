import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';

class AddNewProduct extends ConsumerStatefulWidget {
  const AddNewProduct({super.key});

  @override
  ConsumerState<AddNewProduct> createState() => _AddNewProductState();
}

class _AddNewProductState extends ConsumerState<AddNewProduct> {
  late TextEditingController name;
  late TextEditingController qty;
  late TextEditingController price;
  late TextEditingController purchasePrice;

  @override
  void initState() {
    super.initState();
    name = TextEditingController();
    qty = TextEditingController();
    price = TextEditingController();
    purchasePrice = TextEditingController();
  }

  @override
  void dispose() {
    name.dispose();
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
          icon: const Icon(Icons.close, color: AppColors.goldAccent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'إضافة منتج للمخزون',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.goldAccent,
            fontFamily: 'Ruqaa',
          ),
        ),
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
                      child: Icon(Icons.inventory_2_rounded, size: 40, color: AppColors.goldAccent),
                    ),
                    const SizedBox(height: 32),

                    _buildSectionCard(
                      title: 'المعلومات الأساسية',
                      icon: Icons.edit_note_rounded,
                      children: [
                        AppTextField(
                          controller: name,
                          hintText: "ادخل اسم المنتج",
                          label: "اسم المنتج",
                          prefixIcon: Icons.drive_file_rename_outline,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: qty,
                          hintText: "الكمية المتوفرة حالياً",
                          label: "الكمية",
                          prefixIcon: Icons.format_list_numbered_rtl,
                          isNumber: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildSectionCard(
                      title: 'المخزون والتسعير',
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
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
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
        bottom: MediaQuery.of(context).padding.bottom + 20,
        top: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: _buildSaveButton(context),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      child: HoverButton(
        icon: Icons.check_circle_outline,
        label: "حفظ",
        onPressed: () async {
          if (name.text.isEmpty || qty.text.isEmpty || price.text.isEmpty) {
            AppToast.info(context, "يرجى تعبئة كافة الحقول الأساسية");
            return;
          }

          final bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "تأكيد إضافة منتج",
            message: "هل تريد إضافة المنتج للمخزون؟\n\n📦 ${name.text}",
            confirmLabel: "نعم، أضف الآن",
            cancelLabel: "تراجع",
            icon: Icons.add_shopping_cart_rounded,
          ) ?? false;

          if (confirmed && context.mounted) {
            await RunAction.run(
                context,
                action: () async => await ref.read(productActionsProvider).addProduct(
                    name.text, qty.text, price.text, purchasePrice.text),
                onSuccess: () {
                  AppToast.success(context, "تمت إضافة المنتج بنجاح ✓");
                  Navigator.pop(context);
                }
            );
          }
        },
      ),
    );
  }
}