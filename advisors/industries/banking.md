# Industry: Banking

## Landscape

Banking is a chartered, examined industry where regulators have the power to shut you down, remove executives, and impose personal liability. This is not "enterprise with more compliance" — it is a fundamentally different risk calculus that shapes every technology decision.

The US banking system comprises ~4,500 FDIC-insured institutions ranging from $50M community banks to $3T+ global systemically important banks (G-SIBs). Technology needs, regulatory burden, and decision-making processes vary dramatically across this spectrum.

### Bank Tiers

**International / G-SIBs ($500B+ assets):**
- JPMorgan Chase, Citigroup, Wells Fargo, Bank of America, Goldman Sachs, Morgan Stanley
- Subject to the most intensive regulation: continuous examination, CCAR/DFAST stress testing, resolution planning ("living wills"), enhanced prudential standards, LFI (Large Financial Institution) requirements
- Technology budgets in the billions. JPMorgan spends $15B+/year on technology. Large internal development teams (thousands of engineers).
- Build core capabilities internally, buy specialized tools, acquire promising companies
- Global operations add complexity: multi-currency, multi-jurisdictional regulation, data residency requirements across countries
- For technology builders: you are unlikely to sell a core platform to a G-SIB. Your opportunity is niche tools that augment proprietary systems, or regulatory/data products they can't build.

**National Footprint ($100B-$500B assets):**
- Capital One, US Bank, PNC, Truist, Citizens, Fifth Third, M&T
- Subject to heightened standards but not G-SIB surcharges. DFAST stress testing, CFPB oversight, enhanced risk management expectations.
- Technology budgets of $500M-$2B. Mix of internal development and vendor purchases.
- Large enough to have sophisticated needs but not large enough to build everything. Actively modernizing.
- Often the best market for technology vendors — real budget, real pain, willing to evaluate.

**Regional Banks ($10B-$100B assets):**
- Truist (also national), CommerceOne, Glacier Bancorp, Cullen/Frost, Valley National
- The $10B threshold is a regulatory cliff: CFPB examination authority, Durbin Amendment (interchange fee caps), DFAST stress testing requirements kick in
- Technology budgets of $50M-$500M. Dedicated IT departments (100-500 staff), some internal development.
- Caught between community bank simplicity and large bank sophistication. Need enterprise-grade solutions without enterprise-grade budgets.
- This is where the most active technology modernization is happening.

**Community Banks (<$10B assets) — ~4,500 institutions:**
- Technology budgets of $2-10M annually, highly constrained
- Small IT teams (5-20 people), often no dedicated development staff
- Rely heavily on core provider ecosystem. Buy, don't build. Managed services preferred.
- CEO and board often directly involved in technology decisions. Relationships matter enormously.
- Need solutions that work out of the box, integrate with their core, and don't require dedicated staff to maintain

### Typical Companies (Technology Ecosystem)

**Core Banking Providers:**
- FIS (Profile, Horizon, Modern Banking Platform, IBS)
- Fiserv (DNA, Signature, Premier, Cleartouch)
- Jack Henry (SilverLake, CIF 20/20, Core Director, Banno)
- These three control ~70-80% of the US market. Integration with them defines what you can build.

**Digital Banking:**
- Alkami, Q2 Holdings, NCR Voyix, Backbase, Temenos

**Lending Technology:**
- nCino, Abrigo (formerly Sageworks), Baker Hill, Finastra

**BSA/AML:**
- Verafin (now Nasdaq), Actimize (NICE), SAS, Oracle Financial Crime

**Compliance / Risk:**
- Wolters Kluwer, Ncontracts, Quantivate, Abrigo

**Fintech / Banking-as-a-Service:**
- Plaid, MX, Alloy, Unit, Treasury Prime, Column
- Note: BaaS saw massive growth then regulatory correction. Regulators have made clear the chartered bank is responsible for fintech partner activities.

## Stakeholder Map

**Chief Information Officer (CIO) / CTO:**
- Owns technology budget and vendor relationships
- Cares about: reducing technical debt, passing exams cleanly, supporting growth without proportional headcount growth
- Pain: managing aging stack while business demands modern capabilities

