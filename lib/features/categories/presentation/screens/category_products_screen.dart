import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/utils/app_size.dart';
import 'package:spenza/core/utils/responsive_utils.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/core/widgets/app_back_button.dart';
import 'package:spenza/core/widgets/app_search_field.dart';
import 'package:spenza/core/widgets/empty_result_widget.dart';
import 'package:spenza/core/widgets/filter_bottom_sheet.dart';
import 'package:spenza/core/widgets/product_card.dart';
import 'package:spenza/core/widgets/shimmer_placeholder.dart';
import 'package:spenza/core/widgets/sort_bottom_sheet.dart';
import 'package:spenza/features/categories/domain/entities/category_products_result_entity.dart';
import 'package:spenza/features/categories/presentation/blocs/category_products_bloc/category_products_bloc.dart';
import 'package:spenza/core/widgets/no_internet_widget.dart';
import 'package:spenza/core/widgets/general_error_widget.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/features/language/domain/entities/language_entity.dart';
import 'package:spenza/features/language/presentation/blocs/language_bloc.dart';

class CategoryProductsScreen extends StatefulWidget {
  final int categoryId;

  const CategoryProductsScreen({super.key, required this.categoryId});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _breadcrumbScrollController = ScrollController();
  late int _currentCategoryId;
  String _selectedSortKey = 'newest';

  // Cache the root category info to preserve the sub-categories list and breadcrumb path
  dynamic _rootCategory;
  List<dynamic> _rootChildren = [];

