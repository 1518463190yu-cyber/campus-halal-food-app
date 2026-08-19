/// main.dart
/// Application entry point for Campus Halal Food Mobile Order and Loyalty App.
/// Initializes Firebase, configures providers, and sets up routing.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

// Services
import 'services/firebase_service.dart';
import 'services/notification_service.dart';
import 'services/location_service.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';

// Utils
import 'utils/theme.dart';
import 'utils/constants.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/stall_list_screen.dart';
import 'screens/stall_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/coupons_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/merchant_dashboard_screen.dart';
import 'screens/merchant_orders_screen.dart';
import 'screens/merchant_stats_screen.dart';

void main() async {
  // Ensure Flutter bindings are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseService.initialize();

  // Initialize notification service
  await NotificationService().initialize();

  // Initialize location service
  await LocationService().getCurrentLocation();

  runApp(const CampusFoodApp());
}

class CampusFoodApp extends StatelessWidget {
  const CampusFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth state
        ChangeNotifierProvider<AuthProvider>(
          create: (_) {
            final provider = AuthProvider();
            provider.initAuthListener();
            return provider;
          },
        ),
        // Cart state
        ChangeNotifierProvider<CartProvider>(
          create: (_) => CartProvider(),
        ),
        // Order state
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,

        // Theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,

        // Initial route
        home: const SplashScreen(),

        // Named routes
        routes: {
          AppStrings.routeSplash: (_) => const SplashScreen(),
          AppStrings.routeLogin: (_) => const LoginScreen(),
          AppStrings.routeHome: (_) => const HomeScreen(),
          AppStrings.routeStallList: (_) => const StallListScreen(),
          AppStrings.routeSearch: (_) => const SearchScreen(),
          AppStrings.routeCart: (_) => const CartScreen(),
          AppStrings.routeCoupons: (_) => const CouponsScreen(),
          AppStrings.routeRewards: (_) => const RewardsScreen(),
          AppStrings.routeProfile: (_) => const ProfileScreen(),
          AppStrings.routeMerchantDashboard: (_) =>
              const MerchantDashboardScreen(),
          AppStrings.routeMerchantOrders: (_) =>
              const MerchantOrdersScreen(stallId: ''),
          AppStrings.routeMerchantStats: (_) =>
              const MerchantStatsScreen(stallId: ''),
        },

        // Dynamic route generation for screens requiring arguments
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppStrings.routeStallDetail:
              final stall = settings.arguments;
              if (stall != null) {
                return MaterialPageRoute(
                  builder: (_) => StallDetailScreen(stall: stall as dynamic),
                );
              }
              return MaterialPageRoute(
                builder: (_) => const StallListScreen(),
              );

            case AppStrings.routeCheckout:
              return MaterialPageRoute(
                builder: (_) => const CheckoutScreen(),
              );

            case AppStrings.routeOrderConfirmation:
              final orderId = settings.arguments as String?;
              return MaterialPageRoute(
                builder: (_) => OrderConfirmationScreen(orderId: orderId ?? ''),
              );

            case AppStrings.routeOrderTracking:
              final orderId = settings.arguments as String?;
              return MaterialPageRoute(
                builder: (_) => OrderTrackingScreen(orderId: orderId ?? ''),
              );

            default:
              return MaterialPageRoute(
                builder: (_) => const SplashScreen(),
              );
          }
        },
      ),
    );
  }
}
