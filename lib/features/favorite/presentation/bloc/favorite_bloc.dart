import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/favorite/domain/usecases/favorite_usecases.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_event_state.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final GetFavoritesUseCase _getFavoritesUseCase;
  final AddFavoriteUseCase _addFavoriteUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;
  final AuthBloc _authBloc;
  late StreamSubscription _authSubscription;

  // CORRECTED: The constructor now has the correct parameters.
  FavoriteBloc({
    required GetFavoritesUseCase getFavoritesUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
    required AuthBloc authBloc,
  })  : _getFavoritesUseCase = getFavoritesUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase,
        _authBloc = authBloc,
        super(FavoriteInitial()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);

    _authSubscription = _authBloc.stream.listen((authState) {
      if (authState is AuthAuthenticated) {
        add(LoadFavorites(userId: authState.user.id));
      } else if (authState is AuthUnauthenticated) {
        // ignore: invalid_use_of_visible_for_testing_member
        emit(const FavoriteLoaded(favoriteProducts: []));
      }
    });
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }

  Future<void> _onLoadFavorites(
      LoadFavorites event, Emitter<FavoriteState> emit) async {
    emit(FavoriteLoading());
    final result = await _getFavoritesUseCase(event.userId);
    result.fold(
      (failure) => emit(FavoriteError(message: failure.message)),
      (products) => emit(FavoriteLoaded(favoriteProducts: products)),
    );
  }

  Future<void> _onToggleFavorite(
      ToggleFavorite event, Emitter<FavoriteState> emit) async {
    final currentState = state;
    if (currentState is FavoriteLoaded) {
      final isCurrentlyFavorite =
          currentState.favoriteProducts.any((p) => p.id == event.product.id);

      if (isCurrentlyFavorite) {
        await _removeFavoriteUseCase(RemoveFavoriteParams(
            userId: event.userId, productId: event.product.id));
      } else {
        await _addFavoriteUseCase(
            AddFavoriteParams(userId: event.userId, product: event.product));
      }
      add(LoadFavorites(userId: event.userId));
    }
  }
}
