/// order_status_tracker.dart
/// Visual progress tracker showing the order's current status.

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class OrderStatusTracker extends StatelessWidget {
  final OrderStatus currentStatus;
  final bool isCancelled;

  const OrderStatusTracker({
    super.key,
    required this.currentStatus,
    this.isCancelled = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCancelled || currentStatus == OrderStatus.cancelled) {
      return _buildCancelledView(context);
    }

    final steps = [
      _StatusStep(
        title: 'Order Placed',
        subtitle: 'Your order has been received',
        icon: Icons.receipt_long,
      ),
      _StatusStep(
        title: 'Accepted',
        subtitle: 'Merchant confirmed your order',
        icon: Icons.check_circle_outline,
      ),
      _StatusStep(
        title: 'Preparing',
        subtitle: 'Your food is being cooked',
        icon: Icons.restaurant,
      ),
      _StatusStep(
        title: 'Ready for Pickup',
        subtitle: 'Collect your order now',
        icon: Icons.shopping_bag,
      ),
      _StatusStep(
        title: 'Completed',
        subtitle: 'Enjoy your meal!',
        icon: Icons.done_all,
      ),
    ];

    final currentStep = currentStatus.step;

    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isCompleted = index < currentStep;
          final isCurrent = index == currentStep;
          final isLast = index == steps.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: icon & connecting line
                SizedBox(
                  width: 40,
                  child: Column(
                    children: [
                      // Icon circle
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted
                              ? AppColors.success
                              : isCurrent
                                  ? AppColors.primary
                                  : AppColors.background,
                          border: Border.all(
                            color: isCompleted
                                ? AppColors.success
                                : isCurrent
                                    ? AppColors.primary
                                    : AppColors.textHint,
                            width: 2,
                          ),
                          boxShadow: isCurrent
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          isCompleted ? Icons.check : step.icon,
                          color: isCompleted || isCurrent
                              ? Colors.white
                              : AppColors.textHint,
                          size: 18,
                        ),
                      ),
                      // Connecting line
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: isCompleted
                                ? AppColors.success
                                : AppColors.textHint.withOpacity(0.3),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimens.paddingM),
                // Right: text
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                            color: isCompleted || isCurrent
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: isCompleted || isCurrent
                                ? AppColors.textSecondary
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cancelled View
  // ---------------------------------------------------------------------------
  Widget _buildCancelledView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingL),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.error.withOpacity(0.1),
            ),
            child: const Icon(
              Icons.cancel,
              color: AppColors.error,
              size: 32,
            ),
          ),
          const SizedBox(height: AppDimens.paddingM),
          const Text(
            'Order Cancelled',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          Text(
            'This order has been cancelled. Please contact support if you have any questions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status step data class
// ---------------------------------------------------------------------------
class _StatusStep {
  final String title;
  final String subtitle;
  final IconData icon;

  _StatusStep({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
