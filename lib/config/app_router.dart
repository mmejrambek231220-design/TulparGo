import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/booking/booking_screen.dart';
import '../screens/tracking/tracking_screen.dart';
import '../screens/rating/rating_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/wallet/wallet_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/driver/driver_home_screen.dart';
import '../screens/driver/trip_request_screen.dart';
import '../screens/driver/active_trip_screen.dart';
import '../screens/driver/driver_registration/driver_reg_screen.dart';
import 'app_constants.dart';

class _AuthNotifier extends ChangeNotifier {
  late final StreamSubscription<UserModel?> _sub;
  UserModel? _user;

  _AuthNotifier(Stream<UserModel?> stream) {
    _sub = stream.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  bool get isLoggedIn => _user != null;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authStream = ref.watch(authRepositoryProvider).authStateChanges;
  final notifier = _AuthNotifier(authStream);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppConstants.routeSplash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final isLoggedIn = notifier.isLoggedIn;
      final isSplash = state.matchedLocation == AppConstants.routeSplash;
      final isOnboarding = state.matchedLocation == AppConstants.routeOnboarding;
      final isAuthRoute = [
        AppConstants.routeLogin,
        AppConstants.routeOtp,
        AppConstants.routeRegister,
      ].contains(state.matchedLocation);

      if (isSplash || isOnboarding) return null;
      if (!isLoggedIn && !isAuthRoute) return AppConstants.routeLogin;
      if (isLoggedIn && isAuthRoute) return AppConstants.routeHome;
      return null;
    },
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeOnboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.routeOtp,
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpScreen(phone: phone);
        },
      ),
      GoRoute(
        path: AppConstants.routeRegister,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppConstants.routeHome,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppConstants.routeBooking,
        builder: (context, state) => const BookingScreen(),
      ),
      GoRoute(
        path: AppConstants.routeTracking,
        builder: (context, state) {
          final tripId = state.extra as String? ?? '';
          return TrackingScreen(tripId: tripId);
        },
      ),
      GoRoute(
        path: AppConstants.routeRating,
        builder: (context, state) {
          final tripId = state.extra as String? ?? '';
          return RatingScreen(tripId: tripId);
        },
      ),
      GoRoute(
        path: AppConstants.routeHistory,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: AppConstants.routeWallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppConstants.routeProfile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppConstants.routeNotifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppConstants.routeDriverRegister,
        builder: (context, state) => const DriverRegScreen(),
      ),
      GoRoute(
        path: AppConstants.routeDriverHome,
        builder: (context, state) => const DriverHomeScreen(),
      ),
      GoRoute(
        path: AppConstants.routeTripRequest,
        builder: (context, state) {
          final tripId = state.extra as String? ?? '';
          return TripRequestScreen(tripId: tripId);
        },
      ),
      GoRoute(
        path: AppConstants.routeActiveTrip,
        builder: (context, state) {
          final tripId = state.extra as String? ?? '';
          return ActiveTripScreen(tripId: tripId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Бет табылмады: ${state.error}'),
      ),
    ),
  );
});
