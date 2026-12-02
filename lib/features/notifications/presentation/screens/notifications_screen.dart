import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/widgets/app_header.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
      body: Column(
        children: [
          // Header
          AppHeader(
            title: 'notifications'.tr(),
            onBackPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(RoutePaths.home);
              }
            },
            backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
          ),
          Expanded(
            child: Center(
              child: Text('no_notifications_yet'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
