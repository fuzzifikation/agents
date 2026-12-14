<!-- agents:begin -->
<!-- agents:end -->

# [Project Name]

<!--
  Copied once into <repo>/AGENTS.md by `bin/sync --init <repo>` (`bin/sync.ps1 -Init <repo>`). Later `bin/sync` runs rewrite only the `agents:begin`..`agents:end` block above, which holds the vendored law; everything below stays yours. Fill every bracket, delete this comment and every empty section, and keep only the project facts an AI cannot guess. A section with nothing true to say stays deleted: placeholders teach a model to ignore the file.
-->

## Scope

[One paragraph: what this project is, plus the sentence each proposal must pass ("does it make <this thing> better, or keep it working?"). Ideas that fail it belong to another product.]

## Commands

- **Build:** [the command that produces the artifact; per WP25 this is the only build that matters. Name the fast checks (compile, test) and say plainly what each of them does not verify.]
- **Test:** [command. Where tests exist only as tripwires for named breakage (data formats, persistence writes, lifecycle), list which, so nobody re-adds ceremony tests.]
- **[Package/deploy]:** [command and its one gotcha, if any.]

## Architecture

[Only decisions and invariants, not a file tour the model can read itself. A table of module to responsibility earns its place once the repo passes a dozen files. Then the invariants that are invisible from the code: who owns which cache, which seam stays host-neutral, which import direction is forbidden and why.]

## Conventions (project only)

[Where this repo departs from ecosystem defaults: naming, file layout, ESM versus CJS, license handling, doc placement. One line each, with the reason when the reason is not obvious.]

## Anti-patterns

[Shapes this codebase was burned by. Each line names the shape and the damage it caused: a probe path that must never come back, a duplicate cache that caused stale reads, a workaround that turned out load-bearing and must not be deleted.]

## Standing rulings

[Owner decisions that must not be re-proposed: accepted asymmetries, deliberate "bad" designs, waived findings. Date each ruling. Per WP21 these stay visible forever; git history does not hold "we decided this on purpose".]

## Defaults (edit per project)

- **Version support:** support only the newest upstream (runtime, framework, host, library). Add no workarounds for older versions unless the owner asks in writing; override here when the project must support a floor.
- **Secrets:** keys and hostnames never enter tracked files, and user settings are not part of the codebase. If a key or hostname turns up in the repo, stop, commit the current work, and tell the owner loudly; rotation is an out-of-band decision, not a silent rewrite.
- **Scratch tooling:** add `.tools/` to `.gitignore` so review scratch installs (`.tools/review/`, `.tools/structural/`) never enter git. Keep durable structural waivers in a tracked path (e.g. `.github/structural-waivers.json`).
