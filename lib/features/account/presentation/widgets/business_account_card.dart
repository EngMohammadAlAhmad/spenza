import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';

class BusinessAccountCard extends StatelessWidget {
  final VoidCallback? onTap;

  const BusinessAccountCard({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.thirdAccentColor(context),
        borderRadius: AppRadius.upMedium,
        border: Border.all(
          color: AppColors.blue,
          width: 1.0,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.upMedium,
          border: .all(
            color: AppColors.blue,
            width: 1.0,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.upMedium,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                AppIconContainer(
                  iconPath: AppAssets.enterpriseIcon,
                  size: 48.0,
                  applyIconColor: false,
                  borderRadius: AppRadius.mediumPlus,
                  backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                ),
                const SizedBox(width: 12.0),

                // Middle: Description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'buying_for_business_question'.tr(),
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: .bold,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        'business_account_benefits'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColors.textBodyColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF4361EE),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
