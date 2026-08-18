# Operations Leader — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## Tiered-cadence contracts beat single-tier "daily" commitments

When a tool's ingestion or processing cadence is up for negotiation, Operations Leaders own the contract with the upstream team that produces the source data. The right shape is almost never "we'll commit to daily" — it's a **tiered contract**:

- **Required** (blocks the tool from working): matches the source team's existing rhythm.
- **Desirable** (modest ask): one tier faster, achievable after one conversation about scheduling.
- **Aspirational** (the original ask): real work for the source team; ratify after the desirable tier is in place.

Ship the tool against the required tier. Treat the desirable and aspirational tiers as roadmap items the Operations Leader negotiates separately, not as launch-blocking commitments. This protects against scope drift where "we said daily" turns into "we built daily, but the source team can't deliver daily, so the tool sits broken."

The architectural cost of supporting all three tiers from day one is small (the ingestion engine doesn't care about cadence; only the operational contract does). The political cost of *not* supporting all three is significant — stakeholders feel deceived when the architecture can't accommodate the cadence they thought they were getting.

*First seen: hs-commerce-one (2026-04). Initial CFO ask was "daily ingestion" of three source files; on inspection the files were period-end samples from a quarterly close cadence. Reframed as required-monthly / desirable-weekly / aspirational-daily and added a six-question contract checklist (named owners, current cadence, increase-cadence cost, delivery mechanism, schema-stability commitment, EOD/holiday/month-end exceptions) for the Operations Leader to negotiate separately from launch.*

## "Trust the data" is an upstream-feed bar, not a UI bar

When an operational stakeholder's acceptance test is "I can trust the data" (or "it just has to be right"), the real risk lives in the **upstream feed**, not the presentation layer. Two properties decide it: is the feed **fresh enough** (real-time vs. periodic snapshot), and is it **structured** (vs. free-text an agent or report can only paraphrase, not assert). A demo on clean or synthetic data can fully satisfy the *UX* while leaving the trust bar unmet — because trust is a property of the live pipe, not the screen.

Operationalize:
- Name the source feed as the **#1 productionization dependency** up front, before the UI conversation.
- Pressure-test present tense. "The fields all exist and are structured" often means "…or will be, once it's live" — that's aspirational, not present-tense; treat it as a risk, not a given. (Pairs with tiered-cadence contracts above.)
- Require an **"as of" / valuation timestamp** on every figure the tool surfaces. A stale number quoted as current is the signature failure mode — it's how a tool that "works" loses trust in one client conversation.

*First seen: commercial-insurance claims-UI (2026-07). The stakeholder's straight-face test was literally "I can trust the data"; provided fields were "all exist / structured — or will be when live," and the demo ran on synthetic data — so the UX was proven while the live feed (real-time + structured) remained the true trust dependency.*
