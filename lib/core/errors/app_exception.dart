class AppException implements Exception {
  final String message;
  const AppException(this.message);
  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([String msg = 'Интернет байланысы жоқ']) : super(msg);
}

class AuthException extends AppException {
  const AuthException([String msg = 'Аутентификация қатесі']) : super(msg);
}

class LocationException extends AppException {
  const LocationException([String msg = 'Орынды анықтау мүмкін болмады']) : super(msg);
}

class TripException extends AppException {
  const TripException([String msg = 'Сапар қатесі']) : super(msg);
}

class PermissionException extends AppException {
  const PermissionException([String msg = 'Рұқсат берілмеді']) : super(msg);
}

// Firebase Auth қателерін қазақшаға аудару
String firebaseAuthErrorToKazakh(String code) {
  switch (code) {
    case 'invalid-phone-number':    return 'Телефон нөмірі дұрыс емес';
    case 'invalid-verification-code': return 'SMS коды дұрыс емес';
    case 'code-expired':            return 'SMS коды мерзімі өтті';
    case 'too-many-requests':       return 'Тым көп әрекет. Кейінірек қайталаңыз';
    case 'network-request-failed':  return 'Интернет байланысы жоқ';
    case 'user-disabled':           return 'Аккаунт бұғатталған';
    case 'quota-exceeded':          return 'SMS квотасы толды';
    default:                        return 'Белгісіз қате: $code';
  }
}
