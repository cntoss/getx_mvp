# getx_mvp

Get a Flutter MVP running in one command, then add what you need when you
need it.

```bash
dart pub global activate getx_mvp
getx_mvp create my_app
cd my_app && flutter run
```

**Documentation: [getx-mvp.santosh-adhikari.com.np](https://getx-mvp.santosh-adhikari.com.np)**

That gives you an app that launches and works with no backend, no Firebase
project and no accounts: login, signup and password reset, a home screen with
tabs, a sample list with pagination, create, edit and delete, settings with a
dark-mode switch, and passing tests. Log in with any email and a password of
six or more characters.

## What it does

| Command | Result |
|---|---|
| `getx_mvp create <name>` | New app. Runs your own `flutter create`, so the Android and iOS folders match your Flutter version, then lays the app over it. |
| `getx_mvp make feature orders` | A working feature: list, detail and form screens, controller, API and fake repositories, tests, routes registered. |
| `getx_mvp add flavors dev,production` | Build flavors: Dart entry points and config, native setup through flutter_flavorizr. |
| `getx_mvp add messaging` / `crashlytics` / `analytics` | One Firebase service: dependency, service class, start-up line. The app keeps running until you connect a Firebase project. |
| `getx_mvp add deploy fastlane` / `script` | Fastlane lanes per flavor, or a build script for manual uploads. |
| `getx_mvp add ai` | `AGENTS.md`, `CLAUDE.md`, `GEMINI.md` and task playbooks so AI coding assistants follow the project's conventions. Written by default on `create`. |

Every `add` is also an option on `create`:

```bash
getx_mvp create my_app --org com.acme --flavors dev,production \
  --crashlytics --deploy fastlane
```

`make` and `add` accept `--dry-run`. Nothing overwrites a file you changed
unless you pass `--force`, and running a command twice changes nothing.

## The generated app

```
lib/
  core/        config, network (Dio), storage, routes, theme, utils
  features/
    app/       start-up and dependency registration
    common/    shared models, session state, shared widgets
    auth/  home/  notes/  settings/  splash/
      data/model  data/source  data/repository
      presentation/controllers  presentation/screens  presentation/widgets
```

- **GetX** for state, routing and dependency injection, with bindings per
  route.
- **Repositories return `Either<AppError, T>`.** Each feature has an API
  repository and a fake one behind the same interface.
- **One file adapts your backend.** `core/network/api_envelope.dart` is the
  only place that knows how responses and errors are wrapped.
- **No lock-in.** The app does not depend on this package. It is plain
  Flutter code you own.

Switch from fake data to your API:

```bash
flutter run --dart-define=USE_FAKE_DATA=false \
  --dart-define=API_BASE_URL=https://api.example.com
```

## Requirements

Flutter on your PATH. Developed and tested against Flutter 3.50 (Dart 3.14).

GetX 4 is built on `package:flutter/material.dart`, which Flutter 3.47 and
later mark as deprecated in favour of `package:material_ui`. The two cannot
be mixed, so generated apps stay on `flutter/material.dart` and silence that
one deprecation in `analysis_options.yaml` until GetX moves.

## Contributing

The template is a real Flutter app in `template/`. Edit it, run
`flutter analyze` and `flutter test` there, then `dart run tool/bundle.dart`
to pack it into the CLI. `make feature` is derived from the `notes` feature
in the template, so improving that feature improves every generated one.

## Author

[Santosh Adhikari](https://santosh-adhikari.com.np) ([@cntoss](https://github.com/cntoss))

## License

MIT
