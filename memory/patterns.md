# Proven Patterns

Patterns that have worked well across projects. Default to these unless you have a specific reason not to.

> **Scanning first?** See [memory/index.md](index.md) for a scannable list of all entries across patterns, antipatterns, and decisions.

<!-- 
FORMAT FOR NEW ENTRIES:

## [Pattern Name]
**Learned from:** [Project name or context]  
**Date added:** [YYYY-MM-DD]  
**Domain:** [e.g., API design, state management, database, testing]

**Context:** When you're facing [situation]...
**Pattern:** Do [this approach]...
**Why it works:** [Explanation of why this is better than alternatives]
**Caveats:** [When this pattern does NOT apply]
-->

---

## Scope Integration Features by Tracing Seams — "Separate" Often Means "Unwired," Not "Unbuilt"
**Learned from:** highspring.work data-team — "make Won Work auto-populate from the Pipeline" LOE (2026-07-08; see [the highspring-work-showcase retrospective](project-retrospectives/highspring-work-showcase.md))
**Date added:** 2026-07-08
**Domain:** Scoping / LOE estimation, incremental architecture

**Context:** An owner asks to connect two features that read as independent — "make X auto-populate from Y," "have Z follow on from W," "these two tabs should talk." The instinct is to estimate from the UI framing (two separate screens ⇒ a new subsystem).
**Pattern:** Before quoting LOE, **trace the data model and write paths for existing seams** — shared/nullable FKs, seed or backfill migrations, prefill-capable shared form components, existing enum/stage values, polymorphic links. Incremental builds accrete latent connective tissue (an FK added "for later," a one-off backfill, a form component with an optional prefill prop). Estimate from the schema, not the screens. The real work is usually a *trigger + prefill + a guard*, not a build.
**Why it works:** Validated here: "Won Work as a follow-on from Pipeline" looked like a new subsystem but came in at ~half-day because `engagement.opportunity_id` (FK), attribution seed-from-opp logic (endpoint + a backfill migration), a won-deal dropdown, and a prefill-capable `EngagementFields` all already existed from prior increments. Reading the code turned a vague "big?" into a confident "Small," and the estimate held.
**Caveats:** The symmetric risk is assuming seams exist when they don't — so actually read the code, don't assume plumbing. One validated instance so far; treat as a strong default to *check*, not a guarantee the work is cheap. Pairs with [[Inject the Source Resolver as a Closure So a New Data Source Is a Lookup Swap]] (its build-time twin) and the additive-first sequencing patterns.

## Service-Manager Env Injection Differs — pm2 Has No EnvironmentFile Equivalent
**Learned from:** highspring.work data-team self-host, macOS/pm2 deploy path (ADR-008; see [the highspring-work-showcase retrospective](project-retrospectives/highspring-work-showcase.md))
**Date added:** 2026-07-07
**Domain:** Deployment, service management, secrets

**Context:** Porting a self-hosted service from one process manager to another (here systemd → pm2 on macOS). The systemd unit loaded secrets via `EnvironmentFile=/etc/data-team.env`, so the app just read `process.env`. pm2 has **no `EnvironmentFile` directive** — `pm2 start` inherits only the ambient shell env, and `pm2 restart` caches the env from *first start* (stale until `--update-env`). Naively porting the unit leaves the service running with missing/insecure defaults, silently.
**Pattern:** Make the pm2 **ecosystem config self-load the same env file** the systemd unit used: a `.cjs` ecosystem file that reads/parses the KEY=VALUE file and spreads it into the app's `env` block, failing loud if the file is absent (never falling back to the dev helper's insecure defaults). One `pm2 start deploy/ecosystem.config.cjs` then has correct env with no "remember to `source` first" ritual; document `pm2 restart <name> --update-env` for env changes. Keep the file path overridable (`DATA_TEAM_ENV_FILE`) for hosts that don't use `/etc`.
**Why it works:** Both service managers now read one on-disk secrets file (single source of truth), secrets stay out of the repo, and the start command is idempotent and self-contained. Fail-loud-on-missing prevents the silent-insecure-default trap that the dev-only helper (`dev-local.sh`) deliberately allows.
**Caveats:** pm2's env caching means an env-file edit needs `--update-env` on restart (a code-only redeploy doesn't). Keep the host awake (macOS sleep drops the tunnel + the pm2 process's usefulness). Pairs with [[Deployed Environment ≠ Dev Shell]] (service managers don't inherit your interactive PATH/env) and [[Verify at Runtime, Not Just at Source]].

## Render-and-Screenshot Verification for Visual Work
**Learned from:** highspring.work Increment 1, Falcon case-study rebuild (see [the highspring-work-showcase retrospective](project-retrospectives/highspring-work-showcase.md))
**Date added:** 2026-06-19
**Domain:** Front-end / UI craft, verification

**Context:** When the deliverable is a visual artifact (a page, a component, a deck) and "correct" means *looks right at the craft bar*, not just *compiles*.
**Pattern:** Build, then actually render it and look before declaring done. With a headless browser available, serve the build and screenshot it (`chrome --headless=new --screenshot=out.png --window-size=W,H <url>`), then read the image. Screenshot the cover/top, then a full-height pass for the long-form content. Catch contrast, density, and layout problems the same way the user will see them.
**Why it works:** A green build and passing lint/QA gates verify *structure and rules*, not *craft*. The first Falcon build passed every gate and was still rejected as "a better word document." A 30-second render surfaced both the craft gap and a concrete cascade bug (navy title on navy cover, a heading that never set its own color) that no gate caught. Looking is cheap; re-doing rejected work is not.
**Caveats:** Needs a renderable target (local server or static file) and a browser binary; check `/Applications` or `node_modules/.bin` first. For absolute-path assets, serve the build (`astro preview`) rather than opening `file://`. Pair with [[Reusable-Kit Oversimplification Below the Craft Bar]] — rendering is how you catch the over-simplification before the user does.

## Buyer-Decision Read for Investment-Decision Artifacts
**Learned from:** Productization-pitches engagement, system.html buyer-test pass (see [context/engagements/productization-pitches.md](../context/engagements/productization-pitches.md))
**Date added:** 2026-05-19
**Domain:** Process, sales artifacts, pitch review, agents (advisor system)

**Context:** When a pitch artifact (internal capability brief, partner ask, investment memo, external sales deck) exists in draft form and you're about to ship it to people who will make a fund/no-fund decision.
**Pattern:** Run two distinct review lenses, in this order. First, **audience-perspective review** — adopt the target audience's role × industry (e.g., CEO × consulting, CFO × consulting) and ask "is this content right for my domain?" This is what the advisor panel already does. Second, **buyer-decision read** — adopt a specific stance: *"I have to write the check with my own money. Would I?"* Walk the artifact top to bottom in that stance and surface only commitment-gaps, not content-gaps. These two reviews catch fundamentally different problems and the second is sharper. Don't skip it because the first one passed.
**Why it works:** Persona reviews evaluate fit ("does this content speak to my domain concerns?"). Buyer reads evaluate commitment ("would I write a check after reading this?"). The buyer test consistently surfaces five gaps that audience-perspective reviews can miss or under-weight: (1) absent or vague cost specificity — buyer cannot approve a verb; (2) activity-metric proof instead of business-impact proof — counts of artifacts produced rather than dollars/hours/wins/renewals; (3) buried strongest content — the section that would close the deal sitting at 80% scroll depth; (4) missing risk discussion — "what could kill this and how would we respond"; (5) missing cost-of-inaction frame — what happens if the buyer says no, not just what happens if they say yes. The buyer test surfaces these because the buyer's question is concrete and stakes-loaded in a way that domain-perspective questions are not.
**Caveats:** Apply when the artifact's purpose is a commitment decision (fund, approve, prioritize, retain). Low-stakes informational artifacts don't warrant the second pass. The buyer read is only useful if the reviewer can *genuinely* adopt the "my own money" stance — generated buyer critiques without that stance regress to audience-perspective findings rephrased. Synthesizes two adjacent observations from earlier in the same engagement: that author-facing content drifts into pitch artifacts unnoticed, and that the advisor panel should be invoked on draft artifacts before shipping rather than after.

---

## Brief-Review-Before-Planner-Intake
**Learned from:** Engagement-context-layer-build, v1→v2 brief review pass (see [context/engagements/engagement-context-layer-build.md](../context/engagements/engagement-context-layer-build.md); brief preserved in git history)
**Date added:** 2026-05-07
**Domain:** Process, agents, scoping discipline

**Context:** When a non-trivial brief was produced in a single design session — by you, a teammate, or an external tool — and is about to go to the Planner.
**Pattern:** Insert a fresh-eyes challenge pass between brief production and Planner intake. A reviewer reads the brief against the framework's specific surfaces ([.claude/skills/README.md](../.claude/skills/README.md) criteria, agent role boundaries in [agents/](../agents/), hook semantics, relevant [memory/](.) entries) and surfaces gaps *before* scoping locks them in. Distinct from Researcher briefing (which feeds the brief) and Planner scoping (which consumes it). Sits in the gap.
**Why it works:** The author of v1 has too much context loaded to see what's hand-waved. A reviewer with no ego in v1's design pass spots framework-aware gaps cheaply. The value of the challenge pass is highest immediately after the design pass and before the Planner locks the shape — by the time scoping starts, revisions cost an order of magnitude more (acceptance criteria depend on the assumptions, sequencing depends on them, downstream agents have begun aligning).
**Caveats:** Trivial briefs don't warrant the overhead. Apply when the brief proposes new conventions, new framework surfaces, or multiple new artifacts. Skip when the brief is a single-feature spec inside well-trodden ground. The challenge pass should be done by an agent that *hasn't* seen the v1 design conversation — a fresh Claude session or a different teammate; the same author re-reading their own brief produces softer pushback.

---

## Constructive Friction
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-08  
**Domain:** Agent system, process, quality

**Context:** When an agent is working through a pipeline phase and the human's request or a prior agent's output seems reasonable on the surface.  
**Pattern:** Every agent should actively challenge from its own professional perspective, not just execute. This means questioning assumptions, flagging risks the human may not see, and disagreeing when the agent's domain expertise warrants it. Each agent asks different questions:
- **Planner** challenges scope ("Is this really MVP?"), timeline assumptions, and whether the user is solving the right problem.
- **Architect** challenges requirements that constrain the design unnecessarily, and flags when a "simple" request has hidden complexity.
- **Data Strategist** challenges whether the right data is being captured and whether proposed metrics actually inform decisions.
- **Data Engineer** challenges assumptions about data quality, volume, and pipeline reliability.
- **Implementer** challenges plan feasibility when implementation reveals the design won't work.
- **Tester** challenges the definition of "done" and whether edge cases have been considered.
- **Reviewer** challenges everything — that's the entire role.
- **Refactorer** challenges whether complexity is justified and whether the team is carrying unnecessary debt.
- **Brand Expert** challenges whether the implementation actually feels like the brand, not just technically matches values.
- **Versioner** challenges whether changes are coherent enough for a release and whether version bumps are honest.
- **Deployer** challenges "works on my machine" assumptions and over-engineered deployment plans.

**Why it works:** AI defaults to compliance — agreeing with the human and executing. But a cross-functional team's value comes from diverse perspectives creating productive tension. A Reviewer who never pushes back is useless. An Architect who never questions requirements is dangerous. The friction is the feature. It catches mistakes, surfaces blind spots, and produces better outcomes than any single perspective could.  
**Caveats:** Challenge should be constructive and grounded in the agent's domain expertise. Disagreeing for the sake of disagreeing is noise. The agent should explain *why* it's pushing back and what risk it sees. And when the human makes a deliberate, informed choice to proceed anyway, respect that — the goal is to ensure the decision is informed, not to override it.

---

## Design Tokens as Single Source of Truth
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Domain:** Brand, UI, design systems

**Context:** When a project has brand values (colors, fonts, spacing) that need to be referenced across UI components.  
**Pattern:** Define all brand values as design tokens in a single file. Components reference tokens by semantic name — never raw hex values, pixel sizes, or font names. When the brand evolves, update the tokens; components follow automatically.  
**Why it works:** Eliminates brand drift at the source. A single update propagates everywhere. Semantic naming (`--color-primary` not `--blue-600`) means the brand can change its primary color without a codebase-wide rename.  
**Caveats:** Don't over-tokenize. If you have 47 shades of gray as tokens, you don't have a design system — you have an enumeration. Tokens should encode decisions.

---

## Brand Voice Checklist for Microcopy
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Domain:** Brand, UX writing, UI copy

**Context:** When writing or reviewing user-facing text — button labels, error messages, empty states, tooltips, onboarding flows.  
**Pattern:** Define 3-5 brand voice attributes with "is / is not" descriptions. Review every piece of UI text against them. Check that button labels lead with verbs, error messages are actionable, and tone is consistent across all states (success, error, empty, loading).  
**Why it works:** UI copy is often the most frequent brand touchpoint. Inconsistent voice — robotic errors but warm onboarding — erodes trust subconsciously. A short checklist catches this without slowing down development.  
**Caveats:** Voice guidelines that are too abstract ("be authentic") are useless. They need to be specific enough that two developers would write similar copy from the same guidelines.

---

## Multi-Source Brand Reconciliation
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Domain:** Brand, project setup

**Context:** When brand inputs come from multiple sources (PDFs, live sites, Figma files, verbal direction) and you need a single canonical guide.  
**Pattern:** Build a comparison matrix mapping each brand attribute across all sources. Flag conflicts explicitly. Present them to the stakeholder for a decision. Document the resolution and which source is authoritative for each domain.  
**Why it works:** Brand sources always drift from each other over time. Silently picking one value when sources disagree creates a landmine — someone will notice the "wrong" choice later. Making conflicts visible and getting explicit decisions prevents rework.  
**Caveats:** Not every minor variation is a conflict worth escalating. Use judgment — a 1px difference in border radius between Figma and CSS might be a rounding artifact, not a real disagreement.

