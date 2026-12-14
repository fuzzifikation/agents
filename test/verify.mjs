// test/verify.mjs — self-verification suite for fuzzifikation/agents.
// Zero dependencies. Run with: node test/verify.mjs

import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import {
  existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync,
} from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = (rel) => readFileSync(path.join(ROOT, rel), 'utf8').replace(/\r\n/g, '\n');

let passed = 0;
function check(name, fn) {
  try {
    fn();
    passed++;
    console.log(`  ok   ${name}`);
  } catch (err) {
    console.error(`  FAIL ${name}\n       ${err.message}`);
    process.exitCode = 1;
  }
}

function collectHandles(files, prefix) {
  const re = new RegExp(`^${prefix}(\\d+)\\.\\s`, 'gm');
  const seen = new Map();
  for (const f of files) {
    for (const m of read(f).matchAll(re)) {
      const n = Number(m[1]);
      seen.set(n, [...(seen.get(n) ?? []), f]);
    }
  }
  return seen;
}

function assertRange(seen, prefix, max, retired = new Set()) {
  for (const [n, locs] of seen) {
    assert.equal(locs.length, 1, `${prefix}${n} defined multiple times: ${locs.join(', ')}`);
    assert.ok(!retired.has(n), `${prefix}${n} is retired and must not be reused`);
    assert.ok(n >= 1 && n <= max, `${prefix}${n} out of expected range 1..${max}`);
  }
  for (let i = 1; i <= max; i++) {
    if (retired.has(i)) continue;
    assert.ok(seen.has(i), `missing ${prefix}${i}`);
  }
}

console.log('verify: fuzzifikation/agents');

// 1. Rule-handle uniqueness and completeness
check('WP1..WP48 unique and complete', () => {
  const seen = collectHandles([
    'law/working-principles.instructions.md',
    'law/releases.instructions.md',
    '.agents/skills/bug-diagnosis/SKILL.md',
  ], 'WP');
  assertRange(seen, 'WP', 48);
});

check('TS1..TS28 unique, complete, and not duplicated in prose-style skill', () => {
  const seen = collectHandles(['law/text-style.instructions.md'], 'TS');
  assertRange(seen, 'TS', 28);
  const dupes = collectHandles(['.agents/skills/prose-style/SKILL.md'], 'TS');
  assert.equal(dupes.size, 0, 'prose-style/SKILL.md must not duplicate TS rule definitions');
});

check('TG1..TG24 unique and complete (TG19, TG21 retired)', () => {
  const seen = collectHandles([
    'law/tooling-gotchas.instructions.md',
    'law/code-gotchas.instructions.md',
  ], 'TG');
  assertRange(seen, 'TG', 24, new Set([19, 21]));
});

check('SA1..SA9 unique and complete', () => {
  const seen = collectHandles(['law/subagent-rules.instructions.md'], 'SA');
  assertRange(seen, 'SA', 9);
});

// 2. Subagent source-citation integrity
check('SA source citations match docs/subagent-sources.md 1:1', () => {
  const rules = read('law/subagent-rules.instructions.md');
  const cited = new Set();
  for (const m of rules.matchAll(/sources?\s+([\d,\s]+)/gi)) {
    for (const num of m[1].matchAll(/\d+/g)) cited.add(Number(num[0]));
  }
  const docs = read('docs/subagent-sources.md');
  const defined = new Set([...docs.matchAll(/^(\d+)\.\s/gm)].map((m) => Number(m[1])));
  for (const n of cited) assert.ok(defined.has(n), `SA cites missing source ${n}`);
  for (const n of defined) assert.ok(cited.has(n), `docs/subagent-sources.md has uncited source ${n}`);
});

// 3. Catalog parity (AGENTS.shared.md <-> AGENTS.md <-> filesystem)
check('AGENTS.md matches rendered law/AGENTS.shared.md', () => {
  const shared = read('law/AGENTS.shared.md').replaceAll('{{LAW_DIR}}', 'law').trim();
  const root = read('AGENTS.md');
  assert.ok(root.includes(shared), 'AGENTS.md drifted from law/AGENTS.shared.md');
});