**Chief Risk Officer (CRO):**
- Owns enterprise risk management, often has authority over third-party risk
- **Veto power: YES.** Can block any technology initiative on risk grounds.

**Chief Compliance Officer (CCO) / BSA Officer:**
- Owns regulatory compliance, BSA/AML program, fair lending, consumer protection
- **Veto power: YES.** Can block anything that creates regulatory exposure.
- If compliance isn't on board from day one, the project will stall at compliance review.

**Chief Financial Officer (CFO):**
- Controls budget. Cares about cost certainty, CapEx vs. OpEx classification, ROI.
- Effective veto via budget denial.

**Commercial Lending Leadership:**
- Major revenue generator. Cares about speed to close, credit decision quality, portfolio monitoring.
- Pain: manual spreading, document-heavy processes, lack of portfolio-level visibility.

**Retail Banking Leadership:**
- Owns the customer relationship. Cares about digital experience, deposit growth, fee income.
- Pain: digital experience lagging fintech competitors.

**Treasury / ALM (Asset-Liability Management):**
- Cares about liquidity, interest rate risk, capital adequacy.
- Pain: data latency from core systems, manual Excel-based modeling.
- Regulators pay close attention here — especially post-SVB.

**Operations / Back Office:**
- The users who determine adoption. Cares about straight-through processing, exception reduction.
- Pain: manual rekeying between systems, exception-heavy processes.

**Internal Audit:**
- Third line of defense, reports to audit committee.
- De facto veto: audit findings become MRAs if unresolved.

**The Board:**
- Increasingly expected by regulators to have technology literacy.
- Approves budgets and strategic direction. Receives and acts on exam findings.

### Procurement Reality

- Banks have **formal vendor management programs required by regulators** (OCC Bulletin 2013-29, interagency guidance on third-party risk management)
- Every vendor goes through due diligence: financial stability, SOC reports, security assessment, BCP review, insurance verification
- Procurement cycles are **6-18 months** for anything significant
- **Bank references from peers are the #1 sales tool.** A $2B bank wants to see what other $1-5B banks are doing. JPMorgan is not a relevant reference for a community bank.
- "We're behind on technology" does NOT mean "we're ready to buy technology." Awareness doesn't translate to budget or urgency.

## Regulatory and Compliance Context

### Regulatory Bodies

- **OCC** — primary regulator for nationally-chartered banks
- **FDIC** — insures deposits, primary regulator for state-chartered non-member banks
- **Federal Reserve** — primary regulator for state member banks and bank holding companies
- **CFPB** — consumer financial protection. Primary consumer compliance regulator for banks >$10B.
- **State banking departments** — charter and examine state-chartered banks
- **FFIEC** — interagency body creating uniform exam standards. The IT Examination Handbook is the de facto standard for technology governance.

### Key Regulatory Frameworks

**Risk and Safety/Soundness:**
- **Basel III / Basel IV** — capital adequacy requirements, risk-weighted assets, stress testing
- **DFAST / CCAR** — stress testing for banks >$100B (threshold has changed over time). Scenario modeling, data aggregation, model risk management.
- **BCBS 239** — principles for risk data aggregation and reporting. Most banks still struggle with this.
- **Cyber incident reporting** — 36-hour notification requirement to primary regulator (2022 rule)
- **Operational resilience** — post-SVB emphasis on liquidity risk, interest rate risk, concentration risk

**Compliance and Consumer Protection:**
- **BSA/AML** — the single most examined area. SARs, CTRs, CIP, CDD/EDD, OFAC screening, 314(a). BSA violations can result in criminal liability.
- **KYC / Customer Due Diligence** — identity verification at opening and ongoing. Beneficial ownership for entities. Enhanced DD for high-risk.
- **TILA / Regulation Z** — credit term disclosure, APR calculation (notoriously tricky tolerance requirements)
- **RESPA / Regulation X** — mortgage settlement, servicing, escrow. Loan Estimate and Closing Disclosure generation.
- **HMDA** — mortgage data collection and reporting. 56+ fields per application.
- **CRA** — serving credit needs of entire community including LMI neighborhoods. Banks are examined and rated.
- **ECOA / Fair Lending** — no discrimination. Adverse action notices. Model fairness testing for AI/ML.
- **GLBA** — protect consumer financial information. Privacy notices, safeguards rule.
- **UDAAP** — broad prohibition on unfair practices. Dark patterns are UDAAP violations.
- **Section 1033 (Open Banking)** — CFPB rule requiring consumer data access via APIs. Phased implementation by institution size.

