import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_event.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_state.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Add a listener to rebuild the UI when the text changes, so the clear button can appear/disappear.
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
    return BlocProvider(
      create: (context) => sl<ProductBloc>(),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search for products...',
                border: InputBorder.none,
                // CORRECTED: Added a clear button that appears when there is text.
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          // When cleared, reload all products.
                          context
                              .read<ProductBloc>()
                              .add(GetAllProductsRequested());
                        },
                      )
                    : null,
              ),
              onChanged: (query) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  if (query.trim().isNotEmpty) {
                    context
                        .read<ProductBloc>()
                        .add(SearchProductsRequested(query.trim()));
                  } else {
                    // If the user clears the text, reload all products.
                    context
                        .read<ProductBloc>()
                        .add(GetAllProductsRequested());
                  }
                });
              },
            ),
          ),
          body: BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is ProductLoading) {
                return const LoadingIndicator();
              }
              if (state is ProductError) {
                return Center(child: Text('Error: ${state.message}'));
              }
              if (state is ProductLoaded) {
                if (state.products.isEmpty) {
                  // Give a more helpful message if search returns no results.
                  if (_searchController.text.isNotEmpty) {
                    return const Center(child: Text('No products found for your search.'));
                  }
                  return const SizedBox.shrink(); // Don't show anything if no search has been made
                }
                return ListView.builder(
                  itemCount: state.products.length,
                  itemBuilder: (context, index) {
                    final product = state.products[index];
                    return ListTile(
                      title: Text(product.name),
                      onTap: () {
                        context.push('/product-detail/${product.id}');
                      },
                    );
                  },
                );
              }
              return const Center(
                child: Text('Start typing to search for products.'),
              );
            },
          ),
        );
      }),
    );
  }
}
