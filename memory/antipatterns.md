# Antipatterns

Things that failed, caused pain, or wasted time. Check this list before making architectural decisions.

> **Scanning first?** See [memory/index.md](index.md) for a scannable list of all entries across patterns, antipatterns, and decisions.

<!-- 
FORMAT FOR NEW ENTRIES:

## [Antipattern Name]
**Learned from:** [Project name or context]  
**Date added:** [YYYY-MM-DD]  
**Pain level:** [Low / Medium / High / Critical]

**What happened:** [What went wrong]
**Why it seemed like a good idea:** [The reasoning that led to the mistake]
**What to do instead:** [The better approach]
**How to detect it early:** [Warning signs that you're about to repeat this]
-->

---

## Reusable-Kit Oversimplification Below the Craft Bar
**Learned from:** highspring.work Increment 1, first Falcon case study (see [the highspring-work-showcase retrospective](project-retrospectives/highspring-work-showcase.md))
**Date added:** 2026-06-19
**Pain level:** Medium (one rejected build, one rebuild; caught fast by owner feedback, but it was avoidable)

**What happened:** Tasked with matching a hand-crafted, dense sample artifact, I built the case study from a generic, simple component kit (cards, bars, pills stacked in a single column). The build passed every gate (R0, green build) and I presented it as done. The owner's reaction: "a significant step too far in simplification, a better word document, not a proper web page, the summarized version not the detailed case study." The components were fine; the *page* was not. I had dropped the page-level structure that made the sample feel like a site (cover, sticky contents rail, dense multi-column data-viz) and flattened the signature visuals into their simplest form.
**Why it seemed like a good idea:** "Reusable components for consistency" got over-read as "simplest shared components." Building a clean kit felt like good engineering (DRY, token-driven, accessible) and the build was green, so it *looked* done. I had also been working from agent text-digests of the sample, which faithfully captured the component CSS but stripped the felt density and layout — so my mental model of the target was already a flattened one.
**What to do instead:** For craft-bar work, replicate the **page-level structure** (cover, navigation rail, multi-column density, visual-to-text ratio) first — not just the components. A "reusable kit" is for consistency, never a license to simplify below the reference. Verify visual work by **rendering and looking** ([[Render-and-Screenshot Verification for Visual Work]]), not by green-build. When studying a reference artifact, study the rendered page, not only a text digest of its parts.
**How to detect it early:** The output is a single vertical column of simple blocks. It would read fine as a PDF/Word doc. You verified it with a passing build but never looked at it rendered. Your understanding of the target came from a text summary, not the artifact itself.

## Triplicate Brand CSS Across Sibling HTML Files
**Learned from:** Productization-pitches engagement (see [context/engagements/productization-pitches.md](../context/engagements/productization-pitches.md))
**Date added:** 2026-05-19
**Pain level:** Medium (no fire yet, but every brand tweak is now an N-place edit; CSS variable naming already drifted across files)

**What happened:** Three internal pitch HTMLs — `pitch.html`, `levain.html`, `system.html` — were built in successive sessions, each as a self-contained shareable artifact. Each inlined the full brand stylesheet: `:root` variables, the `.ai-mark` wordmark utility, the `.reveal` IntersectionObserver styling, navigation + hero + section primitives. By the third file, variable naming had already drifted (`--dark-blue` in levain.html vs `--navy` in pitch.html/system.html, same hex). The fourth pitch will inherit whichever copy was nearest at hand. Brand updates now require N-place edits with no compiler help.
**Why it seemed like a good idea:** At file 1, inline CSS was correct — the file was the artifact, no build step, no shared infra. At file 2, the brand was already inlined once and "matching what's there" felt cheaper than introducing a shared asset for two files. At file 3, the cost of extracting had grown (three places to reconcile) but the urgency hadn't — no edit had yet cost real time.
**What to do instead:** Treat the third inlined copy of a styling layer as the extract signal — not the second, not the fourth. At file 3, pull shared brand to `assets/brand.css` (or a project-side `branded-html` skill that emits it) before adding any further pitches. The third instance is when "rule of three" classical wisdom applies: two duplicates can be a coincidence, three is a pattern that will worsen.
**How to detect it early:** Watch for these signals in a project with multiple branded HTML files: (a) opening a third file and seeing the same `:root` block; (b) catching yourself porting CSS variable definitions and renaming them between files; (c) flagging the duplication in a retrospective for the second time without acting on it. Any one of those is the trigger to extract. (The third pitch HTML was the third retrospective flag in this engagement before the entry got written.)

---

## Privacy via Single .gitignore Line on Checked-In Directory
**Learned from:** Engagement-context-layer-build, v1 brief design-review pass (caught before deployment; see [context/engagements/engagement-context-layer-build.md](../context/engagements/engagement-context-layer-build.md))
**Date added:** 2026-05-07
**Pain level:** High (potential — design-stage catch; would have been Critical in production)

**What happened:** v1 of the engagement-context-layer brief proposed a checked-in `context/` directory with a sensitive registry of real client names at `context/registry.md`, protected by a single line in `.gitignore`. One rename, one wildcard change to the ignore file, or one `git add -f` and the file leaks. The boundary was a single config line, not a structural one. The same risk applies generally to "gitignored sensitive file inside an otherwise-tracked directory" arrangements.
**Why it seemed like a good idea:** Symmetric — most of the directory is tracked, the sensitive bit is ignored. Looks tidy. `.gitignore` "works" for the immediate case, and the directory wants to live alongside its checked-in siblings (README, index) for discoverability.
**What to do instead:** Make the privacy boundary structural. Gitignore the *entire subdirectory* and put sensitive files inside it (`tracked-dir/private/` wholly ignored, sensitive files live there), or move sensitive files outside any tracked tree entirely. Trust directory boundaries, not single-line config rules. The pattern [Local Data Drop Zone for Confidential Client Files](patterns.md) captures the safer shape — checked-in README-at-parent + gitignored subdirectory.
**How to detect it early:** For any sensitive file proposed inside a tracked directory, ask: "what is the smallest accidental edit that exposes this?" If the answer is a one-line ignore-rule change, a single rename, or a forced-add, the boundary is too soft. Promote the whole subdirectory to gitignored, or move the file out of the tracked tree.

---

## Hook Named After Logical Phase Instead of Tool Event
**Learned from:** Engagement-context-layer-build, v1 brief design-review pass (caught before deployment; see [context/engagements/engagement-context-layer-build.md](../context/engagements/engagement-context-layer-build.md))
**Date added:** 2026-05-07
**Pain level:** Medium (design-stage catch; would have produced implementation churn)

**What happened:** v1 proposed a "pre-planner hook" to gate scoping work on charter existence. But Claude Code's hook surface is settings.json events on tool use (`PreToolUse`, `Stop`, `UserPromptSubmit`, `SessionStart`) — there is no event for "an agent persona is about to be adopted." The phase-shaped name implied a mechanism that doesn't exist; an attempted implementation would either invent a non-supported event or re-engineer the gate onto an unrelated tool event with surprising semantics.
**Why it seemed like a good idea:** Phase-shaped names match how humans think about pipeline gates. *"Pre-planner"* sounds parallel to *"pre-commit."* The framework already has `pre-commit-main` and `stop-retrospective` hooks; a new hook at a new place feels like a small extension.
**What to do instead:** Two options, layered. (1) **Profile-level self-gate** — bake the gate into the loaded agent profile (*"STOP. Read X. If absent, run Y."*). Same enforcement model as the rest of the agent system; relies on Claude obeying its loaded profile. (2) **Artifact-level commit gate** — gate the *outputs* the phase produces (scoping artifacts created during Edit/Write), not the abstract phase. Map the gate onto a real tool event. Layer them: profile gate as primary, artifact gate as safety net.
**How to detect it early:** When proposing a hook, name the actual tool event it fires on (`PreToolUse on Edit/Write`, `PreToolUse on Bash(git commit:*)`). If you can't name the event, the mechanism is hand-waved and needs an architecture answer — profile-level gate, artifact-level gate, or convention-with-retrospective-enforcement, but not a fictional hook event.

---

## Tautological Tests (The 1=1 Problem)
**Learned from:** AI-assisted development (general)  
**Date added:** 2026-04-01  
**Pain level:** Critical

**What happened:** AI-generated tests read the implementation, then wrote assertions that mirrored the code's logic. Tests passed by definition. Bugs shipped because the test suite provided false confidence — 100% pass rate, 0% bug detection.
**Why it seemed like a good idea:** The tests existed, they ran, they passed. Coverage numbers looked good. It felt productive.
**What to do instead:** Write tests from the Planner's acceptance criteria, not from the implementation. Use independently derived expected values (hand-calculated, hardcoded, from a reference). Mutation-test mentally: introduce a bug and check whether the test would catch it.
**How to detect it early:** If a test's expected value is computed the same way as the code under test, it's a tautology. If every test passes on the first run and nobody is surprised, be suspicious.

---

## Hardcoded Hex Soup
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Pain level:** High

**What happened:** Brand colors, font sizes, and spacing values were scattered as raw literals across dozens of components. When the brand palette was updated, a find-and-replace missed several instances. Some components showed the old brand colors for weeks before anyone noticed.  
**Why it seemed like a good idea:** It's faster to type `#1A73E8` than set up a token system. For the first component, it is. For the fiftieth, it's a liability.  
**What to do instead:** Define all brand values as design tokens in a single file. Reference tokens in components. See `.claude/skills/brand-guide/SKILL.md` for the pattern.  
**How to detect it early:** Grep for hex color literals (`#[0-9a-fA-F]{3,8}`) in component files. If you find more than a handful, tokens aren't being used consistently.

---

## Brand Drift by Accumulation
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Pain level:** Medium

**What happened:** The project launched on-brand. Over time, different developers made small "close enough" choices — a slightly different gray, a 14px font where the scale says 16px, a border radius of 6px instead of 8px. Individually, each was invisible. Collectively, the UI lost its coherence. Stakeholders couldn't point to any single problem but said "it doesn't feel like us anymore."  
**Why it seemed like a good idea:** Each deviation was tiny and pragmatic. Matching the exact token felt like overkill for a one-off component. Nobody wanted to be the person who blocked a PR over 2 pixels.  
**What to do instead:** Use design tokens as hard constraints, not suggestions. If a value isn't in the token system, add it or use the closest existing token. The Brand Expert agent should review brand-sensitive PRs to catch drift before it accumulates.  
**How to detect it early:** Periodically run the Brand Expert agent in review mode against the codebase. If more than 10% of color/spacing/type values don't map to tokens, drift has begun.

---

## Silently Resolving Brand Conflicts
**Learned from:** Accelerator framework development  
**Date added:** 2026-04-06  
**Pain level:** Medium

**What happened:** The brand book said one primary blue, the live marketing site used another. The developer picked the one from the marketing site. The brand team noticed three months later and requested a change. Multiple components had to be updated, and the "wrong" blue had already shipped to customers.  
**Why it seemed like a good idea:** It felt decisive. The developer didn't want to block progress over a color discrepancy. And the marketing site was "more recent," so it seemed like the right call.  
**What to do instead:** Flag the conflict, present both values, and get an explicit decision from the brand owner. Document the resolution in the brand guide's conflict log.  
**How to detect it early:** During brand assimilation, if any attribute appears with different values in different sources, it's a conflict. The Brand Expert agent's reconciliation step exists specifically to catch this.

---

## Env Vars Set Inline Do Not Reach PreToolUse Hooks
**Learned from:** Building `hooks/pre-commit-main.sh` (ADR-003)
**Date added:** 2026-04-17
**Pain level:** Medium

**What happened:** The first v1 of the pre-commit-main hook used `SKIP_PRODUCTION_READINESS=1` as the sole escape hatch. It was tested by invoking the script directly with the env var set, which worked. But when Claude tried to bypass a real commit with `SKIP_PRODUCTION_READINESS=1 bash -c "...git commit..."`, the hook fired anyway. Claude Code spawns hook subprocesses from its **own** environment — env vars set inline by Claude apply to the tool's child shell, not the parallel hook subprocess.
**Why it seemed like a good idea:** Env-var bypasses are the standard pattern for CI gates and shell hooks. The retrospective hook used the same pattern successfully. It looked symmetric.
**What to do instead:** Use a filesystem-side-effect as the escape mechanism — marker file, config file, or similar state the hook can read from disk. Reserve env-var bypasses for operator-level controls set *before* Claude Code launches.
**How to detect it early:** Before relying on an env-var bypass, ask: "who is expected to set this, when, and where?" If the answer is "Claude, inline, per-tool-call," that mechanism will not work for PreToolUse hooks. Dogfood with a real turn, not just a direct script invocation, before declaring the escape tested.

---

## Creating Hook-Escape State in the Same Chained Command
**Learned from:** Building `hooks/pre-commit-main.sh` (ADR-003)
**Date added:** 2026-04-17
**Pain level:** Medium

**What happened:** After switching to a marker-file escape, Claude tried to chain `touch .claude/.prod-check-done && git commit ...` in a single Bash call. The hook fired on the composite command and checked for the marker before the chain had executed — the touch hadn't run yet, so the marker didn't exist, and the commit was blocked despite the "correct" protocol being followed.
**Why it seemed like a good idea:** Chaining is the idiomatic shell pattern for "do this, then that, fail-fast." It feels like a natural way to combine "mark ready" with "commit."
**What to do instead:** The escape state must already exist when the hook fires. Create the marker in a **separate, prior** Bash call — the first call sets up state, the second call performs the gated action. PreToolUse runs before any part of the Bash chain executes.
**How to detect it early:** When designing any filesystem-based escape for a PreToolUse hook, walk through the timeline explicitly: "Claude runs command → hook fires → hook checks filesystem → hook decides → command runs." The escape state must be in place at the "hook checks filesystem" step, which means it was set by an **earlier** tool call.

---

## Single-Pass Agent With Unbounded Output
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-13  
**Pain level:** Critical

**What happened:** Agents producing large structured JSON (many items, each with nested descriptions, plus a timeline, budget, and risk section) tried to do it in a single LLM call. Outputs were truncated mid-JSON, the parser couldn't extract valid JSON, and the entire pipeline failed silently. The error was fire-and-forget — shown once in a UI toast, then lost.
**Why it seemed like a good idea:** One call per agent is simpler. It worked fine with small test inputs. The default maxTokens setting seemed generous.
**What to do instead:** Split agents with large outputs into focused sequential passes (see Multi-Pass Agent Pipelines pattern). Each pass has a bounded output schema. Test with real-world data, not just synthetic fixtures — real inputs often produce 5–10x more output than a minimal test case.
**How to detect it early:** If an agent's output schema has more than 2–3 top-level arrays, or the expected output for a complex input would exceed ~3000 tokens, it's a candidate for multi-pass. Also: if maxTokens is being bumped as a fix for truncation, that's a band-aid — the real fix is splitting the output.

---

## Fire-and-Forget Errors
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-13  
**Pain level:** High

**What happened:** An agent pipeline failed due to token truncation. The error was returned to the UI as a string, shown briefly, and lost when the user navigated away. There was no server-side log, no persistent record, no way to diagnose what happened after the fact. We had to re-trigger the failure to debug it.
**Why it seemed like a good idea:** Returning errors as strings to the UI is the simplest error handling pattern. Persistent logging felt like overhead for a low-traffic internal tool.
**What to do instead:** Log every agent invocation (success and failure) to a persistent runs table with the error message, model, provider, duration, and token usage. The UI can still surface the error, but the DB is the source of truth for debugging. Wrap logging in a try/catch so logging itself never breaks the main pipeline.
**How to detect it early:** If an agent call returns an error as a string and there's no persistent record, you're in this antipattern. Every external call (LLM, API, etc.) should leave an audit trail.

---

## ORM-Emitted ALTER TABLE Can Silently Drop FK Action Clauses
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-17  
**Pain level:** High

**What happened:** An ORM schema declared FK action clauses (e.g., `onDelete: "set null"`) on columns *added by later migrations*, not on columns present at table creation. Expected behavior: the action fires when the referenced row changes. Actual behavior: the DB enforces `NO ACTION` — because the underlying engine accepts those clauses on `CREATE TABLE` but not on `ALTER TABLE ADD COLUMN`. The ORM emits the DDL the engine accepts and silently drops the unsupported part; no warning surfaces at migration time.
**Why it seemed like a good idea:** ORM schema declarations look like the canonical source of truth — the field-level option appears identical regardless of whether the column was in the original `CREATE TABLE` or added later. ORM docs typically don't flag the engine-side limitation per migration shape.
**What to do instead:**
- Treat FK action clauses on columns added via migration as aspirational, not enforced.
- Declare every FK at table-creation time (so the ORM emits `CREATE TABLE` with the clause), or use a recreate-table migration (`CREATE TABLE new AS SELECT … FROM old; DROP old; RENAME`) when you need the action on an existing table.
- For references where preserving history is fine, prefer soft-delete (deactivation) over hard delete — sidesteps the FK action entirely and keeps audit trails intact.

**How to detect it early:** After any migration that adds FK columns, query the engine for the *enforced* FK action — don't trust the ORM schema. SQLite: `PRAGMA foreign_key_list('table_name')`. Postgres: `information_schema.referential_constraints`. If the enforced action differs from the ORM declaration, you've hit this.

**Stack instance:** First seen with Drizzle + SQLite — Drizzle emits `ALTER TABLE … ADD COLUMN … REFERENCES …` for new columns, and SQLite drops the `ON DELETE` clause. The same shape can occur whenever an ORM emits `ALTER TABLE ADD COLUMN` for an FK action the engine only honors on `CREATE TABLE`.

---

## Mixing Dev-Sync and Formal-Migration ORM Tooling Desyncs the Tracker
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-17  
**Pain level:** Medium

**What happened:** A dev DB was being kept in sync via the ORM's "dev push" tool (apply the schema diff directly, no migration files). When a migration file was later generated and the formal "migrate" tool was run, it tried to apply the next pending migration against tables that already had the columns. The DB silently failed, the migration tracker rolled back, and subsequent migrations also wouldn't apply. The CLI typically shows "applying migrations…" indefinitely with no useful error.
**Why it seemed like a good idea:** "Push" workflows are commonly documented as the dev-time happy path. The assumption is that switching to formal migrations later will "just work" because the *schema* is in sync — but the *migration tracker* isn't.
**What to do instead:** Pick one tooling per repo: always-push (no migration files; regenerate from scratch on deploy) or always-migrate (migration files are the source of truth, applied everywhere including dev). If you've been pushing and need to switch, backfill the migration-tracker table with the hash + timestamp of every existing migration file *before* running migrate — so the tool only applies truly-new migrations.
**How to detect it early:** Compare the row count in the migration-tracker table against the count of migration files on disk. If they don't match and the DB schema reflects the higher count, you've drifted.

**Stack instance:** First seen with `drizzle-kit push` vs. `drizzle-kit migrate`; backfill via SHA-256 of each `.sql` file plus the `when` timestamp from `drizzle/meta/_journal.json` into `__drizzle_migrations`. The same shape applies to any ORM with paired dev-sync and formal-migrate modes (Prisma `db push` vs. `migrate deploy`, etc.).

---

## "Constant-Time" Comparison That Skips on No-User
**Learned from:** Consulting Platform (interim)  
**Date added:** 2026-04-17  
**Pain level:** Medium

**What happened:** First draft of a login function did `if (!user) throw INVALID_CREDENTIALS` *before* the bcrypt compare. A request for a non-existent email returns in ~1ms; a request for a real email with a wrong password takes ~250ms (bcrypt cost 12). An attacker can enumerate valid emails by timing alone.
**Why it seemed like a good idea:** Skipping the hash for an unknown user is "obviously" faster and saves CPU. The bug only matters if you have an attacker; in dev nobody notices.
**What to do instead:** Always run the bcrypt compare, even when the user doesn't exist. Use a real (lazily-computed) bcrypt hash of a random secret as the dummy comparison target. The hash-compare time is the same whether the email exists or not, and the final auth decision combines `user exists`, `password matches`, and `is active` into a single boolean.
**How to detect it early:** Write a timing test that asserts both branches (valid email + wrong password vs. unknown email) take a similar amount of time. If the delta is more than a small constant factor, you've leaked existence.

---

## Subagent Finding Propagated Without Checking What the Subagent Didn't Look At
**Learned from:** hs-commerce-one Stage 2.7 design conversation (2026-04-26)
**Date added:** 2026-05-05
**Pain level:** Medium

**What happened:** During a design conversation, an Explore subagent was dispatched with a focused query about a specific loader. The subagent inspected the existing loader and returned a precise, well-cited answer: "X granularity is lost at load." The parent agent propagated that answer to the user as a *domain* conclusion: "X granularity cannot be reconstructed — that information was lost upstream." The user, who is domain-fluent, immediately surfaced the gap by asking *"which files are you looking in?"* The actual source files for X granularity sat on disk in a planned-but-unbuilt loader path. X granularity was preserved in the source data, just absent from the schema. The propagated finding had upgraded the subagent's bounded scope ("the existing loader") to a domain claim ("the data") without verification.

The downstream cost: the user's design conversation had to be partially retraced. The corrected answer changed the framing materially.

**Why it seemed like a good idea:** The subagent's response was precise, well-cited, and answered the focused query exactly. Subagent-as-research-assistant is genuinely useful, and the cost of doubting (another subagent invocation, more reading) felt high relative to accepting (free). The framing shift from "what the subagent looked at" to "the domain question that motivated the lookup" happened silently in the parent's write-up.

**What to do instead:**

1. **Before propagating a subagent finding, ask: what did the subagent *not* look at, and is the omission load-bearing?** If the question was about a domain, a subagent that inspected one file/loader/module has answered a sub-question, not the domain question.
2. **Cross-check against research notes / plans / project memory before propagating.** A 30-second grep is cheaper than the rework of unwinding a propagated-as-complete finding.
3. **Frame propagated findings explicitly bounded.** Say "Per the existing X, Y" — not "Y." The bounding clause forces the next question (which usually moves outside that boundary) to re-trigger checking. Unbounded paraphrase is the failure mode.
4. **Treat user "which X?" questions as soft challenges to framing, not just clarifying questions.** A user who knows there are multiple X's asking "which one?" is signaling that your framing has collapsed something they're tracking separately. Re-open the framing before answering the literal question.

**How to detect it early:**

1. **The subagent's response is narrower than the question that motivated it.** Read the subagent's response next to your own framing of the question. If the subagent answered "what does X do?" and you're about to write "the data does Y," there's a scope inflation happening. Stop.
2. **The user's domain knowledge exceeds yours.** Domain-fluent users catch this fast. But not every user is fluent enough to push back, and propagated-as-complete partial findings become committed analysis — codified into plans, stored as memory, used as basis for later decisions. The cost of one omitted check compounds across the engagement.
3. **You spawned the subagent because the answer was non-obvious.** If the question was non-obvious enough to need a subagent, the answer is non-obvious enough to need cross-checking. Single-source-of-truth on a non-obvious question is fragile.
4. **Heuristic: write the bounding clause first.** "Based on the existing loader [bounded], it appears [conclusion]." If the bounding clause makes the conclusion feel weaker, that's the signal — the conclusion was overreaching.

---

## Empty/"today" Defaults on Bitemporal Date Inputs Trap First-Time Operators
**Learned from:** hs-commerce-one Stage 2.7 (2026-04-27, chart-load form)
**Date added:** 2026-05-05
**Pain level:** Medium

**What happened:** A chart-load form's `valid_from` field initialized to an empty string; the HTML date input rendered as today's date (or empty until clicked). Operator entered a perfectly reasonable-looking value (a recent date). Subsequent loads of historical TB data refused with "No active source_chart_version for entity=... as of [historical date]" — technically correct per the bitemporal invariant, but operator-undiagnosable.

**Why it seemed like a good idea:** "Let the operator choose `valid_from`." Bitemporal models value explicit time choices. The form deferred to the operator. But on a *first* chart load, there's no operator-meaningful prior time — there's no historical chart to displace, no go-forward period to delineate. The operator picked something that "looked recent" and got bitten by an invariant they had no reason to know about.

**What to do instead:**

1. **For a first-time bitemporal write, default to a value that covers any plausible historical period.** For chart loads against TB data spanning years, a 2020-01-01 default (or earlier) ensures any reasonable TB period resolves. The operator can override when they're cutting a *specific* version — but the override case is rarer than the first-time case.
2. **Add help text under the input that explains the semantics.** "The earliest period this chart applies to. Default is well-backdated so any historical load resolves. Override only if you're cutting a chart version for a specific go-forward period." Six lines of text would have prevented this.
3. **Validate at submit: warn if the chosen `valid_from` is later than any already-loaded record's reporting period** for the same entity. Surface as a soft warning ("This chart's `valid_from` is later than 3 already-loaded periods. Continue anyway?") rather than a hard reject.

**How to detect it early:**

1. **Any bitemporal date input on a first-time create form.** If the field controls when something becomes active and there's no prior version to compare against, the default is load-bearing. "Empty" or "today" are the two worst defaults; any backdated value beats both.
2. **Test scenario coverage check: does an integration test exercise loading historical data after a fresh form-default chart cut?** If not, the trap survives because automated tests use plausible-looking but operator-realistic values that happen to work.
3. **Operator-error class signal: an error message that's technically correct but only diagnoseable by domain experts.** If the only path to fixing it is reading the source code or filing a bug report, the input default failed.

---

## Single-Key Dedup Assumes One-Format-Per-File
**Learned from:** hs-commerce-one Stage 0 (2026-04-24, multi-format workbook loaders)
**Date added:** 2026-05-05
**Pain level:** Medium

**What happened:** Day 1's canonical store used `UNIQUE(file_hash)` on `source_load` to enforce idempotence — "loading the same file twice is a noop." That held for Day 1 (one format = one file = one load) and broke on Day 2 the moment a second loader tried to load a *different sheet* of an already-loaded workbook. The CLI's idempotence check found the prior load by hash and silently skipped — producing a confusing "Already loaded; skipping" message for what should have been a brand-new format interpretation.

**Why it seemed like a good idea:** "File hash is the dedupe key" is the simplest plausible idempotence rule. It works for any source where one file = one canonical interpretation. The Day 1 case fit that perfectly; the rule felt like a load-bearing principle.

**What to do instead:** **Match the dedup key to the shape of "what counts as the same load."** When a single source file admits multiple format interpretations (different sheets, different parsing modes, different period selections), the dedup key needs to incorporate the format identifier — `UNIQUE(file_hash, source_format)`, not `UNIQUE(file_hash)`. The load_id derivation should likewise distinguish format-disambiguated loads. Update both the schema constraint and the lookup function (`find_load_by_hash` → `find_load_by_hash(file_hash, source_format)`) so the CLI passes both into the idempotence check.

**How to detect it early:** When designing dedup logic for a multi-format pipeline, ask: "Could two distinct source_load records ever legitimately reference the same source bytes?" If yes, single-key dedup is wrong. Heuristic: if the loader registry has ≥2 formats, reach for a composite dedup key from day one. The Day-1 single-format rule is a special case, not a starting point.

---

## Trusting Auto-Remediation Tooling Without Reading the Suggested Fix
**Learned from:** hs-commerce-one Stage 0 supply-chain review (2026-04-24)
**Date added:** 2026-05-05
**Pain level:** High

**What happened:** A package-manager security audit reported a transitive CVE and offered an automated fix command. The suggested fix would have *downgraded* a top-level dependency by multiple majors to satisfy the constraint chain that resolved the CVE — silently demolishing the application's framework while reporting "vulnerability resolved." A separate gotcha emerged when applying the correct fix (constraint overrides): the override version conflicted with the direct dep's existing version constraint, requiring both to be bumped in sync.

**Why it seemed like a good idea:** Audit-fix subcommands read as the canonical, vendor-blessed remediation. "Force" flags suggest "I know this might have side effects but it's the right call." In practice, auto-fix advisors optimize for "make this CVE go away" without weighing version-direction sanity — they will happily propose multi-major downgrades if the constraint solver finds one.

**What to do instead:** **Never accept an auto-remediation suggestion blindly.** Always read what the tool proposes before applying — most modern auditors print the resolved version and flag breaking changes. For transitive CVEs the direct-dep maintainer hasn't yet patched, prefer **constraint overrides** (npm `overrides`, pnpm `overrides`, yarn `resolutions`, pip-tools constraint files, Cargo `[patch]`) to pin a patched transitive version — and align any conflicting direct dep version constraint at the same time. Document each override with a comment or audit-log entry explaining what it patches and when it can be removed.

**How to detect it early:** Read the "Will install X@Y" line (or equivalent) in audit output before deciding on a fix path. If the proposed version is *older* than your current major on a top-level dep, the fix is regressive — reach for overrides instead. When using overrides, expect a constraint-conflict error if you also have a direct dep on the same package; bump both versions in sync.

**Stack instance:** First seen with `npm audit fix --force` proposing a 7-major Next.js downgrade (to 9.3.3) to resolve a postcss XSS CVE via a different constraint chain. Correct fix: `"postcss": "^8.5.10"` in `package.json` `overrides`, paired with bumping the direct postcss dep from `^8.5.0` to align (else `EOVERRIDE`, since npm forbids overrides that conflict with direct version constraints). The same shape applies to any package-manager auto-fix path — pnpm audit, yarn audit, pip-audit fix, Snyk wizard, Dependabot auto-merge, etc.

**Second instance (2026-07-01, highspring.work data-team):** adding `@astrojs/cloudflare` on an Astro-5 app, `npm audit fix --force` wanted to install `@astrojs/cloudflare@14` + `astro@7` — a hub-wide major upgrade to the whole existing product — to clear XSS advisories that were *pre-existing on the hub*, not introduced by the new dep. Correct move: pin the adapter at the Astro-5-compatible line (`@astrojs/cloudflare@12`), record the advisories + their real (feature-not-used / dev-tooling-only) exposure in a supply-chain review doc, mitigate the one applicable vector in new code (never `set:html` user content), and log the major framework upgrade as its own scoped task. Reinforces the general rule: an advisory's *remediation cost* (a forced major) is often disproportionate to its *actual exposure* — read both before letting the tool act.

---

## Shell Scripts That Assume a Newer Shell Than the Target Provides
**Learned from:** hs-commerce-one (`scripts/dev.sh` used a bash-4-only idiom on a macOS-running operator, 2026-04-25)
**Date added:** 2026-05-05
**Pain level:** Low (caught at first run; UX issue not silent failure)

**What happened:** A dev script used a shell idiom that's only valid in newer shell versions. The script ran fine on the author's CI / Linux box but failed immediately on a different operator's machine because the system shell there was older than the script assumed. Failure mode was a runtime "invalid option" error — the script never reached its intended behavior, and a downstream effect (background servers not started) compounded the symptom.

**Why it seemed like a good idea:** The newer-shell idiom is "the obvious modern way to do this," and most tutorials show it without caveat. Many CI environments run recent shells, so author-side and CI-side both confirm "works fine." The older-shell environment isn't part of the dev loop and surfaces only when an operator on a different OS runs the script.

**What to do instead:** **Identify the *target* shell and version, not the dev-side shell, and write to that floor.** For scripts intended to run on macOS, that means bash 3.2 (Apple won't upgrade the bundled bash for GPL-3 licensing reasons). For scripts targeting containers or BSD/Alpine environments, often POSIX `sh` (no bashisms at all). For scripts intended only for the project's CI, the CI's shell is the floor and modern idioms are fine. If the cross-shell-portable form is meaningfully worse, document the prerequisite (`brew install bash`, `apk add bash`) and fail fast with a version check at script start.

**How to detect it early:** Run the script under the *target* shell explicitly — `/bin/bash` on macOS is the bundled bash 3.2; `/bin/sh` on Alpine is busybox; etc. A `<target-shell> -n script.sh` syntax check on the target catches most issues. Common culprits in bash specifically: `wait -n` (4+), `${var^^}` / `${var,,}` case expansions (4+), `mapfile` / `readarray` (4+), associative arrays `declare -A` (4+), `nameref` `declare -n` (4.3+). For POSIX `sh`, `[[ ]]`, arrays, and `local` are all bashisms.

**Stack instance:** First seen with `wait -n` in `scripts/dev.sh` written for a macOS-running operator. macOS ships bash 3.2; the script failed with `wait: -n: invalid option`, and a background server never started because the parent script exited before launch. Replacement: plain `wait` (waits for all background children) plus a trap on EXIT for failure observability. The same shape applies to busybox `sh` on Alpine missing bashisms, FreeBSD `sh` lacking `local`, and any "works on my Linux box" / "fails on the customer's BSD" split.

---

## Multi-Step Registration Where Only the Memory File Lands
**Learned from:** Controller / CAO advisor half-build, surfaced 2026-05-07 during PR triage
**Date added:** 2026-05-07
**Pain level:** Medium

**What happened:** A new advisor role's cross-project memory file was added to the repo (`advisors/memory/roles/controller.md`) in commit `bb02a5d`, but the corresponding base profile (`advisors/roles/controller.md`) and the registration row in `advisors/index.md` were never created. The advisor was unselectable — the Planner couldn't load a non-existent profile when convening a panel — but the lookup gap was silent: nothing failed, nothing complained. The miss surfaced ~10 days later when the user recalled "I thought new advisor roles were being added" and asked Claude to confirm. Diagnosis was a `find` plus a `grep` showing only the memory file existed; completing the registration took one short PR.

**Why it seemed like a good idea:** Each piece feels like an independent edit. The memory file carries the substantive cross-project learnings — that's the highest-leverage artifact. The base profile is "just template-fill"; the index row is "just one line." It's tempting to ship the substantive piece and "come back for the registration." Plus, partial additions don't break tests or runtime — the repo *appears* healthy.

**What to do instead:**
1. **Treat each item in a multi-step "Adding a New X" checklist as load-bearing.** Registry index pages explicitly document the step count (the advisors index lists 4 steps for a new role; the skills index lists 5 for a new skill). Land all steps in one PR or open a tracking issue for the missing pieces *before* merging the partial — silent partial state is the failure mode.
2. **The base / profile artifact is the *registration*, not the deepest content.** A new role with rich memory but no profile is unselectable; a new role with empty `_role-template.md` sections is at least registerable. Reverse the work order if needed — ship the base + index row first (even with "TBD" or "to be expanded" in some sections), then add memory afterward — so the partial state still exposes the artifact through the canonical mechanism.
3. **Make reciprocal existence part of contribution review.** When reviewing a PR that adds a file under a `memory/` subtree, verify the corresponding non-memory artifact and the index row also exist. Symmetric for the inverse (profile without memory file). Cheap manual check; trivially scriptable.

**How to detect it early:**
- **At PR review time:** for any new file under a `memory/` subdirectory, search for the sibling profile and the index entry. Three-step grep, takes 30 seconds.
- **As a pre-merge or post-merge script:** walk `advisors/memory/roles/*.md` and assert `advisors/roles/$(basename).md` exists and is named in `advisors/index.md`. Symmetric for skills (`.claude/skills/<name>/SKILL.md` ↔ index row) and agents. Failure output is a clean checklist: "Memory file but no profile: roles/X. Profile but not in index: roles/Y." Cheap to write, runs in under a second.
- **At "Adding a New X" instruction time:** the registration checklist in the relevant index file is the source of truth. If it lists 4 steps, completing 3 is "I forgot one," not "I made a judgment call." Treat the checklist as authoritative.

---

## Adopting Framework Features Without Observed Need
**Learned from:** Evaluating affaan-m/everything-claude-code
**Date added:** 2026-04-29
**Pain level:** Low

**What happened:** Saw a polished external accelerator (48 agents, 184 skills, instinct/evolve learning loop) and generated a proposal to adopt several pieces. The agent pipeline ran end-to-end. Reviewer flagged the proposal as "ceremony without signal" at the project's actual cadence — the value compounded with retrospective volume and graduation events the project didn't have (3 patterns, 6 antipatterns, 0 project retrospectives at the time). Synthesis acknowledged the finding but still produced shippable shapes (Shape A lightweight / Shape B full) for the human to choose between. The human pushed back; honest accounting showed no real lift from either shape.

**Why it seemed like a good idea:** Another framework looked impressive. Pipeline rigor felt like the right response to "should we adopt this?" Producing shippable proposals felt more useful than ending with "no." There is a subtle sycophancy gradient in evaluation work — ending with a recommendation feels more collaborative than declining, even when declining is the correct answer.

**What to do instead:**
1. When a proposal's value compounds with volume/cadence the project doesn't have, defer. Don't propose a smaller version.
2. When the pipeline's Reviewer flags "ceremony without signal," the synthesis output is the documented "no" with reasoning — not Shape A vs. Shape B. Honor the review's pushback instead of salvaging a deliverable on top of it.
3. Real signal for adoption: a retrospective surfacing a missing capability, a project hitting a wall, repeated re-derivation of a known solution. External-repo envy is not signal.
4. Document the "no" with enough specificity that future-you doesn't re-run the same evaluation next time the next flashy repo appears. The documented "no" is the value.

**How to detect it early:** If the lift hypothesis leans on "future projects will…" or "once we accumulate enough…" the lift is hypothetical. If Reviewer says "ceremony without signal" and synthesis still produces shippable shapes, the synthesis is salvaging, not honoring the review.

---

## Build-Output QA Scanner Silently Skips Server-Rendered Routes
**Learned from:** highspring.work data-team T1 (R0 slop gate vs. the SSR microsite)
**Date added:** 2026-07-01
**Pain level:** Medium

**What happened:** The R0 publish-time gate (grep the site for em-dashes / banned-slop terms) scanned `dist/` — the built static output. That was correct for the static case-study hub. When the data-team microsite was added as on-demand-rendered routes (`prerender=false`), those pages never land in `dist/`, so the QA gate that "covers the whole site" silently covered none of the new surface. A green gate implied the new pages were checked; they were not.

**Why it seemed like a good idea:** Scanning built output is the obvious, robust way to check the *rendered* result rather than source (catches content that only appears after templating). It is exactly right for a fully-static build. The blind spot only opens when a hybrid build starts emitting some routes on-demand — the scanner keeps passing, so nothing signals the gap.

**What to do instead:**
- When a build goes hybrid (static + SSR/on-demand), inventory which routes the output-scanning gate can and cannot see, and close the SSR gap explicitly with a second mechanism:
  - **Dynamic content** (user/DB-authored) → check at the **write boundary** (validate before it is stored), since it never passes through the build at all.
  - **Authored template copy** in SSR routes → a **source-level scan** over those route files (accept some false-positive risk on small hand-authored files, or strip comments/markup).
- Share one rule set between the build-output scan and the runtime/source checks so they can never disagree (extract the banned list into a module both import).
- Say out loud what each layer does and does not cover, in a comment at the gate, so the next person doesn't re-assume "the gate covers everything."

**How to detect it early:** After adding the first `prerender=false` route (or any SSR/ISR route to a previously-static build), ask "does my content/QA/link/a11y gate read built output? Then it just stopped seeing this route." Grep the gate for `dist`/`build`/`out` and cross-check against the list of on-demand routes. Generalizes beyond R0 to any dist-scanning linter: broken-link checkers, a11y scanners, SEO/meta audits, size budgets.

---

## Content-Lint Gate Scans Code Comments, Fails on Non-User-Facing Text
**Learned from:** highspring.work data-team, R0 slop gate red on `main` during the Cloudflare/self-host deploy prep (2026-07-07)
**Date added:** 2026-07-07
**Pain level:** Low (nuisance + trust erosion; it also made me briefly over-claim a build result)

**What happened:** The R0 gate (`scripts/r0-check.mjs`, "no em-dashes / no slop in the copy") scans whole *source files*. Two recent commits added em-dashes inside **JS code comments** (`// ... — NFR1/NFR4`, `/** ... — drives badge ... */`), which are not client-facing copy at all. The gate failed on `main`, and because `npm run qa` chains `astro build && r0-check && ...`, the R0 failure **short-circuited the rest of the gate** — `build:node`, typecheck, and tests never ran. A reader (me) glancing at the first qa run wrongly concluded the deploy build had passed when only the static `astro build` had. R0's *intent* is client-facing text; scanning code comments is scope creep that produces false failures.
**Why it seemed like a good idea:** Scanning source (not just built `dist/`) was itself a fix for an earlier gap ([[Build-Output QA Scanner Silently Skips Server-Rendered Routes]]) — SSR route copy must be caught at the source level. But "scan the source file" over-reached into comments/identifiers/non-copy strings. A whole-file grep for `—` can't tell prose from a comment.
**What to do instead:**
- Scope a content-lint to the **text that ships to users**: strip comments (and ideally match only string/text literals or template text) before the banned-term scan, or restrict to the copy-bearing regions of each file type. Accept a documented false-positive floor rather than flagging every `—` anywhere in a file.
- Keep the gate's failure **non-short-circuiting for diagnosis**: a red content-lint shouldn't hide whether the *build* is healthy. Run the build/typecheck/test legs even when the lint leg fails (or report each leg's status), so one nuisance failure doesn't mask a real one.
- When you see a chained gate fail early, re-run the *downstream* legs before reporting their status — a short-circuited `&&` chain means "not run", not "passed".
**How to detect it early:** A content/slop/banned-term gate that greps whole files will eventually flag a comment, a variable name, or a URL. Ask "does this scanner distinguish user-facing copy from code?" If it's a bare `grep '—' file`, it doesn't. Also: any `A && B && C` QA script hides B/C when A fails — don't read a truncated run as a green build.

## Async Facade Over a Synchronous Transaction Engine Breaks Atomicity
**Learned from:** highspring.work data-team self-host (D1-shim over better-sqlite3, ADR-008)
**Date added:** 2026-07-02
**Pain level:** High

**What happened:** To make a self-host DB present the same interface as Cloudflare D1, a shim wrapped **better-sqlite3** (a *synchronous* engine) but exposed `async` statement methods. Its `batch()` did `db.transaction((list) => list.map(s => s.run()))` where `s.run()` was `async`. Because an `async` method never throws synchronously — it returns a *rejected promise* — a failing statement mid-batch did **not** throw inside the transaction. better-sqlite3's transaction guard only rejects a directly-returned promise, and an array-of-promises slips past it, so the engine **committed** the successful earlier statements, and the failure only surfaced later at `await Promise.all(...)` — after commit. Result: a non-atomic partial write with no rollback (measured: `updatePerson` DELETEs the tag set then re-inserts; a failing insert left the person with tags **wiped**).

**Why it seemed like a good idea:** Presenting an async interface (to match the real async D1 API) felt right, and the DB writes *do* execute synchronously inside `.map()`, so it looks atomic. One reviewer reasoned it through and wrongly cleared it; only an adversarial lens that *ran a failing batch against the real engine* caught it.

**What to do instead:**
- Inside a synchronous engine's `transaction()`, do the writes **synchronously** — call the sync primitive (`db.prepare(sql).run(...args)`) directly in the mapper, never an `async` wrapper method. A synchronous throw is what lets the engine roll back.
- Treat the async interface as a thin outer shell; the transaction body must stay sync.
- **Write an atomic-rollback test against the real engine:** a multi-statement batch whose last statement violates a constraint, asserting earlier writes rolled back. Reasoning is not enough here — the bug is invisible to inspection and to any test that doesn't force a mid-transaction failure.

**How to detect it early:** Any time you bridge a sync DB (better-sqlite3, node:sqlite `DatabaseSync`) to an async interface, audit every code path that must be atomic. If an `async` function is called inside `db.transaction(...)`, the transaction is almost certainly not doing what you think.

---

## Testing a Parallel Look-Alike Instead of the Shipping Adapter
**Learned from:** highspring.work data-team self-host (ADR-008)
**Date added:** 2026-07-02
**Pain level:** High

**What happened:** The integration tests for the data layer ran against a **hand-written test shim** (a `node:sqlite` `DatabaseSync` wrapper defined inside the test file) instead of the **better-sqlite3 shim that actually ships** (`node-env.ts`). Both implemented the same D1-ish interface, so the suite was green and looked like real coverage — but the shipping shim had *zero* tests. The two diverged exactly where it mattered: the test shim's `batch()` used a correct `BEGIN/for-await/COMMIT/ROLLBACK`, while the production shim's `batch()` had the atomicity bug above. Green tests, false confidence, real bug shipped to review.

**Why it seemed like a good idea:** A test-local shim is quick and avoids importing the production module's dependencies. It "tests the same interface," so it feels equivalent. The subtitle even claimed it "closes the write-path coverage gap" — true for the *query-building* module under test, false for the *adapter* that ships.

**What to do instead:**
- Import and exercise the **code that actually ships**. If it needs a real dependency (a native module, a file), use it against a temp/in-memory instance — don't reimplement it in the test.
- If a stand-in is unavoidable (e.g. mocking a remote service), state plainly that the shipping adapter is *not* covered, rather than implying it is.
- Reciprocal check: for every "adapter"/"shim"/"provider" that has a test, grep that the test actually imports the shipping module, not a sibling look-alike.

**How to detect it early:** Ask "does this test import the module that runs in production?" If the test defines its own class implementing the same interface, that class — not the product — is what's covered.

---

## Lossy Round-Trip in an Edit Form's Pre-Fill Silently Mutates Stored Data
**Learned from:** highspring.work data-team T2 (annual-target + deal-size fields, 2026-07-02)
**Date added:** 2026-07-02
**Pain level:** High

**What happened:** A value stored precisely (money as integer cents) was pre-filled into its edit form by a *lossy* conversion — `Math.round(cents / 100)` for the target, `cents / 100` (float) for the deal size. On a no-op re-save (the user opens the form, changes nothing, submits), the pre-filled-then-reparsed value differed from what was stored, so the stored value **drifted on every incidental save**. For the annual target — the denominator of the headline standup metric — a value that changes each time someone re-saves the page silently corrupts the one number the tool is built around.

**Why it seemed like a good idea:** Dividing cents by 100 to show dollars looks obviously correct, and the display *looked* right. The bug only appears on the round-trip (store → pre-fill → re-parse → store), which no one tests by default because "I didn't change anything."

**What to do instead:**
- The value shown in an editable field must be the **lossless inverse** of the parser that will re-store it. If you store with `parse(x)`, pre-fill with a `format()` such that `parse(format(stored)) === stored` for all stored values. (For integer cents: integer division + modulo, not float division; avoids rounding and exponential notation.)
- Write the round-trip as a property test: `parse(format(v)) === v` across a range including values with fractional parts and large magnitudes.
- Generalizes beyond money: dates, durations, precise decimals, normalized strings — any value that is *stored in one representation and edited in another*.

**How to detect it early:** For every edit form, ask "if I open this and save without changing anything, is the stored value guaranteed identical?" If the pre-fill and the parser aren't provable inverses, the answer is no.

---

## An Invariant Enforced Only in the UI Is Not Enforced
**Learned from:** highspring.work data-team T2 ("inactive person not offered for new assignment", 2026-07-02)
**Date added:** 2026-07-02
**Pain level:** Medium

**What happened:** An acceptance rule — "an inactive person is not offered for new assignment" — was implemented by building the owner/contributor dropdowns from active people only. But the *write endpoints* validated the submitted ids only for existence (any status), so a stale/replayed form or a crafted POST could still assign an inactive person. The rule read as satisfied (the dropdowns hid them) while the boundary that actually owns the invariant (the endpoint) didn't enforce it.

**Why it seemed like a good idea:** Hiding the option in the UI *looks* like enforcement — in normal clicking, you can't pick an inactive person. It satisfies a manual test. The gap only shows under form replay, a second tab, an edited hidden field, or any non-happy-path request — exactly what a shared-gate, no-per-user-identity tool invites.

**What to do instead:**
- Enforce every business invariant at the **write boundary** (the endpoint/mutation), not only by shaping the UI. The UI hides; the server decides.
- Mind the nuance the rule implies: here, a *newly* assigned inactive person must be rejected, but an *already-assigned* one must persist on edit (don't force reassignment) — so the check is "newly-added ids", diffed against the current record, not "all ids".
- When an acceptance criterion says the tool "does/doesn't allow X", write the test against the endpoint, not the rendered form.

**How to detect it early:** For each "the tool only allows/offers …" criterion, ask "what happens if I POST the disallowed value directly?" If the answer relies on the form not offering it, the invariant is unenforced.

---

## Edit-Form Dropdown Built From the Current-Valid Set Drops a Record's Existing Out-of-Set Value
**Learned from:** highspring.work data-team T3 (won-work), caught reviewing T3, latent in T2
**Date added:** 2026-07-04
**Pain level:** High

**What happened:** Edit forms populated their person dropdowns (owner, contributors, staff, manage-credit) from the *currently-eligible* set — `directory.active`. When a record already referenced someone who had since dropped out of that set (a person set **inactive**), the `<select>` had no matching `<option>`, so the control silently fell back to its first option ("Unassigned"/blank). A save — even a no-op edit of an unrelated field — then submitted the blank value and **wiped the existing assignee**. The endpoint had been carefully written to *allow* an existing inactive assignee to persist (only *newly*-assigned inactive people were rejected), but the form made that allowance unreachable: the value was gone before it reached the endpoint. Silent data loss on the finance-adjacent record the tool exists to keep.

**Why it seemed like a good idea:** "Only offer valid choices" is the right instinct for *new* selection — you don't want to let someone assign an inactive person. Building the options from `active` satisfies that and looks complete. The gap is invisible until a currently-referenced person leaves the eligible set, which doesn't happen in a fresh demo.

**What to do instead:**
- An edit form's option list must be the union of *"currently selectable"* **and** *"whatever this record already points at"* (rendered with its stored display name), deduped. The current value must always be a present, selected option so it round-trips.
- Keep the "don't newly-assign an ineligible one" rule at the **write boundary** (diff submitted-vs-existing; reject only the newly-added ineligible ids). Form-inclusion + boundary-enforcement together are correct; either alone is a bug.
- Distinct from "An Invariant Enforced Only in the UI Is Not Enforced": that is about the endpoint failing to enforce; this is about the *form* silently discarding valid stored data.

## A Modifier Class Defined After a State Class (Equal Specificity) Silently Clobbers the State
**Learned from:** highspring.work data-team, person-skills feature (skill filter chips)
**Date added:** 2026-07-06
**Pain level:** Medium

**What happened:** A skill filter chip carried two classes at once when selected: `chip--skill` (a look/variant modifier) and `chip--active` (the selected state). Both are single-class selectors, so specificity is equal and **source order decides the winner**. `.chip--skill` was defined *after* `.chip--active` in the stylesheet, so on a selected chip the variant's white-background/navy-outline styling overrode the active state's navy fill: the chip looked identical whether selected or not. The selected-state affordance silently vanished for exactly the elements that combine the two classes.

**Why it seemed like a good idea:** Each class is correct in isolation, and you naturally add the new variant (`chip--skill`) at the point in the file where you're working, which is usually *after* the existing state classes. In a fresh look the variant renders fine; the bug only appears on the subset of elements that hold both classes at once (here, the currently-selected skill filter), which is easy to miss when eyeballing the unselected default.

**What to do instead:**
- When a **variant/look modifier** can co-occur with a **state class** (active/selected/disabled/current), guard the variant so the state always wins: `.chip--skill:not(.chip--active) { ... }`. This is order-independent, unlike relying on declaration order or bumping specificity.
- Reserve higher specificity / `:not()` for the *state* to win by default; states are what the user must be able to see.
- Smell test: any element whose class list is computed as `base variant ${isActive ? 'active' : ''}` is a candidate — check what the combination renders, not just each class alone. Design tokens don't protect you here; both rules use valid tokens.

**How to detect it early:** For every edit `<select>`/multi-select bound to a filtered set, ask "if the record already references something no longer in this set, what value does a plain save submit?" If the answer is "the first/blank option," it's silent data loss. Test it: reference X, remove X from the eligible set, save unchanged, assert X survives. **Cross-increment note:** this was latent in T2 and only surfaced when T3's Reviewer fan-out examined the shared pattern — a review of increment N+1 is a chance to re-audit the pattern N shipped.

## A `=== null` Guard Misses `undefined` From an Omitted Optional Property, Then Hits a NOT NULL Column
**Learned from:** highspring.work data-team, R-DT7 title-history write path
**Date added:** 2026-07-06
**Pain level:** Medium

**What happened:** A helper decided whether to write a title row: `if (title === null) return [] /* skip */; else INSERT ... .bind(id, personId, title, ...)`. Callers build the person object without a `title` key, so at runtime `clean.title` was **`undefined`**, not `null`. Strict `=== null` was false, so it fell through to the INSERT branch and bound `undefined` into a `NOT NULL` column, throwing `SQLITE_CONSTRAINT_NOTNULL` on every code path that created a person without a title (five tests at once).

**Why it seemed like a good idea:** The TypeScript type was `Title | null`, so `=== null` reads as "the only empty case." But an *omitted optional property* is `undefined`, and TS does not force callers to pass `null` explicitly — `{ name, status }` (no `title`) type-checks fine against a `title?: ... | null` or is passed untyped from a `.mjs` test. The type annotation hides that a third empty value (`undefined`) reaches the boundary.

**What to do instead:**
- At a **write boundary**, treat null and undefined together: use loose `== null` (catches both) for the "is there a value?" gate, rather than strict `=== null`.
- Never bind `undefined` to a parameterized statement — most drivers (better-sqlite3, node:sqlite) throw or coerce unpredictably. Normalize to `null` (or skip) before `.bind()`.
- If a value must be present, assert/validate it before the DB call; don't rely on the column's NOT NULL as the first line of defense (it surfaces as an opaque constraint error far from the cause).

**How to detect it early:** When a constraint error clusters on exactly the callers that *omit* an optional field (vs. those that pass it), suspect `undefined` slipping past a strict-equality guard. Grep write helpers for `=== null` / `!== null` on values sourced from optional properties; prefer `== null`. A unit test that calls the helper the way real callers do (property omitted, not explicitly `null`) catches it; a test that passes `title: null` explicitly does not.

## Backfilling an Effective-Dated Dimension From `created_at` Assumes Creation == The Event
**Learned from:** highspring.work data-team — R-DT7 title-history backfill vs. retroactively-entered actuals (Jul 2026)
**Date added:** 2026-07-06
**Pain level:** High

**What happened:** An effective-dated `person_title` history seeded one open window per person starting at `substr(created_at, 1, 10)` — "current level, effective from when the record was created." But people were entered into the tool *now*, while their staffed actuals were logged for *past* weeks (May-June). Cost is looked up as level-as-of-that-week, so every historical week fell *before* the person's window start -> `titleAt` returned null -> cost $0 for every logged hour. The margin engine was correct; the seed data made it silently produce $0 cost and (for FFP, compounded by a null revenue field) n/a margins. No error fired — just wrong numbers, reported as "margin isn't updating."

**Why it seemed like a good idea:** `created_at` is a real, always-present timestamp and reads as a sensible "start of tenure" default. It even works in a mature system where records are created around when the described state begins. The failure only appears when history is entered **retroactively** — exactly the case for a tool whose whole point is hand-keeping past actuals.

**What to do instead:**
- Seed an effective-dated window's `start_date` from a **domain date** (hire date, contract start), not the row's `created_at`. If none is available, use a **far-past sentinel** or **extrapolate backward** (treat the earliest known window as covering all prior time) so historical rows are always covered — never the creation timestamp.
- When a lookup returns null for a period before the first window, decide deliberately: extrapolate to the earliest known value (flat-history approximation) vs. flag partial. Silently costing $0 is the worst option — it looks like a computed answer.
- Give the UI a way to set the initial window's effective date at creation; if the only "change effective date" path goes forward (a promotion form), retroactive history can only be fixed by a DB edit.

**How to detect it early:** For any effective-dated dimension feeding a computation, test the **retroactive-entry** path: create the record today, add a fact dated in the past, assert the computation covers it. If it silently yields 0/empty, the window doesn't reach back. When a "value isn't updating" bug comes in, **inspect the persisted rows first** (dates, nulls) before re-reading the logic — here the record's `dt_attrib_revenue_cents: null` and all-windows-start-today were visible in one query and pointed straight at seed/data choices, not code.

## Hand-Enumerated Migration List in a Test Harness Silently Excludes New Migrations
**Tags:** testing, migrations, fixtures, harness, schema
**Pain level:** Medium

**What happened:** The data-team integration tests build a fresh in-memory DB by applying a **hard-coded list** of migration filenames (`const migs = ['0001_...', ..., '0010_...']`), not by discovering `migrations/*.sql`. Adding two new migrations (0012 person columns, 0013 a new table) plus writing them into the production write path (`createPerson` now binds `is_subcontractor`) made **every person-creating test** fail at once with an opaque `{ code: 'SQLITE_ERROR' }` — no column name, no line, because the harness's schema simply lacked the new column/table. The production code was correct; the test schema was stale.

**Why it seemed like a good idea:** An explicit list is deterministic, ordered, and lets each test file apply only the migrations it needs (the person tests skip pipeline/engagement schema). It reads clearly. The cost is invisible until someone adds a migration and forgets one of the (four, here) separate lists scattered across test files.

**What to do instead:**
- When you add a schema migration, grep the test tree for the migration-list declarations (`const migs`, `MIGRATIONS`, individual `mig('00xx')` consts) and add the new file to **every** harness that exercises a table it touches — there is usually more than one list.
- Prefer a shared helper that **globs and sorts** `migrations/*.sql` so new files are picked up automatically; if per-file subsetting is genuinely needed, centralize the list in one module the harnesses import, not copies per file.
- Treat a blanket `SQLITE_ERROR` with no column/table detail, appearing right after a schema change, as "the test DB is missing the migration" before suspecting the code.

**How to detect it early:** After adding a migration, run the full suite immediately — a wave of identical opaque DB errors across unrelated tests is the signature. Reciprocal check: does the number of migration files applied by each relevant harness match the files on disk it should cover?

## Re-Partitioning a Shared Collection Silently Starves Its Downstream Consumers
**Tags:** data-modeling, refactoring, collections, consumers, silent-regression
**Pain level:** Medium

**What happened:** Adding subcontractors meant routing them into their own `getDirectory` bucket (`dir.subcontractors`) instead of `dir.active`/`pending`/`inactive`, so they wouldn't mix into the employee roster. Correct for the roster — but several *other* pages built their person dropdowns from `dir.active` (staffing assignment picker, staffing edit). Silently, subcontractors became **unassignable to projects** — which is the entire point of the feature. No test failed, no type broke (the bucket is still `PersonWithTags[]`); the picker just quietly stopped offering a whole class of people.

**Why it seemed like a good idea:** Splitting a collection into a cleaner shape is a normal, local-looking refactor. The compiler is no help — every consumer still reads a valid array of the same element type, so nothing errors. The regression is *absence*, which is invisible unless you look at what each consumer now receives.

**What to do instead:**
- Before (or immediately after) re-partitioning a shared collection, **grep every consumer** of the original collection and decide, per consumer, whether it needs the new bucket unioned back in. Here: staffing pickers needed `...dir.subcontractors` added; pipeline BD-credit and engagement owner/manage-credit pickers correctly stay employee-only.
- Treat "which consumers read the old shape?" as part of the change, not a follow-up — the split and the consumer audit land together.
- Where a consumer's intent is "everyone staffable/eligible," prefer a named selector (`staffablePeople()`) over inlining `dir.active`, so a future re-partition has one place to update instead of N call sites.

**How to detect it early:** After changing how a collection is grouped/filtered, list its call sites and ask of each "does it still receive everyone it should?" A picker/list that drops a newly-carved-out group is the signature. Distinct from the edit-form-dropdown antipattern (that drops a *record's own stored value* from an option set); this drops a *whole category* from every consumer of the source.

## Form→DTO Mapper Silently Omits a Field the Validator and DB Both Handle
**Learned from:** highspring.work data-team — "This is a subcontractor" checkbox never persisted (2026-07-08)
**Date added:** 2026-07-08
**Pain level:** High (silent no-op; a whole feature — subcontractors — appeared broken/empty, and the "roster has no subcontractors" symptom masqueraded as a UI/data problem)

**What happened:** A person's `is_subcontractor` (and `subcontractor_vendor`) round-tripped correctly through the *validator* (`validatePerson` read `input.is_subcontractor`) and the *DB write* (`createPerson`/`updatePerson` both bound the column) — but the one layer between the form and the validator, `formToPersonInput(fd)`, never read those two keys off the `FormData`. So `input.is_subcontractor` was always `undefined` → `isTruthyFlag(undefined)` → `false`, on both create and edit. Checking the box did nothing, no error fired, and the dependent UI (a Subcontractors roster section, conditional on `subMembers.length > 0`) simply never appeared — reading as "the section is missing" rather than "the flag isn't saving." The field was present in the form, the `PersonInput` type, the validator, and the schema; only the mapper dropped it.

**Why it seemed like a good idea:** The mapper is boilerplate — one `fd.get()` per field — so it doesn't look like a place bugs hide, and it's the layer least likely to have a test (validators and DB writes get integration tests; the form→DTO glue often doesn't). Adding a person field means editing *four* places (form, type, mapper, validator/DB); it's easy to complete three and miss the mapper, and nothing type-errors because every `PersonInput` field is optional (`is_subcontractor?`), so an omitted key is a valid object.

**What to do instead:**
- When adding a field that flows form → validator → DB, treat the **form→DTO mapper as a first-class step**, not glue — and add/extend a mapper test asserting a populated `FormData` produces the field (checkbox present → true, absent → false). This codebase already had `staffing-forms.test.mjs` for exactly this seam (born of a Reviewer flag that the input path was untested); mirror it (now `person-forms.test.mjs`).
- Prefer a DTO type whose required-ness reflects reality, or a mapper-completeness check, so an omitted mapper key is catchable rather than a silently-valid partial object.
- When a feature "doesn't show up," verify the **write** end-to-end (submit the real form/endpoint, then read the row) before suspecting the read/render path — the missing section here was a persistence bug one layer upstream.

**How to detect it early:** For any form field, trace it through every layer and ask "does the mapper between the form and the validator actually read this key?" A field in the form and validator but not the mapper is invisible to the type checker (optional fields) and to validator/DB tests (they receive a DTO that already has the field). Symptom signature: a toggle/checkbox that "doesn't stick," or a dependent section that never renders, with zero errors. Grep the mapper (`formToXInput`) against the form's `name=` attributes when adding a field. **Verification footnote from this session:** don't `cp` a live WAL SQLite file to build a test fixture — the main `.sqlite` without its `-wal` sidecar is stale (here it showed 6 employees instead of 7 and briefly looked like a code bug). Use the online-`.backup()` helper (`scripts/backup-node.mjs`), as the deploy runbook warns.

## SVG `<title>` Descendants Are Not a Screen-Reader Path Under `role="img"`
**Tags:** accessibility, svg, data-viz, aria, false-affordance
**Pain level:** Medium

**What happened:** New SVG chart components put a `<title>` inside each `<circle>`/`<rect>` for hover tooltips, and the component docstrings credited those `<title>`s with "giving the figures to screen readers." But the parent `<svg>` carries `role="img"`, which collapses its subtree: assistive tech announces only the parent `aria-label` and ignores descendant `<title>`s. The elements are also not focusable, so keyboard users get nothing either. The per-point `<title>` is a mouse-hover-only affordance. The accessible data was actually carried by a separate visually-hidden `<table>` (which is correct), so this was a false claim in the code comments, not a functional gap — but shipping a comment that asserts non-existent accessibility is exactly the kind of theater a readiness pass exists to catch.

**Why it seemed like a good idea:** `<title>` is the native SVG tooltip mechanism and reads like "the accessible name," so it is easy to assume it doubles as the screen-reader description for each data point. It does when the element is an accessible object, but `role="img"` on the ancestor deliberately hides the internals so the graphic is announced as one image.

**What to do instead:**
- Make the screen-reader path an explicit element AT actually reads: a `.visually-hidden` `<table>` (with `<caption>`, `th[scope]`) or a text list beside the chart. Treat `<title>` as a sighted-mouse tooltip only.
- Keep `role="img"` + one summarizing `aria-label` on the `<svg>` for the whole graphic; do not rely on descendant titles to be announced.
- Say what each affordance actually does in the docstring. "Native `<title>` = mouse-hover tooltip; hidden table = screen-reader path" beats "titles give figures to screen readers."

**How to detect it early:** Any SVG with `role="img"` (or `aria-hidden`) whose per-element `<title>`/`<desc>` is described as the accessible path. Ask "with a screen reader, is this announced, or does role=img swallow it?" If the only textual encoding is inside the graphic, there is no real SR path. Surfaced by a brand/a11y review lens reading the docstring against the markup.

## Sample Data Assumed Representative Without Profiling Against the Use Case
**Learned from:** Commercial-insurance claims-UI engagement (see [the project retrospective](project-retrospectives/commercial-insurance-claims-ui.md))
**Date added:** 2026-07-15
**Pain level:** High (would have poisoned the entire data model, UI, and demo had it flowed downstream unchecked)

**What happened:** The stakeholder described "a lot of data about claims and their status" and handed over a sample CSV. The file was actually a Kaggle *auto-insurance ML classification* dataset — vehicle attributes (torque, airbags, NCAP rating) plus a single binary `claim_status` (0/1 = "did a claim occur"). It contained none of the domain concept the use case is *about*: no lifecycle, no status stages, no reserves/paid/incurred, no dates, no accounts, no commercial lines. Reading the header in the first minutes caught it before any scoping was built on it.
**Why it seemed like a good idea:** A stakeholder-provided sample named "Insurance claims data" for a claims project reads as authoritative — the natural move is to profile *for modeling* (types, ranges, nulls) rather than to first ask "does this data even contain the thing we're building around?" Sample data arrives with borrowed credibility from the person who provided it.
**What to do instead:** Before scoping around any provided dataset, run a *use-case fit check* separate from a data-quality check: name the two or three domain concepts the project is fundamentally about (here: claim *status/lifecycle* and *financials*), then confirm the columns actually express them. If they don't, surface the mismatch immediately and decide explicitly (synthesize realistic data, source the real data, or remap) — don't let a mislabeled sample silently define the schema. Flagging it in the first message reframed the whole kickoff productively instead of defensively.
**How to detect it early:** Read the header/first rows and ask "which column *is* the thing the stakeholder said this is about?" If you can't point to it, the sample is a placeholder or the wrong export. Binary target columns, ML-feature-shaped schemas, and Kaggle provenance are strong tells that you've got a modeling dataset, not an operational-state dataset.
