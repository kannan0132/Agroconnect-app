import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agro_connect/core/theme/app_theme.dart';
import 'package:agro_connect/models/user_profile.dart';
import 'package:agro_connect/services/seed_data_service.dart';
import 'package:agro_connect/services/weather_service.dart';
import 'package:agro_connect/widgets/agro_widgets.dart';

void main() {
  test('Only the single fixed admin email can be admin', () {
    final admin = UserProfile(
      uid: '1',
      fullName: 'Admin',
      email: 'admin@agroconnect.com',
      phone: '0000000000',
      village: 'HQ',
      district: 'Admin',
      state: 'India',
      farmSizeAcres: 0,
      primaryCrops: const [],
      role: 'admin',
      createdAt: DateTime.now(),
    );
    final impostor = UserProfile(
      uid: '2',
      fullName: 'Farmer',
      email: 'farmer@example.com',
      phone: '9999999999',
      village: 'V',
      district: 'D',
      state: 'S',
      farmSizeAcres: 2,
      primaryCrops: const ['Paddy'],
      role: 'admin',
      createdAt: DateTime.now(),
    );
    expect(admin.isAdmin, isTrue);
    expect(impostor.isAdmin, isFalse);
  });

  test('Seed data contains default prices, crops, tips, and markets', () {
    expect(SeedDataService.defaultPrices, isNotEmpty);
    expect(SeedDataService.defaultCrops, isNotEmpty);
    expect(SeedDataService.defaultTips, isNotEmpty);
    expect(SeedDataService.defaultMarkets, isNotEmpty);
  });

  test('WeatherService describes weather codes properly', () {
    expect(WeatherService.describeWeatherCode(0), 'Clear Sky');
    expect(WeatherService.describeWeatherCode(63), 'Rain');
    expect(WeatherService.describeWeatherCode(95), 'Thunderstorm');
  });

  testWidgets('AgroFeatureTile renders title and triggers tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: AgroFeatureTile(
            title: 'Market Prices',
            subtitle: 'Live mandi rates',
            icon: Icons.currency_rupee,
            color: AppTheme.primaryGreen,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Market Prices'), findsOneWidget);
    await tester.tap(find.text('Market Prices'));
    expect(tapped, isTrue);
  });
}
