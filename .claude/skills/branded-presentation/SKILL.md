---
name: branded-presentation
description: Generate .pptx decks that conform to a documented brand identity — slide-master-first with programmatic fallback, composable per-slide chrome, project-side brand-spec progressive disclosure, deterministic QA gate. Use when building or QA-ing a branded slide deck, extending a brand spec to slide specifics, or choosing between python-pptx and pptxgenjs.
---

# Branded Presentation

## When to Use
- When generating a `.pptx` deck that must conform to a documented brand identity
- When a project has a brand-supplied slide master template and you need to use it correctly (or fall back when it's missing)
- When QA-ing an existing deck for brand compliance before delivery
- When extending the project's brand spec to cover slide-creation specifics that weren't in the original brand guide
- When choosing between python-pptx and pptxgenjs for a specific deck-generation task

## Overview
This skill encodes how to build slide decks that pass brand review every time. It covers the *patterns* of branded-deck generation: prefer the brand's slide master, treat per-slide chrome as a single composable function, defer brand-specific values to a project sibling file, and make QA a deterministic gate. It does NOT encode any specific brand's values — those live in a project-side spec file (e.g., `highspring-presentation.md`) that this skill points to. The split keeps the skill reusable across brands while preserving exact-spec discipline per project.

## Key Patterns

### Slide-Master-First, Programmatic-as-Fallback
**Context:** Any time a brand has provided an official `.pptx` slide master with named layouts, footer placeholders, page-number placeholders, and accent shapes pre-built.
**Approach:** Always open the brand's master as the starting point and add slides by referencing its named layouts. Programmatic from-scratch is the documented fallback when the master file isn't available — but treat that path as second-best, because it re-derives positions, sizes, fonts, and chrome that the master already encodes correctly. The brand spec in the project must name the file path lookup order (workspace, uploads, repo) so the skill knows where to look before falling back.
**Example:**
```python
from pptx import Presentation

# Preferred: open the brand's master so all 73 layouts are pre-loaded
prs = Presentation("brand_master_template.pptx")
# Slide size, fonts, palette, chrome are already in the master — don't reset them
layout = prs.slide_layouts[38]  # named layout from the project's brand spec
slide = prs.slides.add_slide(layout)

# Fallback only if the master isn't on disk — and log that you fell back
import os
if not os.path.exists("brand_master_template.pptx"):
    prs = Presentation()  # empty
    prs.slide_width = Inches(13.333); prs.slide_height = Inches(7.5)
    # ...build chrome programmatically per the project's brand spec
```

### Per-Slide Chrome as One Composable Function
**Context:** When the brand requires consistent chrome on every content slide — copyright footer, page numbers, brand-color accent line, logo placement.
**Approach:** Encapsulate chrome in a single function that takes the slide and a small parameter set (typically just `page_number` — `None` skips the page number for cover, dividers, and closing slides). Call it on every content slide. Never inline the textboxes and shapes at slide-build call sites — chrome that's inlined drifts as soon as one slide gets a one-off.
**Example:**
```python
def add_brand_chrome(slide, page_number=None):
    """All per-slide branding lives here. None on page_number = no number (cover/divider/closing)."""
    # Copyright footer (project's brand spec defines exact x, y, color, size)
    add_footer_text(slide, ...)
    # Page number — only on standard content slides
    if page_number is not None:
        add_page_number(slide, page_number, ...)
    # Brand-color accent line (project's brand spec defines color, height, position)
    add_accent_line(slide, ...)

# Usage — page_number=None makes the exclusion explicit at the call site
add_brand_chrome(cover_slide, page_number=None)
add_brand_chrome(content_slide, page_number=3)
add_brand_chrome(divider_slide, page_number=None)
```
**Why parameter-driven exclusion:** If exclusion is a separate code branch ("if it's a cover, build differently"), drift between cover-build and content-build creeps in within a sprint. One function with a single optional parameter reads as deliberate at the call site.

### Brand-Spec Progressive Disclosure
**Context:** When authoring a branded-presentation skill for a specific project. The general patterns belong in the accelerator's `SKILL.md` (this file); the brand-specific values (exact hex, exact positions, layout indices, copyright text, master-file path, font name) belong in a project sibling.
**Approach:** Keep `SKILL.md` pattern-focused — it teaches *how to think* about a branded deck. The project sibling (e.g., `highspring-presentation.md`) holds the data that would change if the brand changed. Cross-reference: SKILL.md says "use the brand's exact hex per the project spec"; the spec says `Dark Blue: #072942`. A reader skimming SKILL.md should see structure; a reader needing the recipe opens the spec.
**Example:**
```
.claude/skills/branded-presentation/
  SKILL.md                       # Patterns (this file). Reusable across brands.
  <brand>-presentation.md        # Project sibling. Exact values, layouts, code recipes.
```
**The split test:** If you're tempted to put a hex value, layout index, or copyright string in `SKILL.md`, stop — that belongs in the project sibling. If you're tempted to put a "do this in this order" instruction in the spec, stop — that belongs in the SKILL.md as a pattern with the spec providing the values it operates on.

### Brand Font with Documented Fallback
**Context:** Brand fonts are rarely installed in CI environments, AI sandboxes, or operator-guest machines. PowerPoint, python-pptx, and pptxgenjs all support a font-name attribute that the renderer falls back from if the font isn't installed.
**Approach:** Set the brand font name in code on every text run. Document a metrically-close fallback in the project's brand spec — the platform that opens the deck will use that fallback if the brand font isn't available, so you want it to be close enough that layout doesn't shift catastrophically. Never set the fallback name in code — that defeats the brand-font request entirely. Mention this once in the spec; don't repeat per-pattern.
**Example:**
```python
# In code, always the brand font:
run.font.name = "Figtree"  # falls back gracefully to Calibri (set in spec) on machines without Figtree

# DON'T do this — collapses the brand-font intent permanently:
# run.font.name = "Calibri"
```
**Caveat:** When the deck is the artifact (not a live editing target), pre-render to PDF on a machine that has the brand font installed. Fallback rendering can drift by 5–15% in line widths.

### Branded-Deck QA as a Deterministic Gate
**Context:** Before delivering a branded deck, especially one generated programmatically from AI or templates.
**Approach:** Run a checklist that's executable, not subjective. Open the `.pptx`, walk slides programmatically, assert on each: slide size matches the brand spec, every content slide has the chrome function's outputs, page numbers appear only on the spec-defined slide types, hex values match the palette (no off-brand colors), no placeholder/lorem-ipsum text remains, no accidental fallback-font names made it into the file. Make this a `qa_deck.py` script the operator runs before delivery — not a vibes check.
**Example:**
```python
def qa_deck(path, spec):
    prs = Presentation(path)
    assert prs.slide_width == Emu(spec.slide_width_emu), "wrong slide size"
    for i, slide in enumerate(prs.slides):
        kind = classify(slide, spec)  # cover, divider, content, closing
        if kind == "content":
            assert has_footer(slide), f"slide {i+1}: missing footer"
            assert has_page_number(slide), f"slide {i+1}: missing page number"
            assert has_accent_line(slide, spec.accent_color), f"slide {i+1}: missing accent"
        elif kind in ("cover", "divider", "closing"):
            assert not has_page_number(slide), f"slide {i+1}: should NOT have page number"
        for color_used in extract_colors(slide):
            assert color_used in spec.palette, f"slide {i+1}: off-brand color {color_used}"
        assert "Lorem ipsum" not in slide_text(slide)
```
**Why deterministic:** "Looks fine" passes a deck with a wrong-shade gray footer; the script catches it. The script is also the safest place to catch regressions when the brand spec evolves — update the spec, re-run QA across past decks, see what now fails.

## Common Pitfalls
- **Re-deriving the master programmatically when it's available.** The brand's `.pptx` already encodes positions, fonts, palette, and chrome. Programmatically rebuilding from scratch loses fidelity and re-introduces every drift the master was designed to prevent. Use the master as the starting point unless the file is genuinely missing.
- **Inlining chrome at the slide-build call site.** Adding a footer textbox here and a page-number textbox there feels fine for two slides; by slide twenty, three slides have an old copyright string and one is missing the accent line. Always go through the chrome function.
- **Putting brand-specific values in `SKILL.md`.** Hex codes, layout indices, copyright text, master file paths — all belong in the project sibling. SKILL.md drift across projects is the failure mode the split prevents.
- **Setting the fallback font in code.** `font.name = "Calibri"` permanently substitutes the fallback even when the brand font *is* available. Set the brand font; let the fallback happen at render time on machines without it.
- **Page numbers on cover, divider, or closing slides.** Branded decks almost universally exclude these. Encode it as a function-parameter contract (`page_number=None`), not as conditional logic at every call site.
- **Accent-line drift between brand versions.** Brand teams update the bottom-of-slide visual mark periodically (gradient → solid line, color shift, height change). When that happens, the chrome function is the single point of change — but only if chrome was actually centralized.
- **Skipping QA because "the slides looked fine."** The classes of failure that QA catches (off-brand colors, missing chrome on one slide, wrong slide size, lorem-ipsum survivors) are not visible at a glance. The script is cheap; run it before delivery.
- **Treating the brand spec as documentation rather than as code-input.** If the spec is just prose, the spec and the code drift. Keep the spec in machine-readable form where possible (palette as JSON or a typed module the build script imports) so spec changes flow automatically.
- **Mixing python-pptx and pptxgenjs in the same deck.** Pick one for a given build. The two have different defaults around fonts, sizes, and EMU/inch conversions; mixing them per-slide is a debugging tarpit. Choose by environment: python-pptx for Python-stack pipelines and master-template-first builds; pptxgenjs for JS-stack pipelines and runtime-rendered slides.

## Dependencies
- Either python-pptx (Python) or pptxgenjs (JS/TS) for `.pptx` generation. Both are mature; pick by stack.
- A project-side brand spec sibling file (this skill assumes one exists). Without it, the skill collapses to "build a generic deck" — useful but not branded.
- The brand's official slide master `.pptx` if available. Without it, programmatic-fallback is doable but loses fidelity.

## Files in This Skill
- `SKILL.md` — This file (skill documentation and patterns)

Project sibling files (live in the consuming project, not in this directory): typically `<brand>-presentation.md` holding exact hex values, layout indices, master-file path, copyright text, font names, code recipes, and the QA spec the deterministic gate compares against.
