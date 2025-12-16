# program_flutter

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Local Setup for System_E integration (Admin + Residents)

This project integrates two Laravel servers (Admin and Residents) and a Flutter front-end. By default:
- System_E Admin (Laravel) runs at http://127.0.0.1:8000
- System_E Residents (Laravel) runs at http://127.0.0.1:8001

The Flutter app uses:
- Admin API: `lib/services/api.service.dart` (baseUrl = http://127.0.0.1:8000/api)
- Residents API: `lib/services/resident_config.dart` (baseUrl = http://127.0.0.1:8001)

Start both Laravel applications and then run the Flutter application: 

1. Start the Admin Laravel app (if not already running):

```powershell
cd c:\Users\JANELLE_PRIME\ITAPPDEV2_LABS\System - E
php artisan serve --port=8000
```

2. Start the Residents Laravel app (if not already running):

```powershell
cd c:\Users\JANELLE_PRIME\ITAPPDEV2_LABS\System - E
php artisan serve --port=8001
```

3. Run the Flutter app:

```powershell
cd c:\Users\JANELLE_PRIME\ITAPPDEV3_LABS\program_flutter
flutter run
```

4. Open the Flutter app and choose the `Resident` role to access the Resident dashboard, which now connects to the Residents API and displays prescriptive recommendations, forecast charts, and evacuation area stats.

Dev tip: If you're running the Flutter app on an Android emulator, make sure the Resident API is reachable from the emulator. The app automatically detects the platform and uses `10.0.2.2:8001` on Android emulators; on iOS simulators and desktop builds it still uses `127.0.0.1:8001`. Update `lib/services/resident_config.dart` if you need to override the base URL.

