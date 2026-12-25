---
name: getx-mvp
description: Scaffold a runnable Flutter GetX app (auth, tabs, a CRUD list, settings, tests, fake data) with the open-source getx_mvp CLI, then add features, flavors, Firebase services and deploy files the same way. Use when asked to start a Flutter app, build a Flutter MVP or prototype, or add a screen, module, list, form or CRUD feature to a GetX project.
summary: Start a working Flutter GetX app in one command and extend it feature by feature, with a fixed architecture the agent follows.
version: 1.0.0
tags:
  - flutter
  - dart
  - getx
  - mobile
  - scaffolding
keywords:
  - flutter boilerplate
  - getx starter
  - flutter mvp
  - flutter crud generator
  - flutter flavors
  - fastlane
use_cases:
  - Start a new Flutter app that runs immediately with no backend
  - Add a list, detail and form feature to a GetX app
  - Move a feature from fake data to a real REST API
  - Add build flavors, Firebase services or Fastlane lanes
---

# getx_mvp: Flutter GetX apps from a generator

[getx_mvp](https://pub.dev/packages/getx_mvp) is a free, MIT-licensed Dart CLI.
It writes a complete Flutter app and, later, complete features into it. Your
job is to run the generator for the structure and spend your effort on what is
specific to the user's app. Do not hand-write files the generator produces.

Full documentation: https://getx-mvp.santosh-adhikari.com.np/docs/

## Before you start

1. Check Flutter is installed: `flutter --version`. If it is missing, stop and
   tell the user; do not try to install Flutter yourself.
2. Check the CLI: `getx_mvp --help`. If the command is not found, install it:

   ```bash
   dart pub global activate getx_mvp
   ```

   If it is still not found, the pub cache is not on PATH
   (`$HOME/.pub-cache/bin` on macOS and Linux, `%LOCALAPPDATA%\Pub\Cache\bin`
   on Windows). Run it as `dart pub global run getx_mvp` instead.
3. If the project already has an `AGENTS.md`, read it first. It was written by
   the generator for that project and overrides anything general here.

## Which command

| The user wants | Run |
|---|---|
| A new app | `getx_mvp create <name>` |
| A new screen, module, list, form or CRUD | `getx_mvp make feature <plural_name>` |
| Dev, staging and production builds | `getx_mvp add flavors dev,staging,production` |
| Push notifications | `getx_mvp add messaging` |
| Crash reporting | `getx_mvp add crashlytics` |
| Analytics | `getx_mvp add analytics` |
| Store or tester builds | `getx_mvp add deploy fastlane` or `getx_mvp add deploy script` |
| Refreshed assistant guides | `getx_mvp add ai --force` |

`make` and `add` run anywhere inside a project and accept `--dry-run`. Use
`--dry-run` first when the project has uncommitted work. Nothing overwrites a
file the user changed unless `--force` is passed, so do not pass `--force`
without asking, except for `add ai`.

## Create an app

```bash
getx_mvp create acme_shop --org com.acme --app-name "Acme Shop"
cd acme_shop && flutter run
```

- The name must be lower_snake_case. The target folder must not exist or must
  be empty.
- Ask for the organisation id (`--org`) if the user has not given one and the
  app is meant for a store; `com.example` cannot be published.
- Every `add` is also a `create` option: `--flavors dev,production`,
  `--messaging`, `--crashlytics`, `--analytics`, `--deploy fastlane|script`.
  Other options: `--platforms android,ios`, `-o <folder>`, `--no-ai`,
  `--no-pub-get`.
- The result runs on in-memory fake data. Log in with any email and a password
  of six or more characters. Tell the user this.

It contains login, signup and password reset, a home screen with tabs, a
sample `notes` feature (paginated list, detail, create, edit, delete),
settings with a dark-mode switch, and passing tests.

## Add a feature

Example request: "Add an invoices feature with a number, customer name, amount
and due date."

1. Choose a plural snake_case name (`invoices`). The model is its singular
   (`InvoiceModel`). If the singular is irregular, name it:
   `getx_mvp make feature inventory --model stock_item`.
2. Run `getx_mvp make feature invoices`. It writes the model, remote source,
   contract, API and fake repositories, controllers, bindings, list, detail and
   form screens, a tile widget and two tests, and registers
   `AppEndpoints.invoices` and the routes `AppRoutes.invoices`,
   `AppRoutes.invoiceDetail` and `AppRoutes.invoiceForm`.
3. In `lib/features/invoices/data/model/invoice_model.dart`, replace the
   placeholder `title` and `description` with the real fields and update
   `fromJson`, `toJson` and `copyWith`.
4. Carry those fields through the fake repository's seed data, the tile, the
   detail screen and the form.
5. To open it: `Get.toNamed(AppRoutes.invoices)`. To make it a home tab, add
   its screen to the `IndexedStack` and a `NavigationDestination` in
   `home_screen.dart`, and call its bindings from `home_bindings.dart`.
6. Update the generated tests in `test/features/invoices/`.
7. Run `dart format lib test`, `flutter analyze` and `flutter test`. All three
   must be clean before you report the work as done.

The command stops before writing if the feature folder, route or endpoint
already exists. In that case edit the existing feature instead.

## Connect a real API

1. Run with the backend:

   ```bash
   flutter run --dart-define=USE_FAKE_DATA=false \
     --dart-define=API_BASE_URL=https://api.example.com
   ```

   With flavors, set each flavor's `apiBaseUrl` in `lib/flavors.dart` instead.
2. Compare one real response with `lib/core/network/api_envelope.dart`. It is
   the only file that knows how the backend wraps data and errors. By default
   it reads `{"data": ..., "message": ...}`. Change it once there; never
   special-case the wrapping inside a feature.
3. Per feature, match `fromJson` and `toJson` to the real field names and
   check paths, query parameters and bodies in the remote source. Lists send
   `page` and `limit`.
4. Leave repositories and controllers alone unless the contract changes.
5. Keep the fake repositories working. The tests run on them.

Auth: `AuthInterceptor` sends `Authorization: Bearer <token>` and signs the
user out on 401 or 403. Login and signup expect `user`, `access_token` and
`refresh_token`; adapt `AuthSessionModel.fromJson` if the backend differs.
Token refresh is not implemented. Say so if the backend uses short-lived
tokens.

## Architecture rules

Code you write in a generated app must follow these.

1. Screen, then controller, then repository, then remote source, then
   `DioApiClient`. Never skip a layer.
2. Repositories return `Either<AppError, T>` and never throw. Remote sources
   return a parsed model or throw.
3. Controllers extend `GetxController`, receive their repository through the
   constructor and track each call with a `Rx<TheStates>`.
4. No `setState`, no business logic in widgets, no `BuildContext` in
   controllers. Wrap the smallest widget that changes in `Obx`.
5. Every route is a `GetPage` with a `Bindings` class in
   `lib/core/routes/app_routes.dart`. Navigate with `Get.toNamed`, not
   `Navigator.push`.
6. A feature never imports another feature's controller. Shared state goes in
   `GlobalController`, shared widgets in `features/common/`.
7. `core/` never imports from `features/`.
8. Tokens go through `Preferences` (secure storage), other values through
   `AppSharedPref`, with keys in `StorageKeys`.
9. Show errors as `AppError.message` through `DialogHelper` or a screen's
   error state, never a raw exception.
10. Package imports only, one class per file, snake_case file names.
11. Lines starting with `// getx_mvp:` are insertion points for the generator.
    Leave them in place.

Each feature has this shape:

```
lib/features/<feature>/
  data/model/        <name>_model.dart
  data/source/       <name>_remote_source.dart
  data/repository/   <name>_repository.dart, api_..., fake_...
  presentation/controllers/   <name>_controller.dart, <name>_bindings.dart
  presentation/screens/
  presentation/widgets/
```

## Flavors, Firebase and deployment

- **Flavors.** `getx_mvp add flavors dev,staging,production`, then
  `flutter run --flavor dev -t lib/main_dev.dart`. Edit titles and API URLs in
  `lib/flavors.dart`. A flavor named `production`, `prod` or `live` keeps the
  plain app name and id; others get a suffix. If the native step fails, the
  Dart side is already in place: fix what the output reports and run
  `dart run flutter_flavorizr`.
- **Firebase.** Each `add` writes one service class and starts it in
  `AppInitializer`. The app keeps running without a Firebase project. Connecting
  one (`flutterfire configure`) needs the user's Firebase account, so hand that
  step to the user.
- **Deployment.** Add flavors first if they are wanted. `fastlane` writes lanes
  per flavor (`build_<flavor>`, `firebase_<flavor>`, `release_<flavor>`,
  `beta_<flavor>`). `script` writes `scripts/build_app.sh`.

After any of these, run `getx_mvp add ai --force` so the project's `AGENTS.md`
matches. If the user has edited `AGENTS.md`, ask before replacing it.

## Limits

- Never invent signing keys, service-account files or API keys. Ask the user
  for missing credentials and never commit them.
- Never upload a build to a store or to testers unless the user asks for that
  upload.
- On a project that getx_mvp did not create, `make feature` still writes the
  feature files and prints what to register by hand. Do that registration, and
  adapt the imports to the project.
- The generated app does not depend on the CLI. It is plain Flutter code the
  user owns.

Report a problem with the generator at
https://github.com/cntoss/getx_mvp/issues.
