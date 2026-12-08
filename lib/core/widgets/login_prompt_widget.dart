import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/core/widgets/custom_button.dart';

/// A reusable widget displayed when an unauthenticated user attempts
/// to access features requiring login (e.g., Cart, Favorites, Orders).
class LoginPromptWidget extends StatelessWidget {
  /// Custom icon widget to display at the top.
  /// Takes precedence over [iconPath] and [iconData].
  final Widget? iconWidget;

  /// SVG or image asset path to display inside an [AppIconContainer].
  final String? iconPath;

  /// IconData to display inside an [Icon] widget.
  final IconData? iconData;

  /// Headline title text.
  final String title;

  /// Subtitle / description text.
  final String subtitle;

  /// Whether to display the "Browse store first" text button below the login button.
  final bool showBrowseStoreButton;

  /// Callback when the login button is pressed.
  /// Defaults to navigating to [RoutePaths.login].
  final VoidCallback? onLoginPressed;

  /// Callback when the "Browse store first" button is pressed.
  /// Defaults to navigating to [RoutePaths.home].
  final VoidCallback? onBrowseStorePressed;

  /// Custom text for the login button. Defaults to `'login'.tr()`.
  final String? loginButtonText;

  /// Custom text for the browse store button. Defaults to `'browse_store_first'.tr()`.
  final String? browseStoreButtonText;

  /// Optional prefix for animation Keys.
  final String? keyPrefix;

  const LoginPromptWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.iconWidget,
    this.iconPath,
    this.iconData,
    this.showBrowseStoreButton = false,
    this.onLoginPressed,
    this.onBrowseStorePressed,
    this.loginButtonText,
    this.browseStoreButtonText,
    this.keyPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final prefix = keyPrefix != null && keyPrefix!.isNotEmpty ? keyPrefix : 'login_prompt';

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          spacing: 15.0,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(context)
                .animate(key: ValueKey('${prefix}_icon'))
                .scale(duration: 600.ms, curve: Curves.easeOutBack),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimaryColor(context),
              ),
              textAlign: TextAlign.center,
            )
                .animate(key: ValueKey('${prefix}_title'))
                .fadeIn(delay: 200.ms)
                .slideY(begin: 0.2, end: 0),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppColors.tertiaryColor(context),
              ),
              textAlign: TextAlign.center,
            )
                .animate(key: ValueKey('${prefix}_desc'))
                .fadeIn(delay: 400.ms)
                .slideY(begin: 0.2, end: 0.0),
            CustomButton(
              text: loginButtonText ?? 'login'.tr(),
              onPressed: onLoginPressed ?? () => context.push(RoutePaths.login),
              icon: SvgPicture.asset(AppAssets.loginIcon),
              width: 200.0,
            )
                .animate(key: ValueKey('${prefix}_btn'))
                .fadeIn(delay: 600.ms)
                .scale(begin: const Offset(0.95, 0.95)),
            if (showBrowseStoreButton) ...[
              TextButton(
                onPressed: onBrowseStorePressed ??
                    () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(RoutePaths.home);
                      }
                    },
                child: Text(
                  browseStoreButtonText ?? 'browse_store_first'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: AppColors.tertiaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ).animate(key: ValueKey('${prefix}_browse')).fadeIn(delay: 800.ms),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    if (iconWidget != null) {
      return iconWidget!;
    }
    if (iconPath != null) {
      return AppIconContainer(
        iconPath: iconPath!,
        isCircle: true,
        size: 112.0,
        iconSize: 45.0,
        iconColor: AppColors.primaryColor(context),
        backgroundColor: AppColors.primaryTintColor(context),
      );
    }
    if (iconData != null) {
      return Icon(
        iconData,
        size: 96.0,
        color: AppColors.primaryTintColor(context),
      );
    }
    return const SizedBox.shrink();
  }
}
