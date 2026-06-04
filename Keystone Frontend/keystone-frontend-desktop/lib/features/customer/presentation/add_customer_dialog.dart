import 'package:keystone_frontend/shared/widgets/app_button.dart';
import 'package:keystone_frontend/shared/widgets/app_text_field.dart';
import 'package:keystone_frontend/shared/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import 'customer_provider.dart';

class AddCustomerDialog extends ConsumerWidget {
  const AddCustomerDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();

    return Dialog(
      backgroundColor: AppColors.burgundyMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 650,
        height: 700,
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
                    // Personal Information Section
                    _buildSectionTitle(
                      Icons.person_outline,
                      'المعلومات الشخصية',
                    ),
                    const SizedBox(height: 16),
                    _buildInputWrapper(
                      AppTextField(
                        controller: name,
                        hintText: "أدخل اسم الزبون",
                        label: "اسم الزبون",
                        prefixIcon: Icons.person,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Contact Information Section
                    _buildSectionTitle(
                      Icons.contact_phone_outlined,
                      'بيانات التواصل',
                    ),
                    const SizedBox(height: 16),
                    _buildInputWrapper(
                      AppTextField(
                        controller: phone,
                        hintText: "أدخل رقم الهاتف",
                        label: "رقم الهاتف",
                        prefixIcon: Icons.phone,
                        isNumber: true,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildInputWrapper(
                      AppTextField(
                        controller: address,
                        hintText: "أدخل موقع الزبون",
                        label: "الموقع",
                        prefixIcon: Icons.location_city,
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Gradient Divider
            _buildGradientDivider(),
            const SizedBox(height: 20),

            // Save Button
            _buildSaveButton(context, ref, name, phone, address),
          ],
        ),
      ),
    );
  }

  // Header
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
            icon: const Icon(
              Icons.close,
              color: AppColors.textSoftWhite,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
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
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_add_alt_1_rounded,
                  color: AppColors.goldAccent,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'إضافة زبون جديد',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldAccent,
                    fontFamily: 'Almarai',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Section Title
  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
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
    );
  }

  // Input Wrapper
  Widget _buildInputWrapper(Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.2),
        ),
      ),
      child: child,
    );
  }

  // Save Button
  Widget _buildSaveButton(
      BuildContext context,
      WidgetRef ref,
      TextEditingController name,
      TextEditingController phone,
      TextEditingController address,
      ) {
    return SizedBox(
      width: double.infinity,
      child: HoverButton(
        icon: Icons.check_circle_outline,
        label: "اعتماد وحفظ الزبون الجديد",
        onPressed: () async {
          if (name.text.isEmpty ||
              phone.text.isEmpty ||
              address.text.isEmpty) {
            AppToast.info(context, "يرجى تعبئة كافة الحقول الأساسية");
            return;
          }

          final bool confirmed = await AppConfirmDialog.show(
            context: context,
            title: "تأكيد إضافة زبون",
            message:
            "هل أنت متأكد من صحة البيانات؟\n\n📋 الاسم: ${name.text}\n📞 الهاتف: ${phone.text}\n📍 العنوان: ${address.text}",
            confirmLabel: "نعم، أضف الآن",
            cancelLabel: "تراجع",
            icon: Icons.person_add_alt_1,
            iconColor: AppColors.goldAccent,
          ) ??
              false;

          if (confirmed) {
            try {
              await addNewCustomer(ref, name, phone, address);
              if (context.mounted) {
                AppToast.success(context, "تمت إضافة الزبون بنجاح ✓");
                Navigator.pop(context);
              }
            } catch (e) {
              if (context.mounted) {
                AppToast.error(context, "فشلت العملية، تأكد من البيانات");
              }
            }
          }
        },
      ),
    );
  }

  // Gradient Divider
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
}