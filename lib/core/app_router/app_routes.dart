/// Contains all the route paths used in the application.
/// Centralized to avoid typos and ease maintenance.
class AppRoutes {
  // Core
  static const String splash = '/splash';
  static const String error = '/error';

  // Auth
  static const String login = '/login';
  static const String signup = '/signup';

  // Shell (Main bottom nav)
  static const String home = '/home';
  static const String message = '/message';
  static const String favorite = '/favorite';
  static const String cart = '/cart';
  static const String profile = '/profile';

  // Features (non-shell)
  static const String productDetail = '/product-detail'; // used as base
  static const String categoryProducts = '/category-products/:id';
  static const String allCategories = '/all-categories';
  static const String orderHistory = '/order-history';
  static const String orderDetail = '/order-detail';
  static const String checkout = '/checkout';
  static const String shippingAddress = '/shipping-address';
  static const String orderConfirmation = '/order-confirmation';
  static const String addEditAddress = '/add-edit-address';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String viewProfilePicture = '/view-profile-picture';
  static const String onboarding = '/onboarding';
  static const String search = '/search';
  static const String supportChat = '/support-chart';

  // Helpers (optional but useful)
  static String productDetailWithId(String id) => '$productDetail/$id';
  static String orderDetailWithId(String id) => '$orderDetail/$id';
}
