#!/bin/sh
# Vendor this repo's AI customizations into another repo (or the VS Code user profile).
# POSIX sh: runs on Linux, WSL, macOS. Windows twin: bin/sync.ps1
#
#   sync.sh [--agents] [--init] [--force] [--user] [<target-repo-path>]
#   --agents  also vendor every agents/*.agent.md and their sibling assets.
#   --init    create <target>/AGENTS.md from templates/AGENTS.template.md when it is missing.
#   --force   sync even when this clone has uncommitted changes (WP42).
#   --user    vendor into the VS Code user prompt folder instead of a repo; the path may be omitted.
#
# Copies are stamped with this clone's commit. No network, no git on the clone:
# you decide when upstream is fresh (git -C <clone> pull --ff-only), then re-run.
set -eu

SRC=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ -e "$SRC/.git" ]; then
  SHA=$(git -C "$SRC" rev-parse --short HEAD 2>/dev/null || echo unknown)
else
  SHA=unknown
fi
DATE_UTC=$(date -u +%Y-%m-%d)
STAMP="<!-- vendored from fuzzifikation/agents @ $SHA, synced $DATE_UTC. Do not edit here: edit upstream and re-run bin/sync -->"

# Where the instruction files land in a target repo: the placeholder in
# law/AGENTS.shared.md resolves to this, so the project file never lies.
LAW_DIR=".github/instructions"
BEGIN_RE='^<!-- agents:begin.*-->$'
END_RE='^<!-- agents:end -->$'

usage() { echo "usage: sync.sh [--agents] [--init] [--force] [--user] [<target-repo-path>]" >&2; exit 2; }

WITH_AGENTS=0
DO_INIT=0
FORCE=0
INTO_USERS=0
TARGET=""
while [ $# -gt 0 ]; do
  case $1 in
    --agents) WITH_AGENTS=1 ;;
    --init)   DO_INIT=1 ;;
    --force)  FORCE=1 ;;
    --user)   INTO_USERS=1 ;;
    -h|--help) usage ;;
    -*) usage ;;
    *) [ -z "$TARGET" ] || usage; TARGET=$1 ;;
  esac
  shift
done
[ "$INTO_USERS" -eq 1 ] || [ -n "$TARGET" ] || usage

# WP42: the stamp claims a commit. If the working tree is dirty, that commit does
# not contain what is about to be vendored, so the stamp would lie. Refuse unless
# --force says the operator knows better.
if [ -e "$SRC/.git" ] && [ "$FORCE" -eq 0 ]; then
  dirty=$(git -C "$SRC" status --porcelain 2>/dev/null || true)
  if [ -n "$dirty" ]; then
    echo "upstream clone has uncommitted changes (WP42): commit first, or pass --force to override." >&2
    exit 1
  fi
fi

if [ "$INTO_USERS" -eq 1 ]; then
  DEST=${VSCODE_USER_PROMPTS:-$HOME/.config/Code/User/prompts}
else
  [ -d "$TARGET" ] || { echo "no such directory: $TARGET" >&2; exit 1; }
  DEST="$TARGET/.github"
fi

# Copy one file, inserting the provenance stamp after the YAML frontmatter
# (frontmatter must stay at byte zero or the parser never sees it).
# $3 names the copy in the log: four files all called SKILL.md in four folders are
# four log lines that cannot tell you which one they just wrote.
vendor() {
  src=$1; dst=$2; label=${3:-$(basename "$dst")}
  mkdir -p "$(dirname "$dst")"
  if [ -f "$dst" ]; then
    old=$(grep -m1 -o 'agents @ [^,]*' "$dst" 2>/dev/null || echo "untracked version")
  else
    old="new"
  fi
  tmp="$dst.tmp"
  if [ "$(head -n 1 "$src")" = "---" ]; then
    awk -v s="$STAMP" '{ print } !stamped && $0 == "---" && ++d == 2 { print ""; print s; stamped = 1 }' "$src" > "$tmp"
  else
    { echo "$STAMP"; echo; cat "$src"; } > "$tmp"
  fi
  mv "$tmp" "$dst"
  echo "  $label: $old -> @ $SHA"
}

# The rendered managed block for <target>/AGENTS.md: upstream law with the
# placeholder resolved, wrapped in the markers that make it machine-owned.
render_block() {
  out=$1
  {
    echo "<!-- agents:begin @ $SHA, synced $DATE_UTC. Managed by bin/sync; do not edit inside this block -->"
    sed "s|{{LAW_DIR}}|$LAW_DIR|g" "$SRC/law/AGENTS.shared.md"
    echo "<!-- agents:end -->"
  } > "$out"
}

# Replace the first managed block in $1 with the block file $3, writing to $2
# via a temp file so a half-written block never becomes the target's project file.
# Everything outside the markers survives untouched. Returns 1 when the markers
# are missing or out of order, which is the "do not touch a human's file" case.
splice_block() {
  src=$1; dst=$2; block=$3
  begin=$(grep -n -m1 "$BEGIN_RE" "$src" 2>/dev/null | cut -d: -f1 || true)
  [ -n "$begin" ] || return 1
  after=$(awk -v n="$begin" -v re="$END_RE" 'NR > n && $0 ~ re { print NR; exit }' "$src" 2>/dev/null || true)
  [ -n "$after" ] || return 1
  awk -v bf="$block" -v br="$BEGIN_RE" -v er="$END_RE" '
    BEGIN { while ((getline line < bf) > 0) blk[++nb] = line; close(bf) }
    !done && $0 ~ br { inblk = 1 }
    inblk == 0 { print }
    inblk == 1 && $0 ~ er {
      inblk = 0; done = 1
      for (i = 1; i <= nb; i++) print blk[i]
    }
    END { if (!done) exit 1 }
  ' "$src" > "$TMP_OUT" || return 1
  mv "$TMP_OUT" "$dst"
}

