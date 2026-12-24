---
title: add flavors
description: Set up build flavors.
---

```bash
getx_mvp add flavors <name,name,...> [--no-native] [--dry-run]
```

```bash
getx_mvp add flavors dev,staging,production
flutter run --flavor dev -t lib/main_dev.dart
```

## What it writes

| File | Purpose |
|---|---|
| `lib/flavors.dart` | `Flavor` enum with a title and API base URL per flavor. Edit the values here. |
| `lib/main_<flavor>.dart` | Entry point per flavor |
| `lib/core/config/app_config.dart` | `appName` and `apiBaseUrl` now read from the current flavor |
| `flavorizr.yaml` | Native configuration for flutter_flavorizr |

Then it adds `flutter_flavorizr` as a dev dependency and runs it to create
the Android product flavors and the iOS schemes and build configurations.

A flavor named `production`, `prod` or `live` keeps the plain app name and
application id. Every other flavor gets a suffix: `My App Dev`,
`com.acme.my_app.dev`.

## Options

- `--no-native` writes the Dart side only. Apply the native side later with
  `flutter pub add dev:flutter_flavorizr && dart run flutter_flavorizr`.

## Changing the list later

Run the command again with the new list. Titles and URLs you edited are kept
for flavors that remain, and entry points of removed flavors are deleted.
Native files of a removed flavor are not cleaned up; remove those by hand.
