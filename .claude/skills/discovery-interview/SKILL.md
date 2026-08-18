---
name: discovery-interview
description: Design a structured stakeholder interview that defines the "what" of a UI or product surface before building it — a sectioned question instrument with load-bearing markers, a defaults-so-nothing-blocks scope pass, a two-round structure, and a data-fit check on any provided sample. Use when a stakeholder wants a UI/tool/app built and you need to elicit scope, screens, behavior, and acceptance criteria from them. NOT for interviewing a domain SME to build an advisor profile (that's expert-interview), and NOT market research.
---

# Discovery Interview

## When to Use
- A stakeholder asks for a UI, tool, app, or feature and the "what" is still fuzzy — you need to turn intent into scope, screens, and behavior before the Architect designs anything.
- Kicking off a build where the sponsor is a domain/operational expert (a head-of-function), not a product owner — they know the domain cold but haven't specified the product.
- You've been handed a sample dataset "to build around" and need to confirm it actually fits the use case.
- You need testable acceptance criteria that the Planner → Architect → Tester chain can run on.

Not for: interviewing an SME to distill a role × industry advisor profile (use `expert-interview`), or validating market demand (that's advisor-panel + research).

## Overview
This skill encodes how to run a **stakeholder UX/product discovery interview** — the conversation that produces the *"what"* of a build (scope, screens, agent/behavior, acceptance criteria) so downstream agents design and build to something concrete. Its output is an interview *instrument* plus the scope and open-questions docs it feeds. It is **not** an SME knowledge-extraction interview (that's `expert-interview`, which produces an advisor profile — different purpose, different spine), and it is **not** market research. The distinguishing move: it treats "nothing blocks the build" as a design goal — every unanswered question gets a documented default so implementation proceeds in parallel with clarification.

## Key Patterns

### Research before questions
**Context:** Unfamiliar domain, or a stakeholder whose role you might be modeling wrong.
**Approach:** Run a short Researcher fan-out (domain + any brand/reference sources) *before* drafting the instrument. Domain research routinely surfaces a reframing insight that changes the questions themselves — the single highest-leverage input. Fold what you learn into confirm-or-correct prompts at the top of the interview ("We understand X — ✅ or ✏️?") rather than open questions.
**Example:** Research revealed the intended user was a *relayer* of status, not the *owner* of it — reframing the whole tool from "workflow" to "read + summarize + advise" before a single question was written.

### The section spine
**Context:** Any UI/product discovery.
**Approach:** Walk a fixed spine so nothing structural is missed: **Context/why-now → The user → Scenarios (concrete "walk me through the last time…") → Data reality → What-matters-most-at-a-glance → Behavior/the agent → Platform constraints → Confidentiality & compliance → Definition of done.** End on "the demo is a success if the user can, in under a minute, ______" — that sentence becomes the headline acceptance criterion.

### Load-bearing markers
**Context:** A busy stakeholder who won't answer 40 questions evenly.
**Approach:** Tag questions so they can triage: **⭐ load-bearing** (changes scope), **🔒 confidentiality/compliance**, **📊 defines the dataset**. Tell them up front to prioritize the ⭐s. A partially-answered interview that nails the ⭐s beats a fully-answered one that doesn't.

### Defaults so nothing blocks
**Context:** Interviews always come back partial; waiting for complete answers stalls the build.
**Approach:** For every open question, write a **documented safe default** into the scope doc and proceed. Maintain a separate **open-questions punch list** that says, per item, *why it matters* and *the default we're building against* — so answering sharpens the build rather than unblocking it. Run it as **two passes**: v1 (partial) → scope + punch list → round 2 folds in; anything still blank keeps its default.

### Data-fit check on provided samples
**Context:** A stakeholder hands over a dataset "to build around."
**Approach:** Before scoping anything on it, profile it for **use-case fit** (distinct from data quality): name the two or three domain concepts the project is *about*, then confirm the columns actually express them. If they don't, surface the mismatch immediately and decide explicitly (synthesize, source the real data, or remap). (See antipattern "Sample Data Assumed Representative Without Profiling Against the Use Case.")

### Pick the delivery mode deliberately
**Context:** How the instrument gets answered.
**Approach:** Three modes — **async fillable doc** (default for busy execs; they answer in their own time), **facilitator script** (you or the stakeholder runs it live), **interactive** (you conduct it turn-by-turn). Match to stakeholder availability, not preference. Async fillable + the two-pass structure is the reliable default.

## Common Pitfalls
- **Confusing it with `expert-interview`.** That skill extracts an SME's mental model into an advisor profile. This one extracts a stakeholder's product intent into a build spec. Reaching for the wrong one produces a nicely-structured artifact that answers the wrong question.
- **Letting blanks block the build.** If the plan stalls waiting for a fully-answered interview, the defaults pattern wasn't applied. Blanks are inputs to defaults, not gates.
- **Solutioning before the problem.** A stakeholder who arrives with a UI in mind — unpack the problem first; the first idea is rarely the right scope.
- **Trusting a provided dataset without a fit check.** A file named for the domain isn't the domain; read the columns.
- **Even-weighting a long instrument.** Without ⭐ markers a busy stakeholder answers the easy questions and skips the scope-movers. Mark them.

## Dependencies
- Pairs with the **Researcher** (fan-out before drafting), the **Planner** (turns answers into scope + acceptance criteria), and the **advisor panel** (business-lens questions the interview should carry).
- Sibling skill: `expert-interview` (the SME→advisor-profile counterpart — reach for it, not this, when the goal is an advisor profile).
- Related memory: antipattern "Sample Data Assumed Representative Without Profiling Against the Use Case"; pattern "Ground the Agent in Read-Only Tools" (when the build includes a conversational agent over the elicited data).

## Files in This Skill
- `SKILL.md` — This file (the interview method, section spine, and patterns).
