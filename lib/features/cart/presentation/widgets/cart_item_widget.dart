import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_event.dart';

class CartItemWidget extends StatelessWidget {
  final CartItemEntity cartItem;
  final bool isSelected;
  final VoidCallback onToggleSelection;
  // --- FIX: Add a callback for the long press gesture ---
  final VoidCallback onLongPress;
  final String userId;

  const CartItemWidget({
    super.key,
    required this.cartItem,
    required this.isSelected,
    required this.onToggleSelection,
    required this.onLongPress,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variantText = [
      cartItem.selectedVariant?['color'],
      cartItem.selectedVariant?['size']
    ].where((s) => s != null && s.isNotEmpty).join(', ');

    // --- FIX: Wrap the item in a GestureDetector ---
    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.p8),
        // Add a subtle background color to make the whole row tappable
        color: Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (val) => onToggleSelection(),
              shape: const CircleBorder(),
            ),
            SizedBox(
              width: 80,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.r8),
                child: CachedNetworkImage(
                  imageUrl: cartItem.selectedVariant?['imageUrl'] ?? cartItem.product.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            AppDimensions.horizontalSpaceMedium,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartItem.product.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (variantText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        variantText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  AppDimensions.verticalSpaceSmall,
                  Text(
                    '\$${cartItem.price.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: cartItem.quantity > 1
                      ? () {
                          context.read<CartBloc>().add(UpdateItemQuantity(
                                userId: userId,
                                cartItemId: cartItem.id,
                                newQuantity: cartItem.quantity - 1,
                              ));
                        }
                      : null,
                ),
                Text(
                  '${cartItem.quantity}',
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () {
                    context.read<CartBloc>().add(UpdateItemQuantity(
                          userId: userId,
                          cartItemId: cartItem.id,
                          newQuantity: cartItem.quantity + 1,
                        ));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
