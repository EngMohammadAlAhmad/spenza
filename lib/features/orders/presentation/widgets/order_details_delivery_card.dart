import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/features/orders/domain/entities/order_details_entity.dart';

class OrderDetailsDeliveryCard extends StatelessWidget {
  final OrderDetailsEntity order;

  const OrderDetailsDeliveryCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final addr = order.deliveryAddress;
    final del = order.delivery;

    final addressTitle = addr != null && addr.label.isNotEmpty
        ? '${addr.label} · ${addr.area.isNotEmpty ? addr.area : addr.cityName}، ${addr.countryName}'
        : '${'home_label'.tr()} · ${order.cityName}، ${order.countryName}';

    final addressDetails = addr != null && addr.line.isNotEmpty
        ? '${addr.line} · ${addr.phone}'
        : order.address;

    final deliveryInfo = del != null && del.methodLabel.isNotEmpty
        ? '${del.methodLabel} · ${del.etaLabel}'
        : '${order.deliveryMethodLabel} · ${'within_48_hours'.tr()}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.upMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8.0,
            offset: const Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'deliver_to_title'.tr(),
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: .bold,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            addressTitle,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: .bold,
            ),
          ),
          if (addressDetails.isNotEmpty) ...[
            const SizedBox(height: 4.0),
            Text(
              addressDetails,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: AppColors.tertiaryColor(context),
              ),
            ),
          ],
          const SizedBox(height: 6.0),
          Text(
            deliveryInfo,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppColors.tertiaryColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
