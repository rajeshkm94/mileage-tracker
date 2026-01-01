import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/daily_log_model.dart';
import '../../../../data/models/vehicle_model.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../providers/daily_log_provider.dart';

class AddDailyLogSheet extends ConsumerStatefulWidget {
  const AddDailyLogSheet({super.key});

  @override
  ConsumerState<AddDailyLogSheet> createState() => _AddDailyLogSheetState();
}

class _AddDailyLogSheetState extends ConsumerState<AddDailyLogSheet> {
  final _formKey = GlobalKey<FormState>();
  final _startKmController = TextEditingController();
  final _endKmController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  Vehicle? _selectedVehicle;
  bool _isLoadingLastLog = false;

  @override
  void dispose() {
    _startKmController.dispose();
    _endKmController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadLastLog(Vehicle vehicle) async {
    if (!mounted) return;
    
    setState(() => _isLoadingLastLog = true);
    final lastLog = await ref.read(dailyLogListProvider.notifier).getLastLog(vehicle.id!);
    
    if (mounted) {
      setState(() {
        if (lastLog != null) {
          _startKmController.text = lastLog.endKm.toString();
        }
        _isLoadingLastLog = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveLog() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedVehicle == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a vehicle')),
        );
        return;
      }

      final startKm = double.parse(_startKmController.text);
      final endKm = double.parse(_endKmController.text);

      if (endKm < startKm) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('End KM cannot be less than Start KM')),
        );
        return;
      }

      final distance = endKm - startKm;

      final log = DailyLog(
        vehicleId: _selectedVehicle!.id!,
        date: _selectedDate,
        startKm: startKm,
        endKm: endKm,
        distance: distance,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now(),
      );

      ref.read(dailyLogListProvider.notifier).addLog(log);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(vehicleListProvider);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppConstants.spacingMd,
        right: AppConstants.spacingMd,
        top: AppConstants.spacingMd,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusXl)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Daily Log',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingLg),
              
              // Vehicle Selector
              vehiclesAsync.when(
                data: (vehicles) {
                  if (vehicles.isEmpty) {
                    return const Text('Please add a vehicle first');
                  }
                  // Set default selection if not set
                  if (_selectedVehicle == null && vehicles.isNotEmpty) {
                    try {
                      _selectedVehicle = vehicles.firstWhere((v) => v.isFavorite);
                    } catch (_) {
                      _selectedVehicle = vehicles.first;
                    }
                    Future.microtask(() => _loadLastLog(_selectedVehicle!));
                  }
                  
                  return DropdownButtonFormField<Vehicle>(
                    initialValue: _selectedVehicle,
                    decoration: InputDecoration(
                      labelText: 'Vehicle',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      ),
                      prefixIcon: const Icon(Icons.directions_car),
                    ),
                    items: vehicles.map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(v.name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedVehicle = v);
                        _loadLastLog(v);
                      }
                    },
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Error loading vehicles'),
              ),
              
              const SizedBox(height: AppConstants.spacingMd),
              
              // Date Picker
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                    ),
                  ),
                  child: Text(
                    DateFormat.yMMMd().format(_selectedDate),
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.spacingMd),
              
              if (_isLoadingLastLog)
                const Center(child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                )),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _startKmController,
                      label: 'Start KM',
                      suffixText: 'km',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingMd),
                  Expanded(
                    child: AppTextField(
                      controller: _endKmController,
                      label: 'End KM',
                      suffixText: 'km',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppConstants.spacingMd),
              
              AppTextField(
                controller: _notesController,
                label: 'Notes (Optional)',
                prefixIcon: Icons.note,
              ),
              
              const SizedBox(height: AppConstants.spacingXl),
              
              AppButton(
                label: 'Save Log',
                onPressed: _saveLog,
                isFullWidth: true,
              ),
              const SizedBox(height: AppConstants.spacingLg),
            ],
          ),
        ),
      ),
    );
  }
}
