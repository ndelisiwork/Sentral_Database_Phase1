# Engagement: engagement-context-layer-build

**Started:** 2026-05-07
**Status:** Complete — engagement shipped 2026-05-07. Final commits: `cb96c5f` (context layer + journal nudge), `cfc8e7a` (expert-interview skill + context/interviews/).
**Source brief:** v2 brief (deleted in cleanup; preserved in git history at commit `c71fbe9`).
**Manual charter:** Manual charter (deleted in cleanup; preserved in git history at commit `c92fc5d`).

## What this is

The engagement that builds the engagement-context layer. Heavy meta — the dogfood reshaped what was being built.

## What was originally planned

Per the v2 brief: a charter mechanism, panel-as-required-step, four new skills (charter / stakeholder / expert-interview / bootstrap), agent-profile fan-out across 14 profiles, hook gates, kill-criteria invariant. Three gaps named: stakeholder persistence, direction-integrity north star, SME-interview codification.

## What actually got built

**Just this directory and a nudge in [hooks/stop-retrospective.sh](../../hooks/stop-retrospective.sh).** The bloat collapsed when the operator named *"engagement"* as a primitive the v2 brief had silently introduced between *task* and *project*. Once that primitive was spelled out, most of the proposed mechanisms had no scope.

Re-evaluating the original three gaps with cold eyes:

- **Gap #1 (stakeholder persistence).** Reframed by the operator as something different: not *"store client context"* (privacy boundary, gitignored, structured capture) but *"track HOW the tool is being used"* (checked-in usage telemetry). Different artifact entirely. That's what this directory is.
- **Gap #2 (direction-integrity north star).** Dropped. The per-task pipeline already provides per-task direction integrity. Engagement-level drift is theoretical — no observed bite.
- **Gap #3 (SME-interview codification).** Deferred. Could become a `skills/expert-interview/` skill later, separate, smaller. Not part of this engagement.

## What worked

- **K1 kill criterion fired exactly as designed.** The criterion ("if the charter mechanism creates more friction than enablement, stop and design a discovery-mode escape") triggered on the first dogfood. The kill-criteria invariant earned its keep on its first real test.
- **Bloat collapse on a single name.** Once "engagement" was named as a smuggled primitive, the scope reduction was immediate and large — from 7 sequencing items to 1.
- **Memory promotions during the v1→v2 review pass** (committed `c71fbe9`) all stand. Those captured real lessons, even though the feature they belonged to didn't ship.

## What didn't work

- **Cumulative synthesis bloat.** I (Claude) applied the framework's constructive-friction pattern at every step without checking aggregate friction. Locally rigorous, globally bloated. Each pushback was defensible; the cumulative effect was eight turns of process before any building.
- **The advisor-panel ceremony for an internal meta-engagement** produced sharp concerns at high token cost and high operator-attention cost. For internal meta-work with no industry lens, the panel's value/cost ratio was poor.
- **The 5-slot charter structure assumed the operator could fill every slot at engagement start.** For meta-engagements (build capability rather than deliver value to a stakeholder), several slots don't fit cleanly — slot 5 was dropped, slot 2 deferred, slot 3 needed tiering.

## Surprises

- **Constructive friction can self-defeat at the engagement level** even while working at the unit level. *"Friction is the feature"* is true at the unit level and false at aggregate if the units stack uncritically.
- **The operator was the kill-criteria sensor, not the kill-criteria reviewer.** The K1 trigger came from operator fatigue (*"we've lost the plot"*), not from formal observation. Worth remembering: operator self-fatigue is a valid kill signal, perhaps the most reliable one.
- **Naming a smuggled primitive immediately collapses scope.** The v2 brief introduced "engagement" between task and project without flagging it as a level addition. Heavy artifact-load makes level-shifts easy to miss; spelling out the primitive surfaces it.

## Memory updates triggered

Already committed (v1→v2 brief review pass, `c71fbe9`):
- [memory/patterns.md](../../memory/patterns.md): *Brief-Review-Before-Planner-Intake*
- [memory/antipatterns.md](../../memory/antipatterns.md): *Privacy via Single .gitignore Line on Checked-In Directory*
- [memory/antipatterns.md](../../memory/antipatterns.md): *Hook Named After Logical Phase Instead of Tool Event*
- First entry under [memory/project-retrospectives/](../../memory/project-retrospectives/)

Candidates from this engagement (await second instance before promotion to memory/):
- *Cumulative Synthesis Bloat* — applying constructive-friction at every step without aggregate-friction check. Antipattern shape.
- *Smuggling a New Primitive Without Naming It* — introducing a new abstraction layer (here: "engagement" between task and project) without flagging the level addition. Antipattern shape.
- *Operator Self-Fatigue as a Kill Signal* — operator's *"we've lost the plot"* is the K1 trigger, not just a pacing complaint. Pattern shape, generalizes the kill-criteria mechanism.

## What's next

- Continue using the accelerator on whatever's actually in front of you. Append to this journal as you go.
- ~~The deferred `skills/expert-interview/` work waits for a real instance where it would help.~~ *Update 2026-05-07: scope re-extended to include `skills/expert-interview/` plus a `context/interviews/` persistence subdir. The interview workflow is genuinely a pattern→skill graduation the framework supports cleanly, and it's small. Built without re-running the full pipeline; substantive critique inline (per the auto-memory feedback on cumulative friction). See `skills/expert-interview/SKILL.md` and `context/interviews/_template.md`.*
- At a future retrospective: consolidate this journal into a [memory/project-retrospectives/](../../memory/project-retrospectives/) entry; promote the candidate antipatterns/patterns above if they show up again.
