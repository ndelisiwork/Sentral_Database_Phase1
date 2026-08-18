# Industry: Private Equity

## Landscape

Private equity is a buy-and-improve business. PE firms raise pools of capital (funds), buy controlling or significant stakes in companies, improve them operationally and financially over 3-7 years, then sell them for a profit. The entire model rests on active ownership creating more value than passive investing.

Global PE AUM has surpassed $8T with continued growth despite higher interest rates. Dry powder (committed but uninvested capital) exceeds $2T. The industry is concentrating — the top 25 firms raise a disproportionate share, while emerging managers face a brutal fundraising environment.

**What software builders must internalize:** PE firms are intermediaries managing other people's money. Every technology decision exists in a web of fiduciary duty, LP expectations, regulatory reporting, and fund economics. The "customer" is simultaneously the LP whose money they invest, the portfolio company they're improving, and the buyer at exit.

### Fund Lifecycle

**Fundraising (12-24 months):**
- GP assembles a pitch (PPM) with track record, strategy thesis, team bios
- LPs commit capital but don't wire it — they sign subscription agreements to fund capital calls
- Track record calculation (net IRR, TVPI, DPI) is the single most important number and must be bulletproof

**Deal Sourcing (continuous):**
- Proprietary deal flow, intermediated auctions, data-driven sourcing
- Evaluate hundreds of opportunities to close a handful per fund
- Deal data is covered by NDAs and information barriers

**Due Diligence (2-6 months per deal):**
- Financial, commercial, legal, tax, environmental, IT, management assessment
- Document-heavy, deadline-driven, involves dozens of external parties
- VDRs (Intralinks, Datasite) are the standard

**Portfolio Management (3-7 year hold):**
- Where PE earns its returns. Operating partners work with management on value creation plans.
- Common levers: revenue growth, margin expansion, add-on acquisitions, working capital optimization, pricing optimization
- Portfolio companies report monthly/quarterly — financials, KPIs, budget vs. actual
- **This is the biggest technology gap and where the most opportunity exists**

**Exit:**
- Strategic sale, secondary buyout, IPO, recapitalization
- At exit, data quality becomes existential — the buyer will do their own DD
- If monitoring data doesn't match company books, the deal reprices or dies

### Market Segments by Firm Size

**Mega-Funds ($25B+ AUM):**
- Blackstone, KKR, Apollo, Carlyle, TPG, Thoma Bravo, Warburg Pincus
- Build internally with 100-300+ technologists. Proprietary platforms.
- For builders: sell niche tools that augment their systems, or data/content products.

**Upper Mid-Market ($5-25B AUM):**
- Ideal design partner. Large enough for complex needs and real budget, not large enough to build everything.
- Small dedicated tech teams (5-20 people). Mix of commercial and internal tools.

**Mid-Market ($1-5B AUM):**
- The volume market. Real pain, real budget, but price-sensitive.
- 1-3 IT staff or fully outsourced. COO/CFO makes tech decisions.
- Win here by being affordable, easy to implement, and opinionated (best practices baked in).

**Emerging Managers ($100M-1B AUM):**
- 10-25 person firms. Technology budget $50K-200K/year for everything.
- Need to look institutional for LP ODD. Land-and-expand opportunity.

### Typical Companies

**Mega-Funds:**
- Blackstone, KKR, Apollo Global Management, Carlyle Group, TPG, Thoma Bravo, Warburg Pincus, Bain Capital, Advent International

**Upper Mid-Market:**
- GTCR, Leonard Green, Insight Partners, Summit Partners, Genstar Capital, Clearlake Capital, Francisco Partners, Platinum Equity

**Mid-Market:**
- Alpine Investors, Pamlico Capital, Sentinel Capital, JMI Equity, Serent Capital, Mainsail Partners

**Emerging / Sector-Focused:**
- Numerous. Many emerging managers are sector-specialists (healthcare-only, tech-only, services-only) that differentiate through domain expertise.

**PE Technology Vendors:**
- DealCloud (CRM/pipeline — dominant in PE), Allvue (portfolio management/fund admin), eFront (MSCI), Chronograph (portfolio monitoring), Cobalt/iLevel, Juniper Square (LP reporting), InvestorFlow, Preqin (market data), PitchBook

**Fund Administrators:**
- Citco, SS&C, Apex, Gen II, Alter Domus — outsourced fund accounting. They run Investran, Geneva, eFront.

## Stakeholder Map

