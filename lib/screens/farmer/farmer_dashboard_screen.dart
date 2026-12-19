import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/seed_data_service.dart';
import '../../widgets/agro_widgets.dart';
import '../auth/farmer_profile_screen.dart';
import '../features/crop_info_screen.dart';
import '../features/farming_tips_screen.dart';
import '../features/market_prices_screen.dart';
import '../features/nearby_markets_screen.dart';
import '../features/notifications_screen.dart';
import '../features/weather_screen.dart';

class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    SeedDataService.seedIfEmpty().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _FarmerHomeTab(),
      const MarketPricesScreen(),
      const NearbyMarketsScreen(),
      const FarmerProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_rupee_outlined),
            selectedIcon: Icon(Icons.currency_rupee),
            label: 'Prices',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _FarmerHomeTab extends StatelessWidget {
  const _FarmerHomeTab();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppAuthProvider>().profile;
    final topPrices = SeedDataService.defaultPrices.take(4).toList();
    final featuredTip = SeedDataService.defaultTips.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agro Connect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${profile?.fullName ?? 'Farmer'}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profile != null && profile.village.isNotEmpty
                      ? '${profile.village}, ${profile.district} • ${profile.farmSizeAcres} Acres'
                      : 'Your smart farming companion',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AgroStatCard(
                  label: 'Primary Crops',
                  value: '${profile?.primaryCrops.length ?? 0}',
                  icon: Icons.eco,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AgroStatCard(
                  label: 'Farm Area',
                  value: '${profile?.farmSizeAcres ?? 0} ac',
                  icon: Icons.landscape,
                  color: AppTheme.harvestAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AgroSectionHeader(
            title: "Today's Top Mandi Rates",
            actionLabel: 'See All',
            onAction: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MarketPricesScreen()),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: topPrices.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final p = topPrices[i];
                final isUp = p.changePercent >= 0;
                return SizedBox(
                  width: 175,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            p.cropName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '₹${p.modalPrice.toStringAsFixed(0)}/${p.unit}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          Text(
                            '${p.district} • ${isUp ? '+' : ''}${p.changePercent}%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isUp
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: AppTheme.lightGreen,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.primaryGreen,
                child: Icon(Icons.tips_and_updates, color: Colors.white),
              ),
              title: Text(
                'Tip: ${featuredTip.title}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${featuredTip.dosageOrAction} (${featuredTip.timing})',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FarmingTipsScreen()),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AgroSectionHeader(title: 'Farming Modules'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.08,
            children: [
              AgroFeatureTile(
                title: 'Market Prices',
                subtitle: '12+ live mandi rates & trends',
                icon: Icons.currency_rupee,
                color: AppTheme.primaryGreen,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MarketPricesScreen(),
                  ),
                ),
              ),
              AgroFeatureTile(
                title: 'Weather API',
                subtitle: '5-day forecast & advisories',
                icon: Icons.wb_sunny_outlined,
                color: AppTheme.harvestAmber,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WeatherScreen()),
                ),
              ),
              AgroFeatureTile(
                title: 'Crop Info',
                subtitle: '8+ crop guides & pest info',
                icon: Icons.menu_book_outlined,
                color: Colors.teal.shade700,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CropInfoScreen()),
                ),
              ),
              AgroFeatureTile(
                title: 'Fertilizer & Tips',
                subtitle: 'Dosage, irrigation & soil',
                icon: Icons.science_outlined,
                color: AppTheme.soilBrown,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FarmingTipsScreen()),
                ),
              ),
              AgroFeatureTile(
                title: 'Nearby Markets',
                subtitle: '8 APMC mandis & directions',
                icon: Icons.location_on_outlined,
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NearbyMarketsScreen(),
                  ),
                ),
              ),
              AgroFeatureTile(
                title: 'Notifications',
                subtitle: 'Alerts & admin broadcasts',
                icon: Icons.notifications_active_outlined,
                color: Colors.deepOrange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
