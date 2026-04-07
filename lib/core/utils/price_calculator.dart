import '../../config/app_constants.dart';

class PriceCalculator {
  static double calculate({
    required double distanceKm,
    required int durationMin,
    double? baseFare,
    double? pricePerKm,
    double? pricePerMin,
    double surgeMultiplier = 1.0,
  }) {
    final base = baseFare ?? AppConstants.baseFare;
    final perKm = pricePerKm ?? AppConstants.pricePerKm;
    final perMin = pricePerMin ?? AppConstants.pricePerMin;

    final price = base + (distanceKm * perKm) + (durationMin * perMin);
    final withSurge = price * surgeMultiplier;

    return withSurge < AppConstants.minFare ? AppConstants.minFare : withSurge;
  }

  static double businessPrice(double economyPrice) => economyPrice * 1.7;
  static double minivanPrice(double economyPrice) => economyPrice * 2.1;

  // Жүргізуші табысы (комиссия шегергеннен кейін)
  static double driverEarning(double price) =>
      price * (1 - AppConstants.commissionRate);
}
