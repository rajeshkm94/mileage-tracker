import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../data/models/vehicle_model.dart';
import '../providers/vehicle_provider.dart';

class AddVehicleSheet extends ConsumerStatefulWidget {
  final Vehicle? vehicleToEdit;

  const AddVehicleSheet({super.key, this.vehicleToEdit});

  @override
  ConsumerState<AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends ConsumerState<AddVehicleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _modelController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _serviceOdometerController = TextEditingController();
  String _selectedType = 'Car';

  final List<String> _vehicleTypes = ['Car', 'Bike', 'Scooter', 'Truck', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.vehicleToEdit != null) {
      _nameController.text = widget.vehicleToEdit!.name;
      _modelController.text = widget.vehicleToEdit!.model ?? '';
      _regNumberController.text = widget.vehicleToEdit!.registrationNumber ?? '';
      _serviceOdometerController.text = widget.vehicleToEdit!.nextServiceOdometer?.toString() ?? '';
      _selectedType = widget.vehicleToEdit!.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _regNumberController.dispose();
    _serviceOdometerController.dispose();
    super.dispose();
  }

  void _saveVehicle() {
    if (_formKey.currentState?.validate() ?? false) {
      final vehicle = Vehicle(
        id: widget.vehicleToEdit?.id,
        name: _nameController.text,
        type: _selectedType,
        model: _modelController.text.isEmpty ? null : _modelController.text,
        registrationNumber: _regNumberController.text.isEmpty ? null : _regNumberController.text,
        nextServiceOdometer: _serviceOdometerController.text.isEmpty 
            ? null 
            : double.tryParse(_serviceOdometerController.text),
        createdAt: widget.vehicleToEdit?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: widget.vehicleToEdit?.isFavorite ?? false,
      );

      if (widget.vehicleToEdit != null) {
        ref.read(vehicleListProvider.notifier).updateVehicle(vehicle);
      } else {
        ref.read(vehicleListProvider.notifier).addVehicle(vehicle);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                widget.vehicleToEdit != null ? 'Edit Vehicle' : 'Add New Vehicle',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingLg),
              AppTextField(
                controller: _nameController,
                label: 'Vehicle Name',
                hint: 'e.g. My Honda City',
                prefixIcon: Icons.directions_car,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: AppConstants.spacingMd),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Vehicle Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  ),
                  prefixIcon: const Icon(Icons.category),
                ),
                items: _vehicleTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedType = value);
                },
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppTextField(
                controller: _modelController,
                label: 'Model (Optional)',
                hint: 'e.g. 2023 ZX CVT',
                prefixIcon: Icons.info_outline,
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppTextField(
                controller: _regNumberController,
                label: 'Registration Number (Optional)',
                hint: 'e.g. KA 01 AB 1234',
                prefixIcon: Icons.confirmation_number,
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppTextField(
                controller: _serviceOdometerController,
                label: 'Next Service Odometer (Optional)',
                hint: 'e.g. 15000',
                prefixIcon: Icons.build,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              AppButton(
                label: 'Save Vehicle',
                onPressed: _saveVehicle,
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
