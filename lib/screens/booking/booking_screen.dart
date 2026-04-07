// flutter_ui_taksi pick_up.dart негізінде, OpenStreetMap + Firebase + Riverpod
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/currency.dart';
import '../../core/utils/price_calculator.dart';
import '../../models/trip_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loading.dart';
import '../../widgets/app_snackbar.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _mapController = MapController();
  LatLng? _pickup;
  LatLng? _dropoff;
  String _pickupAddress = 'Орынды анықтауда...';
  String _dropoffAddress = 'Қайда барасыз?';
  List<LatLng> _routePoints = [];
  CarType _selectedCar = CarType.economy;
  double _distance = 0;
  int _duration = 0;
  bool _isLoading = false;
  int _step = 0; // 0=мекенжай, 1=авто таңдау, 2=растау

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final location = LatLng(pos.latitude, pos.longitude);
      final address = await ApiClient.reverseGeocode(location);
      setState(() {
        _pickup = location;
        _pickupAddress = address;
      });
      _mapController.move(location, 14);
    } catch (_) {
      // GPS рұқсат берілмеді — Астана орталығы
      setState(() => _pickup = const LatLng(51.1801, 71.4460));
    }
  }

  Future<void> _loadRoute() async {
    if (_pickup == null || _dropoff == null) return;
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.getRoute(_pickup!, _dropoff!);
      final points = ApiClient.parseRoutePoints(response);
      final dist = ApiClient.parseDistance(response);
      final dur = ApiClient.parseDuration(response);
      setState(() {
        _routePoints = points;
        _distance = dist;
        _duration = dur;
        _step = 1;
      });
    } catch (e) {
      if (mounted) AppSnackbar.show(context, 'Маршрут жүктелмеді', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double get _currentPrice {
    final economy = PriceCalculator.calculate(
      distanceKm: _distance,
      durationMin: _duration,
    );
    switch (_selectedCar) {
      case CarType.economy:  return economy;
      case CarType.business: return PriceCalculator.businessPrice(economy);
      case CarType.minivan:  return PriceCalculator.minivanPrice(economy);
    }
  }

  Future<void> _confirmBooking() async {
    if (_pickup == null || _dropoff == null) return;
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user == null) return;
      final trip = TripModel(
        id: '',
        passengerId: user.uid,
        status: TripStatus.searching,
        pickup: TripLocation(address: _pickupAddress, location: _pickup!),
        dropoff: TripLocation(address: _dropoffAddress, location: _dropoff!),
        carType: _selectedCar,
        estimatedPrice: _currentPrice,
        distance: _distance,
        duration: _duration,
        createdAt: DateTime.now(),
      );
      final tripId = await ref.read(tripControllerProvider.notifier).createTrip(trip);
      if (tripId != null && mounted) {
        context.pushReplacement(AppConstants.routeTracking, extra: tripId);
      }
    } catch (e) {
      if (mounted) AppSnackbar.show(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Карта
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(51.1801, 71.4460),
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrl,
                userAgentPackageName: 'com.tulpar.go',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      color: Palette.accent,
                      strokeWidth: 4,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_pickup != null)
                    Marker(
                      point: _pickup!,
                      width: 36,
                      height: 36,
                      child: Image.asset('assets/markers/marker-pin-white.png'),
                    ),
                  if (_dropoff != null)
                    Marker(
                      point: _dropoff!,
                      width: 36,
                      height: 36,
                      child: Image.asset('assets/markers/marker-pin-orange.png'),
                    ),
                ],
              ),
            ],
          ),

          // Жоғарғы бар
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Palette.darkCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Palette.darkCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Такси шақыру',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Төменгі панель
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: const BoxDecoration(
                color: Palette.darkBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: _isLoading
                  ? const AppLoading()
                  : _step == 0
                      ? _buildAddressPanel()
                      : _buildCarSelector(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Бастапқы нүкте
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Palette.darkCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Image.asset('assets/markers/marker-pin-white.png', width: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_pickupAddress,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Тастату нүктесі
        GestureDetector(
          onTap: _showDestinationSearch,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Palette.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Palette.primary.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Image.asset('assets/markers/marker-pin-orange.png', width: 20),
                const SizedBox(width: 12),
                Text(
                  _dropoffAddress,
                  style: TextStyle(
                    color: _dropoff == null
                        ? Palette.textHint
                        : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          text: 'Маршрутты құру',
          onTap: _dropoff != null ? _loadRoute : null,
        ),
      ],
    );
  }

  Widget _buildCarSelector() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_distance.toStringAsFixed(1)} км',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            Text('~$_duration мин',
                style: const TextStyle(color: Palette.textSecondary)),
          ],
        ),
        const SizedBox(height: 16),
        ...CarType.values.map((car) {
          final price = car == CarType.economy
              ? PriceCalculator.calculate(distanceKm: _distance, durationMin: _duration)
              : car == CarType.business
                  ? PriceCalculator.businessPrice(PriceCalculator.calculate(distanceKm: _distance, durationMin: _duration))
                  : PriceCalculator.minivanPrice(PriceCalculator.calculate(distanceKm: _distance, durationMin: _duration));

          return GestureDetector(
            onTap: () => setState(() => _selectedCar = car),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _selectedCar == car
                    ? Palette.primary.withOpacity(0.2)
                    : Palette.darkCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedCar == car ? Palette.primary : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/car.png', width: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(car.label,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    formatToTenge(price),
                    style: const TextStyle(
                        color: Palette.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        AppButton(
          text: 'ТАПСЫРЫС БЕРУ — ${formatToTenge(_currentPrice)}',
          onTap: _confirmBooking,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  Future<void> _showDestinationSearch() async {
    final results = await showModalBottomSheet<LatLng?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.darkBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DestinationSearch(pickup: _pickup),
    );
    if (results != null) {
      final address = await ApiClient.reverseGeocode(results);
      setState(() {
        _dropoff = results;
        _dropoffAddress = address;
      });
      _mapController.move(results, 14);
    }
  }
}

class _DestinationSearch extends StatefulWidget {
  final LatLng? pickup;
  const _DestinationSearch({this.pickup});

  @override
  State<_DestinationSearch> createState() => _DestinationSearchState();
}

class _DestinationSearchState extends State<_DestinationSearch> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _searching = false;

  Future<void> _search(String query) async {
    if (query.length < 3) return;
    setState(() => _searching = true);
    final results = await ApiClient.searchAddress(query);
    if (mounted) setState(() { _results = results; _searching = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Мекенжай іздеу...',
              prefixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Palette.primary),
                      ),
                    )
                  : const Icon(Icons.search, color: Palette.primary),
            ),
            onChanged: _search,
          ),
          const SizedBox(height: 12),
          ..._results.map((r) {
            final name = r['display_name'] as String? ?? '';
            final lat = double.tryParse(r['lat']?.toString() ?? '') ?? 0;
            final lon = double.tryParse(r['lon']?.toString() ?? '') ?? 0;
            return ListTile(
              leading: const Icon(Icons.location_on, color: Palette.accent),
              title: Text(name,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  maxLines: 2),
              onTap: () => Navigator.pop(context, LatLng(lat, lon)),
            );
          }),
        ],
      ),
    );
  }
}
