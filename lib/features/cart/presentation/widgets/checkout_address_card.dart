import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/features/addresses/domain/entities/address_entity.dart';

class CheckoutAddressCard extends StatelessWidget {
  final AddressEntity address;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onEditSuccess;

  const CheckoutAddressCard({
    super.key,
    required this.address,
    required this.isSelected,
    required this.onTap,
    this.onEditSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.upMedium,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTintColor(context) : AppColors.neutralBackgroundSurfaceColor(context),
            borderRadius: AppRadius.upMedium,
            border: Border.all(
              color: isSelected ? AppColors.primary500 : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              if (!isSelected)
                const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selection Radio Indicator
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected ? AppColors.primary500 : AppColors.disabledLight,
                  size: 22.0,
                ),
              ),
              const SizedBox(width: 12.0),

              // Main Address Details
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

                    // Full Address Line
                    if (address.fullAddressLine.isNotEmpty)
                      Text(
                        address.fullAddressLine,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColors.textBodyColor(context),
                          height: 1.3,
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

              // Pencil Edit Icon
              InkWell(
                onTap: () async {
                  final result = await context.push(
                    RoutePaths.addAddress,
                    extra: address,
                  );
                  if (result == true) {
                    onEditSuccess?.call();
                  }
                },
                child: SvgPicture.asset(AppAssets.editIcon),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
