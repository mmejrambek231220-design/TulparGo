# TulparGo — Жоба күнделігі

**Қосымша атауы:** TulparGo  
**Платформа:** Flutter (Dart)  
**Backend:** Firebase  
**Карта:** OpenStreetMap (тегін, API кілт керек емес)  
**State Management:** Riverpod  
**Негіз:** flutter_ui_taksi (GitHub) → толықтай қайта жазылды  
**Тіл:** Қазақша  

---

## ЖАЛПЫ ПРОГРЕСС

| Кезең | Не жасалды | Күйі |
|-------|-----------|------|
| 1 | Жоба құрылымы, папкалар | ✅ Дайын |
| 2 | Assets (суреттер, иконкалар) | ✅ Дайын |
| 3 | Config (theme, palette, router, constants) | ✅ Дайын |
| 4 | Models (User, Trip, Driver) | ✅ Дайын |
| 5 | Core (errors, validators, currency, API client) | ✅ Дайын |
| 6 | Repositories (auth, trip) | ✅ Дайын |
| 7 | Providers / Riverpod | ✅ Дайын |
| 8 | Барлық экрандар | ✅ Дайын |
| 9 | Android конфигурация | ✅ Дайын |
| 10 | iOS конфигурация | ✅ Дайын |
| 11 | SECURITY.md | ✅ Дайын |
| 12 | Firebase жобасын жасау | ⏳ Сіз жасайсыз |
| 13 | google-services.json орнату | ⏳ Сіз жасайсыз |
| 14 | local.properties жасау | ⏳ Сіз жасайсыз |
| 15 | flutter pub get + flutter run | ⏳ Сіз жасайсыз |
| 16 | Firebase Security Rules орнату | ⏳ Сіз жасайсыз |
| 17 | Push хабарламалар (FCM) | ❌ Жасалмады |
| 18 | Жүргізуші іздеу алгоритмі (Cloud Functions) | ❌ Жасалмады |
| 19 | Төлем жүйесі (Kaspi / Halyk) | ❌ Жасалмады |

---

## ФАЙЛДАР — НЕ ЖАСАЛДЫ

### `lib/` — негізгі код

| Файл | Не істейді | Күйі |
|------|-----------|------|
| `main.dart` | Бастапқы нүкте, Firebase init, Crashlytics | ✅ |
| `app.dart` | MaterialApp.router, тақырып, локализация | ✅ |

#### `lib/config/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `palette.dart` | Барлық түс константалары (HEX) | ✅ |
| `app_theme.dart` | Ашық / Қараңғы тақырып (Poppins, Quicksand) | ✅ |
| `app_constants.dart` | OSRM URL, тарифтер, маршрут жолдары | ✅ |
| `app_router.dart` | GoRouter навигация + auth guard | ✅ |

#### `lib/core/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `errors/app_exception.dart` | Барлық қате класстары, Firebase қателерін қазақшалау | ✅ |
| `utils/currency.dart` | Теңгеге форматтау: `1500 → 1 500 ₸` | ✅ |
| `utils/validators.dart` | Телефон (+7), аты-жөні, авто нөмірі тексеру | ✅ |
| `utils/price_calculator.dart` | Сапар бағасын есептеу (км + мин + surge) | ✅ |
| `utils/date_formatter.dart` | Қазақша сәлем, күн/уақыт форматтары | ✅ |
| `network/api_client.dart` | OSRM маршрут + Nominatim геокодинг (тегін) | ✅ |

#### `lib/models/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `user_model.dart` | UserModel ↔ Firestore, copyWith(), firstName | ✅ |
| `trip_model.dart` | TripModel, TripStatus enum (қазақша label), TripLocation | ✅ |
| `driver_model.dart` | DriverModel, VehicleModel, DocumentsModel | ✅ |

#### `lib/repositories/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `auth_repository.dart` | SMS OTP, Google Sign-In, signOut, userExists | ✅ |
| `trip_repository.dart` | createTrip, watchTrip (Stream), acceptTrip, updateStatus, cancelTrip, rate | ✅ |
| `user_repository.dart` | updateUser, updateBalance, updateFcmToken | ✅ (providers ішінде) |

