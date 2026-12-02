import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';

class Step3PaymentSummaryCard extends StatelessWidget {
  final String paymentMethod; // 'cash', 'bank', 'paymera'
  final VoidCallback onEditPressed;

  const Step3PaymentSummaryCard({
    super.key,
    required this.paymentMethod,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'cash_on_delivery_title'.tr();
    String subtitle = 'cash_on_delivery_summary_desc'.tr();

    if (paymentMethod == 'bank') {
      title = 'bank_transfer_title'.tr();
      subtitle = 'bank_transfer_desc'.tr();
    } else if (paymentMethod == 'paymera') {
      title = 'paymera_title'.tr();
      subtitle = 'electronic_payment_desc'.tr();
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.upMedium,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  AppIconContainer(
                    iconPath: AppAssets.cashIcon,
                    size: 32.0,
                    iconSize: 18.0,
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    'payment_title'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: .bold,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onEditPressed,
                child: Row(
                  children: [
                    SvgPicture.asset(
                      AppAssets.editIcon,
                      colorFilter: ColorFilter.mode(AppColors.primaryColor(context), BlendMode.srcIn),
                      height: 16.0,
                      width: 16.0,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      'edit'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: .bold,
                        color: AppColors.primaryColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          // Payment Title
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: .bold,
            ),
          ),
          const SizedBox(height: 4.0),

          // Payment Subtitle
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColors.tertiaryColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
