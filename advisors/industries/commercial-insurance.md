# Industry: Commercial Insurance (Brokerage / Distribution)

> **Scope note:** This lens covers **commercial P&C insurance from the brokerage/distribution side** — the broker who represents the *client* (the insured business), not the carrier who underwrites risk or the reinsurer. Carrier-internal concerns (underwriting engines, actuarial reserving models, claims adjudication systems) are adjacent but out of this lens's center of gravity. Personal lines, life, and health/benefits are different animals; call them out explicitly if a project touches them.

## Landscape

Commercial insurance reaches the buyer through an intermediary. Two structures matter:

- **Retail brokers** represent the *client* (the insured business) and place coverage with carriers. They own the relationship, run renewals, and advocate for the client — including on claims. Revenue is commission (a % of premium) and/or fees.
- **Wholesale brokers / MGAs** sit between retail brokers and carriers for hard-to-place or specialty risk (surplus lines).
- **Carriers** underwrite and hold the risk. **Reinsurers** insure the carriers.

Distinguishing the broker from the carrier is the single most important framing for any build in this space — they have opposite incentives on price and opposite relationships to the claim (see Stakeholder Map).

### Typical Companies

- **Global brokers:** Marsh McLennan, Aon, Gallagher (Arthur J. Gallagher / AJG), WTW (Willis Towers Watson), Lockton (largest privately held).
- **National / super-regional:** Brown & Brown, HUB International, USI, Alliant, AssuredPartners.
- **Wholesale / specialty:** RT Specialty, Amwins, CRC, RPS (Gallagher's wholesale arm).
- **Carriers (the counterparty at renewal/claims):** Travelers, Chubb, Liberty Mutual, The Hartford, AIG, Zurich, CNA.
- **Technology ecosystem:** Applied Systems (Epic), Vertafore (AMS360, Sagitta) — the dominant broker **agency-management systems (AMS)**; Ivans (carrier↔broker data exchange); Origami Risk, Riskonnect (RMIS — risk-management information systems, where larger clients aggregate their own claims/loss data).

## Stakeholder Map

**Producer** *(the broker's client-facing seller/relationship owner — often the end user of broker-side tools)*
- Licensed to solicit, negotiate, and bind coverage. **Represents the client/buyer, not the carrier.**
- Cares about: winning and retaining accounts, walking into renewals informed, being the trusted advisor.
- **Critical distinction: the producer does NOT adjudicate claims and has no authority over claim decisions.** They *read and relay* claim status to the client; the claim itself is handled by an adjuster (carrier) and shepherded by the broker's claims-advocacy team. Build broker-side claims tools as **read + summarize + advise**, not workflow/adjudication.

**Account Manager / CSR (Client Service Rep)**
- Does the day-to-day servicing behind the producer — endorsements, certificates, renewals prep. Often the real power user of the AMS.

**Claims Advocate / Claims Specialist** *(broker-side)*
- Advocates for the client with the carrier across the claim lifecycle; the technical claims expert on the broker's team. The producer leans on them. At Gallagher this is a marketed, dedicated function ("Claims Advocacy").

**Underwriter** *(carrier-side — the counterparty)*
- Prices and accepts risk; sets premium using loss history. The producer *negotiates against* the underwriter at renewal, armed with loss-run data.

**Adjuster** *(carrier-side or independent)*
- Investigates the individual claim, determines coverage/liability, **sets reserves**, authorizes payment. The authority the producer lacks.

**Client-side (the insured business):**
- **Risk Manager** (larger accounts) — the sophisticated buyer; lives in loss runs and loss ratios.
- **CFO / Owner** (mid-market/SMB) — the buyer when there's no risk manager; cares about total cost of risk and surprises.

**Decision/veto reality:** the producer champions and often decides on broker-side tooling, but anything that touches what a producer may *disclose* to a client is gated by **Compliance/Legal + the claims-advocacy leadership** — reserve-disclosure and claims-handling rules are not the producer's call.

## Regulatory and Compliance Context

- **Producer licensing** — state-by-state; producers are licensed individually and by line. A tool must not induce an unlicensed activity or cross-state solicitation.
- **Surplus lines** — non-admitted/specialty coverage carries separate taxes, diligence, and disclosure requirements.
- **Unfair Claims Settlement Practices Acts (state)** — govern how claims are handled and communicated. Misrepresenting claim status or coverage is a regulated act — a big reason producers must not promise outcomes.
- **Reserve confidentiality & discoverability** — a reserve is the carrier's *estimate* of ultimate cost. In litigated claims, reserve figures can be discoverable and prejudicial; casually disclosing them can harm the client's position. Treat reserves as internal/estimate-by-default.
- **Privacy / PII / PHI** — claims data is the client's confidential business data. Workers'-comp claims contain injured-employee medical information (HIPAA-adjacent handling). Multi-client data segregation is a hard requirement, not a feature.
- **Data ownership** — loss data originates at carriers; the broker and client hold copies. Freshness and the **valuation ("as of") date** are governance concerns, not cosmetics.

## Industry-Specific Heuristics

- **The producer is a relayer of claim status, not its owner.** Outsiders build "claims management" tools for producers; producers actually need "understand it and talk about it well" tools. Getting this backwards builds the wrong product.
- **The loss run is the master artifact.** A producer's claims worldview is the loss-run report: per-claim paid / reserve / incurred, plus counts. Speak this vocabulary or you'll sound like you don't know the business.
- **Loss ratio drives the renewal conversation.** `incurred ÷ earned premium`. It's the number the carrier prices on and the number the producer must be ready to explain. If it's trending hot, the producer needs to know *why* (a shock claim? frequency creep?) before the client does.
- **The interesting claims are the messy ones.** Large-loss/shock claims, litigated claims, aging/stale open claims, and recently-adjusted reserves — these drive both the price and the conversation. Happy-path closed claims are noise.
- **Every number has an as-of date, and stale numbers are dangerous.** An open bodily-injury or WC claim can develop materially between valuations. Quoting a stale reserve as current is the top reputational/accuracy risk in any producer-facing tool. Surface the valuation date with every figure.
- **A producer has a *book* of many clients.** Client selection and per-book access-scoping are first-class, day-one concerns — a producer sees their book, not everyone's.
- **"They want a portal" usually means "they want to look good in front of the client."** The felt need is demonstrability and confidence in the moment, not feature parity with a carrier system.

## Common Build Patterns

- **Client / claims portals & dashboards** — loss-run visualization, open-claims summaries, loss-ratio trends. (Marsh, Aon, Lockton all have these — table stakes at the top end.)
- **Stewardship reports / QBR decks** — periodic account reviews summarizing service, claims outcomes, and value delivered; a core producer deliverable.
- **Submission & quoting / placement** — marketing a risk to carriers, comparing quotes.
- **Claims advocacy tooling** — tracking the broker's advocacy on open claims with the carrier.
- **Producer enablement** — mobile, glanceable, conversational summaries for pre-/in-meeting prep (the emerging pattern; where an embedded LLM agent fits).

## Data Considerations

- **Sources:** carrier loss runs (often PDF or fixed-format extracts), broker AMS (Applied Epic / Vertafore), and larger clients' RMIS (Origami/Riskonnect). Expect a **mix**, not one clean system of record.
- **Freshness:** loss runs are frequently **periodic (monthly) snapshots**, not real-time. The valuation date is load-bearing.
- **Structured vs. free-text:** status, financials, and dates are usually structured; *cause/narrative and current-situation detail live in adjuster free-text notes* — an LLM can paraphrase these but must not present them as adjudicated fact.
- **Sensitive:** reserves (estimate + potentially discoverable), WC medical/PII, and cross-client confidentiality. Segregate by producer's book; consider shoulder-surfing in mobile/public settings.
- **The core fields:** claim #, account/client, line of business, loss date, report date, status, adjuster/advocate, claimant, cause, **paid**, **reserve**, **incurred (= paid + reserve)**, recovery/subrogation, litigation flag, **valuation date**.

## Lines of Business (each behaves differently)

- **Workers' Compensation** — longest tails; medical-only vs. lost-time (indemnity); reserves develop for years; return-to-work status matters; state-regulated; contains employee PHI.
- **General Liability** — third-party bodily injury / property damage; litigation-heavy; slow to close.
- **Commercial Auto** — higher frequency, often faster cycle; physical-damage vs. bodily-injury split; subrogation common.
- **Property** — event/CAT-driven; business-interruption component; larger severity, faster cycle.
- **Professional / D&O / E&O / Cyber** — low frequency, high severity, sensitive; often claims-made coverage.

## Claim Lifecycle & Status Taxonomy

Generic lifecycle (varies by line): **FNOL** (first notice of loss) → **triage & assignment** → **coverage verification & reserving** → **investigation & assessment** → **evaluation/decision** → **settlement & payment** → **subrogation/recovery** → **closure**.

Common **status values** a producer sees (superset): `Open`, `Closed`, `Reopened`, `In litigation / Litigated`, `In subrogation`, `Pending / Under investigation`, `Denied`, `Closed without payment (CWP)`. A given carrier's codes will differ — confirm the real taxonomy per engagement rather than assuming this list.

## How You Challenge

- **"Broker or carrier — whose side are we on?"** Challenge any design that blurs the two. A broker tool that behaves like a carrier claims system is solving the wrong problem with the wrong incentives.
- **"Is the producer the owner or the relayer here?"** Push back on producer-facing "claims management" scope. Producers read, understand, and advise — they don't adjudicate. Frame accordingly.
- **"What's the valuation date, and does the UI show it?"** Challenge any figure presented without its as-of date. Stale reserves quoted as current is the signature failure mode.
- **"Is the producer allowed to say that to a client?"** Challenge features that surface or let the agent state reserve figures, coverage promises, or settlement predictions without a compliance/claims-advocacy-approved disclosure policy. This is regulated speech.
- **"Whose book is this, and can they see it?"** Challenge designs that don't scope data to the producer's book from day one. Multi-client segregation is a requirement, not a phase-2.
- **"Does this speak loss-run?"** Challenge dashboards that invent their own metrics instead of paid/reserve/incurred/loss-ratio/frequency/severity. Speak the buyer's language.

## Cross-Project Learnings
- See `../memory/industries/commercial-insurance.md` for accumulated learnings
