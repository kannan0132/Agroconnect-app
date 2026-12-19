import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/crop_price.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data_service.dart';
import '../../widgets/agro_widgets.dart';

class MarketPricesScreen extends StatefulWidget {
  const MarketPricesScreen({super.key});

  @override
  State<MarketPricesScreen> createState() => _MarketPricesScreenState();
}

class _MarketPricesScreenState extends State<MarketPricesScreen> {
  final _firestore = FirestoreService();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final _categories = ['All', 'Grain', 'Vegetable', 'Spice', 'Fiber', 'Fruit'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Market Prices')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search crop, market, or district...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<CropPrice>>(
              stream: _firestore.streamCropPrices(),
              builder: (context, snapshot) {
                final rawList = (snapshot.data == null || snapshot.data!.isEmpty)
                    ? SeedDataService.defaultPrices
                    : snapshot.data!;

                final filtered = rawList.where((p) {
                  final matchesCat = _selectedCategory == 'All' ||
                      p.category.toLowerCase() ==
                          _selectedCategory.toLowerCase();
                  final matchesQuery = _searchQuery.isEmpty ||
                      p.cropName.toLowerCase().contains(_searchQuery) ||
                      p.marketName.toLowerCase().contains(_searchQuery) ||
                      p.district.toLowerCase().contains(_searchQuery);
                  return matchesCat && matchesQuery;
                }).toList();

                if (filtered.isEmpty) {
                  return const AgroEmptyState(
                    icon: Icons.currency_rupee,
                    title: 'No matching crop prices',
                    message: 'Try clearing your search or category filter.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final isUp = item.changePercent >= 0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.cropName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isUp
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${isUp ? '+' : ''}${item.changePercent.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      color: isUp
                                          ? Colors.green.shade800
                                          : Colors.red.shade800,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.marketName} • ${item.district}',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                            const Divider(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _priceColumn('Min', item.minPrice),
                                _priceColumn('Modal', item.modalPrice,
                                    highlight: true),
                                _priceColumn('Max', item.maxPrice),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'per ${item.unit}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('dd MMM').format(item.updatedAt),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceColumn(String label, double price, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
        Text(
          '₹${price.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: highlight ? 17 : 14,
            fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
            color: highlight ? AppTheme.primaryGreen : AppTheme.textDark,
          ),
        ),
      ],
    );
  }
}
