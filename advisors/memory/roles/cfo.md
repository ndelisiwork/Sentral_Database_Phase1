# CFO — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## Probe demonstrability gaps before assuming capability gaps

When a CFO (or another senior stakeholder) asks for a "port" or "rebuild" of a tool that already has functional capability — CLI to web, prototype to production, internal to customer-facing — the framing usually misdirects. The CFO articulates what they're missing as a feature gap; the actual gap is almost always *demonstrability* — they can't credibly show stakeholders what the tool does in a way that builds confidence.

**One-question probe:** "What does this unblock that the current surface doesn't?" If the answer involves *showing*, *explaining*, or *credibility* with a third party, you have a demonstrability problem disguised as a capability problem. The right response is not feature parity — it's reshaping acceptance criteria around audit visibility, replayability, and presentability. (Required-on-mutate rationale fields, URL-state replayable views, in-app audit timelines, verdict banners that can't be missed in screen-share — all are demonstrability features, not capability features.)

The CFO is reporting a symptom, not a cause. Treat the cause.

*First seen: hs-commerce-one (2026-04). The CFO's request "take the CLI and put it into the web app" probed to "the CLI makes that clunky and has the perception of being really challenging to audit." A Stage 2.5 web-UI-parity stage was inserted with demonstrability-shaped acceptance criteria; that reframe drove design decisions (required reason fields, URL-state, drillback-as-property) that wouldn't have been first-class in a port-shaped scope.*

## Pressure-test "daily" cadence claims before architecting around them

CFOs and senior finance stakeholders routinely articulate ingestion / reporting cadence as "daily" because that's how *they* consume the eventual output (or aspire to). The actual operational source data is often produced on a different cadence — period-end close, weekly batch, audit-workpaper refresh — and the upstream teams don't have a daily-extract pipeline.

**Pressure-test the source side before committing.** Talk to whoever owns the upstream extract: "Is this daily today? What would changing it cost? Is the schema stable enough to support automated ingestion at the requested cadence?" Reframe the contract as **tiered**: required (matches existing rhythm), desirable (modest ask of source teams), aspirational (the original CFO ask, later phase). Ship against the required tier; treat the others as roadmap.

The CFO is not lying when they say "daily" — they're describing a target state, not a current state. Architect for the current state explicitly, with a documented path to the target.

*First seen: hs-commerce-one (2026-04). The "three daily files" the CFO referenced were actually period-end samples — the consolidated TB lived inside an audit-firm-blessed quarterly workpaper, not an operational daily report. Reframed as required-monthly / desirable-weekly / aspirational-daily; tool architecture supports all tiers; operational contract sits at required tier.*

## Verdict-banner thresholds belong in the URL, not in the implementation

When a CFO-facing tool produces a "is this OK or not?" verdict (variance check, kill-criterion threshold, materiality cutoff), the threshold itself is a stakeholder-facing parameter — typically calibrated to a percentage of revenue, a regulatory floor, or a board-approved number. Hard-coding it in the implementation makes the threshold invisible; surfacing it as a CLI flag makes it visible to operators but not to demo audiences; **putting it in the URL search params** makes it visible to everyone in the room during a screen-share, with the threshold value on the page next to the verdict.

The threshold's job is to be questioned and tweaked live. Demo URLs should let stakeholders re-run the check at different threshold values without code changes — that's how the tool earns trust about the threshold being right.

*First seen: hs-commerce-one (2026-04). A $10M kill-criterion threshold (calibrated to ~0.5% of consolidated annual revenue) lives in `/variance?...&threshold=10000000` — operators tweak it inline during demos to show INVESTIGATE / PASS verdict transitions. Threshold + verdict are paired in the URL and visible in the rendered banner.*
