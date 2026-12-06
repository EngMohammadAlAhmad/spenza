import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';

class ProductPriceCard extends StatelessWidget {
  final num currentPrice;
  final num originalPrice;
  final bool hasDiscount;
  final String unitTitle;
  final NumberFormat formatter;

  const ProductPriceCard({
    super.key,
    required this.currentPrice,
    required this.originalPrice,
    required this.hasDiscount,
    required this.unitTitle,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.overMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10.0,
            offset: const Offset(0.0, 4.0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Price Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (hasDiscount) ...[
                      Flexible(
                        child: Text(
                          formatter.format(originalPrice),
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: AppColors.neutral,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 14.0,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                    ],
                    Text(
                      '${formatter.format(currentPrice)} ',
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryColor(context),
                      ),
                    ),
                    Text(
                      'sp_currency'.tr(),
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Flexible(
                child: Text(
                  'for_unit_prefix'.tr(args: [unitTitle]),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.tertiaryColor(context),
                  ),
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(
              height: 1.0,
              thickness: 1.0,
              color: AppColors.neutralBorderDefaultColor(context),
            ),
          ),

          // Business Wholesale Callout Banner
          InkWell(
            onTap: () => context.push(RoutePaths.businessAccount),
            borderRadius: AppRadius.medium,
            child: Row(
              children: [
                Container(
                  width: 36.0,
                  height: 36.0,
                  padding: const EdgeInsets.all(7.0),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTintColor(context),
                    borderRadius: AppRadius.medium,
                  ),
                  child: SvgPicture.asset(
                    AppAssets.shoppingIcon,
                    colorFilter: ColorFilter.mode(AppColors.primaryColor(context), BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'buying_for_business'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'open_business_account_desc'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.tertiaryColor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  'order_now'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.primaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4.0),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.primaryColor(context),
                  size: 14.0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
