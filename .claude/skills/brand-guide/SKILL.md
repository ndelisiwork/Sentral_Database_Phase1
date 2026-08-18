---
name: brand-guide
description: Capture, structure, and enforce brand identity in code — design tokens as single source of truth, semantic token naming, voice/tone review, multi-source reconciliation, accessibility-first colors. Use when ingesting brand materials, defining or updating design tokens, reviewing UI for brand alignment, or reconciling conflicting brand sources.
---

# Brand Guide

## When to Use
- When bootstrapping a new project that has existing brand materials to ingest
- When a project needs brand standards captured for the first time
- When reviewing UI code for brand alignment
- When generating or updating design tokens from brand values
- When multiple brand sources need to be reconciled into a single guide

## Overview
This skill encodes how to capture, structure, and enforce brand identity in code. It covers the full lifecycle: ingesting brand materials from scattered sources, synthesizing a canonical guide, codifying values as design tokens, and reviewing implementations for compliance.

## Key Patterns

### Design Tokens as Single Source of Truth
**Context:** Any project with UI that references brand values (colors, fonts, spacing).
**Approach:** All brand values live in a design token file. Components reference tokens, never raw values. When the brand evolves, you update tokens — not fifty components.
**Example:**
```css
/* tokens.css */
:root {
  /* Color — Primary */
  --color-primary: #1A73E8;
  --color-primary-light: #4A90D9;
  --color-primary-dark: #1557B0;

  /* Color — Semantic */
  --color-success: #34A853;
  --color-warning: #FBBC04;
  --color-error: #EA4335;

  /* Typography */
  --font-family-heading: 'Inter', sans-serif;
  --font-family-body: 'Inter', sans-serif;
  --font-size-xs: 0.75rem;    /* 12px */
  --font-size-sm: 0.875rem;   /* 14px */
  --font-size-base: 1rem;     /* 16px */
  --font-size-lg: 1.25rem;    /* 20px */
  --font-size-xl: 1.5rem;     /* 24px */
  --font-size-2xl: 2rem;      /* 32px */

  /* Spacing (4px grid) */
  --space-1: 0.25rem;  /* 4px */
  --space-2: 0.5rem;   /* 8px */
  --space-3: 0.75rem;  /* 12px */
  --space-4: 1rem;     /* 16px */
  --space-6: 1.5rem;   /* 24px */
  --space-8: 2rem;     /* 32px */
}
```
```jsx
/* Component uses tokens, never raw values */
const Button = styled.button`
  background: var(--color-primary);
  font-family: var(--font-family-body);
  padding: var(--space-2) var(--space-4);
`;
```

### Semantic Token Naming
**Context:** When defining design tokens for a project.
**Approach:** Name tokens by purpose, not by appearance. `--color-primary` not `--blue-600`. `--font-size-heading` not `--font-24`. This lets the brand evolve (primary changes from blue to green) without renaming tokens across the codebase.
**Example:**
```css
/* Good — semantic */
--color-primary: #1A73E8;
--color-surface: #FFFFFF;
--color-on-surface: #202124;

/* Bad — literal */
--blue-600: #1A73E8;
--white: #FFFFFF;
--dark-gray: #202124;
```

### Brand Voice Checklist
**Context:** When writing or reviewing UI microcopy — button labels, error messages, empty states, onboarding text.
**Approach:** Define 3-5 voice attributes in the brand guide (e.g., "Confident, not arrogant. Helpful, not patronizing. Concise, not terse."). Review every piece of user-facing text against these attributes.
**Example:**
```markdown
## Voice Attributes
1. **Direct** — Lead with the action. "Save changes" not "Would you like to save your changes?"
2. **Warm** — Talk like a helpful colleague, not a robot. "We couldn't find that page" not "404: Resource not located"
3. **Confident** — State things plainly. "This will delete your account" not "This might potentially delete your account"

## Microcopy Review
- [ ] Does each button label start with a verb?
- [ ] Are error messages actionable (tell the user what to DO)?
- [ ] Does empty state copy encourage the next action?
- [ ] Is the tone consistent across success, error, and neutral states?
```

### Multi-Source Reconciliation Matrix
**Context:** When brand inputs come from more than one source and may conflict.
**Approach:** Build a comparison matrix that maps each brand attribute across all sources. Conflicts get flagged, not auto-resolved.
**Example:**
```markdown
| Attribute       | PDF Brand Book (2023) | Live Marketing Site | Figma Mockups    | Status     |
|-----------------|-----------------------|---------------------|------------------|------------|
| Primary color   | #1A73E8               | #1967D2             | #1A73E8          | CONFLICT   |
| Heading font    | Inter                 | Inter               | Inter            | Aligned    |
| Body font       | Roboto                | Inter               | Inter            | CONFLICT   |
| Grid            | 8px                   | Not specified       | 4px              | CONFLICT   |
| Button radius   | 4px                   | 8px                 | 8px              | CONFLICT   |
```

### Accessibility-First Brand Colors
**Context:** When defining or reviewing brand color usage.
**Approach:** Every color pairing (text on background) must pass WCAG AA contrast (4.5:1 for normal text, 3:1 for large text). If a brand color fails, propose the nearest accessible alternative rather than ignoring the requirement.
**Example:**
```markdown
| Pairing                        | Ratio | WCAG AA | Action Needed          |
|--------------------------------|-------|---------|------------------------|
| --color-primary on --surface   | 4.6:1 | PASS    | None                   |
| --color-warning on --surface   | 2.8:1 | FAIL    | Darken to #E8A100 (4.5:1) |
| --color-on-surface on --surface| 14:1  | PASS    | None                   |
```

## Common Pitfalls
- **Hardcoded hex soup** — Colors and font sizes scattered as literals across components. One wrong find-and-replace away from disaster. Always use tokens.
- **Aspirational brand docs** — Brand guide says "playful and energetic" but provides no concrete values. Push for specifics or derive them from existing implementations.
- **Silently resolving conflicts** — When two sources disagree, picking one without asking creates a landmine. Someone will eventually notice the "wrong" value.
- **Brand perfection as a blocker** — Holding up a feature because the loading spinner isn't on-brand. Ship with a reasonable default and file a follow-up.
- **Ignoring accessibility for brand purity** — "That's the brand color" is not a valid response to a contrast failure. Accessible alternatives exist for every brand.
- **Token explosion** — Creating a token for every possible value. Tokens should encode decisions, not enumerate possibilities. If you have 47 gray tokens, you don't have a system.

## Dependencies
- A contrast checking tool or formula for WCAG compliance (many are available as CLI tools or web utilities)
- The project's chosen styling approach (CSS custom properties, Tailwind config, styled-components theme, etc.)

## Files in This Skill
- `SKILL.md` — This file (skill documentation and patterns)
- `brand-capture.md` — Template for capturing and structuring brand attributes from source materials
