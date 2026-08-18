# Architectural Decision Log

Significant decisions and the reasoning behind them. Future-you will thank present-you for writing these down.

> **Scanning first?** See [memory/index.md](index.md) for a scannable list of all entries across patterns, antipatterns, and decisions.

<!-- 
FORMAT FOR NEW ENTRIES (lightweight ADR):

## ADR-[NNN]: [Decision Title]
**Date:** [YYYY-MM-DD]  
**Project:** [Project name]  
**Status:** [Accepted / Superseded by ADR-NNN / Deprecated]

### Context
[What situation required a decision?]

### Options Considered
1. **[Option A]** — [Brief description, pros, cons]
2. **[Option B]** — [Brief description, pros, cons]

### Decision
[Which option was chosen and why]

### Consequences
[What are the downstream effects of this decision? What becomes easier? What becomes harder?]
-->

---

## ADR-001: Consulting Platform as Separate Repo, Not Part of french-toast
**Date:** 2026-04-07  
**Project:** french-toast  
**Status:** Accepted

### Context
While building the Brand Expert agent (v0.1.1), planning expanded into a full consulting operating system — SOW interpretation, engagement management, content delivery, roadmap dashboards. The question became: do these consulting-specific agents live in french-toast, or in a project bootstrapped from it?

### Options Considered
1. **Everything in french-toast** — Tier 2 consulting agents join the template alongside Tier 1 build agents. Every repo bootstrapped from french-toast gets the full consulting toolkit.
2. **Separate repo bootstrapped from french-toast** — french-toast stays a general-purpose build accelerator. The consulting platform is its first real project, with consulting-specific agents, data model, and UI built there.

### Decision
Option 2. French-toast is a template. The consulting platform is a product. Mixing them means the next person who bootstraps a SaaS app or mobile project inherits Consultant, Client, and Engagement Manager agents that make no sense for their context.

### Consequences
- French-toast remains domain-agnostic. Only agents/skills that benefit *any* project belong here (Brand Expert qualifies — any project with UI benefits from brand capture).
- The consulting platform becomes french-toast's first real project and validates whether the bootstrap workflow, agent template, and learning loop actually work.
- General-purpose improvements discovered during the consulting project should be contributed back to french-toast via `CONTRIBUTING.md`.
- A `STARTUP.md` file was created to carry the consulting platform's architecture, agent roster, and key decisions into the new repo.

---

## ADR-002: Enforce Post-Task Retrospective via Claude Code Stop Hook, Not Discipline
**Date:** 2026-04-16
**Project:** french-toast
**Status:** Accepted

### Context
The post-task retrospective in `hooks/post-task.md` compounds in value over time — it's how patterns, antipatterns, and decisions actually get captured instead of being forgotten. But it was documented as "run through this file after a significant task," which meant it depended on Claude (or the human) remembering to do it. Easy to skip. A comparison with ruflo's hooks system surfaced the gap: the accelerator had the *content* of a retrospective discipline but no *enforcement* mechanism.

### Options Considered
1. **Leave as discipline, rely on CLAUDE.md + memory to remind Claude.** Zero infrastructure. Continues to be easy to skip.
2. **PostToolUse hook that prompts after code-writing tools.** Fires on every Edit/Write — noisy, and fires mid-task, not at-end-of-task.
3. **Stop hook, gated on `git status` being dirty.** Fires once at end-of-turn. If no code changed, silent. If changes exist, blocks stop and reminds Claude to run the retrospective.

### Decision
Option 3. A `Stop` hook at `hooks/stop-retrospective.sh`, wired in `.claude/settings.json`, exits 2 with a reminder when `git status --porcelain` shows uncommitted changes. Escape hatch: `SKIP_RETROSPECTIVE=1` environment variable, plus `stop_hook_active` check to prevent infinite loops.

### Consequences
- A repeated discipline moves from "Claude remembers" to "harness enforces." Lower reliance on prompt-level discipline, which is the right direction for anything that's easy to skip.
- Establishes a precedent: other recurring disciplines (pre-commit review of `hooks/pre-commit.md`, agent-phase announcements) may be worth moving to hooks too, on a case-by-case basis. Don't automate everything — automate what's proven to drift.
- Adds `.claude/settings.json` and a shell script as new infrastructure in the template. Any project bootstrapped from french-toast inherits the hook, which is the intended behavior.
- Latency cost: one `git status` call at end-of-turn. Negligible, but the hook must stay fast — no LLM calls, no network, no state.
- Not adopted: ruflo's general hook framework or MCP-based enforcement. Claude Code's native hooks already give us what we need without new dependencies.

