import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_assets.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/widgets/app_bottom_container.dart';
import 'package:spenza/core/widgets/custom_button.dart';
import 'package:spenza/core/widgets/custom_text_field.dart';
import 'package:spenza/core/widgets/empty_result_widget.dart';
import 'package:spenza/core/widgets/login_prompt_widget.dart';
import 'package:spenza/features/addresses/presentation/bloc/addresses_bloc.dart';
import 'package:spenza/features/addresses/presentation/bloc/addresses_event.dart';
import 'package:spenza/features/addresses/presentation/bloc/addresses_state.dart';
import 'package:spenza/features/auth/presentation/bloc/auth_status_bloc.dart';
import 'package:spenza/features/cart/data/models/cart_preview_model.dart';
import 'package:spenza/features/cart/presentation/blocs/cart_bloc/cart_bloc.dart';
import 'package:spenza/features/cart/presentation/widgets/cart_header.dart';
import 'package:spenza/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:spenza/injection_locator.dart' as di;

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: di.sl<AddressesBloc>(),
      child: const _CartView(),
    );
  }
}

class _CartView extends StatefulWidget {
  const _CartView();

  @override
  State<_CartView> createState() => _CartViewState();
}

class _CartViewState extends State<_CartView> {
  late final TextEditingController _couponController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController();
    final isLoggedIn = context.read<AuthStatusBloc>().state.isLoggedIn;
    if (isLoggedIn) {
      context.read<AddressesBloc>().add(const GetAddressesEvent());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchCheckoutPreview(context, immediate: true);
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _couponController.dispose();
    super.dispose();
  }

  void _fetchCheckoutPreview(BuildContext context, {bool immediate = false}) {
    _debounceTimer?.cancel();
    if (immediate) {
      _executeFetchCheckoutPreview(context);
    } else {
      _debounceTimer = Timer(const Duration(milliseconds: 450), () {
        if (mounted) {
          _executeFetchCheckoutPreview(context);
        }
      });
    }
  }

