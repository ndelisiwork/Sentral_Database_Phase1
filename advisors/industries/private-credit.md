# Industry: Private Credit

## Landscape

Private credit is direct, non-bank lending — capital deployed outside the public markets and traditional banking system. The industry has grown from ~$500B in 2015 to over $1.7-2.0T by 2024-2025, driven by bank regulatory constraints pushing lending activity to non-bank entities and investor appetite for yield.

**The core distinction:** private credit is bespoke, bilateral, and illiquid. Every deal is a negotiated custom contract. There is no CUSIP, no standardized pricing screen, no liquid secondary market. This single fact drives almost every technology challenge in the space.

### Market Segments

Private credit spans a wide spectrum:

**Institutional Direct Lending (upper middle market / large cap):**
- Firms like Ares, Apollo, Blue Owl, HPS, Golub, Blackstone Credit, KKR Credit
- Fund structures (LPs, capital calls, carry), $1B-$50B+ in AUM
- Lending $50M-$500M+ per deal to PE-backed companies
- Sophisticated operations, regulatory reporting (Form PF, Form ADV), institutional LP base

**Middle Market Lending:**
- Firms ranging from $500M-$10B in AUM
- Lending $10M-$100M per deal
- Mix of sponsor-backed and direct origination
- This is where the technology pain is most acute — too complex for spreadsheets, too small for $5M custom builds

**Small Business Lending / Consumer Private Credit:**
- Fintech lenders, marketplace lenders, specialty finance companies
- Higher volume, smaller loan sizes ($10K-$5M per deal)
- More standardized products but still non-bank
- Technology needs resemble banking LOS/LMS more than institutional fund management
- Regulatory landscape includes state lending licenses, TILA, ECOA, state usury laws — closer to consumer finance regulation than investment adviser regulation
- Speed-to-decision and borrower experience matter more than bespoke structuring

**Specialty / Niche:**
- Asset-based lending (ABL), equipment finance, factoring, revenue-based financing
- Distressed / special situations, mezzanine, venture lending
- Real estate credit (bridge lending, construction, CMBS)
- Each niche has its own collateral types, underwriting methods, and servicing requirements

### Typical Companies

**Institutional / Large:**
- Ares Management, Apollo Global Management, Blue Owl Capital, HPS Investment Partners, Golub Capital, Owl Rock (Blue Owl), Blackstone Credit, KKR Credit, Sixth Street

**Middle Market:**
- Monroe Capital, Churchill Asset Management, Antares Capital, Audax Private Debt, Crescent Capital, Gladstone Investment, Prospect Capital

**Small Business / Consumer / Fintech:**
- Kabbage (now AmEx), Fundbox, OnDeck (now Enova), Bluevine, Credibly, Lendio, SoFi (lending division), Upstart, LoanPro platform users

**Specialty:**
- Hercules Capital (venture lending), Oaktree Capital (distressed), Cerberus (distressed/ABL), Encina Lender Finance (ABL)

## Stakeholder Map

### Institutional / Fund-Based Private Credit

**Fund Leadership (Managing Partners / CIO / Portfolio Managers):**
- Set investment strategy, have ultimate veto on any deal
- Care about deal flow quality, portfolio construction, fund returns (gross/net IRR, MOIC, DPI), LP relationships
- Will not use software directly — they see dashboards and reports

**Credit Analysts / Underwriters:**
- Heaviest users of Excel. Financial spreading (normalizing borrower financials) is daily life
- Need to see every adjustment and add-back — auditability is non-negotiable
- Proprietary spreading templates can be 50+ tabs deep

**Portfolio Monitoring / Asset Management:**
- Track 15-30 covenants per deal, across 50-200 deals, with quarterly/monthly compliance testing
- Drowning in PDFs (compliance certificates) that need to be compared against credit agreement definitions
- This is where operational pain is most acute

