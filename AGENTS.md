# agents: upstream law for AI coding partners

The law files in `law/` are upstream: consumer repos hold stamped copies and never edit them (WP42).

Subagents run on the local model by default (SA2). When the lead runs on the local model, omit `provider`, `model`, and `reasoning_effort` so the child inherits the lead's route and effort; when the lead runs on a metered model, name the local provider, model, and reasoning effort explicitly (SA3). Pay a metered route only for the three judgment calls in SA2.

Read the law files before the matching step:

* `law/working-principles.instructions.md`: WP1–WP47, workflow, git, review, verification. Read before you commit or review.
* `law/text-style.instructions.md`: prose law for anything a human reads. Read before you write a document or a reply.
* `law/subagent-rules.instructions.md`: SA handles, routing, briefs, file ownership, handback. Read before you delegate.
* `law/tooling-gotchas.instructions.md`: tools that report success falsely. Read when a command result looks wrong.

Do not push, tag, or release without an explicit ask in this moment (WP9).

## Maintaining this repo only

Edit the law in `law/`, never a copy vendored into a consumer repo: a downstream fix moves upstream by hand, then re-syncs (WP42).

Commit before you sync (WP42). `bin/sync.ps1 <target-repo>` and `bin/sync.sh <target-repo>` copy the working tree and stamp the current `HEAD`, so an uncommitted edit ships under a stamp whose commit does not contain it.

When the law catalog changes, edit `law/AGENTS.shared.md` first and update the block above, keeping `law/` paths here where `law/AGENTS.shared.md` uses `{{LAW_DIR}}`: the block is what every consumer repo receives.
