Subagents run on the local model by default (SA2). When the lead runs on the local model, omit `provider`, `model`, and `reasoning_effort` so the child inherits the lead's route and effort; when the lead runs on a metered model, name the local provider, model, and reasoning effort explicitly (SA3). Pay a metered route only for the three judgment calls in SA2.

Read the vendored law files before the matching step:

* `{{LAW_DIR}}/working-principles.instructions.md`: WP1–WP47, workflow, git, review, verification. Read before you commit or review.
* `{{LAW_DIR}}/text-style.instructions.md`: prose law for anything a human reads. Read before you write a document or a reply.
* `{{LAW_DIR}}/subagent-rules.instructions.md`: SA handles, routing, briefs, file ownership, handback. Read before you delegate.
* `{{LAW_DIR}}/tooling-gotchas.instructions.md`: tools that report success falsely. Read when a command result looks wrong.

Do not push, tag, or release without an explicit ask in this moment (WP9).
