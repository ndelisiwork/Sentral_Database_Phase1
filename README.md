# french-toast

A development accelerator for building projects with Claude Code. Encodes agent specialization, advisor consultation, reusable skills, and a learning loop that improves with every engagement.

## Getting Started

This is a **GitHub template repo**. To start a new project:

1. Click **"Use this template"** on GitHub to create a new repo
2. Open your new repo in Claude Code
3. Follow `templates/french-toast/bootstrap.md` to customize it for your project
4. Build using the agent pipeline: Researcher → Planner → Architect → Implementer → Tester → Reviewer

## What's Inside

```
french-toast/
├── CLAUDE.md                # Master instructions — Claude reads this automatically
├── README.md                # This file
├── BACKLOG.md               # Forward-looking ideas not committed to
├── CONTRIBUTING.md          # How to contribute learnings back
├── agents/                  # Specialized agent profiles — DOCTRINE (how each role thinks)
│   ├── index.md             # Agent registry, routing, execution patterns
│   ├── _template.md         # Template for new agents
│   ├── researcher.md        # Prior-art and unknowns before scoping
│   ├── planner.md           # Scoping, sequencing, acceptance criteria
│   ├── architect.md         # System design and data modeling
│   ├── implementer.md       # Code writing and building
│   ├── debugger.md          # Bug triage and root-cause isolation
│   ├── tester.md            # Test strategy and writing
│   ├── reviewer.md          # Code review, security, edge cases
│   ├── refactorer.md        # Performance and tech debt
│   ├── versioner.md         # Releases and changelogs
│   ├── deployer.md          # Tunnels, demos, getting off localhost
│   ├── brand-expert.md      # Brand standards and voice
│   ├── data-strategist.md   # Metrics, KPIs, what to capture
│   └── data-engineer.md     # Pipelines, quality, lineage
├── advisors/                # Composable role × industry personas (consulted, not pipelined)
│   ├── index.md             # Roster and convening process
│   ├── _role-template.md
│   ├── _industry-template.md
│   ├── roles/               # CEO, CFO, Controller/CAO, Risk Analyst, Operations Leader, ...
│   ├── industries/          # Private credit, banking, private equity, ...
│   └── memory/              # Per-role and per-industry accumulated learnings
├── .claude/agents/          # Native fan-out EXECUTION UNITS (thin, read-only) the doctrine spawns
│   ├── review-lens.md       # One lens of a review (correctness/security/brand/prod-readiness)
│   └── research-domain.md   # One investigation domain (codebase/external/prior-memory)
├── .claude/skills/          # Native Claude Code skills — auto-discovered + agent-consulted
│   ├── README.md            # Skills registry + authoring guide
│   ├── _template.md         # Starting shape for a new skill (frontmatter + sections)
│   ├── brand-guide/
│   ├── branded-presentation/
│   ├── deployment/
│   ├── expert-interview/    # Interviewing SMEs to produce new advisor profiles
│   └── production-readiness/
├── memory/                  # Distilled cross-project learnings
│   ├── index.md             # Scannable index of all entries
│   ├── patterns.md          # Proven approaches
│   ├── antipatterns.md      # Things that failed
│   ├── decisions.md         # Architectural decision log
│   ├── retrospective-template.md
│   └── project-retrospectives/
├── context/                 # Live raw signal during engagements
│   ├── README.md            # Layout and discipline
│   ├── engagements/         # One file per engagement (live journal)
│   │   ├── index.md         # Scannable engagement list
│   │   └── _template.md     # Starting shape for new engagements
│   └── interviews/          # SME interview records → advisor profiles
│       ├── index.md         # Scannable interview list
│       └── _template.md     # Starting shape for new interviews
├── hooks/                   # Process checkpoints
│   ├── pre-commit.md        # Pre-commit hygiene checklist
│   ├── pre-commit-main.sh   # Production-readiness gate on main
│   ├── post-task.md         # Post-task retrospective prompts
│   └── stop-retrospective.sh # End-of-session retrospective + journal nudge
└── templates/
    └── french-toast/        # Bootstrap guide and CLAUDE.md skeleton
```

## How It Works

### The Agent Pipeline

Each agent has a distinct role and mindset. For a typical feature:

```
Human (intent) → Researcher (prior art) → Planner (scope & criteria) → Architect (design) → Implementer (build) → Tester (verify) → Reviewer (audit)
```

The Planner produces acceptance criteria that flow to both the Architect (designs to satisfy them) and the Tester (verifies against them independently of the implementation). This prevents tautological tests — the "1=1 problem" where AI writes tests that mirror the code instead of checking it.

### The Advisor System

Advisors are **composable** role × industry personas — consulted, not pipelined. A healthcare CEO thinks differently than a finance CEO, even though they share CEO-level concerns. The Planner convenes a panel at project kickoff to surface concerns technical agents don't have. See `advisors/index.md`.

### The Context Layer

`context/` is the rawest layer in a three-stage distillation chain — live per-engagement journals → post-hoc project retrospectives → distilled cross-project memory entries. Each subdirectory ships with a `_template.md` as the recommended starting shape: copy `context/engagements/_template.md` to `context/engagements/<key>.md` to start an engagement; copy `context/interviews/_template.md` to capture an SME interview. Operators append observations as the engagement runs (what skill helped, which agent struggled, what friction surfaced); the Stop hook nudges journal updates at session end. See `context/README.md`.

### The Learning Loop

The accelerator gets better with each project:

1. **Start** — Create a new repo from this template, bootstrap it
2. **Build** — Use specialized agents, advisor panels, and skills
3. **Track** — Maintain the engagement journal in `context/engagements/`
4. **Reflect** — Run a project retrospective at engagement end
5. **Promote** — Cross-project patterns and antipatterns graduate from project retrospectives into `memory/`
6. **Contribute back** — Promote learnings to the upstream accelerator (see `CONTRIBUTING.md`)
7. **Repeat** — The next project starts with everything prior projects learned

### Memory

`memory/` contains distilled, cross-project learnings. It's checked before architectural decisions and grows through human-reviewed contributions. The promotion ladder: first instance lands in `memory/patterns.md` or `memory/antipatterns.md`; cross-project consolidation happens at project-retrospective time; only a human promotes from the engagement journal up the chain.

## Philosophy

- **Opinionated by default, flexible when justified.** Defaults save time. Override them with a reason, not a preference.
- **Agents think in roles, not scripts.** Each agent has a mindset and priorities, not a step-by-step checklist.
- **Friction is the feature — until it isn't.** Constructive challenge from each agent's perspective is the value. Watch for cumulative friction at the engagement level; locally rigorous can stack into globally bloated.
- **Memory is curated, not dumped.** Only promote learnings that are general enough to help future projects.
- **Small and growing beats big and stale.** Start with what you need. Add when you have evidence.
