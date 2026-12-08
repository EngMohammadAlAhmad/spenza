import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/auth/domain/entities/verify_otp_result_entity.dart';
import 'package:spenza/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:spenza/features/auth/presentation/bloc/auth_event.dart';
import 'package:spenza/injection_locator.dart';

class VerifyOtpPage extends StatefulWidget {
  final String phoneNumber;
  final VoidCallback onEditPhone;
  final Function(String) onUnregistered;

  const VerifyOtpPage({
    super.key,
    required this.phoneNumber,
    required this.onEditPhone,
    required this.onUnregistered,
  });

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _resendCountdown = 120; // 2 minutes (120 seconds)
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    for (var node in _focusNodes) {
      node.addListener(() => setState(() {}));
    }
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _resendCountdown = 120;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        if (mounted) {
          setState(() {
            _resendCountdown--;
          });
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = context.isTablet ? context.width * 0.3 : 24.0;

    return BlocProvider(
      create: (context) => sl<AuthBloc>(),
      child: BlocConsumer<AuthBloc, BaseState<Object>>(
        listener: (context, state) {
          if (state.isSuccess && state.data is VerifyOtpResultEntity) {
            final result = state.data as VerifyOtpResultEntity;
            SnackbarService.showSuccess(context, message: result.message);
            if (result.registered) {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(RoutePaths.home);
              }
            } else {
              final code = _controllers.map((c) => c.text).join();
              widget.onUnregistered(code);
            }
          } else if (state.isSuccess && state.data is String) {
            SnackbarService.showSuccess(context, message: state.message ?? (state.data as String));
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
                        spacing: 25.0,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'what_code_did_you_get'.tr(),
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              color: AppColors.primaryColor(context),
                              fontWeight: .bold,
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'sent_code_to'.tr(),
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: '963${widget.phoneNumber}+',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.right,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'wrong_number_question'.tr(),
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: 'change_number'.tr(),
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppColors.primaryColor(context),
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primaryColor(context),
                                  ),
                                  recognizer: TapGestureRecognizer()..onTap = widget.onEditPhone,
                                ),
                              ],
                            ),
                          ),
                          // OTP Fields
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(6, (index) => _buildOTPBox(index)),
                            ),
                          ),
                          if (_resendCountdown > 0)
                            Center(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: 'resend_code_timer'.tr()),
                                    TextSpan(
                                      text:
                                          '${(_resendCountdown ~/ 60).toString().padLeft(2, '0')}:${(_resendCountdown % 60).toString().padLeft(2, '0')}',
                                      style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                            )
                          else
                            Center(
                              child: TextButton(
                                onPressed: state.isLoading
                                    ? null
                                    : () {
                                        final phone = '0${widget.phoneNumber}';
                                        context.read<AuthBloc>().add(RequestOtpEvent(phone));
                                        _startTimer();
                                      },
                                child: Text(
                                  'resend_code'.tr(),
                                  style: TextStyle(
                                    color: AppColors.primaryColor(context),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 10.0),
                          CustomButton(
                            text: 'verify_btn'.tr(),
                            height: 52.0,
                            isLoading: state.isLoading,
                            onPressed: _isOtpComplete && !state.isLoading ? () {
                              final code = _controllers.map((c) => c.text).join();
                              final phone = '0${widget.phoneNumber}';
                              context.read<AuthBloc>().add(VerifyOtpEvent(
                                phoneNumber: phone,
                                code: code,
                              ));
                            } : null,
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

  bool get _isOtpComplete => _controllers.every((c) => c.text.isNotEmpty);

  Widget _buildOTPBox(int index) {
    return SizedBox(
      width: 50.0,
      height: 58.0,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        maxLength: 1,
        expands: true,
        maxLines: null,
        minLines: null,
        style: Theme.of(context).textTheme.headlineLarge!.copyWith(
          fontSize: 23.0,
          color: AppColors.textPrimaryColor(context),
        ),
        decoration: InputDecoration(
          counterText: '',
          fillColor: AppColors.neutralBackgroundSurfaceColor(context),
          filled: true,
          contentPadding: const EdgeInsets.only(top: 12.0),
          border: OutlineInputBorder(
            borderRadius: AppRadius.brandRadius,
            borderSide: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.brandRadius,
            borderSide: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.5)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadius.brandRadius,
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
          setState(() {});
        },
      ),
    );
  }
}
