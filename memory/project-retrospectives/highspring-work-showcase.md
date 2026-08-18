# Project Retrospective: highspring.work showcase + data-team surface

**Date:** 2026-07-18
**Duration:** ~6 weeks (2026-06-09 to 2026-07-18), episodic sessions
**Stack:** Astro 5 (hybrid static + SSR), Cloudflare Pages/D1/R2 target + self-hosted Node/better-sqlite3 target behind Cloudflare Tunnel, zero client JS, raw SQL migrations (no ORM), node:test

## What Was Built

An access-gated, HTML-native site with two products on one brand foundation: a case-study hub (design-token SSoT, component kit + report layer, two full-depth Falcon DD case studies, R0 no-slop publish gate) and a data-team operations surface (team directory with bios/skills, BD pipeline with attribution and lead provenance, won-work tracking with indicative margin, staffing forecast with a margin engine, server-rendered SVG charts). Dual-deploy from one source tree (ADR-007 Cloudflare / ADR-008 self-host), 219 tests, all zero-JS.

The project wraps mid-flight by design: the work rolls into a bigger vision in a successor repo. This retro is the handoff of everything the next repo should start with.

## What Went Well

- **The Reviewer fan-out earned its cost every single time.** Across T1-T6 the parallel lens units found: a non-atomic `batch()` that committed partial writes (found by *running* it after another lens reasoned it clean), a silent data-loss bug latent since T2 (edit-form dropdowns wiping inactive assignees), sub-AA contrast repeats, UI-only invariants, and untested shipping adapters. Zero of these were visible in a green build. Independent lenses + empirical verification caught what single-pass review demonstrably missed (the prod-readiness lens *wrongly cleared* the atomicity bug the correctness lens caught by executing it).
- **"Verify by render, not green build" became doctrine after one craft miss and prevented several more.** Headless-Chrome screenshots caught a document-feel regression, a navy-on-navy cascade bug, and validated every increment's live write path (curl against the real endpoint, then read the row).
- **Enforcement mechanisms tested before trusted, repeatedly paid off.** The R0 gate caught its own author dozens of times; the branch-policy guard's false-positive on compound commands was caught by adversarial testing; the WAL-copy fixture hazard was caught twice because the deploy runbook had documented it.
- **The owner's structured-question forks (AskUserQuestion at genuine decision points) kept scope honest.** Archive-vs-delete, tunnel-vs-Pages, per-user-vs-shared auth, filters' semantics: each surfaced a consequence the ask had hidden, and several times the owner supplied the key insight (the one-way inactive trap, people-first sequencing).
- **Memory compounding worked as designed.** Later increments consumed earlier lessons at build time (money-as-cents generalized to centihours; the atomic-batch discipline from ADR-008 reused in T4; the T6 migration-list lesson pre-applied in the skills increment, passing QA first try).

## What Went Poorly

- **The R0 em-dash habit never fully took: five separate slips across the engagement, all in code comments or composed strings.** The gate caught four; one (a template-expression string) slipped past the gate and was caught only by self-grep. Root cause: the gate scans authored source under the team dirs, and comment-writing is where the model's default style leaks. The fix that finally stuck was scoping down what the habit had to cover (write comments with commas/colons/semicolons, period) plus accepting the gate as the backstop. Cost: real, but bounded (each trip was minutes). Lesson recorded in the Implementer profile: learn the project's content gates' *scope* before authoring, not from the first failure.
- **The engagement journal lagged the work at the end.** Two feature sets (opportunity notes; T&M/FFP margin split + engagement tables) shipped with memory entries but no journal entries, and three-plus feature sets accumulated uncommitted on branches/main for ~10 days. The Stop-hook reminder covers the journal but nothing enforced *committing*; "owner hasn't asked to commit" became a standing state. For the successor repo: define the default as commit-per-feature-set on a branch, with the owner opting *out*, not in.
- **Pipeline phases were occasionally collapsed for "small" asks and it cost twice.** The first Falcon build over-simplified below the craft bar partly because the build skipped a render-verification step that wasn't yet doctrine; the subcontractor checkbox bug shipped because the form→DTO mapper seam had no test (the seam had *already* produced one Reviewer flag in staffing forms; the lesson wasn't generalized to the person form until it bit).
- **Working from agent text digests for visual work lost the signal.** The Falcon craft miss traces directly to studying an Explore agent's *textual* inventory of a 2,230-line sample instead of rendering it. Digests are for facts; craft needs the rendered artifact.

## Surprises

- **Convergence-from-independent-domains is a strong architecture signal.** Three parallel research units, blind to each other, returned the same posture and the same load-bearing nuance (the gate, not the substrate, is the decision). When independent investigations converge, the ADR writes itself; when they diverge, that divergence IS the finding.
- **"Not another PM tool" was solvable by redefining the job, not by cutting features.** The feature list was a PM tool's; the identity that made it not-one was anchoring acceptance to two real meetings (standup + staffing call) and shared team memory. Anti-goals often constrain the *job*, not the feature set.
- **The seams were already there.** "Make Won Work auto-populate from Pipeline" looked like a subsystem and was a half-day, because incremental builds accrete latent connective tissue (FKs added for later, prefill-capable components). Estimating from the schema, not the screens, held.
- **How much a 6-person internal tool exercised the full discipline.** IDOR, CSRF-on-null-Origin, atomicity, lossless round-trips, AA contrast: every one of these produced a real finding despite "six trusted users." Small-audience is not small-rigor; the bugs found were data-loss bugs, not security theater.

