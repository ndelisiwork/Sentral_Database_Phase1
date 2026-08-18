#!/usr/bin/env python3
"""PreToolUse hook: read-only Bash guard for the fan-out execution units.

Wired into the ``hooks.PreToolUse`` block of the ``review-lens`` and
``research-domain`` subagent frontmatter (.claude/agents/*.md), matcher "Bash".
It fires before every Bash call those units make and blocks (exit 2) any
command that would mutate the working tree, install software, or open an
outbound shell channel -- turning their "Bash is read-only verification"
instruction from honor-system prose (ADR-005) into an enforced boundary.

Scope and honesty: this is a DENYLIST, not a sandbox. It reliably stops the
obvious and accidental destructive/exfil verbs the security review named (rm,
git push/commit/reset, package installs, curl|wget exfil, redirection to a real
file). A determined caller could still mutate state through an interpreter
(``python -c``, ``node -e``) -- that remains a documented residual risk, not a
closed hole. The point is to remove the easy footgun, not to claim a full jail.
See ADR-005 in memory/decisions.md.

Read-only work (git show/diff/log/status, grep/rg, cat/head/tail, ls/find, wc,
type-checks and test runners) passes through. Redirection to /dev/null and the
2>&1 descriptor dup are allowed so ``cmd 2>/dev/null`` style invocations work.

A pure-Python hook (rather than the repo's usual bash+heredoc) is deliberate:
the denylist regex contains backticks and parens that break a heredoc nested in
$(...). The hook command in frontmatter invokes this file directly.
"""
import json
import re
import sys

# Command tokens that mutate the tree, install software, escalate privilege, or
# open an outbound shell channel. Matched only at a command position (start of
# string or right after a shell separator) so a filename or argument that merely
# contains the word does not trip the guard.
DENY_TOKENS = [
    # tree / filesystem mutation
    "rm", "rmdir", "mv", "cp", "dd", "truncate", "shred", "tee",
    "mkdir", "touch", "ln", "chmod", "chown", "chgrp",
    # git state mutation (read subcommands like show/diff/log/status pass)
    r"git\s+(push|commit|reset|checkout|switch|restore|add|rm|mv|merge|"
    r"rebase|stash|clean|apply|cherry-pick|revert|tag|init|fetch|pull|"
    r"config|remote|gc|prune)",
    # package / software installation
    r"(npm|pnpm|yarn)\s+(i|install|ci|add)", r"pip3?\s+install",
    r"cargo\s+install", r"go\s+(install|get)", r"gem\s+install",
    r"brew\s+(install|uninstall|upgrade)", "apt", "apt-get", "yum", "dnf",
    # outbound network shell channels (sanctioned web access is via the
    # WebFetch / WebSearch tools, not the shell)
    "curl", "wget", "nc", "ncat", "netcat", "scp", "rsync", "ssh", "sftp",
    "ftp", "telnet",
    # privilege / arbitrary exec
    "sudo", "doas", "su",
]

# Start-of-command position: string start, newline, backtick, ; | || & &&, $(
SEP = r"(?:^|[\n;`]|\|\|?|&&?|\$\()\s*"


def reason_to_block(command):
    """Return a short reason string if the command should be blocked, else None."""
    for tok in DENY_TOKENS:
        if re.search(SEP + tok + r"(?:\s|$)", command):
            label = tok.split(r"\s")[0]
            return label
    # Output redirection to a real file. Allow >/dev/null, 2>/dev/null,
    # &>/dev/null and the 2>&1 descriptor dup; block a > or >> to anything else.
    for m in re.finditer(r"(?:&|\d)?>>?\s*([^\s;|&]+)", command):
        target = m.group(1)
        if target == "&1":
            continue
        if target.rstrip("/") in ("/dev/null", "/dev/stderr", "/dev/stdout"):
            continue
        return "redirect>" + target
    return None


BLOCK_MESSAGE = """Blocked: this is a read-only execution unit and the command would mutate \
state or open an outbound channel (matched: {reason}).

You gather and verify context; you do not change the tree. Allowed: git \
show/diff/log/status, grep/rg, cat/head/tail, ls/find, wc, type-checks and test \
runners. Not allowed: writes, moves, deletes, installs, git state changes, \
curl/wget/ssh, or redirection to a real file. For sanctioned web access use the \
WebFetch / WebSearch tools, not the shell. If you genuinely need a mutating step \
to verify a finding, report it as a suggested action for the orchestrator to run \
instead of running it here."""


def main():
    try:
        payload = json.load(sys.stdin)
    except Exception:
        sys.exit(0)  # unparseable input: fail open, don't wedge the unit

    if payload.get("tool_name") != "Bash":
        sys.exit(0)

    command = payload.get("tool_input", {}).get("command", "")
    reason = reason_to_block(command)
    if reason is None:
        sys.exit(0)

    sys.stderr.write(BLOCK_MESSAGE.format(reason=reason) + "\n")
    sys.exit(2)


if __name__ == "__main__":
    main()
