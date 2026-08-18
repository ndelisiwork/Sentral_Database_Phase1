# Engagement: native-claude-primitives

**Started:** 2026-06-09
**Status:** In progress — branch `feat/native-claude-primitives`. ADR-004 (skills) + ADR-005 (subagents) landed in commit `470a26a`; verification + hardening this session (uncommitted at time of writing).

## What this is

Migrating two hand-rolled framework layers onto native Claude Code primitives where the primitive removes a reliance-on-discipline: skills → `.claude/skills/<name>/SKILL.md` (auto-surfaced by `description`), and the Reviewer/Researcher fan-out → thin native execution units (`review-lens`, `research-domain`). The rich prose profiles stay as *doctrine*; the native artifacts are the *execution/discovery* units.

## Session: 2026-06-09 — validation + hardening

The 470a26a commit shipped with explicit, honest **verification debt**: native skills and subagents only register at session start, so the layers were "structurally correct but unproven until reload." This session was the reload.

**Validation (self-referential fan-out test).** Pointed the new machinery at the very commit that introduced it. Spawned all six units in one parallel dispatch via `subagent_type`: `research-domain` ×3 (codebase / external / prior-memory) on "are the primitives wired correctly," and `review-lens` ×3 (correctness / production-readiness / security) on the 470a26a diff.

### What worked

- **Fan-out is real, not just wired.** All six units dispatched concurrently, each honored its single-lens/single-domain scope, and all returned structured fragments in their prescribed format — synthesizable without rework. Verification debt discharged.
- **The test produced signal, not just a green check.** Three independent units (external research, production-readiness, security) converged on the same two findings below. Fan-out earned its cost: independent lenses caught what a single pass would have rationalized.
- **Skill auto-discovery confirmed** — all five surfaced by `description` at session start; `README.md`/`_template.md` correctly excluded.
- **Testing my own enforcement caught my own theater.** First cut of the Bash guard was a bash+heredoc nested in `$(...)`; a backtick and unbalanced paren in the denylist regex broke parsing so *every* invocation exited 2 — the "blocks" passed by accident. A 27-case test suite exposed it. Rewrote as a standalone Python hook; 27/27 green. Lesson reinforced: an enforcement mechanism you haven't run is itself theater.

### What the findings drove (acted on this session)

- **Auto-delegation suppression is a *soft* lever.** External research confirmed against current docs: Claude Code has **no native switch** to hard-disable subagent auto-delegation (skills have `disable-model-invocation`; subagents have nothing). The scoped `description` is the strongest available lever, not a guarantee. Corrected operative one-liners from "block auto-delegation" → "discourage"; recorded the docs finding in ADR-005 and `agents/index.md`.
- **"Read-only Bash" was honor-system prose.** Security lens flagged that the units asserted a read-only guarantee the config didn't provide (Bash in the allowlist is all-or-nothing; command scoping is not honored in subagent `tools:` frontmatter). Turned it into real enforcement: `hooks/readonly-bash-guard.py`, a per-subagent `PreToolUse` Bash hook that blocks tree mutation, installs, outbound shell channels, and file redirection. Honest scope kept explicit — a denylist, not a sandbox (an interpreter could still mutate); residual accepted and documented.

### What to watch

- **Post-reload, confirm a bare "review this" does NOT auto-fire `review-lens`** with no lens assignment. The unit fails safe (stops on missing assignment), but the soft-suppression lever is unverified under a real auto-delegation trigger. This is the one residual item from the validation set.
- The subagent-frontmatter `hooks:` block is documented (sub-agents doc) but newly relied upon here — confirm the guard actually fires inside a spawned unit on next real fan-out, not just in standalone CLI tests.

## Patterns surfaced (candidates for memory)

- **Self-referential validation** — exercise new machinery by pointing it at the change that introduced it. Cheap, and the structure (parallel fan-out + synthesis) is identical to real use.
- **Test the enforcement before trusting it** — a guard hook that hasn't been run against allow/block/edge inputs is theater; near-miss this session (false-pass on a parse error) makes the case concrete.
