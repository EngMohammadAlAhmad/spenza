import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/widgets/app_back_button.dart';
import 'package:spenza/core/widgets/app_icon_container.dart';
import 'package:spenza/core/widgets/no_internet_widget.dart';
import 'package:spenza/core/widgets/general_error_widget.dart';
import 'package:spenza/core/widgets/shimmer_placeholder.dart';
import 'package:spenza/features/language/domain/entities/language_entity.dart';
import 'package:spenza/features/language/presentation/blocs/language_bloc.dart';
import 'package:spenza/features/products/domain/entities/product_details_entity.dart';
import 'package:spenza/features/products/presentation/blocs/product_details_bloc/product_details_bloc.dart';
import 'package:spenza/features/products/presentation/widgets/product_details_bottom_bar.dart';
import 'package:spenza/features/products/presentation/widgets/product_header_section.dart';
import 'package:spenza/features/products/presentation/widgets/product_image_gallery.dart';
import 'package:spenza/features/products/presentation/widgets/product_price_card.dart';
import 'package:spenza/features/products/presentation/widgets/product_quantity_selector.dart';
import 'package:spenza/features/products/presentation/widgets/product_ratings_section.dart';
import 'package:spenza/features/products/presentation/widgets/product_related_section.dart';
import 'package:spenza/features/products/presentation/widgets/product_selling_units_section.dart';
import 'package:spenza/features/products/presentation/widgets/product_specifications_card.dart';
import 'package:spenza/features/products/presentation/widgets/product_variant_options.dart';

class ProductDetailsScreen extends StatelessWidget {
  final int productId;
  final bool showRelated;
  final bool isFromCart;
  final int? oldUnitId;
  final int? oldVariantId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.showRelated = true,
    this.isFromCart = false,
    this.oldUnitId,
    this.oldVariantId,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint('=============== Product ID: $productId');

