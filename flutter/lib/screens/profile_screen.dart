/// profile_screen.dart
/// User profile screen with account info, settings, and order history.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../utils/constants.dart';
import '../widgets/bottom_nav_bar.dart';
import 'order_tracking_screen.dart';
import 'coupons_screen.dart';
import 'rewards_screen.dart';
import 'login_screen.dart';
import 'merchant_dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 4;

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider =
        Provider.of<OrderProvider>(context, listen: false);
    if (authProvider.user != null) {
      orderProvider.loadUserOrders(authProvider.user!.id);
    }
  }

  // ---------------------------------------------------------------------------
  // Show edit dialog
  // ---------------------------------------------------------------------------
  void _showEditProfile(BuildContext context, AuthProvider authProvider) {
    final nameController =
        TextEditingController(text: authProvider.user?.name ?? '');
    final phoneController =
        TextEditingController(text: authProvider.user?.phone ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await authProvider.updateProfile(
                name: nameController.text.trim(),
                phone: phoneController.text.trim(),
              );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated!')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_outline, size: 64),
              const SizedBox(height: AppDimens.paddingM),
              const Text('Please sign in'),
              const SizedBox(height: AppDimens.paddingM),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: const Text('Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Profile header
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: () {
                          // Change avatar
                        },
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: user.avatarUrl.isNotEmpty
                              ? ClipOval(
                                  child: Image.network(
                                    user.avatarUrl,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    user.initials,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: AppDimens.paddingS),
                      Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: AppDimens.paddingS),
                      // Tier badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingM,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusRound),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.stars, color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${user.tier} | ${user.loyaltyPoints} pts',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () => _showEditProfile(context, authProvider),
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick stats
                  _buildQuickStats(user),
                  const SizedBox(height: AppDimens.paddingM),

                  // Menu items
                  _buildMenuSection(context, user, authProvider, orderProvider),

                  const SizedBox(height: AppDimens.paddingM),

                  // Recent orders
                  _buildRecentOrders(context, orderProvider),

                  const SizedBox(height: AppDimens.paddingM),

                  // Merchant portal
                  if (user.isMerchant) _buildMerchantPortal(context),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        cartItemCount: 0,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick stats
  // ---------------------------------------------------------------------------
  Widget _buildQuickStats(user) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard('Orders', '${user.totalOrders}', Icons.shopping_bag),
        ),
        const SizedBox(width: AppDimens.paddingS),
        Expanded(
          child: _buildStatCard('Spent', 'RM${user.totalSpent.toStringAsFixed(0)}', Icons.payments),
        ),
        const SizedBox(width: AppDimens.paddingS),
        Expanded(
          child: _buildStatCard('Points', '${user.loyaltyPoints}', Icons.stars),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu section
  // ---------------------------------------------------------------------------
  Widget _buildMenuSection(
      BuildContext context, user, authProvider, orderProvider) {
    return Card(
      child: Column(
        children: [
          _buildMenuTile(
            Icons.person_outline,
            'Account Settings',
            'Edit profile, change campus',
            onTap: () => _showEditProfile(context, authProvider),
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.local_offer_outlined,
            'My Coupons',
            'View claimed coupons',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CouponsScreen()),
            ),
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.stars_outlined,
            'Rewards & Points',
            'View loyalty points & tier',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RewardsScreen()),
            ),
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.notifications_outlined,
            'Notifications',
            'Manage push notifications',
            onTap: () {},
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.help_outline,
            'Help & Support',
            'FAQs, contact us',
            onTap: () {},
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.info_outline,
            'About',
            'App version & terms',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppStrings.appName,
                applicationVersion: '1.0.0',
                applicationLegalese: 'Campus Halal Food - Klang Valley',
              );
            },
          ),
          const Divider(height: 1, indent: AppDimens.paddingM),
          _buildMenuTile(
            Icons.logout,
            'Sign Out',
            '',
            isDestructive: true,
            onTap: () => _showSignOutDialog(context, authProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : AppColors.primary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? AppColors.error : AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(subtitle, style: const TextStyle(fontSize: 12))
          : null,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }

  // ---------------------------------------------------------------------------
  // Recent orders
  // ---------------------------------------------------------------------------
  Widget _buildRecentOrders(BuildContext context, OrderProvider orderProvider) {
    final allOrders = [...orderProvider.activeOrders, ...orderProvider.orderHistory];
    final recent = allOrders.take(3).toList();

    if (recent.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          child: Column(
            children: [
              const Icon(Icons.receipt_long, color: AppColors.textHint, size: 40),
              const SizedBox(height: AppDimens.paddingS),
              const Text('No orders yet'),
              const SizedBox(height: AppDimens.paddingS),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Start Ordering'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Orders',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            ...recent.map((order) => Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: _getStatusColor(order.status),
                        child: Icon(_getStatusIcon(order.status),
                            color: Colors.white, size: 20),
                      ),
                      title: Text(
                        order.stallName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${order.totalItems} items  |  ${order.formattedTotal}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        order.status.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: _getStatusColor(order.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderTrackingScreen(orderId: order.id),
                        ),
                      ),
                    ),
                    if (order != recent.last)
                      const Divider(height: 1),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Merchant portal
  // ---------------------------------------------------------------------------
  Widget _buildMerchantPortal(BuildContext context) {
    return Card(
      color: AppColors.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.store, color: AppColors.primary),
                SizedBox(width: AppDimens.paddingS),
                Text(
                  'Merchant Portal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            const Text(
              'Manage your stall, orders, and view statistics',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MerchantDashboardScreen()),
                ),
                icon: const Icon(Icons.dashboard),
                label: const Text('Open Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sign out dialog
  // ---------------------------------------------------------------------------
  void _showSignOutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status helpers
  // ---------------------------------------------------------------------------
  Color _getStatusColor(status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.accepted:
        return AppColors.info;
      case OrderStatus.preparing:
        return AppColors.accent;
      case OrderStatus.ready:
        return AppColors.success;
      case OrderStatus.completed:
        return AppColors.primary;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData _getStatusIcon(status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.accepted:
        return Icons.check_circle_outline;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.ready:
        return Icons.shopping_bag;
      case OrderStatus.completed:
        return Icons.done_all;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }
}