  @override
  void initState() {
    super.initState();
    _currentCategoryId = widget.categoryId;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _breadcrumbScrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_breadcrumbScrollController.hasClients) {
        _breadcrumbScrollController.jumpTo(
          _breadcrumbScrollController.position.maxScrollExtent,
        );
      }
    });
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<CategoryProductsBloc>().state;
      if (state.hasReachedMax == false && !state.isLoading) {
        context.read<CategoryProductsBloc>().add(GetCategoryProductsEvent(
          categoryId: _currentCategoryId,
          sort: _selectedSortKey,
          minPrice: state.minPrice,
          maxPrice: state.maxPrice,
          inStock: state.inStock,
        ));
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, BaseState<LanguageEntity>>(
      listenWhen: (previous, current) => previous.data?.code != current.data?.code,
      listener: (context, state) {
        context.read<CategoryProductsBloc>().add(GetCategoryProductsEvent(
          categoryId: _currentCategoryId,
          isRefresh: true,
          sort: _selectedSortKey,
        ));
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.neutralBackgroundCanvasColor(context),
        body: Column(
          spacing: 15.0,
          children: [
            BlocBuilder<CategoryProductsBloc, BaseState<CategoryProductsResultEntity>>(
              builder: (context, state) {
                // Update root cache only when the main category is loaded
                if (state.isSuccess && state.data?.category.id == widget.categoryId) {
                  _rootCategory = state.data?.category;
                  _rootChildren = state.data?.children ?? [];
                }
                return _buildHeader(context, state);
              },
            ),
            Expanded(
              child: BlocBuilder<CategoryProductsBloc, BaseState<CategoryProductsResultEntity>>(
                builder: (context, state) {
                  final data = state.data;
                  final products = data?.products ?? [];

                  return _buildProductsGrid(state, products);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildHeader(BuildContext context, BaseState<CategoryProductsResultEntity> state) {
    _scrollToEnd();
    final currentCategoryName = state.data?.category.name ?? "";
    final isRoot = _currentCategoryId == widget.categoryId;
    final rootName = _rootCategory?.name ?? (isRoot ? currentCategoryName : "");
    final displayChildren = _rootChildren;
    final totalProducts = (state.data?.total != null && state.data!.total > 0)
        ? state.data!.total
        : (state.data?.products.length ?? 0);

    return Container(
      padding: EdgeInsets.only(
        top: context.screenPadding.top + 8.0,
        left: 16.0,
        right: 16.0,
        bottom: 12.0,
      ),
      decoration: BoxDecoration(
        color: AppColors.neutralBackgroundSurfaceColor(context),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30.0),
          bottomRight: Radius.circular(30.0),
        ),
      ),
      child: Column(
        spacing: 10.0,
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Row(
            spacing: 8.0,
            children: [
              const AppBackButton(),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    context.push('${RoutePaths.search}?categoryId=$_currentCategoryId');
                  },
                  child: AbsorbPointer(
                    child: AppSearchField(
                      readOnly: true,
                      hintText: 'search_product_placeholder'.tr(),
                    ),
                  ),
                ),
              ),
              FilterButton(
                onlyIcon: true,
                isFiltered: state.minPrice != null ||
                    state.maxPrice != null ||
                    (state.inStock != null && state.inStock == 1),
                onTap: () async {
                  final result = await FilterBottomSheet.show(
                    context: context,
                    minPrice: state.minPrice,
                    maxPrice: state.maxPrice,
                    inStock: state.inStock,
                  );
                  if (result != null && context.mounted) {
                    context.read<CategoryProductsBloc>().add(
                          GetCategoryProductsEvent(
                            categoryId: _currentCategoryId,
                            sort: _selectedSortKey,
                            minPrice: result.minPrice,
                            maxPrice: result.maxPrice,
                            inStock: result.inStock,
                            isRefresh: true,
                          ),
                        );
                  }
                },
              ),
            ],
          ),
          SingleChildScrollView(
            controller: _breadcrumbScrollController,
            scrollDirection: .horizontal,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go(RoutePaths.categories);
                    }
                  },
                  child: Text(
                    'categories'.tr(),
                    style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(Icons.arrow_forward_ios, size: 12.0, color: AppColors.neutral),
                ),
                if (!isRoot && rootName.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () {
                      if (_currentCategoryId != widget.categoryId) {
                        setState(() => _currentCategoryId = widget.categoryId);
                        context.read<CategoryProductsBloc>().add(
                              GetCategoryProductsEvent(
                                categoryId: widget.categoryId,
                                isRefresh: true,
                              ),
                            );
                      }
                    },
                    child: Text(
                      rootName,
                      style: const TextStyle(
                        color: AppColors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0),
                    child: Icon(Icons.arrow_forward_ios, size: 12.0, color: AppColors.neutral),
                  ),
                  Text(
                    currentCategoryName,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (rootName.isNotEmpty || currentCategoryName.isNotEmpty) ...[
                  Text(
                    rootName.isNotEmpty ? rootName : currentCategoryName,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          _buildSubCategoriesRow(context, displayChildren),
          _buildSortRow(context, totalProducts),
        ],
      ),
    );
  }

  Widget _buildSortRow(BuildContext context, int total) {
    return SizedBox(
      height: 37.0,
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Text(
            'n_products'.tr(args: [total.toString()]),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontWeight: .w800,
              color: AppColors.primary,
            ),
          ),
          ProductSortButton(
            selectedKey: _selectedSortKey,
            onSortChanged: (newSortKey) {
              setState(() => _selectedSortKey = newSortKey);
              final currentState = context.read<CategoryProductsBloc>().state;
              context.read<CategoryProductsBloc>().add(
                GetCategoryProductsEvent(
                  categoryId: _currentCategoryId,
                  sort: newSortKey,
                  minPrice: currentState.minPrice,
                  maxPrice: currentState.maxPrice,
                  inStock: currentState.inStock,
                  isRefresh: true,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategoriesRow(BuildContext context, List children) {
    return SizedBox(
      height: 40.0,
      child: ListView.separated(
        padding: .zero,
        physics: const BouncingScrollPhysics(),
        scrollDirection: .horizontal,
        itemCount: children.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final bool isAll = index == 0;
          final dynamic item = isAll ? null : children[index - 1];
          final int itemId = isAll ? widget.categoryId : item.id;
          final String name = isAll ? 'all'.tr() : item.name;
          final bool isSelected = _currentCategoryId == itemId;

          return GestureDetector(
            onTap: () {
              if (_currentCategoryId == itemId) return;
              setState(() => _currentCategoryId = itemId);
              context.read<CategoryProductsBloc>().add(GetCategoryProductsEvent(categoryId: itemId, isRefresh: true));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.neutralBackgroundColor(context),
                borderRadius: AppRadius.extraLarge2,
              ),
              alignment: Alignment.center,
              child: Text(
                name,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: .bold,
                  color: isSelected ? Colors.white : AppColors.textBodyColor(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductsGrid(BaseState<CategoryProductsResultEntity> state, List products) {
    final crossAxisCount = context.gridColumns(
      mobile: 2,
      tabletPortrait: 4,
      tabletLandscape: 6,
      desktop: 6,
    );

    if (state.isLoading && (products.isEmpty || state.currentPage == 1)) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: 174 / 270,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: crossAxisCount * 3,
        itemBuilder: (_, _) => const ShimmerPlaceholder(width: double.infinity, height: double.infinity, borderRadius: BorderRadius.all(Radius.circular(16))),
      );
    }

    if (state.isError && products.isEmpty) {
      if (state.failure is OfflineFailure) {
        return NoInternetWidget(
          onRetry: () {
            context.read<CategoryProductsBloc>().add(GetCategoryProductsEvent(
              categoryId: _currentCategoryId,
              isRefresh: true,
            ));
          },
        );
      }
      return GeneralErrorWidget(
        message: state.errorMessage,
        onRetry: () {
          context.read<CategoryProductsBloc>().add(
                GetCategoryProductsEvent(
                  categoryId: _currentCategoryId,
                  sort: _selectedSortKey,
                  minPrice: state.minPrice,
                  maxPrice: state.maxPrice,
                  inStock: state.inStock,
                  isRefresh: true,
                ),
              );
        },
      );
    }

    if (products.isEmpty) {
      return Center(
        child: EmptyResultWidget(
          title: 'no_products_in_category'.tr(),
          subtitle: 'no_products_subtitle'.tr(),
          showShoppingButton: false,
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 100.0),
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 174 / 270,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: state.hasReachedMax == true ? products.length : products.length + crossAxisCount,
      itemBuilder: (context, index) {
        if (index >= products.length) {
          return const ShimmerPlaceholder(width: double.infinity, height: double.infinity, borderRadius: BorderRadius.all(Radius.circular(16)));
        }
        return ProductCard(product: products[index])
            .animate()
            .fadeIn(duration: 400.ms)
            .scale(begin: const Offset(0.9, 0.9));
      },
    );
  }
}
