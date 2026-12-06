import 'dart:io';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/app_header.dart';
import 'package:spenza/core/widgets/app_scaffold.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/account/data/models/wholesale_request_model.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_bloc.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_event.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_state.dart';
import 'package:spenza/features/account/presentation/widgets/business_account_step1_widget.dart';
import 'package:spenza/features/account/presentation/widgets/business_account_step2_widget.dart';
import 'package:spenza/features/account/presentation/widgets/business_account_wizard_progress_bar.dart';
import 'package:spenza/injection_locator.dart';

class BusinessAccountWizardScreen extends StatelessWidget {
  const BusinessAccountWizardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WholesaleBloc>(),
      child: const _BusinessAccountWizardContent(),
    );
  }
}

class _BusinessAccountWizardContent extends StatefulWidget {
  const _BusinessAccountWizardContent();

  @override
  State<_BusinessAccountWizardContent> createState() =>
      __BusinessAccountWizardContentState();
}

class __BusinessAccountWizardContentState
    extends State<_BusinessAccountWizardContent> {
  final _formKey = GlobalKey<FormState>();
  late final PageController _pageController;
  int _currentStep = 1;

  // Step 1 Form Controllers
  final _entityNameController = TextEditingController();
  final _activityController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  // Step 2 Image State
  File? _projectImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentStep - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entityNameController.dispose();
    _activityController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _projectImage = File(picked.path);
        });
      }
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, message: 'cannot_open_image'.tr());
      }
    }
  }

  void _onDeleteImage() {
    setState(() {
      _projectImage = null;
    });
  }

  void _goToNextStep() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _goToPreviousStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep == 2) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.account);
      }
    }
  }

  void _submitRequest(BuildContext context) {
    FocusScope.of(context).unfocus();

    final companyName = _entityNameController.text.trim();
    final industry = _activityController.text.trim();
    final city = _addressController.text.trim();
    final phone = _phoneController.text.trim();

    if (companyName.isEmpty || industry.isEmpty || city.isEmpty || phone.isEmpty) {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _formKey.currentState?.validate();
      return;
    }

    if (_projectImage == null) {
      SnackbarService.showError(
        context,
        message: 'please_select_project_photo'.tr(),
      );
      return;
    }

    final cleanPhone = phone.replaceAll(' ', '');
    final params = SubmitWholesaleRequestParams(
      companyName: companyName,
      industry: industry,
      city: city,
      contactNumber: '+963$cleanPhone',
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      document: _projectImage!,
    );

    context.read<WholesaleBloc>().add(SubmitWholesaleRequestEvent(params: params));
  }

  Widget _buildAnimatedHeaderTitle(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            ...previousChildren,
            ? currentChild,
          ],
        );
      },
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.08),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Column(
        key: ValueKey<int>(_currentStep),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentStep == 1 ? 'entity_details'.tr() : 'project_photo'.tr(),
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2.0),
          Text(
            _currentStep == 1 ? 'step_1_of_2'.tr() : 'step_2_of_2'.tr(),
            style: const TextStyle(
              fontSize: 13.0,
              color: AppColors.neutral,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WholesaleBloc, WholesaleState>(
      listener: (context, state) {
        if (state.submitStatus == RequestStatus.error) {
          SnackbarService.showError(
            context,
            message: state.submitFailure?.errMessage ?? 'error_occurred'.tr(),
          );
        } else if (state.submitStatus == RequestStatus.success &&
            state.submittedRequest != null) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(RoutePaths.businessAccount);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state.submitStatus == RequestStatus.loading;

        return PopScope(
          canPop: _currentStep == 1 && !isLoading,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_currentStep == 2 && !isLoading) {
              _goToPreviousStep();
            }
          },
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: AppScaffold(
              titleWidget: _buildAnimatedHeaderTitle(context),
              subtitle: _currentStep == 1 ? 'step_1_of_2'.tr() : 'step_2_of_2'.tr(),
              headerStyle: AppHeaderStyle.light,
              backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
              showBackButton: true,
              onBackPressed: isLoading ? null : _goToPreviousStep,
              bottomNavigationBar: AppBottomContainer(
                backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
                child: CustomButton(
                  text: _currentStep == 1
                      ? 'next_project_photo'.tr()
                      : 'submit_request'.tr(),
                  height: 52.0,
                  isLoading: isLoading,
                  onPressed: _currentStep == 1
                      ? _goToNextStep
                      : (_projectImage != null && !isLoading
                          ? () => _submitRequest(context)
                          : null),
                ),
              ),
              body: Column(
                children: [
                  // Stepper Progress Bar
                  BusinessAccountWizardProgressBar(currentStep: _currentStep),

                  // Scrollable Form Body with PageView animation
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          _currentStep = index + 1;
                        });
                      },
                      children: [
                        SingleChildScrollView(
                          key: const ValueKey('step_1_scroll_view'),
                          physics: const BouncingScrollPhysics(),
                          padding:
                              const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 32.0),
                          child: BusinessAccountStep1Widget(
                            formKey: _formKey,
                            entityNameController: _entityNameController,
                            activityController: _activityController,
                            addressController: _addressController,
                            phoneController: _phoneController,
                            notesController: _notesController,
                          ),
                        ),
                        SingleChildScrollView(
                          key: const ValueKey('step_2_scroll_view'),
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 32.0),
                          child: BusinessAccountStep2Widget(
                            projectImage: _projectImage,
                            onPickImage: _pickImage,
                            onDeleteImage: _onDeleteImage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