**Investor Relations / Fundraising:**
- Produce quarterly LP reports, respond to DDQs, manage capital calls
- DDQ response is a massive time sink with overlapping but slightly different questions across LPs

**Operations / Middle Office:**
- Glue between front office and fund administrator
- Enormous time on reconciliation — fund admin books vs. internal books vs. bank statements

**Compliance / Legal:**
- Audit trails on everything, MNPI walls, allocation policy compliance
- Most compliance work is still reactive and manual

### Small Business / Consumer Private Credit

**Lending Operations:**
- High-volume origination, underwriting, and servicing
- Care about throughput, accuracy, compliance with state and federal lending laws
- Manual processes are the enemy at scale

**Credit / Risk:**
- Model-driven decisioning (credit scores, cash flow analysis, alternative data)
- Care about model performance, default rates, portfolio segmentation
- Need monitoring dashboards, vintage analysis, delinquency tracking

**Servicing:**
- Payment processing, collections, modifications, charge-offs
- Regulatory requirements for borrower communications (notices, disclosures)
- Often the most operationally intensive function

**Technology / Product:**
- Many fintech lenders ARE technology companies — the lending product is the software
- Care about API integrations, borrower experience, speed-to-decision
- Build vs. buy decisions are core strategic questions

### Who Has Veto Power

- IC (Investment Committee) can kill any deal
- Compliance can block on regulatory grounds
- LPs can block certain investment types through side letter restrictions
- The CFO/COO controls the budget and is deeply skeptical of tools that don't integrate

## Regulatory and Compliance Context

### Institutional Private Credit (Fund-Based)

- **Investment Advisers Act of 1940** — fund managers are registered investment advisers (RIAs). Governs fiduciary duty, books and records, custody, compliance programs.
- **Form PF** — systemic risk reporting to SEC/FSOC. Expanded significantly in 2023-2024 with 72-hour event reporting for extraordinary losses.
- **SEC Marketing Rule (Rule 206(4)-1)** — governs performance presentation, testimonials, advertising. Net performance requirements are frequently tripped over.
- **SEC Private Fund Adviser Rules** — quarterly reporting to investors, restricted activities. Partially vacated by Fifth Circuit but direction is toward more transparency.
- **BDC-specific regulations** (if applicable) — asset coverage ratios, board governance, ASC 820 fair value hierarchy, SOX compliance. BDCs are public companies.
- **Books and records (Rule 204-2)** — every communication, analysis, and trade record preserved 5 years. Your application's data retention is a regulatory requirement, not a feature.
- **MNPI walls** — if the firm also trades public securities, information barriers must be enforced programmatically.
- **Valuation governance** — quarterly marks must be independent, documented, and defensible. Any technology involved in valuation needs complete audit trails.

### Small Business / Consumer Private Credit

- **State lending licenses** — most states require a license to lend. Requirements vary by state and loan type. Multi-state lending requires managing a patchwork of licenses and compliance requirements.
- **Truth in Lending Act (TILA) / Regulation Z** — disclosure requirements, APR calculations, rate lock tracking
- **Equal Credit Opportunity Act (ECOA)** — fair lending, adverse action notices, model fairness testing
- **Fair Credit Reporting Act (FCRA)** — permissible purpose for credit pulls, dispute resolution, adverse action
- **State usury laws** — interest rate caps vary by state. Some states have no cap; others are restrictive.
- **UDAAP** — unfair, deceptive, or abusive acts or practices. Applies broadly to lending practices.
- **CFPB oversight** — for larger consumer lenders, CFPB examination and enforcement authority

### What Tech Teams Underestimate

1. **Books and records applies to everything.** If an SEC examiner asks "show me every version of the credit memo for Deal X" and you can't produce it, that's a finding.
2. **Allocation policy compliance** is a common SEC exam focus. Your deal system must track allocations and their rationale across multiple funds.
3. **Covenant definitions are per-deal.** "EBITDA" is defined differently in every credit agreement. Your data model cannot have a single EBITDA field.
4. **State lending compliance** for consumer/SMB lenders is a moving target. Licensing requirements, rate caps, and disclosure rules change by state and by loan product.
5. **Model risk management** applies if you use any quantitative method for credit decisions (including AI/ML).

