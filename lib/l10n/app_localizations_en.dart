// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'VibeBuy';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get home => 'Home';

  @override
  String get message => 'Message';

  @override
  String get favorite => 'Favorite';

  @override
  String get cart => 'Cart';

  @override
  String get profile => 'Profile';

  @override
  String get welcomeMessage => 'Welcome to VibeBuy!';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get username => 'Username';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get alreadyHaveAnAccount => 'Already have an account? ';

  @override
  String get dontHaveAnAccount => 'Don\'t have an account? ';

  @override
  String get signOut => 'Sign Out';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get checkout => 'Checkout';

  @override
  String get continueShopping => 'Continue Shopping';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get searchForProducts => 'Search for products...';

  @override
  String get categories => 'Categories';

  @override
  String get featuredProducts => 'Featured Products';

  @override
  String get newArrivals => 'New Arrivals';

  @override
  String get myOrders => 'My Orders';

  @override
  String get shippingAddress => 'Shipping Address';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get total => 'Total';

  @override
  String get loginSuccessful => 'Login Successful!';

  @override
  String get signupSuccessful => 'Signup Successful! Please log in.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get cartIsEmpty => 'Your cart is empty.';

  @override
  String get products => 'Products';

  @override
  String get details => 'Details';

  @override
  String get reviews => 'Reviews';

  @override
  String get viewAll => 'View All';

  @override
  String get requiredField => 'This field is required';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get settings => 'Settings';

  @override
  String get notifications => 'Notifications';

  @override
  String get appSettings => 'App Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get systemDefault => 'System Default';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get myAddresses => 'My Addresses';

  @override
  String get addAddress => 'Add New Address';

  @override
  String get description => 'Description';

  @override
  String get specifications => 'Specifications';

  @override
  String get size => 'Size';

  @override
  String get color => 'Color';

  @override
  String get quantity => 'Quantity';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get shippingOptions => 'Shipping Options';

  @override
  String get orderSummary => 'Order Summary';

  @override
  String get promoCode => 'Promo Code';

  @override
  String get apply => 'Apply';

  @override
  String get invalidPromoCode => 'Invalid Promo Code';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get processing => 'Processing';

  @override
  String get shipped => 'Shipped';

  @override
  String get shippingCost => 'Shipping Cost';

  @override
  String get delivered => 'Delivered';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get returned => 'Returned';

  @override
  String get noMessages => 'No Message';

  @override
  String get invalidEmailFormat => 'Invalid email format';

  @override
  String get passwordTooShort => 'Password is too short (min 6 characters)';

  @override
  String get ok => 'OK';

  @override
  String get all => 'All';

  @override
  String get changeTheme => 'Change Theme';

  @override
  String get changeThemeConfirmation =>
      'Changing the theme will reload the app. Continue?';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get changeLanguageConfirmation =>
      'Changing the language will reload the app. Continue?';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get clear => 'Clear';

  @override
  String get clearCartConfirmation =>
      'Are you sure you want to clear all items from your cart?';

  @override
  String get deleteItemConfirmation =>
      'Are you sure you want to delete this item?';

  @override
  String get onlyThreeDaysLeft => 'Only Three Days Left!';

  @override
  String get purchase => 'Purchase';

  @override
  String get seeAll => 'See All';

  @override
  String get deleteItem => 'Delete item';

  @override
  String get noProductsFound => 'No Products Found';

  @override
  String get somethingWentWrong => 'Something Went Wrong';

  @override
  String get selectVariant => 'Please select all options.';

  @override
  String itemAddedToCart(String productName) {
    return '$productName Added to cart ';
  }

  @override
  String removeItemConfirmation(Object productName) {
    return 'Are you sure you want to remove $productName from your cart?';
  }

  @override
  String deleteProductConfirmation(Object productName) {
    return 'Are you sure you want to remove $productName from your cart?';
  }

  @override
  String get orderedInformation => 'Ordered Information';

  @override
  String get orderId => 'Order ID';

  @override
  String get orderDate => 'Order Date';

  @override
  String get items => 'Items';

  @override
  String get orderedDetails => 'Ordered Details';
}
