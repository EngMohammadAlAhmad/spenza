import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/features/addresses/domain/entities/address_entity.dart';

class AddressCard extends StatelessWidget {
  final AddressEntity address;
  final VoidCallback? onEditPressed;
  final VoidCallback? onDeletePressed;

  const AddressCard({
    super.key,
    required this.address,
    this.onEditPressed,
    this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12.0),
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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Info Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Default Badge
                  Row(
                    children: [
                      Text(
                        address.fullTitle,
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontWeight: .bold,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8.0),
                        Container(
                          padding: const .symmetric(
                            horizontal: 10.0,
                            vertical: 3.0,
                          ),
                          child: Text(
                            'default_badge'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontWeight: .bold,
                              color: AppColors.primaryColor(context),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6.0),

                  // Full Address Details Line
                  if (address.fullAddressLine.isNotEmpty)
                    Text(
                      address.fullAddressLine,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: AppColors.textBodyColor(context),
                      ),
                    ),
                  const SizedBox(height: 6.0),

                  // Phone Number
                  if (address.phone.isNotEmpty)
                    Text(
                      address.formattedPhone,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: AppColors.tertiaryColor(context),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12.0),

            // Actions (Edit & Delete)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onEditPressed,
                  child: SvgPicture.asset(AppAssets.editIcon),
                ),
                if (onDeletePressed != null) ...[
                  const SizedBox(height: 14.0),
                  InkWell(
                    onTap: onDeletePressed,
                    child: SvgPicture.asset(
                      AppAssets.removeIcon,
                      width: 20.0,
                      height: 20.0,
                      colorFilter: const ColorFilter.mode(
                        AppColors.error,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