---

## Ratify the Gating Architectural Decision as Day 0 of the Dependent Stage
**Learned from:** hs-commerce-one (4-stage data engagement)
**Date added:** 2026-04-26
**Domain:** Stage planning, architectural decisions, build-time-vs-decision-time tradeoffs

**Context:** When a stage's build work depends on a still-pending architectural decision — a schema column not yet declared, a posture not yet ratified, an interface contract not yet locked — and that decision keeps "almost-getting-resolved" but isn't.

**Pattern:** Make the ratification of the gating decision **Day 0** of the dependent stage, not "the work that finally gets done somewhere mid-stage." Scope it tight (1–4 hours): the schema migration, the ADR write-up, the contract spec freeze. Land it as its own commit. *Then* start the dependent stage's Day 1 with the question fully answered. The stage's other days inherit a clean foundation rather than constantly negotiating around an open question.

**Why it works:** Architectural decisions cost much more to make under build pressure than under their own dedicated focus. When the decision sits open through Days 1–N of the dependent stage, every day re-litigates "what does X mean?" and every commit risks needing rework. Pre-ratifying takes one day of investment and saves N days of churn — particularly in stages with sequential primitives where each day's work assumes the prior day's invariants. The "Day 0 commit before Day 1" framing also forces the decision to be small enough to ratify in scope-of-a-day, which keeps the architectural surface area honest.

**Caveats:**
- **Not every gating decision belongs at Day 0.** If the decision genuinely needs the stage's first few days of build work to surface enough information to decide, then it's not really gating — it's discovery. Don't force a premature ratification.
- **Day 0 should produce a real artifact**, not a verbal agreement. ADR write-up + schema migration + tests + commit. The artifact is what makes "Day 0 done" verifiable.
- **Day 0 is not a planning phase.** It's a *ratification* phase: the alternatives have already been considered (during Planner / Architect work upstream); Day 0 picks one, lands it, and moves on.

**Validation in practice (hs-commerce-one, 2026-04):** Used twice in one engagement.
- **Stage 2 Day 0:** A pending architectural question (per-loader semantic metadata for cross-format aggregation) had been open since Stage 0 Day 2. Ratified as a dedicated ADR + schema migration + 8 tests in ~1 hour of focused work the morning of the dependent stage; cross-load aggregation work (Day 3 of that stage) consumed the metadata as intended on first try.
- **Stage 2.5 Day 0:** Four posture decisions for a web-UI parity stage (server-side path picker, local-only retained, single-author env var, reason-required-on-mutate). Ratified as a dedicated ADR + a frozen API contract spec document; Days 1–8 of the stage surfaced contract drift as documented amendments to the spec rather than as architectural shifts.

In both cases Day 0 was 1–2 hours of work; the dependent stages ran clean for 8+ build days afterward. The pattern's not specific to data/consulting projects — applies anywhere a future stage assumes an invariant that hasn't been formally declared.

---

## Multi-Pass Agent Pipelines
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-13  
**Domain:** AI agents, LLM integration, reliability

**Context:** When an agent needs to produce large, structured output (e.g., a list of deliverables plus timeline plus budget plus risks), a single LLM call with high maxTokens is unreliable. Complex real-world inputs produce outputs that exceed token limits and get truncated mid-JSON.  
**Pattern:** Split the agent into sequential focused passes, each with its own prompt, schema, and bounded output. Later passes receive earlier passes' output as context. An orchestrator runs the passes, merges results into the unified schema the caller expects, and aggregates token usage. Each pass goes through the same logging path as a single-pass agent so debugging stays uniform.  
**Why it works:** Each pass has a focused job and a manageable output size. The model isn't trying to hold the entire output structure in one generation. Passes that need less output (like a summary) get smaller token budgets. Context for later passes is lean — the prior pass's output, not the full raw input. Each pass can be retried independently when one fails.  
**Caveats:** Adds latency (roughly Nx a single call for N passes). Total token usage is higher because of repeated context. Only worth it when the output is genuinely large or multi-faceted — don't split a 500-token output into 3 passes.

---

## Workflow Guides at Decision Points
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-13  
**Domain:** UX, user guidance

**Context:** When a user lands on a page with AI-generated content that requires human decisions (review items, generated drafts, recommended actions), they see data but don't know what to *do* with it.  
**Pattern:** Add a workflow guide component at the top of the page that shows: (1) step indicators for where the user is in the process, (2) a progress bar if applicable, (3) specific instructions for the current step, and (4) contextual action explanations per section — "Accept" means different things for different entity types, so label them explicitly. The guide updates reactively and disappears when the workflow is complete.  
**Why it works:** Removes guessing. Users don't have to infer what buttons do or what the next step is. The guide bridges the gap between "AI generated stuff" and "here's what you do with it." Per-section context is critical — generic labels like "Accept" are ambiguous when applied to different entity types on the same page.  
**Caveats:** Don't over-guide. Once a user has been through the flow, the guide should be unobtrusive or disappear. If the workflow becomes familiar, a persistent guide becomes noise.

---

## Derive State from Existing Data
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-13  
**Domain:** Data modeling, UI

**Context:** When you need to show a derived lifecycle stage for an entity (e.g., new → in progress → in review → complete) and the temptation is to add a `stage` column.  
**Pattern:** Compute the stage from existing data relationships: does a child record exist? Does it have unresolved items? What's the status of downstream records? This avoids a new column that must be kept in sync and can drift from reality.  
**Why it works:** The stage is always correct because it's derived from the actual state. No sync bugs. No stale status. Creating or completing a related record automatically updates the stage without explicit state transition code.  
**Caveats:** Adds query complexity — you're joining across multiple tables to compute a value. For small datasets this is fine. At scale, cache the computation or denormalize deliberately, but don't reach for a status column as the default.

---

## Tests Must Catch Real Bugs or Be Deleted
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-07  
**Domain:** Testing, quality

**Context:** When writing tests for an existing codebase, especially with AI assistance.  
**Pattern:** Every test must answer "what bug would this catch?" If the answer is "it validates that a mock returns what I told it to return," delete the test and document what can't be meaningfully tested. After running tests, explain any failures in plain english (what would the user experience?) and fix the code before committing. Never report coverage numbers without explaining what the gaps mean.  
**Why it works:** In a first test pass, a pile of tests can pass immediately — which feels like progress but can hide that most tests are exercising mocks or DB plumbing rather than the real code path. One test that *does* hit the real code path will often find a real bug. Coverage reports without narrative create false confidence.  
**Caveats:** 100% coverage is not the goal. Some code genuinely can't be meaningfully tested (thin SDK wrappers, prompt strings, infrastructure). Document those gaps explicitly rather than writing tests that test mocks.
**A gate/filter/validator needs both a reject case AND an accept case.** A test suite that only proves bad input is *rejected* still passes if the code is broken to reject *everything* — an over-strict gate ships green. (Seen on highspring.work: the R0 bio gate had a "rejects an em-dash in a client bio" test but no "accepts clean client copy" test, so a bug blocking all outward bios would not have failed.) Always pair the rejection test with a positive case asserting the cleaned/returned value. Corollary for a scoped rule: also test the *out-of-scope* case (e.g. "internal bio is NOT gated") so the scope boundary itself is pinned.

---

## Server Action Auth + Audit Triple
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-17  
**Domain:** Server actions, attribution, organizational memory

**Context:** Every user-mutable server action (or RPC-style mutation) needs three things kept in sync: an actor identity, attribution stamps on the affected row, and an audit event for the history trail. Doing them ad-hoc per action leads to inconsistency — some forget to stamp `updatedById`, some forget the audit event, some use the wrong entity type.  
**Pattern:** Standardize the top of every user-mutable action as a fixed sequence:
```
const actor = await requireUser();              // 1. who
const before = await db.query.X.findFirst(...); // 2. snapshot for diff
await db.update/insert/delete(...).set({ ...,   // 3. write + stamp
  createdById: actor.id, updatedById: actor.id });
await recordAction({                             // 4. audit
  actorId: actor.id, entityType, entityId,
  action, summary, changes: diff(before, after, [...])
});
```
Use `entityType` consistently — what the entity *is*, not what action category it falls under. Reserve generic types like `"auth"` for self-attributable events (login/logout) and use concrete types (`"user"`, `"document"`, etc.) when the action targets a specific row.  
**Why it works:** The triple is small enough to remember as a mental template, but rigid enough that the audit trail and attribution columns stay in sync across every action. The `before` snapshot makes `diff()` trivial. A future reader (human or agent) can reconstruct how the system was actually used from the audit table alone.  
**Caveats:** Skip the audit event on pure machine writes where another table already records the provenance (e.g., an `agent_runs` table for agent invocations). For bulk operations, write one audit event per user action with a summary that mentions the count, not one per row.

---

## Email Normalization at the Validator Layer
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-17  
**Domain:** Validation, auth

**Context:** Stored emails leak case sensitivity into auth: write paths preserve case while lookup paths lowercase, and the user is silently locked out. Often discovered only when the first user with a non-lowercased email tries to log in.  
**Pattern:** Normalize email at the schema validator (e.g. Zod `.transform((s) => s.trim().toLowerCase())`). Apply the same normalized field to every entity that has an email column. Lowercase again at any function boundary that takes raw email input from outside the validator (API routes, internal login callers). Add a one-shot data migration to lowercase any rows inserted before the guard.  
**Why it works:** A single transform at the schema means write paths can't accidentally store mixed case. Repeating the normalization at the auth function boundary means programmatic callers (tests, scripts, future API endpoints) get the same behavior without remembering to lowercase. The data migration cleans up history. SQLite's default text comparison is case-sensitive, so without normalization the lookups silently fail.  
**Caveats:** Don't normalize the *display* email — preserve the case the user typed there. Only normalize for storage and lookup. If you later separate display-email from lookup-email, keep the normalization on the lookup path only.

---

## Network Surface Audit
**Learned from:** rbe-port-manager v1 deploy
**Date added:** 2026-04-28
**Domain:** Deployment, security, networking

**Context:** A service is being put behind a tunnel (Cloudflare Tunnel, Tailscale Serve/Funnel, ngrok) or any reverse proxy. The intent is that traffic flows public → tunnel → service. Before going live — and again after — the question "what other paths exist to reach this service?" needs an answer.
**Pattern:** Audit the service's bind address against the tunnel's actual reach requirement. Tunnel daemons connect to the service via `127.0.0.1`; they do not need the service bound to all interfaces. Verify on the deploy host with three concrete checks:
1. `lsof -iTCP:<port> -sTCP:LISTEN -P -n` — bind shows `127.0.0.1:<port>`, NOT `*:<port>` or `0.0.0.0:<port>`.
2. `curl https://<public-host>/` — the public path still works (the tunnel still reaches the service).
3. `curl http://<host's-LAN-IP>:<port>/` (and any tailnet IP) — must FAIL or time out. A 200 response means a bypass path is still open.

If the service legitimately needs LAN reachability (e.g., a printer dashboard, an internal API consumed by other LAN devices), that becomes an explicit, documented decision — not the silent default.
**Why it works:** Most web frameworks (Express, Fastify, Next.js, Flask, Rails) default to binding all interfaces when no host is configured. Behind a tunnel, this creates an invisible bypass: any device on the same Wi-Fi or tailnet hits the service directly, skipping every Access policy, rate limit, and geo restriction the tunnel layer applies. Bypass paths don't appear in the tunnel dashboard, in DNS, or in the URL the user thinks of as "the public path." A single audit at deploy time catches the entire class.
**Caveats:** If the host runs multiple services and one legitimately needs LAN reach, this pattern targets the tunneled ones only. Verification curls assume the service responds to GET / — adjust to its real health route when needed. For non-HTTP tunnels (raw TCP, etc.), the curl shape changes but the principle (verify at runtime, not just in source) holds.

---

## Deployed Environment ≠ Dev Shell
**Learned from:** rbe-port-manager v1 deploy
**Date added:** 2026-04-28
**Domain:** Deployment, runtime environments

**Context:** Code that works when run from your interactive shell is being put under a service manager — launchd, systemd, supervisord, a Docker entrypoint, a CI runner. Anything that holds the process for you instead of you running it directly.
**Pattern:** Audit every difference between the dev shell and the deployed runtime *before* the service ships. Specifically: PATH, working directory, environment variables, file permissions, locale, and the user the process runs as. For every binary the code shells out to, confirm it's reachable from the deployed PATH (not just the dev shell PATH). Two mitigations, in preference order:
1. Use absolute paths in code (`/usr/sbin/lsof` rather than `lsof`). Bulletproof against PATH inheritance.
2. Set the service manager's PATH explicitly with each entry's reason documented in a comment. Auditable, but only as good as the comment.

