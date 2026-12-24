---
title: create
description: Create a new runnable app.
---

```bash
getx_mvp create <project_name> [options]
```

Creates `<project_name>/` in the current folder. The name must be
lower_snake_case.

## Options

| Option | Default | Meaning |
|---|---|---|
| `--org` | `com.example` | Organisation, used for the Android application id and iOS bundle id |
| `--app-name` | project name in Title Case | Name shown to users |
| `-o`, `--output` | current folder | Where to create the project folder |
| `--platforms` | Flutter's default | Passed to `flutter create`, for example `android,ios` |
| `--flavors` | none | Comma-separated flavors, see [add flavors](/docs/commands/add-flavors/) |
| `--messaging` | off | See [Firebase services](/docs/commands/add-firebase/) |
| `--crashlytics` | off | |
| `--analytics` | off | |
| `--deploy` | none | `fastlane` or `script`, see [add deploy](/docs/commands/add-deploy/) |
| `--no-ai` | AI guides on | Skip `AGENTS.md` and the other [AI guides](/docs/commands/add-ai/) |
| `--no-pub-get` | runs it | Skip `flutter pub get` and the native flavor setup |

## What it does

1. Runs your installed `flutter create`, so the platform folders match your
   Flutter version.
2. Replaces `lib/`, `test/`, `pubspec.yaml` and `analysis_options.yaml`
   with the app.
3. Applies any options, using the same code as the `add` commands.
4. Runs `flutter pub get` and formats the code.

It refuses to write into a folder that already exists and is not empty.

## Examples

```bash
getx_mvp create my_app

getx_mvp create acme_shop --org com.acme --app-name "Acme Shop" \
  --flavors dev,staging,production --crashlytics --deploy fastlane
```
