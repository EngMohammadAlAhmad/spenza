import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/features/orders/domain/entities/order_details_entity.dart';
import 'package:spenza/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:spenza/features/orders/presentation/bloc/orders_event.dart';
import 'package:spenza/features/orders/presentation/widgets/ripple_button_wrapper.dart';

class OrderDetailsPaymentCard extends StatelessWidget {
  final OrderDetailsEntity order;
  final NumberFormat formatter;

  const OrderDetailsPaymentCard({
    super.key,
    required this.order,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final method = order.paymentMethod.toLowerCase();
    final status = order.paymentStatus.toLowerCase();
    final isBankTransfer = method.contains('bank') ||
        method.contains('transfer') ||
        method == 'bank_transfer';
    final isPending = status == 'pending';
    final isRejected = status == 'rejected' || status.contains('reject');
    final orderStatus = order.status.toLowerCase();
    final isOrderCancelled = orderStatus.contains('cancel') ||
        orderStatus.contains('fail') ||
        orderStatus.contains('reject') ||
        order.statusLabel.contains('ملغ') ||
        order.statusLabel.contains('إلغاء');
    final showUploadButton = !isOrderCancelled &&
        order.canUploadReceipt &&
        ((isBankTransfer && isPending) || isRejected);
    final paymentStatusStyle = _getPaymentStatusStyle(context, order);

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'payment_title'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .bold,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: AppColors.neutralBorderDefaultColor(context),
                      borderRadius: AppRadius.extra2Large,
                    ),
                    child: Text(
                      order.paymentMethodLabel.isNotEmpty
                          ? order.paymentMethodLabel
                          : 'pay_on_delivery'.tr(),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: .bold,
                        color: AppColors.textBodyColor(context),
                      ),
                    ),
                  ),
                  if (order.paymentStatusLabel.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: Container(
                        width: 4.0,
                        height: 4.0,
                        decoration: const BoxDecoration(
                          color: AppColors.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: paymentStatusStyle.backgroundColor,
                        borderRadius: AppRadius.extra2Large,
                      ),
                      child: Text(
                        order.paymentStatusLabel,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: .bold,
                          color: paymentStatusStyle.textColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            order.paymentMethod == 'cash_on_delivery'
                ? '${order.paymentMethodLabel} · ${'prepare_amount_for_courier'.tr(args: ['${formatter.format(order.total)} ${'sp_currency'.tr()}'])}'
                : order.paymentMethodLabel,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: AppColors.textBodyColor(context),
            ),
          ),
          if (isRejected) ...[
            const SizedBox(height: 12.0),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: AppColors.alert.withValues(alpha: 0.1),
                borderRadius: AppRadius.medium,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.cancel_outlined,
                        size: 18.0,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        '${'payment_status_prefix'.tr()}${order.paymentStatusLabel.isNotEmpty ? order.paymentStatusLabel : "rejection_reason_prefix".tr()}',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: .bold,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  if (order.rejectionReason != null &&
                      order.rejectionReason!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6.0),
                    Text(
                      '${'rejection_reason_prefix'.tr()}${order.rejectionReason}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: .bold,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (showUploadButton) ...[
            const SizedBox(height: 14.0),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12.0),
            RippleButtonWrapper(
              maxOpacity: 1.0,
              builder: (context, animatedColor) {
                return CustomButton(
                  text: 'upload_receipt_button'.tr(),
                  isOutlined: true,
                  height: 48.0,
                  textColor: animatedColor,
                  icon: Icon(
                    Icons.file_upload_outlined,
                    color: animatedColor,
                    size: 20.0,
                  ),
                  onPressed: () {
                    context.push(
                      RoutePaths.bankTransferReceipt,
                      extra: {
                        'orderNumber': order.orderNumber,
                        'totalAmount': order.total,
                      },
                    ).then((uploaded) {
                      if (uploaded == true && context.mounted) {
                        context.read<OrdersBloc>().add(GetOrderDetailsEvent(order.orderNumber));
                      }
                    });
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  _StatusStyle _getPaymentStatusStyle(BuildContext context, OrderDetailsEntity order) {
    final status = order.paymentStatus.toLowerCase();
    final label = order.paymentStatusLabel;

    if (status == 'paid' ||
        status == 'completed' ||
        label.contains('تم الدفع') ||
        label.contains('مدفوع') ||
        label.contains('مكتمل')) {
      return _StatusStyle(
        backgroundColor: AppColors.successLight.withValues(alpha: 0.2),
        textColor: AppColors.successLight,
      );
    } else if (order.needsPaymentReview ||
        status.contains('review') ||
        status == 'pending' ||
        label.contains('مراجعة') ||
        label.contains('انتظار') ||
        label.contains('تأكيد')) {
      return _StatusStyle(
        backgroundColor: AppColors.warningLight.withValues(alpha: 0.2),
        textColor: AppColors.warningLight,
      );
    } else if (status.contains('fail') ||
        status.contains('cancel') ||
        status == 'unpaid' ||
        status == 'rejected' ||
        status.contains('reject') ||
        label.contains('فشل') ||
        label.contains('ملغى') ||
        label.contains('مرفوض') ||
        label.contains('غير')) {
      return _StatusStyle(
        backgroundColor: const Color(0xFFFEE2E2),
        textColor: const Color(0xFFDC2626),
      );
    }

    return _StatusStyle(
      backgroundColor: const Color(0xFFF3F4F6),
      textColor: const Color(0xFF6B7280),
    );
  }
}

class _StatusStyle {
  final Color backgroundColor;
  final Color textColor;

  _StatusStyle({
    required this.backgroundColor,
    required this.textColor,
  });
}