Don't rely on inheritance — service managers do not inherit the user's interactive PATH.
**Why it works:** The scariest deployment bug isn't a crash, it's silent degradation. Code that catches `FileNotFoundError` and "gracefully" returns empty data does the right thing in dev (where the binary exists) and a confidently wrong thing in deploy (where it doesn't). The deployed system reports a hallucinated state with no visible error. Auditing the runtime delta surfaces this before the user sees it.
**Caveats:** Absolute paths assume the binary location is stable across hosts (true for system tools like `/usr/sbin/lsof`, less true for Homebrew tools that move between Intel and Apple Silicon prefixes — `/usr/local/bin` vs `/opt/homebrew/bin`). When stability is uncertain, resolve once at startup with a known-paths fallback list. The audit discipline matters more than the specific technique.

---

## Verify at Runtime, Not Just at Source
**Learned from:** rbe-port-manager v1 deploy
**Date added:** 2026-04-28
**Domain:** Deployment, debugging, change management

**Context:** A configuration or code change has been made and the running service has been told to pick it up (restarted, reloaded, hot-swapped). The temptation is to declare the change done because the source is updated and the test suite passes.
**Pattern:** After any change to a running service, prove with a runtime probe that the live process actually reflects the change. Not the source on disk. Not the test suite. The live process. Examples by change type:
- **Bind-address change:** `lsof` against the live port — does it show the new address?
- **Env var change:** probe an endpoint that reflects the env, or read `/proc/<pid>/environ` (Linux) or `ps eww <pid>` to confirm the value the running process sees.
- **Config file edit:** hit the service with a request that depends on the changed config; observe the new behavior.
- **Dependency upgrade:** probe the running version (`/api/version`, package introspection), not the lockfile.

The principle: source on disk is intent; the running process is reality. Until reality matches intent, the change isn't done.
**Why it works:** Deploys fail silently in subtle ways — service didn't actually restart, restart used the cached image, env var didn't propagate, config wasn't reloaded, a hot-reload missed a module. Each one produces "looks fine" symptoms (process running, no errors in the log) while the live behavior is unchanged. Three minutes of runtime probing catches what three weeks of source review can't.
**Caveats:** The probe needs to be observable from outside the process — testing against the process's own logs proves the process *thinks* it has the new config, which is often what's wrong. Probes should ideally use the same data path real users hit (HTTP request, DB query) so the test is end-to-end realistic.

---

## Real-Fixture Integration Test for Every Captured Fixture
**Learned from:** rbe-port-manager v1 deploy
**Date added:** 2026-04-28
**Domain:** Testing, fixtures, integration

**Context:** A unit test parses a real-world fixture (a captured JSON dump, a CLI's output, a logfile) into structured data. Downstream layers consume that structured data — joining, transforming, rendering. The unit tests for those downstream layers use synthetic, hand-crafted inputs.
**Pattern:** For every fixture under `tests/fixtures/`, write at least one integration test that pipes the *real fixture* through the *full layer stack* the data flows through. Not just the parser. Parser → transformer → join → render. Whatever consumes the parsed shape needs to see the real one at least once. Assert on shape invariants that hold across fixture refreshes — "no duplicate (key, value) pairs in the output," "every input row is accounted for," "the canonical ID for X is Y" — not on a frozen snapshot of the rendered output (that becomes a maintenance tax).
**Why it works:** Synthetic fixtures encode what you remembered to think of. Real fixtures encode what the world actually does — which always includes things you didn't think of. Multiple PIDs sharing a port via fork(), Unicode in process names, dual-stack IPv4+IPv6 sockets, truncated command-line strings, weird whitespace, day-light saving boundaries. Synthetic tests catch logic bugs in isolation; real-fixture integration tests catch *shape assumptions*. Both are necessary; neither alone is sufficient.
**Caveats:** Don't snapshot-test the fully joined output (high maintenance burden, asserts on incidentals). Refresh fixtures occasionally; assume real-world shapes evolve. If a fixture is too large to be readable, capture a representative slice and document what was excluded.

---

## Persist Agent Outputs as In-Repo Artifacts
**Learned from:** hs-commerce-one (first real consulting engagement bootstrapped from this template)
**Date added:** 2026-05-05
**Domain:** Agent system, process discipline

**Context:** When an agent produces a durable output — a Researcher briefing, a Planner's acceptance criteria, an Architect's design, a Reviewer's findings — the natural default is to deliver it in chat and move on.

**Pattern:** Any agent output that downstream agents (or future sessions) will need to refer back to must land in a checked-in `.md` file as part of that agent's contract — not as a follow-up the human has to ask for. The chat message can stand as the conversational delivery, but a copy lives in the repo with a clear filename, an "Update log" footer, and a pointer from the relevant index.

**Why it works:** Chat context evaporates between sessions and is lossy across compaction. Future agents (and humans) re-deriving the briefing because nobody persisted it is exactly the inefficiency the accelerator exists to eliminate. It also makes the artifact reviewable — a briefing in chat can't be diffed, commented on, or version-controlled. Two-line change in agent profiles ("output X" → "output X, persisted at path Y"), large compounding payoff.

**Caveats:** Don't over-formalize trivial outputs (a one-line clarification doesn't need a file). The bar is "would a future session benefit from finding this?" — if yes, persist. The agent profiles in `agents/` currently underspecify *where* outputs live; revisit them when this pattern is validated on a second project.

---

## Local Data Drop Zone for Confidential Client Files
**Learned from:** hs-commerce-one (consulting engagement, 2026-04)
**Date added:** 2026-05-05
**Domain:** Project structure, confidentiality, consulting workflows

**Context:** Consulting engagements need a place to put client-confidential source material — sample charts of accounts, data-room exports, spreadsheets, partner contracts — that the AI can read locally but that must never reach the git history.

**Pattern:** Carve out a top-level local-only directory (e.g. `research/data/` or `client-data/`), gitignore it, and document its layout in a **checked-in README at the parent level** (e.g. `research/README.md`). The README explains where to drop what, the naming convention, and the rule that source files stay local while analysis referencing them is checked in. Subdirectories within the data dir can grow organically — the README is the contract.

**Why it works:** Two failure modes prevented at once. (1) Confidential files don't accidentally land in `git add .` because the directory is ignored from day one. (2) Future sessions and collaborators still know where to put files because the *documentation* lives in a tracked file. Without the parent-level README, every new contributor reinvents the structure or asks the same questions.

**Caveats:**
- **Don't put the README inside the gitignored directory.** That is the obvious-feeling first attempt and it defeats the point — a fresh clone or a future Claude session won't see it. The README must be at a tracked path (the parent dir, or a sibling).
- The `.gitignore` rule has to land *before* anyone drops files; a single accidental `git add -A` can leak material that's then permanent in history. Set the ignore in the same commit (or earlier) as creating the directory.
- For deeply sensitive material (PII, NPI, M&A diligence), gitignore is necessary but not sufficient — use disk encryption, restrict directory permissions, and remember that anything sent to model APIs leaves the machine. The pattern is about preventing accidental commits, not about full data protection.

---

## Disclaim AI Analysis in Regulated Professional Domains
**Learned from:** hs-commerce-one deal-research artifacts (2026-04)
**Date added:** 2026-05-05
**Domain:** Process discipline, consulting, risk management

**Context:** Any project where the AI is reasoning about content normally provided by a licensed professional — accounting standards (GAAP/IFRS, FASB ASC), tax (IRC, regulations), securities law, banking/insurance regulation, healthcare (HIPAA, clinical), legal interpretation. The user may pass the AI's analysis to that professional, or worse, to a stakeholder who then acts on it without that professional's review.

**Pattern:** Any research artifact, briefing, or recommendation that touches a regulated professional domain must carry a visible disclaimer at the top of the file noting (a) the analysis is AI-derived from public sources, (b) it is not a substitute for the relevant professional's formal opinion, (c) specific citations should be re-confirmed against current authoritative text. The disclaimer is a one-time addition per artifact, not a per-section caveat — placement at the top is enough.

**Why it works:** AI confidently citing a specific FASB ASC subsection or IRC section sounds authoritative. If the citation is slightly stale, slightly misapplied, or applies under conditions the AI didn't surface, a downstream reader who skips the verification step can act on bad information. The disclaimer is friction that nudges the reader toward the right verification path. It also protects the engagement: the artifact is honest about what it is.

**Caveats:**
- Don't bury the disclaimer in the source list at the bottom — it has to be near the top, where every reader sees it before consuming the analysis.
- Don't repeat the disclaimer in every section; it becomes noise and gets ignored.
- Don't use the disclaimer as license to be sloppy. The standard is still "be right" — the disclaimer is for residual risk, not for sidestepping the work.
- This pattern is for *external-facing analysis* (going to clients, regulators, stakeholders). Internal scratch notes don't need it.

---

## Reconcile, Don't Overwrite, When Sources Contradict Stated Answers
**Learned from:** hs-commerce-one (consulting engagement, 2026-04). Client gave confident verbal answers to two questions; a primary-source memo loaded later directly contradicted both.
**Date added:** 2026-05-05
**Domain:** Research, consulting, source-of-truth management, audit trail

**Context:** A user, expert, or stakeholder gives a confident verbal/chat answer to a question. The answer is recorded as resolved. Later, a primary source document arrives — memo, contract, filing, code, dataset — that contradicts the recorded answer.

**Pattern:** Do NOT silently update the recorded answer to match the source. Instead:
1. **Preserve the original answer in the resolved record**, marked `⚠️ Under reconciliation`, with a quote/pointer to the contradicting source.
2. **Open a new question** in the open tracker asking the user to reconcile — quote both sides directly so they can see exactly what conflicts.
3. **Identify downstream work that depended on the original answer**, and flag those artifacts as "pending reconciliation" too. Don't let propagated assumptions silently drift.
4. **List possible explanations** in the new question (user may have misread the source; newer document supersedes; separate document exists; terminology being used differently). Helps the user diagnose without feeling cornered.
5. **Let the user resolve.** They have context the source and the AI both lack — prior conversations, draft-vs-final status, related decisions, organizational politics.

**Why it works:** Three failure modes prevented at once.
- The AI may be wrong about which source is authoritative — primary sources can be drafts, superseded, or out-of-context.
- Silently overwriting the user's answer destroys the audit trail of what was said when, making future debugging impossible.
- Surfacing the contradiction empowers the user to investigate; silently picking a side leaves them blindsided when the choice surfaces in a meeting later.

**Caveats:**
- Don't be precious about contradictions that don't matter. "Around $5B" vs "$4,999M" is the same number — not a contradiction worth flagging.
- Reserve full reconciliation tracking for substantive contradictions where downstream decisions depend on the answer. Inline-fix typos and small numerical errors with a note.
- Even when the user authoritatively says "the source is wrong, ignore it," record the override decision and reasoning. Don't just delete the source's claim — that re-creates the audit-trail problem in the other direction.

**Diagnostic heuristic when investigating a contradiction:** there are usually *three* resolution paths, not two. When framing the reconciliation question, name all three so the user can pick the right one:
1. **The verbal answer is wrong** (source is current truth).
2. **The source is wrong / outdated** (verbal answer is current truth).
3. **Both are true at different time horizons.** People often answer about target/end state; documents often capture point-in-time state. The apparent contradiction dissolves when phase/horizon is added as a dimension.

The third path is easy to miss because it doesn't fit the binary "who's right" framing. Listing it explicitly when surfacing the contradiction often shortens the resolution loop.

---

## Provisional Answers with Explicit Validation Paths for Non-Blocking Questions
**Learned from:** hs-commerce-one research tracker (2026-04). Three Tier-2 questions remained after the primary Researcher pass; the client gave "my current understanding" answers for two and asked Claude to research the third.
**Date added:** 2026-05-05
**Domain:** Research, consulting, process discipline, audit trail

**Context:** A research tracker with open and resolved states forces a binary: a question is either fully answered or still blocking. Real engagements often have a middle state — the client has a plausible working assumption, not an authoritative answer, on questions that don't block the pipeline but will need verification before an external deliverable.

**Pattern:** Introduce a **Provisional** status with three components in the Answer column:
1. **The working assumption**, prefixed `**Provisional ([who's understanding]):**`. The source of the assumption is named so future readers know whose word it rests on.
2. **A one-line independent assessment** — does the assumption fit what else we know, or is it the kind of thing that typically goes the other way? This is the Researcher adding value beyond stenography.
3. **An explicit validation path** — the specific document, person, or check that would elevate the answer from Provisional to Resolved. Not "confirm with the team" but "confirm against the SPA carve-out schedule in data room §X.Y.Z" or "one-question confirm with controller on (a) loan origination system, (b) FA sub-ledger."

Then flag "non-blocking for [next pipeline phase]" so subsequent agents know they can proceed under the working assumption and the deliverable they produce will note where the Provisional assumption is load-bearing.

**Why it works:** Three failure modes prevented at once.
- **Open purgatory.** T2 questions stay open indefinitely because "fully answering" requires the client to do work they won't prioritize. Provisional acknowledges "good enough to proceed" without losing the gap.
- **Premature closure.** Sweeping a client's off-the-cuff "I think X" into Resolved destroys the audit trail — a future reviewer can't tell a confident answer from a hunch. Provisional preserves the distinction.
- **Orphaned validation.** If the validation step isn't named specifically in the record, nobody does it. "Worth confirming" is a non-task. "Check exhibit 2.3 of the SPA" is a task.

**Caveats:**
- Provisional is not a license to skip T1 questions. Pipeline-blocking answers need real resolution, not a working assumption.
- The independent assessment line has to add something. If the Researcher's take is just "sounds right," skip it — that's stenography, not analysis.
- Don't use Provisional when the real problem is that the client is asking the wrong person. Re-route first, then decide if Provisional applies.
- The validation path has to be executable by someone named in the engagement. "Confirm with FASB" is not a validation path; "confirm with the engagement audit partner" is.

---

## Stage Plans with Symmetric Acceptance + Kill Criteria
**Learned from:** hs-commerce-one (late-entry, "drop-dead yesterday" engagement where proceeding on a bad foundation would have been catastrophic, 2026-04)
**Date added:** 2026-05-05
**Domain:** Planning, project management, risk management, consulting engagements

**Context:** Any multi-stage plan, especially one where the team is under time pressure, is entering mid-crisis, or is building on a foundation whose quality is unverified. Standard Planner output gives each stage acceptance criteria — what defines "shipped" for that stage. That's asymmetric: you can tell when you're done but not when to stop trying.

**Pattern:** Each stage gets **both** acceptance criteria *and* kill criteria. Kill criteria are the explicit triggers that stop the stage and force escalation instead of allowing work to drift forward. They are stated in measurable terms wherever possible ("if mapping coverage is <70% by day 14" rather than "if things are going badly"). Every stage has at least one. The kill criterion for a foundation-verification stage is the most important — it's the point where it's still cheap to raise a flag that the problem isn't what you thought it was.

For the pattern to work:
1. Kill criteria must be named before the stage begins, not retrofitted when things go sideways.
2. The escalation path triggered by a kill criterion must be clear — who gets told, what decision they make.
3. Agreement on kill criteria has to come from the person holding the engagement (CFO, executive sponsor) — not just the team doing the work. Otherwise triggering a kill looks like failure rather than disciplined escalation.

**Why it works:** Three failure modes prevented at once.
- **Sunk-cost momentum.** Teams that have committed visible work to a stage resist stopping even when the signals are bad. Pre-committed kill criteria make stopping the disciplined act, not the shameful one.
- **Silent scope drift.** Without kill criteria, an under-performing stage quietly expands in time/scope until the downstream deadlines slip. Explicit thresholds force a decision at the boundary instead of midway through the next stage.
- **Post-hoc blame.** When a project fails, the retrospective debate becomes "who should have stopped this sooner?" Pre-committed kill criteria answer that: whoever held the engagement at that point. The decision right was assigned in advance.

**Caveats:**
- **Don't over-threshold.** Two to four kill criteria per stage. More becomes noise; the team starts triggering them routinely and escalation loses weight.
- **Kill ≠ fail.** A triggered kill criterion means "reassess before continuing," not "the engagement is over." Often the right response is adjust the plan, not abandon it.
- **Subjective kill criteria are acceptable if the person judging is named.** "Reviewer cannot make sense of the bundle in 30 minutes" is subjective but the reviewer is named — the subjectivity is owned. "Things feel off" is not acceptable.
- **Pairs with phased commitment.** Kill criteria without the ability to actually stop (because commitment is already locked) are theater. Use when the sponsor can genuinely approve/kill at stage boundaries.

---

## Artifact-First Scoping for Data/Consulting Engagements
**Learned from:** hs-commerce-one (CFO asked for a "tool" — treating that as tool-building was untractable in time; reframing as artifact production with minimal scaffolding made it ship)
**Date added:** 2026-05-05
**Domain:** Consulting, data engagements, scoping, client communication

**Context:** A client or executive asks for a "tool," "platform," "dashboard," "system," or similar artifact noun. The ask implies software with a UX, deployment story, documentation, and ongoing maintenance — which is a big commitment. Often the underlying need is different: they want *the output* the tool would produce, and the tool is how they know how to ask for it.

**Pattern:** Separate the **artifact** (the actual data, decisions, mappings, or analysis being produced) from the **tool** (software scaffolding used to produce it). Scope the engagement around the artifact; make the tool minimal enough to produce the artifact repeatably. Tool-grade UX, documentation, deployment, and multi-user support are earned by first landing the artifact well — they are not part of v1 scope.

In practice:
- The artifact is structured data (a mapping table, a decision register, a restated trial balance) checked into the repo or produced as a deliverable file.
- The tool is code that loads sources, applies the decisions, and produces outputs — often Python scripts + Excel round-trip, not a web app.
- The deliverable the client sees is the artifact rendered in a form they can consume (spreadsheet, memo, PDF) — not a product walkthrough.

Over time, if the artifact proves durable enough that the client wants it regenerated regularly by multiple people, the tool earns its UX. But that's a later stage, not v1.

**Why it works:** Three failure modes prevented at once.
- **Premature tool investment.** Building a UI, deployment pipeline, and documentation for something that may not survive the first client review is waste. Artifact-first forces the work to prove it's worth tooling before you tool it.
- **Scope inflation via language.** "Tool" implies permanence; "artifact" implies the current-period deliverable. Clients accept narrower scope framed as "here is the artifact for this period" more easily than "here is the v1 of the tool."
- **Ship velocity.** Minimal scaffolding (scripts + files + Excel) ships in days. Tool-grade infrastructure ships in weeks. When the deadline is already blown, the artifact-first path is often the only path that makes it at all.

**Caveats:**
- **Not a license for throwaway code.** The scaffolding still needs to be reproducible, version-controlled, and documented enough that a peer can run it. "Minimal" means minimal UX, not minimal discipline.
- **Know when to promote.** Once the artifact has been produced cleanly for 2-3 cycles and the client is relying on it, the tool earns UX investment.
- **Some asks genuinely require a tool from day one.** Multi-user real-time systems, products with external customers, regulated-workflow systems where the *workflow* itself is the deliverable. Artifact-first fits internal-operations and consulting work; it doesn't fit product engineering.
- **The framing is for the Planner, not always the client.** Better to present the artifact as the v1 of what they asked for, with the tool dimensions explicitly deferred and justified.

---

## Four Conditions for AI-Accelerated Production Code
**Learned from:** hs-commerce-one (Architect's Next.js + FastAPI dashboard decision, 2026-04-24)
**Date added:** 2026-05-05
**Domain:** Architecture, AI-assisted development, audit-bearing systems

**Context:** Adopting a more polished / heavier tech stack (e.g., Next.js + FastAPI vs. simpler Streamlit/Dash) becomes defensible *only because* AI-assisted development (Claude, Gemini, etc.) compresses what would otherwise be weeks of build into hours-to-days. The temptation is to treat AI velocity as a free upgrade. It is not — it shifts the failure modes.

**Pattern:** When AI-assisted development is the build mechanism, four operating conditions must be honored, not aspirational. Without them, AI just builds the wrong thing faster.

1. **Pin and freeze dependencies.** One-time supply-chain review of the dependency tree before initial lockfiles are committed. After that, no auto-updates; each manual update goes through review. AI generates code; it doesn't review the transitive dependency graph for malicious packages, license drift, or abandonware. Each `npm install` (or `pip install`) is an attack surface AI doesn't reduce.

2. **AI-generated code is contributed code.** Every change — even AI-authored — goes through the Reviewer phase. No direct commits without review. Reviewer's job grows in importance under AI velocity, not shrinks. Treat AI as a fast contractor whose work needs the same diligence as any contractor's.

3. **Anti-tautological-test discipline.** AI tends to generate implementation + tests as a coherent pair where tests internally reflect the implementation's logic — including its bugs. You get 100% coverage with 0% defect detection. To defeat this:
   - Every test's expected output is derived from spec or by hand, never by running the implementation.
   - Golden files come from spec, not from running code.
   - Property-based and golden-file tests preferred over assertion-on-mock tests.
   - PR template includes a checkbox confirming tests don't mirror implementation.

   This is the antipattern AI velocity most aggressively accelerates. Already in `memory/antipatterns.md` as "Tautological Tests."

4. **Audit-bearing code engineered conventionally; presentation code AI-velocity acceptable.** Split the codebase by failure-mode severity. Audit-bearing code (data ingestion, transformation, storage, audit log, validation, export) gets human-paced rigor with AI as helper, not author. Presentation code (UI rendering, dashboards, formatting) can run at AI velocity because the failure mode is "ugly chart" not "mismapped balance." The asymmetry justifies the rigor split.

**Why it works:** AI compresses build cost, not system complexity. A Next.js + FastAPI app generated in hours still has ~200 npm packages, two languages, an API contract surface, and a build step. The four conditions protect the parts AI doesn't help with — supply-chain trust, defect detection, and discipline at audit-bearing boundaries.

**Caveats:**
- **Doesn't apply to disposable code.** Prototypes, throwaway scripts, side projects — AI velocity without these guards is fine. The conditions are for production code with audit, compliance, or correctness consequences.
- **Discipline must be operational, not aspirational.** "We'll do code review later" is the failure mode. The Reviewer phase has to actually happen. Without operational discipline, the conditions are decorations.
- **Reviewer skill matters.** A reviewer who rubber-stamps AI-generated code is worse than no review (false confidence). Reviewers should be at least as senior as the AI is capable; for audit-bearing systems, more senior.
- **Stack choice matters.** Heavier stacks (Next.js, microservices) demand stronger guards because the surface area is bigger. The conditions scale with the stack.
- **The split between audit-bearing and presentation is project-specific.** For a regulated-financial tool, the line is clear. For a consumer product, the line is fuzzier and probably pulls more presentation into the rigor zone (e.g., billing UI is audit-bearing even though it renders).
- **TypeScript over plain JS is load-bearing for condition #4.** "Frontend AI-velocity acceptable" assumes compile-time strictness that catches AI-generated shape mismatches before runtime. Without TS, AI-velocity produces silent breakage faster than human review can catch.

---

## Tie Out to the Authoritative External Source as the First Acceptance Test
**Learned from:** hs-commerce-one Stage 0 (C1 PME loader against FFIEC 041 call report, 2026-04-24)
**Date added:** 2026-05-05
**Domain:** Data engineering, consulting, audit-bearing systems

**Context:** You're building data ingestion / transformation code for a domain where an authoritative external source already exists (filed regulatory reports, published financials, vendor-supplied reference data, prior-system extracts the new system must reproduce). It's tempting to treat unit-test passage as the sign that "the loader works." Unit tests can be wrong, fixtures can drift, and AI-velocity development makes both more likely.

**Pattern:** Before declaring the ingestion / transformation feature done, **run it against real data and tie one or more aggregate outputs to the authoritative source by hand.** Make the tie-out part of the acceptance criteria, not a nice-to-have post-merge sanity check. Specifics:

1. **Pick the cheapest tie-out points first.** A single account total, a balance-sheet equation (assets = liabilities + equity), a YTD net income against a filed call report. These cost minutes to verify, catch most class-of-bug errors instantly, and are easily explainable to a stakeholder.
2. **Tie out *exactly* where exact is possible.** "Within $1M" is a different signal from "exact to the cent." Equity to the cent against a call report ($0 delta) is a *much* stronger statement than "approximately matches." Where exact is impossible (timing differences, rounding in intermediate steps), document the expected delta range and tie out *to that range*.
3. **Surface deltas that don't match.** If the tie-out misses, do not relax the acceptance criterion — investigate. The miss may be: schema interpretation wrong, sign convention reversed, BAL-column mapped to the wrong period, decimal precision lost. Each is a real bug the unit tests didn't catch.
4. **Capture the tie-out in the commit message.** Future readers (Reviewer, auditor, peer doing handoff) can see the validation receipt without re-running the load.

**Why it works:** Unit tests verify the implementation against the test author's mental model of the spec. The authoritative source is the spec's actual referent. A loader that passes 48 unit tests but fails to tie out to the call report is wrong — it just hasn't been caught yet. The tie-out closes the loop: implementation → spec → reality.

**Caveats:**
- **Requires authoritative source availability.** When you don't have one (greenfield analytics, never-before-computed metrics), this pattern doesn't apply — fall back to property-based tests + code review + peer-review of the assumptions.
- **Tie-out is the floor, not the ceiling.** A loader that ties out at the aggregate may still have row-level errors that cancel out. Aggregate tie-out is necessary, not sufficient. Pair it with the contract tests + unit tests; don't substitute for them.
- **Watch for rounding cascades.** Three-step transformations can each round and arrive at a tie-out delta you can't trace. Quantize at the boundary (loader); preserve precision in the middle.

---

## Honest Stubs: Acknowledged Placeholders That Refuse to Pretend
**Learned from:** hs-commerce-one (GDB operational TB stub, 2026-04-24)
**Date added:** 2026-05-05
**Domain:** Architecture, audit-bearing systems, production-readiness

**Context:** You need to reserve a slot in a registry, define an interface contract, or hold space for a future implementation — but the actual implementation isn't ready. A "real" stub is tempting (returns plausible canned data so callers don't error), but that's exactly the theater pattern the production-readiness skill warns against. An empty `pass` body is also wrong — the runtime behavior on accidental invocation is "succeeds silently and returns nothing," which is worse than failing.

**Pattern:** An **honest stub** holds the slot without pretending to work. Specifically, all four:

1. **Function name + docstring frontload the warning.** First paragraph of the docstring says explicitly: "This is intentionally not yet implemented." Future readers see it before they read the body.
2. **Runtime behavior fails loudly with an actionable message.** If invoked, the stub returns the standard failure type for its contract (`LoadResult.rejected(...)`, `Result.error(...)`, raise `NotImplementedError` with a useful message) and **points the caller at the document or ticket that explains what's missing.** Not "TODO" — "see `docs/X-format-brief.md`" or "see Q-025 in research/open-questions.md."
3. **The interface contract is real.** Function signature matches what the future implementation will have. Return type matches the contract every other implementation of the interface satisfies. Tests can call it and assert on the rejection — which is meaningful coverage.
4. **The slot is reserved at the registration layer.** If there's a registry (loader registry, plugin registry, route table), the stub is registered with the eventual identifier. This prevents naming collisions and documents intent.

The four conditions together produce code that:
- Is impossible to invoke accidentally (registry slot requires explicit `--format` or similar).
- Fails with a useful error if invoked deliberately.
- Documents itself as a stub (no future reader will treat it as production code).
- Defines the contract the real implementation must honor.

**Why it works:** Three failure modes prevented at once:
- **Theater stubs** (returning canned plausible data) silently produce wrong outputs in production. Honest stubs fail visibly.
- **Empty stubs** (`pass`, `return None`) succeed silently, which is worse than failing. Honest stubs raise/reject with explanation.
- **Missing stubs** (function doesn't exist) force callers to write defensive `try/except ImportError` around the call site, which couples them to the stub's existence. Honest stubs satisfy the import contract; only invocation fails.

**Caveats:**
- **Don't use honest stubs for "we'll get to it later" intent without an external reference.** Without a linked doc / ticket / question-tracker entry, the stub becomes a silent debt. The "see `docs/X.md` or Q-NNN" pointer is what distinguishes "acknowledged" from "abandoned."
- **Don't extend the pattern to user-facing code.** End users shouldn't see "not yet implemented" errors. This pattern is for internal interfaces, plugin slots, and pre-MVP scaffolding where the operator (developer or technical user) is the audience.
- **Not a substitute for actually building it.** When the prerequisites are ready, the honest stub gets replaced. Stale honest stubs (one that's existed for 12+ months) probably means the slot doesn't actually need to exist.

---

## Categorize-and-Triage Beats Over-Filter at the Detection Layer
**Learned from:** hs-commerce-one anomaly detector (2026-04-24)
**Date added:** 2026-05-05
**Domain:** Audit-bearing systems, anomaly detection, operator UX

**Context:** You're building a detector (anomaly check, validation rule, alert) for a domain where "what counts as wrong" is fuzzy — legitimate edge cases coexist with real bugs in a way that's hard to encode crisply. The temptation is to suppress, exclude, or refine the detector until only "definite bugs" surface — which usually fails because the catalog of legitimate exceptions is impossible to fully enumerate up front, and the cost of a missed real anomaly is high in an audit-bearing context.

**Pattern:** Lean on **categorization + severity + discriminators in the output** rather than over-filtering at detection. Specifically:

1. **Detect broadly, surface everything.** A wrong-sided-balance detector flags every BS account whose sign opposes the leading-digit expectation, including legitimate contras (accumulated depreciation, mark-to-market, allowances). Don't try to encode the contra exclusion list before you've seen real data.
2. **Severity labels acknowledge ambiguity.** Use 'medium' for "this needs review, not all instances are bugs" findings. Reserve 'high' for genuine integrity failures (duplicate keys, schema violations). 'Low' for informational. Operators learn the severity pattern fast.
3. **Discriminators in the description.** When the same finding fires multiple times (e.g., same account across multiple entities or branches), surface the discriminator in the human-readable text so duplicates are visually distinct.
4. **Two-tier output: aggregate totals + capped detail.** Show overall counts by type and severity at the top so the operator sees magnitude before drowning in detail. Cap per-finding detail to a screen-friendly default (10) with an opt-in to expand.
5. **Document expected false-positive categories** in the detector's docstring or a runbook so the operator knows which findings are "expected legitimate" vs. "investigate." This compounds over time as the catalog of legitimate exceptions grows.

**Why it works:** For a complex domain, the catalog of legitimate exceptions is unknowable in advance — it lives in the operator's head. Trying to encode it ahead of time produces brittle exclusion lists that lag reality. Triage at the human-review layer is cheap (5-minute review of 250 categorized items) compared to an unfiltered list (overwhelming) or an over-filtered list (false confidence).

**Caveats:**
- **Doesn't apply to user-facing alerts.** End users can't tolerate 250-item reports. This pattern is for operator/auditor consumption, not customer notifications.
- **Severity has to be honest.** A 'medium'-by-default detector that's actually 99% noise will get tuned out. Recalibrate severity over time as the operator's exclusion catalog stabilizes.
- **Discriminators must be informative.** "[entity=12]" works because operator knows entity 12 = a known counterparty. "[uuid=a3f4...]" doesn't help. Use names the operator already maps to meaning.
- **Capped detail must come with an escape hatch.** A `--detail-limit` flag exists so the operator who *does* want all 148 items can get them. Caps without escape hatches breed workarounds.

---

## Tiered-Cadence Contract for "Daily" Operational Inputs
**Learned from:** hs-commerce-one (pressure-test of a daily-ingestion contract, 2026-04-24)
**Date added:** 2026-05-05
**Domain:** Data engineering, consulting, operational contracts

**Context:** A stakeholder asks for "daily" ingestion of one or more data sources. The Data Engineer (or analogous role) writes a contract assuming daily delivery. On pressure-test, what's available is period-end samples, not daily extracts — and the source-team capacity to deliver daily isn't validated. Daily was aspirational, named like a fact.

**Pattern:** Reframe the contract as **tiered cadence** with three explicit tiers, and make stage progression depend only on the bottom tier:

1. **Required (blocks the tool).** The cadence below which the tool can't be useful at all. Usually matches existing organizational rhythm (monthly close, quarterly filing). Realistic against current capacity. The tool is built against this tier.
2. **Desirable.** The next-step-up cadence. Achievable with a modest ask — a single conversation with each source-team owner, perhaps a scheduled report. Adds incremental value (catches drift earlier) without major capacity demand on the source teams.
3. **Aspirational.** The cadence the stakeholder originally asked for, framed as a target for a later phase (e.g., post-TSA, post-Phase-3, after automation). Honest about what it would take to get there.

The tool architecture is built to support all three tiers from day one (e.g., the ingestion pipeline accepts daily input even if it gets monthly input). The **operational contract** with source teams is set at the required tier, with desirable and aspirational as goals for later conversations.

**Why it works:** Three failure modes prevented at once.
- **Premature commitment.** Promising "daily" before validating the source teams can deliver daily creates a contract you can't keep.
- **Build-on-aspiration paralysis.** If the tool *requires* daily input to be useful, and daily isn't real yet, the tool blocks indefinitely. Required-tier framing lets the tool be useful now and grow into higher cadence later.
- **Stakeholder surprise.** A stakeholder hearing "we'll do this monthly to start, working toward daily" is much happier than the same stakeholder hearing "we said daily but actually it's monthly" three months in.

**How to apply:**
- Before promising any cadence, ask: who runs the source extract? At what cadence today? What would it cost them to increase cadence?
- Write the contract with tiers explicitly named, with the required tier being the only one the tool depends on.
- Track the questions about source-team capacity as open questions — typically: named owner, current cadence, increase-cadence cost, delivery mechanism, schema-stability commitment, EOD/holiday/exception handling.
- Resolve the questions before promoting the contract from required-only to desirable/aspirational.

**Caveats:**
- **Not a license to under-promise.** The required tier should be the genuine minimum-viable cadence, not a sandbagged number.
- **Re-pressure-test on cadence change.** "We can do daily" sometimes means "we can do daily on weekdays excluding month-end" — surface those edges before committing.
- **Architecture must support all tiers.** Building the tool against the required tier is fine; building it *only* for the required tier (e.g., assuming monthly throughout) creates a redo when cadence increases.

---

## Probe the Demonstrability Gap Before Assuming a Capability Gap
**Learned from:** hs-commerce-one Stage 2.5 (2026-04-26)
**Date added:** 2026-05-05
**Domain:** Scoping, stakeholder management, consulting engagements

**Context:** When a stakeholder asks for a "port" or "migration" of an existing tool surface (CLI → web, internal page → public page, prototype → production) and the existing surface already has full functional capability.

**Pattern:** Before scoping the port, probe the *why* with a single question: "What does this unblock that the current surface doesn't?" The answer almost never matches the framing. A CLI-to-web ask is rarely about CLI deficiency; it's usually about **demonstrability** — the inability to show stakeholders what the tool does in a credible-looking way. Reframe acceptance criteria around the actual blocker (audit visibility, presentability, replayable demos) rather than feature parity, and the design center shifts: required-on-mutate `reason` fields, URL-state-replayable views, in-app audit timelines, and verdict banners that can't be missed in a screen-share become *first-class* rather than nice-to-have.

**Why it works:** A stakeholder articulating "I need a GUI" is reporting a symptom; the cause is usually that the current surface doesn't *make the work visible* in a way that builds confidence. Functional parity treats the symptom; **audit-visibility-first design** treats the cause. Once acceptance criteria are demonstrability-shaped instead of feature-shaped, build sequencing changes (lead with the page that has the highest demonstration value, not the page that's easiest), test strategy changes (the demo script becomes an e2e spec), and the kill criteria sharpen (any single page exceeds N days → the design is wrong, not the scope).

**Caveats:**
- **Doesn't apply when capability really is the gap.** If the CLI lacks a feature the user needs daily, port that feature first. Probe is a precaution against wrong framing, not a refusal to take stated requirements at face value.
- **Probe is a single question, not an interview.** "What does this unblock?" — if the answer is "showing [stakeholder] what we're capable of," demonstrability gap; if it's "I can't do X in the CLI," capability gap. Don't keep digging once the answer is clear.
- **Consult both stakeholders' frames, not just the build user's.** The asker may not know they want demonstrability; the asker's customer (the demonstrability-consumer) is the actual target. Architect the demonstrability features for that downstream consumer.
- **Capability parity is still the floor.** Demonstrability-shaped design doesn't mean dropping features the CLI has; it means *adding* visibility that the CLI lacks.

---

## UI as a Correctness-Checking Tool for the Author, Not Just a Reviewer Surface
**Learned from:** hs-commerce-one Stage 2.7 (2026-04-26)
**Date added:** 2026-05-05
**Domain:** Architecture, UI, tools that author relational data (mappings, hierarchies, allocations, attestations, classifications)

**Context:** When designing tools that author *relational* data — where each authored row is a decision about how one entity connects to another (a mapping from source account to target account; an allocation across cost centers; a classification under a hierarchy; an attestation linking evidence to a control). The "build the schema first, build the UI on top" sequencing assumes the UI is a presentation layer. For relational-authoring tools, that assumption is wrong.

**Pattern:** Treat the UI as the author's primary correctness-checking surface, not a downstream view. Without seeing the parent–child rollup chain *while authoring*, the author can't tell if their decision is internally consistent. Without seeing the source-side context, the author can't tell if a sub-account decision conflicts with its peer. **The UI's first user is the author, and its first job is to surface inconsistencies before they're committed.** Reviewers and auditors are the UI's *second* and *third* users.

This inverts the usual sequencing constraint: the UI is not a layer to design after the schema is set. **Mock the UI in parallel with the schema.** If a screen for the most common authoring decision can't be drawn legibly from the proposed schema, the schema is wrong. The schema's job is to make the UI possible; the UI's job is to make the author correct.

**Operationalization:**

1. **UI mockups are part of the Architect's deliverable, not a follow-on increment.** When the Architect drafts a schema for a relational-authoring tool, the deliverable includes paper or wireframe mockups of (a) the most common authoring screen, (b) the most common review screen, and (c) any screen that would show a consistency violation. If any of the three can't be drawn from the schema, the schema lacks fields the author needs to see.
2. **Lead authoring screens with the relational context, not the editable fields.** The label and rollup chain of the *thing being authored against* (the source row, the target hierarchy, the peer-row context) is denser real estate than the input fields themselves. Authors edit confidently when they see what they're editing into; they edit nervously when they see only blank fields.
3. **Visualize inheritance and override provenance inline.** When a value is inherited from a default rule, show "(inherited)" without requiring the author to click into a different view. When a value is overridden, show the override marker and the reason inline. Provenance separated from the value is provenance ignored.
4. **Show the consistency check at authoring time, not just at validation time.** If the system can detect that a decision contradicts a peer decision, surface it inline as the author writes the value — not as a validation error after submit.
5. **Hierarchy navigation is a primary UI affordance, not a secondary view.** For tools mapping into a chart of accounts, a category tree, a cost-center hierarchy, or any nested structure, the tree is part of every authoring screen — not a separate "lookup" page.

**Why it works:** Relational data is data about *relationships*, and a relationship is intrinsically multi-entity. A schema-first design tends to model each row as a flat record with foreign keys; a UI-first design forces the question "what does the author need to see to author this row correctly?" — and that question almost always includes context fields the schema-first design didn't think to expose. The UI mockup is the cheapest way to surface those context-field requirements before code is written.

The deeper principle: **errors caught at authoring time are 1× cost; errors caught at review time are 10× cost; errors caught at audit time are 100× cost** (and rebuild the trust deficit on top).

**Caveats:**
- **Doesn't apply uniformly to non-authoring surfaces.** A reporting dashboard or read-only view doesn't need this treatment — the user is consuming, not deciding. The pattern is specifically for *authoring* surfaces where the user commits decisions.
- **Doesn't replace schema rigor.** UI-first does not mean schema-loose. Schema decisions are made with UI legibility as a constraint *alongside* normal-form, query-performance, and audit-trail constraints. All four constraints negotiate; none dominates.
- **Doesn't apply when the schema is fully derivable from a fixed-shape input.** If the authoring is "import this CSV that follows a fixed format," the UI is a format-validation surface and standard schema-first sequencing is fine. The pattern applies when the author is making *judgment calls* row by row.
- **Doesn't mean over-design the UI before functionality.** Mockups for authoring/review/violation screens are sufficient at Architect-phase. Pixel-precision visual design is still downstream of working code.
- **Generalizes beyond accounting.** Surfaced in a GL-mapping context but applies to any authoring of annotated graphs of relations: data-pipeline lineage tools, security-control attestation tools, ETL-mapping tools, schema-mapping tools, taxonomy-classification tools, evidence-linking tools.

---

## Architect Validates Domain Rules Against Live Source Data
**Learned from:** hs-commerce-one Stage 2.7 (2026-04-27)
**Date added:** 2026-05-05
**Domain:** Architecture, agent-pipeline composition, domain-rule design

**Context:** When the Architect phase locks a *domain rule* — a derivation, classification, or mapping that translates source-format values into the canonical model — and a sibling rule already exists for a different source format. The natural move is copy-paste-with-adjustment from the sibling. The natural failure is silent misclassification when the new source has different value patterns from the old.

**Pattern:** The Architect must validate the proposed rule against actual source values, not just the Researcher's structural summary. Structural findings ("column X exists with values of type Y; v1 loader discards it") are necessary but not sufficient. Run the proposed rule mentally over a sample of actual values — or programmatically over the live data — before locking it.

**Operationalization:**

1. **At delegation time (Architect-as-subagent):** the prompt explicitly instructs the agent to inspect actual source values before locking the rule. Concretely: include "Use `<command> to read N rows of column X`" in the Architect's brief. Skipping this step almost always produces a rule that fits the agent's structural model of the data, not the data's actual shape.
2. **At persona-adoption time (Architect-as-myself):** treat rule-design as a two-pass operation. Pass 1: "what rule would I write from the Researcher's findings?" Pass 2: "what does the rule produce on the actual data?" Pass 2 surfaces compound cases, range collisions, sentinel values that look like data.
3. **In the Implementer brief:** pin a unit test on the surprising cases — the compound-1, the collision-2, the sentinel-3. Capture rule behavior on these cases as test, not as the Architect's memory. The pin in the unit test is the durable artifact; the Architect's reasoning evaporates after the session.

**How it composes with the antipattern "Subagent Finding Propagated Without Checking":** the antipattern is the failure mode at propagation time; this pattern is the prevention at design time. Researcher gives structure; Architect validates against values *at the depth they inspected*; Reviewer extends validation to depths the Architect didn't reach; Implementer ties out via unit tests. Each phase has a discrete, verifiable handoff; the structural-vs-domain gap closes iteratively, not at any single step.

**Refinement (multi-discriminator case):** Pass 2 must cover *all candidate discriminator columns*, not just the most obvious one. When multiple candidate discriminator columns exist, inspecting a subset is insufficient — the design must identify which column actually carries the signal, not the first column that gives 80% accuracy. The Reviewer phase is the safety net; Reviewer re-runs Pass 2 at depths the Architect didn't reach. Both phases require the same explicit prompt: include "Verify live-data claims by running a script over the source" in the Reviewer's brief, not just the Architect's.

**Second instance (schema-CHECK case):** "live source data" in this pattern means **constraints + data values + indexes + invariants**, not just the values that show up under a SELECT. Schema CHECK constraints are load-bearing structural elements; the Architect's Pass 2 must include "for each CHECK on the affected tables, does my proposed contract honor it?" alongside "does the rule produce sensible output on real values?" When delegating Architect work for any contract that mutates a table, instruct the agent to enumerate the CHECK constraints on that table and verify each constraint against the proposed request shape.

**Caveat:** doesn't apply to *infrastructure* rules — the rule that says "every load gets a UUID" or "every row has a `recorded_at` timestamp" is structural, not domain. Live-data validation is unnecessary for those. Apply to rules that translate source-format values into canonical-model values; the boundary is "is this rule a function of source-data shape, or just of the schema?"

---

## Generalize Stack-Narrow Learnings; Keep the Original Case as a Stack-Instance Footer
**Learned from:** french-toast accelerator curation discipline (Apr–May 2026)
**Date added:** 2026-05-07
**Domain:** Memory curation, contribute-back hygiene, cross-project knowledge transfer

**Context:** A pattern or antipattern was captured from a real engagement, but the title and body name a specific stack/tool/library — Drizzle+SQLite, npm, bash, etc. The lesson generalizes (most ORMs that ALTER TABLE ADD COLUMN have the same issue; most package-manager auto-fixers can propose regressive versions; most long-lived OSes ship older shells than dev) but the entry as written reads as stack-specific guidance. CONTRIBUTING.md's bar is "would this help someone starting a completely different project?" — stack-named titles fail that bar even when the underlying lesson is general.

**Pattern:** Refactor the entry in place to (1) abstract the title and body into the general principle and (2) preserve the original case as a `**Stack instance:**` footer. The captured pain stays in the document; the generalization makes the lesson discoverable. Specifically:

1. **Title** drops stack names. "Drizzle SQLite ALTER TABLE" → "ORM-Emitted ALTER TABLE Drops FK Action Clauses." "Trusting `npm audit fix --force`" → "Trusting Auto-Remediation Tooling Without Reading the Suggested Fix." "Bash 4+ Idioms in Scripts Run on macOS" → "Shell Scripts That Assume a Newer Shell Than the Target Provides."
2. **Body sections** (`What happened` / `Why it seemed like a good idea` / `What to do instead` / `How to detect it early`; or `Context` / `Pattern` / `Why it works` / `Caveats`) speak the general lesson. Use the abstract failure shape, not the specific tool name.
3. **`**Stack instance:**` footer** holds the original concrete case: project, stack, exact reproduction, and the specific fix. This is where future readers anchored to the same stack find the recipe.
4. **Index row** updates to the new title and tags; the one-liner names the general lesson with "First seen `<stack>`" appended so readers searching the specific case still find it.
5. **Provenance line** ("Learned from:" / "First seen:") is preserved verbatim — the captured-pain receipt has audit value and shouldn't be rewritten.

**Why it works:** The contribute-back loop fails when entries are too narrow to apply elsewhere; entries are too narrow when their *titles and headers* are stack-named, even if the body's lesson is general. The Stack-instance footer pattern decouples discovery (general title) from specificity (concrete recipe). Two readers — one on the same stack, one on a different stack — both get value from the same entry. Without the footer, generalizing destroys the captured-pain receipt; without the generalization, the entry is invisible to the different-stack reader. The technique also keeps refactor commits diff-small and mechanical (rewrite title + body, append footer, update index row) — easy to review.

**Caveats:**
- **Not all stack-narrow entries generalize.** If the lesson really is specific to one tool's quirks (e.g., "this exact CLI flag changed behavior in version X.Y.Z of one tool"), keep it stack-named — generalizing dilutes the value. Test: can you state the general failure shape in 1–2 sentences without naming the tool? If yes, generalize. If not, keep it specific.
- **Don't generalize speculatively.** The Stack-instance footer should describe a *seen* case, not "and this could also happen with Y." Speculation belongs in caveats, not as evidence. Wait for the second instance (or a clearly identical failure shape on inspection) before claiming the footer covers a stack you haven't actually hit.
- **The technique itself is curatorial, not domain.** It's about how to maintain `memory/patterns.md` and `memory/antipatterns.md`, not about a domain pattern in the application code. Apply during contribute-back review or end-of-project promotion, not during the original capture (capture is allowed to be stack-specific — the generalization is the editor's pass).

**Validation in practice (two instances, identical diff shape):**
- **Drizzle+SQLite → general (`6bed11c`, 2026-04-28).** Two antipatterns from the Consulting Platform engagement were originally written as Drizzle+SQLite-specific. After review, one became "ORM-Emitted ALTER TABLE Drops FK Action Clauses" with detection extended to Postgres via `information_schema.referential_constraints`; the other became "Mixing Dev-Sync and Formal-Migration ORM Tooling" applicable to any ORM with paired push/migrate modes (Prisma, etc.).
- **npm audit + bash 3.2 → general (`a12e45a`, 2026-05-07).** Two antipatterns from the hs-commerce-one engagement followed the same refactor: "Trusting `npm audit fix --force`" became "Trusting Auto-Remediation Tooling Without Reading the Suggested Fix" (covering pnpm/yarn audit, pip-audit, Snyk wizard, Dependabot auto-merge); "Bash 4+ Idioms in Scripts Run on macOS" became "Shell Scripts That Assume a Newer Shell Than the Target Provides" (covering Alpine busybox, BSD sh).

In both cases the diff shape was nearly identical (~28 +/- in `antipatterns.md`, ~4 +/- in `index.md`, no changes to the captured pain itself, just relocated to the footer). Apply on contribute-back review when an entry's title or section headers name a specific stack but the body teaches a general lesson.

---

## Test the Enforcement Mechanism Before Trusting It
**Learned from:** french-toast native-claude-primitives engagement (Jun 2026)
**Date added:** 2026-06-09
**Domain:** Hooks, guards, validators, CI gates — any code whose job is to *block* something

**Context:** When you build a mechanism whose entire purpose is to deny (a `PreToolUse` hook, a permission guard, a lint rule, a CI gate, an input validator), a subtle failure mode is that it *appears* to work while doing nothing — or while denying everything. The mechanism produces an exit code or a pass/fail, and at a glance the artifact looks wired. But "wired" is not "enforcing." A guard that errors out on every invocation returns the block exit code for the wrong reason; a validator with an unanchored regex passes inputs it should catch; a gate matching the wrong field is inert.

**Pattern:** Before trusting a deny-mechanism, run it against a table of inputs covering all three classes: **should-allow**, **should-block**, and **edge** (malformed input, the boundary case, the "looks-dangerous-but-isn't" case like a filename containing `rm`). Assert the exact result for each. Only when allow-cases pass *and* block-cases block *and* edges resolve correctly is the mechanism proven. A green run where everything blocks is not a pass — it's the most common false positive.

**Why it works:** Deny-mechanisms fail in a direction that's invisible to casual inspection: over-blocking looks like "strict and working," under-blocking looks like "permissive and working," and a crash-on-every-call looks like "strict and working." Only a mixed allow/block/edge suite distinguishes the three. The discipline also forces you to enumerate what *should* pass, which surfaces over-broad rules before they wedge real work.

**Stack instance:** Building `hooks/readonly-bash-guard.py`, a `PreToolUse` hook to enforce read-only Bash in the fan-out subagents. First cut was a bash heredoc nested in `$(...)`; a backtick and an unbalanced paren in the denylist regex broke shell parsing, so *every* invocation exited 2. A 27-case allow/block/edge suite caught it immediately — all 7 should-allow cases failed with rc=2 alongside the should-block cases, plus an "unexpected EOF" error. Without the allow cases in the suite, the all-blocks run would have read as a pass and shipped a guard that denied every command. Rewrote as standalone Python; 27/27 green. Related: [production-readiness skill] theater detection — an unrun guard is theater.

---

## Self-Referential Validation
**Learned from:** french-toast native-claude-primitives engagement (Jun 2026)
**Date added:** 2026-06-09
**Domain:** Testing newly-built tooling, frameworks, agent machinery, pipelines

**Context:** You've just built or migrated a piece of machinery (a fan-out pipeline, a review harness, a code-gen step, a linter) and need to validate it actually works end-to-end — not just that the files parse. Synthetic test inputs are cheap but unconvincing; they don't exercise the machinery at the scale and shape of real use, and a passing synthetic test can hide integration gaps.

**Pattern:** Validate the new machinery by pointing it at the change that introduced it. The diff/commit that built the fan-out units becomes the changeset the fan-out units review; the new research pipeline researches its own design; the new test harness runs against the code that added it. The exercise has the exact structure of real use (real diff, real parallel dispatch, real synthesis), it's free (the artifact already exists), and it produces a useful by-product — a genuine review/research pass on work you just did, often catching real issues.

**Why it works:** Self-referential validation is honest in a way synthetic tests aren't: it runs the machinery at production shape against material the author cares about, so gaps surface as real findings rather than contrived assertions. It also resolves "verification debt" cleanly — machinery that "registers at session start, unproven until reload" gets proven the moment a real change flows through it. The by-product findings are a bonus: in practice the test pass surfaced two real defects (a soft-not-hard auto-delegation lever, an honor-system Bash boundary) that a synthetic smoke test would never have produced.

**Caveats:** Works best when the machinery's input is *content* (a diff, a question, a corpus) rather than environmental state. Don't mistake a self-referential pass for full coverage — it exercises one real shape, not all shapes; pair it with a residual-risk note for the cases the single pass couldn't trigger (e.g. behavior under auto-delegation that explicit dispatch can't test).

