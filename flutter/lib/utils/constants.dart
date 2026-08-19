/// constants.dart
/// Centralized constant definitions for the Campus Halal Food app.
/// Contains color palettes, dimensions, collection names, and enum values.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Brand Colors
// ---------------------------------------------------------------------------
class AppColors {
  AppColors._();

  // Primary brand color - Halal green
  static const Color primary = Color(0xFF0B8457);
  static const Color primaryDark = Color(0xFF086C47);
  static const Color primaryLight = Color(0xFF1AA372);

  // Accent color - appetizing orange
  static const Color accent = Color(0xFFF5A623);
  static const Color accentDark = Color(0xFFD88B0E);
  static const Color accentLight = Color(0xFFFFC04A);

  // Backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Rating star
  static const Color star = Color(0xFFFFB800);

  // Discount badge
  static const Color discount = Color(0xFFE53935);

  // Shadows
  static const Color shadow = Color(0x14000000);
}

// ---------------------------------------------------------------------------
// Dimensions & Spacing
// ---------------------------------------------------------------------------
class AppDimens {
  AppDimens._();

  // Padding
  static const double paddingXS = 4;
  static const double paddingS = 8;
  static const double paddingM = 16;
  static const double paddingL = 24;
  static const double paddingXL = 32;

  // Margin
  static const double marginS = 8;
  static const double marginM = 16;
  static const double marginL = 24;

  // Radius
  static const double radiusS = 8;
  static const double radiusM = 12;
  static const double radiusL = 16;
  static const double radiusXL = 24;
  static const double radiusRound = 100;

  // Icon sizes
  static const double iconS = 16;
  static const double iconM = 24;
  static const double iconL = 32;

  // Card elevation
  static const double elevationS = 2;
  static const double elevationM = 4;
  static const double elevationL = 8;

  // Avatar
  static const double avatarS = 32;
  static const double avatarM = 48;
  static const double avatarL = 72;
}

// ---------------------------------------------------------------------------
// Firestore Collection Names
// ---------------------------------------------------------------------------
class FirestoreCollections {
  FirestoreCollections._();

  static const String users = 'users';
  static const String stalls = 'stalls';
  static const String foodItems = 'food_items';
  static const String orders = 'orders';
  static const String coupons = 'coupons';
  static const String banners = 'banners';
  static const String categories = 'categories';
  static const String userCoupons = 'user_coupons';
  static const String reviews = 'reviews';
  static const String notifications = 'notifications';
}

// ---------------------------------------------------------------------------
// Food Categories
// ---------------------------------------------------------------------------
class FoodCategories {
  FoodCategories._();

  static const List<Map<String, dynamic>> categories = [
    {'id': 'all', 'name': 'All', 'icon': '🍔'},
    {'id': 'rice', 'name': 'Rice', 'icon': '🍚'},
    {'id': 'noodles', 'name': 'Noodles', 'icon': '🍜'},
    {'id': 'roti', 'name': 'Roti & Bread', 'icon': '🥖'},
    {'id': 'drinks', 'name': 'Drinks', 'icon': '🥤'},
    {'id': 'dessert', 'name': 'Dessert', 'icon': '🍰'},
    {'id': 'snacks', 'name': 'Snacks', 'icon': '🍟'},
    {'id': 'grill', 'name': 'Grill & BBQ', 'icon': '🍖'},
  ];
}

// ---------------------------------------------------------------------------
// Order Status
// ---------------------------------------------------------------------------
enum OrderStatus {
  pending,      // Order placed, waiting for merchant
  accepted,     // Merchant accepted the order
  preparing,    // Food is being prepared
  ready,        // Ready for pickup
  completed,    // Customer picked up
  cancelled,    // Order cancelled
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.pending:
        return 'Your order is waiting for confirmation';
      case OrderStatus.accepted:
        return 'Merchant has accepted your order';
      case OrderStatus.preparing:
        return 'Your food is being prepared';
      case OrderStatus.ready:
        return 'Please collect your order at the stall';
      case OrderStatus.completed:
        return 'Order completed. Enjoy your meal!';
      case OrderStatus.cancelled:
        return 'This order has been cancelled';
    }
  }

  int get step {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.accepted:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.ready:
        return 3;
      case OrderStatus.completed:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }
}

// ---------------------------------------------------------------------------
// Payment Methods
// ---------------------------------------------------------------------------
enum PaymentMethod {
  fpx,
  tngQR,
  grabPay,
  cashOnPickup,
}

