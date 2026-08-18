# Project Bootstrap Guide

You've created a new repo from the french-toast template. This guide walks you through making it yours.

## Step 1: Define the Project

Answer these questions before writing any code:

1. **What is this?** [One sentence describing what you're building]
2. **Who is it for?** [Primary user and their core need]
3. **What does "done" look like?** [Concrete acceptance criteria]
4. **What's the stack?** [Language, framework, database, deployment target]
5. **What's the timeline?** [Rough scope: hours, days, weeks]

## Step 2: Customize CLAUDE.md

The root `CLAUDE.md` contains the accelerator's master instructions — agent routing, conventions, memory pointers. You have two options:

**Option A (recommended for most projects):** Edit `CLAUDE.md` directly. Add a project-specific section at the top with your project definition, stack, and any convention overrides. Keep the accelerator sections intact below.

**Option B (for projects with complex context):** Use `templates/french-toast/CLAUDE.md.template` as a starting point for a dedicated project section. Paste it at the top of `CLAUDE.md` and fill it in.

Either way, Claude Code reads `CLAUDE.md` automatically — that's what makes the agents, memory, and hooks active.

## Step 3: Check Memory

Before making architectural decisions, read:
- `memory/patterns.md` — Start with proven approaches
- `memory/antipatterns.md` — Avoid known mistakes
- `memory/decisions.md` — See if similar decisions have been made before

## Step 4: Select Relevant Skills

Review `.claude/skills/README.md`. If a relevant skill exists, follow its guidance. If not, that's fine — skills accumulate over time.

## Step 5: Set Up Task Tracking

Create a `tasks/` directory in your project root with two files:

- **`tasks/todo.md`** — Your current implementation plan with checkable items. This is the living checklist for the current session. Update it as you go.
- **`tasks/scratch-lessons.md`** — A scratchpad for in-session learnings. Things that surprised you, approaches that worked or didn't, questions that came up. These are NOT durable memory — they feed into the formal retrospective at project end, where a human decides what gets promoted to the master `memory/` files.

## Step 6: Start the Engagement Journal

Copy `context/engagements/_template.md` to `context/engagements/<key>.md`, where `<key>` is a memorable, abstracted identifier for this project (e.g., `pe-fund-portfolio-rollup`, not `acme-q3`). Fill in the header (one-liner, started date, 2-3 sentences of context).

This is the live journal of how the accelerator is being used during the engagement — short entries, frequent appends, low ceremony. Examples of useful entries: a skill that helped or didn't, a pattern that surfaced, friction encountered, a moment where the tool's defaults didn't fit. The Stop hook (`hooks/stop-retrospective.sh`) reminds you to update this file at session end if it wasn't touched.

The journal feeds the project retrospective at engagement end (Step 8). Distinct from `tasks/` (granular session checklist) — the journal is durable usage signal across sessions; tasks/ is session-scoped working state.

## Step 7: Build

Follow the agent pipeline:

```
Human → Researcher → Planner → Architect → Implementer → Tester → Reviewer
```

1. **You** describe what you want to build
2. **Researcher** scans prior art and unknowns before scoping (skip only if context is well-trodden)
3. **Planner** scopes it into increments with acceptance criteria — confirm before proceeding
4. **Architect** designs the system to satisfy those criteria
5. **Implementer** builds it
6. **Tester** writes tests from the Planner's acceptance criteria (not the implementation code)
7. **Reviewer** audits the result

The Planner convenes an advisor panel at kickoff for projects with business stakes. See `advisors/index.md` for the convening process.

## Step 8: Retrospective

At project end:

1. Review `tasks/scratch-lessons.md` and `context/engagements/<key>.md` for anything captured during the project
2. Copy `memory/retrospective-template.md` to `memory/project-retrospectives/[project-name].md` and fill it in
3. A human decides which learnings get promoted to the master `memory/` files
4. Contribute valuable learnings back to the upstream accelerator — see `CONTRIBUTING.md`
