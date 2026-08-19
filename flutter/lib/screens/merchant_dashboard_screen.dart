/// merchant_dashboard_screen.dart
/// Merchant dashboard with overview stats, quick actions, and recent orders.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import 'merchant_orders_screen.dart';
import 'merchant_stats_screen.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  State<MerchantDashboardScreen> createState() =>
      _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  final FirestoreService _db = FirestoreService();
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String? _stallId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user != null) {
        // Get merchant's stall(s)
        final stalls = await _db.getStallsByMerchant(user.id);
        if (stalls.isNotEmpty) {
          _stallId = stalls.first.id;
          final stats = await _db.getMerchantStats(_stallId!);
          setState(() {
            _stats = stats;
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merchant Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stallId == null
              ? _buildNoStall()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppDimens.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Today's summary
                        _buildTodaySummary(),
                        const SizedBox(height: AppDimens.paddingM),

                        // Quick stats
                        _buildQuickStats(),
                        const SizedBox(height: AppDimens.paddingM),

                        // Quick actions
                        _buildQuickActions(),
                        const SizedBox(height: AppDimens.paddingM),

                        // Revenue chart placeholder
                        _buildRevenueChart(),
                        const SizedBox(height: AppDimens.paddingM),

                        // Recent orders preview
                        _buildRecentOrdersPreview(),
                      ],
                    ),
                  ),
                ),
    );
  }

  // ---------------------------------------------------------------------------
  // No stall
  // ---------------------------------------------------------------------------
  Widget _buildNoStall() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.store_mall_directory,
              size: 80, color: AppColors.textHint),
          const SizedBox(height: AppDimens.paddingM),
          const Text(
            'No Stall Linked',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          const Text(
            'Contact admin to set up your stall',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.paddingL),
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Today summary
  // ---------------------------------------------------------------------------
  Widget _buildTodaySummary() {
    final todayRevenue = _stats['todayRevenue'] ?? 0.0;
    final todayOrders = _stats['todayOrders'] ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s Revenue',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'RM ${todayRevenue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.paddingM),
          Row(
            children: [
              const Icon(Icons.shopping_bag, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                '$todayOrders orders today',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Spacer(),
              const Icon(Icons.trending_up, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              const Text(
                'View stats',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick stats
  // ---------------------------------------------------------------------------
  Widget _buildQuickStats() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: AppDimens.paddingS,
      mainAxisSpacing: AppDimens.paddingS,
      childAspectRatio: 1,
      children: [
        _buildStatCard(
          'Week Revenue',
          'RM ${(_stats['weekRevenue'] ?? 0).toStringAsFixed(0)}',
          Icons.calendar_today,
          AppColors.info,
        ),
        _buildStatCard(
          'Month Revenue',
          'RM ${(_stats['monthRevenue'] ?? 0).toStringAsFixed(0)}',
          Icons.date_range,
          AppColors.accent,
        ),
        _buildStatCard(
          'Total Orders',
          '${_stats['totalOrders'] ?? 0}',
          Icons.receipt_long,
          AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick actions
  // ---------------------------------------------------------------------------
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppDimens.paddingS),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Orders',
                Icons.list_alt,
                AppColors.primary,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MerchantOrdersScreen(stallId: _stallId!),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.paddingS),
            Expanded(
              child: _buildActionButton(
                'Statistics',
                Icons.bar_chart,
                AppColors.accent,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MerchantStatsScreen(stallId: _stallId!),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.paddingS),
            Expanded(
              child: _buildActionButton(
                'Menu',
                Icons.restaurant_menu,
                AppColors.info,
                () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingM),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimens.radiusM),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Revenue chart placeholder
  // ---------------------------------------------------------------------------
  Widget _buildRevenueChart() {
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
                  'Weekly Overview',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MerchantStatsScreen(stallId: _stallId!),
                    ),
                  ),
                  child: const Text('Details'),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            // Simple bar chart
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final heights = [0.6, 0.4, 0.8, 0.5, 0.9, 0.7, 0.3];
                  final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 120 * heights[index],
                            decoration: BoxDecoration(
                              color: index == 4
                                  ? AppColors.accent
                                  : AppColors.primary.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(AppDimens.radiusS),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            days[index],
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Recent orders preview
  // ---------------------------------------------------------------------------
  Widget _buildRecentOrdersPreview() {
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
                  'Pending Orders',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MerchantOrdersScreen(stallId: _stallId!),
                    ),
                  ),
                  child: const Text('View All'),
                ),
              ],
            ),
            const Divider(),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppDimens.paddingL),
                child: Column(
                  children: [
                    Icon(Icons.inbox, color: AppColors.textHint, size: 40),
                    SizedBox(height: AppDimens.paddingS),
                    Text(
                      'No pending orders',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
