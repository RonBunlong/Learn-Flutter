import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_bloc.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_event_state.dart';
import 'package:vibebuy/features/favorite/presentation/widget/favorite_cart_widget.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/empty_state_widget.dart';
import 'package:vibebuy/shared/widgets/error_display_widget.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<FavoriteBloc>().add(LoadFavorites(userId: authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorite),
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<FavoriteBloc, FavoriteState>(
        builder: (context, state) {
          if (state is FavoriteLoading || state is FavoriteInitial) {
            return const LoadingIndicator();
          }
          if (state is FavoriteError) {
            return ErrorDisplayWidget(message: state.message);
          }
          if (state is FavoriteLoaded) {
            if (state.favoriteProducts.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.favorite_border,
                message: 'Your favorite items will appear here.',
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(AppDimensions.p8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppDimensions.p8,
                mainAxisSpacing: AppDimensions.p8,
                childAspectRatio: 0.7,
              ),
              itemCount: state.favoriteProducts.length,
              itemBuilder: (context, index) {
                final product = state.favoriteProducts[index];
                return FavoriteCard(
                  product: product,
                  categories:  [], 
                  onTap: () {
                    context.push('${AppRoutes.productDetail}/${product.id}');
                  },
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
