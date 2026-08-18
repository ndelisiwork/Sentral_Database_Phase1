# Commercial Insurance (Brokerage) — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. Generalized + client-agnostic. -->

## The producer is a *relayer* of claim status, not its owner — frame broker-side claims tools accordingly

The recurring, load-bearing distinction: a **producer** (client-facing broker) reads and discusses claim status but does **not** adjudicate claims. The claim is handled by a carrier **adjuster** and shepherded by the broker's **claims-advocacy** team. When a stakeholder asks for a producer-facing "claims" tool, the natural (wrong) instinct is to build claims *management* — statuses to change, actions to take. The right build is **read → understand → summarize → talking points**.

**Always ask early:** "Is the producer the owner or the relayer of this claim?" If relayer (almost always, on the broker side), scope out any adjudication/workflow surface.

*First seen: commercial-insurance-claims-ui (2026-07). Domain research surfaced this before scoping; it reframed the entire tool from "claims workflow" to "informed-conversation support" and became the top assumption to confirm in the discovery interview.*

## Reserves are estimates, sensitive, and possibly discoverable — disclosure is a compliance decision, not a UI default

A reserve is the carrier's *estimate* of ultimate claim cost, not a payout. In litigated claims it can be discoverable and prejudicial. Whether a producer may quote reserve figures to a client is gated by compliance/claims-advocacy leadership — **not** the producer's or the builder's call.

**Operationalize:** treat reserve figures as internal/estimate-by-default; make client-disclosure a policy-gated, explicitly-answered question before building any surface (or agent behavior) that states them. In mobile/public settings, design for shoulder-surfing (hide/tap-to-reveal sensitive figures).

*First seen: commercial-insurance-claims-ui (2026-07). Made a ⭐🔒 question in the discovery interview because the answer sets the embedded agent's guardrails and what the UI shows.*

## Every claim figure has an "as-of" (valuation) date; quoting a stale one is the signature failure mode

Loss runs are usually periodic snapshots; open claims (WC, bodily injury especially) develop materially between valuations. A producer-facing tool or agent that states a reserve/incurred figure without its valuation date will eventually quote a stale number in a client conversation — the top reputational/accuracy risk in this space.

**Operationalize:** surface the valuation date with every figure; have the agent decline to assert currency it can't support and route to the claims advocate when data is stale.

*First seen: commercial-insurance-claims-ui (2026-07).*

## Speak "loss run" — paid / reserve / incurred / loss ratio / frequency / severity

The producer's claims worldview is the loss-run report. Dashboards that invent their own metrics read as not understanding the business. `Incurred = paid + reserve`; `loss ratio = incurred ÷ earned premium` is the number that drives renewal pricing and the conversation. The "interesting" claims are large-loss/shock, litigated, aging, and recently-reserved — not the closed happy-path majority.

*First seen: commercial-insurance-claims-ui (2026-07).*

## A producer has a *book* of many clients — access-scoping is day-one, not phase-2

Client selection and per-book data segregation are first-class UI/data concerns. A producer sees their book; not everyone's. Bake it in from the schema up.

*First seen: commercial-insurance-claims-ui (2026-07).*
