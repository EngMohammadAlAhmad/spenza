import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';

/// Reusable pure UI widget for the image source picker bottom sheet.
/// Contains design and UI layout only with callbacks for interactions.
class ImageSourceBottomSheet extends StatelessWidget {
  final VoidCallback? onCameraTap;
  final VoidCallback? onGalleryTap;
  final VoidCallback? onCloseTap;
  final String? title;
  final String? subtitle;

  const ImageSourceBottomSheet({
    super.key,
    this.onCameraTap,
    this.onGalleryTap,
    this.onCloseTap,
    this.title,
    this.subtitle,
  });

  /// Helper to present the modal bottom sheet UI.
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    String? subtitle,
    required VoidCallback onCameraTap,
    required VoidCallback onGalleryTap,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ImageSourceBottomSheet(
        title: title,
        subtitle: subtitle,
        onCloseTap: () => Navigator.pop(ctx),
        onCameraTap: () {
          Navigator.pop(ctx);
          onCameraTap();
        },
        onGalleryTap: () {
          Navigator.pop(ctx);
          onGalleryTap();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundCanvasColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.0)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Drag Handle Bar
              Center(
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: AppColors.neutralBorderDefaultColor(context),
                    borderRadius: AppRadius.micro,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),

              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GestureDetector(
                  onTap: onCloseTap ?? () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 22.0,
                    color: AppColors.neutral700,
                  ),
                ),
              ),

              // Title Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title ?? 'upload_transfer_receipt'.tr(),
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontWeight: .bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                subtitle ?? 'grant_camera_gallery_permission'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.textBodyColor(context),
                ),
              ),

              // Option 1: Camera
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
                leading: AppIconContainer(
                  iconPath: AppAssets.cameraIcon,
                  size: 44.0,
                  backgroundColor: AppColors.cardBackgroundColor(context),
                ),
                title: Text(
                  'take_photo_camera'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: .bold,
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                subtitle: Text(
                  'take_photo_directly'.tr(),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: .bold,
                    color: AppColors.tertiaryColor(context),
                  ),
                ),
                onTap: onCameraTap,
              ),
              const Divider(height: 16.0, indent: 8.0, endIndent: 8.0),

              // Option 2: Gallery
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
                leading: AppIconContainer(
                  iconPath: AppAssets.galleryIcon,
                  size: 44.0,
                  backgroundColor: AppColors.cardBackgroundColor(context),
                ),
                title: Text(
                  'choose_from_gallery'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: .bold,
                    color: AppColors.textBodyColor(context),
                  ),
                ),
                subtitle: Text(
                  'choose_image_file'.tr(),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: .bold,
                    color: AppColors.tertiaryColor(context),
                  ),
                ),
                onTap: onGalleryTap,
              ),
              const SizedBox(height: 10.0),
            ],
          ),
        ),
      ),
    );
  }
}
