import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/services/share_service.dart';
import 'package:spenza/core/shared/entities/product_entity.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/injection_locator.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/features/favorites/presentation/blocs/favorites_bloc/favorites_bloc.dart';
import 'package:spenza/features/favorites/presentation/blocs/favorites_bloc/favorites_event.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_back_button.dart';
import 'package:spenza/core/widgets/app_icon_placeholder.dart';
import 'package:spenza/core/widgets/favorite_button.dart';
import 'package:spenza/core/widgets/shimmer_placeholder.dart';

enum GalleryItemType { image, video, model3d }

class GalleryItem {
  final String? url;
  final GalleryItemType type;

  const GalleryItem({this.url, required this.type});
}

class ProductImageGallery extends StatefulWidget {
  final ProductEntity product;
  final String? mainImage;
  final List<String> images;
  final List<String> sideImages;
  final String? video;
  final String? model3d;
  final Widget? child;
  final bool isTabletLandscape;
  final EdgeInsets? thumbnailPadding;

  const ProductImageGallery({
    super.key,
    required this.product,
    this.mainImage,
    required this.images,
    this.sideImages = const [],
    this.video,
    this.model3d,
    this.child,
    this.isTabletLandscape = false,
    this.thumbnailPadding,
  });

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  int _currentIndex = 0;
  late List<GalleryItem> _allMedia;

  @override
  void initState() {
    super.initState();
    _prepareMedia();
  }

