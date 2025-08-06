import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_event.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_state.dart';
import 'package:vibebuy/features/products/presentation/widgets/category_drawer.dart';
import 'package:vibebuy/features/products/presentation/widgets/product_card.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['Trending', 'Best Sellers', 'Popular', 'New', 'Top Deals', 'Top Ranking'];
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }
  
  


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (context) => sl<ProductBloc>()..add(GetAllProductsRequested()),
      child: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          final screenWidth = MediaQuery.of(context).size.width;
          int crossAxisCount;
          double childAspectRatio;

          if (screenWidth > 1200) {
            crossAxisCount = 5;
            childAspectRatio = 0.75;
          } else if (screenWidth > 800) {
            crossAxisCount = 4;
            childAspectRatio = 0.7;
          } else if (screenWidth > 550) {
            crossAxisCount = 3;
            childAspectRatio = 0.68;
          } else {
            crossAxisCount = 2;
            childAspectRatio = 0.65;
          }

          return Scaffold(
            // CORRECTED: Assign the key and the new drawer to the Scaffold.
            key: _scaffoldKey,
            drawer: state is ProductLoaded
                ? CategoryDrawer(categories: state.categories)
                : null,
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: colorScheme.background,
                    elevation: 0,
                    centerTitle: true,
                    title: Text(
                      l10n.appName,
                      style: textTheme.headlineMedium
                          ?.copyWith(color: colorScheme.onBackground),
                    ),
                    leading: IconButton(
                      icon: Icon(Icons.grid_view_outlined,
                          color: colorScheme.onBackground),
                      // CORRECTED: Open the drawer when the icon is tapped.
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    actions: [
                      IconButton(
                        icon: Icon(Icons.shopping_bag_outlined,
                            color: colorScheme.onBackground),
                        onPressed: () => context.go(AppRoutes.cart),
                      ),
                      IconButton(
                        icon: Icon(Icons.person_outline,
                            color: colorScheme.onBackground),
                        onPressed: () => context.go(AppRoutes.profile),
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: _buildSearchBar(context),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppDimensions.p16),
                  ),
                  SliverToBoxAdapter(
                    child: _buildPromoBanner(context),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppDimensions.p16),
                  ),
                  if (state is ProductLoaded && state.categories.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _buildCategoryList(context, state.categories),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppDimensions.p16),
                  ),
                  SliverToBoxAdapter(
                    child: _buildFilterTabs(),
                  ),
                  _buildProductGrid(state, crossAxisCount, childAspectRatio),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
      child: GestureDetector(
        onTap: () {
          context.push(AppRoutes.search);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.p12, horizontal: AppDimensions.p16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppDimensions.r24),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.textSecondary),
              AppDimensions.horizontalSpaceSmall,
              Text(
                l10n.searchForProducts,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
      padding: const EdgeInsets.all(AppDimensions.p16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppDimensions.r16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '50% OFF',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
                AppDimensions.verticalSpaceSmall,
                Text(
                  l10n.onlyThreeDaysLeft,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                AppDimensions.verticalSpaceMedium,
                ElevatedButton(
                  onPressed: () {},
                  child:  Text(l10n.purchase),
                )
              ],
            ),
          ),
          AppDimensions.horizontalSpaceSmall,
          Expanded(
            child: CachedNetworkImage(
              imageUrl:
                  'https://www.kuiu.com/cdn/shop/files/40018-VC_FrontMannequin_KutanaGaleForceHoodedJacket_2024_1200x.png?v=1703879623',
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context, List<CategoryEntity> categories) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
          child: Row(
            children: [
              Text(
                l10n.categories,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Spacer(),
              TextButton(
                onPressed: (){
                  context.push('/all-categories');
                }, 
                child: Text(l10n.seeAll))
            ],
          ),
        ),
        AppDimensions.verticalSpaceSmall,
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return GestureDetector(
                onTap: () {
                  context.push(
                    AppRoutes.categoryProducts.replaceFirst(':id', category.id),
                    extra: category.name,
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppDimensions.p4),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.surface,
                          image: DecorationImage(
                            image:
                                CachedNetworkImageProvider(category.imageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      AppDimensions.verticalSpaceSmall,
                      Text(category.name,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p8),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p4),
            child: ChoiceChip(
              label: Text(_filters[index]),
              selected: _selectedFilterIndex == index,
              onSelected: (selected) {
                setState(() {
                  _selectedFilterIndex = index;
                });
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: _selectedFilterIndex == index
                    ? AppColors.white
                    : AppColors.textSecondary,
              ),
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r24),
                side: BorderSide(
                  color: _selectedFilterIndex == index
                      ? AppColors.primary
                      : AppColors.lightGrey,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid(
    
      ProductState state, int crossAxisCount, double childAspectRatio) {
    if (state is ProductLoading || state is ProductInitial) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state is ProductError) {
      return SliverFillRemaining(
        child: Center(child: Text('Error: ${state.message}')),
      );
    }
    if (state is ProductLoaded) {
      if (state.products.isEmpty) {
        return const SliverFillRemaining(
          child: Center(child: Text('No products found.')),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(AppDimensions.p8),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppDimensions.p8,
            mainAxisSpacing: AppDimensions.p8,
            childAspectRatio: childAspectRatio,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final product = state.products[index];
              return ProductCard(
                product: product,
                categories: state.categories,
                onTap: () {
                  context.push('/product-detail/${product.id}');
                },
              );
            },
            childCount: state.products.length,
          ),
        ),
      );
    }
    return const SliverFillRemaining(
      child: Center(child: Text('Something went wrong.')),
    );
  }
}
