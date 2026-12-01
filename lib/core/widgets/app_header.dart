import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/widgets/app_back_button.dart';

enum AppHeaderStyle {
  light,
  gradient,
  transparent,
}

class AppHeader extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? backButtonIcon;
  final List<Widget>? trailingActions;
  final Widget? trailingWidget;
  final Widget? bottomChild;
  final AppHeaderStyle style;
  final Color? backgroundColor;
  final Gradient? gradient;
  final String? patternAsset;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? boxShadow;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final AlignmentGeometry? titleAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;

  const AppHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.showBackButton = true,
    this.onBackPressed,
    this.backButtonIcon,
    this.trailingActions,
    this.trailingWidget,
    this.bottomChild,
    this.style = AppHeaderStyle.light,
    this.backgroundColor,
    this.gradient,
    this.patternAsset = AppAssets.pattern,
    this.height,
    this.padding,
    this.borderRadius,
    this.boxShadow,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.titleAlignment,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = context.screenPadding.top;
    final hasSubtitle = (subtitle != null && subtitle!.isNotEmpty) || subtitleWidget != null;

    BoxDecoration decoration;
    switch (style) {
      case AppHeaderStyle.gradient:
        decoration = BoxDecoration(
          gradient: gradient ??
              const LinearGradient(
                colors: [
                  Color(0xFF91292B),
                  Color(0xFFC74436),
                  Color(0xFFD46B60),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
          borderRadius: borderRadius ??
              const BorderRadius.vertical(
                bottom: Radius.circular(32.0),
              ),
        );
        break;
      case AppHeaderStyle.transparent:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: borderRadius,
        );
        break;
      case AppHeaderStyle.light:
        decoration = BoxDecoration(
          color: backgroundColor ?? AppColors.neutralBackgroundSurfaceColor(context),
          borderRadius: borderRadius ??
              const BorderRadius.vertical(
                bottom: Radius.circular(28.0),
              ),
          boxShadow: boxShadow ??
              [
                BoxShadow(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black.withValues(alpha: 0.2)
                      : Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0.0, 5.0),
                ),
              ],
        );
        break;
    }

    final defaultTitleStyle = style == AppHeaderStyle.gradient
        ? const TextStyle(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          )
        : Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
            color: Theme.of(context).colorScheme.onSurface,
          );

    final defaultSubtitleStyle = style == AppHeaderStyle.gradient
        ? TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13.0,
          )
        : TextStyle(
            fontSize: 13.0,
            color: AppColors.secondaryTextColor(context),
          );

    final effectivePadding = padding ??
        EdgeInsets.only(
          top: topPadding + (style == AppHeaderStyle.gradient ? 10.0 : 8.0),
          left: 16.0,
          right: 16.0,
          bottom: bottomChild != null ? 18.0 : (hasSubtitle ? 14.0 : 12.0),
        );

    final defaultBackButton = AppBackButton(
      onTap: onBackPressed,
      backgroundColor: style == AppHeaderStyle.gradient
          ? Colors.white.withValues(alpha: 0.2)
          : null,
      iconColor: style == AppHeaderStyle.gradient ? Colors.white : null,
    );

    final effectiveBackButton = backButtonIcon != null
        ? InkWell(
            onTap: onBackPressed ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
            borderRadius: BorderRadius.circular(20.0),
            child: backButtonIcon,
          )
        : defaultBackButton;

    Widget headerContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Header Row
        Row(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisAlignment: mainAxisAlignment,
          children: [
            if (showBackButton) ...[
              effectiveBackButton,
              const SizedBox(width: 10.0),
            ],
            // Title & Subtitle or Title Widget
            if (titleWidget != null)
              Expanded(child: titleWidget!)
            else if (title != null)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      style: titleTextStyle ?? defaultTitleStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitleWidget != null) ...[
                      const SizedBox(height: 2.0),
                      subtitleWidget!,
                    ] else if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2.0),
                      Text(
                        subtitle!,
                        style: subtitleTextStyle ?? defaultSubtitleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            if (trailingWidget != null) ...[
              trailingWidget!,
            ] else if (trailingActions != null && trailingActions!.isNotEmpty) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: trailingActions!,
              ),
            ],
          ],
        ),
        if (bottomChild != null) ...[
          const SizedBox(height: 12.0),
          bottomChild!,
        ],
      ],
    );

    if (titleAlignment != null) {
      headerContent = Container(
        alignment: titleAlignment,
        child: headerContent,
      );
    }

    final calculatedHeight = height ??
        (bottomChild == null && style == AppHeaderStyle.light
            ? topPadding + (hasSubtitle ? 73.0 : 64.0)
            : null);

    return Container(
      height: calculatedHeight,
      width: double.infinity,
      decoration: decoration,
      child: Stack(
        children: [
          if (style == AppHeaderStyle.gradient && patternAsset != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: borderRadius ??
                    const BorderRadius.vertical(
                      bottom: Radius.circular(32.0),
                    ),
                child: Image.asset(
                  patternAsset!,
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(0.08),
                ),
              ),
            ),
          Padding(
            padding: effectivePadding,
            child: headerContent,
          ),
        ],
      ),
    );
  }
}
