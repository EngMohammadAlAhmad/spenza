import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/custom_text_field.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:spenza/features/auth/presentation/bloc/auth_event.dart';
import 'package:spenza/injection_locator.dart';

class LoginPage extends StatefulWidget {
  final TextEditingController phoneController;
  final Function(String) onNext;

  const LoginPage({
    super.key,
    required this.phoneController,
    required this.onNext,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool get _isPhoneValid {
    final clean = widget.phoneController.text.replaceAll(' ', '');
    return clean.startsWith('9') && clean.length == 9;
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = context.isTablet ? context.width * 0.25 : 24.0;

    return BlocProvider(
      create: (context) => sl<AuthBloc>(),
      child: BlocConsumer<AuthBloc, BaseState<Object>>(
        listener: (context, state) {
          if (state.isSuccess && state.data is String) {
            SnackbarService.showSuccess(context, message: state.message ?? '');
            widget.onNext(widget.phoneController.text.replaceAll(' ', ''));
          } else if (state.isError) {
            SnackbarService.showError(context, message: state.errorMessage);
          }
        },
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPadding, 40.0, hPadding, 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20.0),
                          Text(
                            'welcome_title'.tr(),
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              color: AppColors.primaryColor(context),
                              fontWeight: .bold,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Text(
                            'welcome_subtitle'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 32.0),
                          Text(
                            'mobile_number'.tr(),
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontWeight: .bold,
                              color: AppColors.textPrimaryColor(context),
                              fontSize: 13.0,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _buildPhoneField(),
                          const SizedBox(height: 24.0),
                          CustomButton(
                            text: 'send_otp'.tr(),
                            height: 56.0,
                            isLoading: state.isLoading,
                            onPressed: _isPhoneValid && !state.isLoading ? () {
                              final phone = '0${widget.phoneController.text.replaceAll(' ', '')}';
                              context.read<AuthBloc>().add(RequestOtpEvent(phone));
                            } : null,
                          ),
                          const SizedBox(height: 48.0),
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10.0,
                              children: [
                                Image.asset(AppAssets.dottedLine, color: AppColors.neutralBorderStrongColor(context)),
                                Text(
                                  'or'.tr(),
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppColors.textPrimaryColor(context),
                                  ),
                                ),
                                Image.asset(AppAssets.dottedLine, color: AppColors.neutralBorderStrongColor(context)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go(RoutePaths.home);
                                }
                              },
                              child: Text(
                                'browse_as_guest'.tr(),
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  color: AppColors.primaryColor(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPhoneField() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CustomTextField(
        controller: widget.phoneController,
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          color: AppColors.textPrimaryColor(context),
        ),
        onChanged: (_) => setState(() {}),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          _PhoneInputFormatter(),
        ],
        prefixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 20.0),
            SvgPicture.asset(AppAssets.syFlag, width: 24),
            const SizedBox(width: 8.0),
            Text(
              '+963',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppColors.textBodyColor(context),
                fontWeight: .bold,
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
        textDirection: TextDirection.ltr,
        forPhone: true,
        borderColor: AppColors.primaryLight.withValues(alpha: 0.5),
        hintText: '9xx xxx xxx',
        fillColor: AppColors.neutralBackgroundSurfaceColor(context),
      ),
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
