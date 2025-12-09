import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/authentication/presentation/pages/login_page.dart';
import 'package:vibebuy/features/authentication/presentation/pages/signup_page.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/presentation/pages/cart_page.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/checkout/presentation/pages/add_edit_address_page.dart';
import 'package:vibebuy/features/checkout/presentation/pages/checkout_page.dart';
import 'package:vibebuy/features/checkout/presentation/pages/order_confirmation_page.dart';
import 'package:vibebuy/features/checkout/presentation/pages/shipping_address_page.dart';
import 'package:vibebuy/features/favorite/presentation/pages/favorite_page.dart';
import 'package:vibebuy/features/message/presentation/pages/chat_page.dart';
import 'package:vibebuy/features/message/presentation/pages/message_page.dart';
import 'package:vibebuy/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:vibebuy/features/products/presentation/pages/all_categories_page.dart';
import 'package:vibebuy/features/products/presentation/pages/category_products_page.dart';
import 'package:vibebuy/features/products/presentation/pages/product_detail_page.dart';
import 'package:vibebuy/features/products/presentation/pages/product_list_page.dart';
import 'package:vibebuy/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:vibebuy/features/profile/presentation/pages/order_detail_page.dart';
import 'package:vibebuy/features/profile/presentation/pages/order_history_page.dart';
import 'package:vibebuy/features/profile/presentation/pages/profile_page.dart';
import 'package:vibebuy/features/profile/presentation/pages/profile_picture_view_page.dart';
import 'package:vibebuy/features/search/presentation/pages/search_page.dart';
import 'package:vibebuy/features/settings/presentation/pages/settings_page.dart';
import 'package:vibebuy/features/splash/presentation/pages/splash_page.dart';
import 'package:vibebuy/shared/widgets/main_layout_page.dart';

class AppRouter {
  final AuthBloc authBloc;
  GoRouter? _router;

  AppRouter({required this.authBloc});

  GoRouter get router {
    _router ??= GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      refreshListenable: _GoRouterRefreshStream(authBloc.stream),
      routes: [
        /// Main layout with bottom nav
        ShellRoute(
          builder: (context, state, child) => MainLayoutPage(child: child),
          routes: [
            GoRoute(
                path: AppRoutes.home,
                builder: (_, __) => const ProductListPage()),
            GoRoute(
                path: AppRoutes.message,
                builder: (_, __) => const MessagePage()),
            GoRoute(
                path: AppRoutes.favorite,
                builder: (_, __) => const FavoritePage()),
            GoRoute(path: AppRoutes.cart, builder: (_, __) => const CartPage()),
            GoRoute(
                path: AppRoutes.profile,
                builder: (_, __) => const ProfilePage()),
          ],
        ),

        /// Standalone pages
        GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),
        GoRoute(
            path: AppRoutes.onboarding,
            builder: (_, __) => const WelcomePage()),
        GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginPage()),
        GoRoute(path: AppRoutes.signup, builder: (_, __) => const SignUpPage()),
        GoRoute(
          // The path now includes a parameter for the category ID
          path: '/category-products/:id',
          builder: (context, state) {
            final categoryId = state.pathParameters['id']!;
            // The category name is passed as 'extra' data
            final categoryName = state.extra as String;
            return CategoryProductsPage(
              categoryId: categoryId,
              categoryName: categoryName,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.supportChat,
          builder: (context, state) => const ChatPage(),
        ),
        GoRoute(
          path: AppRoutes.search,
          builder: (context, state) => const SearchPage(),
        ),
        GoRoute(
          path: '/product-detail/:id',
          builder: (context, state) {
            final productId = state.pathParameters['id']!;
            return ProductDetailPage(productId: productId);
          },
        ),
        GoRoute(
          path: AppRoutes.allCategories,
          builder: (_, __) => const AllCategoriesPage(),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) {
            final items = state.extra as List<CartItemEntity>;
            return CheckoutPage(items: items);
          },
        ),
        GoRoute(
          path: AppRoutes.orderConfirmation,
          builder: (context, state) {
            final order = state.extra as OrderEntity;
            return OrderConfirmationPage(order: order);
          },
        ),
        GoRoute(
            path: AppRoutes.orderHistory,
            builder: (_, __) => const OrderHistoryPage()),
        GoRoute(
          path: '${AppRoutes.orderDetail}/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return OrderDetailPage(orderId: id);
          },
        ),
        GoRoute(
            path: AppRoutes.shippingAddress,
            builder: (_, __) => const ShippingAddressPage()),
        GoRoute(
          path: AppRoutes.addEditAddress,
          builder: (context, state) {
            AddressEntity? addressToEdit;
            LatLng? mapLocation;

            // Check what type of data was passed
            if (state.extra is AddressEntity) {
              addressToEdit = state.extra as AddressEntity;
            } else if (state.extra is LatLng) {
              mapLocation = state.extra as LatLng;
            }

            return AddEditAddressPage(
              address: addressToEdit,
              initialLocation:
                  mapLocation, // You need to add this param to your page
            );
          },
        ),
        GoRoute(
          path: AppRoutes.editProfile,
          builder: (context, state) {
            final user = state.extra as UserEntity;
            return EditProfilePage(user: user);
          },
        ),
        GoRoute(
          path: AppRoutes.viewProfilePicture,
          builder: (context, state) {
            final imageUrl = state.extra as String;
            return ProfilePictureViewPage(imageUrl: imageUrl);
          },
        ),
        GoRoute(
            path: AppRoutes.settings, builder: (_, __) => const SettingsPage()),
      ],

      /// CORRECTED: This redirect logic is more robust and handles all states correctly.
      redirect: (context, state) async {
        final prefs = await SharedPreferences.getInstance();

// ignore: unused_local_variable

        final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;

        final location = state.matchedLocation;

        final authState = authBloc.state;
        final isAuthenticated = authState is AuthAuthenticated;
        final isGuest = authState is AuthGuest;

        final isAuthPage =
            location == AppRoutes.login || location == AppRoutes.signup;

        final isSplash = location == AppRoutes.splash;

        final isOnboarding = location == AppRoutes.onboarding;

        final protectedRoutes = [
          '/profile',
          '/checkout',
          '/order-history',
          '/shipping-address'
        ];

        // Show onboarding only once

        if (!seenOnboarding && !isOnboarding && !isSplash) {
          return AppRoutes.onboarding;
        }

        if (isGuest) {
          if (isAuthPage || isSplash || isOnboarding) {
            return AppRoutes.home;
          }
          if (protectedRoutes.contains(location)) {
            return AppRoutes.login;
          }
          return null;
        }

        if (isAuthenticated) {
          if (isAuthPage || isSplash || isOnboarding) {
            return AppRoutes.home;
          }
        } else {
          if (!isAuthPage && !isOnboarding && !isSplash) {
            return AppRoutes.login;
          }
        }

        return null;
      },
    );

    return _router!;
  }
}

class _GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription _subscription;

  _GoRouterRefreshStream(Stream stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
