# Project Retrospective: Commercial-Insurance Claims Status UI

**Date:** 2026-07-17
**Duration:** ~2 days (kickoff → interview → scope → build → successful demo)
**Stack:** React + Vite + TypeScript (mobile SPA), Express, `@anthropic-ai/sdk` (`claude-opus-4-8` tool-use), synthetic JSON dataset

## What Was Built
A mobile-first UI + embedded conversational agent that lets a commercial-insurance **producer** check and discuss their book's claim status — prep for a client conversation in under a minute, on a phone. The agent is grounded: its only path to data is read-only tools scoped to the producer's book, so it can't invent figures or leak across books. Demo landed successfully with the stakeholder.

## What Went Well
- **Researcher fan-out earned its cost.** Two parallel `research-domain` agents (external domain + brand) ran while the interview was drafted. The domain agent surfaced the load-bearing insight — the producer is a *relayer* of claim status, not its owner — which reframed the whole tool from "claims workflow" to "read + summarize + advise." Highest-leverage output of the engagement.
- **Header-profiling the provided data first** caught a fatal mismatch (see antipatterns) in the opening minutes, before any scoping was built on it.
- **"Defaults so nothing blocks" scoping.** Every open interview question got a documented safe default, so the build proceeded in parallel with clarification instead of stalling. Round-2 answers folded in cleanly.
- **Grounded tool-use agent made "trust the data" structural, not aspirational.** Verified live; the surfacer guardrail held under adversarial testing ("will we win the litigation?" → refused, routed to the advocate). → pattern `Ground the Agent in Read-Only Tools`.
- **Composed a Commercial Insurance advisor lens** instead of minting new roles → pattern `Diagnose New-Domain Advisor Gaps as Industry-First`.
- **Day-0 ratification of the gating decision** (how the agent is powered) via a single AskUserQuestion prevented building the wrong architecture.

## What Went Poorly
- **Tester phase was effectively skipped.** No automated tests were written; verification was live/functional only (real API calls, typecheck, build). The demo passing masks that there's no regression net — the next change could break the agent boundary silently. Root cause: momentum toward a working demo + no failing-test forcing function. Own this next build.
- **Reviewer phase not run before handoff.** Flagged explicitly, but the accelerator's own discipline says run it. Security lens on the key handling and the agent scope-enforcement boundary is still outstanding.
- **No in-browser visual verification.** Backend + agent verified live; the UI was only typechecked + bundled, never rendered in a browser before the demo. Got lucky it looked right.
- **Advisor roster had no insurance lens**, so it was built mid-flight. Minor, but it's friction that a fuller roster would avoid.
- **2 npm build-toolchain advisories** left unresolved (correctly *not* `--force`-fixed, but not triaged either).
- **The provided sample data was unusable** → the demo proves UX on synthetic data, not the live Epic/Pulse pipe, which is the real productionization risk. The stakeholder's "trust the data" bar is only truly met once that feed is real, structured, and real-time.

## Surprises
- The provided "claims data" was an auto-insurance **ML classification** dataset (vehicle features + a binary target) — zero status/lifecycle. Named "Insurance claims data," so it read as authoritative.
- The client's brand center guidelines are gated behind a **Bynder login** — homepage public, specs not. Forced a demo-grade fallback.
- The grounded agent worked well essentially first-try, and its guardrails were robust under adversarial prompting.

## Patterns to Promote
1. **Ground the Agent in Read-Only Tools Over the Authoritative Dataset (Surfacer Contract)** — for a user-facing agent over sensitive data where the bar is "trust the data." (In `memory/patterns.md`.)
2. **Diagnose New-Domain Advisor Gaps as Industry-First; Compose Before Minting Roles.** (In `memory/patterns.md`.)
3. **Gated Primary Brand Source → Labeled Demo-Grade Fallback.** (In `memory/patterns.md`.)

## Antipatterns Discovered
1. **Sample Data Assumed Representative Without Profiling Against the Use Case** — profile a provided dataset for *use-case fit* (does a column even express the domain concept?) before scoping around it. (In `memory/antipatterns.md`.)

## Decisions Worth Logging
- Agent powered by real Claude + a small backend (tool-use over synthetic data), localhost for the demo — chosen over a scripted front-end for genuine NL flexibility while staying grounded. Project-specific, so not promoted to `decisions.md`.

## Agent Effectiveness
- **Researcher:** Strong. Parallel fan-out surfaced the scope-defining insight and the brand gap. The unit descriptions kept it explicit/auditable.
- **Planner:** Strong. Defaults-so-nothing-blocks + documented open-questions kept velocity high; acceptance criteria mapped cleanly to the build.
- **Architect:** Effective. Ratifying the agent-engine decision Day-0 (AskUserQuestion) was the right call; the grounded-tool-use data model was clean.
- **Implementer:** Smooth. Sharing one metrics module between UI and agent tools avoided UI/agent disagreement.
- **Tester:** **Weak — the gap of this project.** Live verification only; no automated tests, no regression net.
- **Reviewer:** Not run before handoff. Recommended as the gate before any production step.

## Skills to Create or Update
- **Candidate new skill: `discovery-interview`** — designing a structured stakeholder interview to define the *"what"* of a UI. `expert-interview` was reached for but didn't fit (it's SME→advisor-profile, not stakeholder UX discovery). Two distinct interviews; the accelerator only has the former.
- **`brand-guide`** could absorb the gated-source fallback pattern as a documented step.

## Changes to Accelerator
- Add the **Commercial Insurance** industry lens (`advisors/industries/` + memory + index) — reusable for any future insurance work.
- Promote the 3 patterns + 1 antipattern above.
- Consider building the `discovery-interview` skill once a second engagement needs it (don't build on one instance).
- Roster gap worth noting: no insurance lens existed; composing on the fly worked but a fuller industry set would reduce mid-flight building.
