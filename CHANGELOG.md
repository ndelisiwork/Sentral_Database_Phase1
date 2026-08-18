# Changelog

All notable changes to this accelerator are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/). Versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **Native fan-out execution units for the Reviewer and Researcher phases.** Added `.claude/agents/review-lens.md` (reviews a changeset through one assigned lens — correctness / security / brand / production-readiness) and `.claude/agents/research-domain.md` (investigates one domain — codebase / external / prior-memory). Both are thin, read-only, parameterized-per-call native subagents, with `description` fields scoped to discourage auto-delegation. The Reviewer and Researcher profiles in `agents/` remain the doctrine (how the role thinks) and now carry a "Parallel Execution" section telling the phase to spawn its unit in parallel and synthesize the results. The sequential spine (Planner → Architect → Implementer → Tester, plus Debugger/Versioner/Deployer) stays inline by design — isolated subagent contexts would break forward handoffs. Debugger and Brand Expert are noted as candidate follow-on units. `agents/index.md` Execution Patterns updated with the doctrine-vs-execution-unit split; the model-version note de-pinned (was "Opus 4.7").

### Changed
- **Skills are now native Claude Code skills.** Moved the five skills from `skills/` to `.claude/skills/<name>/SKILL.md` and added YAML frontmatter (`name` + `description`) to each, so Claude Code auto-surfaces the relevant skill by `description` rather than relying on an agent remembering to read the registry. `skills/index.md` became `.claude/skills/README.md` (roster + authoring guide, rewritten for the native model); `skills/_template.md` moved to `.claude/skills/_template.md` and now models the required frontmatter. Updated all operative references (CLAUDE.md, agent profiles, hooks, README, bootstrap, memory pointers). Deliberate agent consultation is unchanged — auto-discovery is additive. Historical records (prior changelog entries, engagement journals, ADR log) left as point-in-time.

## [0.1.2] - 2026-04-07

### Added
- **Deployer agent** — explicit-invocation agent for getting POCs off localhost. Includes tunnel-vs-deploy decision framework, "works on my machine" checklist, and DEPLOY.md runbook as standard output. Runs only when the human asks, not as part of the default pipeline.
- **Deployment skill** (`skills/deployment/`) with platform references for Tailscale Funnel and Cloudflare (Tunnel + Pages). Each platform file includes quick start, gotchas, teardown, and DEPLOY.md templates.
- **Explicit-Invocation Agents** section in agent index, grouping Deployer and Versioner as agents that only run on human request.

## [0.1.1] - 2026-04-07

### Added
- **Brand Expert agent** — captures brand standards from multiple sources (PDFs, images, URLs, code, prose), reconciles conflicts across sources, and synthesizes a canonical brand guide with codified design tokens. Reviews UI code for brand alignment with violation/drift/opportunity findings.
- **Brand-guide skill** (`skills/brand-guide/`) with five key patterns: design tokens as single source of truth, semantic token naming, brand voice checklist, multi-source reconciliation matrix, and accessibility-first brand colors.
- **Brand capture template** (`skills/brand-guide/brand-capture.md`) — structured template for capturing color palette, typography, spacing, voice/tone, imagery, motion, component patterns, and conflict resolution. Includes contrast compliance and sign-off sections.
- **Three new proven patterns** in memory: design tokens as SSOT, brand voice checklist for microcopy, multi-source brand reconciliation.
- **Three new antipatterns** in memory: hardcoded hex soup, brand drift by accumulation, silently resolving brand conflicts.
- **ADR-001** — documents the decision to keep consulting-specific agents in a separate repo bootstrapped from french-toast, preserving the template's domain-agnostic nature.
- **STARTUP.md** — portable handoff document for bootstrapping a consulting platform from this template, capturing architecture, agent roster, data model, and key design decisions.
- **Brand-sensitive pipeline** in agent index for features like onboarding, marketing, and email templates that warrant brand review.

## [0.1.0] - 2026-04-06

Initial release of the french-toast development accelerator.

### Added
- **Agent system** with six specialized agents: Planner, Architect, Implementer, Reviewer, Tester, Refactorer — plus a template for creating new ones
- **Planner agent** that translates human intent into scoped increments with testable acceptance criteria, sitting upstream of both Architect and Tester
- **Tester hardening** against tautological tests — tests must be written from Planner acceptance criteria, not from reading implementation code
- **Memory system** with `patterns.md`, `antipatterns.md`, `decisions.md`, retrospective template, and project retrospectives directory
- **First antipattern** documented: "Tautological Tests (The 1=1 Problem)"
- **Skills framework** with template and index (empty, ready for project-specific skills)
- **Hooks** for pre-commit checklist and post-task retrospective prompts
- **Bootstrap guide** for starting new projects from the template
- **CLAUDE.md.template** with project status tracking and scope management
- **Contributing guide** for promoting project learnings back to the upstream accelerator
- **Quality gut-check** ("Would a staff engineer approve this?") in Implementer agent and pre-commit hook
- **Plan-breaking guidance** in Implementer agent for when the Architect's design doesn't survive implementation
- **Session-level task tracking** convention with `tasks/todo.md` and `tasks/scratch-lessons.md`
- Configured as a GitHub template repository