## Patterns to Promote

All already written to `memory/patterns.md` during the engagement (the discipline of capturing at build time, not at retro time, worked). The 12 new-since-upstream entries are upstreamed in this wrap-up's contrib PR. Highest-leverage among them:

1. **Render-and-Screenshot Verification for Visual Work** — green builds verify rules, not craft.
2. **Reversible Archive Over Hard Delete When Deletion Cascades to Analytical History** — and ship the Restore surface in the same change.
3. **Scope Integration Features by Tracing Seams** — estimate from the schema, not the screens.
4. **Surface a Breakdown by Exposing the Addends the Engine Already Summed** — reconciliation by construction.
5. **Zero-Dependency Charts: Server-Render SVG From a Pure-Math Primitive** — with the a11y caveat that SVG `<title>` is not a screen-reader path.

## Antipatterns Discovered

All 15 new-since-upstream entries already in `memory/antipatterns.md`; upstreamed in the contrib PR. The family worth naming: **silent-absence bugs** — the form→DTO mapper omitting a field, the edit-form dropdown dropping an out-of-set value, the re-partitioned collection starving consumers, the hand-enumerated migration list, the UI-only invariant. None error; all *omit*. The shared detection move is tracing a value through every layer and asking "who consumes this, and did they all get it?"

## Decisions Worth Logging

Project ADRs (006-009) stay here; they are stack- and product-specific. Two candidates deliberately **held at one instance** for the successor project to confirm or kill:

1. **Bounded dynamic-tier exception on a dedicated subdomain** — adding an editable/DB surface to an otherwise-static edge product without regressing the static surface's risk profile.
2. **Dual-target via one runtime-env seam + build-time adapter selection** — one source tree deploying to both an edge platform and a self-hosted Node box, with the platform shims injected at the one `locals.runtime.env` seam.

## Agent Effectiveness

- **Planner:** Strong. The advisor-panel kickoffs moved scope rather than rubber-stamping (3 of 4 advisors changed requirements at kickoff). The meeting-anchored cut line for the data-team surface was the single best scoping decision of the project. Miss: none structural.
- **Architect:** ADRs 006-008 all held under later load; the ADR-006 exception was handled as a *ruled* exception, not an erosion. The two judgment calls surfaced to the owner pre-build (no-ORM, cookie gate) were both confirmed, validating "surface cheap, redirect expensive."
- **Implementer:** Smooth on structure; the recurring weakness was authored-text discipline (em-dashes) and one seam (form→DTO mapper) that needed a test class it didn't get until it bit. Profile updated.
- **Tester:** The live-write-path + screenshot verification bar (not just unit green) is the reason the increments shipped working. The D1-shim integration harness was the right investment; its hand-enumerated migration lists were its one recurring trap (antipattern captured).
- **Reviewer:** The standout. See "What Went Well"; the fan-out with independent lenses plus empirical execution is the strongest single mechanism in the accelerator as exercised here. False-positive rate: low (a handful of CONSIDERs dispositioned with reasons, no forced fixes).
- **Researcher:** Fan-out convergence was decisive at ADR-006. One operational failure: a general-purpose research subagent stopped mid-fan-out and returned a meta-message instead of a synthesis; recovered via a follow-up message demanding the briefing. Profile updated with the recovery move.
- **Debugger:** Used once (subcontractor checkbox); clean root-cause in one pass by tracing the value through layers.
- **Advisors:** The Controller scale-down (audit-grade defaults consciously scoped down for a non-system-of-record tool) was the model working as intended: the advisor's value was naming what was being omitted, not enforcing its defaults. Gap promoted: no professional-services industry lens exists, and it bit twice when the engagement was the firm's *own* tooling (role-only consultation was the workaround). New industry memory file created.

## Skills to Create or Update

- `production-readiness` and `brand-guide` were consumed as-is and held up; no revision needed.
- Candidate for the successor repo rather than a skill here: a **content-gate authoring check** (pre-write, not post-build) if R0-style gates persist; the five slips say post-hoc gates alone don't change authoring behavior.

## Changes to Accelerator

Carried in the `contrib/highspring-work-showcase-learnings` PR to `french-toast`:

1. `memory/patterns.md` — 12 new entries (this repo's file is a strict superset of upstream; verified by diff).
2. `memory/antipatterns.md` — 15 new entries, plus body additions to existing entries (second instance on *Trusting Auto-Remediation*; accept-case caveat on *Tests Must Catch Real Bugs*).
3. `memory/index.md` — pattern/antipattern index rows for the above (upstream's decisions section untouched; project ADRs stay here).
4. `advisors/memory/roles/controller.md` — the scale-down-for-non-SoR learning.
5. `advisors/memory/industries/professional-services.md` — new: the firm's-own-tooling lens gap, promoted on its second instance.
6. `agents/researcher.md` — stalled-subagent recovery note (demand synthesis via follow-up, don't re-spawn).
7. `agents/implementer.md` — content-gate discipline note (learn gate scope before authoring; comments count).
8. This retrospective, copied to `memory/project-retrospectives/`.