extension PaymentMethodExtension on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.fpx:
        return 'FPX Online Banking';
      case PaymentMethod.tngQR:
        return 'Touch n Go QR';
      case PaymentMethod.grabPay:
        return 'GrabPay';
      case PaymentMethod.cashOnPickup:
        return 'Cash on Pickup';
    }
  }

  String get icon {
    switch (this) {
      case PaymentMethod.fpx:
        return '🏦';
      case PaymentMethod.tngQR:
        return '📱';
      case PaymentMethod.grabPay:
        return '🟢';
      case PaymentMethod.cashOnPickup:
        return '💵';
    }
  }
}

// ---------------------------------------------------------------------------
// Loyalty & Rewards
// ---------------------------------------------------------------------------
class LoyaltyConfig {
  LoyaltyConfig._();

  // Points earned per RM spent
  static const int pointsPerRinggit = 10;

  // Tiers
  static const int bronzeThreshold = 0;
  static const int silverThreshold = 1000;
  static const int goldThreshold = 5000;
  static const int platinumThreshold = 15000;

  static String getTier(int totalPoints) {
    if (totalPoints >= platinumThreshold) return 'Platinum';
    if (totalPoints >= goldThreshold) return 'Gold';
    if (totalPoints >= silverThreshold) return 'Silver';
    return 'Bronze';
  }

  static double getDiscountRate(String tier) {
    switch (tier) {
      case 'Platinum':
        return 0.15;
      case 'Gold':
        return 0.10;
      case 'Silver':
        return 0.05;
      default:
        return 0.0;
    }
  }
}

// ---------------------------------------------------------------------------
// App-wide string constants
// ---------------------------------------------------------------------------
class AppStrings {
  AppStrings._();

  static const String appName = 'Campus Halal Food';
  static const String appTagline = 'Order. Pick up. Earn rewards.';
  static const String currency = 'RM';

  // Routes
  static const String routeSplash = '/splash';
  static const String routeLogin = '/login';
  static const String routeHome = '/home';
  static const String routeStallList = '/stall-list';
  static const String routeStallDetail = '/stall-detail';
  static const String routeFoodDetail = '/food-detail';
  static const String routeSearch = '/search';
  static const String routeCart = '/cart';
  static const String routeCheckout = '/checkout';
  static const String routeOrderConfirmation = '/order-confirmation';
  static const String routeOrderTracking = '/order-tracking';
  static const String routeCoupons = '/coupons';
  static const String routeRewards = '/rewards';
  static const String routeProfile = '/profile';
  static const String routeMerchantDashboard = '/merchant-dashboard';
  static const String routeMerchantOrders = '/merchant-orders';
  static const String routeMerchantStats = '/merchant-stats';
}

// ---------------------------------------------------------------------------
// Klang Valley Campuses
// ---------------------------------------------------------------------------
class Campuses {
  Campuses._();

  static const List<Map<String, dynamic>> campuses = [
    {
      'id': 'um',
      'name': 'Universiti Malaya',
      'shortName': 'UM',
      'lat': 3.1186,
      'lng': 101.6534,
    },
    {
      'id': 'ukm',
      'name': 'Universiti Kebangsaan Malaysia',
      'shortName': 'UKM',
      'lat': 2.9304,
      'lng': 101.7867,
    },
    {
      'id': 'upm',
      'name': 'Universiti Putra Malaysia',
      'shortName': 'UPM',
      'lat': 2.9986,
      'lng': 101.7077,
    },
    {
      'id': 'usm',
      'name': 'Universiti Sains Malaysia',
      'shortName': 'USM',
      'lat': 3.1078,
      'lng': 101.7234,
    },
    {
      'id': 'uitm',
      'name': 'Universiti Teknologi MARA',
      'shortName': 'UiTM',
      'lat': 3.0686,
      'lng': 101.4944,
    },
    {
      'id': 'sunway',
      'name': 'Sunway University',
      'shortName': 'Sunway',
      'lat': 3.0686,
      'lng': 101.6083,
    },
    {
      'id': 'taylor',
      'name': 'Taylor\'s University',
      'shortName': 'Taylor\'s',
      'lat': 3.0642,
      'lng': 101.6178,
    },
    {
      'id': 'apu',
      'name': 'Asia Pacific University',
      'shortName': 'APU',
      'lat': 3.0567,
      'lng': 101.6178,
    },
  ];
}
