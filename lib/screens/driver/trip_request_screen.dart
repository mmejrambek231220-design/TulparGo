import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../core/utils/currency.dart';
import '../../models/trip_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loading.dart';

class TripRequestScreen extends ConsumerStatefulWidget {
  final String tripId;
  const TripRequestScreen({super.key, required this.tripId});

  @override
  ConsumerState<TripRequestScreen> createState() => _TripRequestScreenState();
}

class _TripRequestScreenState extends ConsumerState<TripRequestScreen> {
  int _secondsLeft = AppConstants.tripRequestTimeout;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
        if (mounted) context.go(AppConstants.routeDriverHome);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  Future<void> _accept(TripModel trip) async {
    _timer?.cancel();
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;
    await ref.read(tripRepositoryProvider).acceptTrip(trip.id, user.uid);
    if (mounted) {
      context.pushReplacement(AppConstants.routeActiveTrip, extra: trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(activeTripStreamProvider(widget.tripId));

    return Scaffold(
      body: tripAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (trip) {
          if (trip == null) return const Center(child: Text('Тапсырыс жоқ'));
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Таймер
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80, height: 80,
                        child: CircularProgressIndicator(
                          value: _secondsLeft / AppConstants.tripRequestTimeout,
                          color: _secondsLeft > 10 ? Palette.primary : Palette.error,
                          strokeWidth: 6,
                          backgroundColor: Palette.darkBorder,
                        ),
                      ),
                      Text(
                        '$_secondsLeft',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Жаңа тапсырыс!',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  const SizedBox(height: 32),
                  // Маршрут
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Palette.darkCard,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _RouteRow(
                          icon: Icons.circle, color: Colors.white,
                          address: trip.pickup.address,
                          label: 'Алу нүктесі',
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 5),
                          child: SizedBox(
                            height: 24,
                            child: VerticalDivider(color: Palette.darkBorder, width: 1),
                          ),
                        ),
                        _RouteRow(
                          icon: Icons.location_on, color: Palette.accent,
                          address: trip.dropoff.address,
                          label: 'Тастату нүктесі',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoChip(
                          label: 'Болжамды табыс',
                          value: formatToTenge(
                            trip.estimatedPrice * (1 - AppConstants.commissionRate),
                          ),
                          color: Palette.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoChip(
                          label: 'Авто типі',
                          value: trip.carType.label,
                          color: Palette.primary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Өткізу',
                          onTap: () => context.go(AppConstants.routeDriverHome),
                          isOutlined: true,
                          color: Palette.grey2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          text: 'Қабылдау',
                          onTap: () => _accept(trip),
                          color: Palette.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String address;
  final String label;
  const _RouteRow({required this.icon, required this.color, required this.address, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Palette.textSecondary, fontSize: 11)),
              Text(address,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _InfoChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Palette.textSecondary, fontSize: 11)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
