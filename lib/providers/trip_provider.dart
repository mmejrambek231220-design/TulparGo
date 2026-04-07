import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_model.dart';
import '../repositories/trip_repository.dart';
import 'auth_provider.dart';

final tripRepositoryProvider = Provider<TripRepository>((ref) => TripRepository());

// Белсенді сапар (Stream)
final activeTripStreamProvider = StreamProvider.family<TripModel?, String>((ref, tripId) {
  return ref.watch(tripRepositoryProvider).watchTrip(tripId);
});

// Сапарлар тарихы
final tripHistoryProvider = FutureProvider<List<TripModel>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return [];
  return ref.watch(tripRepositoryProvider).getPassengerHistory(user.uid);
});

// Сапар контроллері
class TripController extends StateNotifier<AsyncValue<String?>> {
  final TripRepository _repo;

  TripController(this._repo) : super(const AsyncValue.data(null));

  Future<String?> createTrip(TripModel trip) async {
    state = const AsyncValue.loading();
    try {
      final id = await _repo.createTrip(trip);
      state = AsyncValue.data(id);
      return id;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> cancelTrip(String tripId, String reason) async {
    await _repo.cancelTrip(tripId, reason);
    state = const AsyncValue.data(null);
  }

  Future<void> rateDriver(String tripId, double rating, String? comment) async {
    await _repo.rateDriver(tripId, rating, comment);
  }
}

final tripControllerProvider =
    StateNotifierProvider<TripController, AsyncValue<String?>>((ref) {
  return TripController(ref.watch(tripRepositoryProvider));
});
