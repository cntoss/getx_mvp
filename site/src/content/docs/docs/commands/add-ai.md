---
title: add ai
description: Write the guides AI coding assistants read.
---

```bash
getx_mvp add ai [--force]
```

`create` writes these by default. Use `add ai --force` to refresh them after
adding flavors, services or deployment files.

| File | Read by | Content |
|---|---|---|
| `AGENTS.md` | Codex and other tools that follow the convention | Commands, structure and rules of this project |
| `CLAUDE.md` | Claude Code | Imports `AGENTS.md` |
| `GEMINI.md` | Gemini CLI | Points to `AGENTS.md` |
| `docs/ai/*.md` | any assistant | Playbooks: add a feature, connect the API, cut a release |
| `.claude/skills/*/SKILL.md` | Claude Code | One skill per playbook |

There is one source of truth, `AGENTS.md`, so the tools cannot drift apart.
It is filled in with this project's name, flavors and enabled services.

Without `--force`, a guide you edited is kept as it is.