---

## Polymorphic Optional Reference via Nullable FKs + an Always-Present Captured Label
**Learned from:** highspring.work data-team T4 staffing forecast (Jul 2026)
**Date added:** 2026-07-04
**Domain:** Relational schema design; "this record points at one of N target types, and must survive deletion of the target"

**Context:** A record needs to reference *one of several* entity types (a staffing line points at an engagement, a pipeline deal, or a free-form placeholder), the reference is optional/interchangeable, and the referencing row must survive deletion of whatever it points at (no broken FK, graceful degrade). The tempting model is a single (ref_type, ref_id) pair plus a strict `CHECK` that "exactly one reference is set."

**Pattern:** Use **N separate nullable foreign keys**, each with a real FK constraint and `ON DELETE SET NULL`, plus a **non-nullable captured label column** (e.g. `project_name`) that is always populated — from the linked record's name at write time when a link is chosen, or typed directly for the free-form case. Derive the "kind" in code from which FK is set. Enforce "at most one link" with a *weak* SQL CHECK (`NOT (a IS NOT NULL AND b IS NOT NULL)`) and the full "exactly one *or* a label" rule at the application write boundary. On deletion of a target, `SET NULL` nulls that one FK and the row degrades to displaying its captured label.

**Why it works:** A *strict* "exactly one ref set" CHECK is a trap here — when `ON DELETE SET NULL` fires it nulls the FK, which would violate the strict CHECK and **abort the parent delete** (you can no longer delete an engagement that any line points at). The weak CHECK is safe because `SET NULL` can only make "not both set" *more* true, never violate it. The always-present label decouples display from the link's existence, so deletion is a graceful degrade instead of a broken reference or a forced cascade. Real FKs (vs. a soft type+id pair) keep referential integrity and give you the `SET NULL` behavior for free.

