import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/add_vehicle_sheet.dart';
import '../widgets/vehicle_card.dart';

class VehicleListScreen extends ConsumerWidget {
  const VehicleListScreen({super.key});

  void _showAddVehicleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddVehicleSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehicleListProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('My Vehicles'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAddVehicleSheet(context),
              ),
            ],
          ),
          vehiclesAsync.when(
            data: (vehicles) {
              if (vehicles.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text('No vehicles added yet.\nTap + to add one.'),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final vehicle = vehicles[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                        child: Dismissible(
                          key: Key(vehicle.id.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: AppConstants.spacingMd),
                            color: Colors.red,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Vehicle?'),
                                content: const Text('This will also delete all associated fuel logs.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) {
                            ref.read(vehicleListProvider.notifier).deleteVehicle(vehicle.id!);
                          },
                          child: VehicleCard(
                            vehicle: vehicle,
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => AddVehicleSheet(vehicleToEdit: vehicle),
                              );
                            },
                          ),
                        ),
                      );
                    },
                    childCount: vehicles.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddVehicleSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
