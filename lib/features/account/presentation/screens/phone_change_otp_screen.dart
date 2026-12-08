import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_back_button.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/pattern_background.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_bloc.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_event.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_state.dart';

class PhoneChangeOtpScreen extends StatefulWidget {
  final String phoneNumber;

  const PhoneChangeOtpScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<PhoneChangeOtpScreen> createState() => _PhoneChangeOtpScreenState();
}

class _PhoneChangeOtpScreenState extends State<PhoneChangeOtpScreen> {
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

  bool get _isOtpComplete => _controllers.every((c) => c.text.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.neutralBackgroundCanvasColor(context),
      child: Stack(
        children: [
          const PatternBackground(), // fixed, not affected by the keyboard
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0.0,
              leading: Center(
                child: AppBackButton(
                  onTap: () => context.pop(false),
                ),
              ),
            ),
            body: BlocConsumer<MyInfoBloc, MyInfoState>(
              listenWhen: (previous, current) =>
              previous.confirmPhoneStatus != current.confirmPhoneStatus,
              listener: (context, state) {
                if (state.confirmPhoneStatus == RequestStatus.success) {
                  SnackbarService.showSuccess(
                    context,
                    message: state.phoneChangeMessage ?? 'phone_changed_success'.tr(),
                  );
                  context.pop(state.user ?? true);
                } else if (state.confirmPhoneStatus == RequestStatus.error) {
                  SnackbarService.showError(context, message: state.errorMessage ?? 'confirm_phone_error'.tr());
                }
              },
              builder: (context, state) {
                final isLoading = state.confirmPhoneStatus == RequestStatus.loading;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: context.isTablet ? 480.0 : double.infinity,
                      ),
                      child: Column(
                        spacing: 24.0,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'enter_received_code'.tr(),
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              color: AppColors.primaryColor(context),
                              fontWeight: .bold,
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'otp_sent_to'.tr(),
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                TextSpan(
                                  text: ' 963${widget.phoneNumber}+',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 15.0, color: AppColors.neutral, height: 1.4),
                          ),
                          // OTP Input Boxes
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
                                    TextSpan(text: 'otp_resend_prompt'.tr()),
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
                                onPressed: () {
                                  context.read<MyInfoBloc>().add(RequestPhoneChangeEvent(phoneNumber: widget.phoneNumber));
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
                          const SizedBox(height: 12.0),
                          CustomButton(
                            text: 'verify'.tr(),
                            height: 52.0,
                            isLoading: isLoading,
                            onPressed: _isOtpComplete && !isLoading
                                ? () {
                              FocusScope.of(context).unfocus();
                              final code = _controllers.map((c) => c.text).join();
                              context.read<MyInfoBloc>().add(ConfirmPhoneChangeEvent(
                                phoneNumber: widget.phoneNumber,
                                code: code,
                              ));
                            }
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOTPBox(int index) {
    return SizedBox(
      width: 48.0,
      height: 56.0,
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