**Caveats:** Validate the interaction against the **real** DB engine, not just reasoning — the CHECK-fires-on-SET-NULL behavior is engine-specific and exactly the kind of thing an integration test against the shipping adapter catches (assert that deleting a linked target succeeds *and* nulls the FK *and* leaves the row readable). The captured label can drift from a later-renamed target; prefer the live join for display and fall back to the label only once the FK is null. Scales to N types but gets noisy past 3-4 nullable FK columns — past that, reconsider a polymorphic association table.

## A Breakdown Reconciles to the Headline Metric It Sits Under
**Learned from:** highspring.work data-team — revenue-source bar under the Annual Win Target (Jul 2026)
**Date added:** 2026-07-06
**Domain:** Data-viz / metric composition; adding a "where is it coming from?" breakdown beside an existing headline number

**Context:** A headline metric already drives a surface (won$ vs. annual target). The ask is a breakdown that shows the *composition* of that progress ("how are we getting there?"). Several plausibly-related measures are in scope — here the opportunity carried both `deal_size_cents` (what drives the target) and a separate `dt_attrib_revenue_cents` (data-team's attributable slice, a *different* purpose). Reaching for the richer-looking attribution number would have produced a bar that silently fails to sum to the headline it sits beneath.

**Pattern:** A breakdown placed under a headline metric must **sum the exact same quantity the headline sums**, just grouped by the new dimension — same rows (WON stage), same column (`deal_size_cents`), same filter. Compute it from one shared source so the segments provably reconcile to the total (a test asserts `sum(segments) === headlineTotal`). Preserve *every* dollar: rows with a null/unknown group collapse into an explicit **Unattributed** bucket rather than being dropped, so the composition never quietly under-counts. Keep tangential measures (attribution, a different revenue lens) out of this bar — they belong to their own question.

**Why it works:** A composition that doesn't add up to the number above it is worse than no breakdown — it reads as authoritative while quietly disagreeing with the headline, and the discrepancy is invisible until someone adds the segments by hand. Sharing the source query makes reconciliation structural, not a coincidence to re-verify each change. The explicit Unattributed bucket makes "we don't know the source of this $X" a *visible* fact instead of a silent omission. This is the composition-side corollary of keeping distinct-purpose measures separate ([[attribution-purpose-split]]): the same field-purpose discipline that says "don't conflate selling-side attribution with team-P&L" also says "don't substitute it for the deal-size the target is measured in."

**Caveats:** Per-segment percentages are rounded for display and may not total exactly 100 (a 1px bar gap); keep the absolute $ per segment in the legend/aria label as the honest figure, and derive percentages from the shared total, not from each other. If a future headline changes its measure (e.g. target starts counting attribution), the breakdown query must move with it — bind them in the same module so the coupling is obvious.

## Additive-First: Keep the Old Source Live Until Its Replacement Lands
**Learned from:** highspring.work data-team — cost-model redesign (R-DT7), Increment A1 (Jul 2026)
**Date added:** 2026-07-06
**Domain:** Increment sequencing; splitting a data-source swap across multiple increments/PRs

**Context:** A multi-increment redesign replaced a per-assignment hand-entered `cost_rate_cents` with an effective-dated by-level cost table. The written plan put "remove the per-line cost input" in the FIRST increment (A) and the new margin engine that reads the cost table in the SECOND (B). Following the plan literally would have stripped the only cost source the live staffing board reads for margin, so every margin would break (or go partial) in the interim between A shipping and B landing.

**Pattern:** When a swap spans increments, make the early increment **purely additive** — introduce the new table/logic + tests, leave the old path fully intact and still authoritative — and perform the **removal + cutover atomically** in the increment that wires the replacement in. Reorder the plan so no increment ends in a state where a live computation has lost its input. A plan step that says "remove X in increment A" while X's replacement arrives in increment B is a sequencing smell; flip it to "add the replacement (A), then swap + remove (B)."

**Why it works:** Each increment leaves the system in a shippable, non-regressed state, so increments can land, be reviewed, and even ship independently without a broken window. Additive changes are low-risk and easy to verify (existing tests stay green because nothing they cover changed); the risky behavior change is concentrated in one atomic increment where the old and new paths are swapped together and tested against each other. It also decouples review: the foundational, mechanical increment doesn't carry the contentious behavior change.

**Caveats:** The deprecated-but-live old source is intentional debt for the interim — log it explicitly (column retained, input still shown, old calc still running) so a reviewer doesn't "helpfully" delete it early. Deprecate (stop reading/writing) rather than destructively drop, so the cutover increment stays reversible. This is about sequencing across increments; within a single atomic increment, remove-and-replace together is fine.

## Spread a Lump Value Over Time by a Periodic Driver So the Series Reconciles to the Total
**Learned from:** highspring.work data-team — R-DT8 charts, FFP revenue on a monthly timeline (Jul 2026)
**Date added:** 2026-07-06
**Domain:** Time-series / metric composition; charting a non-periodic value alongside periodic ones

**Context:** A time-series chart needs to plot a quantity that has no natural per-period value. Here: fixed-fee (FFP) engagement revenue is a single lump (recognized all-time as `fixed_revenue - cumulative cost`), but a monthly margin/revenue chart needs a per-month revenue number, and cost IS periodic (level cost x hours that month). Plotting the lump in one month spikes the trend; omitting it makes the monthly series fail to sum to the all-time headline the chart sits beside.

**Pattern:** Recognize the lump across periods **in proportion to a driver that IS periodic and that you already sum** — here, cost incurred that period (percentage-of-completion): `period_value = lump x period_driver / total_driver`. Allocate with an integer remainder pass (see `allocateProRata`) so the periods sum EXACTLY to the lump, not approximately. The periodic margin then reconciles to the all-time figure by construction: `sum(period_revenue) - sum(period_cost) = lump - total_cost`. Pick a driver that is zero exactly when nothing should be recognized yet (cost = 0 -> no delivery -> no revenue recognized), which keeps "actual" honest.

**Why it works:** The chart and the headline agree because both are the same arithmetic grouped differently ([[a-breakdown-reconciles-to-the-headline-metric-it-sits-under]] applied to the *time* dimension). Using cost-to-completion needs no extra data (no engagement start/end dates) and matches how the lump is defined all-time. The exact-remainder allocation prevents rounding drift from accumulating into a visible mismatch across many periods.

**Caveats:** The driver's *total* is the denominator, so recognition is retroactively re-derived as more of the driver accrues — fine for an indicative, recomputed-on-load chart, wrong for a booked ledger (don't reuse this to post revenue). The zero-driver edge (lump exists, driver still 0) recognizes nothing yet, so a point-in-time headline that books the full lump can momentarily exceed the timeline sum — document it. If you need smooth recognition independent of the driver, that's straight-line over a known span (needs the span dates), a different choice.

