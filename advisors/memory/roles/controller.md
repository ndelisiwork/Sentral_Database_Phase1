# Controller / CAO — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## Measurement-basis preservation at the architectural level (don't silently merge)

Whenever a transformation aggregates rows from two entities sitting at *different measurement bases* — book value vs. fair value, carrying value vs. pre-fair-value, predecessor vs. successor — the temptation is to merge same-target rows into one combined balance and call it "the consolidated view." Don't.

**Preserve the per-entity distinction at the row level**, not just as a metadata tag. Same-target rows from different measurement bases stay as separate rows in the output (e.g., GDB-carrying-value $X *and* C1-pre-fair-value $Y on the same target account, side-by-side). The Controller's audit story depends on being able to see both contributions; collapsing them loses information that auditors will ask for and that stakeholders need for ASC 805 / 805-40 reasoning.

This is an architectural decision, not a presentation-layer one. The data model has to support it from the start.

*First seen: hs-commerce-one (2026-04). The combined GDB+C1 restated TB explicitly does NOT merge same-target rows across entities; an explicit invariant test asserts this. Documented in ADR-008 of that project.*

## SOX separation of duties is an architectural force, not a feature

When designing tooling that mutates audit-bearing state, separation of duties (`author ≠ approver`) lands as a real constraint at both the data layer (a CHECK constraint at write time) and the application layer (an explicit error before write). For local-only single-operator tooling, this means **final approval becomes deliberately unreachable from the UI** until a second identity is configured.

That trade-off is fine — better than weakening the constraint to make the UI smoother. But it has to be a documented architectural posture, with a clear path to "second-operator promotion" via CLI, configuration, or a future identity layer. The Controller will ask "how does someone *other than* the author actually approve a mapping?" and the answer needs to be a real workflow, not "we'll figure it out later."

*First seen: hs-commerce-one (2026-04). The web editor's status dropdown explicitly excludes `approved` with a visible "CLI-only" disclaimer; promotion runs through `gltool map approve --as <approver>` where `--as` must differ from the original author. Documented in ADR-008.*

## Required-reason-on-mutate is the audit-credibility design center

"Log the user" is necessary but insufficient for audit-bearing systems. The Controller-credible version is **every mutation requires a non-empty operator-articulated rationale, written verbatim to the audit log, surfaced verbatim on the audit timeline.** Not "the operator clicked the button"; "the operator said *why* they clicked the button, in their own words."

This is a Pydantic / API-validation discipline at the boundary (`min_length=1` plus an explicit strip-check for whitespace-only) plus a UX discipline in the editor (textarea explicitly labeled with the audit context, submit disabled until non-empty). The cost is one extra textarea per action; the audit-credibility gain is qualitative — auditors stop asking "but why?" because the answer is right there on the timeline.

*First seen: hs-commerce-one (2026-04). Required `reason` field on every mutating endpoint, written to `mapping_change_log.reason`. Documented in ADR-008.*

## Scale the audit-grade defaults down for a tool that is explicitly NOT a system of record

The Controller's core reflexes — tie-out to the authoritative source, SOX separation of duties (`author ≠ approver`), required-reason-on-mutate, measurement-basis preservation — are calibrated for the ledger and audit-bearing systems. When the tool under design is an internal, light-entry, *complementary* view over data the enterprise already holds authoritatively elsewhere (NetSuite for billing/margin, Salesforce for pipeline), those defaults **over-scope** and, if applied literally, would contradict the very design (a shared-gate, no-per-user-identity, manual-upkeep tool cannot bear SOX SOD or per-mutation reasons without becoming the heavyweight system-of-record it was built to avoid).

The load-bearing Controller contribution in that context is narrower and still essential:
1. **Insist hand-kept financials are labeled *indicative*, with the authoritative source named** in the UI itself (not just docs). The failure mode isn't a missing audit trail; it's a hand-kept "margin" that *looks* authoritative and drifts from NetSuite. Surface "estimate; NetSuite is authoritative" on the surface.
2. **Capture inputs, not just the answer** — revenue + cost with margin *derived*, so the estimate is sanity-checkable, rather than a bare typed margin %.
3. **Name the audit machinery you are consciously omitting, and why** — "no per-user attribution / no required-reason here, because it contradicts the shared-gate light-entry design; revisit if this ever becomes authoritative." A documented deliberate omission, not silence.

*First seen: highspring.work data-team T3 won-work (2026-07-04). The engagement view shows revenue/cost→derived margin labeled "est.", the dashboard subhead states "Financials are estimates; NetSuite is authoritative," and R-DT3 records the deliberate skip of SOX/per-user audit. The tie-out/SOD/required-reason defaults were assessed and consciously scoped out as over-heavy for a non-SoR 6-person tool.*
