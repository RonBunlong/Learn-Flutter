import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';

class CategoryDrawer extends StatelessWidget {
  final List<CategoryEntity> categories;

  const CategoryDrawer({
    super.key,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Text(
              'All Categories',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.white,
                  ),
            ),
          ),
          // Generate a list tile for each category
          ...categories.map((category) {
            return ListTile(
              title: Text(category.name),
              onTap: () {
                // Close the drawer first
                Navigator.of(context).pop();
                // Navigate to the category products page
                context.push(
                  AppRoutes.categoryProducts.replaceFirst(':id', category.id),
                  extra: category.name,
                );
              },
            );
          }).toList(),
        ],
      ),
    );
  }
}
