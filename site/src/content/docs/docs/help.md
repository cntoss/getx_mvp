---
title: Help and FAQ
description: Common questions and problems.
---

## "flutter" was not found

Flutter must be on your PATH. Check with `flutter --version`.

## getx_mvp: command not found

Add the pub cache to your PATH: `$HOME/.pub-cache/bin` on macOS and Linux,
`%LOCALAPPDATA%\Pub\Cache\bin` on Windows.

## Can I use it on a project it did not create?

`make feature` and `add` look for specific files, such as
`lib/core/routes/app_routes.dart`, and for marker comments in them. On another
project the feature files are still written, and the command tells you what
to register by hand.

## Why GetX only?

The generated code follows one consistent standard, and that standard uses
GetX for state, routing and dependency injection.

## Models are plain classes, not Freezed

So that a new app needs no code generation step. Convert a model to Freezed
when you want it; nothing else depends on how the model is written.

## The native flavor setup failed

The Dart side is already in place. Fix what the output reports, then run
`dart run flutter_flavorizr`. On iOS it needs Ruby with the `xcodeproj` gem.

## Does my app depend on getx_mvp?

No. Uninstalling the CLI changes nothing in your app.

## Report a problem

[Open an issue](https://github.com/cntoss/getx_mvp/issues) with the command
you ran, its output and your `flutter --version`.

## Who makes this

getx_mvp is written and maintained by
[Santosh Adhikari](https://santosh-adhikari.com.np). The source is on
[GitHub](https://github.com/cntoss/getx_mvp) under the MIT license.
