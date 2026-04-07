import 'package:latlong2/latlong.dart';

class VehicleModel {
  final String brand;
  final String model;
  final int year;
  final String color;
  final String plateNumber;
  final String type;
  final List<String> photoUrls;

  const VehicleModel({
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.plateNumber,
    required this.type,
    this.photoUrls = const [],
  });

  factory VehicleModel.fromMap(Map<String, dynamic> map) => VehicleModel(
    brand: map['brand'] ?? '',
    model: map['model'] ?? '',
    year: map['year'] ?? 2020,
    color: map['color'] ?? '',
    plateNumber: map['plateNumber'] ?? '',
    type: map['type'] ?? 'economy',
    photoUrls: List<String>.from(map['photoUrls'] ?? []),
  );

  Map<String, dynamic> toMap() => {
    'brand': brand,
    'model': model,
    'year': year,
    'color': color,
    'plateNumber': plateNumber,
    'type': type,
    'photoUrls': photoUrls,
  };

  String get fullName => '$brand $model ($year)';
}

class DriverModel {
  final String uid;
  final String licenseNumber;
  final DateTime licenseExpiry;
  final bool isVerified;
  final bool isBlocked;
  final LatLng? currentLocation;
  final VehicleModel vehicle;
  final double todayEarnings;

  const DriverModel({
    required this.uid,
    required this.licenseNumber,
    required this.licenseExpiry,
    this.isVerified = false,
    this.isBlocked = false,
    this.currentLocation,
    required this.vehicle,
    this.todayEarnings = 0,
  });
}
