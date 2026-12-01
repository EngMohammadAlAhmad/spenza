import 'package:flutter/material.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';
import 'package:spenza/features/account/presentation/widgets/account_menu_item.dart';

class AccountMenuSection extends StatelessWidget {
  final String title;
  final List<AccountMenuItem> items;

  const AccountMenuSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Padding(
          padding: const EdgeInsets.only(right: 4.0, bottom: 8.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: .bold,
              color: AppColors.tertiaryColor(context),
            ),
          ),
        ),

        // Section Card Container
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.upMedium,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10.0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppRadius.upMedium,
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  items[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
