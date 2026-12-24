---
title: Working with AI assistants
description: How the generated guides help Claude Code, Codex and Gemini CLI.
---

Every project carries an `AGENTS.md` that tells an assistant how this
codebase is built: the layers, the naming, the commands to run and the rule
to use the generator before writing a feature by hand.

## A typical request

> Add an invoices feature with a number, customer name, amount and due date.

An assistant following `docs/ai/add-feature.md` will:

1. Run `getx_mvp make feature invoices`.
2. Replace the placeholder fields in `invoice_model.dart`.
3. Update the fake data, the tile, the detail screen and the form.
4. Update the generated tests.
5. Run `dart format`, `flutter analyze` and `flutter test`.

The generator does the structure, so the assistant spends its effort on the
part that is specific to your app.

## Keep the guides current

After `add flavors`, `add <service>` or `add deploy`, refresh them:

```bash
getx_mvp add ai --force
```

Project-specific rules you want every assistant to follow belong in
`AGENTS.md`. `--force` replaces that file, so keep your own additions in a
separate section and re-add them, or leave `--force` off and edit by hand.