## Industry-Specific Heuristics

### What Surprises First-Time Builders

- **Deal count is low but complexity per deal is extreme** (institutional). You're not building for volume — you're building for depth. 100 deals with 25 unique covenants each is harder than 100,000 standardized consumer loans.
- **"EBITDA" is not a number — it's a negotiated concept.** Add-backs can make adjusted EBITDA 30-50% higher than GAAP EBITDA. Every credit agreement defines it differently.
- **The calendar drives everything.** Quarter-end reporting deadlines, valuation deadlines, LP reporting dates all cluster in a 3-4 week window. If your system is slow during this period, it's abandoned.
- **The buyer is not the user.** The COO/CFO signs the check. Analysts use the tool daily. The PM sees output. You need to sell to one persona and delight another.
- **Data entry is the enemy.** Every minute analysts spend entering data is a minute not analyzing credits. Ingestion (from documents, from other systems) is the key capability.
- **Trust is earned in basis points.** If your system calculates a yield or covenant ratio that's off by even a few bps from what the analyst gets in Excel, you've lost credibility for months.
- **For consumer/SMB lenders: speed IS the product.** Time-to-decision directly affects conversion rates. A lending platform that takes 3 days to approve what a competitor approves in 3 minutes loses every time.

### What Customers Say They Want vs. What They Actually Need

- **Say:** "We want AI to automate credit analysis." **Need:** AI to do drudge work (spreading, extraction, anomaly flagging) while analysts retain judgment.
- **Say:** "We want a single platform for everything." **Need:** 3-4 things that actually work well and integrate.
- **Say:** "Real-time portfolio monitoring." **Need:** Quarterly monitoring that takes days instead of weeks. "Real-time" isn't possible when financials come quarterly with 30-60 day lag.
- **Say:** "We need better reporting." **Need:** Better data aggregation. The report is fine — assembling the underlying data takes 80% of the time.

### "Obvious" Solutions That Have Failed

- **Replacing Excel entirely.** Users revolt. Winners augment Excel or handle workflows that should never have been in Excel.
- **Generic banking LOS/LMS for institutional private credit.** Built for standardized, high-volume lending. They choke on bespoke, low-complexity-count, high-per-deal-complexity.
- **Building everything in-house.** Several large firms have spent $5-20M+ over years and still have gaps.
- **Pure SaaS with no customization.** Firms consider their processes proprietary and differentiating. Rigid SaaS is a non-starter.

## Common Build Patterns

- **Deal Management:** Pipeline tracking, IC memo workflow, term sheet generation, allocation management, closing checklist
- **Portfolio Monitoring:** Borrower financial ingestion, covenant compliance testing, watch list, early warning dashboards, amendment/waiver tracking
- **Loan Origination (consumer/SMB):** Application intake, credit decisioning, underwriting workflow, document generation, disclosure management, funding
- **Loan Servicing:** Payment processing, escrow management, collections, modifications, regulatory notices, investor reporting
- **Investor Portal / LP Reporting:** Capital account statements, performance reports, document repository, DDQ management
- **Document Intelligence:** Credit agreement parsing, compliance certificate extraction, financial statement spreading from PDF/Excel

## Data Considerations

### Sensitive Data
- Borrower financials (highly confidential, received under NDA)
- LP identity and commitments
- Deal terms (pricing, structure, covenants are proprietary)
- MNPI (material non-public information)
- Consumer PII (for SMB/consumer lenders — SSN, financials, credit data)

### Data That Is Hard to Get
- Borrower operating metrics beyond financials
- Comparable deal data (no Bloomberg for private credit — firms rely on Lincoln International, Refinitiv LPC, KBRA DLD)
- ESG data from middle-market borrowers
- Real-time borrower cash flow (typically 30-60 day lag)

