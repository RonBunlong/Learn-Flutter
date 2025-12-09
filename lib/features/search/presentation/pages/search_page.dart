import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_event.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _isSearching = true;
    });

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    });
  }

  List<ProductEntity> _filterProducts(List<ProductEntity> allProducts) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return [];

    return allProducts.where((product) {
      return product.name.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => sl<ProductBloc>()..add(GetAllProductsRequested()),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              style: const TextStyle(fontSize: 18),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchForProducts,
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey.shade500),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _isSearching = false;
                          });
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          body: BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is ProductLoading) {
                return const Center(child: LoadingIndicator());
              }

              if (state is ProductError) {
                return Center(child: Text('Error: ${state.message}'));
              }

              if (state is ProductLoaded) {
                if (_isSearching) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final results = _filterProducts(state.products);
                final isQueryEmpty = _searchController.text.isEmpty;

                if (isQueryEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search,
                            size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'Type to search...',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                if (results.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'No products found for "${_searchController.text}"',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: results.length,
                  separatorBuilder: (context, index) => Spacer(),
                  itemBuilder: (context, index) {
                    final product = results[index];

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      title: Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      trailing: const Icon(Icons.north_west,
                          size: 16, color: Colors.grey),
                      onTap: () {
                        context.push('/product-detail/${product.id}');
                      },
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        );
      }),
    );
  }
}
