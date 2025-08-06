import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/shared/widgets/rating_stars.dart';

class ProductCard extends StatelessWidget {
  final ProductEntity product;
  final List<CategoryEntity> categories;
  final VoidCallback onTap;
  final VoidCallback? onAddToCartPressed;

  const ProductCard({
    super.key,
    required this.product,
    required this.categories,
    required this.onTap,
    this.onAddToCartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPriceRange = product.startingPrice != product.highestPrice;
    String getCategoryName(String categoryId) {
      try {
        // if (categories == null) return 'N/A';
        return categories.firstWhere((cat) => cat.id == categoryId).name;
      } catch (e) {
        return 'Uncategorized';
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CachedNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.p8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getCategoryName(product.categoryId),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey.shade600),
                  ),
                  Text(
                    product.name,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppDimensions.verticalSpaceSmall,
                  Row(
                    children: [
                      RatingStars(rating: product.rating, starSize: 14),
                      const SizedBox(width: 4),
                      Text('(${product.reviewCount})',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  AppDimensions.verticalSpaceSmall,
                  Text(
                    isPriceRange
                        ? '\$${product.startingPrice.toStringAsFixed(2)} - \$${product.highestPrice.toStringAsFixed(2)}'
                        : '\$${product.startingPrice.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (onAddToCartPressed != null)
                IconButton(
                  onPressed: onAddToCartPressed,
                  icon: Icon(
                    Icons.add_shopping_cart_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
