import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/farming_tip.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data_service.dart';
import '../../widgets/agro_widgets.dart';

class FarmingTipsScreen extends StatefulWidget {
  const FarmingTipsScreen({super.key});

  @override
  State<FarmingTipsScreen> createState() => _FarmingTipsScreenState();
}

class _FarmingTipsScreenState extends State<FarmingTipsScreen> {
  final _firestore = FirestoreService();
  String _selectedCat = 'All';
  final _cats = [
    'All',
    'Fertilizer',
    'Irrigation',
    'Pest Control',
    'Soil Health'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fertilizer & Farming Tips')),
      body: Column(
        children: [
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final c = _cats[index];
                return ChoiceChip(
                  label: Text(c),
                  selected: _selectedCat == c,
                  onSelected: (_) => setState(() => _selectedCat = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<FarmingTip>>(
              stream: _firestore.streamFarmingTips(),
              builder: (context, snapshot) {
                final raw = (snapshot.data == null || snapshot.data!.isEmpty)
                    ? SeedDataService.defaultTips
                    : snapshot.data!;
                final list = raw.where((t) {
                  if (_selectedCat == 'All') return true;
                  return t.category.toLowerCase() ==
                      _selectedCat.toLowerCase();
                }).toList();

                if (list.isEmpty) {
                  return const AgroEmptyState(
                    icon: Icons.science_outlined,
                    title: 'No tips in this category',
                    message: 'Select another category to view advisories.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final tip = list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGreen,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tip.category,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  tip.cropTag,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              tip.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(tip.summary),
                            const Divider(height: 18),
                            Row(
                              children: [
                                const Icon(Icons.science,
                                    size: 16, color: AppTheme.harvestAmber),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Dosage: ${tip.dosageOrAction}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.schedule,
                                    size: 16, color: AppTheme.primaryGreen),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Timing: ${tip.timing}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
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
}
