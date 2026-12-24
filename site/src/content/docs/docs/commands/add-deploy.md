---
title: add deploy
description: Add Fastlane lanes or a manual build script.
---

```bash
getx_mvp add deploy fastlane
getx_mvp add deploy script
```

Both follow the project's flavors. Add flavors first if you want them.

## fastlane

Writes `Gemfile`, `android/fastlane/` and `ios/fastlane/`.

| Lane | Android | iOS |
|---|---|---|
| `build_<flavor>` | release APK | signed IPA |
| `firebase_<flavor>` | APK to Firebase App Distribution | IPA to Firebase App Distribution |
| `release_<flavor>` | app bundle to the Play internal track | |
| `beta_<flavor>` | | build to TestFlight |

Without flavors the lanes are `build`, `firebase`, `release` and `beta`.

```bash
bundle install
cd android && bundle exec fastlane build_dev
```

You still provide the credentials: Android signing in `key.properties`, a
Play service-account key (`SUPPLY_JSON_KEY`), iOS signing, an App Store
Connect API key, and Firebase app ids (`FIREBASE_APP_ID_<FLAVOR>`). The
comments at the top of each `Fastfile` list them.

## script

Writes `scripts/build_app.sh`, for teams that upload by hand.

```bash
bash scripts/build_app.sh apk dev
bash scripts/build_app.sh appbundle production
```

It runs analyze and tests, builds, and copies the artifact to `dist/` with
the flavor, version and time in its name.
