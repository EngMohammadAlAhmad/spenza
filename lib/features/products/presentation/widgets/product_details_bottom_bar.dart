import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/databases/cache/cache_helper.dart';
import 'package:spenza/core/services/cart_quantity_validator.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/cart/domain/entities/cart_item_entity.dart';
import 'package:spenza/features/cart/presentation/blocs/cart_bloc/cart_bloc.dart';
import 'package:spenza/features/cart/presentation/widgets/add_to_cart_snackbar.dart';
import 'package:spenza/features/products/domain/entities/product_details_entity.dart';
import 'package:spenza/features/products/presentation/blocs/product_details_bloc/product_details_bloc.dart';
import 'package:spenza/injection_locator.dart' as di;

class ProductDetailsBottomBar extends StatelessWidget {
  final ProductDetailsState state;
  final ProductDetailsEntity data;
  final VoidCallback? onAddToCart;
  final bool isFromCart;
  final int? oldUnitId;
  final int? oldVariantId;

  const ProductDetailsBottomBar({
    super.key,
    required this.state,
    required this.data,
    this.onAddToCart,
    this.isFromCart = false,
    this.oldUnitId,
    this.oldVariantId,
  });

  @override
  Widget build(BuildContext context) {
    final product = data.product;
    final formatter = NumberFormat('#,##0');

    ProductUnitEntity? selectedUnit;
    for (final u in product.units) {
      if (u.id == state.selectedUnitId) {
        selectedUnit = u;
        break;
      }
    }
    selectedUnit ??= product.units.isNotEmpty ? product.units.first : null;

    final unitTitle = selectedUnit?.title ?? 'piece_unit'.tr();
    final num unitPrice = selectedUnit != null
        ? (selectedUnit.discountedPrice > 0
            ? selectedUnit.discountedPrice
            : (selectedUnit.price > 0
                ? selectedUnit.price
                : (product.discountedPrice > 0 ? product.discountedPrice : product.price)))
        : (product.discountedPrice > 0 ? product.discountedPrice : product.price);

    final num totalPrice = unitPrice * state.quantity;

    ProductVariantEntity? selectedVariant;
    try {
      selectedVariant = product.variants.firstWhere(
        (v) => state.selectedOptions.values.every((valId) => v.selectionKey.contains(valId.toString())),
      );
    } catch (_) {
      selectedVariant = product.variants.isNotEmpty ? product.variants.first : null;
    }

    final isOutOfStock = selectedVariant != null ? !selectedVariant.inStock : !product.storage.inStock;
    final isTabletLandscape = context.isTabletLandscape;

    Widget buildTotalWidget() => _AnimatedTotalWidget(
      totalPrice: totalPrice.toInt(),
      quantity: state.quantity,
      unitTitle: unitTitle,
      formatter: formatter,
    );

    Widget buildAddToCartButton() => CustomButton(
      text: isOutOfStock
          ? 'out_of_stock'.tr()
          : (isFromCart ? 'update_cart'.tr() : 'add_to_cart'.tr()),
      height: 52.0,
      icon: SvgPicture.asset(
        AppAssets.cartIcon,
        colorFilter: .mode(Colors.white, .srcIn),
        width: 20,
        height: 20,
      ),
      onPressed: isOutOfStock ? null : () {
        final isLoggedIn = di.sl<CacheHelper>().getAuthToken().isNotEmpty;
        if (!isLoggedIn) {
          SnackbarService.showAuthRequired(context);
          return;
        }

        final int? variantId = selectedVariant?.id ??
            (product.defaultVariantId > 0
                ? product.defaultVariantId
                : (product.variants.isNotEmpty ? product.variants.first.id : null));

        final int maxQty = selectedVariant != null
            ? selectedVariant.qtyAvailable
            : product.storage.qtyAvailable;

        final cartItem = CartItemEntity(
          productId: product.id,
          productTitle: product.title,
          productImage: product.mainImage,
          unitPrice: unitPrice,
          originalPrice: product.price,
          quantity: state.quantity,
          unitId: selectedUnit?.id ?? 0,
          unitTitle: unitTitle,
          variantId: variantId,
          variantLabel: selectedVariant?.label,
          availableQuantity: maxQty > 0 ? maxQty : null,
        );

        if (isFromCart && oldUnitId != null && oldUnitId! > 0) {
          if (maxQty > 0 && state.quantity > maxQty) {
            SnackbarService.showWarning(
              context,
              message: 'max_qty_reached_in_cart_with_qty'.tr(args: ['$maxQty', unitTitle]),
            );
            return;
          }
          context.read<CartBloc>().add(UpdateCartItemEvent(
            oldProductId: product.id,
            oldUnitId: oldUnitId!,
            newItem: cartItem,
          ));
        } else {
          final validation = CartQuantityValidator.validate(
            cartItems: context.read<CartBloc>().state.items,
            productId: product.id,
            unitId: selectedUnit?.id ?? 0,
            variantId: variantId,
            quantityToAdd: state.quantity,
            maxAllowedQuantity: maxQty,
            unitTitle: unitTitle,
          );

          if (validation.showWarningIfNeeded(context)) {
            return;
          }

          context.read<CartBloc>().add(AddToCartEvent(cartItem));
          AddToCartSnackBar.show(context, item: cartItem);
        }

        if (onAddToCart != null) {
          onAddToCart!();
        }

        if (isFromCart) {
          context.pop();
        }
      },
    );

    return AppBottomContainer(
      maxContentWidth: 550.0,
      backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
      child: isTabletLandscape ? Row(
        mainAxisSize: .min,
        children: [
          Flexible(
            child: buildTotalWidget(),
          ),
          const SizedBox(width: 24.0),
          Flexible(
            child: SizedBox(
              width: 320.0,
              child: buildAddToCartButton(),
            ),
          ),
        ],
      ) : Row(
        children: [
          Expanded(
            flex: 2,
            child: buildTotalWidget(),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            flex: 3,
            child: buildAddToCartButton(),
          ),
        ],
      ),
    );
  }
}

class _AnimatedTotalWidget extends StatelessWidget {
  final int totalPrice;
  final int quantity;
  final String unitTitle;
  final NumberFormat formatter;

  const _AnimatedTotalWidget({
    required this.totalPrice,
    required this.quantity,
    required this.unitTitle,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top line: "الإجمالي · X unit"
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            'total_unit_format'.tr(args: ['$quantity', unitTitle]),
            key: ValueKey('$quantity-$unitTitle'),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColors.tertiaryColor(context),
            ),
          ),
        ),
        const SizedBox(height: 2.0),
        // Bottom line: "96,000 ل.س"
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: child,
              ),
            );
          },
          child: Text(
            '${formatter.format(totalPrice)} ${'sp_currency'.tr()}',
            key: ValueKey(totalPrice),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: .w800,
              color: AppColors.textPrimaryColor(context),
            ),
          ),
        ),
      ],
    );
  }
}
