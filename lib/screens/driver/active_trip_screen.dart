import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../models/trip_model.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loading.dart';

class ActiveTripScreen extends ConsumerWidget {
  final String tripId;
  const ActiveTripScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(activeTripStreamProvider(tripId));

    return tripAsync.when(
      loading: () => const Scaffold(body: AppLoading()),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
      data: (trip) {
        if (trip == null) return const Scaffold(body: Center(child: Text('Сапар жоқ')));

        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: trip.pickup.location,
                  initialZoom: 14,
                ),
                children: [
                  TileLayer(
                    urlTemplate: AppConstants.osmTileUrl,
                    userAgentPackageName: 'com.tulpar.go',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: trip.pickup.location,
                        width: 36, height: 36,
                        child: Image.asset('assets/markers/marker-pin-white.png'),
                      ),
                      Marker(
                        point: trip.dropoff.location,
                        width: 36, height: 36,
                        child: Image.asset('assets/markers/marker-pin-orange.png'),
                      ),
                    ],
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Palette.darkBg,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Palette.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(trip.status.label,
                            style: const TextStyle(
                                color: Palette.primary, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 20),
                      _buildActionButton(context, ref, trip),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context, WidgetRef ref, TripModel trip) {
    switch (trip.status) {
      case TripStatus.accepted:
        return AppButton(
          text: 'ЖОЛАУШЫ ЖАНЫНА КЕЛДІМ',
          onTap: () => ref.read(tripRepositoryProvider).updateStatus(tripId, TripStatus.arrived),
          color: Palette.info,
        );
      case TripStatus.arrived:
        return AppButton(
          text: 'ЖОЛАУШЫ ОТЫРДЫ',
          onTap: () => ref.read(tripRepositoryProvider).updateStatus(tripId, TripStatus.inProgress),
          color: Palette.primary,
        );
      case TripStatus.inProgress:
        return AppButton(
          text: 'САПАР АЯҚТАЛДЫ',
          onTap: () async {
            await ref.read(tripRepositoryProvider).updateStatus(tripId, TripStatus.completed);
            if (context.mounted) context.go(AppConstants.routeDriverHome);
          },
          color: Palette.success,
        );
      default:
        return const SizedBox();
    }
  }
}