    return BlocListener<LanguageBloc, BaseState<LanguageEntity>>(
      listenWhen: (previous, current) =>
          previous.data?.code != current.data?.code,
      listener: (context, state) {
        context
            .read<ProductDetailsBloc>()
            .add(GetProductDetailsEvent(productId: productId));
      },
      child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          final data = state.dataState.data;

          return Scaffold(
            backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
            body: data != null
                ? _buildContent(context, state, data)
                : state.dataState.isError
                    ? (state.dataState.failure is OfflineFailure
                        ? NoInternetWidget(
                            onRetry: () => context
                                .read<ProductDetailsBloc>()
                                .add(GetProductDetailsEvent(productId: productId)),
                          )
                        : SafeArea(
                            child: GeneralErrorWidget(
                              message: state.dataState.errorMessage,
                              onRetry: () => context
                                  .read<ProductDetailsBloc>()
                                  .add(GetProductDetailsEvent(productId: productId)),
                            ),
                          ))
                    : _buildShimmerLoading(context),
            bottomNavigationBar: data != null
                ? ProductDetailsBottomBar(
                    state: state,
                    data: data,
                    isFromCart: isFromCart,
                    oldUnitId: oldUnitId,
                    oldVariantId: oldVariantId,
                    onAddToCart: () {
                      // Action for adding to cart
                    },
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ProductDetailsState state,
    ProductDetailsEntity data,
  ) {
    final product = data.product;
    final formatter = NumberFormat('#,##0');

    // Find matching variant
    ProductVariantEntity? selectedVariant;
    try {
      selectedVariant = product.variants.firstWhere(
        (v) => state.selectedOptions.values
            .every((valId) => v.selectionKey.contains(valId.toString())),
      );
    } catch (_) {
      selectedVariant =
          product.variants.isNotEmpty ? product.variants.first : null;
    }

    final isOutOfStock = selectedVariant != null
        ? !selectedVariant.inStock
        : !product.storage.inStock;
    final int maxQty = selectedVariant != null
        ? selectedVariant.qtyAvailable
        : product.storage.qtyAvailable;

    ProductUnitEntity? selectedUnit;
    try {
      selectedUnit = product.units.firstWhere((u) => u.id == state.selectedUnitId);
    } catch (_) {
      selectedUnit = product.units.isNotEmpty ? product.units.first : null;
    }
    final unitTitle = selectedUnit?.title ?? 'piece_unit'.tr();

    final num currentUnitPrice =
        (selectedUnit != null && selectedUnit.discountedPrice > 0)
            ? selectedUnit.discountedPrice
            : ((selectedUnit != null && selectedUnit.price > 0)
                ? selectedUnit.price
                : product.discountedPrice);
    final num originalUnitPrice =
        (selectedUnit != null && selectedUnit.price > 0)
            ? selectedUnit.price
            : product.price;
    final bool hasUnitDiscount = originalUnitPrice > currentUnitPrice;

    if (context.isTabletLandscape) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(32.0, 32.0, 32.0, 40.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              crossAxisAlignment: .start,
              children: [
                // Right Column (in RTL: Gallery + Description + Specifications)
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      ProductImageGallery(
                        product: product.toProductEntity(),
                        mainImage: product.mainImage,
                        images: product.gallery,
                        sideImages: product.sideImages,
                        video: product.video,
                        model3d: product.model3d,
                        isTabletLandscape: true,
                      ),
                      const SizedBox(height: 24.0),
                      Text(
                        'description'.tr(),
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ).animate().fadeIn(delay: 1200.ms, duration: 600.ms),
                      const SizedBox(height: 12.0),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ).animate().fadeIn(delay: 1280.ms, duration: 650.ms),
                      if (product.specifications.isNotEmpty) ...[
                        const SizedBox(height: 30.0),
                        Text(
                          'specifications'.tr(),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ).animate().fadeIn(delay: 1320.ms, duration: 600.ms),
                        const SizedBox(height: 12.0),
                        ProductSpecificationsCard(specifications: product.specifications)
                            .animate()
                            .fadeIn(delay: 1360.ms, duration: 650.ms)
                            .slideY(
                              begin: 0.05,
                              end: 0,
                              duration: 650.ms,
                              curve: Curves.easeOutCubic,
                            ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 24.0),

                // Left Column (in RTL: Header + Price + Units + Variants + Quantity + Ratings)
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductHeaderSection(
                        product: product,
                        isOutOfStock: isOutOfStock,
                      ),
                      const SizedBox(height: 20.0),
                      ProductPriceCard(
                        currentPrice: currentUnitPrice,
                        originalPrice: originalUnitPrice,
                        hasDiscount: hasUnitDiscount,
                        unitTitle: unitTitle,
                        formatter: formatter,
                      ).animate().fadeIn(delay: 600.ms, duration: 650.ms).slideY(
                        begin: 0.08,
                        end: 0,
                        duration: 650.ms,
                        curve: Curves.easeOutCubic,
                      ),
                      const SizedBox(height: 24.0),
                      if (product.units.isNotEmpty) ...[
                        ProductSellingUnitsSection(
                          units: product.units,
                          selectedUnitId: state.selectedUnitId,
                          defaultDiscountedPrice: product.discountedPrice,
                          defaultPrice: product.price,
                          formatter: formatter,
                          isTabletLandscape: context.isTabletLandscape,
                          onUnitSelected: (id) => context
                              .read<ProductDetailsBloc>()
                              .add(SelectUnitEvent(id)),
                        ).animate().fadeIn(delay: 800.ms, duration: 650.ms).slideY(
                          begin: 0.08,
                          end: 0.0,
                          duration: 650.ms,
                          curve: Curves.easeOutCubic,
                        ),
                        const SizedBox(height: 24.0),
                      ],
                      for (var option in product.variantOptions) ...[
                        Text(
                          option.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(fontWeight: FontWeight.w800),
                        ).animate().fadeIn(delay: 950.ms, duration: 600.ms),
                        const SizedBox(height: 12),
                        ProductVariantOptions(
                          options: option.values
                              .map((v) => SelectionItem(id: v.valueId, label: v.name))
                              .toList(),
                          selectedId: state.selectedOptions[option.attributeId] ?? 0,
                          onSelected: (valId) => context.read<ProductDetailsBloc>().add(
                                SelectVariantOptionEvent(
                                  attributeId: option.attributeId,
                                  valueId: valId,
                                ),
                              ),
                        ).animate().fadeIn(delay: 1020.ms, duration: 650.ms).slideY(
                              begin: 0.08,
                              end: 0,
                              duration: 650.ms,
                              curve: Curves.easeOutCubic,
                            ),
                        const SizedBox(height: 24),
                      ],
                      ProductQuantitySection(
                        quantity: state.quantity,
                        maxQty: maxQty,
                        unitTitle: unitTitle,
                        onQuantityChanged: (delta) => context
                            .read<ProductDetailsBloc>()
                            .add(UpdateQuantityEvent(delta, maxQuantity: maxQty)),
                      ).animate().fadeIn(delay: 1100.ms, duration: 700.ms).slideY(
                        begin: 0.05,
                        end: 0.0,
                        duration: 700.ms,
                        curve: Curves.easeOutCubic,
                      ),
                      const SizedBox(height: 30.0),
                      ProductRatingsSection(
                        rate: product.rate,
                        ratingsCount: product.ratingsCount,
                      ).animate().fadeIn(delay: 1400.ms, duration: 650.ms).slideY(
                        begin: 0.05,
                        end: 0.0,
                        duration: 650.ms,
                        curve: Curves.easeOutCubic,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (showRelated && data.relatedProducts.isNotEmpty) ...[
              const SizedBox(height: 48.0),
              ProductRelatedSection(relatedProducts: data.relatedProducts),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: ProductImageGallery(
        product: product.toProductEntity(),
        mainImage: product.mainImage,
        images: product.gallery,
        sideImages: product.sideImages,
        video: product.video,
        model3d: product.model3d,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header (Category, Title, Rating & Availability)
              ProductHeaderSection(
                product: product,
                isOutOfStock: isOutOfStock,
              ),

              const SizedBox(height: 20.0),

              // Price Section Card
              ProductPriceCard(
                currentPrice: currentUnitPrice,
                originalPrice: originalUnitPrice,
                hasDiscount: hasUnitDiscount,
                unitTitle: unitTitle,
                formatter: formatter,
              ).animate().fadeIn(delay: 600.ms, duration: 650.ms).slideY(
                begin: 0.08,
                end: 0,
                duration: 650.ms,
                curve: Curves.easeOutCubic,
              ),

              const SizedBox(height: 24.0),

              // Selling Units Section
              if (product.units.isNotEmpty) ...[
                ProductSellingUnitsSection(
                  units: product.units,
                  selectedUnitId: state.selectedUnitId,
                  defaultDiscountedPrice: product.discountedPrice,
                  defaultPrice: product.price,
                  formatter: formatter,
                  isTabletLandscape: context.isTabletLandscape,
                  onUnitSelected: (id) => context
                      .read<ProductDetailsBloc>()
                      .add(SelectUnitEvent(id)),
                ).animate().fadeIn(delay: 800.ms, duration: 650.ms).slideY(
                  begin: 0.08,
                  end: 0.0,
                  duration: 650.ms,
                  curve: Curves.easeOutCubic,
                ),
                const SizedBox(height: 24.0),
              ],

              // Variants (if any)
              for (var option in product.variantOptions) ...[
                Text(
                  option.name,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryColor(context),
                  ),
                ).animate().fadeIn(delay: 950.ms, duration: 600.ms),
                const SizedBox(height: 12),
                ProductVariantOptions(
                  options: option.values
                      .map((v) => SelectionItem(id: v.valueId, label: v.name))
                      .toList(),
                  selectedId: state.selectedOptions[option.attributeId] ?? 0,
                  onSelected: (valId) => context.read<ProductDetailsBloc>().add(
                    SelectVariantOptionEvent(
                      attributeId: option.attributeId,
                      valueId: valId,
                    ),
                  ),
                ).animate().fadeIn(delay: 1020.ms, duration: 650.ms).slideY(
                      begin: 0.08,
                      end: 0,
                      duration: 650.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 24),
              ],

              // Quantity Selector
              ProductQuantitySection(
                quantity: state.quantity,
                maxQty: maxQty,
                unitTitle: unitTitle,
                onQuantityChanged: (delta) => context
                    .read<ProductDetailsBloc>()
                    .add(UpdateQuantityEvent(delta, maxQuantity: maxQty)),
              ).animate().fadeIn(delay: 1100.ms, duration: 700.ms).slideY(
                begin: 0.05,
                end: 0.0,
                duration: 700.ms,
                curve: Curves.easeOutCubic,
              ),

              const SizedBox(height: 30.0),

              // Description
              Text(
                'description'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor(context),
                ),
              ).animate().fadeIn(delay: 1200.ms, duration: 600.ms),
              const SizedBox(height: 12.0),
              Text(
                product.description,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.textBodyColor(context),
                ),
              ).animate().fadeIn(delay: 1280.ms, duration: 650.ms),

              // Specifications
              if (product.specifications.isNotEmpty) ...[
                const SizedBox(height: 30.0),
                Text(
                  'specifications'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryColor(context),
                  ),
                ).animate().fadeIn(delay: 1320.ms, duration: 600.ms),
                const SizedBox(height: 12.0),
                ProductSpecificationsCard(specifications: product.specifications)
                    .animate()
                    .fadeIn(delay: 1360.ms, duration: 650.ms)
                    .slideY(
                      begin: 0.05,
                      end: 0,
                      duration: 650.ms,
                      curve: Curves.easeOutCubic,
                    ),
              ],

              // Ratings Section
              const SizedBox(height: 30.0),
              ProductRatingsSection(
                rate: product.rate,
                ratingsCount: product.ratingsCount,
              ).animate().fadeIn(delay: 1400.ms, duration: 650.ms).slideY(
                begin: 0.05,
                end: 0.0,
                duration: 650.ms,
                curve: Curves.easeOutCubic,
              ),

              if (showRelated && data.relatedProducts.isNotEmpty) ...[
                const SizedBox(height: 24.0),
                ProductRelatedSection(relatedProducts: data.relatedProducts),
              ],

              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGalleryShimmer(BuildContext context, {required bool isTablet}) {
    final double mainHeight = isTablet ? 400.0 : 340.0;
    final BorderRadius mainRadius = isTablet ? AppRadius.overMedium : BorderRadius.zero;
    final double topMargin = isTablet ? 16.0 : (MediaQuery.of(context).padding.top + 16.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Image Gallery Box + Top Action Buttons Overlay
        Container(
          height: mainHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.containerBoxBackgroundColor(context),
            borderRadius: mainRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 20.0,
                offset: const Offset(0.0, 10.0),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: mainRadius,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ShimmerPlaceholder(
                    width: double.infinity,
                    height: mainHeight,
                    borderRadius: mainRadius,
                  ),
                ),
                // Top Edge Vignette Gradient Overlay matching real gallery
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
                // Overlay Header Action Controls (Back, Share, Favorite)
                Positioned(
                  top: topMargin,
                  left: 16.0,
                  right: 16.0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppBackButton(
                        backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                        withShadow: true,
                      ),
                      Row(
                        children: [
                          AppIconContainer(
                            iconPath: AppAssets.shareIcon,
                            isCircle: true,
                            size: 44.0,
                            iconColor: AppColors.textBodyColor(context),
                            backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                          ),
                          const SizedBox(width: 12.0),
                          AppIconContainer(
                            iconPath: AppAssets.favoritesIcon,
                            isCircle: true,
                            size: 44.0,
                            iconColor: AppColors.textBodyColor(context),
                            backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16.0),

        // Thumbnail Row matching exact thumbnail items decoration in ProductImageGallery
        SizedBox(
          height: 60.0,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: 10.0),
            itemBuilder: (context, index) {
              final isSelected = index == 0;
              return Container(
                width: 60.0,
                height: 60.0,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondary.withValues(alpha: 0.1)
                      : Colors.white,
                  borderRadius: AppRadius.large,
                  border: Border.all(
                    color: isSelected ? AppColors.secondary : AppColors.fillColor,
                    width: isSelected ? 2.5 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.25),
                            blurRadius: 10.0,
                            offset: const Offset(0.0, 4.0),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4.0,
                            offset: const Offset(0.0, 2.0),
                          ),
                        ],
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.upMedium,
                  child: const ShimmerPlaceholder(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    if (context.isTabletLandscape) {
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(32.0, 32.0, 32.0, 40.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gallery & Specifications Side (Flex 5)
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGalleryShimmer(context, isTablet: true),
                  const SizedBox(height: 28.0),
                  ShimmerPlaceholder(
                    width: 130,
                    height: 22,
                    borderRadius: AppRadius.small,
                  ),
                  const SizedBox(height: 12.0),
                  ShimmerPlaceholder(
                    width: double.infinity,
                    height: 14,
                    borderRadius: AppRadius.tine,
                  ),
                  const SizedBox(height: 8.0),
                  ShimmerPlaceholder(
                    width: double.infinity,
                    height: 14,
                    borderRadius: AppRadius.tine,
                  ),
                  const SizedBox(height: 8.0),
                  ShimmerPlaceholder(
                    width: 220,
                    height: 14,
                    borderRadius: AppRadius.tine,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24.0),

            // Header, Price & Options Side (Flex 6)
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerPlaceholder(
                    width: 90,
                    height: 24,
                    borderRadius: AppRadius.large,
                  ),
                  const SizedBox(height: 12.0),
                  ShimmerPlaceholder(
                    width: double.infinity,
                    height: 24,
                    borderRadius: AppRadius.small,
                  ),
                  const SizedBox(height: 8.0),
                  ShimmerPlaceholder(
                    width: 240,
                    height: 24,
                    borderRadius: AppRadius.small,
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    children: [
                      ShimmerPlaceholder(
                        width: 80,
                        height: 20,
                        borderRadius: AppRadius.tine,
                      ),
                      const SizedBox(width: 16.0),
                      ShimmerPlaceholder(
                        width: 90,
                        height: 20,
                        borderRadius: AppRadius.tine,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),

                  // Price Card Shimmer Container
                  Container(
                    height: 90.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.neutralBackgroundSurfaceColor(context),
                      borderRadius: AppRadius.overMedium,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10.0,
                          offset: const Offset(0.0, 4.0),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: AppRadius.overMedium,
                      child: const ShimmerPlaceholder(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24.0),
                  ShimmerPlaceholder(
                    width: 120,
                    height: 18,
                    borderRadius: AppRadius.tine,
                  ),
                  const SizedBox(height: 12.0),
                  SizedBox(
                    height: 114.0,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, _) => const SizedBox(width: 12.0),
                      itemBuilder: (context, index) {
                        return Container(
                          width: 140.0,
                          decoration: BoxDecoration(
                            color: AppColors.neutralBackgroundSurfaceColor(context),
                            borderRadius: AppRadius.overMedium,
                            border: Border.all(
                              color: AppColors.neutralBorderDefaultColor(context),
                              width: 1.0,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: AppRadius.overMedium,
                            child: const ShimmerPlaceholder(
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24.0),
                  ShimmerPlaceholder(
                    width: double.infinity,
                    height: 56,
                    borderRadius: AppRadius.overMedium,
                  ),
                  const SizedBox(height: 24.0),
                  Container(
                    height: 120.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.neutralBackgroundSurfaceColor(context),
                      borderRadius: AppRadius.overMedium,
                    ),
                    child: ClipRRect(
                      borderRadius: AppRadius.overMedium,
                      child: const ShimmerPlaceholder(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Image Gallery Shimmer matching ProductImageGallery design
          _buildGalleryShimmer(context, isTablet: false),
          const SizedBox(height: 20.0),

          // Content Shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Tag Shimmer
                ShimmerPlaceholder(
                  width: 80,
                  height: 24,
                  borderRadius: AppRadius.large,
                ),
                const SizedBox(height: 12.0),

                // Title Lines Shimmer
                ShimmerPlaceholder(
                  width: double.infinity,
                  height: 22,
                  borderRadius: AppRadius.small,
                ),
                const SizedBox(height: 8.0),
                ShimmerPlaceholder(
                  width: 200,
                  height: 22,
                  borderRadius: AppRadius.small,
                ),
                const SizedBox(height: 16.0),

                // Rating & Availability Row Shimmer
                Row(
                  children: [
                    ShimmerPlaceholder(
                      width: 70,
                      height: 20,
                      borderRadius: AppRadius.tine,
                    ),
                    const SizedBox(width: 16.0),
                    ShimmerPlaceholder(
                      width: 80,
                      height: 20,
                      borderRadius: AppRadius.tine,
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),

                // Price Card Shimmer
                Container(
                  height: 86.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.neutralBackgroundSurfaceColor(context),
                    borderRadius: AppRadius.overMedium,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10.0,
                        offset: const Offset(0.0, 4.0),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.overMedium,
                    child: const ShimmerPlaceholder(
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),

                // Selling Units Shimmer
                ShimmerPlaceholder(
                  width: 100,
                  height: 18,
                  borderRadius: AppRadius.tine,
                ),
                const SizedBox(height: 12.0),
                SizedBox(
                  height: 114.0,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder: (_, _) => const SizedBox(width: 12.0),
                    itemBuilder: (context, index) {
                      return Container(
                        width: 140.0,
                        decoration: BoxDecoration(
                          color: AppColors.neutralBackgroundSurfaceColor(context),
                          borderRadius: AppRadius.overMedium,
                          border: Border.all(
                            color: AppColors.neutralBorderDefaultColor(context),
                            width: 1.0,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: AppRadius.overMedium,
                          child: const ShimmerPlaceholder(
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24.0),

                // Quantity Selector Shimmer
                ShimmerPlaceholder(
                  width: double.infinity,
                  height: 54,
                  borderRadius: AppRadius.overMedium,
                ),
                const SizedBox(height: 24.0),

                // Description Title & Lines Shimmer
                ShimmerPlaceholder(
                  width: 120,
                  height: 20,
                  borderRadius: AppRadius.small,
                ),
                const SizedBox(height: 12.0),
                ShimmerPlaceholder(
                  width: double.infinity,
                  height: 14,
                  borderRadius: AppRadius.tine,
                ),
                const SizedBox(height: 8.0),
                ShimmerPlaceholder(
                  width: double.infinity,
                  height: 14,
                  borderRadius: AppRadius.tine,
                ),
                const SizedBox(height: 8.0),
                ShimmerPlaceholder(
                  width: 220,
                  height: 14,
                  borderRadius: AppRadius.tine,
                ),
                const SizedBox(height: 24.0),

                // Specifications Card Shimmer
                ShimmerPlaceholder(
                  width: 130,
                  height: 20,
                  borderRadius: AppRadius.small,
                ),
                const SizedBox(height: 12.0),
                Container(
                  height: 110.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.neutralBackgroundSurfaceColor(context),
                    borderRadius: AppRadius.overMedium,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.overMedium,
                    child: const ShimmerPlaceholder(
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
                const SizedBox(height: 30.0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