check('Every law file and skill is listed in law/AGENTS.shared.md', () => {
  const shared = read('law/AGENTS.shared.md');
  const lawFiles = readdirSync(path.join(ROOT, 'law')).filter((f) => f.endsWith('.instructions.md'));
  for (const f of lawFiles) {
    assert.ok(shared.includes(f), `law/${f} is missing from law/AGENTS.shared.md`);
  }
  const skillDirs = readdirSync(path.join(ROOT, '.agents/skills'), { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name);
  assert.ok(!skillDirs.includes('subagent-sources'), 'subagent-sources must not live under .agents/skills/');
  for (const s of skillDirs) {
    assert.ok(shared.includes(`\`${s}\``), `skill ${s} is missing from law/AGENTS.shared.md`);
  }
});

// 4. sync.sh and sync.ps1 stamp parity + live sync/prune/preserve test
check('bin/sync.sh and bin/sync.ps1 share identical provenance stamp format', () => {
  const sh = read('bin/sync.sh');
  const ps = read('bin/sync.ps1');
  const tail = 'Do not edit here: edit upstream and re-run bin/sync -->';
  assert.ok(sh.includes(tail), 'sync.sh stamp tail mismatch');
  assert.ok(ps.includes(tail), 'sync.ps1 stamp tail mismatch');
});

check('bin/sync vendors, stamps, prunes stale files, and preserves project prose', () => {
  const tmp = mkdtempSync(path.join(os.tmpdir(), 'agents-verify-'));
  try {
    // Seed a stale vendored instruction, a stale vendored skill, and a project-owned instruction
    mkdirSync(path.join(tmp, '.github/instructions'), { recursive: true });
    mkdirSync(path.join(tmp, '.agents/skills/retired-skill'), { recursive: true });
    writeFileSync(
      path.join(tmp, '.github/instructions/old.instructions.md'),
      '<!-- vendored from fuzzifikation/agents @ 0000000, synced 2025-01-01. Do not edit here: edit upstream and re-run bin/sync -->\nold\n',
    );
    writeFileSync(
      path.join(tmp, '.github/instructions/custom.instructions.md'),
      '# Project-owned rule\n',
    );
    writeFileSync(
      path.join(tmp, '.agents/skills/retired-skill/SKILL.md'),
      '<!-- vendored from fuzzifikation/agents @ 0000000, synced 2025-01-01. Do not edit here: edit upstream and re-run bin/sync -->\nold\n',
    );

    const runSync = (extraArgs) => {
      if (process.platform === 'win32') {
        const ps = existsSync('C:\\Program Files\\PowerShell\\7\\pwsh.exe')
          ? 'C:\\Program Files\\PowerShell\\7\\pwsh.exe'
          : 'powershell.exe';
        execFileSync(ps, ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(ROOT, 'bin/sync.ps1'), ...extraArgs, tmp], {
          stdio: 'pipe',
        });
      } else {
        execFileSync('sh', [path.join(ROOT, 'bin/sync.sh'), ...extraArgs, tmp], { stdio: 'pipe' });
      }
    };

    const flags = process.platform === 'win32'
      ? ['-Init', '-Agents', '-Force']
      : ['--init', '--agents', '--force'];
    runSync(flags);

    assert.ok(!existsSync(path.join(tmp, '.github/instructions/old.instructions.md')), 'stale vendored instruction was not pruned');
    assert.ok(!existsSync(path.join(tmp, '.agents/skills/retired-skill/SKILL.md')), 'stale vendored skill was not pruned');
    assert.ok(existsSync(path.join(tmp, '.github/instructions/custom.instructions.md')), 'project-owned instruction was wrongly deleted');
    assert.ok(existsSync(path.join(tmp, '.github/instructions/working-principles.instructions.md')), 'missing vendored working-principles');
    assert.ok(existsSync(path.join(tmp, '.github/agents/structural-review.agent.md')), 'missing vendored agent');
    assert.ok(existsSync(path.join(tmp, '.github/agents/structural-review-assets/analyze.mjs')), 'missing vendored analyze.mjs');
    assert.ok(existsSync(path.join(tmp, '.agents/skills/static-review/SKILL.md')), 'missing vendored static-review skill');

    const agentsMdPath = path.join(tmp, 'AGENTS.md');
    const customNote = '\n## Custom Project Note\nKeep this line intact.\n';
    writeFileSync(agentsMdPath, readFileSync(agentsMdPath, 'utf8') + customNote);
    runSync(process.platform === 'win32' ? ['-Force'] : ['--force']);
    const after = readFileSync(agentsMdPath, 'utf8');
    assert.ok(after.includes('Keep this line intact.'), 're-sync clobbered project prose outside managed block');
    assert.ok(after.includes('<!-- agents:begin @ '), 'managed block missing stamp');
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

// 5. analyze.mjs determinism and graph math checks
check('analyze.mjs is byte-deterministic and reports expected graph findings', () => {
  const tmp = mkdtempSync(path.join(os.tmpdir(), 'agents-analyze-'));
  try {
    const graph = {
      meta: { extractor: 'test', project: 'fixture', stats: { call: 6, unresolved: 0 } },
      nodes: [
        { id: 'src/a.ts::entry', file: 'src/a.ts', name: 'entry', line: 1 },
        { id: 'src/a.ts::helper', file: 'src/a.ts', name: 'helper', line: 10 },
        { id: 'src/b.ts::ping', file: 'src/b.ts', name: 'ping', line: 1 },
        { id: 'src/c.ts::pong', file: 'src/c.ts', name: 'pong', line: 1 },
        { id: 'src/orphan.ts::alone', file: 'src/orphan.ts', name: 'alone', line: 1 },
      ],
      calls: [
        { from: 'src/a.ts::entry', to: 'src/b.ts::ping', w: 1 },
        { from: 'src/b.ts::ping', to: 'src/c.ts::pong', w: 1 },
        { from: 'src/c.ts::pong', to: 'src/b.ts::ping', w: 1 },
        { from: 'src/b.ts::ping', to: 'src/a.ts::helper', w: 3 },
      ],
      patches: [],
      files: [
        { path: 'src/a.ts', fns: 2, mutable: false },
        { path: 'src/b.ts', fns: 1, mutable: false },
        { path: 'src/c.ts', fns: 1, mutable: false },
        { path: 'src/orphan.ts', fns: 1, mutable: false },
      ],
    };
    const gPath = path.join(tmp, 'graph.json');
    const wPath = path.join(tmp, 'waivers.json');
    writeFileSync(gPath, JSON.stringify(graph));
    writeFileSync(wPath, JSON.stringify({ keep: { 'src/a.ts::entry': 'ENTRY wiring' } }));

    const run = () => execFileSync(
      process.execPath,
      [path.join(ROOT, 'agents/structural-review-assets/analyze.mjs'), `--graph=${gPath}`, `--waivers=${wPath}`, '--tsv'],
      { encoding: 'utf8' },
    );
    const r1 = run();
    const r2 = run();
    assert.equal(r1, r2, 'analyze.mjs output is not byte-deterministic');
    assert.ok(r1.includes('ZERO_CALLER\tsrc/orphan.ts::alone'), 'missing ZERO_CALLER for orphan');
    assert.ok(r1.includes('WAIVED\tsrc/a.ts::entry\tkeep\tENTRY wiring'), 'missing WAIVED entry');
    assert.ok(r1.includes('SINGLE_CALLER\tsrc/a.ts::helper\tcaller=src/b.ts::ping'), 'missing SINGLE_CALLER');
    assert.ok(r1.includes('MOVE_GAIN\tsrc/a.ts::helper\t0\textFiles=1\tsrc/b.ts=3'), 'missing MOVE_GAIN');
    assert.ok(r1.includes('SCC_CROSS\tsrc/b.ts,src/c.ts\t2'), 'missing SCC_CROSS');
    assert.ok(r1.includes('MODULE_CYCLE\tsrc/a.ts,src/b.ts,src/c.ts'), 'missing MODULE_CYCLE');
    assert.ok(r1.includes('MODULE_ORPHAN\tsrc/orphan.ts'), 'missing MODULE_ORPHAN');
    assert.ok(r1.includes('TIER\tA\t'), 'expected Tier A');
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

if (!process.exitCode) {
  console.log(`\nall ${passed} checks passed.`);
}
