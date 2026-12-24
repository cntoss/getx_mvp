import '../project.dart';

/// Writes the guides AI coding assistants read: one canonical `AGENTS.md`,
/// thin pointers for Claude Code and Gemini CLI, and task playbooks.
void generateAiFiles({required Project project, required FileWriter writer}) {
  final config = project.config;
  final flavors = config.flavors;
  final services = config.services;

  final run = flavors.isEmpty
      ? 'flutter run'
      : flavors
          .map((f) => 'flutter run --flavor $f -t lib/main_$f.dart')
          .join('\n');
  final flavorLine = flavors.isEmpty
      ? 'No flavors. Add them with `getx_mvp add flavors staging,production`.'
      : 'Flavors: ${flavors.join(', ')}. Per-flavor values live in '
          '`lib/flavors.dart`; each flavor has an entry point '
          '`lib/main_<flavor>.dart`.';
  final serviceLine = services.isEmpty
      ? 'No Firebase services yet. Add with `getx_mvp add messaging`, '
          '`add crashlytics` or `add analytics`.'
      : 'Firebase services enabled: ${services.join(', ')}. They are started '
          'in `lib/features/app/app_initializer.dart`.';
  final deployLine = switch (config.deploy) {
    'fastlane' => 'Releases use Fastlane: see `android/fastlane/Fastfile` and '
        '`ios/fastlane/Fastfile`.',
    'script' => 'Releases use `scripts/build_app.sh`.',
    _ => 'No deployment files yet. Add with `getx_mvp add deploy fastlane` or '
        '`getx_mvp add deploy script`.',
  };

  writer.write('AGENTS.md', '''
# ${config.appName}

Flutter app using GetX, generated with [getx_mvp](https://pub.dev/packages/getx_mvp).
This file is the single source of project conventions for AI coding
assistants. `CLAUDE.md` and `GEMINI.md` point here.

## Commands

```bash
$run
flutter analyze          # must report no issues
flutter test             # must pass
dart format lib test
```

The app runs on in-memory fake data by default. Use the real API with
`--dart-define=USE_FAKE_DATA=false --dart-define=API_BASE_URL=https://...`.

$flavorLine

$serviceLine

$deployLine

## Use the generator first

Do not hand-write the files of a new feature. Run the generator, then fill
in the logic:

```bash
getx_mvp make feature orders              # list, detail and form for OrderModel
getx_mvp make feature inventory --model stock_item
```

It creates the feature under `lib/features/<name>/` with tests, and registers
its routes in `lib/core/routes/app_routes.dart` and its endpoint in
`lib/core/constants/app_endpoints.dart`.

## Structure

```
lib/
  core/        infrastructure only, never imports from features/
    config/ constants/ enum/ network/ preferences/ routes/ services/ theme/ utils/
  features/
    app/       AppInitializer (global DI) and MyApp
    common/    shared models, GlobalController, shared widgets
    <feature>/
      data/model/         <name>_model.dart
      data/source/        <name>_remote_source.dart   HTTP calls, returns models or throws
      data/repository/    <name>_repository.dart      abstract contract
                          api_<name>_repository.dart  wraps the source in Either
                          fake_<name>_repository.dart in-memory, no backend
      presentation/controllers/   <name>_controller.dart, <name>_bindings.dart
      presentation/screens/       <name>_screen.dart
      presentation/widgets/       <name>_widget.dart
```

## Rules

1. Screens call controllers. Controllers call repositories. Repositories call
   remote sources. Remote sources call `DioApiClient`. Never skip a layer.
2. Repositories return `Either<AppError, T>` and never throw. Remote sources
   return a parsed model or throw.
3. Controllers extend `GetxController`, receive their repository through the
   constructor, and track each API call with a `Rx<TheStates>`.
4. No `setState`, no business logic in widgets, no `BuildContext` in
   controllers. Use `Obx` around the smallest widget that changes.
5. Every route is a `GetPage` with a `Bindings` class in `app_routes.dart`.
   Navigate with `Get.toNamed(AppRoutes.x)`, never `Navigator.push`.
6. A feature never imports another feature's controller. Shared state goes in
   `GlobalController`; shared widgets in `features/common/`.
7. Tokens go through `Preferences` (secure storage). Other values go through
   `AppSharedPref`. Keys are constants in `StorageKeys`.
8. How the backend wraps responses and errors is defined only in
   `lib/core/network/api_envelope.dart`.
9. Errors reach the user through `DialogHelper` or the error state of a
   screen, always as `AppError.message`, never a raw exception.
10. Package imports only (`package:${project.packageName}/...`), one class per
    file, snake_case file names with the suffixes shown above.
11. Lines starting with `// getx_mvp:` are insertion points for the
    generator. Leave them in place.

## Playbooks

Step-by-step guides for common tasks are in `docs/ai/`:

- `docs/ai/add-feature.md`
- `docs/ai/connect-api.md`
- `docs/ai/release.md`
''');

  writer.write('CLAUDE.md', '''
@AGENTS.md
''');

  writer.write('GEMINI.md', '''
# ${config.appName}

Project conventions, commands and rules are in [AGENTS.md](AGENTS.md). Read it
before making changes and follow it. Task playbooks are in `docs/ai/`.
''');

  writer.write('docs/ai/add-feature.md', '''
# Add a feature

1. Pick a plural snake_case name for the feature (`orders`) and, if the
   singular is irregular, a model name (`--model stock_item`).
2. Run `getx_mvp make feature <name>`. Do not create the files by hand.
3. Edit `data/model/<model>_model.dart`: replace `title` and `description`
   with the real fields, and update `fromJson`, `toJson` and `copyWith`.
4. Update the fake repository's seed data, the list tile, the detail screen
   and the form to use those fields.
5. If the feature should be a home tab, add its screen to the `IndexedStack`
   and a `NavigationDestination` in `home_screen.dart`, and call its bindings
   from `home_bindings.dart`. Otherwise open it with
   `Get.toNamed(AppRoutes.<name>)`.
6. Update the generated tests in `test/features/<name>/` for the new fields.
7. Run `dart format lib test`, `flutter analyze` and `flutter test`. All three
   must be clean before you finish.
''');

  writer.write('docs/ai/connect-api.md', '''
# Connect a feature to the real API

The app starts on fake repositories. To move a feature to the backend:

1. Check the endpoint path in `lib/core/constants/app_endpoints.dart`.
2. Compare one real response with `lib/core/network/api_envelope.dart`. If
   the backend wraps data or errors differently, change `ApiEnvelope` once;
   do not special-case it in a feature.
3. Make the model's `fromJson` and `toJson` match the real field names.
4. Adjust the remote source: paths, query parameters and request bodies.
   Pagination parameters are `page` and `limit` by default.
5. Leave the repository and controller alone unless the contract changes.
6. Run with `--dart-define=USE_FAKE_DATA=false
   --dart-define=API_BASE_URL=<url>` and exercise list, create, edit and
   delete.
7. Keep the fake repository working: tests depend on it.

Auth: `AuthInterceptor` adds the bearer token and signs the user out on
401/403. Login expects `{"user": {...}, "access_token": "..."}`; adapt
`AuthSessionModel.fromJson` if the backend differs.
''');

  writer.write('docs/ai/release.md', '''
# Cut a release

1. Bump `version:` in `pubspec.yaml` (`x.y.z+build`). The build number must
   increase for every store upload.
2. Run `flutter analyze` and `flutter test`. Stop if either fails.
3. $deployLine
4. Never commit keystores, `key.properties`, `.env` files or App Store
   Connect API keys. Ask the developer for missing credentials instead of
   inventing placeholders.
5. Do not upload to a store or distribute a build without the developer
   explicitly asking for that upload.
''');

  const skills = {
    'add-feature':
        'Add a new feature (screens, controller, repository, routes) to this GetX app. Use when asked to add a screen, module, list, form or CRUD for something.',
    'connect-api':
        'Switch a feature from its fake repository to the real backend API. Use when asked to integrate, wire up or connect an endpoint.',
    'release':
        'Prepare a store or tester build of this app. Use when asked to release, ship, bump the version or build for TestFlight or Play.',
  };
  for (final entry in skills.entries) {
    writer.write('.claude/skills/${entry.key}/SKILL.md', '''
---
name: ${entry.key}
description: ${entry.value}
---

Follow `docs/ai/${entry.key}.md` step by step. Read `AGENTS.md` first if you
have not already.
''');
  }
}
