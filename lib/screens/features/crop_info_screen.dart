import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/crop_info.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data_service.dart';
import '../../widgets/agro_widgets.dart';

class CropInfoScreen extends StatefulWidget {
  const CropInfoScreen({super.key});

  @override
  State<CropInfoScreen> createState() => _CropInfoScreenState();
}

class _CropInfoScreenState extends State<CropInfoScreen> {
  final _firestore = FirestoreService();
  String _selectedSeason = 'All';
  final _seasons = ['All', 'Kharif', 'Rabi', 'All Season'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Information')),
      body: Column(
        children: [
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _seasons.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final s = _seasons[index];
                return ChoiceChip(
                  label: Text(s),
                  selected: _selectedSeason == s,
                  onSelected: (_) => setState(() => _selectedSeason = s),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<CropInfo>>(
              stream: _firestore.streamCropInfo(),
              builder: (context, snapshot) {
                final raw = (snapshot.data == null || snapshot.data!.isEmpty)
                    ? SeedDataService.defaultCrops
                    : snapshot.data!;
                final list = raw.where((c) {
                  if (_selectedSeason == 'All') return true;
                  return c.season
                      .toLowerCase()
                      .contains(_selectedSeason.toLowerCase());
                }).toList();

                if (list.isEmpty) {
                  return const AgroEmptyState(
                    icon: Icons.eco_outlined,
                    title: 'No crops found',
                    message: 'Try selecting a different season.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final crop = list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.lightGreen,
                          child: Icon(Icons.grass, color: AppTheme.primaryGreen),
                        ),
                        title: Text(
                          crop.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Season: ${crop.season} • ${crop.durationDays}',
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                          Text(crop.description),
                          const SizedBox(height: 10),
                          _infoRow('Soil', crop.soilType),
                          _infoRow('Water', crop.waterRequirement),
                          _infoRow('Temp', crop.temperatureRange),
                          if (crop.bestPractices.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Best Practices:',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            ...crop.bestPractices.map(
                              (bp) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• '),
                                    Expanded(child: Text(bp)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          if (crop.commonPests.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: crop.commonPests
                                  .map(
                                    (pest) => Chip(
                                      label: Text(
                                        pest,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      backgroundColor: Colors.orange.shade50,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
