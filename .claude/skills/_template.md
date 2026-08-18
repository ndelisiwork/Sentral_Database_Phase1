<!--
  SKILL TEMPLATE

  Copy this file to a new skill directory as SKILL.md. Edit every section.
  The <!-- comments --> are authoring guidance — delete them as you fill in,
  or leave them (they don't render in the final file when Claude reads it).

  Read .claude/skills/README.md for the full authoring guide before starting. Highlights:

  - Name the directory in kebab-case (e.g., `brand-guide`, `deployment`).
  - SKILL.md MUST open with YAML frontmatter: `name` (matches the directory)
    and `description`. The `description` is what Claude Code matches against a
    task to auto-surface the skill — make it concrete and include "Use when…"
    trigger conditions. A vague description means the skill never surfaces.
  - The main file is always `SKILL.md` — deeper references go in sibling files.
  - A skill encodes *how to think* about a domain; it is not a runbook.
  - Be opinionated. "You could do X or Y" is weaker than "do X because...".
  - If a section would be empty or vague, either fill it or remove it — do not
    leave placeholder text.

  Delete this comment block before committing.
-->

---
name: [kebab-case-name, matching this skill's directory]
description: [One or two sentences. What the skill does AND the trigger conditions that should pull it in — lead with the domain, end with "Use when…". This is the text Claude Code matches against a task, so be concrete; a vague description never surfaces.]
---

# [Name]

## When to Use
<!--
  Bulleted list of trigger conditions. Describe situations where a reader
  should reach for this skill. Specific beats abstract.

  Bad:  "When working with UI"
  Good: "When bootstrapping a new project that has existing brand materials to ingest"

  Aim for 3-6 items. Each item should map to a real situation an agent might
  encounter mid-work.
-->
- [Situation 1 — specific enough that the reader recognizes it when they hit it]
- [Situation 2]
- [Situation 3]

## Overview
<!--
  One paragraph. What does this skill encode? What is the scope, and just as
  importantly, what is NOT in scope? Name the problem domain and draw the
  boundary.

  Example (deployment): "This skill encodes how to get a proof of concept from
  localhost to a sharable URL, fast. It is not about production infrastructure."

  The "not" clause is often the most useful part — it prevents scope creep.
-->
[One paragraph describing the domain this skill covers, its scope, and what it does NOT cover.]

## Key Patterns
<!--
  The core of the skill. Each pattern is a named, reusable move. A pattern
  should be invocable in isolation — the reader doesn't need the rest of the
  skill to apply it.

  Each pattern has three parts:
    - **Context:** When does this pattern apply? Be specific.
    - **Approach:** What do you actually do? Give the decision or the recipe.
    - **Example:** Concrete illustration. Code, markdown, or a worked case.

  Aim for 3-6 patterns. Fewer is fine if the patterns are weighty. More than
  ~8 means the skill is probably trying to cover too much — split it.
-->

### [Pattern Name]
**Context:** [When this pattern applies — specific situations, not general advice]
**Approach:** [The move itself. State the decision plainly.]
**Example:**
```
[Code, markdown, or a concrete illustration. Remove this block if an example would be cruft.]
```

### [Pattern Name]
**Context:** [...]
**Approach:** [...]
**Example:**
```
[...]
```

## Common Pitfalls
<!--
  Mistakes people actually make in this domain. Be specific and blunt.

  Bad:  "Don't hardcode values"
  Good: "Hardcoded hex soup — colors scattered as literals across components.
         One wrong find-and-replace away from disaster."

  Pitfalls earn their place when they've been made before. If the pitfall
  list is shorter than the patterns list, that's fine — don't invent pitfalls
  just to fill the section.
-->
- **[Pitfall name]** — [What the mistake is, and why it bites]
- **[Pitfall name]** — [...]

## Dependencies
<!--
  What does this skill assume is available? Tools, libraries, services,
  or other skills. If the skill has no external dependencies, remove this
  section entirely rather than writing "None."
-->
- [Dependency or assumption]

## Files in This Skill
<!--
  Manifest of files in this skill's directory. SKILL.md is always the
  landing page. Additional files (platform references, templates, starter
  configs) each get a one-line description of what they contain.

  This is where progressive disclosure lives: SKILL.md covers the patterns
  that apply to everyone; deeper files handle specialization. A reader
  should be able to skim SKILL.md and decide which sibling files to open.
-->
- `SKILL.md` — This file (skill documentation and patterns)
- [Any sibling files with a one-line description of their purpose]