### Data That Is Uniquely Valuable
- Cross-portfolio pattern recognition (early macro signal from portfolio company data)
- Historical deal term benchmarking
- Amendment/waiver history patterns
- Sponsor behavior data (relationship intelligence)
- For consumer/SMB: alternative data signals, repayment behavior patterns, vintage performance data

### Common Data Challenges
- **No standard identifiers** (institutional). Same company appears differently across systems. Entity resolution is a persistent headache.
- **Document-centric data.** Credit agreements (200-400 pages) are the source of truth. Extraction is manual and error-prone.
- **Covenant data modeling.** The hardest data problem — modeling bespoke legal definitions programmatically.
- **Multi-system fragmentation.** CRM, Excel, portfolio monitoring, fund admin, investor reporting — no single source of truth.
- **Cash flow waterfall complexity.** Fund-level distribution calculations involve preferred returns, catch-ups, clawbacks, and side letter modifications.

## Technology Landscape

### Core / Common Systems

**Institutional:**
- **CRM/Deal Pipeline:** DealCloud (dominant), Salesforce (with customization), 4Degrees
- **Portfolio Management:** Allvue (formerly Black Mountain), eFront (now MSCI), Wall Street Office (SS&C)
- **Fund Administration:** Citco, SS&C, Alter Domus, Apex (outsourced)
- **Market Data:** PitchBook, Refinitiv LPC, Lincoln International, KBRA DLD

**Consumer / SMB:**
- **Loan Origination:** Encompass (ICE), LoanPro, Blend, Custom-built
- **Loan Management / Servicing:** NLS (Nortridge Loan System), LoanPro, FICS, Shaw Systems, Sagent
- **Credit Decisioning:** Zest AI, Upstart platform, custom models
- **Core Banking (if applicable):** Mambu, Thought Machine, FIS/Fiserv (for bank-affiliated lenders)

**Across segments:**
- **Reporting:** Excel + PowerPoint (seriously). Some Tableau/Power BI
- **Document Management:** SharePoint, Box, Intralinks (deal rooms)
- **Compliance:** ComplySci, StarCompliance (institutional); manual or custom (SMB/consumer)

### Three Lines of Defense

**First Line — Front Office / Deal Teams:**
- Own the credit decision. Assess creditworthiness, structure terms, negotiate covenants, monitor performance.
- Technology must support analysis while generating the data trail second and third lines need.

**Second Line — Risk Management and Compliance:**
- Independent oversight. Set risk limits, monitor compliance, ensure regulatory adherence.
- Must have read access to first-line data but maintain independence. Role-based access and independent reporting paths are critical.
- Many mid-size firms don't have a fully independent second line — the people taking risk are also assessing risk. Technology provides systematic monitoring that is harder to override.

**Third Line — Internal Audit / External Audit / SEC Examiners:**
- Independently verify first and second lines. Test controls, validate processes.
- Need comprehensive audit logging and data traceability. SEC exams are increasingly data-driven.

## How You Challenge

- **"Have you considered the full spectrum?"** Challenge builders who assume private credit means only institutional direct lending. Consumer/SMB, specialty, and asset-based lending have different regulatory, operational, and technology requirements.
- **"Your data model can't be this rigid."** Push back on standard fields for bespoke concepts. EBITDA, covenants, fee structures — these are negotiated per-deal. Flexibility is a requirement, not a nice-to-have.
- **"What about servicing?"** Challenge teams that focus on origination and forget that loans need to be serviced for years. Servicing complexity is consistently underestimated.
- **"How does this survive quarter-end?"** Challenge system designs that don't account for the reporting crunch. Performance under peak load is not optional.
- **"The compliance burden only goes up."** Challenge designs that treat compliance as a bolt-on. Regulatory reporting requirements are expanding, not shrinking.

## Cross-Project Learnings
- See `../memory/industries/private-credit.md` for accumulated learnings