---

## ADR-003: Enforce Production Readiness via PreToolUse Hook Gated on `main`
**Date:** 2026-04-17
**Project:** french-toast
**Status:** Accepted

### Context
ADR-002 added a `Stop` hook to enforce the post-task retrospective. After adding the production-readiness skill (`skills/production-readiness/SKILL.md`) and wiring it into the Reviewer and `hooks/pre-commit.md`, the same asymmetry re-emerged: the pre-main production-readiness pass was written but relied on Claude reading the markdown checklist and remembering. The discipline was documented, not enforced — the exact gap ADR-002 was meant to address on the other boundary.

### Options Considered
1. **Leave as discipline, rely on CLAUDE.md + pre-commit.md to remind Claude.** Zero infrastructure. Same drift pattern ADR-002 solved for retrospective.
2. **Git pre-commit hook (shell-level, `.git/hooks/pre-commit`).** Outside the Claude Code harness; would enforce for human commits too, but doesn't integrate with Claude's turn-level awareness and requires per-clone install.
3. **Claude Code `PreToolUse` hook matched on Bash.** Fires before Claude runs any Bash call, parses the command, blocks with exit 2 when the command is `git commit` and the current branch is `main`.

### Decision
Option 3. A `PreToolUse` hook at `hooks/pre-commit-main.sh`, wired in `.claude/settings.json` with `matcher: "Bash"`, parses the tool input with `python3`, matches `git commit` via word-boundary regex, and checks `git branch --show-current`. Exits 2 with a reminder when the branch is `main`.

Two-tier escape hatch (revised twice during dogfooding):
- **Commit-message trailer** (`Prod-Check: done` on its own line, trailer-style alongside `Co-Authored-By`). Hook parses the command string and bypasses when the trailer is present. Single call, no separate setup. Superseded the earlier marker-file approach (`.claude/.prod-check-done`) which required two Bash calls and felt cognitively clunky in real use. The trailer is visible in git history but in a region people already ignore.
- **`SKIP_PRODUCTION_READINESS=1`** — operator-level bypass. Must be set in Claude Code's launch environment; does not propagate from a Bash tool call's env into the hook's subprocess.

### Consequences
- Symmetry with ADR-002: both end-of-task disciplines (retrospection, production-readiness) are now enforced at their respective boundaries (session stop, main-bound commit). Future recurring disciplines can follow the same pattern — write the markdown, then wire the hook.
- Noise tradeoff: the hook fires on every commit-to-main, which can feel repetitive during rapid iteration. Mitigated by the session-level env-var bypass for genuinely non-applicable changes (docs, metadata).
- Branch hardcoded to `main` for v1. Configurability (a `protectedBranches` list in settings) is deferred until a concrete project has a second protected branch — premature otherwise.
- Only matches `git commit`. Does not catch `git merge`, `git push origin main`, or `gh pr merge`. Acceptable for a mostly-solo, mostly-direct-commit workflow; extend only if a real case surfaces.
- Uses `python3` for JSON parsing rather than `jq`. Python3 is present on macOS by default; `jq` is not. Avoids adding an external dependency to the template.
- Establishes the pattern for future PreToolUse enforcement: parse input in Python, decide in a single block, exit 2 with an actionable reminder. The next enforcement hook can be drafted from this skeleton.
- Dogfooding lesson captured: a `PreToolUse` hook runs in Claude Code's own subprocess, not in the tool's child shell. Env vars set inline by Claude (e.g., `FOO=1 bash -c "..."`) apply to the tool's process but do **not** reach the hook. Any per-turn escape mechanism must be something the hook can read from the filesystem or stdin — marker file, commit-message sentinel, etc. The env-var escape is still useful, but as a per-session operator switch, not a per-commit Claude switch. This constraint applies to all future PreToolUse hooks.
- Second dogfooding lesson: the hook fires **before** the Bash command executes, so chaining `touch marker && git commit ...` into a single call fails — the hook runs while the marker still doesn't exist. The marker must be created in a separate, prior Bash call. The hook's error message was corrected to reflect this. Generalization: any PreToolUse escape-by-filesystem-side-effect requires state to already be in place when the hook fires — it cannot be established by the same command the hook is gating.
- Third dogfooding lesson (in-use ergonomics): even with the two-call marker protocol working correctly, it felt cognitively clunky in real use — every commit required a preceding setup call. Replaced with a commit-message trailer sentinel (`Prod-Check: done`) that the hook parses directly from the command string. The trailer is embedded in state the hook can already see (the `tool_input.command` passed on stdin), so no prior setup is needed. Generalization: prefer escapes that live inside the data the hook already receives, not escapes that require prior side-effects. Operator-level bypasses still need the env-var mechanism (because that precedes Claude Code itself), but Claude-level per-turn escapes should live in the tool call's own payload when possible.

