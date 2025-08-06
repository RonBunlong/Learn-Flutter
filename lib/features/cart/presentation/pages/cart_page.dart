import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_event.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_state.dart';
import 'package:vibebuy/features/cart/presentation/widgets/cart_item_widget.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/empty_state_widget.dart';
import 'package:vibebuy/shared/widgets/error_display_widget.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<CartBloc>().add(LoadCart(userId: authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text(l10n.cart),
        backgroundColor: theme.colorScheme.surface,
        elevation: 1,
        automaticallyImplyLeading: false,
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              if (state is CartLoaded && state.items.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: l10n.clearCart,
                  onPressed: () => _showClearCartDialog(context),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state is CartLoading || state is CartInitial) {
            return const LoadingIndicator();
          }
          if (state is CartError) {
            return ErrorDisplayWidget(message: state.message);
          }
          if (state is CartLoaded) {
            if (state.items.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.shopping_cart_outlined,
                message: l10n.cartIsEmpty,
              );
            }

            final sellerGroups = state.itemsBySeller;
            final sellerNames = sellerGroups.keys.toList();

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppDimensions.p8),
                    itemCount: sellerNames.length,
                    itemBuilder: (context, index) {
                      final sellerName = sellerNames[index];
                      final sellerItems = sellerGroups[sellerName]!;
                      final sellerId = sellerItems.first.product.sellerId;
                      final allSellerItemsSelected = sellerItems.every(
                          (item) => state.selectedCartItemIds.contains(item.id));
                      
                      final productsInGroup = groupBy(
                          sellerItems, (CartItemEntity item) => item.product.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: AppDimensions.p12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.r12),
                        ),
                        elevation: 1,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            // Seller Header
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.p8),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: allSellerItemsSelected,
                                    onChanged: (val) => context
                                        .read<CartBloc>()
                                        .add(ToggleSellerSelection(sellerId)),
                                    shape: const CircleBorder(),
                                  ),
                                  const Icon(Icons.store_outlined, size: 20),
                                  AppDimensions.horizontalSpaceSmall,
                                  Text(sellerName,
                                      style: theme.textTheme.titleMedium),
                                  const Icon(Icons.chevron_right, size: 20),
                                ],
                              ),
                            ),
                            // Map over the grouped products
                            ...productsInGroup.entries.map((productEntry) {
                              final productVariants = productEntry.value;
                              final productName = productVariants.first.product.name;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p16, vertical: AppDimensions.p12),
                                    margin: const EdgeInsets.only(top: AppDimensions.p8),
                                    color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                                    child: Text(
                                      productName,
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  ...productVariants.map((item) {
                                    final authState = context.read<AuthBloc>().state;
                                    if (authState is! AuthAuthenticated) {
                                      return const SizedBox.shrink();
                                    }
                                    return CartItemWidget(
                                      cartItem: item,
                                      isSelected:
                                          state.selectedCartItemIds.contains(item.id),
                                      onToggleSelection: () => context
                                          .read<CartBloc>()
                                          .add(ToggleItemSelection(item.id)),
                                      onLongPress: () => _showDeleteItemDialog(context, item),
                                      userId: authState.user.id,
                                    );
                                  }).toList(),
                                ],
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                _buildCheckoutSection(context, state, l10n, theme),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildCheckoutSection(
      BuildContext context, CartLoaded state, AppLocalizations l10n, ThemeData theme) {
    final bool hasSelection = state.selectedCartItemIds.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.p16).copyWith(
        bottom: AppDimensions.p16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        border: Border(top: BorderSide(color: theme.dividerColor, width: 1)),
      ),
      child: Row(
        children: [
          Checkbox(
            value: state.isAllSelected,
            onChanged: (val) => context.read<CartBloc>().add(const ToggleAllSelection()),
            shape: const CircleBorder(),
          ),
          Text(l10n.all, style: theme.textTheme.bodyLarge),
          const Spacer(),
          Text('${l10n.total}: ', style: theme.textTheme.bodyLarge),
          Text(
            '\$${state.selectedItemsSubtotal.toStringAsFixed(2)}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          AppDimensions.horizontalSpaceMedium,
          ElevatedButton(
            onPressed: hasSelection
                ? () {
                    context.push(AppRoutes.checkout,
                        extra: state.selectedItems);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24, vertical: AppDimensions.p12),
            ),
            child: Text('${l10n.checkout} (${state.selectedCartItemIds.length})'),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearCart),
        content: Text(l10n.clearCartConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context
                    .read<CartBloc>()
                    .add(ClearCart(userId: authState.user.id));
              }
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.clear, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
  
  void _showDeleteItemDialog(BuildContext context, CartItemEntity item) {
    final l10n = AppLocalizations.of(context)!;
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteItem),
        content: Text(l10n.deleteProductConfirmation(item.product.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<CartBloc>().add(RemoveItemFromCart(
                    userId: authState.user.id,
                    cartItemId: item.id,
                  ));
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.delete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}
