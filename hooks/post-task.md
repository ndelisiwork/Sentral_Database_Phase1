# Post-Task Retrospective

Run through these prompts after completing a significant task (feature, bugfix, refactoring session). Takes 5 minutes. Compounds over months.

## Enforcement

This retrospective is enforced by a Claude Code `Stop` hook — `hooks/stop-retrospective.sh`, wired up in `.claude/settings.json`. The hook fires at end-of-turn and blocks the stop if `git status` shows uncommitted changes, reminding Claude to work through this file.

To disable for a session, set `SKIP_RETROSPECTIVE=1` in **Claude Code's launch environment** (before the session starts). Setting it inside a Bash tool call during a turn does not reach the hook's subprocess. Unlike the pre-commit gate, the retrospective has no Claude-controlled per-turn escape today — this is intentional; retrospection should be cheap to run and expensive to skip.

## Quick Capture

1. **Did anything surprise you?** (harder than expected, easier than expected, unexpected dependency)
2. **Did you deviate from the plan?** If so, was the plan wrong or did you discover something new?
3. **Did you write code you've written before?** If so, is this a candidate for a new skill or utility?
4. **Did you hit a wall and change approach?** What signal told you the first approach wasn't working?
5. **Would the Reviewer agent flag anything you left in?** If so, fix it now or log it as known debt.

## Memory Updates

Based on your answers above, should any of these be updated?

- [ ] `memory/patterns.md` — New pattern worth reusing?
- [ ] `memory/antipatterns.md` — New mistake worth avoiding?
- [ ] `memory/decisions.md` — Significant decision worth recording?
- [ ] `memory/index.md` — If you added any of the above, add a scannable one-liner with tags to the index. Updating the source file without the index creates silent drift.
- [ ] `.claude/skills/` — New skill to extract, or existing skill to update?
- [ ] `agents/` — Should an agent profile be refined based on how it performed?

## Rule of Thumb

If you'd tell a teammate about it over coffee, it's worth writing down.