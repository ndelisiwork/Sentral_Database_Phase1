# Pre-Commit Checklist

Review before every commit. This takes 60 seconds and prevents hours of debugging.

## Enforcement

Commits to `main` are gated by a Claude Code `PreToolUse` hook — `hooks/pre-commit-main.sh`, wired up in `.claude/settings.json`. The hook fires before any Bash call that contains `git commit`, detects whether the current branch is `main`, and blocks the commit with a reminder to run the production-readiness pass (see [`.claude/skills/production-readiness/SKILL.md`](../.claude/skills/production-readiness/SKILL.md)). Commits on feature branches are not gated.

Two-tier escape hatch:
- **Commit-message trailer (Claude-level, per-commit).** After running the pass, include `Prod-Check: done` on its own line in the commit message (trailer-style, alongside `Co-Authored-By`). The hook parses the command string and bypasses. Single call — no separate setup command needed. Each commit requires its own trailer; the gate re-evaluates every diff.
- **`SKIP_PRODUCTION_READINESS=1` (operator-level, per-session).** Must be set in Claude Code's own environment **before launch**. Setting it inside a Bash tool call does not propagate to the hook's subprocess.

## Must Pass

- [ ] Code compiles / runs without errors
- [ ] All existing tests still pass
- [ ] New code has tests for its core behavior
- [ ] No secrets, API keys, or credentials in the diff
- [ ] No `console.log` / `print` debugging statements left in
- [ ] No commented-out code (delete it — git remembers)
- [ ] Error cases return meaningful messages, not silent failures
- [ ] Gut check: would a staff engineer approve this diff?

## Should Check

- [ ] Names are clear — could someone unfamiliar with the codebase understand what each function/variable does?
- [ ] No TODOs without a corresponding issue or ticket reference
- [ ] Changes are scoped — this commit does one logical thing
- [ ] Commit message follows conventional commit format

## For Architecture-Significant Changes

- [ ] Decision logged in `memory/decisions.md`
- [ ] Checked `memory/antipatterns.md` — are we repeating a known mistake?
- [ ] API contracts or data models documented/updated

## When Shipping to `main`

The checks above catch hygiene issues. When code is about to merge into `main`, add a production readiness pass to catch the failure mode where code *looks* complete but isn't — stubs in production paths, tautology assertions, mocked adapters, silently-swallowed errors, flag-gated incompleteness.

Consult `.claude/skills/production-readiness/SKILL.md` for the full checklist. Expected output is tiered:

- [ ] **No Blockers** — stubs claiming to be real, tests that assert nothing, mock returns in production code, error handlers that mask failures, hardcoded responses in live handlers. These are MUST FIX.
- [ ] **Acknowledgments resolved or ticketed** — feature flags gating incomplete work and similar patterns are only acceptable with an owner and a removal plan.

For vibe-coded work, the `main` boundary is the production boundary. This pass runs here.