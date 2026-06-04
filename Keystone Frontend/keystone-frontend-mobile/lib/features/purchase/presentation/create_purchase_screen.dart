import 'package:keystone_frontend/features/purchase/presentation/purchases_provider.dart';
import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_autocomplete_field.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../domain/purchase_models.dart';

class CreatePurchaseScreen extends ConsumerWidget {
  const CreatePurchaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(purchaseItemsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.burgundyDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.goldAccent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'إنشاء فاتورة شراء',
          style: TextStyle(
            fontFamily: 'Ruqaa',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.goldAccent,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: AppGradientDivider(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.burgundyDark,
              AppColors.burgundyMid,
              AppColors.burgundyDark,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            const SizedBox(height: 16),

            _buildTopIllustration(),

            const SizedBox(height: 16),

            _buildItemsSection(ref, items),

          ],
        ),
      ),
      bottomNavigationBar: _buildBottomAction(ref, context, items),
    );
  }

  Widget _buildTopIllustration() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.goldAccent.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.add_business_rounded,
          size: 40,
          color: AppColors.goldAccent,
        ),
      ),
    );
  }

  Widget _buildItemsSection(WidgetRef ref, List<PurchaseItemInput> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "الأصناف المشتراة",
              style: TextStyle(
                color: AppColors.goldAccent,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Ruqaa',
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => ref.read(purchaseItemsProvider.notifier).addItem(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text("إضافة صنف", style: TextStyle(fontFamily: 'Almarai')),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...items.map((item) => _buildProductCard(ref, item, items.indexOf(item) + 1)),
      ],
    );
  }

  Widget _buildProductCard(WidgetRef ref, PurchaseItemInput item, int index) {
    return Container(
      key: ObjectKey(item),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.burgundyMid.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.goldAccent.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.goldAccent.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.goldAccent,
                      child: Text(
                        "$index",
                        style: const TextStyle(
                          color: AppColors.burgundyDark,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "بيانات الصنف",
                      style: TextStyle(
                        color: AppColors.goldAccent,
                        fontFamily: 'Almarai',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => ref
                      .read(purchaseItemsProvider.notifier)
                      .removeItem(item),
                  icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.redAccent,
                      size: 22
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: AppAutocompleteField(
                    controller: item.nameController,
                    label: "اسم الصنف",
                    hintText: "أختر الأسم",
                    prefixIcon: Icons.list_rounded,
                    items: ref.watch(appConfigProvider).asData!.value.products,
                    onIdSelected: (int selectedId) {
                      item.productId = selectedId;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: item.qtyController,
                    label: "الكمية",
                    hintText: "100",
                    isNumber: true,
                    prefixIcon: Icons.format_list_numbered_rtl,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(WidgetRef ref, BuildContext context, List<PurchaseItemInput> items) {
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
      child: _buildSaveButton(ref, context, items),
    );
  }


  Widget _buildSaveButton(WidgetRef ref, BuildContext context, List<PurchaseItemInput> items) {
    return SizedBox(
      child: HoverButton(
        onPressed: () async {
          if (items.isEmpty) {
            AppToast.info(context, "أضف صنفاً واحداً على الأقل");
            return;
          }
      
          final bool hasInvalidItem = items.any((item) =>
          item.productId == null ||
              item.qtyController.text.trim().isEmpty);
      
          if (hasInvalidItem) {
            AppToast.info(context, "يرجى إكمال بيانات الصنف والعدد");
            return;
          }
          await RunAction.run(
              context,
              action: () async => await ref.read(purchaseActionsProvider).createPurchase(items),
              onSuccess: (){
                Navigator.pop(context);
                AppToast.success(context, "تم حفظ فاتورة الشراء بنجاح");
              }
          );
        },
        icon: Icons.check_circle_outline,
        label: "تأكيد وحفظ الفاتورة",
      ),
    );
  }
}