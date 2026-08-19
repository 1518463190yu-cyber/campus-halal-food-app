/// stall_list_screen.dart
/// Lists all stalls, optionally filtered by category.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../models/stall.dart';
import '../utils/constants.dart';
import '../widgets/stall_card.dart';
import 'stall_detail_screen.dart';

class StallListScreen extends StatefulWidget {
  final String? category;
  final String? categoryName;

  const StallListScreen({
    super.key,
    this.category,
    this.categoryName,
  });

  @override
  State<StallListScreen> createState() => _StallListScreenState();
}

class _StallListScreenState extends State<StallListScreen> {
  final FirestoreService _db = FirestoreService();
  List<Stall> _stalls = [];
  bool _isLoading = true;
  String _selectedSort = 'rating';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadStalls();
  }

  Future<void> _loadStalls() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final campusId = authProvider.user?.campusId;

      var stalls = await _db.getStalls(campusId: campusId);

      // Filter by category
      if (widget.category != null && widget.category != 'all') {
        stalls = stalls
            .where((s) =>
                s.category == widget.category ||
                s.cuisineType.toLowerCase().contains(widget.category!))
            .toList();
      }

      // Filter
      if (_selectedFilter == 'open') {
        stalls = stalls.where((s) => s.isOpen).toList();
      } else if (_selectedFilter == 'halal') {
        stalls = stalls.where((s) => s.isHalalCertified).toList();
      }

      // Sort
      if (_selectedSort == 'rating') {
        stalls.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (_selectedSort == 'orders') {
        stalls.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
      } else if (_selectedSort == 'name') {
        stalls.sort((a, b) => a.name.compareTo(b.name));
      }

      setState(() {
        _stalls = stalls;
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
        title: Text(widget.categoryName ?? 'All Stalls'),
      ),
      body: Column(
        children: [
          // Filter & sort bar
          _buildFilterBar(),
          // Stall list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _stalls.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadStalls,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppDimens.paddingM),
                          itemCount: _stalls.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppDimens.paddingS),
                              child: StallCard(
                                stall: _stalls[index],
                                isHorizontal: true,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        StallDetailScreen(stall: _stalls[index]),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Filter bar
  // ---------------------------------------------------------------------------
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: AppDimens.paddingS,
      ),
      child: Row(
        children: [
          // Filter dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppDimens.radiusM),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.filter_list, size: 18),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All Stalls')),
                    DropdownMenuItem(value: 'open', child: Text('Open Now')),
                    DropdownMenuItem(
                        value: 'halal', child: Text('Halal Certified')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedFilter = value!);
                    _loadStalls();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.paddingS),
          // Sort dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppDimens.radiusM),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedSort,
                  isExpanded: true,
                  icon: const Icon(Icons.sort, size: 18),
                  items: const [
                    DropdownMenuItem(
                        value: 'rating', child: Text('Top Rated')),
                    DropdownMenuItem(
                        value: 'orders', child: Text('Most Popular')),
                    DropdownMenuItem(value: 'name', child: Text('Name A-Z')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedSort = value!);
                    _loadStalls();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.store_mall_directory,
              size: 64, color: AppColors.textHint),
          const SizedBox(height: AppDimens.paddingM),
          const Text(
            'No stalls found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          Text(
            'Try changing the filters or check back later',
            style: TextStyle(
              color: AppColors.textHint,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppDimens.paddingL),
          ElevatedButton(
            onPressed: _loadStalls,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}
