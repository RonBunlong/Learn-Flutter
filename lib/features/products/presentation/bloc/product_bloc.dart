import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/usecases/filter_products_by_category_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/get_all_products_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/get_categories_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/search_products_usecase.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_event.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_state.dart';

/// The Business Logic Component for handling product data.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetAllProductsUseCase _getAllProductsUseCase;
  final SearchProductsUseCase _searchProductsUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final FilterProductsByCategoryUseCase _filterProductsByCategoryUseCase;

  ProductBloc({
    required GetAllProductsUseCase getAllProductsUseCase,
    required SearchProductsUseCase searchProductsUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
    required FilterProductsByCategoryUseCase filterProductsByCategoryUseCase,
  })  : _getAllProductsUseCase = getAllProductsUseCase,
        _searchProductsUseCase = searchProductsUseCase,
        _getCategoriesUseCase = getCategoriesUseCase,
        _filterProductsByCategoryUseCase = filterProductsByCategoryUseCase,
        super(ProductInitial()) {
    on<GetAllProductsRequested>(_onGetAllProductsRequested);
    on<SearchProductsRequested>(_onSearchProductsRequested);
    on<FilterProductsByCategory>(_onFilterProductsByCategory);
  }

  Future<void> _onGetAllProductsRequested(
    GetAllProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    await _fetchProductsAndCategories(emit, _getAllProductsUseCase(NoParams()));
  }

  Future<void> _onSearchProductsRequested(
    SearchProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    await _fetchProductsAndCategories(
        emit, _searchProductsUseCase(SearchProductsParams(query: event.query)));
  }

  Future<void> _onFilterProductsByCategory(
    FilterProductsByCategory event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    await _fetchProductsAndCategories(emit,
        _filterProductsByCategoryUseCase(FilterProductsByCategoryParams(categoryId: event.categoryId)));
  }

  Future<void> _fetchProductsAndCategories(
    Emitter<ProductState> emit,
    Future<Either<Failure, List<ProductEntity>>> productFuture,
  ) async {
    final results = await Future.wait([
      productFuture,
      _getCategoriesUseCase(NoParams()),
    ]);

    final productResult = results[0] as Either<Failure, List<ProductEntity>>;
    final categoryResult = results[1] as Either<Failure, List<CategoryEntity>>;

    productResult.fold(
      (failure) => emit(ProductError(message: failure.message)),
      (products) {
        categoryResult.fold(
          (categoryFailure) =>
              emit(ProductError(message: categoryFailure.message)),
          (categories) =>
              emit(ProductLoaded(products: products, categories: categories)),
        );
      },
    );
  }
}
