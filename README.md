# agents

A home for agents and working rules that were developed while working *with* AI, on real code, under real damage. No toys.

## Contents

| Path | What it is |
|---|---|
| [`law/AGENTS.shared.md`](law/AGENTS.shared.md) | The managed `AGENTS.md` block, kept in one place: the subagent routing default, which law file to read before which step, the push ban. `bin/sync` writes it into every consumer repo's `AGENTS.md`. |
| [`law/working-principles.instructions.md`](law/working-principles.instructions.md) | How an AI partner must operate on this owner's repos: git/push discipline, version and release law, changelog epistemology, review governance, verification laws, bug-diagnosis law, simplicity laws. Project-agnostic by design. |
| [`law/text-style.instructions.md`](law/text-style.instructions.md) | Prose law for anything a human reads: fluff kill criteria, marked-repetition protocol, sentence architecture, naming discipline, audit greps, sources. Globbed to prose files so it stays out of pure-code sessions. |
| [`law/tooling-gotchas.instructions.md`](law/tooling-gotchas.instructions.md) | Field-tested shell, Node, git and packaging traps that fail silently: PowerShell encoders, truncated inventories, escape-level fuzzy edits, stale AST properties, staging-dir law. Every tool that lies without throwing an exception. |
| [`law/subagent-rules.instructions.md`](law/subagent-rules.instructions.md) | Rules for delegating work to coding subagents (SA handles): local model versus metered model, when spawning is worth it, what the task brief must contain, disjoint file ownership, resume versus restart, the report format, the feedback a subagent owes the lead, and the lead's verification duty. |
| [`.agents/skills/subagent-sources/SKILL.md`](.agents/skills/subagent-sources/SKILL.md) | The numbered source list that SA citations resolve against, loaded when a review re-checks a rate, a citation, or a measured figure. |
| [`.agents/skills/static-review/SKILL.md`](.agents/skills/static-review/SKILL.md) | Deterministic static-review rubric for Node/TS/JS, Rust, and C++: stack detection, free-analyzer bootstrap outside project manifests, read-only runs, verified `file:line` findings. |
| [`agents/structural-review.agent.md`](agents/structural-review.agent.md) | Language-agnostic structural reviewer agent: minimal-graph goal, rent/placement/wiring lenses, deterministic tooling. Read-only, never edits. |
| [`agents/static-review.agent.md`](agents/static-review.agent.md) | Thin VS Code Copilot wrapper for the static-review skill: it loads the skill and keeps the run read-only. The rubric stays in the skill file. |
| [`agents/structural-review-assets/`](agents/structural-review-assets/) | The agent's cached tooling (`extract-ts.mjs`, `extract-lsp.mjs`, `analyze.mjs`), in the same layout as inside a consumer repo so the agent's relative asset path works in both homes. |
| [`templates/AGENTS.template.md`](templates/AGENTS.template.md) | Starter `AGENTS.md` for a consumer repo: the empty managed block on top, then the project-only skeleton (scope, commands, architecture, conventions, anti-patterns, standing rulings, defaults). |
| [`bin/sync.sh`](bin/sync.sh), [`bin/sync.ps1`](bin/sync.ps1) | Vendoring sync: copy this repo's law into another repo, or into your VS Code user profile, stamped with this clone's commit. Windows and Linux/WSL. |

## The model: vendor, don't link

This repo is **upstream law**. Consumer repos hold **stamped copies**, never live links. No submodules, no subtree, no package: vendoring is one dumb file copy plus a provenance stamp, and it works identically on Windows, WSL, and an SSH'd box, because after the copy there is nothing left to resolve.

Two rules make it safe:

1. **Never edit a vendored copy.** It carries a stamp naming its upstream commit. Fix the law upstream, then re-sync every repo that rides it.
2. **Keep the two halves separated.** The files under `law/` stay project-agnostic; project-specific law (architecture, build commands, standing rulings) lives in that repo's own `AGENTS.md`, below the managed block, and a domain overlay (typeset-mathematics prose rules, say) lives in that project's own file. If field experience in a project improves the general law, the improvement moves upstream by hand.

## The managed `AGENTS.md` block

One `AGENTS.md` per repo, two owners inside it. `bin/sync` owns the block between `<!-- agents:begin -->` and `<!-- agents:end -->`; you own every line below it.