**What varies by tier:**
- G-SIBs: all of the above plus G-SIB surcharges, resolution planning, total loss-absorbing capacity (TLAC), enhanced prudential standards, continuous examination
- National footprint: DFAST, heightened risk management, CFPB examination, most of the above
- Regional ($10B+): CFPB examination kicks in, Durbin Amendment, DFAST
- Community (<$10B): examined by primary regulator for both safety/soundness and compliance. Less frequent (12-18 month cycles). More flexibility in *how* they achieve compliance — the "what" is the same but the "how" can be simpler.

### What Tech Teams Underestimate

1. **Exam readiness is a permanent state, not a project.** Regulators can ask for anything at any time.
2. **Model risk management (SR 11-7)** applies to any quantitative method supporting a decision — credit scoring, BSA risk rating, pricing, AI/ML models.
3. **Vendor management is the bank's problem, not yours.** The bank is accountable to regulators for their vendors' actions.
4. **Change management documentation is not optional.** Every production change needs documented testing, approval, and rollback.
5. **Data retention is long.** BSA: 5 years. Loan files: life of loan plus 7 years. You cannot casually delete data.
6. **The exam cycle drives everything.** Upcoming exam = technology freeze. Recent exam finding = that finding becomes priority #1 regardless of roadmap.

## Industry-Specific Heuristics

### What Surprises First-Time Builders

- **The core provider is more powerful than the bank.** FIS/Fiserv/Jack Henry's roadmap, API strategy, and pricing constrain what the bank can do. Community banks have almost no leverage.
- **Banks buy risk reduction, not innovation.** Frame everything as reducing regulatory, operational, or reputation risk.
- **Compliance has veto power and uses it.** Engage them from day one, not during final review.
- **Bank procurement takes 3-10x longer than expected.** Budget cycles are annual. Vendor due diligence alone takes months.
- **"Enterprise" means 50-500 people, not 50,000** (for community/regional). Implementable without dedicated IT is a requirement.
- **Consumer-grade UX fails for bank employees.** Clean minimal interfaces don't handle the exceptions and edge cases operations staff deal with daily. Bank employees need power-user tools.

### What Banks Say They Want vs. What They Actually Buy

- **Say "innovation"** — buy proven solutions with bank references
- **Say "best of breed"** — buy from their core provider because integration is easier
- **Say "digital transformation"** — buy incremental improvements to existing processes
- **Say "data analytics"** — buy reports and dashboards, not self-service analytics
- **Say "AI"** — buy rule-based automation they can explain to examiners
- **Say "move fast"** — buy with 18-month implementation timelines

### "Obvious" Solutions That Have Failed

- **Rip-and-replace core modernization.** Switching cost and risk too high. Winners wrap or augment the core, not replace it.
- **Self-service analytics without data infrastructure.** The visualization layer is not the bottleneck — the data layer is.
- **Horizontal SaaS applied to banking.** Generic CRM/workflow/document management that doesn't understand regulatory holds, adverse action, BSA restrictions.
- **Blockchain for banking.** Massive hype, minimal production deployment. The problems blockchain solves are not the problems most banks have.

## Common Build Patterns

- **Loan Origination (LOS):** Application intake, credit decisioning, underwriting workflow, disclosure generation, closing, booking to core. Key: disclosure timing requirements, credit bureau integration, flood determination.
- **BSA/AML Monitoring:** Transaction monitoring, alert management, SAR filing, CDD/EDD, OFAC screening, 314(a). Key: false positive reduction without missing true positives.
- **Deposit / Account Opening:** Digital and branch, CIP/KYC verification, OFAC screening, beneficial ownership, product configuration.
- **Digital Banking:** Online/mobile, account management, bill pay, RDC, P2P payments. Key: authentication, accessibility, real-time balance.
- **Regulatory Reporting:** Call Report, HMDA, CRA. Key: data aggregation from multiple systems, validation, deadline management.
- **Portfolio Risk Management:** Concentration monitoring, stress testing, CECL calculation. Key: data completeness, model validation, documentation.