#### `lib/providers/` — Riverpod
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `auth_provider.dart` | authStateProvider (Stream), AuthController | ✅ |
| `user_provider.dart` | currentUserProvider (Stream), _UserController | ✅ |
| `trip_provider.dart` | activeTripStreamProvider, tripHistoryProvider, TripController | ✅ |
| `theme_provider.dart` | isDark toggle, SharedPreferences-та сақтау | ✅ |

#### `lib/screens/` — Экрандар
| Экран | Не істейді | Күйі |
|-------|-----------|------|
| `splash/splash_screen.dart` | Логотип анимация, auth бағыттау | ✅ |
| `onboarding/onboarding_screen.dart` | 3 слайд, "Өткізіп жіберу", прогресс нүктелері | ✅ |
| `auth/login_screen.dart` | Телефон + Google кіру | ✅ |
| `auth/otp_screen.dart` | 6 ұяшықты OTP, 60 сек таймер, қайта жіберу | ✅ |
| `auth/register_screen.dart` | Аты-жөні, жыныс формасы | ✅ |
| `home/home_screen.dart` | Баланс, 2×2 қызметтер, промо, OSM карта | ✅ |
| `booking/booking_screen.dart` | OSM карта, OSRM маршрут, авто таңдау, баға | ✅ |
| `tracking/tracking_screen.dart` | Нақты уақыт бақылау (Firestore Stream) | ✅ |
| `rating/rating_screen.dart` | 5 жұлдыз, жылдам белгілер (қазақша), пікір | ✅ |
| `history/history_screen.dart` | Аяқталған сапарлар тізімі | ✅ |
| `wallet/wallet_screen.dart` | Баланс, жылдам толықтыру батырмалары | ✅ |
| `profile/profile_screen.dart` | Профиль, тақырып ауыстыру, шығу | ✅ |
| `notifications/notifications_screen.dart` | Хабарламалар (UI дайын) | ✅ |
| `driver/driver_home_screen.dart` | Онлайн/Офлайн ауыстырғыш, GPS жіберу | ✅ |
| `driver/trip_request_screen.dart` | 30 сек таймер, қабылдау/өткізу | ✅ |
| `driver/active_trip_screen.dart` | Белсенді сапар, статус батырмалары | ✅ |
| `driver/driver_registration/driver_reg_screen.dart` | Жүргізуші тіркелу формасы | ✅ |

#### `lib/widgets/` — Қайта қолданылатын виджеттер
| Виджет | Не істейді | Күйі |
|--------|-----------|------|
| `app_button.dart` | Негізгі батырма (loading, outlined, disabled) | ✅ |
| `app_button_icon.dart` | Иконка батырма + хабарлама нүктесі | ✅ |
| `app_loading.dart` | Жүктелу индикаторы + хабарлама | ✅ |
| `app_snackbar.dart` | Қате / сәтті / ақпарат хабарламасы | ✅ |

### `android/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `app/build.gradle` | Firebase plugin, minSdk 23, namespace com.tulpar.go | ✅ |
| `settings.gradle` | google-services plugin 4.4.0 | ✅ |
| `app/src/main/AndroidManifest.xml` | Барлық рұқсаттар, FCM сервис | ✅ |
| `app/src/main/kotlin/.../MainActivity.kt` | Flutter Activity | ✅ |
| `gradle/wrapper/gradle-wrapper.properties` | Gradle 8.0 | ✅ |
| `google-services.json` | **Сіз Firebase-тен жүктейсіз** | ⏳ |
| `local.properties` | **Сіз жасайсыз** | ⏳ |

### `ios/`
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `Runner/Info.plist` | Орын, камера рұқсаттары — қазақша мәтін | ✅ |
| `Podfile` | iOS 14.0+, Flutter pods | ✅ |
| `GoogleService-Info.plist` | **Сіз Firebase-тен жүктейсіз** | ⏳ |

### Түбір файлдар
| Файл | Не істейді | Күйі |
|------|-----------|------|
| `pubspec.yaml` | Барлық зависимостілер | ✅ |
| `SECURITY.md` | Firebase Rules, қауіпсіздік ережелері | ✅ |
| `.gitignore` | google-services.json, .env қорғалған | ✅ |
| `ОРНАТУ_НҰСҚАУЛЫҒЫ.md` | Қадамба-қадам орнату | ✅ |

