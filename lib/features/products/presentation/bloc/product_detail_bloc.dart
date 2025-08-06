import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/products/domain/usecases/get_product_detail_usecase.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_detail_event_state.dart';

// part 'product_detail_event.dart';
// part 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductDetailUseCase _getProductDetailUseCase;

  ProductDetailBloc({
    required GetProductDetailUseCase getProductDetailUseCase,
  })  : _getProductDetailUseCase = getProductDetailUseCase,
        super(ProductDetailInitial()) {
    on<GetProductDetailRequested>(_onGetProductDetailRequested);
  }

  Future<void> _onGetProductDetailRequested(
    GetProductDetailRequested event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(ProductDetailLoading());
    // CORRECTED: Correctly creating the params object for the use case.
    final result = await _getProductDetailUseCase(
        GetProductDetailParams(productId: event.productId));

    result.fold(
      (failure) => emit(ProductDetailError(message: failure.message)),
      (product) => emit(ProductDetailLoaded(product: product)),
    );
  }
}
