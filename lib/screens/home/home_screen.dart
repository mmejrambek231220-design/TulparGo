// flutter_ui_taksi home.dart негізінде, толықтай қайта жазылды
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../core/utils/currency.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/user_provider.dart';
import '../../widgets/app_button_icon.dart';
import '../../widgets/app_loading.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: userAsync.when(
        loading: () => const AppLoading(message: 'Жүктелуде...'),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) {
          final displayName = user?.firstName ?? 'Гость';
          final balance = user?.balance ?? 0.0;
          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildHeader(context, ref, displayName),
                    const SizedBox(height: 24),
                    _buildBalanceCard(context, balance),
                    const SizedBox(height: 24),
                    _buildServiceGrid(context),
                    const SizedBox(height: 24),
                    _buildPromoBanner(),
                    const SizedBox(height: 24),
                    _buildNearbyMap(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, String name) {
    return Row(
      children: [
        // Аватар
        GestureDetector(
          onTap: () => context.push(AppConstants.routeProfile),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Palette.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormatter.greeting(name),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Қайда барасыз?',
                style: TextStyle(fontSize: 12, color: Palette.textSecondary),
              ),
            ],
          ),
        ),
        AppButtonIcon(
          icon: 'notifications',
          hasNotification: true,
          onTap: () => context.push(AppConstants.routeNotifications),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(BuildContext context, double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Palette.gradientStart, Palette.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Баланс',
                    style:
                        TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  formatToTenge(balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppConstants.routeWallet),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ТОЛЫҚТЫРУ',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceGrid(BuildContext context) {
    final services = [
      _Service('Такси қажет?', 'car', Palette.taxiColor, AppConstants.routeBooking),
      _Service('Бакалея?', 'fruits', Palette.groceryColor, null),
      _Service('Жеткізу?', 'motorcycle', Palette.deliveryColor, null),
      _Service('Аш болдыңыз ба?', 'pizza', Palette.foodColor, null),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: services.map((s) {
        return GestureDetector(
          onTap: s.route != null ? () => context.push(s.route!) : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: s.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: s.color.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  'assets/images/${s.image}.png',
                  height: 40,
                  fit: BoxFit.contain,
                ),
                Text(
                  s.label,
                  style: TextStyle(
                    color: s.color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Palette.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'БІР САТПЕН ТӨЛЕҢІЗ!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'TulparGo кредитін іске қосыңыз',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Image.asset('assets/images/phone.png', height: 60),
        ],
      ),
    );
  }

  Widget _buildNearbyMap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Жақын жердегі жүргізушілер',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 180,
            child: FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(51.1801, 71.4460), // Астана
                initialZoom: 13,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: AppConstants.osmTileUrl,
                  userAgentPackageName: 'com.tulpar.go',
                ),
                MarkerLayer(
                  markers: List.generate(8, (i) {
                    final offsets = [
                      const LatLng(51.182, 71.448),
                      const LatLng(51.178, 71.452),
                      const LatLng(51.184, 71.444),
                      const LatLng(51.176, 71.456),
                      const LatLng(51.186, 71.440),
                      const LatLng(51.174, 71.460),
                      const LatLng(51.188, 71.436),
                      const LatLng(51.172, 71.464),
                    ];
                    return Marker(
                      point: offsets[i],
                      width: 30,
                      height: 30,
                      child: Image.asset('assets/images/car-icon.png'),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Service {
  final String label;
  final String image;
  final Color color;
  final String? route;
  const _Service(this.label, this.image, this.color, this.route);
}
