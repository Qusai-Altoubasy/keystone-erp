import 'package:keystone_frontend/features/product/presentation/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';

class AddNewProduct extends ConsumerWidget {
  const AddNewProduct({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = TextEditingController();
    final qty = TextEditingController();
    final price = TextEditingController();
    final purchasePrice = TextEditingController();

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
            _buildHeader(context),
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
                    _buildSectionTitle(Icons.inventory_2_outlined, 'المعلومات الأساسية'),
                    const SizedBox(height: 16),
                    _buildInfoFieldCard(name, qty),
                    const SizedBox(height: 24),
                    _buildSectionTitle(Icons.payments_outlined, 'المخزون والتسعير'),
                    const SizedBox(height: 16),
                    _buildPricingGrid(price, purchasePrice),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            _buildGradientDivider(),
            const SizedBox(height: 20),

            // Save Action
            _buildSaveButton(context, ref, name, qty, price, purchasePrice),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.burgundyDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border.withValues(alpha: .3)),
          ),
          child: IconButton(
              icon: Icon(
                  Icons.close,
                  color: AppColors.textSoftWhite
              ),
              onPressed: (){
                Navigator.pop(context);
              }
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: .15),
                  AppColors.burgundyDark.withValues(alpha: .3)
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldAccent.withValues(alpha: .2)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_business_rounded, color: AppColors.goldAccent, size: 28),
                SizedBox(width: 12),
                Text(
                  'إضافة منتج جديد للمخزون',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldAccent,
                      fontFamily: 'Almarai'
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.goldAccent, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textSoftWhite, fontFamily: 'Almarai')),
      ],
    );
  }

  Widget _buildInfoFieldCard(TextEditingController name, TextEditingController qty) {
    return Column(
        children: [
          _buildInputWrapper(
            AppTextField(
              controller: name,
              hintText: "ادخل اسم المنتج",
              label: "اسم المنتج",
              prefixIcon: Icons.drive_file_rename_outline,
            )
          ),
          const SizedBox(height: 16),
          _buildInputWrapper(
              AppTextField(
                  controller: qty,
                  label: "الكمية",
                  isNumber: true,
                  prefixIcon: Icons.format_list_numbered_rtl,
                  hintText: 'ادخل الكمية'
              )
          )
        ]
    );
  }

  Widget _buildPricingGrid(TextEditingController price, TextEditingController pPrice) {
    return Row(
      children: [
        Expanded(
            child: _buildInputWrapper(
                AppTextField(
                  controller: price,
                  label: "سعر البيع",
                  isNumber: true,
                  prefixIcon: Icons.sell,
                  hintText: 'ادخل سعر البيع',
                )
            )
        ),
        SizedBox(width: 16,),
        Expanded(
            child: _buildInputWrapper(
                AppTextField(
                  controller: pPrice,
                  label: "سعر الشراء (التكلفة)",
                  isNumber: true,
                  prefixIcon: Icons.shopping_bag_outlined,
                  hintText: 'ادخل سعر الشراء',
                )
            )
        ),
      ],
    );
  }

  Widget _buildSaveButton(BuildContext context, WidgetRef ref, TextEditingController name, TextEditingController qty, TextEditingController price, TextEditingController pPrice) {
    return SizedBox(
      width: double.infinity,
      child: HoverButton(
        icon: Icons.check_circle_outline,
        label: "اعتماد وحفظ المنتج الجديد",
        onPressed: () async {
          if (name.text.isEmpty || qty.text.isEmpty || price.text.isEmpty) {
            AppToast.info(context, "يرجى تعبئة كافة الحقول الأساسية");
            return;
          }

          final bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "تأكيد إضافة منتج",
            message: "هل أنت متأكد من إضافة ${name.text} للمخزون؟",
            confirmLabel: "نعم، أضف الآن",
            cancelLabel: "تراجع",
            icon: Icons.add_shopping_cart_rounded,
          ) ?? false;

          if (confirmed) {
            try {
              await addProduct(ref, name, qty, price, pPrice);
              if (context.mounted) {
                AppToast.success(context, "تمت إضافة المنتج بنجاح ✓");
                Navigator.pop(context);
              }
            } catch (e) {
              if (context.mounted) AppToast.error(context, "فشلت العملية، تأكد من البيانات");
            }
          }
        },
      ),
    );
  }

  Widget _buildInputWrapper(Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border.withValues(alpha: .2)),
      ),
      child: child,
    );
  }

  Widget _buildGradientDivider() {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.transparent, AppColors.goldAccent.withValues(alpha: .4), Colors.transparent]),
      ),
    );
  }
}