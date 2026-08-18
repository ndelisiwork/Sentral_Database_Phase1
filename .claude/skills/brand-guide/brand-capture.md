# Brand Capture Template

Use this template to capture brand attributes for a project. Fill each section from your source materials. Where sources conflict, note both values and flag for resolution.

---

## Source Inventory

List every source used to build this guide. Mark the **authoritative source** for each domain (color, type, voice, etc.) after reconciliation.

| Source | Type | Date/Version | Notes |
|--------|------|--------------|-------|
| _e.g., Brand Book v2.3_ | _PDF_ | _2024-01_ | _Authoritative for color palette_ |
| _e.g., marketing.example.com_ | _URL_ | _Accessed 2024-03_ | _Reference for current live usage_ |
| _e.g., Figma — Design System_ | _Design file_ | _v4.1_ | _Authoritative for component patterns_ |

---

## Color Palette

### Primary
| Token Name | Hex | RGB | Usage |
|------------|-----|-----|-------|
| `--color-primary` | | | Main brand color. Buttons, links, key actions. |
| `--color-primary-light` | | | Hover states, backgrounds, secondary emphasis. |
| `--color-primary-dark` | | | Active states, high-contrast situations. |

### Secondary
| Token Name | Hex | RGB | Usage |
|------------|-----|-----|-------|
| `--color-secondary` | | | Supporting brand color. |
| `--color-secondary-light` | | | |
| `--color-secondary-dark` | | | |

### Accent
| Token Name | Hex | RGB | Usage |
|------------|-----|-----|-------|
| `--color-accent` | | | Highlight, callout, differentiator. |

### Semantic
| Token Name | Hex | RGB | Usage |
|------------|-----|-----|-------|
| `--color-success` | | | Positive outcomes, confirmations. |
| `--color-warning` | | | Caution, non-blocking alerts. |
| `--color-error` | | | Errors, destructive actions. |
| `--color-info` | | | Informational, neutral alerts. |

### Neutrals
| Token Name | Hex | RGB | Usage |
|------------|-----|-----|-------|
| `--color-surface` | | | Page/card backgrounds. |
| `--color-surface-alt` | | | Alternating/elevated surfaces. |
| `--color-on-surface` | | | Primary text on surface. |
| `--color-on-surface-muted` | | | Secondary/helper text. |
| `--color-border` | | | Dividers, input borders. |

### Contrast Compliance
| Pairing | Ratio | WCAG AA (normal) | WCAG AA (large) | Action |
|---------|-------|------------------|-----------------|--------|
| _text on background_ | | | | |

---

## Typography

### Font Families
| Token Name | Family | Fallback Stack | Usage |
|------------|--------|----------------|-------|
| `--font-family-heading` | | | Headings, display text. |
| `--font-family-body` | | | Body copy, UI text. |
| `--font-family-mono` | | | Code, tabular data. |

### Type Scale
| Token Name | Size (rem) | Size (px) | Weight | Line Height | Usage |
|------------|-----------|-----------|--------|-------------|-------|
| `--font-size-xs` | | | | | Captions, fine print. |
| `--font-size-sm` | | | | | Helper text, labels. |
| `--font-size-base` | | | | | Body copy. |
| `--font-size-lg` | | | | | Subheadings, emphasis. |
| `--font-size-xl` | | | | | Section headings. |
| `--font-size-2xl` | | | | | Page headings. |
| `--font-size-3xl` | | | | | Hero/display. |

### Font Weights
| Token Name | Weight | Usage |
|------------|--------|-------|
| `--font-weight-normal` | | Body text. |
| `--font-weight-medium` | | Emphasis, labels. |
| `--font-weight-semibold` | | Subheadings. |
| `--font-weight-bold` | | Headings, strong emphasis. |

---

## Spacing & Layout

### Spacing Scale
Base unit: `___px`

