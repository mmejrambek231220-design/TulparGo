import 'package:latlong2/latlong.dart';

enum TripStatus {
  searching,
  accepted,
  arrived,
  inProgress,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case TripStatus.searching:   return 'Жүргізуші іздеуде';
      case TripStatus.accepted:    return 'Жүргізуші қабылдады';
      case TripStatus.arrived:     return 'Жүргізуші келді';
      case TripStatus.inProgress:  return 'Сапар жүруде';
      case TripStatus.completed:   return 'Аяқталды';
      case TripStatus.cancelled:   return 'Болдырылмады';
    }
  }

  static TripStatus fromString(String value) {
    return TripStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TripStatus.searching,
    );
  }
}

enum CarType {
  economy,
  business,
  minivan;

  String get label {
    switch (this) {
      case CarType.economy:  return 'Эконом';
      case CarType.business: return 'Бизнес';
      case CarType.minivan:  return 'Минивэн';
    }
  }
}

class TripLocation {
  final String address;
  final LatLng location;

  const TripLocation({required this.address, required this.location});

  factory TripLocation.fromMap(Map<String, dynamic> map) {
    return TripLocation(
      address: map['address'] ?? '',
      location: LatLng(
        (map['lat'] ?? 0.0).toDouble(),
        (map['lng'] ?? 0.0).toDouble(),
      ),
    );
  }

  Map<String, dynamic> toMap() => {
    'address': address,
    'lat': location.latitude,
    'lng': location.longitude,
  };
}

class TripModel {
  final String id;
  final String passengerId;
  final String? driverId;
  final TripStatus status;
  final TripLocation pickup;
  final TripLocation dropoff;
  final CarType carType;
  final double estimatedPrice;
  final double? finalPrice;
  final double? distance;
  final int? duration;
  final String paymentMethod;
  final double? passengerRating;
  final double? driverRating;
  final String? cancelReason;
  final DateTime createdAt;
  final DateTime? completedAt;

  const TripModel({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.status,
    required this.pickup,
    required this.dropoff,
    required this.carType,
    required this.estimatedPrice,
    this.finalPrice,
    this.distance,
    this.duration,
    this.paymentMethod = 'cash',
    this.passengerRating,
    this.driverRating,
    this.cancelReason,
    required this.createdAt,
    this.completedAt,
  });

  factory TripModel.fromMap(Map<String, dynamic> data, String id) {
    return TripModel(
      id: id,
      passengerId: data['passengerId'] ?? '',
      driverId: data['driverId'],
      status: TripStatus.fromString(data['status'] ?? 'searching'),
      pickup: TripLocation.fromMap(data['pickup'] ?? {}),
      dropoff: TripLocation.fromMap(data['dropoff'] ?? {}),
      carType: CarType.values.firstWhere(
        (e) => e.name == (data['carType'] ?? 'economy'),
        orElse: () => CarType.economy,
      ),
      estimatedPrice: (data['estimatedPrice'] ?? 0).toDouble(),
      finalPrice: data['finalPrice']?.toDouble(),
      distance: data['distance']?.toDouble(),
      duration: data['duration'],
      paymentMethod: data['paymentMethod'] ?? 'cash',
      passengerRating: data['passengerRating']?.toDouble(),
      driverRating: data['driverRating']?.toDouble(),
      cancelReason: data['cancelReason'],
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
      completedAt: data['completedAt'] != null
          ? DateTime.tryParse(data['completedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'passengerId': passengerId,
    if (driverId != null) 'driverId': driverId,
    'status': status.name,
    'pickup': pickup.toMap(),
    'dropoff': dropoff.toMap(),
    'carType': carType.name,
    'estimatedPrice': estimatedPrice,
    if (finalPrice != null) 'finalPrice': finalPrice,
    if (distance != null) 'distance': distance,
    if (duration != null) 'duration': duration,
    'paymentMethod': paymentMethod,
    if (passengerRating != null) 'passengerRating': passengerRating,
    if (driverRating != null) 'driverRating': driverRating,
    if (cancelReason != null) 'cancelReason': cancelReason,
    'createdAt': createdAt.toIso8601String(),
    if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
  };

  TripModel copyWith({TripStatus? status, String? driverId, double? finalPrice}) {
    return TripModel(
      id: id,
      passengerId: passengerId,
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      pickup: pickup,
      dropoff: dropoff,
      carType: carType,
      estimatedPrice: estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      distance: distance,
      duration: duration,
      paymentMethod: paymentMethod,
      passengerRating: passengerRating,
      driverRating: driverRating,
      cancelReason: cancelReason,
      createdAt: createdAt,
      completedAt: completedAt,
    );
  }
}
