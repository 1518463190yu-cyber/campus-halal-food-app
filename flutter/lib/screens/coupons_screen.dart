/// coupons_screen.dart
/// Coupons screen showing available and claimed coupons.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../models/coupon.dart';
import '../utils/constants.dart';
import '../widgets/coupon_card.dart';

class CouponsScreen extends StatefulWidget {
  final bool selectable;

  const CouponsScreen({super.key, this.selectable = false});

  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  final FirestoreService _db = FirestoreService();
  List<Coupon> _availableCoupons = [];
  List<Map<String, dynamic>> _userCoupons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final coupons = await _db.getCoupons();

      final validCoupons = coupons.where((c) => c.isValid).toList();
      final expiredCoupons = coupons.where((c) => !c.isValid).toList();

      setState(() {
        _availableCoupons = validCoupons;
        _isLoading = false;
      });

      // Load user's claimed coupons
      if (authProvider.isLoggedIn) {
        // Stream user coupons
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Apply coupon (when selectable)
  // ---------------------------------------------------------------------------
  void _applyCoupon(Coupon coupon) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final success = cartProvider.applyCoupon(coupon);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Coupon "${coupon.title}" applied!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cartProvider.subtotal < coupon.minSpend
                  ? 'Minimum spend is RM ${coupon.minSpend.toStringAsFixed(2)}'
                  : 'This coupon cannot be applied to your current cart',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Claim coupon
  // ---------------------------------------------------------------------------
  Future<void> _claimCoupon(Coupon coupon) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return;

    try {
      await _db.claimCoupon(coupon.id, authProvider.user!.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coupon claimed successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadCoupons();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to claim: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Coupons & Offers'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Available'),
              Tab(text: 'My Coupons'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildAvailableTab(),
                  _buildMyCouponsTab(),
                ],
              ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Available coupons tab
  // ---------------------------------------------------------------------------
  Widget _buildAvailableTab() {
    if (_availableCoupons.isEmpty) {
      return _buildEmptyState(
        icon: Icons.local_offer_outlined,
        title: 'No Coupons Available',
        subtitle: 'Check back later for new offers',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      itemCount: _availableCoupons.length,
      itemBuilder: (context, index) {
        final coupon = _availableCoupons[index];
        return CouponCard(
          coupon: coupon,
          onTap: widget.selectable
              ? () => _applyCoupon(coupon)
              : null,
          onClaim: widget.selectable
              ? null
              : () => _claimCoupon(coupon),
          isUsable: true,
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // My coupons tab
  // ---------------------------------------------------------------------------
  Widget _buildMyCouponsTab() {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isLoggedIn) {
      return _buildEmptyState(
        icon: Icons.person_outline,
        title: 'Please Sign In',
        subtitle: 'Sign in to view your claimed coupons',
      );
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _db.streamUserCoupons(authProvider.user!.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final userCoupons = snapshot.data ?? [];

        if (userCoupons.isEmpty) {
          return _buildEmptyState(
            icon: Icons.local_offer_outlined,
            title: 'No Claimed Coupons',
            subtitle: 'Claim coupons from the Available tab',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppDimens.paddingM),
          itemCount: userCoupons.length,
          itemBuilder: (context, index) {
            final couponData = userCoupons[index];
            final coupon = couponData['coupon'] as Coupon;
            final userCouponId = couponData['userCouponId'] as String;

            return CouponCard(
              coupon: coupon,
              isClaimed: true,
              onTap: widget.selectable
                  ? () => _applyUserCoupon(coupon, userCouponId)
                  : null,
            );
          },
        );
      },
    );
  }

  void _applyUserCoupon(Coupon coupon, String userCouponId) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final success = cartProvider.applyCoupon(coupon, userCouponId: userCouponId);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Coupon "${coupon.title}" applied!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot apply this coupon'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textHint),
          const SizedBox(height: AppDimens.paddingM),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
