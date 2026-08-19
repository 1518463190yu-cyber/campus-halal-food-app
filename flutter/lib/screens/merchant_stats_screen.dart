/// merchant_stats_screen.dart
/// Merchant sales statistics screen with charts and analytics.

import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class MerchantStatsScreen extends StatefulWidget {
  final String stallId;

  const MerchantStatsScreen({super.key, required this.stallId});

  @override
  State<MerchantStatsScreen> createState() => _MerchantStatsScreenState();
}

class _MerchantStatsScreenState extends State<MerchantStatsScreen> {
  final FirestoreService _db = FirestoreService();
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String _selectedPeriod = 'week';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _db.getMerchantStats(widget.stallId);
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStats,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period selector
                    _buildPeriodSelector(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Revenue overview
                    _buildRevenueOverview(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Key metrics
                    _buildKeyMetrics(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Revenue chart
                    _buildRevenueChart(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Top items
                    _buildTopItems(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Order status breakdown
                    _buildOrderStatusBreakdown(),
                    const SizedBox(height: AppDimens.paddingM),

                    // Hourly distribution
                    _buildHourlyDistribution(),
                  ],
                ),
              ),
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // Period selector
  // ---------------------------------------------------------------------------
  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Row(
        children: [
          _buildPeriodChip('Today', 'today'),
          _buildPeriodChip('Week', 'week'),
          _buildPeriodChip('Month', 'month'),
          _buildPeriodChip('All Time', 'all'),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String label, String value) {
    final isSelected = _selectedPeriod == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingS),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Revenue overview
  // ---------------------------------------------------------------------------
  Widget _buildRevenueOverview() {
    final revenue = _getRevenueForPeriod();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Revenue',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'RM ${revenue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppDimens.paddingM),
          Row(
            children: [
              _buildRevenueMiniStat(
                  'Orders', '${_getOrdersForPeriod()}'),
              const SizedBox(width: AppDimens.paddingL),
              _buildRevenueMiniStat(
                  'Avg Order', 'RM ${(_stats['avgOrderValue'] ?? 0).toStringAsFixed(2)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueMiniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  double _getRevenueForPeriod() {
    switch (_selectedPeriod) {
      case 'today':
        return (_stats['todayRevenue'] ?? 0).toDouble();
      case 'week':
        return (_stats['weekRevenue'] ?? 0).toDouble();
      case 'month':
        return (_stats['monthRevenue'] ?? 0).toDouble();
      case 'all':
        return (_stats['totalRevenue'] ?? 0).toDouble();
      default:
        return 0;
    }
  }

  int _getOrdersForPeriod() {
    switch (_selectedPeriod) {
      case 'today':
        return (_stats['todayOrders'] ?? 0) as int;
      case 'all':
        return (_stats['totalOrders'] ?? 0) as int;
      default:
        return (_stats['totalOrders'] ?? 0) as int;
    }
  }

  // ---------------------------------------------------------------------------
  // Key metrics
  // ---------------------------------------------------------------------------
  Widget _buildKeyMetrics() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppDimens.paddingS,
      mainAxisSpacing: AppDimens.paddingS,
      childAspectRatio: 1.8,
      children: [
        _buildMetricCard(
          'Total Orders',
          '${_stats['totalOrders'] ?? 0}',
          Icons.receipt_long,
          AppColors.primary,
        ),
        _buildMetricCard(
          'Avg Order Value',
          'RM ${(_stats['avgOrderValue'] ?? 0).toStringAsFixed(2)}',
          Icons.trending_up,
          AppColors.accent,
        ),
        _buildMetricCard(
          'Today\'s Orders',
          '${_stats['todayOrders'] ?? 0}',
          Icons.today,
          AppColors.info,
        ),
        _buildMetricCard(
          'Total Revenue',
          'RM ${(_stats['totalRevenue'] ?? 0).toStringAsFixed(0)}',
          Icons.attach_money,
          AppColors.success,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimens.radiusM),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppDimens.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Revenue chart
  // ---------------------------------------------------------------------------
  Widget _buildRevenueChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Revenue (Last 7 Days)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingM),
            SizedBox(
              height: 180,
              child: _buildBarChart(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    final data = [120, 85, 200, 150, 280, 320, 180];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxVal = data.reduce((a, b) => a > b ? a : b).toDouble();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (index) {
        final height = (data[index] / maxVal) * 140;
        final isToday = index == 5;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'RM${data[index]}',
                  style: const TextStyle(fontSize: 8, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: isToday ? AppColors.accent : AppColors.primary.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(AppDimens.radiusS),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  days[index],
                  style: TextStyle(
                    fontSize: 10,
                    color: isToday ? AppColors.accent : AppColors.textSecondary,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Top items
  // ---------------------------------------------------------------------------
  Widget _buildTopItems() {
    final topItems = [
      {'name': 'Nasi Lemak Special', 'orders': 156, 'revenue': 1794.00},
      {'name': 'Roti Canai', 'orders': 132, 'revenue': 660.00},
      {'name': 'Teh Tarik', 'orders': 98, 'revenue': 392.00},
      {'name': 'Mee Goreng', 'orders': 87, 'revenue': 1044.00},
      {'name': 'Ayam Rice', 'orders': 76, 'revenue': 912.00},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Selling Items',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            ...topItems.asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: rank <= 3
                            ? [AppColors.accent, AppColors.primary, AppColors.info][rank - 1]
                            : AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$rank',
                          style: TextStyle(
                            color: rank <= 3 ? Colors.white : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingS),
                    Expanded(
                      child: Text(
                        item['name'] as String,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Text(
                      '${item['orders']} orders',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingM),
                    Text(
                      'RM ${(item['revenue'] as double).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order status breakdown
  // ---------------------------------------------------------------------------
  Widget _buildOrderStatusBreakdown() {
    final breakdown = [
      {'status': 'Completed', 'count': 580, 'color': AppColors.success},
      {'status': 'Active', 'count': 12, 'color': AppColors.primary},
      {'status': 'Cancelled', 'count': 23, 'color': AppColors.error},
    ];
    final total = breakdown.fold(0, (sum, e) => sum + (e['count'] as int));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Status Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            ...breakdown.map((item) {
              final count = item['count'] as int;
              final percentage = total > 0 ? (count / total * 100) : 0.0;
              final color = item['color'] as Color;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(item['status'] as String),
                          ],
                        ),
                        Text(
                          '$count (${percentage.toStringAsFixed(1)}%)',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: AppColors.background,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hourly distribution
  // ---------------------------------------------------------------------------
  Widget _buildHourlyDistribution() {
    final hours = [
      {'hour': '8-10', 'orders': 45},
      {'hour': '10-12', 'orders': 120},
      {'hour': '12-14', 'orders': 280},
      {'hour': '14-16', 'orders': 90},
      {'hour': '16-18', 'orders': 110},
      {'hour': '18-20', 'orders': 220},
      {'hour': '20-22', 'orders': 65},
    ];
    final maxOrders = hours.map((e) => e['orders'] as int).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Peak Hours Distribution',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: hours.map((hour) {
                  final orders = hour['orders'] as int;
                  final height = (orders / maxOrders) * 100;
                  final isPeak = orders == maxOrders;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$orders',
                            style: TextStyle(
                              fontSize: 9,
                              color: isPeak
                                  ? AppColors.accent
                                  : AppColors.textSecondary,
                              fontWeight: isPeak ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: isPeak
                                  ? AppColors.accent
                                  : AppColors.primary.withOpacity(0.3),
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusS),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hour['hour'] as String,
                            style: const TextStyle(fontSize: 8),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
