# Accelerator Backlog

Forward-looking ideas for evolving the accelerator itself. Not a commitment — a parking lot for things worth considering. When an item graduates to active work, move it out of here and into the appropriate place (agent profile, hook, decision log, etc.).

Organize by theme, not by date. When adding an item, include the source of the idea and what problem it would solve — "why it's here" ages better than "when it was added."

---

## Agent system

### Structured handoff contracts between agents
**Source:** Comparison with ruflo's stream-JSON chaining (2026-04).
**Problem:** Handoffs between agents are implicit through conversation. Quality at phase boundaries depends on Claude remembering the right thing. An output schema per agent (e.g., Planner's acceptance criteria in a fixed format both Architect and Tester consume) would make handoffs verifiable.
**Tradeoff:** Adds ceremony. Markdown agent profiles stay human-readable; structured handoffs need their own convention without turning the accelerator into a runtime.
**Status:** Deferred — worth prototyping on one handoff (Planner → Architect) before committing system-wide.

## Skills & methodologies (ruflo catalog, 2026-04)

Candidates surfaced from a ruflo skill audit but deferred for specific reasons. Revisit when the triggering condition is met.

### Pseudocode handoff phase (from SPARC)
**Problem:** Architect → Implementer handoff jumps from design to code. A lightweight algorithm sketch between the two could catch logic errors earlier and cheaper.
**Deferral reason:** Needs a design conversation before adopting. Could be an optional artifact in Architect's output rather than a new phase.
**Revisit when:** A project has an Architect→Implementer handoff that produces a logic bug the pseudocode step would have caught.

### TDD London persona as Tester skill
**Problem:** Tester is methodology-agnostic. London (mock-first, outside-in) vs. Detroit (state-based, inside-out) TDD are distinct mindsets.
**Deferral reason:** No project has yet hit a case where the choice between them mattered.
**Revisit when:** A project needs testing guidance beyond what the current Tester provides.

### Tiered truth thresholds for pre-commit
**Problem:** `hooks/pre-commit.md` is a single standard; a prototype and a production project have different tolerances.
**Deferral reason:** Need to first audit what `hooks/pre-commit.md` already enforces before layering.
**Revisit when:** A project needs a relaxed or stricter pre-commit gate than the default.

### CLAUDE.md archetype library
**Problem:** A solo TDD project and an enterprise microservices project want different CLAUDE.md scaffolds.
**Deferral reason:** Premature with one real project in flight. Value emerges at 3+ distinct archetypes.
**Revisit when:** Bootstrapping a third project reveals the single template doesn't fit.

### MLE-STAR workflow
**Problem:** ML engineering has a distinct workflow (SOTA search → baseline → ablation → ensemble).
**Deferral reason:** Accelerator has never built an ML system.
**Revisit when:** An ML project is on the roadmap.

### Goal-planner / GOAP persona
**Problem:** Planner does scoping but not explicit precondition/effect modeling or adaptive replanning.
**Deferral reason:** Overengineered for current Planner needs.
**Revisit when:** A multi-dependency, vaguely-framed goal ("make this production-ready") exposes a gap in how Planner sequences work.

### Code-analyzer agent
**Problem:** Separate deep static-analysis pass.
**Deferral reason:** Overlaps heavily with Reviewer + Refactorer. Adding it would fragment responsibility without clear benefit.
**Revisit when:** Reviewer or Refactorer is consistently missing issues that a dedicated analyzer would catch.

### Repo-architect persona
**Problem:** Multi-repo structure optimization.
**Deferral reason:** Accelerator is single-repo for now.
**Revisit when:** A project spans multiple repos and needs cross-repo design decisions.

## Hook infrastructure (audit findings, 2026-04)

### Verify `stop_hook_active` bypass on the retrospective hook
**Source:** Retrospective hook audit after pre-commit-main dogfooding (2026-04-17).
**Problem:** The retrospective hook's `stop_hook_active` check exists to prevent infinite loops, but may also create an implicit bypass. If Claude ignores the reminder and stops again, the second Stop may arrive with `stop_hook_active: true`, causing the hook to exit 0 and allow the stop. If so, the retrospective gate is structurally weaker than pre-commit's gate — it can remind, but can't fully block a persistent "ignore and stop" pattern. Pre-commit is stronger because it withholds a Claude-desired outcome (the commit itself); Stop has no such lever.
**Verify by:** Crafting a test session that deliberately tries to ignore the retrospective and stop twice in a row. Observe whether the hook fires the second time or exits 0.
**If confirmed:** Options are (a) accept as a limitation of Stop hook semantics and document, (b) replace `stop_hook_active` with a different loop guard (e.g., attempt counter), (c) restructure the gate to block a Claude-desired action instead of Stop.
**Revisit when:** A project reveals the retrospective is being skipped in practice, or when doing a second audit pass on hook infrastructure.

## Skill graduations awaiting validation

Patterns currently in `memory/patterns.md` that look skill-shaped — cross-project value, opinionated, distinct from existing skills. By the accelerator's promotion ladder ([`.claude/skills/README.md`](.claude/skills/README.md)), they sit in patterns until validated across a 2nd project. Tracked here so the next project's bootstrap remembers what's queued for extraction.

### `network-surface-audit` skill (from rbe-port-manager learnings)
**Source:** rbe-port-manager v1 deploy (2026-04-28). The dashboard surfaced a Cloudflare-tunneled service bound to `*:8080`, creating an invisible LAN/tailnet bypass. Three patterns generalized from the discovery: *Network Surface Audit*, *Deployed Environment ≠ Dev Shell*, *Verify at Runtime, Not Just at Source*.
**Candidate skill scope:** Pre- and post-deploy auditing of network-reachable surfaces, focused on tunneled services. Bind addresses vs. tunnel ingress requirements, runtime probing of the live process, deployed-environment runtime drift (PATH, env, working dir).
**Promotion criteria:** Once a 2nd project applies any of the three patterns and they hold up, extract `.claude/skills/network-surface-audit/` and have the Deployer profile reference the skill instead of (or alongside) the patterns. The Reviewer should also reach for it during pre-main passes — the same audit catches "this PR widens the network surface" findings that production-readiness might miss.
**Owner agent at promotion:** Deployer (primary), Reviewer (secondary).
**Revisit when:** The next project that puts a service behind a tunnel or proxy.

## Operator surface

### "Operator coaches the accelerator" — preferences layer
**Source:** Surfaced during the engagement-context-layer-build engagement (2026-05-07). See [context/engagements/engagement-context-layer-build.md](context/engagements/engagement-context-layer-build.md).
**Problem:** There's a layer worth designing where the operator coaches the accelerator on how to work *with them*: verbosity preferences, tolerance for friction, domains the operator handles confidently vs. wants help on, signals that mean "push back harder" vs. "just execute." The cumulative-friction failure mode this engagement hit (operator fatigue from accumulated rigor) suggests this layer is real value — the framework's discipline could be tuned to the actual operator instead of generic defaults.
**Tradeoff:** Could be powerful. Could be self-defeating — operators write aspirational rather than honest answers, the accelerator calibrates to the wrong target, and the friction the framework relies on gets dialed down by the very person who needs it.
**Deferral reason:** Better answered after at least one real client engagement runs end-to-end against `context/engagements/`. By then the operator will have empirical "I wish the accelerator would..." data instead of aspirational guesses. The location of the preferences (file path, format) intentionally left unspecified — to be designed against real friction signals.
**Revisit when:** A real engagement runs end-to-end against `context/engagements/` and the operator notices a consistent pain point an operator-preference would address.

## Things to explicitly NOT adopt

These came up during the ruflo comparison and were rejected. Recorded so the reasoning doesn't have to be re-derived.

- **SQLite persistent memory.** Loses the diff-ability and human-readability that make markdown the right substrate for this framework.
- **Agent explosion (64+ agents, 314+ tools).** Directly violates the accelerator's "quality through discipline, not tool count" ethos.
- **Dynamic agent spawning / self-organizing routing.** Explicit routing in `CLAUDE.md` is auditable and discussable; emergence is not.
- **Exposing the accelerator as an MCP server.** The value is in the personas and pipeline discipline, not in being callable by other systems.
