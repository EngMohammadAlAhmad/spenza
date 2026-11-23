import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/app_header.dart';
import 'package:spenza/core/widgets/app_rotating_preparing_icon.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';

enum _WholesaleStatusType { pending, approved, rejected }

class BusinessAccountStatusWidget extends StatelessWidget {
  final WholesaleRequestEntity request;
  final VoidCallback? onBackToAccountPressed;

  const BusinessAccountStatusWidget({
    super.key,
    required this.request,
    this.onBackToAccountPressed,
  });

  _WholesaleStatusType get _statusType {
    if (request.isPending) return _WholesaleStatusType.pending;
    final s = request.status.toLowerCase();
    if (s.contains('approve') || s.contains('accept') || s.contains('grant')) {
      return _WholesaleStatusType.approved;
    }
    if (s.contains('reject') || s.contains('cancel') || s.contains('decline')) {
      return _WholesaleStatusType.rejected;
    }
    return _WholesaleStatusType.pending;
  }

  String _formatDate(String dateStr, BuildContext context) {
    if (dateStr.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy', context.locale.languageCode).format(dateTime);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatRequestId(int id) {
    return 'UPG-${id.toString().padLeft(3, '0')}';
  }

  void _handleBack(BuildContext context) {
    if (onBackToAccountPressed != null) {
      onBackToAccountPressed!();
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.account);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(request.createdAt, context);
    final formattedId = _formatRequestId(request.id);
    final entityText = request.city.isNotEmpty
        ? '${request.companyName} • ${request.city}'
        : request.companyName;

    final statusType = _statusType;

    final Color badgeBgColor;
    final Color primaryColor;
    final Widget iconWidget;
    final String titleText;
    final String descriptionText;

    switch (statusType) {
      case _WholesaleStatusType.approved:
        badgeBgColor = const Color(0xFFECFDF5);
        primaryColor = const Color(0xFF15803D);
        iconWidget = Container(
          width: 76.0,
          height: 76.0,
          decoration: const BoxDecoration(
            color: Color(0xFFECFDF5),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF15803D),
            size: 38.0,
          ),
        );
        titleText = 'request_approved_title'.tr();
        descriptionText = 'request_approved_desc'.tr();
        break;

      case _WholesaleStatusType.rejected:
        badgeBgColor = const Color(0xFFFFF0F0);
        primaryColor = const Color(0xFFDC2626);
        iconWidget = Container(
          width: 76.0,
          height: 76.0,
          decoration: const BoxDecoration(
            color: Color(0xFFFFF0F0),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.close_rounded,
            color: Color(0xFFDC2626),
            size: 38.0,
          ),
        );
        titleText = 'request_rejected_title'.tr();
        descriptionText = (request.rejectionReason != null &&
                request.rejectionReason!.trim().isNotEmpty)
            ? request.rejectionReason!.trim()
            : 'request_rejected_desc'.tr();
        break;

      case _WholesaleStatusType.pending:
        badgeBgColor = const Color(0xFFFAF5E6);
        primaryColor = const Color(0xFF8B6B1B);
        iconWidget = Container(
          width: 76.0,
          height: 76.0,
          decoration: const BoxDecoration(
            color: Color(0xFFFAF5E6),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const AppRotatingPreparingIcon(
            iconPath: AppAssets.preparingIcon,
            width: 34.0,
            height: 34.0,
            colorFilter: ColorFilter.mode(
              Color(0xFF8B6B1B),
              BlendMode.srcIn,
            ),
          ),
        );
        titleText = 'request_under_review'.tr();
        descriptionText = 'review_contact_notice'.tr(args: [request.contactNumber]);
        break;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.neutralBackground,
        body: Column(
          children: [
            // Header
            AppHeader(
              title: 'business_account'.tr(),
              style: AppHeaderStyle.light,
              showBackButton: true,
              onBackPressed: () => _handleBack(context),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16.0),

                    // Main Status Icon Circle (Rotating Preparing Icon for Pending)
                    iconWidget,

                    const SizedBox(height: 20.0),

                    // Title
                    Text(
                      titleText,
                      style: const TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.neutral900,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10.0),

                    // Description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        descriptionText,
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 28.0),

                    // Details Card Container
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: AppRadius.large,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            label: 'request_number'.tr(),
                            valueWidget: Text(
                              formattedId,
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                                color: AppColors.neutral900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14.0),
                          _buildDetailRow(
                            label: 'entity'.tr(),
                            valueWidget: Text(
                              entityText,
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                                color: AppColors.neutral900,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (formattedDate.isNotEmpty) ...[
                            const SizedBox(height: 14.0),
                            _buildDetailRow(
                              label: 'submission_date'.tr(),
                              valueWidget: Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.neutral900,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14.0),
                          _buildDetailRow(
                            label: 'status'.tr(),
                            valueWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 5.0,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBgColor,
                                borderRadius: BorderRadius.circular(20.0),
                              ),
                              child: Text(
                                request.statusLabel,
                                style: TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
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
        bottomNavigationBar: AppBottomContainer(
          padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
          child: CustomButton(
            text: 'back_to_my_account'.tr(),
            height: 52.0,
            onPressed: () => _handleBack(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required Widget valueWidget,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        valueWidget,
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.0,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
