import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/custom_text_field.dart';

class BusinessAccountStep1Widget extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController entityNameController;
  final TextEditingController activityController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final TextEditingController notesController;

  const BusinessAccountStep1Widget({
    super.key,
    required this.formKey,
    required this.entityNameController,
    required this.activityController,
    required this.addressController,
    required this.phoneController,
    required this.notesController,
  });

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = context.isTabletLandscape;

    final column1 = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextFieldSection(
          context: context,
          label: 'entity_name'.tr(),
          controller: entityNameController,
          hintText: 'enter_entity_name'.tr(),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'enter_entity_name'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 16.0),
        _buildTextFieldSection(
          context: context,
          label: 'activity_type'.tr(),
          controller: activityController,
          hintText: 'enter_activity_type'.tr(),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'enter_activity_type'.tr();
            }
            return null;
          },
        ),
      ],
    );

    final column2 = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextFieldSection(
          context: context,
          label: 'address'.tr(),
          controller: addressController,
          hintText: 'enter_detailed_address'.tr(),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'enter_detailed_address'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 16.0),
        _buildPhoneFieldSection(context),
        const SizedBox(height: 16.0),
        _buildTextFieldSection(
          context: context,
          label: 'notes_optional'.tr(),
          controller: notesController,
          hintText: 'enter_notes'.tr(),
        ),
      ],
    );

    final formContent = isTabletLandscape
        ? Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Physical LEFT side
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: column2,
                  ),
                ),
                const SizedBox(width: 20.0),
                // Physical RIGHT side
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: column1,
                  ),
                ),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              column1,
              const SizedBox(height: 16.0),
              column2,
            ],
          );

    return Form(
      key: formKey,
      child: formContent,
    );
  }

  Widget _buildTextFieldSection({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required String hintText,
    String? helperText,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8.0),
        CustomTextField(
          controller: controller,
          hintText: hintText,
          keyboardType: keyboardType,
          validator: validator,
          fillColor: AppColors.neutralBackgroundSurfaceColor(context),
          borderColor: AppColors.neutralBorderDefaultColor(context),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontWeight: .bold,
            color: AppColors.textPrimaryColor(context),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6.0),
          Text(
            helperText,
            style: const TextStyle(
              fontSize: 12.0,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhoneFieldSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'contact_phone_number'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8.0),
        CustomTextField(
          controller: phoneController,
          hintText: '9xx xxx xxx',
          forPhone: true,
          fillColor: AppColors.neutralBackgroundSurfaceColor(context),
          borderColor: AppColors.neutralBorderStrongColor(context),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'phone_validation'.tr();
            }
            final clean = val.replaceAll(' ', '');
            if (!clean.startsWith('9') || clean.length != 9) {
              return 'valid_phone_error'.tr();
            }
            return null;
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _PhoneInputFormatter(),
          ],
          prefixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 14.0),
              SvgPicture.asset(AppAssets.syFlag, width: 22),
              const SizedBox(width: 6.0),
              Text(
                '+963',
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.neutral700,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                width: 25.0,
                height: 24.0,
                child: VerticalDivider(
                  color: AppColors.primaryLight.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          'contact_phone_note'.tr(),
          style: const TextStyle(
            fontSize: 12.0,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(' ', '');
    if (text.length > 9) return oldValue;

    var newText = '';
    for (var i = 0; i < text.length; i++) {
      newText += text[i];
      if ((i == 2 || i == 5) && i != text.length - 1) {
        newText += ' ';
      }
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
