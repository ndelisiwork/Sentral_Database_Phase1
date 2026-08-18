---
name: expert-interview
description: Interview a domain SME and translate their mental model into an advisor profile — consult prior interviews first, interview from the role-template spine, capture-in-voice then translate (two-pass), anchor red flags to real loss events, promote conservatively after SME confirmation. Use when an engagement needs a role × industry perspective not yet in advisors/, or to sharpen a thin advisor profile.
---

# Expert Interview

## When to Use

- The Researcher hits an archetype gap during briefing — the engagement needs a perspective (role × industry combo) not in [advisors/roles/](../../../advisors/roles/) or [advisors/industries/](../../../advisors/industries/).
- A domain SME is on the engagement and the operator wants their mental model captured permanently rather than relying on session-specific Q&A.
- An existing advisor profile feels thin or wrong for the current engagement and an SME could sharpen it.

## Overview

Encodes how to interview a domain expert and translate their mental model into the [advisors/](../../../advisors/) structure — without putting the operator's voice in the SME's mouth. Output is a raw interview record in [context/interviews/](../../../context/interviews/) that can be reviewed, sat on, confirmed by the SME, then promoted to a live advisor profile.

**NOT in scope:** client-research or product-discovery interviews (different shape, different goals); ad-hoc Q&A with the operator's own existing knowledge (no SME present); interviews that don't intend to produce a durable advisor profile.

## Key Patterns

### Consult prior interviews before drafting questions

**Context:** Starting a new SME interview, after deciding the role × industry combo and before opening the question set.
**Approach:** Scan [context/interviews/index.md](../../../context/interviews/index.md). Read any prior interviews that match this role, an adjacent industry, or a comparable engagement type. For each match, note what produced thin answers and what unlocked depth — those signals adjust your questions *before* you're in the room.

If the index is empty, missing, or has no relevant matches (expected for the first few interviews after the surface ships, or in a freshly bootstrapped project that hasn't ported the directory yet), proceed with the question set as-is — this interview becomes resource material for future ones. The skill is graceful about the cold-start case; don't let an empty index block the interview.

### Interview from the role-template structure, not from a blank page

**Context:** Starting an SME interview to produce an advisor profile.
**Approach:** [advisors/_role-template.md](../../../advisors/_role-template.md) is already opinionated about what matters in an advisor (perspective, what they own, how they think, how they challenge, questions they always ask, red flags, known failure modes). Use those sections as the interview's spine. Don't ask "tell me about your work" — ask the role-template's structural questions in the SME's domain.

**Example mapping (template section → SME prompt):**
- *Perspective:* "What do you care about most when [domain situation] is happening? What's the lens you bring that other people in the room tend to miss?"
- *What You Own:* "What outcomes or metrics do you feel personally accountable for? What goes wrong on your watch if these aren't right?"
- *How You Think:* "What's a mental model you use that took years to develop? What do you optimize for in tradeoff situations? What do you watch for that others miss?"
- *How You Challenge:* "Walk me through the last time you pushed back on something. What was the assumption you tested? What does 'bad' look like from where you sit?"
- *Questions You Always Ask:* "When you're brought into a new initiative, what are the first questions you ask? What questions do other functions tend to skip that you backstop?"
- *Red Flags:* "What signals tell you something is going wrong before others see it? What's an early warning you've learned to take seriously?"
- *Known Failure Modes:* "What's a common blind spot of people in your role? What's a tendency you've had to self-regulate over your career?"

### Capture in their voice first, translate second

**Context:** Recording the interview output.
**Approach:** Raw notes get the SME's actual words, paraphrased lightly. Mapping into the role-template happens as a second pass — never directly during the interview. The two-pass shape matters: live translation tempts the operator to skip nuance for fit, and once translated, the SME's voice is gone. The [context/interviews/_template.md](../../../context/interviews/_template.md) layout has a "Raw Notes" section above the template-mapping section for exactly this reason.

### Always anchor each section in a real loss event the SME witnessed

**Context:** Filling the *Red Flags*, *Known Failure Modes*, and *How You Challenge* sections.
**Approach:** Generic best-practice answers ("watch out for poor planning") produce decorative profiles. Force every red flag and challenge prompt to trace to a specific event the SME has personally seen go wrong. *"What was the last engagement where this red flag fired and you wished you'd caught it earlier?"* is the unlock. If the SME can't name one, the red flag isn't yet in their muscle.

### One interview per role × industry combo, not one universal profile

**Context:** Deciding what the interview produces.
**Approach:** A healthcare CFO thinks differently than a finance CFO. The accelerator's advisor system already composes role + industry at consultation time (see [advisors/index.md](../../../advisors/index.md)). Interview output is industry-tagged in the file metadata; if the SME's perspective generalizes across industries, that earns its way into the role profile only after a second SME from a different industry confirms.

### Promote conservatively

**Context:** Moving from raw interview to a live profile in `advisors/roles/`.
**Approach:** Three steps, in order: (1) operator drafts the role-template mapping from raw notes, (2) operator sits on the draft for at least one engagement cycle, (3) SME confirms the draft would represent them faithfully. *Then* promote to [advisors/roles/](../../../advisors/roles/) and create the matching memory shell at `advisors/memory/roles/<role>.md`. The interview file stays in [context/interviews/](../../../context/interviews/) as the durable record.

## Common Pitfalls

- **Asking for "best practices" instead of "what actually broke last time."** Best-practice answers are generic and signal-poor. Loss-event answers are specific and load-bearing.
- **Producing a profile from a single interview.** N=1 advisor profiles encode one person's blind spots as if they were the role's truths. Either triangulate with a second SME or mark the profile's provenance ("v1, single-source from <date>; revise on second SME confirmation").
- **Skipping the SME-confirmation step before promotion.** Easy to misrepresent someone's mental model when translating to template form. Hard to walk back once committed to `advisors/roles/`. Confirm before promotion, not after.
- **Live translation during the interview.** Tempting because it feels efficient. It silently strips nuance. Two-pass capture (raw → mapped) is the discipline.

## Dependencies

- [advisors/_role-template.md](../../../advisors/_role-template.md) is the target shape.
- [context/interviews/_template.md](../../../context/interviews/_template.md) is the output layout. Copy it for each new interview.
- [advisors/index.md](../../../advisors/index.md) for the role+industry composition model that the interview output feeds into.

## Files in This Skill

- `SKILL.md` — This file (interview workflow, question set, mapping rules, promotion discipline).
