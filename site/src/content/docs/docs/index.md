---
title: Getting started
description: Install getx_mvp, create an app and run it.
---

## Install

You need Flutter on your PATH. Then:

```bash
dart pub global activate getx_mvp
```

## Create an app

```bash
getx_mvp create my_app
cd my_app
flutter run
```

`create` asks no questions. It runs your own `flutter create`, lays the app
over it and runs `flutter pub get`.

Log in with any email and any password of six or more characters. The password
`wrongpass` is rejected, so you can see the error path.

## What you get

- Login, signup and forgot-password screens with validation
- A session that survives a restart, stored in secure storage
- A home screen with bottom tabs
- **Notes**, a sample feature: paginated list, pull to refresh, detail,
  create, edit, delete, with loading, empty and error states
- Settings with a dark-mode switch and logout
- An offline banner
- Tests that pass: `flutter test`

All of it runs on in-memory fake data until you
[connect your API](/docs/guides/connect-your-api/).

## Add your first feature

```bash
getx_mvp make feature orders
```

This writes a complete `orders` feature and registers its routes. Open it
from anywhere with `Get.toNamed(AppRoutes.orders)`. See
[make feature](/docs/commands/make-feature/).

## Add the rest when you need it

```bash
getx_mvp add flavors dev,production
getx_mvp add crashlytics
getx_mvp add deploy fastlane
```

Each of these is also an option on `create` if you already know you want it.
