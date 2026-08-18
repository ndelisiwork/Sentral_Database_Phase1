# Agent Registry

## Available Agents

| Agent | File | Trigger Keywords |
|-------|------|-----------------|
| Researcher | `researcher.md` | investigate, research, unknown, unfamiliar, prior art, what exists, briefing, context gathering |
| Planner | `planner.md` | scope, sequence, prioritize, acceptance criteria, what to build, MVP, increment |
| Architect | `architect.md` | design, schema, API, data model, system, architecture, plan |
| Implementer | `implementer.md` | build, implement, code, create, write, develop |
| Debugger | `debugger.md` | bug, broken, crash, doesn't work, can't reproduce, root cause, why is this happening |
| Reviewer | `reviewer.md` | review, audit, check, security, vulnerability |
| Tester | `tester.md` | test, coverage, QA, edge case, validation |
| Refactorer | `refactorer.md` | refactor, simplify, optimize, clean up, tech debt |
| Versioner | `versioner.md` | version, release, changelog, tag, semver, cut a release |
| Brand Expert | `brand-expert.md` | brand, style guide, design tokens, colors, typography, voice, brand review, brand capture |
| Data Strategist | `data-strategist.md` | data requirements, metrics, KPIs, what to measure, data gaps, capture strategy |
| Data Engineer | `data-engineer.md` | pipeline, ETL, data quality, data flow, indexing, partitioning, data lineage |
| Deployer | `deployer.md` | deploy, share, demo, tunnel, make it reachable, put it online |

## Agent Pipeline

For a typical feature, agents are invoked in this order:

```
Human → Planner → Architect → Implementer → Tester → Reviewer
```

The Planner's acceptance criteria flow downstream to both the Architect (who designs to satisfy them) and the Tester (who verifies against them independently of the implementation).

