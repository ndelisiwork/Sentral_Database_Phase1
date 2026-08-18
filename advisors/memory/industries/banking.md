# Banking — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## M&A integration: distinguish "system survivor" from "accounting acquirer"

When asking who "wins" in a bank merger, two distinct questions hide under the same word:

- **System survivor** — which platform (core banking, GL, sub-ledger) the combined data physically lives in going forward.
- **Accounting acquirer** under ASC 805-10-55 — the entity treated as the buyer for financial-reporting purposes. With voting majority a strong indicator, the *legal* acquirer is often *not* the accounting acquirer (reverse acquisition under ASC 805-40), especially when the smaller entity issues stock to acquire a larger one.

Stakeholders routinely answer the system question and think they've answered both. They have not. The accounting acquirer determination drives whose historical financials carry forward as comparatives in SEC filings, regardless of where the GL lives.

**Always ask both questions explicitly.** "Whose system survives?" and "Per the audit firm's ASC 805 memo, who is the accounting acquirer?" — never collapse them.

*First seen: hs-commerce-one (2026-04). The CFO's CoA consolidation plan implicitly assumed the legal acquirer's chart wins because their platform is the system survivor; whether the smaller entity is the accounting acquirer (likely, given a reverse-merger voting structure) was still open.*

## Phase-2 SEC filings during a TSA window are system-bridge problems, not single-platform problems

For bank M&A where target-state platform consolidation extends beyond the first SEC filing deadline (the 10-Q after close), the filing data has to come from *both* legacy systems aggregated into a unified view — not from "the new system" because the new system isn't fully cut over yet. This sounds obvious in hindsight; it routinely surprises stakeholders who frame the integration as "we're moving everything to platform X."

**Plan the bridge layer explicitly.** TSAs (transition-services agreements) typically run 6–9 months; the first major SEC filing usually lands in months 4–6. There's a window where the consolidated entity has to file from a multi-source bridge while the underlying systems are still operating separately. Mapping tools, GL consolidation, restated TBs — all of it has to handle multi-source aggregation as a first-class capability, not as an "until we're done migrating" hack.

*First seen: hs-commerce-one (2026-04). The September 10-Q hits during the TSA window — the GL mapping tool had to support consolidation from two separate banking platforms (Oracle EBS-based + Jack Henry SilverLake) running concurrently, not a single unified platform.*

## Tool capability vs. stakeholder-activity gating at audit-bundle stages

When building tooling that produces deliverables for a third-party reviewer (EY-style audit firm, a regulator, an integration auditor), the recurring transition surprise is: once the tool's mechanics work end-to-end, *the tool stops being the gating factor*. The constraint shifts to stakeholder activity — naming the second-identity approver for separation-of-duties, hand-keying the regulatory-filing reference data, scheduling the audit-firm-engagement-level conversation.

This is an *expected* phase shift, not a sign of bad scoping. Build phase produces the tool; what comes next is human-coordination phase. Build the demonstrable surface first (so stakeholders can see what's there), then expect mapping/approval/coordination volume to be the limiting factor.

*First seen: hs-commerce-one (2026-04). At Stage 2 close the transform engine was production-ready; the gating factor became "no Controller-side approver named, no FFIEC reference data hand-keyed beyond a 4-line template, no audit-firm engagement-level conversation scheduled." Stage 2.5 (a UI-demonstrability stage) was inserted explicitly to give stakeholders the surface needed to accelerate that activity.*
