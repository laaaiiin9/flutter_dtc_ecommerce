// Global constants for app.
class AppConstants {

  AppConstants._();

  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing10 = 10.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing28 = 28.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;

  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  static const double radiusCircle = 100.0;

  static const Duration splashDelay = Duration(seconds: 2);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);

  static const String colUsers = 'users';
  static const String colProducts = 'products';
  static const String colCategories = 'categories';
  static const String colOrders = 'orders';
  static const String colBanners = 'banners';
  static const String colCart = 'cart';
  static const String colAddresses = 'addresses';

  static const String roleCustomer = 'customer';
  static const String roleAdmin = 'admin';

  static const String providerEmail = 'email';
  static const String providerGoogle = 'google.com';

  static const String statusPending = 'pending';
  static const String statusProcessing = 'processing';
  static const String statusPacked = 'packed';
  static const String statusShipped = 'shipped';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  static const List<String> orderStatuses = [
    statusPending,
    statusProcessing,
    statusPacked,
    statusShipped,
    statusDelivered,
    statusCancelled,
  ];

  static const double freeShippingThreshold = 500.0;
  static const double shippingFee = 20.0;

  static const String placeholderImage =
      'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?q=80&w=600&auto=format&fit=crop';

  static const String appName = 'HomeEase';
  static const String appTagline = 'Premium Appliances & Furniture';
  static const String currencySymbol = '\$';

  static const String storageProducts = 'products';
  static const String storageCategories = 'categories';
  static const String storageBanners = 'banners';
  static const String storageAvatars = 'avatars';

  static const double adminSidebarBreakpoint = 900.0;

  static const int productGridColumns = 2;
  static const double productCardAspectRatio = 0.72;
}
