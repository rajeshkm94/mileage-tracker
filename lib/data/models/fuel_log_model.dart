import 'package:equatable/equatable.dart';

class FuelLog extends Equatable {
  final int? id;
  final int vehicleId;
  final double distance;
  final double fuel;
  final double mileage;
  final double? fuelPrice;
  final double? totalCost;
  final double? odometer;
  final bool isFullTank;
  final DateTime logDate;
  final String? notes;
  final String? location;
  final DateTime createdAt;

  const FuelLog({
    this.id,
    required this.vehicleId,
    required this.distance,
    required this.fuel,
    required this.mileage,
    this.fuelPrice,
    this.totalCost,
    this.odometer,
    this.isFullTank = true,
    required this.logDate,
    this.notes,
    this.location,
    required this.createdAt,
  });

  FuelLog copyWith({
    int? id,
    int? vehicleId,
    double? distance,
    double? fuel,
    double? mileage,
    double? fuelPrice,
    double? totalCost,
    double? odometer,
    bool? isFullTank,
    DateTime? logDate,
    String? notes,
    String? location,
    DateTime? createdAt,
  }) {
    return FuelLog(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      distance: distance ?? this.distance,
      fuel: fuel ?? this.fuel,
      mileage: mileage ?? this.mileage,
      fuelPrice: fuelPrice ?? this.fuelPrice,
      totalCost: totalCost ?? this.totalCost,
      odometer: odometer ?? this.odometer,
      isFullTank: isFullTank ?? this.isFullTank,
      logDate: logDate ?? this.logDate,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'distance': distance,
      'fuel': fuel,
      'mileage': mileage,
      'fuel_price': fuelPrice,
      'total_cost': totalCost,
      'odometer': odometer,
      'is_full_tank': isFullTank ? 1 : 0,
      'log_date': logDate.toIso8601String(),
      'notes': notes,
      'location': location,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FuelLog.fromMap(Map<String, dynamic> map) {
    return FuelLog(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      distance: (map['distance'] as num).toDouble(),
      fuel: (map['fuel'] as num).toDouble(),
      mileage: (map['mileage'] as num).toDouble(),
      fuelPrice: map['fuel_price'] != null ? (map['fuel_price'] as num).toDouble() : null,
      totalCost: map['total_cost'] != null ? (map['total_cost'] as num).toDouble() : null,
      odometer: map['odometer'] != null ? (map['odometer'] as num).toDouble() : null,
      isFullTank: map['is_full_tank'] == 1,
      logDate: DateTime.parse(map['log_date'] as String),
      notes: map['notes'] as String?,
      location: map['location'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        distance,
        fuel,
        mileage,
        fuelPrice,
        totalCost,
        odometer,
        isFullTank,
        logDate,
        notes,
        location,
        createdAt,
      ];
}
