import 'package:keystone_frontend/features/sales/presentation/sales_provider.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../shared/run_action/run_action.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_autocomplete_field.dart';
import '../../../shared/widgets/app_switch_tile.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../domain/sales_models.dart';

class CreateSaleScreen extends ConsumerStatefulWidget {
  const CreateSaleScreen({super.key});

  @override
  ConsumerState<CreateSaleScreen> createState() => _CreateSaleScreenState();
}

class _CreateSaleScreenState extends ConsumerState<CreateSaleScreen> {
  late TextEditingController groomName;
  late TextEditingController discount;
  late TextEditingController customerPhone;
  late TextEditingController deliveryTarget;
  late TextEditingController deposit;
  late TextEditingController customerName;
  late TextEditingController customerId;

  @override
  void initState() {
    super.initState();
    groomName = TextEditingController();
    discount = TextEditingController();
    customerPhone = TextEditingController();
    deliveryTarget = TextEditingController();
    deposit = TextEditingController();
    customerName = TextEditingController();
    customerId = TextEditingController();
  }

  @override
  void dispose() {
    groomName.dispose();
    discount.dispose();
    customerPhone.dispose();
    deliveryTarget.dispose();
    deposit.dispose();
    customerName.dispose();
    customerId.dispose();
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
          'إنشاء فاتورة جديدة',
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
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: !gomla
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _buildSwitchTileWrapper(
                          AppSwitchTile(
                            label: "هل الفاتورة فيس بوك ؟",
                            icon: Icons.facebook,
                            value: facebook,
                            onChanged: (newValue) {
                              ref.read(isFacebook.notifier).state = newValue;
                            },
                          ),
                        ),
                      )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: "معلومات الزبون",
                icon: Icons.person_outline,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: gomla
                      ? _buildGomlaInvoice(ref, customerName, customerId)
                      : _buildNotGomlaInvoice(customerPhone, groomName),
                ),
              ),
              const SizedBox(height: 16),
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
                    if (delivery && !gomla) _buildDeliveryTarget(deliveryTarget),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                title: "المعلومات المالية",
                icon: Icons.attach_money,
                child: _buildDiscountAndDepositMobile(discount, deposit),
              ),
              const SizedBox(height: 16),
              _buildItemsSection(
                ref,
                gomla,
                manualPrice,
                withPrinting,
                designReady,
                items,
              ),
            ],
        ),
      ),
      bottomNavigationBar:
      _buildSaveButton(
        ref,
        context,
        discount,
        customerPhone,
        deliveryTarget,
        customerId,
        gomla,
        facebook,
        delivery,
        deposit,
        items,
        groomName,
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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

  Widget _buildSwitchTileWrapper(Widget switchTile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

  Widget _buildGomlaInvoice(WidgetRef ref, TextEditingController customerName, TextEditingController customerId) {

    return AppAutocompleteField(
      controller: customerName,
      label: "اسم المطبعة",
      hintText: "أختر المطبعة",
      prefixIcon: Icons.business,
      items: ref.watch(appConfigProvider).asData!.value.customers,
      onIdSelected: (int selectedId) {
        customerId.text = selectedId.toString();
      },
    );
  }

  Widget _buildNotGomlaInvoice(TextEditingController customerPhone, TextEditingController groomName) {
    return Column(
      children: [
        AppTextField(
          controller: customerPhone,
          label: "رقم الهاتف",
          hintText: "أدخل رقم الهاتف",
          prefixIcon: Icons.phone,
          isNumber: true,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: groomName,
          label: "اسم العريس",
          hintText: "أدخل اسم العريس",
          prefixIcon: Icons.person,
        ),
      ],
    );
  }

  Widget _buildDeliveryTarget(TextEditingController deliveryTarget) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppTextField(
        controller: deliveryTarget,
        label: "وجهة التوصيل",
        hintText: "أدخل وجهة التوصيل",
        prefixIcon: Icons.location_on,
      ),
    );
  }

  Widget _buildDiscountAndDepositMobile(TextEditingController discount, TextEditingController deposit) {
    return Column(
      children: [
        AppTextField(
          controller: deposit,
          label: "العربون",
          hintText: "أدخل قيمة العربون",
          isNumber: true,
          prefixIcon: Icons.account_balance_wallet,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: discount,
          label: "الخصم",
          hintText: "أدخل قيمة الخصم",
          isNumber: true,
          prefixIcon: Icons.discount,
        ),
      ],
    );
  }

  Widget _buildItemsSection(WidgetRef ref, bool gomla, bool manualPrice, bool withPrinting, bool designReady, List<SaleItemInput> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
            title: "",
            icon: Icons.info,
            child: Column(
              children: [
                _buildSwitchTileWrapper(
                  AppSwitchTile(
                    label: "نظام تسعير يدوي (مصاحف) ؟",
                    icon: Icons.book,
                    value: manualPrice,
                    onChanged: (newValue) {
                      ref.read(isManualPrice.notifier).state = newValue;
                    },
                  ),
                ),
                if (gomla) ...[
                  const SizedBox(height: 12),
                  _buildSwitchTileWrapper(
                    AppSwitchTile(
                      label: "طباعة",
                      icon: Icons.print,
                      value: withPrinting,
                      onChanged: (newValue) => ref.read(isWithPrinting.notifier).state = newValue,
                    ),
                  ),
                  _buildSwitchTileWrapper(
                    AppSwitchTile(
                      label: "تصميم",
                      icon: Icons.brush,
                      value: designReady,
                      onChanged: (newValue) => ref.read(isDesignReady.notifier).state = newValue,
                    ),
                  ),
                ],
              ],
            )
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "الأصناف المطلوبة",
              style: TextStyle(
                color: AppColors.goldAccent,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Ruqaa',
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => ref.read(saleItemsListProvider.notifier).addItem(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text("إضافة", style: TextStyle(fontFamily: 'Almarai')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildProductCard(ref, item, manualPrice, withPrinting)),
      ],
    );
  }

  Widget _buildProductCard(WidgetRef ref, SaleItemInput item, bool manualPrice, bool withPrinting) {
    final items = ref.watch(saleItemsListProvider);
    final index = items.indexOf(item) + 1;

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
                      "تفاصيل الصنف",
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
                  onPressed: () => ref.read(saleItemsListProvider.notifier).removeItem(item),
                  icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 22),
                  visualDensity: VisualDensity.compact,
                  tooltip: "حذف الصنف",
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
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
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        controller: item.qtyController,
                        label: "الكمية",
                        hintText: "0",
                        isNumber: true,
                        prefixIcon: Icons.numbers,
                      ),
                    ),
                  ],
                ),

                if (withPrinting || manualPrice) ...[

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (withPrinting)
                      Expanded(
                        flex: 3,
                        child: AppTextField(
                          controller: item.groomNameController,
                          label: "اسم العريس",
                          hintText: "أدخل الاسم",
                          prefixIcon: Icons.edit_note_rounded,
                        ),
                      ),
                      if (manualPrice) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            controller: item.manualPriceController,
                            label: "السعر (لكل 100)",
                            hintText: "0.00",
                            isNumber: true,
                            prefixIcon: Icons.price_change_outlined,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(
      WidgetRef ref,
      BuildContext context,
      TextEditingController discount,
      TextEditingController customerPhone,
      TextEditingController deliveryTarget,
      TextEditingController customerId,
      bool gomla,
      bool facebook,
      bool delivery,
      TextEditingController deposit,
      List<SaleItemInput> items,
      TextEditingController groom,
      ) {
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
      child: HoverButton(
        onPressed: () async {
          if (gomla && customerId.text.isEmpty) {
            AppToast.info(context, "اسم المطبعة يحج");
            return;
          }
          if (!gomla && (customerPhone.text.isEmpty || groom.text.isEmpty)) {
            AppToast.info(context, "اتاكد رقم التلفون واسم العريس");
            return;
          }
          if (!gomla && delivery && deliveryTarget.text.isEmpty) {
            AppToast.info(context, "مكان التوصيل مطلوب");
            return;
          }
          final bool hasInvalidItem = items.isEmpty ||
              items.any((item) => item.productId == null || item.qtyController.text.trim().isEmpty);
          if (hasInvalidItem) {
            AppToast.info(context, "المعلومات شكلها ناقصة يا كبير، تأكد من الصنف والعدد");
            return;
          }

          await RunAction.run(context,
              action: () async =>
                await ref.read(saleActionsProvider).createSale(
                    double.tryParse(discount.text) ?? 0,
                    customerPhone.text,
                    deliveryTarget.text,
                    int.parse(customerId.text),
                    gomla,
                    !gomla && facebook,
                    delivery,
                    double.tryParse(deposit.text) ?? 0,
                    items,
                    groom.text
                ),
              onSuccess: () async {
                Navigator.pop(context);
                AppToast.success(context, "تمت عملية البيع بنجاح");
              }
            );

          },
        icon: Icons.check_circle_outline,
        label: "تأكيد وحفظ الفاتورة",
      ),
    );
  }
}