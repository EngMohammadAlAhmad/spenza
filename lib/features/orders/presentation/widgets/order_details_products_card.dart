import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/features/orders/domain/entities/order_details_entity.dart';

class OrderDetailsProductsCard extends StatelessWidget {
  final OrderDetailsEntity order;
  final NumberFormat formatter;

  const OrderDetailsProductsCard({
    super.key,
    required this.order,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final deliveryFee = order.totals?.deliveryFee ?? order.delivery?.fee ?? 0;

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
        spacing: 10.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'products_count_title'.tr(args: ['${order.items.isNotEmpty ? order.items.length : order.itemsCount}']),
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: .bold,
            ),
          ),

          // Items List
          if (order.items.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: order.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12.0),
              itemBuilder: (context, index) {
                final item = order.items[index];
                return Row(
                  children: [
                    // Product Image Thumbnail
                    ClipRRect(
                      borderRadius: AppRadius.small,
                      child: item.productImage != null && item.productImage!.isNotEmpty
                          ? Image.network(
                              item.productImage!,
                              width: 44.0,
                              height: 44.0,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _buildItemPlaceholder(),
                            )
                          : _buildItemPlaceholder(),
                    ),
                    const SizedBox(width: 12.0),

                    // Details Column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontWeight: .bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            item.variantLabel.isNotEmpty
                                ? '${item.variantLabel} × ${item.quantity}'
                                : '${item.unitName} × ${item.quantity}',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: AppColors.tertiaryColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8.0),

                    // Price
                    Text(
                      '${formatter.format(item.lineTotal)} ${'sp_currency'.tr()}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: .bold,
                      ),
                    ),
                  ],
                );
              },
            ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(height: 1, color:  AppColors.neutralBorderDefaultColor(context)),
          ),

          // Subtotals & Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'delivery_title'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.textBodyColor(context),
                ),
              ),
              Text(
                '${formatter.format(deliveryFee)} ${'sp_currency'.tr()}',
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .w800,
                ),
              ),
              Text(
                '${formatter.format(order.total)} ${'sp_currency'.tr()}',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: .w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemPlaceholder() {
    return AppIconContainer(
      iconPath: AppAssets.cartIcon,
      size: 44.0,
    );
  }
}