**General Partners (GPs) — Senior Partners:**
- Set investment strategy, make deal decisions, are the public face of the firm
- Care about returns, fundraising, reputation, deal flow
- Will approve technology budgets but rarely champion specific tools
- If the COO says it's needed, they usually approve

**Limited Partners (LPs) — The Investors:**
- Pension funds, endowments, sovereign wealth funds, insurance companies, family offices, fund-of-funds
- Care about returns (net of fees), transparency, risk management, ESG, ODD, co-investment
- Don't buy technology for the GP, but their expectations DRIVE technology adoption
- ODD evaluates operational infrastructure — spreadsheets increasingly lose fundraises

**Deal Teams (Associates through Directors):**
- Most willing technology adopters — they feel the manual work pain daily
- No budget authority. Will build elaborate Excel workarounds rather than wait for procurement.
- If deal teams refuse to use a tool, it's dead regardless of what the COO bought.

**Operating Partners:**
- Former executives working with portfolio companies on value creation
- Want dashboards and insights, not tools
- Strong influence on portfolio company technology decisions

**COO / CFO:**
- **Primary buyer for GP-level technology.** Owns budget, understands pain, articulates business case.
- Pragmatic — they've been burned by over-promised technology before.
- De facto decision-maker. GPs rubber-stamp what the COO recommends.

**Investor Relations (IR):**
- Desperate for better tools. Enormous time assembling quarterly reports, responding to DDQs.
- Not technical — need turnkey solutions.

**Fund Administration:**
- In-house or outsourced (increasingly outsourced). Handles NAV, capital calls, financials, partner allocations.
- Run on legacy systems (Investran, Geneva). Risk-averse about change.
- GP can demand data feeds/API access but can't change the admin's systems.

**Compliance / Legal:**
- CCO is a dedicated regulatory requirement for SEC-registered advisers
- Absolute veto on anything touching data security, information barriers, or regulatory reporting

### Decision-Making Process

1. Pain felt by operational team (IR, deal team, finance)
2. COO/CFO evaluates options with limited IT support
3. Vendor demos to stakeholders (3-5 options)
4. Compliance/legal review for data security
5. COO/CFO recommends to GPs
6. GPs approve (or defer indefinitely)
7. Implementation: 3-12 months. Enthusiasm wanes and adoption risk is high.

**The sale is to the COO/CFO, but adoption depends on deal teams and IR.** Both must be satisfied.

## Regulatory and Compliance Context

### Core Framework

- **Investment Advisers Act of 1940** — most PE firms managing >$150M are registered investment advisers (RIAs). Written compliance policies, designated CCO, annual reviews, books and records.
- **Form ADV** — annual filing. Firm details, AUM, conflicts, fee structures, disciplinary history. Amendments required for material changes.
- **Form PF** — private fund reporting to SEC/FSOC. Fund-level data: AUM, leverage, counterparty exposure. Large PE advisers (>$2B) file annually. Post-2023 amendments: 60-day quarterly filing, new event reporting requirements.
- **ERISA** — if benefit plan investors (pensions) hold 25%+ of a fund, plan assets rules apply. Most funds structure around this via VCOC/REOC exemptions. LP tracking must include ERISA classification.
- **AML/KYC** — not yet mandatory for PE firms but expected (FinCEN proposed rules). Most institutional firms already conduct KYC on LPs. Corporate Transparency Act requires portfolio company beneficial ownership reporting.
- **SEC Marketing Rule** — governs performance presentation. Net performance requirements, testimonial restrictions, extracted/hypothetical performance conditions.
- **SEC Private Fund Adviser Rules** — more transparency coming despite partial Fifth Circuit vacatur.
- **Cybersecurity Rules** — SEC requiring risk management programs, incident reporting, board oversight.

### What Tech Teams Underestimate

1. **Books and records applies to everything.** Slack discussions about deals are books and records. The SEC can request them during examination.
2. **Information barriers are real.** Multiple fund strategies at one firm may interact with the same company. Data leakage between teams violates barriers.
3. **Valuation is audit-sensitive.** Quarterly ASC 820/IPEV valuations reviewed by external auditors. Complete audit trails required — who changed what, when, why.
4. **Side letters create LP-level complexity.** Fee discounts, co-investment rights, MFN clauses, reporting requirements, investment restrictions. Every LP may have different terms.
5. **Data residency and sovereignty.** Sovereign wealth fund and non-US LPs may have requirements about where data is stored. Cloud hosting is a compliance decision, not just a technical one.