### `assets/`
| Папка | Мазмұны | Күйі |
|-------|---------|------|
| `assets/images/` | car, car-white, car-black, motorcycle, pizza, fruits, person, phone, car-icon | ✅ |
| `assets/icons/` | home, work, search, notifications, person, phone, message, bg-money SVG | ✅ |
| `assets/markers/` | marker-orange, green, white, pin-orange, pin-white PNG | ✅ |
| `assets/map_style.json` | Қараңғы карта стилі | ✅ |

---

## ҚАЗІР ЖАСАЙТЫН 3 ҚАДАМ

### ҚАДАМ 1 — Firebase (10 минут)
```
1. console.firebase.google.com → Add project → "TulparGo"
2. Android қосу:
   Package name: com.tulpar.go
   → google-services.json жүктеп → android/app/ папкасына қою
3. Authentication → Sign-in method:
   → Phone → Enable
   → Google → Enable
4. Firestore Database → Create → Production mode
5. Realtime Database → Create
6. Storage → Get started
```

### ҚАДАМ 2 — local.properties (2 минут)
`android/local.properties` файлын жасаңыз (Android Studio жасаса да болады):
```
sdk.dir=C\:\\Users\\User\\AppData\\Local\\Android\\sdk
flutter.sdk=C\:\\[flutter орнаған жол]
```

### ҚАДАМ 3 — Іске қосу
```bash
flutter pub get
flutter run
```

---

## FIREBASE SECURITY RULES
SECURITY.md файлынан rules-ді көшіріп Firebase Console-да орнатыңыз:
- Firestore → Rules
- Realtime Database → Rules  
- Storage → Rules

---

## КЕЙІН ҚОСЫЛАТЫНДАР

| Функция | Не керек | Қиындық |
|---------|---------|---------|
| Push хабарламалар (FCM) | Firebase Console-да конфигурация | Орташа |
| Жүргізуші іздеу алгоритмі | Firebase Cloud Functions | Күрделі |
| Нақты уақыт жүргізуші орны (жолаушы экранда) | Realtime DB listener | Орташа |
| Карта арқылы төлем | Kaspi/Halyk API (ақылы) | Күрделі |
| Admin панель | Flutter Web немесе бөлек веб-сайт | Күрделі |
| Промокод жүйесі | Firestore promos коллекциясы | Жеңіл |
| Жолаушы іздеу (автотолықтыру) | Nominatim API (дайын) | Жеңіл |

---

## FLUTTER_UI_TAKSI-ДЕН АЛЫНҒАН НӘРСЕЛЕР

| Ресурс | Мақсат |
|--------|--------|
| `assets/images/*.png` | Такси, мото, тамақ, жеткізу суреттері |
| `assets/icons/*.svg` | Навигация, іздеу, хабарлама иконкалары |
| `assets/markers/*.png` | Карта маркерлері |
| `assets/map_style.json` | Қараңғы карта стилі |
| `config/palette.dart` | Түс схемасы (негізінде) |
| `config/app_theme.dart` | Тақырып (негізінде) |

---

## FLUTTER_UI_TAKSI ҚАТЕЛЕРІ → ОСЫНДА ШЕШІЛДІ

| flutter_ui_taksi қатесі | TulparGo шешімі |
|------------------------|----------------|
| `"YOUR_MAPS_API_KEY"` кодта | OpenStreetMap — API кілт жоқ |
| `google-services.json` .gitignore-да емес | `.gitignore`-ға қосылды |
| `local.properties` жоқ | Нұсқаулықта жазылды |
| `BitmapDescriptor` deprecated | `flutter_map` маркерлері |
| Тек `setState()` | Riverpod провайдерлері |
| `"Good Evening Peyman"` hardcode | Firebase-тен динамикалық аты |
| `"Peter Hetfield"` hardcode жүргізуші | Firestore-дан нақты деректер |
| Индонезия координаттары | GPS + Астана (51.1801, 71.4460) |
| Қате өңдеу жоқ | `AppException`, `AppSnackbar` |
| Тіл — ағылшын | Толықтай қазақша |
