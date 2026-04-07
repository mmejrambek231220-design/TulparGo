class AppConstants {
  // API URLs (тегін, кілт керек емес)
  static const String osrmBaseUrl = 'http://router.project-osrm.org/route/v1/driving';
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // Карта
  static const double defaultZoom = 14.0;
  static const double searchRadiusKm = 5.0;

  // Тарифтер (Firebase Remote Config жүктелгенге дейін)
  static const double baseFare = 300.0;       // ₸
  static const double pricePerKm = 120.0;     // ₸/км
  static const double pricePerMin = 15.0;     // ₸/мин
  static const double minFare = 500.0;        // ₸ ең төменгі
  static const double commissionRate = 0.20;  // 20%

  // Уақыт (секунд)
  static const int tripRequestTimeout = 30;   // Жүргізуші таңдауы
  static const int locationUpdateInterval = 5; // Орын жаңарту

  // Жол
  static const String routeSplash = '/';
  static const String routeOnboarding = '/onboarding';
  static const String routeLogin = '/login';
  static const String routeOtp = '/otp';
  static const String routeRegister = '/register';
  static const String routeHome = '/home';
  static const String routeBooking = '/booking';
  static const String routeTracking = '/tracking';
  static const String routeRating = '/rating';
  static const String routeHistory = '/history';
  static const String routeWallet = '/wallet';
  static const String routeProfile = '/profile';
  static const String routeNotifications = '/notifications';
  static const String routeDriverHome = '/driver/home';
  static const String routeDriverRegister = '/driver/register';
  static const String routeTripRequest = '/driver/trip-request';
  static const String routeActiveTrip = '/driver/active-trip';
}