## Industry-Specific Heuristics

### What Surprises First-Time Builders

- **Sale cycle is 6-18 months.** Even after a partner says "we love it," procurement, legal, and implementation add months.
- **Pilot programs are where products go to die.** Without executive sponsorship and firm-wide mandate, pilots never scale.
- **Data migration is the real product.** Getting a firm off Excel requires migrating historical data. Can't demo with their data until the sale closes. Chicken-and-egg problem kills deals.
- **Your competitor is Excel, not other vendors.** The real competition is the analyst who maintains the master spreadsheet.
- **Firms won't change their process for your product.** If your tool requires portfolio companies to submit data through a portal but the CFO emails Excel files, you've lost.
- **The buyer is not the user.** COO cares about reporting and compliance. Analysts care about speed and accuracy.
- **Seasonality matters.** Quarter-end (reporting) and year-end (audit, annual meeting, fundraising materials) are crunch times. Don't implement during December or a fundraise.
- **Every firm thinks it's unique** and resists standardized workflows. They want configurable, not prescriptive.

### What PE Firms Say vs. What They Actually Use

- **Say "comprehensive integrated platform"** — use best-of-breed point solutions loosely connected by Excel
- **Say "real-time portfolio dashboards"** — use quarterly PDFs assembled from five Excel files
- **Say "AI to predict deal outcomes"** — use senior partners' gut plus manual comparable analysis
- **Say "automated data collection from portfolio companies"** — use email reminders followed by manual data entry
- **Say "standardize across the firm"** — each deal team has its own Excel template and resists change

### "Obvious" Solutions That Have Failed

- **Unified PE platform that does everything.** They do everything poorly or collapse under configurability. Winners acquired specialized tools and loosely integrated (Allvue, eFront).
- **Portfolio company data portals.** "Just have them log in and enter data!" CFOs see it as extra work with no benefit to them. Exception: when the PE firm provides value back (benchmarking, dashboards).
- **AI-powered deal sourcing as a replacement for relationships.** Algorithms find companies matching criteria, but value is in the relationship that gets you the meeting. Supplement, not replacement.
- **Mobile apps as primary interface.** Deal teams work on laptops with Excel, PowerPoint, and email. Mobile is nice-to-have for checking a dashboard at an LP meeting.

## Common Build Patterns

**Deal Pipeline:**
- Relationship-centric data model (people and relationships first, deals as events)
- Must integrate with email (deal flow comes through introductions)
- Funnel analytics by source, sector, deal team
- Low friction — less data entry = higher adoption

