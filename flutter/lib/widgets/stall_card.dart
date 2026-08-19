/// stall_card.dart
/// Reusable card widget for displaying a food stall.

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/stall.dart';
import '../utils/constants.dart';

class StallCard extends StatelessWidget {
  final Stall stall;
  final VoidCallback? onTap;
  final bool isHorizontal;

  const StallCard({
    super.key,
    required this.stall,
    this.onTap,
    this.isHorizontal = true,
  });

  @override
  Widget build(BuildContext context) {
    return isHorizontal
        ? _buildHorizontalCard(context)
        : _buildVerticalCard(context);
  }

  // ---------------------------------------------------------------------------
  // Horizontal Card (list view)
  // ---------------------------------------------------------------------------
  Widget _buildHorizontalCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 110,
          child: Row(
            children: [
              // Stall image
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppDimens.radiusM),
                      bottomLeft: Radius.circular(AppDimens.radiusM),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: stall.imageUrl,
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 110,
                        color: AppColors.background,
                        child: const Icon(Icons.store, color: AppColors.textHint),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 110,
                        color: AppColors.background,
                        child: const Icon(Icons.store, color: AppColors.textHint),
                      ),
                    ),
                  ),
                  // Open/Closed indicator
                  Positioned(
                    bottom: AppDimens.paddingS,
                    left: AppDimens.paddingS,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingS,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: stall.isOpen ? AppColors.success : AppColors.error,
                        borderRadius: BorderRadius.circular(AppDimens.radiusS),
                      ),
                      child: Text(
                        stall.isOpen ? 'Open' : 'Closed',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.paddingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stall.name,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (stall.isHalalCertified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingS,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusS),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified,
                                      size: 10, color: AppColors.primary),
                                  SizedBox(width: 2),
                                  Text(
                                    'Halal',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      Text(
                        stall.cuisineType,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              size: 16, color: AppColors.star),
                          const SizedBox(width: 4),
                          Text(
                            stall.ratingDisplay,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${stall.totalRatings})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Spacer(),
                          const Icon(Icons.access_time,
                              size: 14, color: AppColors.textHint),
                          const SizedBox(width: 2),
                          Text(
                            stall.estimatedWaitTime,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Vertical Card (grid view)
  // ---------------------------------------------------------------------------
  Widget _buildVerticalCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: stall.bannerUrl.isNotEmpty
                      ? stall.bannerUrl
                      : stall.imageUrl,
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 100,
                    color: AppColors.background,
                    child: const Icon(Icons.store, color: AppColors.textHint),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 100,
                    color: AppColors.background,
                    child: const Icon(Icons.store, color: AppColors.textHint),
                  ),
                ),
                // Open/Closed overlay
                Positioned(
                  top: AppDimens.paddingS,
                  right: AppDimens.paddingS,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingS,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: stall.isOpen ? AppColors.success : AppColors.error,
                      borderRadius: BorderRadius.circular(AppDimens.radiusS),
                    ),
                    child: Text(
                      stall.isOpen ? 'Open' : 'Closed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingS),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stall.name,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (stall.isHalalCertified)
                        const Icon(Icons.verified,
                            size: 14, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stall.cuisineType,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.star),
                      const SizedBox(width: 2),
                      Text(
                        stall.ratingDisplay,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        stall.estimatedWaitTime,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: stall.isOpen ? AppColors.primary : AppColors.error,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
