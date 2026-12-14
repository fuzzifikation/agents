Subagents run on the local model by default (SA2). When the lead runs on the local model, omit `provider`, `model`, and `reasoning_effort` so the child inherits the lead's route and effort; when the lead runs on a metered model, name the local provider, model, and reasoning effort explicitly (SA3). Pay a metered route only for the three judgment calls in SA2.

Law carries handles, so a number never needs a filename: **WP** working principles, **TS** prose style, **TG** tooling traps, **SA** subagent rules. One number, one rule, wherever it sits. Read the file before the step it governs:

* `{{LAW_DIR}}/working-principles.instructions.md`: WP1–WP48 except WP13–WP19 and WP43–WP46. Workflow, git, review, verification, simplicity, vendoring order, non-coding consent (WP47), and external side-effect / untrusted-input boundaries (WP48).
* `{{LAW_DIR}}/releases.instructions.md`: WP13–WP19, versions, releases, changelog epistemology. Before a version bump or a `Fixed` entry.
* `{{LAW_DIR}}/text-style.instructions.md`: TS1–TS28, prose law for anything a human reads.
* `{{LAW_DIR}}/tooling-gotchas.instructions.md`: TG1–TG10, tools that report success falsely in shells, file edits, and git. `{{LAW_DIR}}/code-gotchas.instructions.md` holds TG11–TG24 (TG19, TG21 retired) and attaches to code, config, script, and CI files.
* `{{LAW_DIR}}/subagent-rules.instructions.md`: SA1–SA9, routing, briefs, file ownership, handback.

Three skills load on demand from `.agents/skills/<name>/SKILL.md` (plain files any host can read and skill-aware hosts index): `prose-style` holds the audit greps, machine-sign catalog, worked fixes, and sources for TS1–TS28; `bug-diagnosis` holds WP43–WP46 for hard bugs, flaky failures, or performance regressions; `static-review` runs deterministic compiler, linter, dead-code, and CVE checks across Node/TS/JS, Rust, and C++ (use `Structural Review` instead when auditing function-level call-graph rent, placement, and wiring).

Do not push, tag, or release without an explicit ask in this moment (WP9).
