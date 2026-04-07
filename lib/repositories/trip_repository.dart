import 'dart:async';
import '../models/trip_model.dart';

class TripRepository {
  final Map<String, TripModel> _trips = {};
  final Map<String, StreamController<TripModel?>> _controllers = {};

  Future<String> createTrip(TripModel trip) async {
    _trips[trip.id] = trip;
    _controllers[trip.id]?.add(trip);
    return trip.id;
  }

  Stream<TripModel?> watchTrip(String tripId) {
    _controllers[tripId] ??= StreamController<TripModel?>.broadcast();
    return _controllers[tripId]!.stream;
  }

  Future<void> acceptTrip(String tripId, String driverId) async {
    final trip = _trips[tripId];
    if (trip == null) return;
    final updated = trip.copyWith(status: TripStatus.accepted, driverId: driverId);
    _trips[tripId] = updated;
    _controllers[tripId]?.add(updated);
  }

  Future<void> updateStatus(String tripId, TripStatus status) async {
    final trip = _trips[tripId];
    if (trip == null) return;
    final updated = trip.copyWith(status: status);
    _trips[tripId] = updated;
    _controllers[tripId]?.add(updated);
  }

  Future<void> cancelTrip(String tripId, String reason) async {
    await updateStatus(tripId, TripStatus.cancelled);
  }

  Future<void> rateDriver(String tripId, double rating, String? comment) async {}
  Future<void> ratePassenger(String tripId, double rating) async {}

  Future<List<TripModel>> getPassengerHistory(String userId, {int limit = 20}) async {
    return _trips.values
        .where((t) => t.passengerId == userId && t.status == TripStatus.completed)
        .toList();
  }

  Future<List<TripModel>> getDriverHistory(String driverId, {int limit = 20}) async {
    return _trips.values
        .where((t) => t.driverId == driverId && t.status == TripStatus.completed)
        .toList();
  }

  Future<TripModel?> getActiveTrip(String userId) async {
    final activeStatuses = [
      TripStatus.searching, TripStatus.accepted, TripStatus.arrived, TripStatus.inProgress
    ];
    return _trips.values
        .where((t) => t.passengerId == userId && activeStatuses.contains(t.status))
        .firstOrNull;
  }
}
