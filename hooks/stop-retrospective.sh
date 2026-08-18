#!/usr/bin/env bash
# Stop hook: post-task retrospective enforcement + engagement journal nudge.
#
# Fires at the end of Claude's response. If code changed during the session,
# blocks the stop and reminds Claude to walk through hooks/post-task.md before
# closing out. Additionally: if a journal exists in context/engagements/ and
# wasn't touched this session, nudges Claude to update it. If nothing changed,
# exits silently.
#
# Wired up in .claude/settings.json under hooks.Stop.
#
# Escape hatches:
#   - SKIP_RETROSPECTIVE=1 (operator-level, per-session). Must be set in Claude
#     Code's own environment before launch. Setting it inline during a turn
#     (e.g., FOO=1 bash -c "...") does NOT propagate to this hook's subprocess.
#   - The hook self-disables once per turn via stop_hook_active to prevent
#     infinite loops. Note: this also means a persistent "ignore and stop"
#     pattern can bypass the reminder — the hook can remind, not fully enforce.

set -euo pipefail

input="$(cat)"

if [[ "${SKIP_RETROSPECTIVE:-}" == "1" ]]; then
  exit 0
fi

# Claude Code sets stop_hook_active=true when a prior Stop hook has already
# fired in this turn. Exiting 0 here prevents infinite loops.
if echo "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

project_root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$project_root"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

status="$(git status --porcelain 2>/dev/null || true)"
if [[ -z "$status" ]]; then
  exit 0
fi

# Build the reminder message. The retrospective reminder always fires when
# uncommitted changes are present. The journal nudge is appended only when a
# journal exists but wasn't touched this session.
{
  cat <<'EOF'
Before ending this session: run the post-task retrospective in hooks/post-task.md.

Uncommitted changes were detected — this session did meaningful work. Walk through the Quick Capture questions and update memory/patterns.md, memory/antipatterns.md, memory/decisions.md, or the relevant agent/skill files if anything non-obvious was learned.
EOF

  journal_dir="context/engagements"
  if [[ -d "$journal_dir" ]]; then
    # Find journal files, excluding the index.
    journals="$(find "$journal_dir" -maxdepth 1 -type f -name '*.md' ! -name 'index.md' 2>/dev/null || true)"
    if [[ -n "$journals" ]]; then
      touched=0
      while IFS= read -r journal; do
        [[ -z "$journal" ]] && continue
        if echo "$status" | grep -qF -- "$journal"; then
          touched=1
          break
        fi
      done <<< "$journals"
      if [[ "$touched" -eq 0 ]]; then
        cat <<'EOF'

The engagement journal in context/engagements/ exists but wasn't updated this session. If anything happened that's worth a future operator knowing — a skill that helped or hurt, a pattern that surfaced, friction encountered — append a short note to the active engagement's <key>.md file. Short entries beat polished ones; the journal is the live trace, the retrospective consolidates later.
EOF
      fi
    fi
  fi

  cat <<'EOF'

If this session genuinely doesn't warrant a retrospective (exploratory chat, trivial edit, doc-only change), say so explicitly and proceed. To disable for a session, set SKIP_RETROSPECTIVE=1 in the environment.
EOF
} >&2

exit 2
