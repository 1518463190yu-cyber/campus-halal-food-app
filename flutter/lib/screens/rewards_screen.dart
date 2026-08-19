/// rewards_screen.dart
/// Loyalty rewards screen showing points, tier, and reward history.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../utils/constants.dart';
import '../widgets/bottom_nav_bar.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _currentIndex = 3;

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
    // Navigation handled by parent
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view rewards')),
      );
    }

    final tier = user.tier;
    final discountRate = LoyaltyConfig.getDiscountRate(tier);
    final nextTierThreshold = _getNextTierThreshold(user.totalPoints);
    final progress = _getProgress(user.totalPoints);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: _getTierGradient(tier),
                ),
                child: SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Tier badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.paddingL,
                            vertical: AppDimens.paddingS,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                          child: Text(
                            '$tier Member',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingM),
                        // Points
                        const Text(
                          'Loyalty Points',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.loyaltyPoints}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tier progress
                  _buildTierProgress(tier, progress, nextTierThreshold, user.totalPoints),
                  const SizedBox(height: AppDimens.paddingM),

                  // Member benefits
                  _buildBenefitsCard(tier, discountRate),
                  const SizedBox(height: AppDimens.paddingM),

                  // Stats
                  _buildStatsCard(user),
                  const SizedBox(height: AppDimens.paddingM),

                  // How to earn
                  _buildHowToEarnCard(),
                  const SizedBox(height: AppDimens.paddingM),

                  // Recent orders
                  _buildRecentOrders(context, orderProvider),
                ],
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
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
  // Tier progress
  // ---------------------------------------------------------------------------
  Widget _buildTierProgress(
      String tier, double progress, int nextThreshold, int totalPoints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Tier: $tier',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (tier != 'Platinum')
                  Text(
                    '${nextThreshold - totalPoints} pts to next tier',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  const Text(
                    'Max tier reached!',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingS),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusRound),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: AppColors.background,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getTierColor(tier),
                ),
              ),
            ),
            const SizedBox(height: AppDimens.paddingS),
            // Tier milestones
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTierMilestone('Bronze', 0, tier),
                _buildTierMilestone('Silver', LoyaltyConfig.silverThreshold, tier),
                _buildTierMilestone('Gold', LoyaltyConfig.goldThreshold, tier),
                _buildTierMilestone('Platinum', LoyaltyConfig.platinumThreshold, tier),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTierMilestone(String name, int threshold, String currentTier) {
    final tiers = ['Bronze', 'Silver', 'Gold', 'Platinum'];
    final isReached = tiers.indexOf(currentTier) >= tiers.indexOf(name);
    final isCurrent = currentTier == name;

    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isReached ? _getTierColor(currentTier) : AppColors.background,
            border: Border.all(
              color: isCurrent ? _getTierColor(currentTier) : AppColors.textHint,
              width: isCurrent ? 2 : 1,
            ),
          ),
          child: isReached
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 2),
        Text(
          name,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? _getTierColor(currentTier) : AppColors.textHint,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Benefits card
  // ---------------------------------------------------------------------------
  Widget _buildBenefitsCard(String tier, double discountRate) {
    final benefits = _getTierBenefits(tier);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.card_giftcard, color: _getTierColor(tier)),
                const SizedBox(width: AppDimens.paddingS),
                const Text(
                  'Your Benefits',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...benefits.map((benefit) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          size: 16, color: AppColors.success),
                      const SizedBox(width: AppDimens.paddingS),
                      Expanded(
                        child: Text(
                          benefit,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stats card
  // ---------------------------------------------------------------------------
  Widget _buildStatsCard(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Account Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _buildStatRow('Total Orders', '${user.totalOrders}'),
            _buildStatRow('Total Spent', 'RM ${user.totalSpent.toStringAsFixed(2)}'),
            _buildStatRow('Average Order', 'RM ${user.averageOrderValue.toStringAsFixed(2)}'),
            _buildStatRow('Total Points Earned', '${user.totalPoints}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // How to earn
  // ---------------------------------------------------------------------------
  Widget _buildHowToEarnCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary),
                SizedBox(width: AppDimens.paddingS),
                Text(
                  'How to Earn Points',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.shopping_cart, size: 20, color: AppColors.accent),
                  SizedBox(width: AppDimens.paddingS),
                  Expanded(
                    child: Text(
                      'Earn ${LoyaltyConfig.pointsPerRinggit} points for every RM 1 spent',
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.local_offer, size: 20, color: AppColors.accent),
                  SizedBox(width: AppDimens.paddingS),
                  Expanded(
                    child: Text('Use points to redeem exclusive coupons'),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.trending_up, size: 20, color: AppColors.accent),
                  SizedBox(width: AppDimens.paddingS),
                  Expanded(
                    child: Text('Higher tiers unlock better discounts'),
                    ),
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
  // Recent orders
  // ---------------------------------------------------------------------------
  Widget _buildRecentOrders(BuildContext context, OrderProvider orderProvider) {
    final orders = orderProvider.orderHistory.take(5).toList();

    if (orders.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.paddingM),
          child: Center(
            child: Text(
              'No orders yet. Start ordering to earn points!',
              style: TextStyle(color: AppColors.textSecondary),
            ),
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
            const Text(
              'Recent Orders',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            ...orders.map((order) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.stallName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${order.totalItems} items',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            order.formattedTotal,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.stars,
                                  size: 12, color: AppColors.accent),
                              const SizedBox(width: 2),
                              Text(
                                '+${order.loyaltyPointsEarned}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  int _getNextTierThreshold(int points) {
    if (points >= LoyaltyConfig.platinumThreshold)
      return LoyaltyConfig.platinumThreshold;
    if (points >= LoyaltyConfig.goldThreshold)
      return LoyaltyConfig.platinumThreshold;
    if (points >= LoyaltyConfig.silverThreshold)
      return LoyaltyConfig.goldThreshold;
    return LoyaltyConfig.silverThreshold;
  }

  double _getProgress(int points) {
    if (points >= LoyaltyConfig.platinumThreshold) return 1.0;
    if (points >= LoyaltyConfig.goldThreshold) {
      final range = LoyaltyConfig.platinumThreshold - LoyaltyConfig.goldThreshold;
      return (points - LoyaltyConfig.goldThreshold) / range;
    }
    if (points >= LoyaltyConfig.silverThreshold) {
      final range = LoyaltyConfig.goldThreshold - LoyaltyConfig.silverThreshold;
      return (points - LoyaltyConfig.silverThreshold) / range;
    }
    return points / LoyaltyConfig.silverThreshold;
  }

  Color _getTierColor(String tier) {
    switch (tier) {
      case 'Platinum':
        return const Color(0xFF6366F1);
      case 'Gold':
        return const Color(0xFFF5A623);
      case 'Silver':
        return const Color(0xFF94A3B8);
      default:
        return const Color(0xFFCD7F32);
    }
  }

  LinearGradient _getTierGradient(String tier) {
    switch (tier) {
      case 'Platinum':
        return const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
        );
      case 'Gold':
        return const LinearGradient(
          colors: [AppColors.accent, AppColors.accentDark],
        );
      case 'Silver':
        return const LinearGradient(
          colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1)],
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFFCD7F32), Color(0xFFD4A574)],
        );
    }
  }

  List<String> _getTierBenefits(String tier) {
    switch (tier) {
      case 'Platinum':
        return [
          '15% discount on all orders',
          'Free item coupon every month',
          'Priority order processing',
          'Exclusive Platinum-only deals',
          'Birthday special reward',
        ];
      case 'Gold':
        return [
          '10% discount on all orders',
          'Free item coupon every 2 months',
          'Early access to promotions',
          'Exclusive Gold-only deals',
        ];
      case 'Silver':
        return [
          '5% discount on all orders',
          'Exclusive Silver-only coupons',
          'Birthday reward',
        ];
      default:
        return [
          'Earn 10 points per RM1 spent',
          'Access to standard coupons',
          'Birthday reward upon first order',
        ];
    }
  }
}
