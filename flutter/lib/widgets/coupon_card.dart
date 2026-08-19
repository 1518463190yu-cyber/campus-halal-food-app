/// coupon_card.dart
/// Reusable coupon card widget with torn-edge design.

import 'package:flutter/material.dart';
import '../models/coupon.dart';
import '../utils/constants.dart';

class CouponCard extends StatelessWidget {
  final Coupon coupon;
  final VoidCallback? onTap;
  final VoidCallback? onClaim;
  final bool isClaimed;
  final bool isUsable;

  const CouponCard({
    super.key,
    required this.coupon,
    this.onTap,
    this.onClaim,
    this.isClaimed = false,
    this.isUsable = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(coupon.colorHex);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimens.marginM),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppDimens.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Ticket shape with notches
            _buildTicketBody(context, color),
            // Content
            _buildContent(context),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ticket body with circular notches
  // ---------------------------------------------------------------------------
  Widget _buildTicketBody(BuildContext context, Color color) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _TicketPainter(color: color),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Content
  // ---------------------------------------------------------------------------
  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: Row(
        children: [
          // Left: Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppDimens.radiusM),
            ),
            child: Center(
              child: Text(
                coupon.icon,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.paddingM),
          // Middle: Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.discountDisplay,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  coupon.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  coupon.validityText,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Dashed divider
          Container(
            width: 1,
            height: 80,
            margin: const EdgeInsets.symmetric(horizontal: AppDimens.paddingS),
            child: CustomPaint(
              painter: _DashedLinePainter(
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ),
          // Right: Claim button or status
          if (onClaim != null && !isClaimed)
            GestureDetector(
              onTap: isUsable ? onClaim : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingM,
                  vertical: AppDimens.paddingS,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                ),
                child: Text(
                  'Claim',
                  style: TextStyle(
                    color: _parseColor(coupon.colorHex),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          else if (isClaimed)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingM,
                vertical: AppDimens.paddingS,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppDimens.radiusRound),
              ),
              child: const Text(
                'Claimed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Parse hex color
  // ---------------------------------------------------------------------------
  Color _parseColor(String hex) {
    return Color(int.parse('FF$hex', radix: 16));
  }
}

// ---------------------------------------------------------------------------
// Custom Painter: Ticket shape with notches
// ---------------------------------------------------------------------------
class _TicketPainter extends CustomPainter {
  final Color color;

  _TicketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    const radius = 12.0;
    const notchRadius = 10.0;

    // Start from top-left
    path.moveTo(radius, 0);
    path.lineTo(size.width * 0.72, 0);

    // Right notch (top)
    path.arcToPoint(
      Offset(size.width * 0.72, notchRadius * 2),
      radius: const Radius.circular(notchRadius),
      clockwise: false,
    );

    path.lineTo(size.width, notchRadius * 2);
    path.lineTo(size.width, size.height - notchRadius * 2);
    path.lineTo(size.width * 0.72, size.height - notchRadius * 2);

    // Right notch (bottom)
    path.arcToPoint(
      Offset(size.width * 0.72, size.height),
      radius: const Radius.circular(notchRadius),
      clockwise: false,
    );

    path.lineTo(radius, size.height);
    path.arcToPoint(
      Offset(0, size.height - radius),
      radius: const Radius.circular(radius),
      clockwise: false,
    );
    path.lineTo(0, radius);
    path.arcToPoint(
      Offset(radius, 0),
      radius: const Radius.circular(radius),
      clockwise: false,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Custom Painter: Dashed vertical line
// ---------------------------------------------------------------------------
class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const dashHeight = 4.0;
    const dashSpace = 3.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
