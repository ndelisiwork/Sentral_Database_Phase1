# Advisor Registry

## Purpose

Advisors are domain and business experts who get **consulted**, not agents who own a pipeline phase. They bring perspectives that technical agents don't have — industry knowledge, business strategy, operational reality, stakeholder dynamics.

Advisors are **composable**. A role (e.g., CEO) and an industry (e.g., healthcare) combine at consultation time to create a composite perspective. A healthcare CEO thinks differently than a finance CEO, even though they share CEO-level concerns.

## Available Roles

| Role | File | Perspective |
|------|------|-------------|
| CEO | `roles/ceo.md` | Market direction, board commitments, "can this be sold?" |
| CFO | `roles/cfo.md` | Budget, cost certainty, financial classification, spend controls |
| Controller / CAO | `roles/controller.md` | GAAP/ASC compliance, audit-trail integrity, ICFR/SOX SOD, period close, tie-out to authoritative sources |
| Business Analyst | `roles/business-analyst.md` | Economic impact, revenue strategy, data accessibility |
| Operations Leader | `roles/operations-leader.md` | Process integrity, compliance, manual work reduction, SOP defense |
| Risk Analyst | `roles/risk-analyst.md` | Downside scenarios, portfolio risk, data-driven decisions, policy discipline |
| Investment Manager | `roles/investment-manager.md` | Return thesis, market capture, 5-7 year horizons, utilization |
| Business Development | `roles/business-development.md` | Relationships, sellability, market signal, buyer identification |

## Available Industries

| Industry | File | Key Context |
|----------|------|-------------|
| Private Credit | `industries/private-credit.md` | Bespoke lending, covenant complexity, fund structures + consumer/SMB fintech |
| Banking | `industries/banking.md` | Chartered/examined, core system integration, tiered by international/national/regional/community |
| Private Equity | `industries/private-equity.md` | Buy-and-improve, fund lifecycle, portfolio company data normalization |
| Commercial Insurance | `industries/commercial-insurance.md` | Brokerage/distribution side (broker represents the client, not the carrier); producer-vs-adjuster-vs-underwriter separation, loss-run vocabulary (paid/reserve/incurred/loss ratio), claim lifecycle + status taxonomy, reserve-disclosure sensitivity, multi-client book scoping |

## How the Planner Convenes a Panel

1. **Assess the project domain.** What industry is this in? What business functions does it touch?
2. **Propose a panel.** Select 2-5 advisors by composing relevant roles with the applicable industry lens. State who you're consulting and why.
3. **Ask the human for input.** "I'd consult [roles] through a [industry] lens. Who else should weigh in? Anyone I'm missing?" The human knows their client and stakeholders — they may add or remove advisors.
4. **Consult each advisor.** Load the role profile + industry profile together. Ask the advisor's standard questions. Surface their challenges and red flags.
5. **Synthesize into planning inputs.** The Planner takes advisor input and uses it to sharpen scope, acceptance criteria, and priority. Advisor concerns become explicit requirements or documented risks.

## When to Consult Advisors

- **Project kickoff** — always. The panel shapes what gets built.
- **Scope changes** — when the human introduces new requirements or pivots direction.
- **Data modeling** — the Data Strategist may want an advisor's perspective on what metrics matter to this industry/role.
- **Architecture decisions with business impact** — the Architect may consult advisors when a technical tradeoff has business consequences.
- **Any time the Planner is uncertain about "why."** If the Planner can't articulate why a feature matters to the end user or business, an advisor can bridge that gap.

## How Advisors Self-Update

After each project, advisors capture learnings in `advisors/memory/`:
- **Role learnings** (`memory/roles/[role].md`) — patterns that apply across industries for this role
- **Industry learnings** (`memory/industries/[industry].md`) — patterns that apply across roles for this industry

Learnings should be:
- **Generalized** — useful for future projects, not specific to one client
- **Actionable** — "always ask about X" or "watch out for Y" rather than narrative
- **Accumulated** — add to existing entries, don't overwrite. Knowledge compounds.

## Adding a New Role or Industry

1. Copy the appropriate template (`_role-template.md` or `_industry-template.md`)
2. Fill in all sections — leave nothing as placeholder text
3. Create a corresponding memory file in `memory/roles/` or `memory/industries/`
4. Add a row to the table above