| Token Name | Value | Usage |
|------------|-------|-------|
| `--space-1` | | Tight gaps (icon-to-label). |
| `--space-2` | | Default inline spacing. |
| `--space-3` | | Small component padding. |
| `--space-4` | | Default component padding. |
| `--space-6` | | Section gaps. |
| `--space-8` | | Large section gaps. |
| `--space-12` | | Page-level spacing. |

### Layout
| Attribute | Value | Notes |
|-----------|-------|-------|
| Grid system | | _e.g., 12-column, CSS Grid, Flexbox_ |
| Max content width | | |
| Breakpoints (sm) | | |
| Breakpoints (md) | | |
| Breakpoints (lg) | | |
| Breakpoints (xl) | | |
| Border radius (sm) | | _Buttons, inputs_ |
| Border radius (md) | | _Cards, modals_ |
| Border radius (lg) | | _Large containers_ |

---

## Voice & Tone

### Brand Personality (3-5 attributes)
| Attribute | What it means | What it does NOT mean |
|-----------|---------------|----------------------|
| _e.g., Confident_ | _State things plainly_ | _Not arrogant or dismissive_ |
| | | |
| | | |
| | | |
| | | |

### Microcopy Guidelines
- **Button labels:** _e.g., start with a verb, max 3 words_
- **Error messages:** _e.g., say what happened + what to do next_
- **Empty states:** _e.g., encourage the first action, keep it warm_
- **Success messages:** _e.g., confirm what happened, suggest next step_
- **Loading states:** _e.g., brief, no ellipsis abuse_

### Words We Use / Words We Avoid
| Use | Avoid | Why |
|-----|-------|-----|
| | | |

---

## Imagery & Iconography

### Photography Style
- _e.g., Candid, natural lighting, diverse subjects, warm color grading_
- _Avoid: stock-photo feel, overly staged, cold/clinical_

### Illustration Style
- _e.g., Flat, geometric, limited palette using brand colors_
- _Avoid: 3D renders, heavy gradients, clip art_

### Icon Style
| Attribute | Value |
|-----------|-------|
| Style | _e.g., Outlined, 1.5px stroke_ |
| Size grid | _e.g., 16px, 20px, 24px_ |
| Corner style | _e.g., Rounded_ |
| Source/library | _e.g., Lucide, Phosphor, custom_ |

---

## Motion & Animation

| Attribute | Value | Notes |
|-----------|-------|-------|
| Default duration | | _e.g., 200ms for micro, 400ms for transitions_ |
| Easing (enter) | | _e.g., ease-out_ |
| Easing (exit) | | _e.g., ease-in_ |
| Easing (move) | | _e.g., ease-in-out_ |
| Reduce motion | | _Always respect `prefers-reduced-motion`_ |

### Motion Principles
- _e.g., Motion should guide attention, not decorate_
- _e.g., Elements enter from the direction of the user's action_

---

## Component Patterns

Capture brand-specific component styling. Not every component needs an entry — focus on those with strong brand expression.

### Buttons
| Variant | Background | Text | Border | Radius | Padding |
|---------|-----------|------|--------|--------|---------|
| Primary | | | | | |
| Secondary | | | | | |
| Ghost | | | | | |

### Cards
| Attribute | Value |
|-----------|-------|
| Background | |
| Border | |
| Shadow | |
| Radius | |
| Padding | |

### Forms / Inputs
| Attribute | Value |
|-----------|-------|
| Border | |
| Focus ring | |
| Radius | |
| Label style | |
| Error style | |

---

## Conflict Log

Track conflicts discovered during assimilation. Each must have a resolution before the guide is considered final.

| # | Attribute | Source A (value) | Source B (value) | Resolution | Decided by |
|---|-----------|-----------------|-----------------|------------|------------|
| 1 | | | | _PENDING / resolved: ..._ | |

---

## Sign-Off

| Role | Name | Date | Status |
|------|------|------|--------|
| Brand owner | | | _Approved / Pending_ |
| Lead designer | | | _Approved / Pending_ |
| Lead developer | | | _Approved / Pending_ |
