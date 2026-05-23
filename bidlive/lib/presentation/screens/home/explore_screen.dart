// lib/presentation/screens/home/explore_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../widgets/auction_card.dart';
import '../../widgets/skeleton_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';
  String _sortBy = 'newest';
  double? _minPrice, _maxPrice;

  @override
  Widget build(BuildContext context) {
    final searchParams = {
      'query': _query,
      'category': _selectedCategory,
      'sortBy': _sortBy,
      if (_minPrice != null) 'minPrice': _minPrice,
      if (_maxPrice != null) 'maxPrice': _maxPrice,
    };

    final resultsAsync = ref.watch(searchResultsProvider(searchParams));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          decoration: InputDecoration(
            hintText: 'Search auctions...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: AppConstants.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = AppConstants.categories[i];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = cat),
                  selectedColor: AppTheme.primaryOrange,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null),
                );
              },
            ),
          ),

          Expanded(
            child: resultsAsync.when(
              loading: () => GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 12,
                  mainAxisSpacing: 12, mainAxisExtent: 280,
                ),
                itemCount: 6,
                itemBuilder: (_, __) => const SkeletonCard(),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (auctions) => auctions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text('No auctions found',
                              style: Theme.of(context).textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          Text('Try different search terms or filters',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, crossAxisSpacing: 12,
                        mainAxisSpacing: 12, mainAxisExtent: 280,
                      ),
                      itemCount: auctions.length,
                      itemBuilder: (_, i) =>
                          AuctionCard(auction: auctions[i], index: i),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                {'value': 'newest', 'label': 'Newest'},
                {'value': 'ending_soon', 'label': 'Ending Soon'},
                {'value': 'price_low', 'label': 'Price: Low to High'},
                {'value': 'price_high', 'label': 'Price: High to Low'},
              ].map((s) => ChoiceChip(
                label: Text(s['label']!),
                selected: _sortBy == s['value'],
                onSelected: (_) {
                  setState(() => _sortBy = s['value']!);
                  Navigator.pop(context);
                },
                selectedColor: AppTheme.primaryOrange,
                labelStyle: TextStyle(
                    color: _sortBy == s['value'] ? Colors.white : null),
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