---

## ADR-004: Skills as Native Claude Code Skills (`.claude/skills/`)

### Status
Accepted (2026-06-09). Unreleased.

### Context
Skills were authored as `skills/<name>/SKILL.md` with a `# Skill:` H1 and reached via the discipline "check `skills/index.md` before acting." That is the same drift-prone reliance-on-Claude-remembering that ADR-002/003 removed on other boundaries — the productization-pitches engagement already logged an instance where the skill-consultation step was silently skipped while the output still looked fine. Claude Code now ships **native skill discovery**: a `SKILL.md` under `.claude/skills/` with YAML frontmatter (`name` + `description`) is auto-surfaced by matching the `description` against the task, with no dependence on an agent reading a registry. The framework's skills were already SKILL.md-shaped with progressive-disclosure sibling files — 90% of the way to native — but sat in the wrong location with no frontmatter.

### Options Considered
1. **Frontmatter in place; keep `/skills/` canonical; symlink into `.claude/skills/`.** Near-zero reference churn. But native discovery via symlinks is undocumented behavior that may not survive a template clone / zip-download — fragile for a repo whose entire purpose is to be cloned.
2. **Keep `/skills/` canonical and maintain native copies under `.claude/skills/`.** Copies drift; two sources of truth is exactly the failure mode the framework warns about elsewhere.
3. **Move canonical to `.claude/skills/<name>/SKILL.md`, add frontmatter, update operative references.** Most churn (~30 references, link-depth fixes), but a single robust source of truth that works for every clone.

### Decision
Option 3. Operator chose the native-canonical move explicitly over the lower-churn symlink path, prioritizing robustness-for-clones over visibility of `/skills/` as a top-level surface. The five skills moved via `git mv` (history preserved); each `SKILL.md` gained `name`/`description` frontmatter written with concrete "Use when…" triggers; `skills/index.md` → `.claude/skills/README.md` (rewritten for the native model) and `skills/_template.md` → `.claude/skills/_template.md` (now models the frontmatter). Auto-discovery is **additive** — deliberate agent consultation via the README still works.