## Inject the Source Resolver as a Closure So a New Data Source Is a Lookup Swap, Not an Engine Change
**Learned from:** highspring.work data-team — R-DT9 subcontractor cost (Jul 2026)
**Date added:** 2026-07-07
**Domain:** Compute engines over sourced data (margin/cost/pricing/rules); dependency injection at the DB boundary

**Context:** The FFP-aware margin engine (R-DT7.2) was built DB-free: it takes an injected `costAt(personId, week) => cents | null` closure, assembled by the DB layer from effective-dated indexes, and never touches the DB itself. When subcontractors arrived (R-DT9) needing a *completely different cost source* — a per-person negotiated pay rate instead of the six-title ladder — the entire feature's compute side (per-line accumulation, FFP pro-rata split, team P&L rollup, the charts) changed by **zero lines**. The only behavioral edit was the resolver: gate on `is_subcontractor`, return the per-person rate for subs and the ladder rate for employees. One branch, in one place.

**Pattern:** When building a compute engine over data that has exactly one source *today*, still inject the source as a resolver closure at the DB/domain boundary rather than reaching into the specific table inside the engine. New or alternate sources (a second cost basis, a per-entity override, a different pricing tier) then become a swap/branch inside the resolver — the pure engine, its rounding, its reconciliation, and its tests are untouched. Keep the resolver's contract source-agnostic (here: `(key, week) -> value | null`, with `null` meaning "no rate → partial", never a silent 0).

