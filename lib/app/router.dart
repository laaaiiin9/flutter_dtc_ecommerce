// Routing and navigation definitions for the application.
import 'package:app/features/splash/splash_screen.dart';
import 'package:app/features/auth/login_screen.dart';
import 'package:app/features/auth/register_screen.dart';
import 'package:app/features/auth/forgot_password_screen.dart';

import 'package:app/features/customer/home/home_screen.dart';
import 'package:app/features/customer/categories/category_products_screen.dart';
import 'package:app/features/customer/product/product_details_screen.dart';
import 'package:app/features/customer/cart/cart_screen.dart';
import 'package:app/features/customer/checkout/checkout_screen.dart';
import 'package:app/features/customer/orders/orders_screen.dart';
import 'package:app/features/customer/profile/profile_screen.dart';
import 'package:app/features/customer/wishlist/wishlist_screen.dart';
import 'package:app/features/customer/addresses/addresses_screen.dart';
import 'package:app/features/customer/settings/settings_screen.dart';
import 'package:app/features/customer/notifications/notifications_screen.dart';

import 'package:app/features/admin/admin_shell.dart';

import 'package:flutter/material.dart';
import 'routes.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {

      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppRoutes.categoryProducts:
        return MaterialPageRoute(
          builder: (_) => const CategoryProductsScreen(),
          settings: settings,
        );

      case AppRoutes.productDetails:
        return MaterialPageRoute(
          builder: (_) => const ProductDetailsScreen(),
          settings: settings,
        );

      case AppRoutes.cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());

      case AppRoutes.checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());

      case AppRoutes.orders:
        return MaterialPageRoute(builder: (_) => const OrdersScreen());

      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case AppRoutes.wishlist:
        return MaterialPageRoute(builder: (_) => const WishlistScreen());

      case AppRoutes.addresses:
        return MaterialPageRoute(builder: (_) => const AddressesScreen());

      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      case AppRoutes.adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminShell());

      case AppRoutes.orderDetails:
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'No route defined for ${settings.name}',
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
            ),
          ),
        );
    }
  }
}
