import 'package:equatable/equatable.dart';

class Vehicle extends Equatable {
  final int? id;
  final String name;
  final String type;
  final String? model;
  final String? registrationNumber;
  final String? photoPath;
  final bool isFavorite;
  final double? nextServiceOdometer;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    this.id,
    required this.name,
    required this.type,
    this.model,
    this.registrationNumber,
    this.photoPath,
    this.isFavorite = false,
    this.nextServiceOdometer,
    required this.createdAt,
    this.updatedAt,
  });

  Vehicle copyWith({
    int? id,
    String? name,
    String? type,
    String? model,
    String? registrationNumber,
    String? photoPath,
    bool? isFavorite,
    double? nextServiceOdometer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      model: model ?? this.model,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      photoPath: photoPath ?? this.photoPath,
      isFavorite: isFavorite ?? this.isFavorite,
      nextServiceOdometer: nextServiceOdometer ?? this.nextServiceOdometer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'model': model,
      'registration_number': registrationNumber,
      'photo_path': photoPath,
      'is_favorite': isFavorite ? 1 : 0,
      'next_service_odometer': nextServiceOdometer,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      model: map['model'] as String?,
      registrationNumber: map['registration_number'] as String?,
      photoPath: map['photo_path'] as String?,
      isFavorite: (map['is_favorite'] as int) == 1,
      nextServiceOdometer: map['next_service_odometer'] != null 
          ? (map['next_service_odometer'] as num).toDouble() 
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        model,
        registrationNumber,
        photoPath,
        isFavorite,
        createdAt,
        updatedAt,
      ];
}