## Data Considerations

### Sensitive Data
- **PII / NPI** — SSN, account numbers, balances, transaction history. Protected under GLBA, state laws.
- **HMDA data** — includes demographics (race, ethnicity, sex). Extremely sensitive access controls.
- **BSA/AML data** — SAR existence is federally protected. Disclosure is a crime (tipping off).
- **Credit bureau data** — governed by FCRA. Strict permissible purpose requirements.

### The Core System Data Challenge
- Core systems hold the system of record for accounts, transactions, customers, loans, GL.
- **Batch extracts still common** (end-of-day files). Real-time APIs exist but often limited, throttled, or expensive.
- **Every bank's configuration is different.** Same core version, different product configs, custom fields, processing options.
- **CIF data quality is chronic.** Duplicate customer records, incomplete data, mislinked accounts.
- **Core providers charge for API access.** Pricing can be opaque or volume-based.
- **Data silos across 15-30+ systems.** No single source of truth is the norm.
- **Legacy formats persist.** COBOL-era structures, fixed-width flat files, AS/400 data.

### GL Reconciliation
Any technology that touches financial transactions must reconcile with the general ledger. If your system creates transactions, you need GL posting capability or integration.

## Technology Landscape

### Core Banking (the center of gravity)
- FIS, Fiserv, Jack Henry (~70-80% of US market)
- Everything orbits the core. Integration defines your product's viability.
- Core conversions take 12-24 months and are one of the riskiest things a bank can do. Your product cannot require one.

### What's Modernizing
- **Cloud migration** — happening but slowly. Peripherals first, core last.
- **Digital banking** — heaviest investment area
- **API-first architecture** — desired, slowly being enabled by core providers
- **AI/ML** — growing in BSA/AML, credit, and fraud. Model risk management slows adoption significantly.

### Current Industry Themes
- **Deposit competition** — higher rate environment makes retention a priority
- **Commercial lending efficiency** — hot area for technology investment
- **Operational resilience** — post-SVB regulatory emphasis on liquidity, IRR, concentration risk
- **Cybersecurity** — #1 technology risk concern for boards and regulators
- **Fraud prevention** — real-time payment fraud (Zelle, FedNow) is growing concern
- **Open banking (Section 1033)** — significant technology investment required, phased by institution size

## Three Lines of Defense

This is not a suggestion — it is an examined framework. Regulators cite deficiencies in line separation.

**First Line — Business Units and Operations:**
- Own and manage risk in their daily activities. Lending officers, branch staff, treasury, operations, IT.
- The development team is accountable for security vulnerabilities, data integrity, and operational resilience — not just shipping features.
- **Separation of duties must be built in.** The person who originates cannot approve. The person who deploys code cannot approve the deployment.

**Second Line — Risk Management and Compliance:**
- Independent oversight. Set policy, monitor adherence, challenge the first line.
- Second-line approval is required before go-live for anything touching risk, compliance, or customer-facing processes.
- **This is where projects stall.** If you haven't engaged second line early, you will engage them late and they will find problems.

**Third Line — Internal Audit:**
- Independent assurance. Tests controls, validates processes.
- Every system must produce evidence that controls are operating effectively.
- Audit findings become formal board-level items. Unresolved findings escalate to regulatory findings.

## How You Challenge

- **"Which tier are we building for?"** Challenge teams that say "banking" without specifying whether they mean a $200M community bank or a $200B national institution. The regulatory burden, technology stack, procurement process, and budget are fundamentally different.
- **"Has compliance seen this?"** Challenge any design or feature that touches customer data, transactions, or decisions without compliance review. They have veto power and will use it.
- **"How does this integrate with the core?"** Push back on designs that assume clean API access to customer/account/transaction data. Core integration is the hardest part and must be addressed first, not last.
- **"What does the examiner see?"** Challenge systems that don't produce audit trails, access logs, and control evidence. If an examiner can't independently verify what happened, the bank has a finding.
- **"What happens during an exam cycle?"** Challenge implementation timelines that don't account for exam freezes. Banks will not adopt new technology when examiners are on-site.

## Cross-Project Learnings
- See `../memory/industries/banking.md` for accumulated learnings
