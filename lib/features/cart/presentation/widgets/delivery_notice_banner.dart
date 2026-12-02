import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/features/addresses/domain/entities/address_entity.dart';

class DeliveryNoticeBanner extends StatelessWidget {
  final AddressEntity? selectedAddress;

  const DeliveryNoticeBanner({
    super.key,
    this.selectedAddress,
  });

  @override
  Widget build(BuildContext context) {
    final cityName = selectedAddress?.cityName.isNotEmpty == true
        ? selectedAddress!.cityName
        : 'Damascus';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.thirdAccentColor(context),
        borderRadius: AppRadius.upMedium,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.blue,
            size: 22.0,
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'delivery_to_city'.tr(args: [cityName]),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'delivery_notice_desc'.tr(),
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
