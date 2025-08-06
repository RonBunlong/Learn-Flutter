import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_event.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_state.dart';
import 'package:vibebuy/features/products/presentation/widgets/product_card.dart';

class CategoryProductsPage extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const CategoryProductsPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    // Use a BlocProvider to create a new instance of ProductBloc for this page.
    // This ensures the state of this page is independent of the home page.
    return BlocProvider(
      create: (context) => sl<ProductBloc>()
        ..add(FilterProductsByCategory(categoryId)), // Dispatch the filter event
      child: Scaffold(
        appBar: AppBar(
          title: Text(categoryName),
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading || state is ProductInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ProductError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is ProductLoaded) {
              if (state.products.isEmpty) {
                return const Center(
                    child: Text('No products found in this category.'));
              }
              // Use a GridView to display the filtered products
              return GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 0.65,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(
                    product: product,
                    categories: state.categories,
                    onTap: () {
                      context.push('/product-detail/${product.id}');
                    },
                  );
                },
              );
            }
            return const Center(child: Text('Something went wrong.'));
          },
        ),
      ),
    );
  }
}