  void _executeFetchCheckoutPreview(BuildContext context) {
    final cartState = context.read<CartBloc>().state;
    if (cartState.items.isEmpty) return;

    int? addressId;
    final addressesState = context.read<AddressesBloc>().state;
    if (addressesState.addresses.isNotEmpty) {
      final defaultMatches = addressesState.addresses.where((a) => a.isDefault);
      final defaultAddr = defaultMatches.isNotEmpty
          ? defaultMatches.first
          : addressesState.addresses.first;
      addressId = defaultAddr.id;
    }

    final previewItems = cartState.items
        .map((e) => CheckoutPreviewItemParam(
              productId: e.productId,
              productUnitId: e.unitId,
              productVariantId: e.variantId,
              quantity: e.quantity,
            ))
        .toList();

    final params = CheckoutPreviewParams(
      addressId: addressId,
      deliveryMethod: 'standard',
      items: previewItems,
    );

    context.read<CartBloc>().add(GetCheckoutPreviewEvent(params: params));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthStatusBloc, AuthStatusState>(
      listener: (context, authState) {
        if (authState.isLoggedIn) {
          context.read<CartBloc>().add(const GetCartEvent());
          context.read<AddressesBloc>().add(const GetAddressesEvent());
          _fetchCheckoutPreview(context, immediate: true);
        }
      },
      child: BlocBuilder<AuthStatusBloc, AuthStatusState>(
        builder: (context, authState) {
          if (!authState.isLoggedIn) {
            return Scaffold(
              backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
              body: Column(
                children: [
                  const CartHeader(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: LoginPromptWidget(
                        title: 'manage_cart_easily'.tr(),
                        subtitle: 'login_cart_desc'.tr(),
                        iconPath: AppAssets.cartIcon,
                        showBrowseStoreButton: true,
                        keyPrefix: 'cart',
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return MultiBlocListener(
            listeners: [
              BlocListener<AddressesBloc, AddressesState>(
                listenWhen: (prev, curr) =>
                    prev.getAddressesStatus != curr.getAddressesStatus &&
                    curr.getAddressesStatus == RequestStatus.success,
                listener: (context, addressesState) {
                  _fetchCheckoutPreview(context, immediate: true);
                },
              ),
              BlocListener<CartBloc, CartState>(
                listenWhen: (prev, curr) {
                  // Prevent feedback loop: Ignore state emissions caused by checkout preview status changes or loading
                  if (prev.previewStatus != curr.previewStatus ||
                      curr.previewStatus == RequestStatus.loading) {
                    return false;
                  }
                  return prev.items != curr.items;
                },
                listener: (context, cartState) {
                  _fetchCheckoutPreview(context, immediate: false);
                },
              ),
            ],
            child: BlocBuilder<CartBloc, CartState>(
              builder: (context, state) {
                final isEmpty = state.items.isEmpty;

                return Scaffold(
                  backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
                  body: Column(
                    children: [
                      const CartHeader(),
                      Expanded(
                        child: isEmpty
                            ? EmptyResultWidget(
                                title: 'empty_cart_title'.tr(),
                                subtitle: 'empty_cart_subtitle'.tr(),
                                showShoppingButton: false,
                              )
                            : _buildNonEmptyCart(context, state),
                      ),
                    ],
                  ),
                  bottomNavigationBar: isEmpty
                      ? _buildEmptyCartFooter(context)
                      : _buildCheckoutFooter(context, state),
                );
              },
            ),
          );
        },
      ),
    );
  }



  // ================= Non-Empty Cart View =================
  Widget _buildNonEmptyCart(BuildContext context, CartState state) {
    final formatter = NumberFormat('#,##0');
    final preview = state.cartPreview;
    final currency = state.currency;
    final totalCartPrice = state.totalCartPrice;

    bool isFreeDelivery = false;
    num remainingForFree = 1500;
    double progress = 0.0;

    if (preview != null && preview.freeDeliveryIsEnabled) {
      final threshold = preview.freeDeliveryThreshold;
      if (threshold > 0) {
        remainingForFree = (threshold - totalCartPrice).clamp(0, threshold);
        isFreeDelivery = remainingForFree <= 0;
        progress = (totalCartPrice / threshold).clamp(0.0, 1.0);
      } else {
        isFreeDelivery = preview.freeDeliveryIsQualified;
        remainingForFree = preview.freeDeliveryRemaining;
        progress = preview.freeDeliveryProgress;
      }
    } else {
      const freeDeliveryThreshold = 1500;
      remainingForFree = freeDeliveryThreshold - totalCartPrice;
      isFreeDelivery = remainingForFree <= 0;
      progress = (totalCartPrice / freeDeliveryThreshold).clamp(0.0, 1.0);
    }

    final isLoadingPreview = state.previewStatus == RequestStatus.loading;
    final isTabletLandscape = context.isTabletLandscape;

    Widget bodyContent;

    if (isTabletLandscape) {
      bodyContent = Row(
        spacing: 20.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Second Child: Column (Free Delivery Card + Items List + Coupon Section)
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFreeDeliveryCard(
                  context,
                  isFreeDelivery,
                  remainingForFree,
                  progress,
                  formatter,
                  currency,
                ),
                const SizedBox(height: 8.0),

                if (isLoadingPreview) ...[
                  const LinearProgressIndicator(
                    minHeight: 2.0,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ] else ...[
                  SizedBox(height: 2.0),
                ],
                const SizedBox(height: 8.0),
                _buildProductItemsList(state, formatter),
                const SizedBox(height: 17.0),
                _buildDiscountCouponSection(context),
              ],
            ),
          ),
          // First Child: Order Price Summary
          Expanded(
            flex: 2,
            child: _buildOrderPriceSummary(state, formatter, currency),
          ),
        ],
      );
    } else {
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Free Delivery Progress Card
          _buildFreeDeliveryCard(
            context,
            isFreeDelivery,
            remainingForFree,
            progress,
            formatter,
            currency,
          ),
          const SizedBox(height: 8.0),

          if (isLoadingPreview) ...[
            const LinearProgressIndicator(
              minHeight: 2.0,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ] else ...[
            SizedBox(height: 2.0),
          ],
          const SizedBox(height: 8.0),
          // 2. Product Items List
          _buildProductItemsList(state, formatter),
          const SizedBox(height: 17.0),

          // 3. Discount / Coupon / Reward Section
          _buildDiscountCouponSection(context),
          const SizedBox(height: 17.0),

          // 4. Order Price Summary
          _buildOrderPriceSummary(state, formatter, currency),
          const SizedBox(height: 32.0),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _fetchCheckoutPreview(context);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.all(16.0),
        child: bodyContent,
      ),
    );
  }

  // ================= 1. Free Delivery Progress Card =================
  Widget _buildFreeDeliveryCard(
    BuildContext context,
    bool isFreeDelivery,
    num remainingForFree,
    double progress,
    NumberFormat formatter,
    String currency,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.upMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 80.0,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isFreeDelivery
                        ? 'congrats_free_delivery'.tr()
                        : 'add_more_for_free_delivery'.tr(
                            args: [formatter.format(remainingForFree), currency]),
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10.0),
                SvgPicture.asset(AppAssets.truckIcon),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: AppRadius.ordinary,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.0,
              backgroundColor: AppColors.neutralBackgroundColor(context),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= 2. Product Items List =================
  Widget _buildProductItemsList(CartState state, NumberFormat formatter) {
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12.0),
      itemBuilder: (context, index) {
        final item = state.items[index];
        final previewItems = state.cartPreview?.items.where(
          (p) =>
              p.productId == item.productId &&
              p.unitId == item.unitId &&
              (item.variantId == null || p.variantId == item.variantId),
        );
        final previewItem = (previewItems != null && previewItems.isNotEmpty)
            ? previewItems.first
            : null;
        final availableQuantity = previewItem?.availableQuantity ?? item.availableQuantity;
        return CartItemCard(
          item: item,
          formatter: formatter,
          availableQuantity: availableQuantity,
        );
      },
    );
  }

  // ================= 3. Discount / Coupon / Reward Section =================
  Widget _buildDiscountCouponSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.upMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'discount_code_or_reward'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .bold,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      'choose_from_my_rewards'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: AppColors.primaryColor(context),
                        fontWeight: .bold,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.primaryColor(context)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              // Code Input
              Expanded(
                child: CustomTextField(
                  controller: _couponController,
                  hintText: 'write_discount_code'.tr(),
                  fillColor: AppColors.neutralBackgroundCanvasColor(context),
                  borderColor: AppColors.borderColor,
                  height: 48.0,
                ),
              ),
              const SizedBox(width: 10.0),

              // Apply button
              CustomButton(
                text: 'apply'.tr(),
                textColor: AppColors.primaryColor(context),
                height: 48.0,
                width: 80.0,
                isOutlined: true,
                underlayerColor: AppColors.primaryTintColor(context),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= 4. Order Price Summary =================
  Widget _buildOrderPriceSummary(
    CartState state,
    NumberFormat formatter,
    String currency,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: AppRadius.upMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10.0,
            offset: const Offset(0.0, 4.0),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'products_count_title'.tr(args: ['${state.totalItemsCount}']),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.textBodyColor(context),
                ),
              ),
              Text(
                '${formatter.format(state.totalCartPrice)} $currency',
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'delivery_title'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppColors.textBodyColor(context),
                ),
              ),
              Text(
                'after_selecting_address'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'prices_include_tax'.tr(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: AppColors.tertiaryColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= Sticky Checkout Footer =================
  Widget _buildCheckoutFooter(BuildContext context, CartState state) {
    final formatter = NumberFormat('#,##0');
    final currency = state.currency;
    final isTabletLandscape = context.isTabletLandscape;
    final isLoadingPreview = state.previewStatus == RequestStatus.loading;

    Widget buildPriceInfo() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'total_before_delivery'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: AppColors.tertiaryColor(context),
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          '${formatter.format(state.totalCartPrice)} $currency',
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            fontWeight: .w800,
          ),
        ),
      ],
    );

    Widget buildCheckoutButton({required double width}) => SizedBox(
      width: width,
      child: Hero(
        tag: 'checkout_bottom_button_hero',
        child: Material(
          color: Colors.transparent,
          child: CustomButton(
            text: 'complete_order'.tr(),
            height: 52.0,
            isLoading: isLoadingPreview,
            onPressed: isLoadingPreview
                ? null
                : () {
                    context.push(RoutePaths.checkout);
                  },
          ),
        ),
      ),
    );

    return AppBottomContainer(
      maxContentWidth: 550.0,
      backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
      padding: EdgeInsets.fromLTRB(
        isTabletLandscape ? 32.0 : 16.0,
        12.0,
        isTabletLandscape ? 32.0 : 16.0,
        0.0,
      ),
      child: isTabletLandscape
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: buildPriceInfo(),
                ),
                const SizedBox(width: 32.0),
                Flexible(
                  child: buildCheckoutButton(width: 320.0),
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildPriceInfo(),
                buildCheckoutButton(width: 150.0),
              ],
            ),
    );
  }

  // ================= Empty Cart Sticky Footer =================
  Widget _buildEmptyCartFooter(BuildContext context) {
    return AppBottomContainer(
      backgroundColor: AppColors.neutralBackgroundSurfaceColor(context),
      padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 0.0),
      child: CustomButton(
        text: 'start_shopping'.tr(),
        height: 48.0,
        onPressed: () {
          context.go(RoutePaths.home);
        },
      ),
    );
  }
}
