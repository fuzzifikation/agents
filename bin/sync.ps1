# Vendor this repo's AI customizations into another repo (or the VS Code user profile).
# Windows twin of bin/sync.sh — keep the two in step.
#
#   sync.ps1 [-Agents] [-Init] [-Force] [-User] [<target-repo-path>]
#   -Init creates <target>/AGENTS.md from templates/AGENTS.template.md when the repo has none.
#
# Layout upstream: law/*.instructions.md vendors into <target>/.github/instructions/,
# law/AGENTS.shared.md renders into the managed block of <target>/AGENTS.md,
# every agents/*.agent.md vendors into <target>/.github/agents/, and every
# .agents/skills/*/SKILL.md vendors into <target>/.agents/skills/<name>/.
# Copies are stamped with this clone's commit. No network, no git on the clone.
# Runs on Windows PowerShell 5.1 and pwsh 7: no -ContainerPath, no ternaries.
[CmdletBinding()]
param(
  [switch]$Agents,
  [switch]$Init,
  [switch]$Force,
  [switch]$User,
  [Parameter(Position = 0)][string]$Target
)
$ErrorActionPreference = 'Stop'
if (-not $User -and -not $Target) { Write-Host 'usage: sync.ps1 [-Agents] [-Init] [-Force] [-User] [<target-repo-path>]' 2>&1; exit 2 }

function Test-Folder([string]$p) { Test-Path -LiteralPath $p -PathType Container }

# Every read and write names its encoding out loud. New-Object, not ::new(): 5.1 ships both,
# and one spelling in both shells is one spelling fewer to get wrong at 2am.
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# Read as UTF-8 explicitly: Get-Content on Windows PowerShell 5.1 decodes a BOM-less
# file with the ANSI codepage, so every em dash would arrive as mojibake.
function Read-Utf8Lines([string]$p) { @([System.IO.File]::ReadAllLines($p, $Utf8NoBom)) }

# UTF-8 without BOM, LF endings — VS Code and git both prefer bytes nobody has to explain.
function Write-Utf8Lf([string]$DstFile, [string[]]$Lines) {
  [System.IO.File]::WriteAllText($DstFile, (($Lines -join "`n") + "`n"), $Utf8NoBom)
  # Tripwire: C3-A2-E2-82-AC is "â€" (UTF-8 dash/quote decoded as CP1252 and re-encoded),
  # C3-83-C2 is "ÃÂ" (double-encoded Latin-1). Narrower than bare â/Ã so real UTF-8 prose passes.
  $bytes = [BitConverter]::ToString([System.IO.File]::ReadAllBytes($DstFile))
  if ($bytes -match 'C3-A2-E2-82-AC|C3-83-C2') {
    Write-Error "mojibake written to $DstFile - the source was read with the wrong encoding."
  }
}

$Src = Split-Path -Parent $PSScriptRoot
$SrcIsGitRepo = Test-Path -LiteralPath (Join-Path $Src '.git')
if ($SrcIsGitRepo -and -not $Force) {
  $dirty = git -C $Src status --porcelain 2>$null
  if ($dirty) {
    Write-Error 'upstream clone has uncommitted changes (WP42): commit first, or pass -Force to override.'
    exit 1
  }
}
$Sha = $null
if ($SrcIsGitRepo) { $Sha = git -C $Src rev-parse --short HEAD 2>$null }
if (-not $Sha) { $Sha = 'unknown' }
$DateUtc = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')
$Stamp = "<!-- vendored from fuzzifikation/agents @ $Sha, synced $DateUtc. Do not edit here: edit upstream and re-run bin/sync -->"
# What {{LAW_DIR}} means inside law/AGENTS.shared.md: where the law lands in the consumer repo.
$LawDir = '.github/instructions'

if ($User) {
  if ($env:VSCODE_USER_PROMPTS) { $Dest = $env:VSCODE_USER_PROMPTS }
  else { $Dest = Join-Path $env:APPDATA 'Code\User\prompts' }
} else {
  if (-not (Test-Folder $Target)) { Write-Error "no such directory: $Target"; exit 1 }
  $Dest = Join-Path $Target '.github'
}