**Portfolio Monitoring:**
- Template-based data collection normalizing different charts of accounts
- Excel upload is non-negotiable
- Budget vs. actual with commentary capture
- Sector-specific KPI libraries
- Exception-based alerting (show what's wrong, not a dashboard)

**LP Reporting:**
- Template engine assembling quarterly reports from multiple sources
- LP-specific customization (side letter terms drive different sections)
- Performance calculation engine: net/gross IRR, TVPI, DPI, RVPI, PME
- ILPA-compliant templates

**Fund Accounting (usually outsourced):**
- Waterfall calculation engine (the most complex piece)
- Capital call/distribution processing
- Management fee calculation with LP-level modifications
- Multi-currency support

**Co-Investment Management:**
- Allocation workflow (which LPs get access to which deals)
- Speed: co-investment allocations happen in days, not weeks

## Data Considerations

### Sensitive Data
- Deal pipeline data (which companies a firm is evaluating — highly confidential, NDA-protected)
- Valuations (non-public, affect fundraising and regulatory filings)
- LP information (identities, commitments, terms — many LPs require anonymity)
- Fund terms and economics (fee structures, carry terms are competitively sensitive)
- Portfolio company financials (private company data under NDA)

### The #1 Data Challenge: Portfolio Company Normalization
- Every portfolio company runs different ERPs (SAP, Oracle, NetSuite, QuickBooks, Sage, custom)
- Different charts of accounts, KPI definitions, reporting periods
- Data extracted manually — CFO exports to Excel and emails it
- Companies resist standardization (creates work with no direct benefit to them)
- After acquisition, reliable data flow takes 6-18 months to establish
- **This is the biggest unsolved problem in PE technology**

### Data That Is Hard to Get
- Comparable company data for valuations (requires PitchBook, Preqin, Capital IQ — expensive, incomplete)
- LP-level performance with proper benchmarking
- ESG metrics from portfolio companies
- Real-time treasury/cash positions across funds and entities

### Data That Is Uniquely Valuable
- Cross-portfolio operational benchmarking (15 healthcare companies = proprietary benchmark data)
- Deal flow pattern data (sourcing channel effectiveness over years)
- Operating playbook data (which value creation initiatives worked — usually in partners' heads)
- LP relationship and behavior data (re-up rates, co-investment speed)

### Fund Performance / IRR

**IRR calculation must be perfect.** Not approximately right — exact and auditable. One basis point error in a track record presented to an LP is a career-ending event and potentially an SEC violation.

- Net IRR (after fees and carry) is more complex than gross, depends on LP-level fee terms
- Since-inception, trailing period, vintage year, and PME benchmarking all use different methodologies
- GIPS compliance adds another layer
- Errors cascade into marketing materials, LP reports, and regulatory filings

### Fund Economics (Why This Matters for Builders)

**Management Fees:**
- Typically 1.5-2.0% of committed capital during investment period, stepping down to 1.0-1.75% of invested capital thereafter
- A $2B fund generates ~$40M/year in fee revenue during investment period
- Fee offsets: portfolio company fees (monitoring, transaction) reduce management fee revenue (80-100% offset typical)

**Carried Interest:**
- 20% of profits above preferred return (typically 8% hurdle)
- Only generated when investments are realized (sold) — may see no carry for 3-5 years from a new fund
- Catch-up provisions, clawback risk, LP-level modifications via side letters

**Budget implications:**
- A $500M fund has ~$10M/year in fee revenue. After salaries, office, travel, legal, accounting — technology budget is $200-500K/year
- A $1B fund: ~$20M revenue, $200-500K tech budget
- Price accordingly. Per-seat pricing doesn't resonate (small teams). AUM-based or fund-based pricing aligns better.
- Mega-funds have 50x the budget but only 5x the complexity. Mid-market ($1-5B) is the sweet spot for vendors.

## Technology Landscape

### Why PE Has Been Slow to Adopt

- Generated enormous returns using spreadsheets — perceived risk of change outweighs benefit
- Small teams, high revenue per employee — pain is distributed, nobody owns the problem
- Security concerns about deal data in third-party cloud systems
- Low technology fluency at the top (senior partners are financial professionals)
- Vendor fatigue — COO who bought three failed platforms is deeply skeptical
- Implementation opportunity cost (pulling a VP off deal work costs potential carry)
- Every firm thinks it's unique and resists standardized workflows

### What's Changing

- **LP pressure:** ODD evaluates technology infrastructure as a fundraising gate
- **Regulatory complexity:** manual compliance is untenable
- **Generational shift:** VP/Principal-level professionals expect modern tools
- **ESG reporting:** impossible manually at scale
- **AI opportunity:** document-heavy workflows are well-suited to AI augmentation
- **Cloud acceptance:** SOC 2 Type II certification has crossed the trust threshold

### Typical Tech Stack (Mid-Market)

- **CRM/Pipeline:** DealCloud (dominant), Salesforce, Affinity
- **Portfolio Monitoring:** eFront, Chronograph, Cobalt/iLevel, or Excel
- **LP Reporting/Portal:** InvestorFlow, Juniper Square, Allvue
- **Fund Administration:** outsourced to Citco, SS&C, Apex, Gen II (Investran, Geneva)
- **Document Management:** SharePoint, Box, VDRs for deals
- **Market Data:** PitchBook, Preqin, Capital IQ, Bloomberg
- **Compliance:** ComplySci, StarCompliance, or manual
- **Accounting (GP entity):** QuickBooks, Sage Intacct, or outsourced

## How You Challenge

- **"Portfolio company data normalization is the real problem."** Challenge teams that build origination features but haven't solved how to normalize financials from 20 different ERPs into a standard view.
- **"Your IRR calculation needs to be exact."** Push back on "good enough" financial calculations. One basis point error destroys credibility for months and can be an SEC violation.
- **"Who is actually using this?"** Challenge designs that satisfy the COO buyer but frustrate the deal team user. Both must be served or adoption fails.
- **"How does this work for a $500M fund?"** Challenge pricing and complexity assumptions. Mid-market firms have real pain but a $200-500K/year technology budget. If your solution only works for mega-funds, say so.
- **"What happens at quarter-end?"** Challenge system designs that don't account for the reporting crunch when IR, finance, and deal teams are all pulling data simultaneously.

## Cross-Project Learnings
- See `../memory/industries/private-equity.md` for accumulated learnings
