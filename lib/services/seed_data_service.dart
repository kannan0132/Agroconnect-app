import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/crop_info.dart';
import '../models/crop_price.dart';
import '../models/farming_tip.dart';
import '../models/market_location.dart';

class SeedDataService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> seedIfEmpty() async {
    final pricesSnap = await _db.collection('crop_prices').limit(1).get();
    if (pricesSnap.docs.isEmpty) {
      final batch = _db.batch();
      for (final price in defaultPrices) {
        final ref = _db.collection('crop_prices').doc();
        batch.set(ref, price.toMap());
      }
      await batch.commit();
    }

    final cropsSnap = await _db.collection('crop_info').limit(1).get();
    if (cropsSnap.docs.isEmpty) {
      final batch = _db.batch();
      for (final crop in defaultCrops) {
        final ref = _db.collection('crop_info').doc();
        batch.set(ref, crop.toMap());
      }
      await batch.commit();
    }

    final tipsSnap = await _db.collection('farming_tips').limit(1).get();
    if (tipsSnap.docs.isEmpty) {
      final batch = _db.batch();
      for (final tip in defaultTips) {
        final ref = _db.collection('farming_tips').doc();
        batch.set(ref, tip.toMap());
      }
      await batch.commit();
    }

    final marketsSnap = await _db.collection('market_locations').limit(1).get();
    if (marketsSnap.docs.isEmpty) {
      final batch = _db.batch();
      for (final market in defaultMarkets) {
        final ref = _db.collection('market_locations').doc();
        batch.set(ref, market.toMap());
      }
      await batch.commit();
    }
  }

  static List<CropPrice> get defaultPrices => [
        CropPrice(
          id: '1',
          cropName: 'Paddy (Sona Masoori)',
          category: 'Grain',
          marketName: 'Guntur APMC Mandi',
          district: 'Guntur',
          minPrice: 2180,
          maxPrice: 2420,
          modalPrice: 2310,
          unit: 'Quintal',
          changePercent: 2.4,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '2',
          cropName: 'Wheat (Sharbati)',
          category: 'Grain',
          marketName: 'Indore Krishi Mandi',
          district: 'Indore',
          minPrice: 2350,
          maxPrice: 2650,
          modalPrice: 2510,
          unit: 'Quintal',
          changePercent: 1.8,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '3',
          cropName: 'Maize (Yellow Hybrid)',
          category: 'Grain',
          marketName: 'Davangere APMC',
          district: 'Davangere',
          minPrice: 1980,
          maxPrice: 2240,
          modalPrice: 2120,
          unit: 'Quintal',
          changePercent: 1.2,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '4',
          cropName: 'Tomato (Hybrid)',
          category: 'Vegetable',
          marketName: 'Kolar APMC Market',
          district: 'Kolar',
          minPrice: 1200,
          maxPrice: 1850,
          modalPrice: 1550,
          unit: 'Quintal',
          changePercent: -3.2,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '5',
          cropName: 'Onion (Red)',
          category: 'Vegetable',
          marketName: 'Lasalgaon Mandi',
          district: 'Nashik',
          minPrice: 1650,
          maxPrice: 2200,
          modalPrice: 1940,
          unit: 'Quintal',
          changePercent: 4.1,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '6',
          cropName: 'Potato (Jyoti)',
          category: 'Vegetable',
          marketName: 'Yeshwanthpur APMC',
          district: 'Bengaluru',
          minPrice: 1400,
          maxPrice: 1780,
          modalPrice: 1620,
          unit: 'Quintal',
          changePercent: 0.7,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '7',
          cropName: 'Turmeric (Finger)',
          category: 'Spice',
          marketName: 'Erode Turmeric Market',
          district: 'Erode',
          minPrice: 11200,
          maxPrice: 13500,
          modalPrice: 12400,
          unit: 'Quintal',
          changePercent: 3.6,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '8',
          cropName: 'Red Chilli (Teja)',
          category: 'Spice',
          marketName: 'Guntur Mirchi Yard',
          district: 'Guntur',
          minPrice: 14800,
          maxPrice: 17900,
          modalPrice: 16500,
          unit: 'Quintal',
          changePercent: 2.9,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '9',
          cropName: 'Cotton (Long Staple)',
          category: 'Fiber',
          marketName: 'Adilabad Cotton Yard',
          district: 'Adilabad',
          minPrice: 6600,
          maxPrice: 7250,
          modalPrice: 6950,
          unit: 'Quintal',
          changePercent: 0.9,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '10',
          cropName: 'Banana (Robusta)',
          category: 'Fruit',
          marketName: 'Coimbatore Uzhavar Sandhai',
          district: 'Coimbatore',
          minPrice: 1850,
          maxPrice: 2400,
          modalPrice: 2150,
          unit: 'Quintal',
          changePercent: 1.5,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '11',
          cropName: 'Mango (Alphonso / Badami)',
          category: 'Fruit',
          marketName: 'Madurai Central Mandi',
          district: 'Madurai',
          minPrice: 4200,
          maxPrice: 5600,
          modalPrice: 4900,
          unit: 'Quintal',
          changePercent: -1.1,
          updatedAt: DateTime.now(),
        ),
        CropPrice(
          id: '12',
          cropName: 'Groundnut (Pods)',
          category: 'Grain',
          marketName: 'Pollachi Regulated Market',
          district: 'Coimbatore',
          minPrice: 5800,
          maxPrice: 6500,
          modalPrice: 6180,
          unit: 'Quintal',
          changePercent: 2.1,
          updatedAt: DateTime.now(),
        ),
      ];

  static List<CropInfo> get defaultCrops => const [
        CropInfo(
          id: 'c1',
          name: 'Paddy (Rice)',
          season: 'Kharif',
          soilType: 'Clayey / Alluvial Loam',
          waterRequirement: 'High (1200–1400 mm)',
          durationDays: '115–135 days',
          temperatureRange: '22°C – 32°C',
          description:
              'Staple cereal crop thriving in warm, humid climates with standing water during vegetative growth.',
          bestPractices: [
            'Use certified disease-resistant seeds and treat with Carbendazim before sowing.',
            'Maintain 2–5 cm water level during tillering; drain 10 days before harvest.',
            'Adopt SRI (System of Rice Intensification) for 20% higher yield.',
          ],
          commonPests: ['Stem Borer', 'Brown Plant Hopper', 'Blast Disease'],
        ),
        CropInfo(
          id: 'c2',
          name: 'Wheat',
          season: 'Rabi',
          soilType: 'Well-drained Loam / Clay Loam',
          waterRequirement: 'Moderate (450–650 mm)',
          durationDays: '110–130 days',
          temperatureRange: '10°C – 25°C',
          description:
              'Cool-season cereal crop requiring cool growing temperatures and bright sunshine at ripening.',
          bestPractices: [
            'Sow between November 1 and November 25 for optimal grain filling.',
            'Give critical irrigation at Crown Root Initiation (21 days after sowing).',
            'Control Phalaris minor weeds early at 30–35 DAS.',
          ],
          commonPests: ['Yellow Rust', 'Aphids', 'Termites'],
        ),
        CropInfo(
          id: 'c3',
          name: 'Tomato',
          season: 'All Season',
          soilType: 'Sandy Loam rich in organic matter (pH 6.0–7.0)',
          waterRequirement: 'Moderate (600–800 mm)',
          durationDays: '90–110 days',
          temperatureRange: '18°C – 29°C',
          description:
              'High-value vegetable crop suited for drip irrigation and mulching to maximize fruit quality.',
          bestPractices: [
            'Transplant 25-day-old healthy seedlings onto raised beds with plastic mulch.',
            'Stake plants at 30 days to prevent fruit rot and improve air circulation.',
            'Apply Calcium Nitrate at flowering to prevent blossom end rot.',
          ],
          commonPests: ['Fruit Borer', 'Whitefly', 'Early Blight'],
        ),
        CropInfo(
          id: 'c4',
          name: 'Maize (Corn)',
          season: 'Kharif / Rabi',
          soilType: 'Deep fertile Sandy Loam',
          waterRequirement: 'Moderate (500–750 mm)',
          durationDays: '95–115 days',
          temperatureRange: '20°C – 30°C',
          description:
              'Versatile cereal crop used for food, feed, and silage with strong yield response to balanced NPK.',
          bestPractices: [
            'Ensure proper drainage; maize is highly sensitive to waterlogging.',
            'Apply Zinc Sulphate (25 kg/ha) as basal dose in zinc-deficient soils.',
            'Monitor for Fall Armyworm in the whorl stage.',
          ],
          commonPests: ['Fall Armyworm', 'Stem Borer', 'Downy Mildew'],
        ),
        CropInfo(
          id: 'c5',
          name: 'Turmeric',
          season: 'Kharif',
          soilType: 'Well-drained Red Loam / Clay Loam',
          waterRequirement: 'Moderate-High (1000–1200 mm)',
          durationDays: '210–240 days',
          temperatureRange: '20°C – 35°C',
          description:
              'Major spice rhizome crop with high export value; thrives under partial shade and raised-bed mulching.',
          bestPractices: [
            'Treat seed rhizomes with Trichoderma viride before planting.',
            'Mulch beds immediately with green leaves to conserve moisture and suppress weeds.',
            'Earth up at 60 and 120 days after planting for healthy rhizome expansion.',
          ],
          commonPests: ['Rhizome Rot', 'Shoot Borer', 'Leaf Blotch'],
        ),
        CropInfo(
          id: 'c6',
          name: 'Groundnut (Peanut)',
          season: 'Kharif / Rabi',
          soilType: 'Friable Sandy Loam (calcium-rich)',
          waterRequirement: 'Low-Moderate (400–550 mm)',
          durationDays: '100–120 days',
          temperatureRange: '24°C – 33°C',
          description:
              'Nitrogen-fixing oilseed legume that improves soil fertility and performs well in light soils.',
          bestPractices: [
            'Apply Gypsum @ 200 kg/acre at flowering (35–40 DAS) for full pod filling.',
            'Avoid heavy irrigation after pegging to prevent pod rot.',
            'Harvest when 75% of pods show dark inner shell markings.',
          ],
          commonPests: ['Tikka Leaf Spot', 'Leaf Miner', 'White Grub'],
        ),
        CropInfo(
          id: 'c7',
          name: 'Cotton',
          season: 'Kharif',
          soilType: 'Deep Black Cotton Soil (Vertisol)',
          waterRequirement: 'Moderate (650–850 mm)',
          durationDays: '150–180 days',
          temperatureRange: '21°C – 35°C',
          description:
              'Primary fiber cash crop suited for warm semi-arid regions with good sunshine during boll opening.',
          bestPractices: [
            'Install pheromone traps @ 5/acre to monitor Pink Bollworm early.',
            'Practice intercropping with Green Gram or Black Gram for extra income.',
            'Give foliar spray of 2% Urea + 1% Magnesium Sulphate at boll formation.',
          ],
          commonPests: ['Pink Bollworm', 'Whitefly', 'Jassids'],
        ),
        CropInfo(
          id: 'c8',
          name: 'Banana',
          season: 'All Season',
          soilType: 'Deep rich Loamy Soil (pH 6.5–7.5)',
          waterRequirement: 'High (1500–2000 mm)',
          durationDays: '300–365 days',
          temperatureRange: '20°C – 35°C',
          description:
              'Year-round commercial fruit crop offering high returns per acre with tissue-culture planting.',
          bestPractices: [
            'Plant tissue-culture saplings at 1.8m x 1.8m spacing with drip irrigation.',
            'De-sucker regularly, retaining only one healthy follower sucker after flowering.',
            'Prop heavy bunches with bamboo/wooden poles to prevent wind lodging.',
          ],
          commonPests: ['Panama Wilt', 'Sigatoka Leaf Spot', 'Pseudostem Weevil'],
        ),
      ];

  static List<FarmingTip> get defaultTips => const [
        FarmingTip(
          id: 't1',
          title: 'Balanced Basal NPK for Paddy',
          category: 'Fertilizer',
          cropTag: 'Paddy (Rice)',
          summary:
              'Apply 100% Phosphorus and Potash along with 50% Nitrogen during final puddling for strong root establishment.',
          dosageOrAction: 'DAP 50 kg + MOP 25 kg + Urea 25 kg per acre',
          timing: 'At transplanting (Basal)',
        ),
        FarmingTip(
          id: 't2',
          title: 'Drip Fertigation for Tomato',
          category: 'Irrigation',
          cropTag: 'Tomato',
          summary:
              'Water-soluble fertilizers through drip lines reduce wastage by 35% and boost fruit size uniformity.',
          dosageOrAction: 'NPK 19:19:19 @ 3 kg/acre twice a week',
          timing: 'Vegetative & flowering stage',
        ),
        FarmingTip(
          id: 't3',
          title: 'Neem Oil Spray for Sap-Sucking Pests',
          category: 'Pest Control',
          cropTag: 'All Crops',
          summary:
              'Eco-friendly preventive spray against aphids, whiteflies, and jassids without harming beneficial pollinators.',
          dosageOrAction: 'Azadirachtin 1500 ppm @ 3 ml per liter of water',
          timing: 'Early morning or late evening',
        ),
        FarmingTip(
          id: 't4',
          title: 'Green Manuring with Dhaincha',
          category: 'Soil Health',
          cropTag: 'All Crops',
          summary:
              'Ploughing 45-day-old Dhaincha back into the soil adds organic carbon and fixes 40–50 kg Nitrogen/ha.',
          dosageOrAction: 'Seed rate 12 kg/acre, incorporate before flowering',
          timing: 'Pre-Kharif (May–June)',
        ),
        FarmingTip(
          id: 't5',
          title: 'Zinc & Boron Micronutrient Boost',
          category: 'Fertilizer',
          cropTag: 'Maize / Turmeric / Fruit',
          summary:
              'Prevents flower drop, hollow stems, and stunted leaves by correcting hidden micronutrient deficiencies.',
          dosageOrAction: 'Chelated Zinc 1 g/L + Borax 1 g/L foliar spray',
          timing: 'Pre-flowering & early fruit set',
        ),
        FarmingTip(
          id: 't6',
          title: 'Yellow Sticky Traps for Whitefly',
          category: 'Pest Control',
          cropTag: 'Tomato / Cotton / Chilli',
          summary:
              'Traps adult whiteflies and thrips early, reducing viral leaf-curl transmission without chemical sprays.',
          dosageOrAction: 'Install 10–12 sticky traps per acre at canopy height',
          timing: '15 days after transplanting',
        ),
        FarmingTip(
          id: 't7',
          title: 'Organic Mulching to Cut Water Use',
          category: 'Irrigation',
          cropTag: 'Turmeric / Banana / Vegetables',
          summary:
              'Covering soil with paddy straw or dried leaves lowers soil temperature and cuts evaporation by up to 40%.',
          dosageOrAction: 'Spread 5–7 cm thick straw mulch between rows',
          timing: 'Immediately after planting / weeding',
        ),
        FarmingTip(
          id: 't8',
          title: 'Enriched Vermicompost Application',
          category: 'Soil Health',
          cropTag: 'All Crops',
          summary:
              'Boosts beneficial soil microbes, improves water-holding capacity, and enhances fertilizer uptake.',
          dosageOrAction: '1.5 – 2 tons per acre mixed with Trichoderma',
          timing: 'During final land preparation',
        ),
      ];

  static List<MarketLocation> get defaultMarkets => const [
        MarketLocation(
          id: 'm1',
          name: 'Erode Regulated Market',
          address: 'Perundurai Road, Erode, Tamil Nadu',
          district: 'Erode',
          latitude: 11.3410,
          longitude: 77.7172,
          openHours: '6:30 AM - 5:30 PM',
          phone: '+91 424 225 6789',
          majorCrops: ['Turmeric', 'Coconut', 'Banana', 'Maize'],
        ),
        MarketLocation(
          id: 'm2',
          name: 'Coimbatore Uzhavar Sandhai & APMC',
          address: 'Mettupalayam Road, Coimbatore, Tamil Nadu',
          district: 'Coimbatore',
          latitude: 11.0168,
          longitude: 76.9558,
          openHours: '5:30 AM - 6:30 PM',
          phone: '+91 422 243 1122',
          majorCrops: ['Banana', 'Tomato', 'Groundnut', 'Coconut'],
        ),
        MarketLocation(
          id: 'm3',
          name: 'Kolar APMC Market',
          address: 'NH-75, Tamaka Industrial Area, Kolar, Karnataka',
          district: 'Kolar',
          latitude: 13.1367,
          longitude: 78.1292,
          openHours: '5:00 AM - 7:00 PM',
          phone: '+91 8152 222410',
          majorCrops: ['Tomato', 'Potato', 'Mango', 'Onion'],
        ),
        MarketLocation(
          id: 'm4',
          name: 'Yeshwanthpur APMC Yard',
          address: 'Tumkur Road, Yeshwanthpur, Bengaluru, Karnataka',
          district: 'Bengaluru',
          latitude: 13.0285,
          longitude: 77.5409,
          openHours: '6:00 AM - 8:00 PM',
          phone: '+91 80 2337 1234',
          majorCrops: ['Onion', 'Potato', 'Paddy', 'Pulses'],
        ),
        MarketLocation(
          id: 'm5',
          name: 'Madurai Central Vegetable Mandi',
          address: 'Mattuthavani Market Complex, Madurai, Tamil Nadu',
          district: 'Madurai',
          latitude: 9.9391,
          longitude: 78.1586,
          openHours: '4:30 AM - 6:00 PM',
          phone: '+91 452 258 4410',
          majorCrops: ['Mango', 'Banana', 'Brinjal', 'Jasmine'],
        ),
        MarketLocation(
          id: 'm6',
          name: 'Guntur Mirchi & APMC Yard',
          address: 'Chuttugunta, Guntur, Andhra Pradesh',
          district: 'Guntur',
          latitude: 16.3067,
          longitude: 80.4365,
          openHours: '6:00 AM - 6:00 PM',
          phone: '+91 863 223 4567',
          majorCrops: ['Chilli', 'Paddy', 'Cotton', 'Turmeric'],
        ),
        MarketLocation(
          id: 'm7',
          name: 'Lasalgaon Onion Mandi',
          address: 'Station Road, Lasalgaon, Nashik, Maharashtra',
          district: 'Nashik',
          latitude: 20.1450,
          longitude: 74.2340,
          openHours: '7:00 AM - 6:00 PM',
          phone: '+91 2550 266 123',
          majorCrops: ['Onion', 'Grapes', 'Soybean', 'Wheat'],
        ),
        MarketLocation(
          id: 'm8',
          name: 'Indore Krishi Upaj Mandi',
          address: 'Chhawni Mandi, Indore, Madhya Pradesh',
          district: 'Indore',
          latitude: 22.7074,
          longitude: 75.8768,
          openHours: '6:30 AM - 6:30 PM',
          phone: '+91 731 240 2299',
          majorCrops: ['Wheat', 'Soybean', 'Chickpea', 'Potato'],
        ),
      ];
}