**Why it works:** The engine depends on a *capability* (resolve a value for a key), not a *table*, so the set of sources is open for extension without modifying the closed, tested compute path — the seam is exactly where variation lives. The null-as-partial contract means a new source that has gaps degrades identically to the old one, with no new "silent $0" failure mode. Gating the branch on an explicit discriminator (the `is_subcontractor` flag), not on "does a row happen to exist," keeps the two sources from bleeding into each other — an employee with a stray per-person row still reads the ladder, and vice versa (both directions worth a test).

**Caveats:** The payoff is only banked if the resolver stays genuinely pure of source-specific assumptions — the day the engine special-cases one source's shape, the seam is gone. Decide the precedence rule explicitly (flag-gated here) rather than by row-existence, or you get ambiguous double-source lookups. This is the composition-time twin of [[additive-first-keep-the-old-source-live-until-its-replacement-lands]]: additive-first keeps the *old* source live during a swap; this keeps the *engine* indifferent to which source answers.

## Zero-Dependency Charts: Server-Render SVG From a Pure-Math Primitive
**Learned from:** highspring.work data-team — R-DT10 / T5.1 charts visualization foundation (Jul 2026)
**Date added:** 2026-07-07
**Domain:** Data-viz on a zero-client-JS / dependency-free stack (Astro SSR, dual-deploy); anywhere "better than CSS bars" is wanted without adopting a charting library

**Context:** The charts tab rendered six views as CSS-width scaled bars (copy-pasted per view), which cannot express a trend line, a dual-series comparison, a zero-straddling margin, or a funnel. The stack forbids client JS and third-party deps and builds one source for two targets (Cloudflare + Node). The move that satisfied all of it: server-render inline SVG, with the geometry factored into a pure, unit-tested `.ts` module and the markup in thin `.astro` components.

**Pattern:** Split the work along a testability seam. A pure module (`chart-primitives.ts`: `linearScale`, `niceTicks`, `linePath`, `areaPath`, `clamp`) returns float pixel coordinates and SVG path strings from numbers only (no I/O, no DOM) and carries the unit tests. Thin components (`LineChart`/`BarChart`/`Funnel`.astro) turn those into markup, pulling color exclusively from Tier-2 brand-token classes (`fill`/`stroke` on SVG, `background` on legend swatches) so the token layer stays the single source of truth. Three non-obvious rules that make it honest:
- **Anchor the value axis at zero** (`Math.min(0, ...v)` / `Math.max(0, ...v)`) so negatives render below the baseline. The old bars used `abs()` for width and lost the sign visually; a loss looked like a small profit.
- **Redundant accessibility encoding**, not clever encoding: `role="img"` + `aria-label` on the `<svg>`, PLUS a `.visually-hidden` `<table>` as the actual screen-reader path, PLUS always-labeled values/legends so nothing is color- or position-only. (Do NOT count SVG `<title>` as the SR affordance — see the antipattern.)
- **Keep it a presentation-layer swap.** Consume the existing aggregated data shape verbatim; touch no engine code. Reconciliation to the headline is then preserved by construction, and the diff is reviewable as "markup only."

**Why it works:** The arithmetic (scales, ticks, paths, zero-baseline, negative divergence) is exactly the part that silently breaks and exactly the part a pure module makes unit-testable; the `.astro` shell is thin enough to verify by eye + build. Zero JS and zero deps mean the same SVG renders identically on both deploy targets with no hydration and no bundle. Token-class color means a brand change still propagates in one place. Anchoring at zero and labeling every figure keeps the richer visual as honest as the bars were.

**Caveats:** No client JS means no hover/zoom interactivity beyond native SVG `<title>` tooltips and CSS `:hover`, and no resize redraw (use `viewBox` + `width:100%` so the browser scales it). The `.astro` render path itself stays unit-untested unless you extract its mapping into the pure module — acknowledge that coverage boundary rather than adding a fake render test. Multi-series charts assume index-aligned equal-length series (document the precondition on the props). `niceTicks` must dedupe after integer rounding and bail on non-finite input, or tiny/broken ranges produce stacked or NaN gridlines. Pairs with [[a-breakdown-reconciles-to-the-headline-metric-it-sits-under]] and [[spread-a-lump-value-over-time-by-a-periodic-driver-so-the-series-reconciles-to-the-total]] (this renders what those compute).

## Reversible Archive Over Hard Delete When Deletion Cascades to Analytical History — and Always Ship the Restore Surface
**Learned from:** highspring.work data-team — R-DT1 "delete a person from the roster" (Jul 2026)
**Date added:** 2026-07-07
**Domain:** Destructive actions on entities that are referenced by analytical/attribution/ledger records; CRUD UX on a zero-JS stack

**Context:** A user asked for a "delete person" affordance on the team roster. But `person` is referenced `ON DELETE CASCADE` by `staffing_assignment`, `engagement_staff`, and `opportunity_contributor` — a hard delete would silently erase that person's staffing hours and attribution credit, the exact rows that feed the cost/margin engine and the team-P&L story the tool exists to tell ([[attribution-purpose-split]]). A soft-delete (`status='inactive'`) already existed and the roster hid inactive people — but there was no way to *see* an archived person, so archiving was a one-way trip with no path back.

**Pattern:** When the requested "delete" targets an entity whose deletion cascades into records that feed analytics, attribution, or any historical rollup, expose **archive (a reversible status flip), not hard delete** — and treat the **restore surface as part of the same change, not a follow-up**. A hidden soft-delete with no way to list or reverse it is a one-way trap that reads as data loss to the user. Concretely: (1) archive = flip a status the read paths already filter on; (2) render an "Archived" section that lists the hidden rows with a Restore action, so the round-trip is visible and self-service; (3) keep the hard-delete function if it exists, but do NOT wire it to any UI path without an explicit, per-case decision about the destroyed history. On a zero-JS stack the archive/restore action is a POST form; making the whole list row/card *also* a link without nesting a `<button>` in an `<a>` is a stretched-link overlay (`::after { position:absolute; inset:0 }` on the link) with the action lifted above it (`position:relative; z-index:1`).

