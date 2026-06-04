import 'package:keystone_frontend/features/sales/presentation/sales_provider.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_switch_tile.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../domain/sales_models.dart';

class CreateSaleDialog extends ConsumerStatefulWidget {
  const CreateSaleDialog({super.key});

  @override
  ConsumerState<CreateSaleDialog> createState() => _CreateSaleDialogState();
}


class _CreateSaleDialogState extends ConsumerState<CreateSaleDialog> {
  late TextEditingController groomName;
  late TextEditingController discount;
  late TextEditingController customerPhone;
  late TextEditingController deliveryTarget;
  late TextEditingController deposit;
  late TextEditingController customerName;

  @override
  void initState() {
    super.initState();
    groomName = TextEditingController();
    discount = TextEditingController();
    customerPhone = TextEditingController();
    deliveryTarget = TextEditingController();
    deposit = TextEditingController();
    customerName = TextEditingController();
  }

  @override
  void dispose() {
    groomName.dispose();
    discount.dispose();
    customerPhone.dispose();
    deliveryTarget.dispose();
    deposit.dispose();
    customerName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final withPrinting = ref.watch(isWithPrinting);
    final designReady = ref.watch(isDesignReady);
    final items = ref.watch(saleItemsListProvider);
    final gomla = ref.watch(isGomla);
    final facebook = ref.watch(isFacebook);
    final delivery = ref.watch(isDelivery);
    final manualPrice = ref.watch(isManualPrice);

    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 650,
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
          children: [
            // Header
            _buildHeader(context),

            const SizedBox(height: 24),

            // Gradient Divider
            _buildGradientDivider(),

            const SizedBox(height: 24),

            // Content
            Expanded(
              child: ListView(
                children: [
                  // Invoice Type Section
                  _buildSection(
                    title: "نوع الفاتورة",
                    icon: Icons.receipt_long,
                    child: Column(
                      children: [
                        _buildSwitchTileWrapper(
                          AppSwitchTile(
                            label: "هل الفاتورة لزبون جملة ؟",
                            icon: Icons.business,
                            value: gomla,
                            onChanged: (newValue) {
                              ref.read(isGomla.notifier).state = newValue;
                              if (!newValue) {
                                ref.read(isWithPrinting.notifier).state = false;
                                ref.read(isDesignReady.notifier).state = false;
                              }
                            },
                          ),
                        ),
                        if(!gomla)...[
                          const SizedBox(height: 10),

                          _buildSwitchTileWrapper(
                            AppSwitchTile(
                              label: "هل الفاتورة فيس بوك ؟",
                              icon: Icons.facebook,
                              value: facebook,
                              onChanged: (newValue) {
                                ref.read(isFacebook.notifier).state = newValue;
                              },
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Customer Info Section
                  _buildSection(
                    title: "معلومات الزبون",
                    icon: Icons.person_outline,
                    child: gomla
                        ? _buildGomlaInvoice(customerName)
                        : _buildNotGomlaInvoice(customerPhone, groomName),
                  ),

                  const SizedBox(height: 20),

                  // Delivery Section
                  _buildSection(
                    title: "التوصيل",
                    icon: Icons.local_shipping_outlined,
                    child: Column(
                      children: [
                        _buildSwitchTileWrapper(
                          AppSwitchTile(
                            label: "هل مع توصيل ؟",
                            icon: Icons.delivery_dining,
                            value: delivery,
                            onChanged: (newValue) {
                              ref.read(isDelivery.notifier).state = newValue;
                            },
                          ),
                        ),
                        if (delivery && !gomla)
                          _buildDeliveryTarget(deliveryTarget),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Financial Section
                  _buildSection(
                    title: "المعلومات المالية",
                    icon: Icons.attach_money,
                    child: _buildDiscountAndDeposit(discount, deposit),
                  ),

                  const SizedBox(height: 20),

                  // Items Section
                  _buildItemsSection(
                    ref,
                    gomla,
                    manualPrice,
                    withPrinting,
                    designReady,
                    items,
                  ),

                  const SizedBox(height: 20),

                  // Gradient Divider
                  _buildGradientDivider(),

                  const SizedBox(height: 20),

                  // Save Button
                  _buildSaveButton(
                    ref,
                    context,
                    discount,
                    customerPhone,
                    deliveryTarget,
                    customerName,
                    gomla,
                    facebook,
                    delivery,
                    deposit,
                    items,
                    groomName,
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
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
                  'إنشاء فاتورة جديدة',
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

  // SECTION WRAPPER
  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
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
          // Section Title
          Row(
            children: [
              Icon(icon, color: AppColors.goldAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSoftWhite,
                  fontFamily: 'Almarai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // SWITCH TILE WRAPPER
  Widget _buildSwitchTileWrapper(Widget switchTile) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.2),
        ),
      ),
      child: switchTile,
    );
  }

  // GOMLA INVOICE
  Widget _buildGomlaInvoice(TextEditingController customerName) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        );
      },
      child: Container(
        key: const ValueKey(1),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.burgundyDark.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.2),
          ),
        ),
        child: AppTextField(
          controller: customerName,
          label: "اسم المطبعة",
          hintText: "أدخل اسم المطبعة",
          prefixIcon: Icons.business,
        ),
      ),
    );
  }

  // NOT GOMLA INVOICE
  Widget _buildNotGomlaInvoice(TextEditingController customerPhone, TextEditingController groomName) {
    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SizeTransition(sizeFactor: animation, child: child),
            );
          },
          child: Container(
            key: const ValueKey(1),
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.2),
              ),
            ),
            child: AppTextField(
              controller: customerPhone,
              label: "رقم الهاتف",
              hintText: "أدخل رقم الهاتف",
              prefixIcon: Icons.phone,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SizeTransition(sizeFactor: animation, child: child),
            );
          },
          child: Container(
            key: const ValueKey(2),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.2),
              ),
            ),
            child: AppTextField(
              controller: groomName,
              label: "اسم العريس",
              hintText: "أدخل اسم العريس",
              prefixIcon: Icons.person,
            ),
          ),
        ),
      ],
    );
  }

  // DELIVERY TARGET
  Widget _buildDeliveryTarget(TextEditingController deliveryTarget) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        );
      },
      child: Container(
        key: const ValueKey(2),
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.burgundyDark.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.2),
          ),
        ),
        child: AppTextField(
          controller: deliveryTarget,
          label: "وجهة التوصيل",
          hintText: "أدخل وجهة التوصيل",
          isNumber: false,
          prefixIcon: Icons.location_on,
        ),
      ),
    );
  }

  // DISCOUNT AND DEPOSIT
  Widget _buildDiscountAndDeposit(TextEditingController discount, TextEditingController deposit) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.2),
              ),
            ),
            child: AppTextField(
              controller: deposit,
              label: "العربون",
              hintText: "أدخل قيمة العربون (اختياري)",
              isNumber: true,
              prefixIcon: Icons.account_balance_wallet,
            ),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.burgundyDark.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.2),
              ),
            ),
            child: AppTextField(
              controller: discount,
              label: "الخصم",
              hintText: "أدخل قيمة الخصم (اختياري)",
              isNumber: true,
              prefixIcon: Icons.discount,
            ),
          ),
        ),

      ],
    );
  }

  // ITEMS SECTION
  Widget _buildItemsSection(WidgetRef ref, bool gomla, bool manualPrice, bool withPrinting, bool designReady, List<SaleItemInput> items) {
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
                    "الأصناف المطلوبة",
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
                        ref.read(saleItemsListProvider.notifier).addItem(),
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

          // Manual Price
          _buildSwitchTileWrapper(
            AppSwitchTile(
              label: "مصاحف ؟",
              icon: Icons.book,
              value: manualPrice,
              onChanged: (newValue) {
                ref.read(isManualPrice.notifier).state = newValue;
              },
            ),
          ),

          const SizedBox(height: 7),

          // Gomla Options
          if (gomla) ...[
            Row(
              children: [
                Expanded(
                    child: _buildSwitchTileWrapper(
                      AppSwitchTile(
                        label: "مع طباعة ؟",
                        icon: Icons.print,
                        value: withPrinting,
                        onChanged: (newValue) {
                          ref.read(isWithPrinting.notifier).state = newValue;
                        },
                      ),
                    ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSwitchTileWrapper(
                    AppSwitchTile(
                      label: "مع تصميم ؟",
                      icon: Icons.brush,
                      value: designReady,
                      onChanged: (newValue) {
                        ref.read(isDesignReady.notifier).state = newValue;
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Items List
          if (items.isEmpty)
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
              children: withPrinting
                  ? items
                  .map((item) => _buildProductRowWithPrinting(ref, item, manualPrice))
                  .toList()
                  : items
                  .map((item) =>
                  _buildProductRowWithoutPrinting(ref, item, manualPrice))
                  .toList(),
            ),
        ],
      ),
    );
  }

  // PRODUCT ROW WITHOUT PRINTING
  Widget _buildProductRowWithoutPrinting(WidgetRef ref, SaleItemInput item, bool manualPrice) {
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
          if(manualPrice)...[
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppTextField(
                controller: item.manualPriceController,
                hintText: "10",
                label: " السعر لكل 100",
                isNumber: true,
              ),
            ),
          ],
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => ref
                .read(saleItemsListProvider.notifier)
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

  // PRODUCT ROW WITH PRINTING
  Widget _buildProductRowWithPrinting(WidgetRef ref, SaleItemInput item, bool manualPrice) {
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
            flex: 3,
            child: AppTextField(
              controller: item.nameController,
              hintText: "نوع الكرت / المنتج",
              label: "الصنف",
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: AppTextField(
              controller: item.groomNameController,
              hintText: "ادخل اسم العريس",
              label: "اسم العريس",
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
          if(manualPrice)...[
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppTextField(
                controller: item.manualPriceController,
                hintText: "10",
                label: " السعر لكل 100",
                isNumber: true,
              ),
            ),
          ],
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => ref
                .read(saleItemsListProvider.notifier)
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
  Widget _buildSaveButton(
      WidgetRef ref,
      BuildContext context,
      TextEditingController discount,
      TextEditingController customerPhone,
      TextEditingController deliveryTarget,
      TextEditingController customerName,
      bool gomla,
      bool facebook,
      bool delivery,
      TextEditingController deposit,
      List<SaleItemInput> items,
      TextEditingController groom,
      ) {
    return SizedBox(
      width: double.infinity,
      child: Container(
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
            onTap: () async {
              if (gomla && customerName.text.isEmpty) {
                AppToast.info(context, "اسم المطبعة يحج");
                return;
              }

              if (!gomla &&
                  (customerPhone.text.isEmpty || groom.text.isEmpty)) {
                AppToast.info(context, "اتاكد رقم التلفون واسم العريس يا كابتن ");
                return;
              }

              if (!gomla && delivery && deliveryTarget.text.isEmpty) {
                AppToast.info(context, "مكان التوصيل");
                return;
              }

              final bool hasInvalidItem = items.any((item) =>
              item.nameController.text.trim().isEmpty ||
                  item.qtyController.text.trim().isEmpty
              );

              if (hasInvalidItem) {
                AppToast.info(context, "المعلومات شكلها ناقصة يا كبير، تأكد من الصنف والعدد");
                return;
              }


              try {
                await processSale(
                  ref,
                  discount,
                  customerPhone,
                  deliveryTarget,
                  customerName,
                  gomla,
                  !gomla && facebook,
                  delivery,
                  deposit,
                  items,
                  groom,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  AppToast.success(context, "تمت عملية البيع بنجاح ");
                }
              } catch (e) {
                if (context.mounted) {
                  AppToast.error(context, e.toString());
                }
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
      ),
    );
  }
}