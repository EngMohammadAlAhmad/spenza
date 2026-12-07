import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spenza/core/routes/route_paths.dart';
import 'package:spenza/core/shared/entities/brand_entity.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/core/widgets/shimmer_placeholder.dart';
import 'package:spenza/core/widgets/app_icon_placeholder.dart';
import 'package:spenza/core/widgets/view_all_button.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ShopByBrandSection extends StatelessWidget {
  final List<BrandEntity> brands;
  final bool isLoading;

  const ShopByBrandSection({
    super.key,
    required this.brands,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 15.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                'shop_by_brand'.tr(),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: .w800,
                ),
              ),
              ViewAllButton(
                onPressed: () => context.go('${RoutePaths.categories}?tab=1'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 64.0,
          child: isLoading
              ? ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: 5,
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (context, index) => const SizedBox(width: 12.0),
                  itemBuilder: (context, index) => ShimmerPlaceholder(
                    width: 96.0,
                    height: 64.0,
                    borderRadius: AppRadius.medium,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: brands.length,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  separatorBuilder: (context, index) => const SizedBox(width: 12.0),
                  itemBuilder: (context, index) {
                    final brand = brands[index];
                    return GestureDetector(
                      onTap: () => context.go('${RoutePaths.categories}/brand/${brand.id}'),
                      child: SizedBox(
                        width: 96.0,
                        height: 64.0,
                        child: Card(
                          margin: EdgeInsets.zero,
                          elevation: 0.0,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.medium,
                          ),
                          child: ClipRRect(
                            borderRadius: AppRadius.medium,
                            child: brand.name.isNotEmpty ? Center(
                              child: Padding(
                                padding: const .all(3.0),
                                child: Text(
                                  brand.name,
                                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    fontWeight: .bold,
                                    color: AppColors.textBodyColor(context),
                                  ),
                                  maxLines: 2,
                                  overflow: .ellipsis,
                                ),
                              ),
                            ) : const AppIconPlaceholder(size: 75.0, padding: 8),
                          ),
                        ),
                      ),
                    ).animate(delay: (30 * index).ms)
                        .fadeIn(duration: 500.ms)
                        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0));
                  },
                ),
        ),
      ],
    );
  }
}
