# Contributing Back to the Accelerator

The accelerator gets better with every project. Here's how to feed learnings back after a project is complete.

## When to Contribute Back

At the end of every project. Not during — you'll be tempted to "fix" the accelerator mid-project, but that's a distraction. Finish the project, run the retrospective, then contribute back with clear eyes.

## What to Contribute

Not everything you learned is worth upstreaming. The bar: **would this help someone starting a completely different project?**

### Worth contributing
- Patterns that worked across multiple contexts (not just your specific stack)
- Antipatterns that cost real time and aren't obvious in hindsight
- Agent profile refinements — if an agent's guidance was wrong or missing something, fix it for the next person
- New skills that are reusable (auth flows, API patterns, deployment recipes)
- Improvements to the bootstrap flow, templates, or hooks

### Not worth contributing
- Project-specific decisions or architecture
- Stack-specific patterns that only apply to one framework
- Minor wording tweaks that don't change behavior
- Anything you're not confident about — if it only worked once, it's not a pattern yet

## How to Contribute

### Step 1: Run the Retrospective

Before contributing anything, complete the project retrospective:

1. Copy `memory/retrospective-template.md` to `memory/project-retrospectives/[project-name].md`
2. Fill it in honestly — the "What Went Poorly" section is the most valuable
3. Review `tasks/scratch-lessons.md` for anything you captured during the project

### Step 2: Identify What to Promote

From your retrospective, identify entries for:

- **`memory/patterns.md`** — Approaches that worked and are general enough to reuse
- **`memory/antipatterns.md`** — Mistakes worth warning others about
- **`memory/decisions.md`** — Decisions with reasoning that would help future projects facing similar trade-offs

### Step 3: Prepare Your Changes

1. Fork or clone the accelerator repo (the upstream template, not your project copy)
2. Create a branch: `contrib/[project-name]-learnings`
3. Add your entries to the memory files. Follow the existing format in each file.
4. If you're updating an agent profile or adding a skill, make sure it still reads as general guidance — strip out project-specific references.

### Step 4: Open a PR

Open a pull request against the accelerator repo with:
- **Title:** `docs: learnings from [project-name]`
- **Body:** Summary of what you're promoting and why. Link to the retrospective if it's in the PR.

### Step 5: Review as a Team

Memory is human-curated. The PR is where the team decides:
- Is this general enough to help future projects?
- Is it duplicating something already in memory?
- Does it contradict an existing pattern? (If so, which one is right?)

## Contributing New Skills

Skills are bigger than memory entries. To contribute a new skill:

1. Create a folder in `.claude/skills/` following the structure in `.claude/skills/_template.md`
2. Include a `SKILL.md` with: when to use it, what patterns it encodes, and any starter code
3. Register it in `.claude/skills/README.md`
4. The skill should work for someone who has never seen your project

## Contributing Agent Changes

If an agent profile needs updating (missing guidance, wrong priorities, bad advice):

1. Make the change in the agent's `.md` file
2. In your PR, explain what happened that revealed the gap — this context helps reviewers evaluate the change
3. Keep the agent's voice: mindset and priorities, not step-by-step scripts

## The Feedback Loop

```
Project N uses accelerator
    → builds something
    → runs retrospective
    → contributes learnings back
        → accelerator improves
            → Project N+1 starts stronger
```

This only works if you actually contribute back. The 30 minutes it takes to write up your learnings saves hours across every future project.
