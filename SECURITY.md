# TulparGo — Қауіпсіздік нұсқаулығы (SECURITY.md)

## 1. API кілттері мен жасырын деректер

**ЕРЕЖЕ: Ешбір API кілті кодта (hardcode) жазылмайды!**

Жасырын файлдар — міндетті түрде `.gitignore`-ға қосу:
```
google-services.json
GoogleService-Info.plist
.env
local.properties
*.keystore
key.properties
```

flutter_ui_taksi жобасындағы қате → осы жобада жоқ:
```dart
// ❌ БҰЛАЙ ЖАСАМАҢЫЗ (flutter_ui_taksi-де болды):
const String apiKey = 'YOUR_MAPS_API_KEY';

// ✅ TulparGo-да API кілт керек емес — OpenStreetMap тегін!
const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
```

## 2. Firebase Security Rules

### 2.1 Firestore Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isAuth() { return request.auth != null; }
    function isOwner(uid) { return request.auth.uid == uid; }

    match /users/{uid} {
      allow read: if isAuth();
      allow create, update: if isOwner(uid);
      allow delete: if false;
    }

    match /drivers/{uid} {
      allow read: if isAuth();
      allow create, update: if isOwner(uid);
      allow delete: if false;
    }

    match /trips/{tripId} {
      allow read: if isAuth() &&
        (resource.data.passengerId == request.auth.uid ||
         resource.data.driverId == request.auth.uid);
      allow create: if isAuth();
      allow update: if isAuth() &&
        (resource.data.passengerId == request.auth.uid ||
         resource.data.driverId == request.auth.uid);
      allow delete: if false;
    }

    match /savedPlaces/{uid}/places/{id} {
      allow read, write: if isOwner(uid);
    }

    match /notifications/{uid}/items/{id} {
      allow read, write: if isOwner(uid);
    }

    match /promos/{id} {
      allow read: if isAuth();
      allow write: if false; // Тек Firebase Console арқылы
    }

    match /appConfig/{id} {
      allow read: if isAuth();
      allow write: if false;
    }
  }
}
```

### 2.2 Realtime Database Rules

```json
{
  "rules": {
    "driverLocations": {
      "$uid": {
        ".read": "auth != null",
        ".write": "auth != null && auth.uid == $uid"
      }
    },
    "activeTripStatus": {
      "$tripId": {
        ".read": "auth != null",
        ".write": "auth != null"
      }
    }
  }
}
```

### 2.3 Storage Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /avatars/{uid}/{file} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid
        && request.resource.size < 5 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
    match /vehicles/{uid}/{file} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid
        && request.resource.size < 10 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
    match /documents/{uid}/{file} {
      allow read: if request.auth.uid == uid;
      allow write: if request.auth.uid == uid
        && request.resource.size < 10 * 1024 * 1024;
    }
  }
}
```

## 3. Клиент қауіпсіздігі

### 3.1 flutter_secure_storage
Токендер мен жасырын деректерді қауіпсіз сақтау:
```dart
final storage = FlutterSecureStorage();
await storage.write(key: 'token', value: token);
// SharedPreferences-та САҚТАМАҢЫЗ!
```

### 3.2 Release Build Obfuscation
APK шығарғанда кері инженериядан қорғау:
```bash
flutter build apk --obfuscate --split-debug-info=./debug-info --release
```

### 3.3 Деректерді тексеру
- Клиент жағы: `lib/core/utils/validators.dart`
- Сервер жағы: Firebase Security Rules (екінші қабат)

## 4. Пайдаланушы деректерін қорғау

- Телефон нөмірі Firebase-те шифрланған сақталады
- Орын деректері тек белсенді сапарда сақталады
- Аяқталған сапар орны 90 күн кейін жойылады
- `print()` арқылы жеке деректерді шығармаңыз
- Firebase Crashlytics арқылы қателерді бақылаңыз

## 5. Желі қауіпсіздігі

- Барлық сұраныстар HTTPS арқылы
- Nominatim/OSRM: 1 сұраныс/секунд rate limiting-ті сақтау
- User-Agent тақырыбын орнату: `'User-Agent': 'TulparGo/1.0'`

## 6. Кодтағы ережелер

```dart
// ❌ ЖАСАМАҢЫЗ
print('Пайдаланушы токені: $token');
final apiKey = 'abc123secret';

// ✅ ЖАСАҢЫЗ
try {
  final result = await repository.doSomething();
} catch (e, st) {
  FirebaseCrashlytics.instance.recordError(e, st);
  throw AppException('Қате болды');
}
```
