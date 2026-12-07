import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/custom_button.dart';

class NoInternetWidget extends StatelessWidget {
  final VoidCallback onRetry;

  const NoInternetWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 220.0,
              width: 220.0,
              padding: .all(60.0),
              decoration: BoxDecoration(
                borderRadius: AppRadius.extra4Large,
                color: AppColors.secondaryTintColor(context),
              ),
              child: Container(
                height: 112.0,
                width: 112.0,
                padding: .all(25.0),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.extra3Large,
                  color: AppColors.neutralBackgroundSurfaceColor(context),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.extra3Large,
                  ),
                  child: SvgPicture.asset(
                    AppAssets.noWifiIcon,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              'no_internet_title'.tr(),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: .w800,
                color: AppColors.textPrimaryColor(context),
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              'cart_saved_internet_note'.tr(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppColors.tertiaryColor(context),
              ),
            ),
            const SizedBox(height: 32.0),
            CustomButton(
              text: 'try_again'.tr(),
              textColor: AppColors.primaryColor(context),
              isOutlined: true,
              icon: SvgPicture.asset(AppAssets.refreshIcon, colorFilter: .mode(AppColors.primaryColor(context), .srcIn)),
              width: 146.0,
              height: 40.0,
              underlayerColor: AppColors.neutralBackgroundSurfaceColor(context),
              onPressed: onRetry,
              borderColor: AppColors.primaryColor(context),
            ),
          ],
        ),
      ),
    );
  }
}
