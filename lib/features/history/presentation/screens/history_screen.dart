import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/fuel_log_provider.dart';
import '../widgets/add_fuel_log_sheet.dart';
import '../widgets/fuel_log_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  void _showAddLogSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddFuelLogSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(fuelLogListProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('History'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAddLogSheet(context),
              ),
            ],
          ),
          logsAsync.when(
            data: (logs) {
              if (logs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text('No logs yet.\nTap + to add one.'),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final log = logs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                        child: Dismissible(
                          key: Key(log.id.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: AppConstants.spacingMd),
                            color: Colors.red,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            ref.read(fuelLogListProvider.notifier).deleteLog(log.id!);
                          },
                          child: FuelLogCard(log: log),
                        ),
                      );
                    },
                    childCount: logs.length,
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
        onPressed: () => _showAddLogSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
