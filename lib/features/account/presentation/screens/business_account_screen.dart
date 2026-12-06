import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/app_header.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_bloc.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_event.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_state.dart';
import 'package:spenza/features/account/presentation/widgets/business_account_status_widget.dart';
import 'package:spenza/injection_locator.dart';

class BusinessAccountScreen extends StatelessWidget {
  const BusinessAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WholesaleBloc>()..add(const GetWholesaleRequestEvent()),
      child: const _BusinessAccountScreenContent(),
    );
  }
}

class _BusinessAccountScreenContent extends StatelessWidget {
  const _BusinessAccountScreenContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WholesaleBloc, WholesaleState>(
      builder: (context, state) {
        if (state.getStatus == RequestStatus.loading) {
          return Scaffold(
            backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
            body: Column(
              children: [
                _buildHeader(context),
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ],
            ),
          );
        }

        final request = state.wholesaleData?.request;

        if (request != null) {
          return BusinessAccountStatusWidget(
            request: request,
            onBackToAccountPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(RoutePaths.account);
              }
            },
          );
        }

        final isTabletLandscape = context.isTabletLandscape;

        // Right Section: Hero Illustration, Title & Subtitle
        final heroSection = Column(
          children: [
            SvgPicture.asset(
              AppAssets.enterpriseIllustration,
            ),
            const SizedBox(height: 16.0),
            Text(
              'business_account_hero_title'.tr(),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                color: AppColors.textPrimaryColor(context),
                fontWeight: .bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6.0),
            Text(
              'business_account_hero_subtitle'.tr(),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppColors.tertiaryColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );

        // Left Section: Features & Steps Cards
        final detailsSection = Column(
          children: [
            _buildFeaturesCard(context),
            const SizedBox(height: 16.0),
            _buildStepsCard(context),
          ],
        );

        Widget contentBody;

        if (isTabletLandscape) {
          contentBody = Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Physical LEFT side: Details Section (Features & Steps Cards)
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: detailsSection,
                  ),
                ),
                const SizedBox(width: 20.0),

                // Physical RIGHT side: Hero Section (Illustration, Title & Subtitle)
                Expanded(
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: heroSection,
                  ),
                ),
              ],
            ),
          );
        } else {
          contentBody = Column(
            children: [
              heroSection,
              const SizedBox(height: 20.0),
              detailsSection,
            ],
          );
        }

        return Scaffold(
          backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
          body: Column(
            children: [
              // Fixed Header
              _buildHeader(context),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 32.0),
                  child: contentBody,
                ),
              ),
            ],
          ),
          bottomNavigationBar: AppBottomContainer(
            backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
            child: CustomButton(
              text: 'start_request'.tr(),
              height: 52.0,
              onPressed: () async {
                await context.push(RoutePaths.businessAccountWizard);
                if (context.mounted) {
                  context
                      .read<WholesaleBloc>()
                      .add(const GetWholesaleRequestEvent(isRefresh: true));
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AppHeader(
      title: 'business_account'.tr(),
      style: AppHeaderStyle.light,
      showBackButton: true,
      onBackPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(RoutePaths.account);
        }
      },
    );
  }

  Widget _buildFeaturesCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.large,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        spacing: 14.0,
        children: [
          _buildFeatureRow(
            context,
            iconPath: AppAssets.offersAndDiscountsIcon,
            title: 'business_feature_1_title'.tr(),
            subtitle: 'business_feature_1_sub'.tr(),
          ),
          _buildFeatureRow(
            context,
            iconPath: AppAssets.packageIcon,
            title: 'business_feature_2_title'.tr(),
            subtitle: 'business_feature_2_sub'.tr(),
          ),
          _buildFeatureRow(
            context,
            iconPath: AppAssets.truckIcon,
            title: 'business_feature_3_title'.tr(),
            subtitle: 'business_feature_3_sub'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(BuildContext context, {
    required String iconPath,
    required String title,
    required String subtitle,
  }) {
    return Row(
      spacing: 12.0,
      children: [
        AppIconContainer(
          iconPath: iconPath,
          size: 40.0,
          iconSize: 20.0,
          iconColor: AppColors.blue,
          borderRadius: AppRadius.medium,
          backgroundColor: AppColors.thirdAccentColor(context),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2.0,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .bold,
                  color: AppColors.textPrimaryColor(context),
                ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.tertiaryColor(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.large,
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
            'how_it_works'.tr(),
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: .bold,
              color: AppColors.textPrimaryColor(context),
            ),
          ),
          _buildStepRow(context, '1', 'business_step_1'.tr()),
          _buildStepRow(context, '2', 'business_step_2'.tr()),
          _buildStepRow(context, '3', 'business_step_3'.tr()),
          _buildStepRow(context, '4', 'business_step_4'.tr()),
        ],
      ),
    );
  }

  Widget _buildStepRow(BuildContext context, String number, String text) {
    return Row(
      spacing: 12.0,
      children: [
        Container(
          width: 24.0,
          height: 24.0,
          decoration: BoxDecoration(
            color: AppColors.primaryTintColor(context),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor(context),
            ),
          ),
        ),
        Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: AppColors.textBodyColor(context),
          ),
        ),
      ],
    );
  }
}
