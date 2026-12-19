import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_notification.dart';
import '../../models/crop_info.dart';
import '../../models/crop_price.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Management'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => auth.logout(),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'Farmers'),
              Tab(icon: Icon(Icons.currency_rupee), text: 'Prices & Crops'),
              Tab(icon: Icon(Icons.campaign), text: 'Notify'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FarmersTab(firestore: _firestore),
            _PricesAndCropsTab(firestore: _firestore),
            _SendNotificationTab(firestore: _firestore),
          ],
        ),
      ),
    );
  }
}

class _FarmersTab extends StatelessWidget {
  final FirestoreService firestore;
  const _FarmersTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserProfile>>(
      stream: firestore.streamFarmers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final farmers = snapshot.data ?? [];
        if (farmers.isEmpty) {
          return const Center(child: Text('No registered farmers yet.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: farmers.length,
          itemBuilder: (context, index) {
            final f = farmers[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                title: Text(
                  f.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${f.village}, ${f.district} • ${f.phone}\nCrops: ${f.primaryCrops.join(', ')}',
                ),
                isThreeLine: true,
                value: f.isActive,
                onChanged: (val) async {
                  try {
                    await firestore.setFarmerActiveStatus(f.uid, val);
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to update status: $e'),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _PricesAndCropsTab extends StatelessWidget {
  final FirestoreService firestore;
  const _PricesAndCropsTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'add_crop',
            onPressed: () => _showAddCropDialog(context),
            icon: const Icon(Icons.eco),
            label: const Text('Add Crop'),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'add_price',
            onPressed: () => _showAddPriceDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Price'),
          ),
        ],
      ),
      body: StreamBuilder<List<CropPrice>>(
        stream: firestore.streamCropPrices(),
        builder: (context, snapshot) {
          final prices = snapshot.data ?? [];
          if (prices.isEmpty) {
            return const Center(
              child: Text('No crop prices yet. Tap + Add Price to create one.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
            itemCount: prices.length,
            itemBuilder: (context, index) {
              final p = prices[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    p.cropName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${p.marketName} (${p.district}) • ₹${p.modalPrice.toStringAsFixed(0)}/${p.unit}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      try {
                        await firestore.deleteCropPrice(p.id);
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to delete price: $e'),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddPriceDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final cropCtrl = TextEditingController();
    final marketCtrl = TextEditingController();
    final districtCtrl = TextEditingController();
    final modalCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    String category = 'Grain';
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Crop Price'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: cropCtrl,
                    decoration: const InputDecoration(labelText: 'Crop Name'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter crop name' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: const [
                      DropdownMenuItem(value: 'Grain', child: Text('Grain')),
                      DropdownMenuItem(
                          value: 'Vegetable', child: Text('Vegetable')),
                      DropdownMenuItem(value: 'Spice', child: Text('Spice')),
                      DropdownMenuItem(value: 'Fruit', child: Text('Fruit')),
                      DropdownMenuItem(value: 'Fiber', child: Text('Fiber')),
                    ],
                    onChanged: saving
                        ? null
                        : (v) {
                            if (v != null) category = v;
                          },
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: marketCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Mandi / Market'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: districtCtrl,
                    decoration: const InputDecoration(labelText: 'District'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: modalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Modal Price (₹/Quintal)'),
                    validator: (v) {
                      final val = double.tryParse(v ?? '') ?? 0;
                      if (val <= 0) return 'Enter a valid price > 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final modal = double.parse(modalCtrl.text.trim());
                      setDialogState(() => saving = true);
                      try {
                        await firestore.saveCropPrice(
                          CropPrice(
                            id: '',
                            cropName: cropCtrl.text.trim(),
                            category: category,
                            marketName: marketCtrl.text.trim(),
                            district: districtCtrl.text.trim(),
                            minPrice: (modal * 0.92).roundToDouble(),
                            maxPrice: (modal * 1.08).roundToDouble(),
                            modalPrice: modal,
                            updatedAt: DateTime.now(),
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Crop price saved!'),
                            backgroundColor: AppTheme.primaryGreen,
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Failed to save crop price: $e'),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                      } finally {
                        if (ctx.mounted) setDialogState(() => saving = false);
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCropDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final seasonCtrl = TextEditingController(text: 'Kharif');
    final soilCtrl = TextEditingController();
    final waterCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Crop Information'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Crop Name'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter crop name' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: seasonCtrl,
                    decoration: const InputDecoration(labelText: 'Season'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter season' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: soilCtrl,
                    decoration: const InputDecoration(labelText: 'Soil Type'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: waterCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Water Requirement'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => saving = true);
                      try {
                        await firestore.saveCropInfo(
                          CropInfo(
                            id: '',
                            name: nameCtrl.text.trim(),
                            season: seasonCtrl.text.trim(),
                            soilType: soilCtrl.text.trim(),
                            waterRequirement: waterCtrl.text.trim(),
                            durationDays: '100–120 days',
                            temperatureRange: '20°C – 30°C',
                            description: descCtrl.text.trim(),
                            bestPractices: const ['Use certified seeds.'],
                            commonPests: const ['Aphids'],
                          ),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Crop information saved!'),
                            backgroundColor: AppTheme.primaryGreen,
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Failed to save crop info: $e'),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                      } finally {
                        if (ctx.mounted) setDialogState(() => saving = false);
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SendNotificationTab extends StatefulWidget {
  final FirestoreService firestore;
  const _SendNotificationTab({required this.firestore});

  @override
  State<_SendNotificationTab> createState() => _SendNotificationTabState();
}

class _SendNotificationTabState extends State<_SendNotificationTab> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _type = 'advisory';
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter both title and message body.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await widget.firestore.sendNotification(
        AppNotification(
          id: '',
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
          type: _type,
          createdAt: DateTime.now(),
        ),
      );
      await NotificationService.showLocalNotification(
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
      );
      _titleCtrl.clear();
      _bodyCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification broadcast to farmers!'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send notification: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Alert Type'),
            items: const [
              DropdownMenuItem(value: 'advisory', child: Text('Farming Advisory')),
              DropdownMenuItem(value: 'price_alert', child: Text('Price Alert')),
              DropdownMenuItem(value: 'weather', child: Text('Weather Warning')),
              DropdownMenuItem(value: 'general', child: Text('General Notice')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _type = v);
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Notification Title'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _bodyCtrl,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Message Body'),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send),
            label: Text(_sending ? 'Sending...' : 'Send Notification'),
          ),
        ],
      ),
    );
  }
}
