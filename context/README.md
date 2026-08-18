# context/

The accelerator's context layer. Persists usage signal *during* engagements — how the tool is being used, what worked, what failed, what surprised — so [memory/](../memory/) has raw material to extract patterns from.

This is the third layer in a distillation chain:

| Layer | Granularity | When written |
|-------|-------------|--------------|
| [context/engagements/](engagements/), [context/interviews/](interviews/) | Per-engagement / per-interview, live | During the engagement |
| [memory/project-retrospectives/](../memory/project-retrospectives/) | Per-project, post-hoc | At project end |
| [memory/patterns.md](../memory/patterns.md), [antipatterns.md](../memory/antipatterns.md), [decisions.md](../memory/decisions.md) | Cross-project, distilled | When a pattern shows up twice |

`context/` is the most raw layer. Short, frequent, low-ceremony entries. Polished consolidation happens downstream.

## What lives where

- **[engagements/](engagements/)** — one Markdown file per engagement, journal-style. Operator-disciplined abstraction (no real client names; same shape memory entries already use).
- **[interviews/](interviews/)** — output of [.claude/skills/expert-interview/](../.claude/skills/expert-interview/). Raw SME interview notes plus their mapping into the [advisors/_role-template.md](../advisors/_role-template.md) structure. Feeds new advisor profiles.

## How to use

**Starting an engagement:** copy [engagements/_template.md](engagements/_template.md) to `engagements/<key>.md` and fill in the header. Pick a key memorable to you and abstract enough to commit publicly.

**During the engagement:** append observations as they happen — what skill helped, which agent was unhelpful, which pattern surfaced, what friction you hit. Short entries beat polished ones.

**At engagement end:** the journal feeds the project retrospective in `memory/project-retrospectives/`. The retrospective extracts patterns; the journal preserves the raw trace.

**The hook:** [hooks/stop-retrospective.sh](../hooks/stop-retrospective.sh) reminds you to update the journal at session end if it wasn't touched. Same enforcement model as the retrospective hook — reminder, not block.

## Privacy

The journal is checked in. Operators self-discipline to abstract client-identifying content the same way [memory/](../memory/) entries already do (*"First seen Drizzle+SQLite"*, not *"First seen at Acme Corp"*). If an engagement requires storing client-sensitive material, that's a separate concern with a separate (likely gitignored) location — not this directory.
