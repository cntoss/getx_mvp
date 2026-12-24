---
title: The generated app
description: Structure and conventions of an app created by getx_mvp.
---

## Structure

```
lib/
  main.dart
  core/                     infrastructure, never imports from features/
    config/app_config.dart  app name, API URL, fake-data switch
    constants/              endpoints, storage keys
    enum/the_states.dart    initial, loading, success, error, loadingMore
    network/                DioApiClient, ApiEnvelope, AuthInterceptor, AppError
    preferences/            AppSharedPref, Preferences (secure)
    routes/app_routes.dart  every route and its bindings
    services/               connectivity
    theme/                  colors, theme, ThemeController
    utils/                  validators, DialogHelper, Logger
  features/
    app/                    AppInitializer, MyApp
    common/                 UserModel, GlobalController, shared widgets
    auth/ home/ notes/ settings/ splash/
```

Each feature has the same shape:

```
notes/
  data/
    model/note_model.dart
    source/notes_remote_source.dart        HTTP calls; returns models or throws
    repository/notes_repository.dart       the contract
    repository/api_notes_repository.dart   wraps the source in Either
    repository/fake_notes_repository.dart  in-memory
  presentation/
    controllers/   notes_controller.dart, notes_bindings.dart, ...
    screens/       notes_screen.dart, note_detail_screen.dart, note_form_screen.dart
    widgets/       note_tile_widget.dart
```

## How data flows

Screen, then controller, then repository, then remote source, then
`DioApiClient`. No layer is skipped.

- A **remote source** makes the HTTP call and returns a parsed model, or
  throws.
- A **repository** calls the source and returns `Either<AppError, T>`. It
  never throws.
- A **controller** receives its repository through the constructor, folds the
  result and tracks progress in a `Rx<TheStates>`.
- A **screen** observes the controller with `Obx` and holds no logic.

## Fake and real data

`AppConfig.useFakeData` is `true` by default. Each feature's bindings pick
the fake or the API repository from it:

```bash
flutter run --dart-define=USE_FAKE_DATA=false \
  --dart-define=API_BASE_URL=https://api.example.com
```

## Generator markers

A few lines look like `// getx_mvp:route-pages`. They mark where
`make feature` and `add` insert code. Leave them in place. If you remove one,
the command still writes its files and tells you what to register by hand.

## getx_mvp.yaml

Records the app name, flavors, Firebase services and deployment kind, so
later commands and the AI guides stay consistent. Commit it.

## A note on Material

GetX 4 is built on `package:flutter/material.dart`. Flutter 3.47 and later
mark that library deprecated in favour of `package:material_ui`, and the two
cannot be mixed. Generated apps stay on `flutter/material.dart` and switch off
that one deprecation notice in `analysis_options.yaml`. Remove the line when
GetX moves.