# Copy one file, inserting the provenance stamp after the YAML frontmatter
# (frontmatter must stay at byte zero or the parser never sees it).
# $Label names the copy in the log: four files all called SKILL.md in four folders
# are four log lines that cannot tell you which one they just wrote.
function Vendor([string]$SrcFile, [string]$DstFile, [string]$Label) {
  $shown = if ($Label) { $Label } else { Split-Path -Leaf $DstFile }
  $dir = Split-Path -Parent $DstFile
  if (-not (Test-Folder $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $old = 'new'
  if (Test-Path -LiteralPath $DstFile) {
    $m = Select-String -LiteralPath $DstFile -Pattern 'agents @ [^,]*' | Select-Object -First 1
    if ($m) { $old = $m.Matches[0].Value } else { $old = 'untracked version' }
  }

  $lines = Read-Utf8Lines $SrcFile
  $out = New-Object System.Collections.Generic.List[string]
  if ($lines.Count -gt 0 -and $lines[0] -eq '---') {
    $dashes = 0; $stamped = $false
    foreach ($l in $lines) {
      $out.Add($l)
      if (-not $stamped -and $l -eq '---') { $dashes++; if ($dashes -eq 2) { $out.Add(''); $out.Add($Stamp); $stamped = $true } }
    }
    if (-not $stamped) { $out.Add(''); $out.Add($Stamp) }
  } else {
    $out.Add($Stamp); $out.Add('')
    foreach ($l in $lines) { $out.Add($l) }
  }
  Write-Utf8Lf $DstFile $out
  Write-Host "  ${shown}: $old -> @ $Sha"
}

# Swap the managed block for $Block and keep every other line exactly as it was.
# Returns $null when the markers are missing or out of order, so the caller never
# overwrites a file it could not find a block in.
function Edit-ManagedBlock([string[]]$Lines, [string[]]$Block) {
  $begin = -1; $end = -1
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    if ($begin -lt 0 -and $Lines[$i] -match '^<!-- agents:begin\b.*-->$') { $begin = $i; continue }
    if ($begin -ge 0 -and $Lines[$i] -match '^<!-- agents:end -->$') { $end = $i; break }
  }
  if ($begin -lt 0 -or $end -lt 0) { return $null }
  $out = New-Object System.Collections.Generic.List[string]
  for ($i = 0; $i -lt $begin; $i++) { $out.Add($Lines[$i]) }
  foreach ($l in $Block) { $out.Add($l) }
  for ($i = $end + 1; $i -lt $Lines.Count; $i++) { $out.Add($Lines[$i]) }
  return @{ Lines = @($out); Begin = $begin; End = $end }
}

function Prune-IfVendored([string]$DstFile, [string]$Label) {
  if (-not (Test-Path -LiteralPath $DstFile)) { return }
  $shown = if ($Label) { $Label } else { Split-Path -Leaf $DstFile }
  $raw = [System.IO.File]::ReadAllText($DstFile, $Utf8NoBom)
  if ($raw.Contains('vendored from fuzzifikation/agents @ ')) {
    Remove-Item -LiteralPath $DstFile -Force
    Write-Host "  pruned: $shown"
  }
}

Write-Host "sync -> $Dest"
foreach ($f in (Get-ChildItem (Join-Path $Src 'law') -Filter '*.instructions.md' | Sort-Object Name)) {
  Vendor $f.FullName (Join-Path $Dest ('instructions\' + $f.Name))
}
$instrDst = Join-Path $Dest 'instructions'
if (Test-Folder $instrDst) {
  foreach ($dst in (Get-ChildItem $instrDst -Filter '*.instructions.md' | Sort-Object Name)) {
    if (-not (Test-Path -LiteralPath (Join-Path $Src ('law\' + $dst.Name)))) {
      Prune-IfVendored $dst.FullName
    }
  }
}

if ($Agents) {
  # Every agent definition under agents/ vendors into <target>/.github/agents/.
  foreach ($a in (Get-ChildItem (Join-Path $Src 'agents') -Filter '*.agent.md' | Sort-Object Name)) {
    Vendor $a.FullName (Join-Path $Dest ('agents\' + $a.Name))
  }
  $agentsDst = Join-Path $Dest 'agents'
  if (Test-Folder $agentsDst) {
    foreach ($dst in (Get-ChildItem $agentsDst -Filter '*.agent.md' | Sort-Object Name)) {
      if (-not (Test-Path -LiteralPath (Join-Path $Src ('agents\' + $dst.Name)))) {
        Prune-IfVendored $dst.FullName
      }
    }
  }
  # sibling assets folder: the agent resolves <its-dir>/structural-review-assets/
  $assetDst = Join-Path $Dest 'agents\structural-review-assets'
  if (Test-Folder $assetDst) { Remove-Item -Recurse -Force $assetDst }
  New-Item -ItemType Directory -Force -Path $assetDst | Out-Null
  Copy-Item (Join-Path $Src 'agents\structural-review-assets\*.mjs') $assetDst
  $names = (Get-ChildItem (Join-Path $Src 'agents\structural-review-assets') -Filter *.mjs | ForEach-Object Name) -join ' '
  Write-Host "  structural-review-assets/: $names"
}

if ($User) {
  Write-Host 'NOTE  -User installs instruction files only (no .agents/skills/ or AGENTS.md); use repo scope for full skill support.'
  return
}

# DSH loads project skills from <repo>/.agents/skills; every skill dir upstream with a
# SKILL.md vendors across, so new skills need no change here.
$skillRoot = Join-Path $Src '.agents\skills'
if (-not (Test-Folder $skillRoot)) {
  Write-Host "WARN  no skill folder upstream: $skillRoot" 2>&1
}
foreach ($s in (Get-ChildItem $skillRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name)) {
  $skillMd = Join-Path $s.FullName 'SKILL.md'
  if (Test-Path -LiteralPath $skillMd) {
    Vendor $skillMd (Join-Path $Target ('.agents\skills\' + $s.Name + '\SKILL.md')) ($s.Name + '/SKILL.md')
  } else {
    Write-Host "WARN  $($s.Name)/ has no SKILL.md, nothing vendored for it" 2>&1
  }
}
$dstSkillRoot = Join-Path $Target '.agents\skills'
if (Test-Folder $dstSkillRoot) {
  foreach ($s in (Get-ChildItem $dstSkillRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name)) {
    $upstreamSkill = Join-Path $skillRoot ($s.Name + '\SKILL.md')
    $dstSkillMd = Join-Path $s.FullName 'SKILL.md'
    if (-not (Test-Path -LiteralPath $upstreamSkill) -and (Test-Path -LiteralPath $dstSkillMd)) {
      Prune-IfVendored $dstSkillMd ($s.Name + '/SKILL.md')
      if (@(Get-ChildItem $s.FullName -Force).Count -eq 0) { Remove-Item -LiteralPath $s.FullName -Force }
    }
  }
}

# Repo scope: the repo's own AGENTS.md carries the pointer to the vendored law inside a
# managed block. Prose above and below the block belongs to the repo and is never touched.
$shared = Join-Path $Src 'law\AGENTS.shared.md'
if (-not (Test-Path -LiteralPath $shared)) { Write-Error "missing upstream law file: $shared"; exit 1 }
$block = New-Object System.Collections.Generic.List[string]
$block.Add("<!-- agents:begin @ $Sha, synced $DateUtc. Managed by bin/sync; do not edit inside this block -->")
foreach ($l in (Read-Utf8Lines $shared)) { $block.Add($l.Replace('{{LAW_DIR}}', $LawDir)) }
$block.Add('<!-- agents:end -->')
$block = @($block)

$md = Join-Path $Target 'AGENTS.md'
if (-not (Test-Path -LiteralPath $md)) {
  if (-not $Init) {
    Write-Host "WARN  AGENTS.md not found in $Target. Re-run with -Init to create one from templates/AGENTS.template.md."
  } else {
    $tpl = Join-Path $Src 'templates\AGENTS.template.md'
    if (-not (Test-Path -LiteralPath $tpl)) { Write-Error "no template to create from: $tpl"; exit 1 }
    $spliced = Edit-ManagedBlock @(Read-Utf8Lines $tpl) $block
    # A template without markers is an upstream bug, not a licence to write a headerless file.
    if ($null -eq $spliced) { Write-Error "$tpl has no agents:begin/agents:end markers: add them, then re-run."; exit 1 }
    Write-Utf8Lf $md $spliced.Lines
    Write-Host "  AGENTS.md: created from template -> @ $Sha"
  }
} else {
  $lines = Read-Utf8Lines $md
  $spliced = Edit-ManagedBlock $lines $block
  if ($null -eq $spliced) {
    Write-Host 'WARN  no managed block in the existing AGENTS.md, so the file was left untouched.'
    Write-Host '      Add the markers <!-- agents:begin --> and <!-- agents:end --> where the law block'
    Write-Host '      belongs (see templates/AGENTS.template.md), then re-run bin/sync.ps1.'
  } else {
    $old = 'untracked version'
    $beginLine = $lines[$spliced.Begin]
    $m = [regex]::Match($beginLine, 'agents @ [^,]*')
    if (-not $m.Success) { $m = [regex]::Match($beginLine, '@ [0-9a-f]+') }
    if ($m.Success) { $old = $m.Value }
    Write-Utf8Lf $md $spliced.Lines
    Write-Host "  AGENTS.md: $old -> @ $Sha"
  }
}
