import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/app_header.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/custom_text_field.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/account/domain/entities/user_entity.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_bloc.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_event.dart';
import 'package:spenza/features/account/presentation/blocs/my_info_bloc/my_info_state.dart';
import 'package:spenza/features/account/presentation/screens/phone_change_otp_screen.dart';
import 'package:spenza/injection_locator.dart';

class MyInfoScreen extends StatelessWidget {
  final UserEntity? user;

  const MyInfoScreen({
    super.key,
    this.user,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MyInfoBloc>(
      create: (context) => sl<MyInfoBloc>()..add(const FetchMyInfoProfileEvent()),
      child: _MyInfoContent(initialUser: user),
    );
  }
}

class _MyInfoContent extends StatefulWidget {
  final UserEntity? initialUser;

  const _MyInfoContent({this.initialUser});

  @override
  State<_MyInfoContent> createState() => _MyInfoContentState();
}

class _MyInfoContentState extends State<_MyInfoContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _newPhoneController = TextEditingController();

  UserEntity? _currentUser;
  bool _isPhoneChangeExpanded = false;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;
    _nameController = TextEditingController(text: _currentUser?.name ?? '');
    _emailController = TextEditingController(text: _currentUser?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _newPhoneController.dispose();
    super.dispose();
  }

  void _updateUserData(UserEntity newUser) {
    if (_currentUser != newUser) {
      setState(() {
        _currentUser = newUser;
        if (_nameController.text != newUser.name) {
          _nameController.text = newUser.name;
        }
        if (_emailController.text != (newUser.email ?? '')) {
          _emailController.text = newUser.email ?? '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = context.isTabletLandscape;

    return BlocConsumer<MyInfoBloc, MyInfoState>(
      listenWhen: (previous, current) =>
          previous.updateProfileStatus != current.updateProfileStatus ||
          previous.requestPhoneStatus != current.requestPhoneStatus ||
          previous.user != current.user,
      listener: (context, myInfoState) {
        if (myInfoState.user != null) {
          _updateUserData(myInfoState.user!);
        }

        // 1. Profile Update Listener
        if (myInfoState.updateProfileStatus == RequestStatus.success) {
          SnackbarService.showSuccess(context, message: 'profile_updated_success'.tr());
          context.pop(myInfoState.user);
          context.read<MyInfoBloc>().add(const ResetMyInfoStatusEvent());
        } else if (myInfoState.updateProfileStatus == RequestStatus.error) {
          SnackbarService.showError(
            context,
            message: myInfoState.errorMessage ?? 'profile_update_error'.tr(),
          );
        }

        // 2. Phone Change Request Listener
        if (myInfoState.requestPhoneStatus == RequestStatus.success) {
          SnackbarService.showSuccess(
            context,
            message: myInfoState.phoneChangeMessage ?? 'otp_sent_success'.tr(),
          );

          final rawPhone = _newPhoneController.text.replaceAll(' ', '');
          final formattedPhone = rawPhone.startsWith('0') ? rawPhone.substring(1) : rawPhone;

          context.read<MyInfoBloc>().add(const ResetMyInfoStatusEvent());

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<MyInfoBloc>(),
                child: PhoneChangeOtpScreen(phoneNumber: formattedPhone),
              ),
            ),
          ).then((result) {
            if (result != null && result != false) {
              if (context.mounted) {
                context.pop(result);
              }
            }
          });
        } else if (myInfoState.requestPhoneStatus == RequestStatus.error) {
          SnackbarService.showError(
            context,
            message: myInfoState.errorMessage ?? 'phone_change_error'.tr(),
          );
        }
      },
      builder: (context, myInfoState) {
        final activeUser = myInfoState.user ?? _currentUser;
        final isSaving = myInfoState.updateProfileStatus == RequestStatus.loading;
        final isRequestingPhone = myInfoState.requestPhoneStatus == RequestStatus.loading;
        final isFetchingProfile = myInfoState.getProfileStatus == RequestStatus.loading && activeUser == null;

        final fullNameField = _buildTextFieldSection(
          label: 'full_name'.tr(),
          controller: _nameController,
          hintText: 'enter_full_name'.tr(),
        );

        final emailField = _buildTextFieldSection(
          label: 'email_optional'.tr(),
          controller: _emailController,
          hintText: 'example@domain.com',
          keyboardType: TextInputType.emailAddress,
        );

        final mobileNumberSection = _buildMobileNumberSection(context, activeUser, isRequestingPhone);

        Widget bodyContent;
        if (isFetchingProfile) {
          bodyContent = const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(),
            ),
          );
        } else if (isTabletLandscape) {
          bodyContent = Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Physical LEFT side: Remaining fields (Phone, Dropdown, Banner)
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 18.0,
                      children: [
                        mobileNumberSection,
                        _buildAccountTypeBanner(activeUser),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),

                // Physical RIGHT side: Full Name + Email
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 18.0,
                      children: [
                        fullNameField,
                        emailField,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          bodyContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18.0,
            children: [
              fullNameField,
              emailField,
              mobileNumberSection,
              _buildAccountTypeBanner(activeUser),
            ],
          );
        }

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Scaffold(
            backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
            body: Column(
              children: [
                // Header
                _buildHeader(context),

                // Scrollable Body
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 32.0),
                    child: bodyContent,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: AppBottomContainer(
              padding: const .fromLTRB(16.0, 12.0, 16.0, 0.0),
              backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
              child: CustomButton(
                text: 'save_changes'.tr(),
                height: 52.0,
                isLoading: isSaving,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  final name = _nameController.text.trim();
                  final email = _emailController.text.trim();

                  if (name.isEmpty) {
                    SnackbarService.showError(context, message: 'enter_name_validation'.tr());
                    return;
                  }

                  context.read<MyInfoBloc>().add(UpdateProfileEvent(
                        name: name,
                        email: email,
                      ));
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AppHeader(
      title: 'my_info'.tr(),
      style: AppHeaderStyle.light,
      showBackButton: true,
      onBackPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          Navigator.of(context).maybePop();
        }
      },
    );
  }

  Widget _buildTextFieldSection({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
  }) {
    return CustomTextField(
      controller: controller,
      label: label,
      labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: AppColors.textBodyColor(context),
        fontWeight: FontWeight.bold,
      ),
      hintText: hintText,
      hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.bold,
      ),
      keyboardType: keyboardType,
      fillColor: AppColors.neutralBackgroundSurfaceColor(context),
      borderColor: AppColors.neutralBorderDefaultColor(context),
    );
  }

  Widget _buildMobileNumberSection(BuildContext context, UserEntity? user, bool isRequestingPhone) {
    final phoneText = (user != null && user.phoneNumber.trim().isNotEmpty)
        ? user.formattedPhoneNumber
        : '----------------';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.0,
      children: [
        Text(
          'phone_number'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: AppColors.textBodyColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: AppRadius.brandRadius,
            border: Border.all(color: AppColors.neutralBorderDefaultColor(context), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Phone & Verified Icon
              Row(
                spacing: 8.0,
                children: [
                  SvgPicture.asset(AppAssets.shieldIcon),
                  Text(
                    phoneText,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: AppColors.textBodyColor(context),
                    ),
                  ),
                ],
              ),

              // Change Phone Button
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _isPhoneChangeExpanded = !_isPhoneChangeExpanded;
                  });
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: AlignmentDirectional.centerEnd,
                      children: [
                        ...previousChildren,
                        ...? (currentChild != null ? [currentChild] : null),
                      ],
                    );
                  },
                  child: Text(
                    _isPhoneChangeExpanded ? 'cancel'.tr() : 'change_phone'.tr(),
                    key: ValueKey<bool>(_isPhoneChangeExpanded),
                    style: TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.bold,
                      color: _isPhoneChangeExpanded
                          ? AppColors.textSecondary
                          : AppColors.primaryColor(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Animated Expanding Dropdown
        _buildPhoneChangeDropdown(context, isRequestingPhone),
      ],
    );
  }

  Widget _buildPhoneChangeDropdown(BuildContext context, bool isLoading) {
    return AnimatedCrossFade(
      firstChild: const SizedBox(width: double.infinity),
      secondChild: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppColors.neutralBackgroundSurfaceColor(context),
            borderRadius: AppRadius.brandRadius,
            border: Border.all(color: AppColors.neutralBorderStrongColor(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12.0,
            children: [
              Text(
                'enter_new_phone'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.textBodyColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: CustomTextField(
                  controller: _newPhoneController,
                  hintText: '9xx xxx xxx',
                  forPhone: true,
                  fillColor: AppColors.neutralBackgroundSurfaceColor(context),
                  borderColor: AppColors.neutralBorderStrongColor(context),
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
                          color: AppColors.textBodyColor(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        width: 20.0,
                        height: 24.0,
                        child: VerticalDivider(
                          color: AppColors.primaryLight.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              CustomButton(
                text: 'send_otp'.tr(),
                height: 46.0,
                isLoading: isLoading,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  final raw = _newPhoneController.text.replaceAll(' ', '');
                  if (raw.length < 9) {
                    SnackbarService.showError(context, message: 'valid_phone_error'.tr());
                    return;
                  }
                  final fullPhone = raw.startsWith('0') ? raw : '0$raw';
                  context.read<MyInfoBloc>().add(RequestPhoneChangeEvent(phoneNumber: fullPhone));
                },
              ),
            ],
          ),
        ),
      ),
      crossFadeState: _isPhoneChangeExpanded
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 380),
      sizeCurve: Curves.easeInOutCubic,
      firstCurve: Curves.easeOutCubic,
      secondCurve: Curves.easeInCubic,
    );
  }

  Widget _buildAccountTypeBanner(UserEntity? user) {
    final roleLabel = user != null && user.roleLabel.isNotEmpty ? user.roleLabel : 'personal_account'.tr();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.thirdAccentColor(context),
        borderRadius: AppRadius.overMedium,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.0,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.blue,
            size: 22.0,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4.0,
              children: [
                Text(
                  '${'account_type'.tr()}: $roleLabel',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.textPrimaryColor(context),
                  ),
                ),
                Text(
                  'personal_account_note'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.textBodyColor(context),
                  ),
                ),
              ],
            ),
          ),
        ],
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