### Consequences
- **Belt-and-suspenders discovery.** A skill now surfaces by relevance (frontmatter `description`) *and* by deliberate consultation. The weakest link (an agent forgetting the index) no longer gates skill use.
- **Description quality is now load-bearing.** A vague `description` means the skill never auto-surfaces. The authoring guide was updated to require concrete trigger phrasing. Caveat: discovery quality is **unverified empirically** — native skills are only re-scanned at session start, so this session could not exercise them; verify after reload.
- **Discovery scans only `<subfolder>/SKILL.md`.** `README.md` and `_template.md` are kept at the `.claude/skills/` root precisely so they are *not* picked up as live skills. Any future loose file there must stay out of a `SKILL.md` slot.
- **Known debt, accepted deliberately:** historical records (prior CHANGELOG entries, the two engagement journals, this ADR log's earlier `skills/production-readiness/...` mention) retain stale `skills/` paths. They are point-in-time records of where things *were*; rewriting them would falsify history. Only operative references were updated.
- **Reusable migration mechanics — applies directly to the next native migration (agents → native subagents, the `.claude/agents/` hybrid):**
  - `git mv` to preserve history; never delete-and-recreate.
  - **Split references into operative (rewrite) vs historical (leave).** Instructions, routing, profiles, READMEs, hooks = operative. Changelogs, journals, ADR narrative = historical point-in-time.
  - **Watch relative-link depth.** Files moved one directory deeper need every `../../` bumped (here `../../` → `../../../` in expert-interview).
  - **A naive path `s/skills/\/.claude\/skills\//` self-matches** and yields `.claude/.claude/skills/`. Use a negative-lookbehind (`(?<!\.claude/)`), then fix any renames (`index.md` → `README.md`) in a second pass.
- **Sets the template for native-primitive adoption generally:** the accelerator's hand-rolled markdown layers (skills done; agents next) migrate to native Claude Code primitives where the primitive removes a discipline-reliance, keeping the rich prose profile as doctrine and the native artifact as the execution/discovery unit.

---

## ADR-005: Native Subagent Execution Units for Fan-Out Phases

### Status
Accepted (2026-06-09). Unreleased. Builds on ADR-004 (same doctrine-vs-execution-unit split, applied to agents).

### Context
The pipeline runs as inline personas in a single context — correct for the sequential spine (Planner → Architect → Implementer → Tester, plus Debugger/Versioner/Deployer), where each handoff depends on accumulated context flowing forward. But two phases are naturally *fan-out*: the Reviewer across independent lenses, the Researcher across independent investigation domains. `agents/index.md` already documented this "Parallel Fan-Out Within a Phase" pattern but had no concrete native artifacts — it relied on ad-hoc Agent calls. Claude Code native subagents (`.claude/agents/<name>.md`, isolated context, tool allowlist, spawned via the Agent tool) are the right vehicle for fan-out **specifically**: isolated context is a feature when the work is independent, and a bug when it must carry forward.

### Options Considered
1. **Convert all 13 agents to native subagents.** Rejected — isolated subagent contexts break the spine's forward handoffs (the "structured handoff contracts" gap in BACKLOG), and contradict the inline model that makes the pipeline coherent.
2. **One subagent file per lens/domain** (`review-correctness`, `review-security`, …). More files, more rigid, wider `description`-based auto-delegation surface. Rejected.
3. **One parameterized execution unit per fan-out phase**, told its lens/domain at call time and spawned N times in parallel. Chosen.

### Decision
Option 3, for the two clear winners only: `review-lens` (lens ∈ {correctness, security, brand, production-readiness}) and `research-domain` (domain ∈ {codebase, external, prior-memory}). Both are thin, read-only (no Edit/Write; Bash scoped to read-only verification), `model: inherit`, with `description` fields scoped to discourage auto-delegation. The `agents/` profile stays the doctrine and gained a "Parallel Execution" section telling the phase to spawn its unit and synthesize. Debugger and Brand Expert are documented as candidate follow-on units — built only when a real case makes the value concrete (no speculative units).

### Consequences
- **Doctrine ↔ execution split, mirroring ADR-004.** `agents/*.md` = how the role thinks (the judgment: which lenses apply, how to synthesize); `.claude/agents/*.md` = one bounded pass. Sync risk: the lens/domain list lives in two places — keep them identical (checked at build time this session).
- **Synthesis stays the orchestrator's job.** Units return raw fragments; the phase deduplicates, resolves conflicts, re-ranks. "Concatenation is not a review / not a briefing" is stated in both profiles.
- **Auto-delegation mitigated, not eliminated — and the mitigation is inherently soft.** Native subagents can fire on `description` match. Mitigations: descriptions explicitly say "invoked explicitly… not general-purpose… do not auto-delegate," and read-only toolsets cap blast radius. Preserves the "explicit routing is auditable" value (BACKLOG rejects emergent routing). **Confirmed against current Claude Code docs (2026-06-09): there is no native switch to hard-disable subagent auto-delegation** — skills have `disable-model-invocation`, subagents have no equivalent. The scoped `description` is the *strongest available lever*, not a guarantee. Operative one-liners were corrected from "block auto-delegation" → "discourage" to stop over-claiming. If a unit ever auto-fires unexpectedly, tighten its description.
- **Read-only is now ENFORCED, not honor-system (upgraded 2026-06-09).** Originally Bash sat in both allowlists with only an instruction ("Bash is read-only verification; never modify the tree"); a security-lens review flagged that the prose asserted a guarantee the config didn't provide. Since command-scoped Bash is *not* honored in subagent `tools:` frontmatter (docs-confirmed — bare names only), the enforced native mechanism is a per-subagent `PreToolUse` Bash hook. Added `hooks/readonly-bash-guard.py` (wired into both units' frontmatter) which blocks (exit 2) tree-mutating commands, package installs, outbound shell channels (curl/wget/ssh — sanctioned web access is via WebFetch/WebSearch), and redirection to real files; read-only verification (git show/diff/log, grep, tests) passes. **Honest scope: a denylist, not a sandbox** — an interpreter (`python -c`) could still mutate; that residual is accepted, not closed. 27-case test suite green at authoring.
- **Spine untouched; the hybrid is additive.** No change to Planner/Architect/Implementer/Tester/Debugger/Versioner/Deployer execution.
- **Verification debt DISCHARGED 2026-06-09.** A self-referential fan-out test exercised both layers post-reload: skill auto-discovery confirmed (all five registered by `description` at session start), and both units spawned in parallel via `subagent_type` (`research-domain` ×3 domains, `review-lens` ×3 lenses) against commit 470a26a, each honoring its single-scope contract and returning synthesizable fragments. The test itself surfaced the two real findings above (soft auto-delegation, honor-system Bash) — fan-out demonstrably produces signal, not just plumbing. Wiring proven; the units work.