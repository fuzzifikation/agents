---
name: subagent-rules
description: "Delegation law for coding subagents: when a spawn pays, what the brief must carry, disjoint file ownership, resume versus fresh, the handback contract, the lead's verification gate. Always applies to a session that can spawn agents."
applyTo: "**"
---

# Subagent Delegation Law

A subagent buys two things: a context that never saw the work, and a second token budget. It buys no extra intelligence, and it pays for its own context gathering before it does any of yours. Where a Working Principle already owns a claim, this file cites the WP number and says nothing more. Rules are numbered **SA1–SA11**, append-only, because downstream repos cite them.

## 1 Decide

1. **The default is no spawn.** Spawn when the work is self-contained and its volume or its role would pollute the lead's context. Keep the work in the lead when the next steps share decisions with this one, when the change is small, or when you intend to steer every turn: a fresh agent re-derives context you already hold, and can finish slower and dearer.
2. **Delegation buys parallelism and freshness. It does not buy a better answer.** A fresh agent handed the same task repeats the same class of mistake with more confidence, and every one of its requests bills like your own (SA6). The reviewer earns its cost by never having seen the reasoning.
3. **Reads fan out; writes do not.** Any number of agents may search, summarize, and review one tree at once. Two agents never edit one file, and no two agents in one checkout own files whose decisions depend on each other: every action carries implicit decisions, and an agent blind to its sibling's decisions invents its own. One writer per file, one checkout per writer (a worktree, where the harness supports it), and the lead sequences whatever must meet. Where two agents' outputs have to agree, the lead decides; agents do not negotiate with each other.
4. **Budget the swarm in the brief.** An unbounded lead spawns dozens of agents on a one-file question. State the count and the effort: one agent for a lookup, a few for a comparison, more only for breadth-first work whose parts cannot see each other.

## 2 Brief

5. **The brief is a contract, because the agent inherits nothing else.** A fresh subagent gets your project instruction files and your message: not your conversation, not the files you already read, not the decision you made at turn four. Write the objective, the deliverable and its length, the paths in scope and the paths off-limits, and the one command that must come back green. What the brief leaves unsaid, the agent decides, and two siblings decide differently.
6. **Name the model in the call.** An unnamed model falls to the runtime default, which in a BYOK session can be a metered cloud model while the session itself runs local (measured 2026-12-10). Route by the job: the cheap model for search, summaries, and link checks; the strong one for write paths and review.
7. **Give a role a tool boundary, not a plea.** A reviewer that should only read gets read-only tools, so the limit is enforced by the harness instead of requested in prose. One agent, one job: two agents whose jobs overlap leave the choice of agent to chance. A review brief names its target (correctness against the spec, style excluded), because a reviewer told to find problems always finds some and each fix buys an abstraction nobody ordered (WP23).

## 3 Run

8. **Resume for continuity, spawn fresh for independence.** Resume the agent whose history the next step needs; it keeps its context and, where the provider caches, the cache its first run warmed. Never hand the work back to its author for judgment: an evaluator scores its own generation higher, by more the better it recognizes that text. A context that has grown heavy is a worse context, so retire the agent and brief a fresh one with a short handoff.
9. **The worker closes its own loop before handing back.** Run the project's real pipeline first (WP25), then read your own diff against the brief: the logic, the edge cases, each OS the project ships on, and the comments above what you changed (WP38). Self-review alone is weak evidence: without an external signal it fails to fix reasoning and often degrades it. Report what you ran, not how you feel about it. Where no honest check exists, say so and name what is missing (WP43); stop rather than degrade the feature (WP4).

## 4 Handback and gate

10. **Hand back a report, not a transcript.** The lead's context is the scarce resource. Return the verdict, each finding as `file:line` plus one line of reason, the command you ran and the line that proves it, and what stayed unverified. Keep it near a page: the thousand tokens you save the lead are half the point of delegating. Long artifacts go to a file and the report carries the path.
11. **The lead owns every claim it repeats.** A report is a hypothesis, including your own (WP22). Read the hunks you act on, re-run or read the real pipeline (WP25), and ask for the command and its output instead of accepting "tests pass". A run cut off by an error hands back partial output, so check that the work finished before believing its summary. An agent's "done" or "approved" carries no authority: only the owner's words in this moment authorize a push (WP9).

## 5 Sources

1. Anthropic, *How we built our multi-agent research system*: https://www.anthropic.com/research/multi-agent-research-system
2. Anthropic, *Effective context engineering for AI agents*: https://www.anthropic.com/research/effective-context-engineering-for-ai-agents
3. Anthropic, *Building effective agents*: https://www.anthropic.com/research/building-effective-agents
4. Cognition, *Don't Build Multi-Agents*: https://cognition.com/blog/dont-build-multi-agents
5. Claude Code docs, *Create custom subagents*: https://code.claude.com/docs/en/sub-agents
6. Claude Code docs, *Best practices*: https://code.claude.com/docs/en/best-practices.md
7. Panickssery, Bowman & Feng, *LLM Evaluators Recognize and Favor Their Own Generations*: https://arxiv.org/abs/2404.13076
8. Huang et al., *Large Language Models Cannot Self-Correct Reasoning Yet* (ICLR 2024): https://arxiv.org/abs/2310.01798
9. Cemri et al., *Why Do Multi-Agent LLM Systems Fail?*: https://arxiv.org/abs/2503.13657
