import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/datasources/local/database_helper.dart';
import '../../../history/presentation/providers/fuel_log_provider.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../vehicles/presentation/screens/vehicle_list_screen.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showClearDataDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This will permanently delete all vehicles and fuel logs. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.clearAllData();
      // Refresh providers
      ref.invalidate(vehicleListProvider);
      ref.invalidate(fuelLogListProvider);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared successfully')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Settings'),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildSectionHeader(context, 'Tools & Management'),
              ListTile(
                leading: const Icon(Icons.calculate),
                title: const Text('Mileage Calculator'),
                subtitle: const Text('Calculate trip costs & fuel'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_car),
                title: const Text('Manage Vehicles'),
                subtitle: const Text('Add or edit your vehicles'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VehicleListScreen()),
                  );
                },
              ),
              const Divider(),

              _buildSectionHeader(context, 'Appearance'),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('App Theme'),
                subtitle: Text(_getThemeModeText(themeMode)),
                trailing: DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System Default'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light Mode'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark Mode'),
                    ),
                  ],
                  onChanged: (ThemeMode? newMode) {
                    if (newMode != null) {
                      ref.read(themeModeProvider.notifier).setTheme(newMode);
                    }
                  },
                ),
              ),
              const Divider(),
              
              _buildSectionHeader(context, 'Units & Formats'),
              const ListTile(
                leading: Icon(Icons.straighten),
                title: Text('Distance Unit'),
                subtitle: Text('Kilometers (km)'),
                trailing: Icon(Icons.chevron_right),
                enabled: false, // Placeholder for future implementation
              ),
              const ListTile(
                leading: Icon(Icons.local_gas_station),
                title: Text('Volume Unit'),
                subtitle: Text('Liters (L)'),
                trailing: Icon(Icons.chevron_right),
                enabled: false, // Placeholder for future implementation
              ),
              const Divider(),

              _buildSectionHeader(context, 'Data Management'),
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('Export Data'),
                subtitle: const Text('Save logs as CSV'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export feature coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Clear All Data', style: TextStyle(color: Colors.red)),
                onTap: () => _showClearDataDialog(context, ref),
              ),
              const Divider(),

              _buildSectionHeader(context, 'About'),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('1.0.0'),
              ),
              const SizedBox(height: AppConstants.spacingXl),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacingMd,
        AppConstants.spacingLg,
        AppConstants.spacingMd,
        AppConstants.spacingSm,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System Default';
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
    }
  }
}
