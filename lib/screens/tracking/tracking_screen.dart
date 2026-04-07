import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../core/utils/currency.dart';
import '../../models/trip_model.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loading.dart';
import '../../widgets/app_snackbar.dart';

class TrackingScreen extends ConsumerWidget {
  final String tripId;
  const TrackingScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(activeTripStreamProvider(tripId));

    return tripAsync.when(
      loading: () => const Scaffold(body: AppLoading(message: 'Жүргізуші іздеуде...')),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
      data: (trip) {
        if (trip == null) return const Scaffold(body: Center(child: Text('Сапар табылмады')));

        // Сапар аяқталды → бағалау экраны
        if (trip.status == TripStatus.completed && context.mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.pushReplacement(AppConstants.routeRating, extra: tripId);
          });
        }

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
              // Статус + жүргізуші ақпараты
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
                      // Статус индикатор
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _statusColor(trip.status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          trip.status.label,
                          style: TextStyle(
                            color: _statusColor(trip.status),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (trip.driverId != null) ...[
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Palette.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 32),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Жүргізуші жолда',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16)),
                                  Text(
                                    trip.carType.label,
                                    style: const TextStyle(
                                        color: Palette.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatToTenge(trip.estimatedPrice),
                              style: const TextStyle(
                                color: Palette.accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        const _SearchingAnimation(),
                        const SizedBox(height: 16),
                      ],
                      // Болдырмау батырмасы
                      if (trip.status == TripStatus.searching)
                        AppButton(
                          text: 'Болдырмау',
                          onTap: () async {
                            await ref
                                .read(tripControllerProvider.notifier)
                                .cancelTrip(tripId, 'Жолаушы болдырмады');
                            if (context.mounted) context.go(AppConstants.routeHome);
                          },
                          isOutlined: true,
                          color: Palette.error,
                        ),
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

  Color _statusColor(TripStatus status) {
    switch (status) {
      case TripStatus.searching:   return Palette.warning;
      case TripStatus.accepted:    return Palette.primary;
      case TripStatus.arrived:     return Palette.info;
      case TripStatus.inProgress:  return Palette.success;
      case TripStatus.completed:   return Palette.success;
      case TripStatus.cancelled:   return Palette.error;
    }
  }
}

class _SearchingAnimation extends StatefulWidget {
  const _SearchingAnimation();

  @override
  State<_SearchingAnimation> createState() => _SearchingAnimationState();
}

class _SearchingAnimationState extends State<_SearchingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => Transform.scale(
            scale: 0.8 + 0.2 * _ctrl.value,
            child: child,
          ),
          child: Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: Palette.primary.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_taxi_rounded,
                color: Palette.primary, size: 32),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Жүргізуші іздеуде...',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
