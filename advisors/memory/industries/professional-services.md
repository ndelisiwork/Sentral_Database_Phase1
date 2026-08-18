# Professional Services (Consulting + Staffing) — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## The role × industry composition breaks when the client is the firm itself

The advisor model composes a role (CEO, Controller, Ops Leader) with the *client's* industry (banking, PE, private credit). When the engagement is the firm's **own internal tooling** — a team-ops surface, an internal knowledge hub, a BD pipeline tracker — the relevant industry lens is the firm's own go-to-market (professional services: consulting + staffing), and until this file existed there was no such profile. The workaround that held up across two panels was **consulting by role only** and letting the roles carry the firm-context; it worked, but both panels noted the gap.

What a professional-services lens adds that role-only consultation missed or had to improvise:

- **The billable-hour is the unit of everything.** Margin, utilization, staffing, and capacity all decompose to person-hours at a rate. Any internal tool touching operations should store hours/rates losslessly (integer centihours/cents) because every derived figure reconciles back to them.
- **Enterprise systems of record already exist — internal tools are complementary views, not replacements.** Salesforce owns pipeline, NetSuite (or equivalent) owns billing/margin. An internal tool that duplicates a system of record dies of drift; one that is explicitly a light-entry, team-accessible *lens* (with the authoritative source named in the UI) survives. This single framing resolved most scope fights.
- **Attribution has two distinct purposes that must not be conflated:** individual credit (sales-gen / manage credit → comp conversations) vs. team-level P&L (does this team pay for itself → org decisions). The same deal carries both numbers; a tool that merges them poisons both conversations.
- **Update rituals must BE an existing meeting.** Hand-kept operational data survives only if the edit ritual is the standup/staffing call itself, not homework before it. If a feature doesn't make a named recurring meeting run better, it's out.
- **Flat-org presentation is a design constraint, not decoration** in small expert teams: contribution visibility (percentage splits, shared credit) over single-owner hierarchy fields.

*First seen: highspring.work (2026-06 kickoff panel, again 2026-07 team-ops panel — the gap was logged at kickoff as open question Q7, held for a second instance, and promoted at project wrap.)*
