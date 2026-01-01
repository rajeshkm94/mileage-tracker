import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/mileage_calculator_provider.dart';
import '../widgets/mileage_result_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _fuelController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _distanceController.dispose();
    _fuelController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_formKey.currentState?.validate() ?? false) {
      final distance = double.tryParse(_distanceController.text) ?? 0;
      final fuel = double.tryParse(_fuelController.text) ?? 0;
      final price = double.tryParse(_priceController.text);

      ref.read(mileageCalculatorProvider.notifier).calculate(
            distance,
            fuel,
            price: price,
          );
      
      // Hide keyboard
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Mileage Calculator'),
            centerTitle: false,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const MileageResultCard(),
                    const SizedBox(height: AppConstants.spacingLg),
                    AppTextField(
                      controller: _distanceController,
                      label: 'Distance Traveled',
                      hint: 'Enter distance',
                      suffixText: 'km',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.straighten,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter distance';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    AppTextField(
                      controller: _fuelController,
                      label: 'Fuel Consumed',
                      hint: 'Enter fuel amount',
                      suffixText: 'L',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.local_gas_station,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter fuel amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    AppTextField(
                      controller: _priceController,
                      label: 'Fuel Price (Optional)',
                      hint: 'Price per liter',
                      suffixText: '₹',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.currency_rupee,
                    ),
                    const SizedBox(height: AppConstants.spacingXl),
                    AppButton(
                      label: 'Calculate Mileage',
                      icon: Icons.calculate,
                      onPressed: _calculate,
                      isFullWidth: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
