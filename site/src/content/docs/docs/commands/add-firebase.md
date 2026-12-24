---
title: add messaging, crashlytics, analytics
description: Add a Firebase service to the app.
---

```bash
getx_mvp add messaging
getx_mvp add crashlytics
getx_mvp add analytics
```

Each command adds the dependency, writes one service class and starts it in
`AppInitializer`. Add only the ones you use.

| Command | Writes | Use it through |
|---|---|---|
| `add messaging` | `core/push_notification/push_notification_service.dart` | `Get.find<PushNotificationService>().token` |
| `add crashlytics` | `core/services/crashlytics_service.dart` | `CrashlyticsService.setUser(id)`, `CrashlyticsService.record(error, stack)` |
| `add analytics` | `core/services/analytics_service.dart` | `AnalyticsService.logEvent('checkout')` |

All three share `core/firebase/firebase_bootstrap.dart`.

## The app still runs without a Firebase project

Until Firebase is configured, `FirebaseBootstrap` logs that it is not set up
and the services do nothing. Nothing crashes, so you can add the code first
and connect the project when it exists.

## Connect a Firebase project

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

That adds the native config files and `lib/firebase_options.dart`. Then pass
the options in `firebase_bootstrap.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

For push notifications on iOS you also need the Push Notifications capability
and an APNs key in the Firebase console.
