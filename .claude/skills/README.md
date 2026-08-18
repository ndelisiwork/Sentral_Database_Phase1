# Skills Registry

Skills are reusable, domain-specific knowledge. Each is a self-contained folder with a `SKILL.md` that tells Claude (and humans) how to think about a specific problem domain.

These are **native Claude Code skills**: they live under `.claude/skills/<name>/SKILL.md` and each `SKILL.md` opens with YAML frontmatter (`name` + `description`). Claude Code auto-discovers them and surfaces the relevant one by matching the `description` against the task — so a skill is reached *by relevance*, not only because an agent remembered to read this registry. Agents still consult them deliberately mid-work too; the two paths reinforce each other. This registry stays as the human-readable roster and authoring guide.

> Discovery only sees `<name>/SKILL.md` inside subfolders. The loose `README.md` (this file) and `_template.md` sit at the `.claude/skills/` root precisely so they are *not* picked up as live skills.

## Available Skills

| Skill | Directory | Domain |
|-------|-----------|--------|
| _template | `_template.md` | Template + inline authoring guidance for creating new skills |
| Brand Guide | `brand-guide/` | Brand capture, design tokens, voice/tone, brand review |
| Branded Presentation | `branded-presentation/` | Generating `.pptx` decks that conform to a brand identity — slide-master-first, composable chrome, project-spec progressive disclosure, deterministic QA gate |
| Deployment | `deployment/` | Tunnels, static deploys, getting POCs off localhost |
| Discovery Interview | `discovery-interview/` | Designing a structured stakeholder interview to define the "what" of a UI/product — sectioned instrument with load-bearing markers, defaults-so-nothing-blocks scope pass, two-round structure, data-fit check |
| Expert Interview | `expert-interview/` | Interviewing domain SMEs to produce new advisor profiles — question set anchored to the role template, two-pass capture (raw → mapped), conservative promotion gated on SME confirmation |
| Production Readiness | `production-readiness/` | Theater detection before shipping to main — stubs, tautology tests, silent failures, mock-in-prod |

## When to Create a Skill

A new skill earns its place when **all four** of these are true:

1. **Cross-project value.** The knowledge would be useful in more than one project built from this accelerator. Single-project knowledge belongs in that project's docs, not here.
2. **Pattern-worthy, not recipe-worthy.** A skill encodes *how to think* about a domain, not a one-off "do these five steps" runbook. If the content is a fixed sequence that doesn't need judgment, it's probably a script or a runbook, not a skill.
3. **Stable enough to capture.** The domain has settled opinions, not just one project's worth of experience. First-project ideas go in `memory/patterns.md`; they graduate to a skill once they've been applied and validated.
4. **Distinct from an agent.** Agents define *who does the work and how they think*. Skills define *domain knowledge agents consult*. If you're describing a workflow or a persona, that's an agent. If you're describing patterns and pitfalls in a domain, that's a skill.

If a candidate fails any of these tests, it probably belongs in `memory/patterns.md`, a project-specific doc, or an agent profile — not in `.claude/skills/`.

## Authoring a New Skill

1. Copy `_template.md` to a new directory named after the skill in kebab-case (e.g., `api-versioning/SKILL.md`, not `API_Versioning/SKILL.md`).
2. Open `SKILL.md` with YAML frontmatter — `name` (must match the directory, kebab-case) and `description`. The `description` is what Claude Code matches against a task to decide relevance, so write it concretely: what the skill does *and* the trigger conditions that should pull it in ("Use when…"). A vague description means the skill never auto-surfaces.
3. Fill in every section of the body. Do not leave placeholder text — if a section would be empty or vague, remove it.
4. Add supporting files for progressive disclosure (platform references, starter templates, worked examples). `SKILL.md` is the landing page; deeper specialization lives in sibling files.
5. Register the skill in the table above with a one-line domain description.
6. Cross-reference in `memory/patterns.md` if the skill was extracted from a previously-logged pattern, and update the memory entry to point to the skill.

## Skill Design Principles

- **Self-contained.** A skill folder should have everything needed to apply it. Don't require the reader to chase through three other files.
- **Pattern-oriented.** Encode *how to think about* the domain, not just boilerplate code. Code snippets support the patterns, not the other way around.
- **Opinionated.** "You could do X or Y" is weaker than "do X because [reason], avoid Y because [reason]." Capture the hard-won opinions. Unopinionated skills are reference docs; reference docs belong elsewhere.
- **Progressively disclosed.** `SKILL.md` contains what every consumer of the skill needs. Specializations (platform-specific guides, deeper worked examples) live in sibling files that `SKILL.md` points to. A reader should be able to skim the landing page and decide what to open next.
- **Bounded.** The Overview should say what the skill does *not* cover. The "not" clause prevents scope creep as the skill evolves.
- **Evolved.** Skills should be updated after each project. If a pattern didn't hold up, revise it. If a new pitfall was discovered, add it. A skill that hasn't changed in a year across multiple projects is either perfect or abandoned — check which.

## Anti-Patterns in Skill Authoring

Watch for these when writing or reviewing a skill:

- **Boilerplate soup.** A skill that's 80% code templates and 20% thinking. Templates are fine as supporting files, but `SKILL.md` should lead with patterns.
- **Unopinionated "you could..."** — If the skill can't pick a side, it isn't a skill yet. Either make the call, or scope down to the subset of the domain where you *can* make the call.
- **Stale examples.** Code snippets that used to compile but now reference deprecated libraries. Re-run examples during retrospectives.
- **Docs-as-afterthought.** Skills written at the end of a project from a list of things you wish you'd known are valuable; skills written because you had a spare hour and wanted to fill a directory are dead weight.
- **Agent-disguised-as-skill.** If your skill has sections called "Responsibilities," "How You Think," or "Handoff," it's an agent profile. Move it to `agents/`.
- **Skill sprawl.** One skill covering three loosely-related domains. If a reader needs only one-third of a skill 80% of the time, it should probably be three skills.

## Relationship to Other Components

- **Agents** consult skills mid-work when their task enters a domain the skill covers (the Brand Expert reaches for `brand-guide/`; the Deployer reaches for `deployment/`) — and Claude Code also auto-surfaces the matching skill by `description` even when an agent doesn't reach for it explicitly. Belt and suspenders.
- **Memory** (`memory/patterns.md`) captures raw observations; skills are the graduated, structured form of those observations. A pattern that shows up in 2+ projects is a candidate for extraction into a skill.
- **Hooks** run discipline mechanics (pre-commit, post-task); skills are the knowledge agents apply when doing work. They're complementary.
