import 'package:keystone_frontend/features/purchase/presentation/purchases_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/purchase_models.dart';

class CreatePurchaseDialog extends ConsumerWidget {
  const CreatePurchaseDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(purchaseItemsProvider);
    return Dialog(
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.burgundyDark,
                  AppColors.burgundyMid,
                  AppColors.burgundyDark,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldAccent.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              _buildHeader(context),

              const SizedBox(height: 24),

              // Gradient Divider
              _buildGradientDivider(),

              const SizedBox(height: 24),

              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [

                      // Items Section
                      _buildItems(ref, context, items),

                      const SizedBox(height: 20),

                      // Gradient Divider
                      _buildGradientDivider(),

                      const SizedBox(height: 20),

                      // Save Button
                      _buildSaveButton(ref, context, items)

                    ],
                  ),
                ),
              ),
            ],
          ),
        )
    );
  }

  // HEADER
  Widget _buildHeader(BuildContext context) {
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

        // Title Container
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldAccent.withValues(alpha: 0.15),
                  AppColors.burgundyDark.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldAccent.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.goldAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add_shopping_cart,
                    color: AppColors.goldAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'إنشاء فاتورة شراء جديدة',
                  style: TextStyle(
                    fontFamily: 'Ruqaa',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // GRADIENT DIVIDER
  Widget _buildGradientDivider() {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.goldAccent.withValues(alpha: 0.4),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildItems(WidgetRef ref, BuildContext context, List<PurchaseItemInput> items){
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.goldAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "الأصناف المشتراة",
                    style: TextStyle(
                      color: AppColors.goldAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Ruqaa',
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF00C853),
                      const Color(0xFF00C853).withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color:
                      const Color(0xFF00C853).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () =>
                        ref.read(purchaseItemsProvider.notifier).addItem(),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.add_circle_outline,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            "إضافة صنف",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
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

          const SizedBox(height: 16),

          if(items.isEmpty)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.burgundyDark.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.2),
            ),
          ),
          child: Center(
            child: Text(
              'لا توجد أصناف - اضغط "إضافة صنف" للبدء',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
                fontFamily: 'Almarai',
              ),
            ),
          ),
        )
        else
          Column(
            children: items.map((item)=> _buildProductRow(ref, item)).toList(),
          ),
        ],
      ),
    );
  }

  // PRODUCT ROW
  Widget _buildProductRow(WidgetRef ref, PurchaseItemInput item){
    return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.burgundyDark.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.2),
          ),
        ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 4,
            child: AppTextField(
              controller: item.nameController,
              hintText: "نوع الكرت / المنتج",
              label: "الصنف",
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: AppTextField(
              controller: item.qtyController,
              hintText: "0",
              label: "العدد",
              isNumber: true,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => ref
                .read(purchaseItemsProvider.notifier)
                .removeItem(item.productId),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: 22,
            ),
            tooltip: 'حذف',
          ),
        ],
      ),
    );
  }

  // SAVE BUTTON
  Widget _buildSaveButton(WidgetRef ref, BuildContext context, List<PurchaseItemInput> items){
    return Container(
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
          onTap: (){

            final bool hasInvalidItem = items.any((item) =>
            item.nameController.text.trim().isEmpty ||
                item.qtyController.text.trim().isEmpty
            );

            if (hasInvalidItem) {
              AppToast.info(context, "المعلومات شكلها ناقصة يا كبير، تأكد من الصنف والعدد");
              return;
            }

            createPurchase(ref, items);
            if (context.mounted) {
              Navigator.pop(context);
              AppToast.success(context, "تمت عملية البيع بنجاح ");
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.burgundyDark,
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  "حفظ الفاتورة",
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
    );
  }
}
