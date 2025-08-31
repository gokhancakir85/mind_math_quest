import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/features/settings/viewmodel/settings_view_model.dart';
import 'package:mindmath_quest/src/core/services/purchase_service.dart';

/// A screen that allows the user to configure the application settings.
class SettingsScreen extends ConsumerWidget {
  /// Creates a new settings screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSoundEnabled = ref.watch(settingsViewModelProvider);
    final settingsViewModel = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SwitchListTile(
            title: const Text('Sound Effects'),
            secondary: const Icon(Icons.volume_up),
            value: isSoundEnabled,
            onChanged: (value) {
              settingsViewModel.setSoundEnabled(value);
            },
          ),
          const Divider(),
          const ListTile(
            title: Text('Language'),
            subtitle: Text('Coming soon'),
            leading: Icon(Icons.language),
            enabled: false,
          ),
          const Divider(),
          ListTile(
            title: const Text('Purchase Premium'),
            subtitle: const Text('Remove ads and unlock all features'),
            leading: const Icon(Icons.star),
            onTap: () {
              // In a real app, you would show a confirmation dialog.
              ref.read(purchaseServiceProvider).buyProduct('remove_ads');
            },
          ),
        ],
      ),
    );
  }
}

/// A provider for the purchase service.
final purchaseServiceProvider = Provider((ref) => PurchaseService());
