import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/orders/domain/entities/order_response_entity.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderResponseEntity order;

  const OrderSuccessScreen({
    super.key,
    required this.order,
  });

  void _copyOrderNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: order.orderNumber));
    SnackbarService.showSuccess(context, message: 'copied_order_number'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0');
    final isTabletLandscape = context.isTabletLandscape;

    Widget buildOrderInfoCard() {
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
          children: [
            // Order Number Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'order_number'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                GestureDetector(
                  onTap: () => _copyOrderNumber(context),
                  child: Row(
                    spacing: 4.0,
                    children: [
                      Text(
                        order.orderNumber,
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontWeight: .w800,
                        ),
                      ),
                      SvgPicture.asset(
                        AppAssets.copyIcon,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Order Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'order_status'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.tertiaryColor(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.thirdAccentColor(context),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Text(
                    order.statusLabel,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontWeight: .bold,
                      color: AppColors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Payment Method Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'payment_title'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.tertiaryColor(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.neutralBorderDefaultColor(context),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Text(
                    order.paymentMethodLabel,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontWeight: .bold,
                      color: AppColors.textBodyColor(context),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(height: 1, color: AppColors.neutralBorderDefaultColor(context)),
            ),

            // Total Amount Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'total'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                Text(
                  '${formatter.format(order.totalAmount)} ${'sp_currency'.tr()}',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Delivery Address Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'deliver_to'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                Text(
                  order.deliveryAddress.isNotEmpty ? order.deliveryAddress : '',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Expected Delivery Time Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'expected_time'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                Text(
                  order.expectedDelivery,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget buildPreparationNoticeBanner() {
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
                    'prepare_cash'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: .bold,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'prepare_cash_desc'.tr(),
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

    Widget bodyContent;

    if (isTabletLandscape) {
      bodyContent = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // First Child: Order Info Card (Right side in RTL)
          Expanded(
            flex: 1,
            child: buildOrderInfoCard(),
          ),
          const SizedBox(width: 20.0),

          // Second Child: Preparation Notice Banner (Left side in RTL)
          Expanded(
            flex: 1,
            child: buildPreparationNoticeBanner(),
          ),
        ],
      );
    } else {
      bodyContent = Column(
        children: [
          buildOrderInfoCard(),
          const SizedBox(height: 16.0),
          buildPreparationNoticeBanner(),
        ],
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(RoutePaths.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
        body: Column(
          children: [
            // 1. Top Red Gradient Header Banner
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF91292B),
                    Color(0xFFC74436),
                    Color(0xFFD46B60),
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32.0),
                ),
              ),
              child: Stack(
                children: [
                  // Pattern overlay
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(32.0),
                      ),
                      child: Image.asset(
                        AppAssets.pattern,
                        fit: BoxFit.cover,
                        opacity: const AlwaysStoppedAnimation(0.08),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & Checkmark Badge Row
                          Row(
                            spacing: 20.0,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 64.0,
                                height: 64.0,
                                decoration: BoxDecoration(
                                  color: AppColors.neutralBackgroundSurfaceColor(context),
                                  borderRadius: AppRadius.large,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primary500,
                                  size: 30.0,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'order_received'.tr(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6.0),
                                  Text(
                                    'preparing_order'.tr(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.0,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20.0),

                          // Points Earned Translucent Banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 10.0,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.neutralBackgroundSurfaceColor(context).withValues(alpha: 0.2),
                              borderRadius: AppRadius.upMedium,
                            ),
                            child: Row(
                              children: [
                                AppIconContainer(
                                  iconPath: AppAssets.iconSmall,
                                  size: 30.0,
                                  iconSize: 18.0,
                                  isCircle: true,
                                  applyIconColor: false,
                                ),
                                const SizedBox(width: 8.0),
                                Expanded(
                                  child: Text(
                                    'earn_points_on_delivery'.tr(args: ['${order.pointsEarned}']),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Scrollable Order Info Details Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 24.0),
                child: bodyContent,
              ),
            ),

            // 3. Bottom Sticky Action Buttons
            AppBottomContainer(
              maxContentWidth: 550.0,
              backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                spacing: 12.0,
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'track_your_order'.tr(),
                      height: 48.0,
                      onPressed: () {
                        context.push(
                          RoutePaths.orderDetails,
                          extra: {
                            'orderNumber': order.orderNumber,
                            'isFromSuccess': true,
                          },
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: CustomButton(
                      text: 'continue_shopping'.tr(),
                      isOutlined: true,
                      height: 48.0,
                      onPressed: () {
                        context.go(RoutePaths.home);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