For unfamiliar work (new domain, new codebase, external system the team hasn't touched), prefix with the Researcher:

```
Human → Researcher → Planner → Architect → Implementer → Tester → Reviewer
```

The Researcher can also be invoked mid-pipeline by any agent that hits "I need more context to proceed" — the briefing returns to the requesting agent.

For bug triage:

```
Human → Debugger (diagnose) → Implementer (apply fix) → Tester (verify regression test) → Reviewer (confirm)
```

The Debugger produces diagnosis, not a fix — the Implementer applies the change, which preserves the separation that lets the Tester verify independently.

For maintenance work:

```
Reviewer (audit) → Refactorer → Tester (verify) → Reviewer (confirm)
```

For brand-sensitive features (onboarding, marketing, email templates):

```
Human → Planner → Brand Expert → Architect → Implementer → Brand Expert (review) → Tester → Reviewer
```

For brand capture / assimilation:

```
Human → Brand Expert (gather → extract → reconcile → synthesize → codify)
```

For data-intensive features (analytics, reporting, dashboards, event tracking):

```
Human → Planner → Data Strategist → Architect → Data Engineer → Implementer → Tester → Reviewer
```

### Explicit-Invocation Agents

These agents run only when the human asks. They are not part of the default pipeline.

| Agent | Invocation pattern |
|-------|--------------------|
| Versioner | "cut a release", "tag a version", "update changelog" |
| Data Strategist | "what data do we need", "what should we measure", "data requirements" |
| Data Engineer | "how should the data flow", "data pipeline", "data quality" |
| Deployer | "deploy this", "make it sharable", "I need a URL" |

## Cross-Cutting Conventions

These rules apply to every agent, regardless of role. They live here (not repeated in full in each profile) to keep agent files focused, but each agent's "How You Think" includes a pointer so Claude sees them when adopting the persona directly.

- **Consult `.claude/skills/README.md` before acting.** Skills encode validated patterns from prior projects. An agent that re-derives a solved problem is spending expensive reasoning on work the accelerator already did. Before solutioning, scan the skill registry for anything relevant to the domain you're entering.
- **Consult `memory/index.md` before acting.** Patterns, antipatterns, and decisions logged by prior sessions. The index is a scannable one-liner summary — read it first, open full entries only for the ones that match your current work. Pairs with the skills check: skills are validated; memory is hard-won-but-not-yet-graduated. Different shelf-life, complementary use.
- **Skills graduate from memory.** See [.claude/skills/README.md](../.claude/skills/README.md) for the graduation criteria. If your work surfaces a pattern that recurs across projects, log it in `memory/patterns.md` first (and update `memory/index.md`); it graduates to a skill once validated.
- **Challenge don't execute.** Every agent is expected to push back when the premise, prior agent's output, or human framing is wrong. See each agent's "How You Challenge" section for the agent-specific forms.

## Execution Patterns

Patterns for *how* agents run, orthogonal to *which* agents run. The pipelines above describe who participates; these describe how they participate.

### Parallel Fan-Out Within a Phase

For some phases, the work splits cleanly into independent sub-concerns — a Reviewer doing code + security + brand + production-readiness checks; a Researcher investigating codebase + external docs + prior retrospectives. Running these sequentially duplicates context-loading (each sub-pass re-reads the same briefing). Running them in parallel via Claude Code's Agent tool cuts wall-clock time and preserves the overall phase sequence.

**When to fan out:**
- Multiple independent checks against the same input (review lenses).
- Multiple independent investigations into the same question (briefing domains).
- Multiple candidate hypotheses worth pursuing simultaneously (debugger triage).

**When NOT to fan out:**
- Phase-to-phase handoffs — Planner → Architect needs the Planner's output; no parallelism.
- Anything where one sub-task's output informs another sub-task's input.
- Fewer than 2–3 concerns: synthesis cost exceeds parallelism benefit.

**Mechanics:**
1. The parent agent identifies the independent sub-concerns and drafts a shared briefing — the diff, the acceptance criteria, the relevant `.claude/skills/README.md` and `memory/index.md` entries.
2. The parent invokes multiple Agent tool calls in a single message (Claude Code runs them in parallel). Where a concrete execution unit exists, it spawns that `subagent_type` once per sub-concern: `review-lens` per review lens, `research-domain` per investigation domain. Each call carries the shared briefing plus its one focus (the lens, the domain).
3. The parent synthesizes the returned outputs: deduplicate findings, resolve conflicts, rank by severity, produce a unified report.

Synthesis is where fan-out earns its cost. If the parent just concatenates subagent outputs, you haven't improved over sequential — you've just distributed blame. Deduplication and conflict resolution are the parent's job.

**Doctrine vs. execution unit.** The profiles in `agents/` are *doctrine* — how each role thinks and the pipeline it sits in. The fan-out units in `.claude/agents/` (`review-lens.md`, `research-domain.md`) are thin, native, read-only workers parameterized per call that the doctrine spawns. The profile owns the judgment (which lenses apply, how to synthesize); the unit owns one bounded pass. Keep them in sync — the lens/domain list in a profile and its unit is the same list. This mirrors the skills split (human-readable registry at `.claude/skills/README.md` vs. discoverable `SKILL.md` units). Units are driven *explicitly* by the orchestrating phase, and their `description` is written to discourage auto-delegation — explicit routing stays auditable. Note this is a *soft* lever: Claude Code has no native switch to hard-disable subagent auto-delegation (unlike skills' `disable-model-invocation`), so the scoped description biases against it but cannot guarantee it. The blast radius if a unit auto-fires anyway is capped: read-only toolsets, an enforced `PreToolUse` Bash guard (`hooks/readonly-bash-guard.py`), and a "missing assignment → stop" guard in each unit.

**Agents that benefit most:**
- **Reviewer** — fan out across review lenses (correctness, security, brand, production-readiness). Execution unit: [`.claude/agents/review-lens.md`](../.claude/agents/review-lens.md).
- **Researcher** — fan out across investigation domains (codebase, external systems, prior project memory). Execution unit: [`.claude/agents/research-domain.md`](../.claude/agents/research-domain.md).
- **Debugger** — fan out across candidate root causes when the bug admits multiple hypotheses. *No dedicated unit yet — candidate follow-on; fan out with ad-hoc Agent calls, or build a `debug-hypothesis` unit when a real multi-hypothesis bug makes the case.*
- **Brand Expert** — fan out across brand sources during reconciliation. *No dedicated unit yet — candidate follow-on.*

**Agents that generally do not benefit:**
- **Planner, Architect** — a single coherent perspective is the point of the phase.
- **Implementer, Tester, Deployer, Versioner** — sequential execution is load-bearing (code before tests, tests against a specific build, release as a discrete act).

**Model context:** On current Opus (1M context) with strong subagent tool use, each fan-out unit can carry a rich briefing, so the practical cost of fan-out is low and the value threshold is wide — worth considering for any phase with 2+ genuinely independent concerns. (Stated capability-relative on purpose — don't pin this to a specific model version; those drift.)

## Adding a New Agent

1. Copy `_template.md` to `[agent-name].md`
2. Fill in all sections — leave nothing as placeholder text
3. Add a row to the table above
4. Update the routing section in the root `CLAUDE.md`