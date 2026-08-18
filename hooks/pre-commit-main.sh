#!/usr/bin/env bash
# PreToolUse hook: production-readiness gate for commits to main.
#
# Fires before any Bash tool call. If the command is a `git commit` targeting
# main, blocks with exit 2 and reminds Claude to run the production-readiness
# pass (.claude/skills/production-readiness/SKILL.md).
#
# Wired up in .claude/settings.json under hooks.PreToolUse with matcher="Bash".
#
# Two-tier escape:
#   - Commit-message trailer (Claude-level, per-commit). Include the line
#     `Prod-Check: done` on its own line in the commit message after running
#     the pass. The hook parses the command string and bypasses. Single-call
#     and trailer-style (like Co-Authored-By) keeps git log --oneline clean.
#   - SKIP_PRODUCTION_READINESS=1 (operator-level, per-session). Must be set
#     in Claude Code's own environment before launch — setting it inside a
#     Bash tool call does NOT propagate to this hook's subprocess.
#
# Any non-Bash tool, non-commit command, or non-main branch exits silently.

set -euo pipefail

input="$(cat)"

if [[ "${SKIP_PRODUCTION_READINESS:-}" == "1" ]]; then
  exit 0
fi

project_root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

export HOOK_INPUT="$input"
export PROJECT_ROOT="$project_root"

decision=$(python3 <<'PYEOF'
import json, os, re, subprocess, sys

try:
    payload = json.loads(os.environ["HOOK_INPUT"])
except Exception:
    print("skip"); sys.exit(0)

if payload.get("tool_name") != "Bash":
    print("skip"); sys.exit(0)

command = payload.get("tool_input", {}).get("command", "")

# Match `git commit` as a standalone command — allow preceding start-of-line,
# whitespace, ; , && , || (common chainers). Avoid false positives like
# `echo "git commit"` by requiring a boundary after `commit`.
if not re.search(r'(^|[\s;]|&&|\|\|)git\s+commit(\s|$)', command):
    print("skip"); sys.exit(0)

# Commit-message trailer sentinel: "Prod-Check: done" on its own line.
# When present, Claude has explicitly run the production-readiness pass.
if re.search(r'^Prod-Check:\s*done\s*$', command, re.MULTILINE):
    print("skip"); sys.exit(0)

try:
    branch = subprocess.check_output(
        ["git", "branch", "--show-current"],
        cwd=os.environ["PROJECT_ROOT"],
        stderr=subprocess.DEVNULL,
    ).decode().strip()
except Exception:
    print("skip"); sys.exit(0)

if branch != "main":
    print("skip"); sys.exit(0)

print("block")
PYEOF
)

if [[ "$decision" != "block" ]]; then
  exit 0
fi

cat >&2 <<'EOF'
Before committing to main: run the production-readiness pass.

Consult .claude/skills/production-readiness/SKILL.md and walk through the tiered findings. For vibe-coded work, the main boundary is the production boundary — this is where theater code survives the longest if not caught.

Expected output:
  - No Blockers (stubs claiming to be real, tautology tests, mock-in-prod, silent-fail handlers, hardcoded live-path responses, comment-coded incompleteness)
  - Acknowledgments either resolved or linked to a ticket

After the pass, retry the commit with a `Prod-Check: done` trailer on its own line in the commit message (placed after the body, alongside or near Co-Authored-By). Single call — no separate touch command needed. Setting SKIP_PRODUCTION_READINESS=1 inside a Bash tool call does NOT work; that env only bypasses when set in Claude Code's own environment before launch.
EOF

exit 2