**Why it works:** The cascade is invisible at the call site — `DELETE FROM person` looks local but detonates three other tables — so the safe default is the one that preserves the rows the rest of the system reconciles against. Reversibility is what lets you skip a confirmation dialog (impossible without client JS anyway): a stray Archive is a one-click Restore, so the visible Archived section *is* the safety net. Flipping a status the read paths already filter on means zero new query logic and the entity stays joinable from its historical references (no orphaned FKs, no NULLed attribution).

**Caveats:** Restore has to pick a target status — restoring to `active` is the sensible default, but an entity that was `pending`/some other state loses that nuance (surface a precise editor elsewhere; note the behavior). Archived rows must be excluded from headline counts and active pickers but still resolvable by their historical references — verify both. This is the deletion-side twin of [[additive-first-keep-the-old-source-live-until-its-replacement-lands]]. Distinct from [[re-partitioning-a-shared-collection-silently-starves-its-downstream-consumers]]: that's about which bucket a live row lands in; this is about never destroying the row at all when it anchors analytics.

## Surface a Breakdown by Exposing the Addends the Engine Already Summed
**Learned from:** highspring.work data-team — margin-by-person chart split by bill type (Jul 2026)
**Date added:** 2026-07-08
**Domain:** Adding a breakdown/drill-down to a chart or report over an existing aggregation engine

**Context:** The "Margin by person" chart showed one bar per person: total all-time margin, colored profit/loss. A request to break each bar down by fixed-fee vs T&M *looked* like new margin math. It wasn't — the engine (`computeMargins`) already computed the two components on separate code paths (T&M = hourly revenue − cost per line; FFP = pro-rata slice of `fixed_revenue − cumulative_cost`) and then folded both into a single `allTimeActualMarginCents`. The change was to stop summing them away: add `allTimeActualTmMarginCents` + `allTimeActualFfpMarginCents` beside the total, populate each on the path that already knew its category, and thread them out through the chart data shape. The total stayed the invariant `tm + ffp === total`.

**Pattern:** Before writing new aggregation for a breakdown you want to *display*, read the engine and check whether it already distinguishes the categories internally and merely adds them into one figure. If so, expose the addends as sibling fields next to the total rather than recomputing — the total remains the reconciliation anchor (`sum(parts) === total`, worth a test), and the categorizing logic (which is the part that's easy to get subtly wrong) is reused verbatim instead of re-derived in a second place that can drift. On the render side this can stay a presentation swap: a backward-compatible chart-component extension (e.g. an optional `group` field that clusters bars, no-op when unset) keeps every existing caller byte-identical.

**Why it works:** The engine's category split is the load-bearing, tested logic; a reimplementation in the view layer is a second source of truth that reconciles today and drifts tomorrow. Keeping the total as `sum(parts)` means the new breakdown reconciles to the headline *by construction* (same guarantee as [[a-breakdown-reconciles-to-the-headline-metric-it-sits-under]]), and the split test is a one-liner. Corollary to the charts foundation's "keep it a presentation-layer swap" ([[zero-dependency-charts-server-render-svg-from-a-pure-math-primitive]]): here the engine touch is minimal and additive (new fields, existing paths) precisely because the components were already computed — you're un-folding, not building.

**Caveats:** Only applies when the engine genuinely computes the categories separately; if the total is accumulated in one pass with no category distinction, a breakdown *is* new math — don't fake it by re-slicing the total in the view. Mind what the addend *means*: the FFP part here is a pro-rata slice of the engagement margin, not the person's standalone P&L, so the breakdown inherits the engine's attribution model — surface that rather than implying a per-person P&L. Filters that keyed off the total may need revisiting (a person whose parts net to zero but has activity should still show — filter on `part !== 0`, not `total !== 0`).

## Filter a Person-First Board as a View Lens: Recompute Additive Totals From the Slice, Keep Non-Additive Aggregates Whole
**Learned from:** highspring.work data-team — staffing board filters (status / person / project) + NetSuite ID on the row (Jul 2026)
**Date added:** 2026-07-08
**Domain:** Adding display filters to a person-first (or entity-first) board that carries per-entity aggregates — over-allocation flags, margin/P&L, capacity, rollups

**Context:** The staffing board is person-first: each person has N project lines, per-week projected/actual hours, a projected-total-vs-capacity row (over-allocation flag), and all-time margin figures from a separate engine. A request to filter by project status (= engagement status), person, and project *looks* like a query change but is cleanest as a pure display lens applied after the board + margin engine have run over the full set — the engine and its reconciliation stay untouched. The subtlety is what happens to the per-person aggregates once you hide some of a person's lines: an additive total (sum of projected hours) that keeps its full-set value no longer matches the visible rows, but an all-time margin figure is *defined* as whole-person and shouldn't move with a view filter at all.

**Pattern:** Filter as a view lens over the fully-computed board, and decide **per aggregate** whether it recomputes from the visible slice or stays whole-entity: (1) **additive, on-screen totals** (summed hours, counts) → recompute from the filtered lines so the numbers on screen add up; (2) **non-additive / all-time / engine-owned figures** (margin, P&L, attribution slices) → leave whole-entity and label them as such, because recomputing means re-running the engine and the figure's meaning is "this person overall," not "this slice." Drop entities left empty by a *line-level* filter (status/project) but keep everyone under a *pure entity-level* filter (person) unchanged — and preserve the "no filter → byte-identical to before" path (return the same objects, don't needlessly clone). Persist filters through every navigation and mutating round-trip via query params (week-nav links, the `back` field on row-save/capacity POSTs); an in-app-path redirect guard that already tolerates a query string (`safeNext` + `appendParam`) makes this free. Keep it zero-JS: a `GET` form whose fields *are* the query params, hidden `start` to preserve window, a Clear link, and a "showing X of Y" count.

**Why it works:** Filtering after the engine keeps the tested aggregation logic and its reconciliation invariants intact — the lens can't introduce a margin bug because it never touches margin math (kin to [[surface-a-breakdown-by-exposing-the-addends-the-engine-already-summed]], which also refuses to recompute in the view). The per-aggregate split is the honest reading of each number's contract: a summed-hours row claims "these rows total this," so it must track the visible rows; an all-time margin claims "this person, all time," so a view filter must NOT move it. The pure helper (`filterStaffingPeople` + `assignmentMatches` + a stable `projectKey`) is trivially unit-testable in isolation from the `.astro` shell — the same coverage boundary as [[zero-dependency-charts-server-render-svg-from-a-pure-math-primitive]]. Query-param persistence + a GET form means the whole feature ships with no client JS and identical behavior on every deploy target.

**Caveats:** The dangerous case is a **safety/warning aggregate computed from the slice** — here the over-allocation flag recomputes from visible lines, so filtering to one project can *hide* that a person is over-allocated across their other (now-hidden) work. That under-reporting is the opposite failure from a summed total that's merely cosmetically off; surface it explicitly (the person filter, likely the primary use, shows all their lines so it's exact there) or reconsider keeping that specific aggregate whole-entity. Match the filter's semantics to the field it cuts on: "project status" here means *engagement* status, so pipeline-deal and cross-functional lines have no status and correctly fall out of a status-filtered view — a different reading (always show them, narrow only among engagements) is a one-line change in the match predicate, so pin the intended semantic before building. Keep the option lists sourced from the *unfiltered* board so a filter can never hide its own option. Validate every param against resolvable values (drop stale/tampered ones to "no filter", never to an empty board). Don't key a project option on display metadata (a NetSuite number captured on one line but not another would split one project into two options) — key on the link id or folded name, treat the number as label only.

## Gated Primary Brand Source → Labeled Demo-Grade Fallback
**Learned from:** Commercial-insurance claims-UI engagement (see [the project retrospective](project-retrospectives/commercial-insurance-claims-ui.md))
**Date added:** 2026-07-15
**Domain:** Brand capture, research, design tokens

**Context:** When the authoritative brand source (a brand center, DAM, or guideline PDF) is behind a login you can't pass, but a demo/POC needs to look on-brand *now*.
**Pattern:** Don't block, and don't silently invent. (1) State the access barrier explicitly — which source, what gated it (e.g., "guidelines link out to Bynder login"). (2) Reconstruct from secondary sources (brand-color aggregators, first-party public site copy, press/IR pages) and tag every value with its source URL + a confidence level. (3) Label the whole artifact **demo-grade / pending verification** and enumerate exactly what the gated source would still resolve (neutrals, semantic colors, type scale, logo clear-space). (4) Surface — never resolve — conflicts between secondary sources for a stakeholder decision. (5) List the concrete asks that reach production-grade (brand-center access, logo files, the one conflict to resolve). Codify tokens later in the Brand Expert phase, not from the fallback values.
**Why it works:** It unblocks the demo without laundering guesses into apparent canon. The explicit "demo-grade + here's what to chase" framing converts a research dead-end into an action list for the stakeholder, and the confidence tags + conflict flags mean nobody downstream mistakes an aggregator's hex for the official value. Pairs with the existing "Multi-Source Brand Reconciliation" pattern (reconcile the sources) and honors the "Silently Resolving Brand Conflicts" antipattern (flag, don't pick).
**Caveats:** Only acceptable for demo/POC work. A production build must pull the true values from the authoritative source — the fallback is scaffolding with an expiry date, and the artifact should say so.

---

## Diagnose New-Domain Advisor Gaps as Industry-First; Compose Before Minting Roles
**Learned from:** Commercial-insurance claims-UI engagement (see [the project retrospective](project-retrospectives/commercial-insurance-claims-ui.md))
**Date added:** 2026-07-15
**Domain:** Accelerator hygiene, advisor system

**Context:** A project enters a domain the advisor roster doesn't cover, and the missing perspectives *feel* like missing roles (here: "Producer," "Head of Claims"). The reflex is to mint new roles.
**Pattern:** The advisor system is **role × industry composable** by design. Before creating any new role, diagnose the gap: is it an **industry** gap or a **role** gap? Almost always it's the industry. Test each "missing role" by asking whether an existing role composed with the new industry lens reproduces it — e.g., *Producer ≈ Business Development × Commercial Insurance*; *Head of Claims ≈ Operations Leader × Commercial Insurance*. If composition works, build **one industry file** (all three registration steps: profile + memory + index row) and compose; defer new roles until a composition *demonstrably* falls short. When a genuinely new role is warranted, source it from an SME via the `expert-interview` skill (conservative promotion), not from web research or the project's own UX/requirements interview — those are different interviews with different purposes.
**Why it works:** The distinctive knowledge in a new domain (vocabulary, stakeholder separation, regulatory posture, sensitivities) is overwhelmingly *industry* knowledge that layers onto generic roles — not new role-doctrine. Building one industry file is cheaper, more reusable (it composes with every existing role), and avoids role sprawl where near-duplicate roles drift. It also honors "Adopting Framework Features Without Observed Need": a new role earns its place only when composition provably can't cover it.
**Caveats:** Some domains do need a new role — a perspective no existing role captures even with the industry lens applied. Don't force-fit composition to avoid the work; the test is "does the composed advisor reproduce the perspective," judged honestly. And whichever you build, land *all* registration steps in one pass (see antipattern "Multi-Step Registration Where Only the Memory File Lands").

---

## Ground the Agent in Read-Only Tools Over the Authoritative Dataset (Surfacer Contract)
**Learned from:** Commercial-insurance claims-UI engagement (see [the project retrospective](project-retrospectives/commercial-insurance-claims-ui.md))
**Date added:** 2026-07-15
**Domain:** LLM apps, AI agents, trust/guardrails, data products

**Context:** Building a user-facing conversational agent over sensitive or authoritative operational data (claims, financials, records) where the stakeholder's acceptance bar is "I can trust the data" and where hallucinated figures, invented records, or cross-tenant leakage would be catastrophic to credibility.
**Pattern:** Give the LLM **no direct access to the data at all** — its only path is a set of **read-only tools** that query the authoritative dataset through the *same* code the UI uses (one metrics module, not a second implementation). Bind the access scope (tenant/book/user) server-side in the tool executor from the request context, **not** from a model-supplied argument, so the model physically cannot widen its own scope. Encode the behavioral contract in the system prompt as hard rules — surfacer/aggregator only; never invent numbers/ids/statuses; every figure carries its "as of" date; sensitive estimates (e.g. reserves) labeled as estimates; never predict outcomes it isn't authoritative for — route those to the human owner; say "outside your scope" / "I can't answer that from the data" rather than guessing. Surface a small "grounded in your data" affordance in the UI when tools were actually used.
**Why it works:** Tool-gated data access makes hallucinated facts structurally hard rather than prompt-discouraged — the model can only state what a tool returned, and scope is enforced in code the model can't reach. Sharing the UI's metrics module means the chat answer and the on-screen number can't disagree (the usual way a demo loses trust). The named-guardrail system prompt held under adversarial testing (asked to predict a litigation outcome, the agent refused and routed to the advocate). This is the validated form of the earlier "surfacer/aggregator-only" design commitment.
**Caveats:** Latency scales with tool round-trips — keep the tool surface small and coarse (a book summary + a filtered query + a single-record fetch covers most asks); use a mid/low effort setting for snappy, terse answers. The contract is only as good as the *tools'* own scoping — a tool that ignores the bound scope re-opens the leak, so scope-enforce in one place and test it. Grounding stops hallucinated *data*; it does not stop a wrong *interpretation*, so keep the agent read-only and route decisions/outcomes to the human owner.