  @override
  void didUpdateWidget(ProductImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images != widget.images ||
        oldWidget.mainImage != widget.mainImage ||
        oldWidget.product != widget.product) {
      _prepareMedia();
    }
  }

  void _shareProduct() {
    sl<ShareService>().shareProduct(
      productId: widget.product.id,
      title: widget.product.title,
    );
  }

  void _prepareMedia() {
    final media = <GalleryItem>[];

    // Build image items list strictly from the "gallery" parameter (widget.images)
    final imageList = List<String>.from(widget.images);

    // Determine main image URL (from widget.mainImage or widget.product.photo)
    final mainImageUrl = (widget.mainImage != null && widget.mainImage!.isNotEmpty)
        ? widget.mainImage
        : (widget.product.photo != null && widget.product.photo!.isNotEmpty
            ? widget.product.photo
            : null);

    if (mainImageUrl != null && mainImageUrl.isNotEmpty) {
      final existingIndex = imageList.indexOf(mainImageUrl);
      if (existingIndex > 0) {
        // Move mainImage to index 0 so it is viewed first in the gallery viewer
        imageList.removeAt(existingIndex);
        imageList.insert(0, mainImageUrl);
      } else if (existingIndex == -1) {
        // Insert mainImage at index 0 if not present in gallery
        imageList.insert(0, mainImageUrl);
      }
    }

    // Add gallery images to media list
    for (var img in imageList) {
      if (img.isNotEmpty) {
        media.add(GalleryItem(url: img, type: GalleryItemType.image));
      }
    }

    // Add video and 3D model if present
    if (widget.video != null && widget.video!.isNotEmpty) {
      media.add(GalleryItem(url: widget.video, type: GalleryItemType.video));
    }
    if (widget.model3d != null && widget.model3d!.isNotEmpty) {
      media.add(GalleryItem(url: widget.model3d, type: GalleryItemType.model3d));
    }

    // Fallback placeholders if completely empty
    if (media.isEmpty) {
      media.add(const GalleryItem(type: GalleryItemType.image));
      media.add(const GalleryItem(type: GalleryItemType.image));
      media.add(const GalleryItem(type: GalleryItemType.video));
      media.add(const GalleryItem(type: GalleryItemType.model3d));
    }

    _allMedia = media;
    _currentIndex = 0;
  }

  double _calculateRowHeight(EdgeInsets padding) {
    const double itemHeight = 60.0;
    const double selectedScale = 1.08;
    const double shadowBuffer = 8.0;
    return (itemHeight * selectedScale) + padding.top + padding.bottom + shadowBuffer;
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _allMedia[_currentIndex];
    final isTablet = widget.isTabletLandscape || context.isTabletLandscape;
    final padding = widget.thumbnailPadding ?? const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0);
    final thumbnailRowHeight = _calculateRowHeight(padding);

    if (isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tablet Main Image Container
          Container(
            height: 400.0,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.containerBoxBackgroundColor(context),
              borderRadius: AppRadius.overMedium,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20.0,
                  offset: const Offset(0.0, 10.0),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: AppRadius.overMedium,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<int>(_currentIndex),
                        child: _buildMainContent(currentItem),
                      ),
                    ),
                  ),
                  // Top Edge Vignette
                  Positioned(
                    top: 0.0,
                    left: 0.0,
                    right: 0.0,
                    height: 80.0,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.30),
                              Colors.black.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Controls (Back, Share, Favorite)
                  Positioned(
                    top: 16.0,
                    left: 16.0,
                    right: 16.0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppBackButton(
                          backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                          withShadow: true,
                        )
                            .animate()
                            .fadeIn(duration: 650.ms, delay: 200.ms)
                            .scale(
                          begin: const Offset(0.4, 0.4),
                          duration: 750.ms,
                          curve: Curves.easeOutBack,
                        ),
                        Row(
                          children: [
                            AppIconContainer(
                              iconPath: AppAssets.shareIcon,
                              isCircle: true,
                              size: 44.0,
                              iconColor: AppColors.textBodyColor(context),
                              backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                              onPressed: _shareProduct,
                            )
                                .animate()
                                .fadeIn(duration: 650.ms, delay: 350.ms)
                                .scale(
                              begin: const Offset(0.4, 0.4),
                              duration: 750.ms,
                              curve: Curves.easeOutBack,
                            ),
                            const SizedBox(width: 12),
                            BlocBuilder<FavoritesBloc, BaseState<List<ProductEntity>>>(
                              builder: (context, state) {
                                final isFavorite = state.data?.any((p) => p.id == widget.product.id) ?? false;
                                return FavoriteButton(
                                  initialFavorite: isFavorite,
                                  onFavoriteChanged: (isFav) {
                                    context.read<FavoritesBloc>().add(ToggleFavoriteEvent(widget.product));
                                  },
                                );
                              },
                            )
                                .animate()
                                .fadeIn(duration: 650.ms, delay: 500.ms)
                                .scale(
                              begin: const Offset(0.4, 0.4),
                              duration: 750.ms,
                              curve: Curves.easeOutBack,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Page Counter Pill Badge (1/6)
                  if (_allMedia.length > 1)
                    Positioned(
                      bottom: 16.0,
                      left: 16.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Row(
                          spacing: 7.0,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(AppAssets.imagesIcon),
                            Text(
                              '${_currentIndex + 1}/${_allMedia.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.0,
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 300.ms),
                    ),
                  // Save Discount Badge
                  if (widget.product.discountPercentage > 0)
                    Positioned(
                      bottom: 16.0,
                      right: 16.0,
                      child: Container(
                        padding: const .symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadius.large,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 10.0,
                              offset: const Offset(0.0, 4.0),
                            ),
                          ],
                        ),
                        child: Text(
                          'save_amount'.tr(args: [
                            (widget.product.price - widget.product.discountedPrice).toStringAsFixed(0),
                            'sp_currency'.tr()
                          ]),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 500.ms, duration: 650.ms)
                          .scale(begin: const Offset(0.4, 0.4), duration: 750.ms, curve: Curves.easeOutBack),
                    ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 800.ms)
              .scale(
            begin: const Offset(0.95, 0.95),
            duration: 800.ms,
            curve: Curves.easeOutCubic,
          ),

          const SizedBox(height: 16.0),

          // Media Row (Thumbnails/Icons)
          SizedBox(
            height: thumbnailRowHeight,
            child: ListView.separated(
              clipBehavior: Clip.none,
              padding: padding,
              scrollDirection: Axis.horizontal,
              itemCount: _allMedia.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10.0),
              itemBuilder: (context, index) {
                final item = _allMedia[index];
                final isSelected = _currentIndex == index;
                return Center(
                  child: AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        width: 60.0,
                        height: 60.0,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.secondary.withValues(alpha: 0.1) : Colors.white,
                          borderRadius: AppRadius.large,
                          border: Border.all(
                            color: isSelected ? AppColors.secondary : AppColors.fillColor,
                            width: isSelected ? 2.5 : 1.5,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: AppColors.secondary.withValues(alpha: 0.25),
                              blurRadius: 10.0,
                              offset: const Offset(0.0, 4.0),
                            )
                          ] : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 4.0,
                              offset: const Offset(0.0, 2.0),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (item.type == GalleryItemType.image && item.url != null)
                              ClipRRect(
                                borderRadius: AppRadius.upMedium,
                                child: CachedNetworkImage(
                                  imageUrl: item.url!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              )
                            else
                              _buildThumbnailIcon(item.type, isSelected),
                            if (item.type == GalleryItemType.model3d)
                              const Icon(Icons.view_in_ar_rounded, color: Colors.white, size: 24),
                          ],
                        ),
                      ),
                    ),
                  ).animate()
                      .fadeIn(delay: (350 + index * 120).ms, duration: 700.ms)
                      .scale(
                    begin: const Offset(0.5, 0.5),
                    duration: 700.ms,
                    curve: Curves.easeOutBack,
                  ),
                );
              },
            ),
          ),
          if (widget.child != null) ...[
            const SizedBox(height: 12.0),
            widget.child!,
          ],
        ],
      );
    }

    return Column(
      children: [
        // Main Image Container (Flat bottom edge)
        Container(
          height: 340.0,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.containerBoxBackgroundColor(context),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 20.0,
                offset: const Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Main Content & Top Edge Shading (Vignette)
              Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<int>(_currentIndex),
                        child: _buildMainContent(currentItem),
                      ),
                    ),
                  ),
                  // Top Edge Shading / Vignette Overlay
                  Positioned(
                    top: 0.0,
                    left: 0.0,
                    right: 0.0,
                    height: context.height * 0.15,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.30),
                              Colors.black.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Controls (Back, Share, Favorite)
              Positioned(
                top: context.screenPadding.top + 16,
                left: 16.0,
                right: 16.0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppBackButton(
                      withShadow: true,
                      backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                    )
                        .animate()
                        .fadeIn(duration: 650.ms, delay: 200.ms)
                        .scale(
                      begin: const Offset(0.4, 0.4),
                      duration: 750.ms,
                      curve: Curves.easeOutBack,
                    ),
                    Row(
                      children: [
                        AppIconContainer(
                          iconPath: AppAssets.shareIcon,
                          onPressed: _shareProduct,
                          isCircle: true,
                          size: 44.0,
                          iconColor: AppColors.textBodyColor(context),
                          backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                        )
                            .animate()
                            .fadeIn(duration: 650.ms, delay: 350.ms)
                            .scale(
                          begin: const Offset(0.4, 0.4),
                          duration: 750.ms,
                          curve: Curves.easeOutBack,
                        ),
                        const SizedBox(width: 12),
                        BlocBuilder<FavoritesBloc, BaseState<List<ProductEntity>>>(
                          builder: (context, state) {
                            final isFavorite = state.data?.any((p) => p.id == widget.product.id) ?? false;
                            return FavoriteButton(
                              initialFavorite: isFavorite,
                              onFavoriteChanged: (isFav) {
                                context.read<FavoritesBloc>().add(ToggleFavoriteEvent(widget.product));
                              },
                              size: 44.0,
                              iconSize: 22.0,
                            );
                          },
                        )
                            .animate()
                            .fadeIn(duration: 650.ms, delay: 500.ms)
                            .scale(
                          begin: const Offset(0.4, 0.4),
                          duration: 750.ms,
                          curve: Curves.easeOutBack,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Page Counter Pill Badge (1/6)
              if (_allMedia.length > 1)
                Positioned(
                  bottom: 44.0,
                  left: 16.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Row(
                      spacing: 7.0,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(AppAssets.imagesIcon),
                        Text(
                          '${_currentIndex + 1}/${_allMedia.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.0,
                          ),
                        ),

                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 300.ms),
                ),

              // Save Discount Badge
              if (widget.product.discountPercentage > 0)
                Positioned(
                  bottom: 44.0,
                  right: 16.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppRadius.large,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0.0, 4.0),
                        ),
                      ],
                    ),
                    child: Text(
                      'save_amount'.tr(args: [
                        (widget.product.price - widget.product.discountedPrice).toStringAsFixed(0),
                        'sp_currency'.tr()
                      ]),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 650.ms)
                      .scale(begin: const Offset(0.4, 0.4), duration: 750.ms, curve: Curves.easeOutBack),
                ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 800.ms)
            .scale(
          begin: const Offset(0.95, 0.95),
          duration: 800.ms,
          curve: Curves.easeOutCubic,
        ),

        // Overlapping Details Card with Top Corners Radius overlaying above the image
        Transform.translate(
          offset: const Offset(0.0, -28.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.neutralBackgroundCanvasColor(context),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28.0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20.0),
                // Media Row (Thumbnails/Icons)
                SizedBox(
                  height: thumbnailRowHeight,
                  child: ListView.separated(
                    clipBehavior: Clip.none,
                    padding: padding,
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: _allMedia.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10.0),
                    itemBuilder: (context, index) {
                      final item = _allMedia[index];
                      final isSelected = _currentIndex == index;
                      return Center(
                        child: AnimatedScale(
                          scale: isSelected ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutBack,
                          child: GestureDetector(
                            onTap: () => setState(() => _currentIndex = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              width: 60.0,
                              height: 60.0,
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.secondaryTintColor(context) : AppColors.neutralBackgroundSurfaceColor(context),
                                borderRadius: AppRadius.large,
                                border: isSelected ? Border.all(
                                  color: AppColors.secondaryColor(context),
                                  width: 1.0,
                                ) : null,
                                boxShadow: isSelected ? [
                                  BoxShadow(
                                    color: AppColors.secondary.withValues(alpha: 0.25),
                                    blurRadius: 10.0,
                                    offset: const Offset(0.0, 4.0),
                                  )
                                ] : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 4.0,
                                    offset: const Offset(0.0, 2.0),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (item.type == GalleryItemType.image && item.url != null)
                                    ClipRRect(
                                      borderRadius: AppRadius.upMedium,
                                      child: CachedNetworkImage(
                                        imageUrl: item.url!,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    )
                                  else
                                    _buildThumbnailIcon(item.type, isSelected),
                                  if (item.type == GalleryItemType.model3d)
                                    const Icon(Icons.view_in_ar_rounded, color: Colors.white, size: 24),
                                ],
                              ),
                            ),
                          ),
                        ).animate()
                            .fadeIn(delay: (350 + index * 120).ms, duration: 700.ms)
                            .scale(
                          begin: const Offset(0.5, 0.5),
                          duration: 700.ms,
                          curve: Curves.easeOutBack,
                        ),
                      );
                    },
                  ),
                ),
                if (widget.child != null) ...[
                  const SizedBox(height: 12.0),
                  widget.child!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent(GalleryItem item) {
    if (item.type == GalleryItemType.image) {
      return item.url != null ? CachedNetworkImage(
        imageUrl: item.url!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => const ShimmerPlaceholder(
          width: double.infinity,
          height: double.infinity,
        ),
        errorWidget: (context, url, error) => const AppIconPlaceholder(size: 150),
      ) : const AppIconPlaceholder(size: 150);
    } else if (item.type == GalleryItemType.video) {
      return Container(
        color: AppColors.containerBoxBackgroundColor(context),
        child: Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Icon(Icons.play_circle_outline_rounded, size: 80.0, color: AppColors.secondaryColor(context))
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scaleXY(begin: 1.0, end: 1.1, duration: 1500.ms, curve: Curves.easeInOut),
              const SizedBox(height: 12.0),
              Text(
                'play_video'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.secondaryColor(context),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
        color: AppColors.containerBoxBackgroundColor(context),
        child: Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Icon(Icons.view_in_ar_rounded, size: 80.0, color: AppColors.secondaryColor(context))
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scaleXY(begin: 1.0, end: 1.1, duration: 1500.ms, curve: Curves.easeInOut)
                  .shimmer(delay: 1000.ms, duration: 2000.ms),
              const SizedBox(height: 12.0),
              Text(
                'view_3d'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.secondaryColor(context),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildThumbnailIcon(GalleryItemType type, bool isSelected) {
    IconData iconData;
    switch (type) {
      case GalleryItemType.image:
        iconData = Icons.image_outlined;
        break;
      case GalleryItemType.video:
        iconData = Icons.play_circle_fill;
        break;
      case GalleryItemType.model3d:
        iconData = Icons.view_in_ar_rounded;
        break;
    }
    return Icon(
      iconData,
      color: isSelected ? AppColors.secondaryColor(context) : AppColors.textBodyColor(context),
      size: 32.0,
    ).animate(target: isSelected ? 1 : 0).scaleXY(begin: 1.0, end: 1.15, duration: 300.ms, curve: Curves.easeOutBack);
  }
}
