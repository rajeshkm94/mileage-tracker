import 'package:equatable/equatable.dart';

class DailyLog extends Equatable {
  final int? id;
  final int vehicleId;
  final DateTime date;
  final double startKm;
  final double endKm;
  final double distance;
  final String? notes;
  final DateTime createdAt;

  const DailyLog({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.startKm,
    required this.endKm,
    required this.distance,
    this.notes,
    required this.createdAt,
  });

  DailyLog copyWith({
    int? id,
    int? vehicleId,
    DateTime? date,
    double? startKm,
    double? endKm,
    double? distance,
    String? notes,
    DateTime? createdAt,
  }) {
    return DailyLog(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      startKm: startKm ?? this.startKm,
      endKm: endKm ?? this.endKm,
      distance: distance ?? this.distance,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'date': date.toIso8601String(),
      'start_km': startKm,
      'end_km': endKm,
      'distance': distance,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DailyLog.fromMap(Map<String, dynamic> map) {
    return DailyLog(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      date: DateTime.parse(map['date'] as String),
      startKm: (map['start_km'] as num).toDouble(),
      endKm: (map['end_km'] as num).toDouble(),
      distance: (map['distance'] as num).toDouble(),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        date,
        startKm,
        endKm,
        distance,
        notes,
        createdAt,
      ];
}
