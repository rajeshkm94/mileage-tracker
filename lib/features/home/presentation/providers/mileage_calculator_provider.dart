import 'package:flutter_riverpod/flutter_riverpod.dart';

class MileageState {
  final double? distance;
  final double? fuel;
  final double? result;
  final double? costPerKm;
  final String efficiencyRating;

  const MileageState({
    this.distance,
    this.fuel,
    this.result,
    this.costPerKm,
    this.efficiencyRating = '',
  });

  MileageState copyWith({
    double? distance,
    double? fuel,
    double? result,
    double? costPerKm,
    String? efficiencyRating,
  }) {
    return MileageState(
      distance: distance ?? this.distance,
      fuel: fuel ?? this.fuel,
      result: result ?? this.result,
      costPerKm: costPerKm ?? this.costPerKm,
      efficiencyRating: efficiencyRating ?? this.efficiencyRating,
    );
  }
}

class MileageCalculatorNotifier extends StateNotifier<MileageState> {
  MileageCalculatorNotifier() : super(const MileageState());

  void calculate(double distance, double fuel, {double? price}) {
    if (fuel <= 0) return;
    
    final mileage = distance / fuel;
    double? costPerKm;
    
    if (price != null && price > 0) {
      costPerKm = price / mileage;
    }

    String rating = 'Average';
    if (mileage > 20) { // Assuming car standard for now, can be dynamic based on vehicle type
      rating = 'Excellent';
    } else if (mileage < 10) {
      rating = 'Poor';
    }

    state = state.copyWith(
      distance: distance,
      fuel: fuel,
      result: mileage,
      costPerKm: costPerKm,
      efficiencyRating: rating,
    );
  }

  void reset() {
    state = const MileageState();
  }
}

final mileageCalculatorProvider = StateNotifierProvider<MileageCalculatorNotifier, MileageState>((ref) {
  return MileageCalculatorNotifier();
});
