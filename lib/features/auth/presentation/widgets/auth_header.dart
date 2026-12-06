import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/widgets/app_header.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';

class AuthHeaderWidget extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const AuthHeaderWidget({
    super.key,
    this.showBackButton = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      showBackButton: showBackButton,
      onBackPressed: onBack,
      style: AppHeaderStyle.transparent,
      backButtonIcon: AppIconContainer(
        iconPath: AppAssets.backButton,
        backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
        isCircle: true,
        border: .all(color: AppColors.primaryStrongColor(context)),
        iconColor: AppColors.primaryColor(context),
      ),
      titleWidget: Center(
        child: SvgPicture.asset(AppAssets.slogan),
      ),
      trailingWidget: const SizedBox(width: 40.0),
      padding: EdgeInsets.only(
        top: context.screenPadding.top + 25.0,
        left: 20.0,
        right: 20.0,
      ),
    );
  }
}
