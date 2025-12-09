import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_event.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_bloc.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_event_state.dart';
import 'package:vibebuy/features/products/data/models/product_variant_model.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/entities/product_variant.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_detail_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_detail_event_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';
import 'package:vibebuy/shared/widgets/rating_stars.dart';

class ProductDetailPage extends StatelessWidget {
  final String productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ProductDetailBloc>()
        ..add(GetProductDetailRequested(productId: productId)),
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView();

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  String? _selectedColor;
  String? _selectedSize;
  int _quantity = 1;

  ProductVariantEntity? get _selectedVariant {
    final productState = context.read<ProductDetailBloc>().state;
    if (productState is! ProductDetailLoaded) return null;
    
    return productState.product.variants.firstWhereOrNull(
      (v) => v.color == _selectedColor && v.size == _selectedSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: BlocConsumer<ProductDetailBloc, ProductDetailState>(
        listener: (context, state) {
          if (state is ProductDetailLoaded && state.product.variants.isNotEmpty) {
            setState(() {
              _selectedColor = state.product.variants.first.color;
              _selectedSize = state.product.variants.first.size;
            });
          }
        },
        builder: (context, state) {
          if (state is ProductDetailLoading || state is ProductDetailInitial) {
            return const Center(child: LoadingIndicator());
          }
          if (state is ProductDetailError) {
            return Center(child: Text(state.message));
          }
          if (state is ProductDetailLoaded) {
            final product = state.product;
            return CustomScrollView(
              slivers: [
                _buildSliverAppBar(product),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, product, l10n),
                        AppDimensions.verticalSpaceMedium,
                        _buildDescription(context, product, l10n),
                        AppDimensions.verticalSpaceLarge,
                        if (product.variants.isNotEmpty)
                          _buildVariantSelectors(context, product, l10n),
                        _buildQuantitySelector(context, l10n),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return Center(child: Text(l10n.somethingWentWrong));
        },
      ),
      bottomNavigationBar: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          if (state is ProductDetailLoaded) {
            return _buildBottomBar(context, state.product, l10n);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(ProductEntity product) {
    final imageUrl = _selectedVariant?.imageUrl ?? product.imageUrl;
    return SliverAppBar(
      expandedHeight: 350,
      pinned: true,
      stretch: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        background: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
      ),
      actions: [
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favoriteState) {
            bool isFavorite = false;
            if (favoriteState is FavoriteLoaded) {
              isFavorite = favoriteState.isFavorite(product.id);
            }
            return Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppColors.primary : AppColors.textSecondary,
                ),
                onPressed: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<FavoriteBloc>().add(
                          ToggleFavorite(userId: authState.user.id, product: product),
                        );
                  }
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, ProductEntity product, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.sellerName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary),
        ),
        AppDimensions.verticalSpaceSmall,
        Text(
          product.name,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        AppDimensions.verticalSpaceMedium,
        Row(
          children: [
            RatingStars(rating: product.rating, starSize: 20),
            const SizedBox(width: 8),
            Text(
              '${product.rating.toStringAsFixed(1)} (${product.reviewCount} ${l10n.reviews})',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVariantSelectors(BuildContext context, ProductEntity product, AppLocalizations l10n) {
    final uniqueColors = product.variants.map((v) => v.color).toSet().whereNotNull().toList();
    final uniqueSizes = product.variants.map((v) => v.size).toSet().whereNotNull().toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (uniqueColors.isNotEmpty) ...[
          Text(l10n.color, style: Theme.of(context).textTheme.titleLarge),
          AppDimensions.verticalSpaceSmall,
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: uniqueColors.map((color) {
              return ChoiceChip(
                label: Text(color),
                selected: _selectedColor == color,
                onSelected: (selected) {
                  setState(() {
                    _selectedColor = color;
                  });
                },
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(color: _selectedColor == color ? Colors.white : null),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.r8)),
              );
            }).toList(),
          ),
          AppDimensions.verticalSpaceLarge,
        ],
        if (uniqueSizes.isNotEmpty) ...[
          Text(l10n.size, style: Theme.of(context).textTheme.titleLarge),
          AppDimensions.verticalSpaceSmall,
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: uniqueSizes.map((size) {
              return ChoiceChip(
                label: Text(size),
                selected: _selectedSize == size,
                onSelected: (selected) {
                  setState(() {
                    _selectedSize = size;
                  });
                },
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(color: _selectedSize == size ? Colors.white : null),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.r8)),
              );
            }).toList(),
          ),
          AppDimensions.verticalSpaceLarge,
        ],
      ],
    );
  }

  Widget _buildQuantitySelector(BuildContext context, AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l10n.quantity, style: Theme.of(context).textTheme.titleLarge),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppDimensions.r24),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  if (_quantity > 1) setState(() => _quantity--);
                },
                icon: const Icon(Icons.remove),
              ),
              Text('$_quantity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () {
                  setState(() => _quantity++);
                },
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildDescription(BuildContext context, ProductEntity product, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.description,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        AppDimensions.verticalSpaceSmall,
        Text(
          product.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductEntity product, AppLocalizations l10n) {
    final priceToShow = _selectedVariant?.price ?? product.price;
    final totalPrice = priceToShow * _quantity;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.p16).copyWith(
        bottom: AppDimensions.p16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.r16),
          topRight: Radius.circular(AppDimensions.r16)
        )
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.subtotal,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              Text(
                '\$${totalPrice.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(l10n.addToCart),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.r12)),
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24)
              ),
              onPressed: () {
                if (_selectedVariant == null && product.variants.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.selectVariant)),
                  );
                  return;
                }

                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated) {
                  context.read<CartBloc>().add(AddItemToCart(
                        userId: authState.user.id,
                        product: product,
                        selectedVariant: (_selectedVariant as ProductVariantModel?)?.toMap(),
                        quantity: _quantity,
                      ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.itemAddedToCart(product.name))),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