# Remove a previously vendored file that no longer exists upstream.
# Only touches files carrying this repo's provenance stamp, never project-owned files.
prune_if_vendored() {
  dst=$1; label=${2:-$(basename "$dst")}
  [ -f "$dst" ] || return 0
  if grep -q 'vendored from fuzzifikation/agents @ ' "$dst" 2>/dev/null; then
    rm -f "$dst"
    echo "  pruned: $label"
  fi
}

echo "sync -> $DEST"
for f in "$SRC"/law/*.instructions.md; do
  [ -f "$f" ] || continue
  vendor "$f" "$DEST/instructions/$(basename "$f")"
done
for dst in "$DEST"/instructions/*.instructions.md; do
  [ -f "$dst" ] || continue
  [ -f "$SRC/law/$(basename "$dst")" ] || prune_if_vendored "$dst"
done

if [ "$WITH_AGENTS" -eq 1 ]; then
  for f in "$SRC"/agents/*.agent.md; do
    [ -f "$f" ] || continue
    vendor "$f" "$DEST/agents/$(basename "$f")"
  done
  for dst in "$DEST"/agents/*.agent.md; do
    [ -f "$dst" ] || continue
    [ -f "$SRC/agents/$(basename "$dst")" ] || prune_if_vendored "$dst"
  done
  # sibling assets folder: the agent resolves <its-dir>/structural-review-assets/
  rm -rf "$DEST/agents/structural-review-assets"
  mkdir -p "$DEST/agents/structural-review-assets"
  cp "$SRC"/agents/structural-review-assets/*.mjs "$DEST/agents/structural-review-assets/"
  echo "  structural-review-assets/: $(cd "$SRC/agents/structural-review-assets" && ls *.mjs | tr '\n' ' ')"
fi

if [ "$INTO_USERS" -eq 1 ]; then
  echo "NOTE  --user installs instruction files only (no .agents/skills/ or AGENTS.md); use repo scope for full skill support."
  exit 0
fi

# Repo scope only: every .agents/skills/*/SKILL.md vendors across, so a new skill needs
# no change here, and the project file carries the stamped copy of the law index.
for d in "$SRC"/.agents/skills/*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d")
  if [ -f "${d}SKILL.md" ]; then
    vendor "${d}SKILL.md" "$TARGET/.agents/skills/$name/SKILL.md" "$name/SKILL.md"
  else
    echo "WARN  $name/ has no SKILL.md, nothing vendored for it" >&2
  fi
done
for d in "$TARGET"/.agents/skills/*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d")
  if [ ! -f "$SRC/.agents/skills/$name/SKILL.md" ] && [ -f "${d}SKILL.md" ]; then
    prune_if_vendored "${d}SKILL.md" "$name/SKILL.md"
    rmdir "$d" 2>/dev/null || true
  fi
done

  PROJ="$TARGET/AGENTS.md"
  if [ ! -f "$SRC/law/AGENTS.shared.md" ]; then
    echo "missing upstream law file: $SRC/law/AGENTS.shared.md" >&2
    exit 1
  fi
  TMP_BLOCK="$TARGET/.agents-block.$$.tmp"
  TMP_OUT="$TARGET/.agents-md.$$.tmp"
  trap 'rm -f "$TMP_BLOCK" "$TMP_OUT"' EXIT INT HUP TERM
  render_block "$TMP_BLOCK"

  if [ ! -f "$PROJ" ]; then
    if [ "$DO_INIT" -eq 1 ]; then
      TPL="$SRC/templates/AGENTS.template.md"
      if [ ! -f "$TPL" ]; then
        echo "no template to create from: $TPL" >&2
        exit 1
      fi
      if splice_block "$TPL" "$PROJ" "$TMP_BLOCK"; then
        echo "  AGENTS.md: created from template -> @ $SHA"
      else
        echo "$TPL has no agents:begin/agents:end markers: add them, then re-run." >&2
        exit 1
      fi
    else
      echo "WARN  AGENTS.md not found in $TARGET. Re-run with --init to create one from templates/AGENTS.template.md."
    fi
  else
    begin_line=$(grep -m1 "$BEGIN_RE" "$PROJ" 2>/dev/null || true)
    if [ -n "$begin_line" ] && splice_block "$PROJ" "$PROJ" "$TMP_BLOCK"; then
      old=$(printf '%s\n' "$begin_line" | sed -n 's/.*\(@ [^,]*\).*/\1/p')
      [ -n "$old" ] || old="untracked version"
      echo "  AGENTS.md: $old -> @ $SHA"
    else
      echo "WARN  $PROJ has no managed block to update (a line matching '<!-- agents:begin.*-->' followed by '<!-- agents:end -->')."
      echo "      Add both markers around the generated law section - see templates/AGENTS.template.md. Nothing was overwritten."
    fi
  fi
  rm -f "$TMP_BLOCK"