```sh
# once per repo: seed <repo>/AGENTS.md from templates/AGENTS.template.md
~/agents/bin/sync.sh --init /path/to/repo
```

```powershell
# once per repo, Windows
& $HOME\agents\bin\sync.ps1 -Init C:\path\to\repo
```

Every later `sync` rewrites only that block, from `law/AGENTS.shared.md`, and leaves your `## Scope`, `## Commands` and `## Standing rulings` standing. The law catalog therefore stays up to date in every repo, and your project notes never get run over. `templates/AGENTS.template.md` is the one file `sync` copies once instead of overwriting, because a project file that keeps receiving upstream writes stops being the project's.

## Usage

Clone once, then run from that clone in any repo:

```sh
git clone https://github.com/fuzzifikation/agents.git ~/agents

# first run in a repo: seed AGENTS.md, then vendor the law (default: .github/instructions/)
~/agents/bin/sync.sh --init /path/to/repo

# every later run: refresh the vendored law and the managed block
~/agents/bin/sync.sh /path/to/repo

# also drop the structural-review agent plus assets into that repo
~/agents/bin/sync.sh --agents /path/to/repo
```

Windows (PowerShell), same thing:

```powershell
git clone https://github.com/fuzzifikation/agents.git $HOME\agents
& $HOME\agents\bin\sync.ps1 -Init C:\path\to\repo
& $HOME\agents\bin\sync.ps1 C:\path\to\repo
& $HOME\agents\bin\sync.ps1 -Agents C:\path\to\repo
```

Update a repo later: pull the clone (`git -C ~/agents pull --ff-only`), commit anything you changed upstream (WP42 fixes the order: commit, sync, commit downstream), and re-run `sync`. Both `sync.sh` and `sync.ps1` refuse to run when the clone has uncommitted changes, because the stamp would then name a commit that does not contain what was vendored (WP42): commit first, or pass `--force` / `-Force` when the dirty tree is intentional. It overwrites the vendored files wholesale and prints old → new stamp, so drift is visible by reading the file, not by archaeology. The script performs **no network and no git operations on the clone**: you decide when upstream is fresh.

### Throwaway clone

A PC that keeps no permanent `agents` clone: shallow-clone into temp, sync from it, delete it.

```powershell
$t = Join-Path $env:TEMP 'agents-sync'
git clone --depth 1 https://github.com/fuzzifikation/agents.git $t
& "$t\bin\sync.ps1" C:\path\to\repo
Remove-Item -Recurse -Force $t
```

```sh
t=$(mktemp -d)
git clone --depth 1 https://github.com/fuzzifikation/agents.git "$t"
"$t/bin/sync.sh" /path/to/repo
rm -rf "$t"
```

A fresh clone is a clean clone, so it passes the WP42 check without `-Force` or `--force`.

### Repo scope vs user scope

| Scope | Target | Use when |
|---|---|---|
| **Repo** (default) | `<repo>/.github/instructions/`, `<repo>/.github/agents/`, `<repo>/.agents/skills/`, `<repo>/AGENTS.md` | The repo is opened locally, in WSL, or over SSH: workspace customizations are read from the workspace host, so a file in the repo is always found. **This is the portable path.** |
| **User** (`--user`) | VS Code user profile prompts folder | You want the law in every window on one machine, including throwaway dirs. |

User-profile locations: Windows `%APPDATA%\Code\User\prompts`; Linux/WSL `~/.config/Code/User/prompts` (override with `VSCODE_USER_PROMPTS`).

**On WSL and SSH boxes, prefer repo scope.** Workspace `.github/` files live on the filesystem that hosts the workspace, which is also where the vLLM/endpoint and the terminal are, so a vendored file behaves the same everywhere. A user-profile install is per-machine (and per-profile) and belongs to whichever side VS Code resolves it from: fine on your workstation, annoying to keep true on a fleet.

`sync` warns when a repo has no `AGENTS.md`. Run `sync --init` there once: the managed block is what guarantees a session finds the law even where always-apply semantics differ between hosts.

### Requirements

`sh` + `git` on POSIX, PowerShell on Windows. The *agent's* tooling needs Node.js on the machine that runs the review; on a bare box without it, the agent is required to say so rather than fake a run.
