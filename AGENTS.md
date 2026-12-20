# agents: upstream law for AI coding partners

The law files in `law/` are upstream: consumer repos hold stamped copies and never edit them (WP42).

Law carries handles, so a number never needs a filename: **WP** working principles, **TS** prose style, **TG** tooling traps, **SA** subagent rules. One number, one rule, wherever it sits. Read the file before the step it governs, and open the files marked ALWAYS before the first step, because their step is every step:

* `law/working-principles.instructions.md` ALWAYS: WP1–WP48 except WP13–WP19 and WP43–WP46. Workflow, git and push discipline (WP9), review governance, verification, simplicity, knowledge placement, vendoring order, non-coding consent (WP47), and external side-effect / untrusted-input boundaries (WP48).
* `law/releases.instructions.md`: WP13–WP19, versions, releases, changelog epistemology. Before a version bump or a `Fixed` entry.
* `law/text-style.instructions.md`: TS1–TS28, prose law for anything a human reads.
* `law/tooling-gotchas.instructions.md` ALWAYS: TG1–TG10, tools that report success falsely in shells, file edits, and git. `law/code-gotchas.instructions.md` holds TG11–TG24 (TG19, TG21 retired) and attaches to code, config, script, and CI files.
* `law/subagent-rules.instructions.md` ALWAYS: SA1–SA9, routing, briefs, file ownership, handback.

Three skills load on demand from `.agents/skills/<name>/SKILL.md` (plain files any host can read and skill-aware hosts index): `prose-style` holds the audit greps, machine-sign catalog, worked fixes, and sources for TS1–TS28; `bug-diagnosis` holds WP43–WP46 for hard bugs, flaky failures, or performance regressions; `static-review` runs deterministic compiler, linter, dead-code, and CVE checks across Node/TS/JS, Rust, and C++ (use `Structural Review` instead when auditing function-level call-graph rent, placement, and wiring).

## Maintaining this repo only

Edit the law in `law/`, never a copy vendored into a consumer repo: a downstream fix moves upstream by hand, then re-syncs (WP42).

The section above mirrors `law/AGENTS.shared.md` by hand, and the shared file is what renders into a consumer's managed block. Neither carries rule text: this repo hit the case in 2026-12-20 where the block restated SA2/SA3 and WP9 while both their files were `applyTo: "**"`, so every session read both copies and the summary was already diverging from the SA3 it summarized. Handles and filenames are the contract.

Commit before you sync (WP42). `bin/sync.ps1 <target-repo>` and `bin/sync.sh <target-repo>` copy the working tree and stamp the current `HEAD`, so an uncommitted edit ships under a stamp whose commit does not contain it.

When the law catalog changes, edit `law/AGENTS.shared.md` first and update the block above, keeping `law/` paths here where `law/AGENTS.shared.md` uses `{{LAW_DIR}}`: the block is what every consumer repo receives. Run `node test/verify.mjs` before committing to check handle uniqueness, catalog parity, sync behavior, and `analyze.mjs`.
