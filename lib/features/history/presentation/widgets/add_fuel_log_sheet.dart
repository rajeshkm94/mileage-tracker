import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/fuel_log_model.dart';
import '../../../../data/models/vehicle_model.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../providers/fuel_log_provider.dart';

class AddFuelLogSheet extends ConsumerStatefulWidget {
  const AddFuelLogSheet({super.key});

  @override
  ConsumerState<AddFuelLogSheet> createState() => _AddFuelLogSheetState();
}

class _AddFuelLogSheetState extends ConsumerState<AddFuelLogSheet> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _odometerController = TextEditingController();
  final _fuelController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  Vehicle? _selectedVehicle;
  bool _isOdometerMode = true;
  bool _isFullTank = true;
  double? _lastOdometer;
  bool _isLoadingLastLog = false;

  @override
  void dispose() {
    _distanceController.dispose();
    _odometerController.dispose();
    _fuelController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadLastLog(Vehicle vehicle) async {
    // Avoid setting state if not mounted
    if (!mounted) return;
    
    setState(() => _isLoadingLastLog = true);
    final lastLog = await ref.read(fuelLogListProvider.notifier).getLastLog(vehicle.id!);
    
    if (mounted) {
      setState(() {
        _lastOdometer = lastLog?.odometer;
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

      double distance;
      double? currentOdometer;

      if (_isOdometerMode) {
        if (_lastOdometer == null) {
           // If no previous odometer, we assume distance is 0 or user must enter distance manually.
           // But here we just take the odometer reading.
           // Let's assume distance is 0 for the first log in Odometer mode.
           distance = 0;
           currentOdometer = double.tryParse(_odometerController.text);
        } else {
           currentOdometer = double.parse(_odometerController.text);
           if (currentOdometer < _lastOdometer!) {
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text('Current odometer cannot be less than previous')),
             );
             return;
           }
           distance = currentOdometer - _lastOdometer!;
        }
      } else {
        distance = double.parse(_distanceController.text);
        if (_lastOdometer != null) {
          currentOdometer = _lastOdometer! + distance;
        }
      }

      final fuel = double.parse(_fuelController.text);
      final price = double.tryParse(_priceController.text);
      
      final mileage = fuel > 0 ? distance / fuel : 0.0;
      final totalCost = price != null ? price * fuel : null;

      final log = FuelLog(
        vehicleId: _selectedVehicle!.id!,
        distance: distance,
        fuel: fuel,
        mileage: mileage,
        fuelPrice: price,
        totalCost: totalCost,
        odometer: currentOdometer,
        isFullTank: _isFullTank,
        logDate: _selectedDate,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now(),
      );

      ref.read(fuelLogListProvider.notifier).addLog(log);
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
                'Add Fuel Log',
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
                    // Load last log for the default vehicle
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

              // Entry Type Toggle
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true, 
                    label: Text('Odometer'),
                    icon: Icon(Icons.speed),
                  ),
                  ButtonSegment(
                    value: false, 
                    label: Text('Distance'),
                    icon: Icon(Icons.add_road),
                  ),
                ],
                selected: {_isOdometerMode},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _isOdometerMode = newSelection.first;
                  });
                },
              ),
              
              const SizedBox(height: AppConstants.spacingMd),

              if (_isOdometerMode) ...[
                if (_isLoadingLastLog)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ))
                else if (_lastOdometer != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'Previous Odometer: ${_lastOdometer!.toStringAsFixed(1)} km',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'No previous odometer record.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                      ),
                    ),
                  ),
                
                AppTextField(
                  controller: _odometerController,
                  label: 'Current Odometer',
                  suffixText: 'km',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icons.speed,
                  validator: (v) {
                    if (!_isOdometerMode) return null;
                    if (v?.isEmpty ?? true) return 'Required';
                    return null;
                  },
                ),
              ] else ...[
                AppTextField(
                  controller: _distanceController,
                  label: 'Distance Traveled',
                  suffixText: 'km',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icons.add_road,
                  validator: (v) {
                    if (_isOdometerMode) return null;
                    if (v?.isEmpty ?? true) return 'Required';
                    return null;
                  },
                ),
              ],
              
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
              
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _fuelController,
                      label: 'Fuel',
                      suffixText: 'L',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingMd),
                  Expanded(
                    child: AppTextField(
                      controller: _priceController,
                      label: 'Price/L',
                      suffixText: '₹',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.currency_rupee,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingMd),

              // Full Tank Checkbox
              CheckboxListTile(
                value: _isFullTank,
                onChanged: (v) => setState(() => _isFullTank = v ?? true),
                title: const Text('Full Tank'),
                subtitle: const Text('Uncheck if this was a partial refill'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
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
