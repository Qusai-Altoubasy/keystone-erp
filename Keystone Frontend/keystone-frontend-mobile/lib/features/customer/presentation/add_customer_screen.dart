import 'package:keystone_frontend/shared/run_action/run_action.dart';
import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_gradiant_divider.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import 'customer_provider.dart';

class AddCustomerScreen extends ConsumerStatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  ConsumerState<AddCustomerScreen> createState() => _AddCustomerScreen();
}

class _AddCustomerScreen extends ConsumerState<AddCustomerScreen> {
  late TextEditingController name;
  late TextEditingController phone;
  late TextEditingController address;

  @override
  void initState() {
    super.initState();
    name = TextEditingController();
    phone = TextEditingController();
    address = TextEditingController();
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.goldAccent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'إضافة زبون جديد',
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
                      child: Icon(Icons.person_add_rounded, size: 40, color: AppColors.goldAccent),
                    ),
                    const SizedBox(height: 32),

                    _buildSectionCard(
                      title: 'المعلومات الشخصية',
                      icon: Icons.person_outline,
                      children: [
                        AppTextField(
                          controller: name,
                          hintText: "الاسم الكامل للزبون",
                          label: "الاسم",
                          prefixIcon: Icons.badge_outlined,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildSectionCard(
                      title: 'بيانات التواصل والموقع',
                      icon: Icons.contact_mail_outlined,
                      children: [
                        AppTextField(
                          controller: phone,
                          hintText: "07XXXXXXXX",
                          label: "رقم الهاتف",
                          prefixIcon: Icons.phone_android_rounded,
                          isNumber: true,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: address,
                          hintText: "العنوان أو المدينة",
                          label: "الموقع الجغرافي",
                          prefixIcon: Icons.location_on_outlined,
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
      child: _buildSaveButton(context, ref, name, phone, address),
    );
  }

  Widget _buildSaveButton(BuildContext context, WidgetRef ref, TextEditingController name,
      TextEditingController phone, TextEditingController address) {
    return HoverButton(
      icon: Icons.save_as_rounded,
      label: "اعتماد وحفظ البيانات",
      onPressed: () async {
        if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) {
          AppToast.info(context, "يرجى تعبئة كافة الحقول الأساسية");
          return;
        }

        final bool confirmed = await AppConfirmDialog.show(
          context: context,
          title: "تأكيد الإضافة",
          message: "هل تريد حفظ الزبون الجديد؟\n\n📋 ${name.text}",
          confirmLabel: "تأكيد الحفظ",
          cancelLabel: "مراجعة",
          icon: Icons.person_add_alt_1,
          iconColor: AppColors.goldAccent,
        ) ?? false;

        if(confirmed && context.mounted){
          await RunAction.run(
              context,
              action: () async => await ref.read(customerActionsProvider).addCustomer(
                    name.text.trim(), phone.text.trim(), address.text.trim()
                ),
              onSuccess: (){
               AppToast.success(context, "تمت إضافة الزبون بنجاح ✓");
               Navigator.pop(context);
             }
          );
        }
      },
    );
  }
}