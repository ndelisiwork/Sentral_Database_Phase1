---
name: deployment
description: Get a proof of concept off localhost to a sharable URL fast — tunnel-vs-deploy decision, environment-variable hygiene, DEPLOY.md runbook as standard output, pre-deploy sanity checks, with Tailscale Funnel and Cloudflare (Tunnel + Pages) platform references. Use when sharing a demo, setting up a sharable URL, or writing a deploy runbook. Not for production infrastructure.
---

# Deployment

## When to Use
- When the Deployer agent needs to get a POC off localhost
- When choosing between tunneling and deploying
- When setting up a sharable URL for a demo or persistent proof of concept
- When writing a DEPLOY.md runbook for a project

## Overview
This skill encodes how to get a proof of concept from localhost to a sharable URL, fast. It is not about production infrastructure. It covers the decision framework for choosing a deployment path, the "works on my machine" traps to avoid, and platform-specific guides for the supported deployment targets.

## Key Patterns

### Tunnel vs. Deploy Decision
**Context:** You have something running locally and need someone else to see it.
**Approach:** Default to a tunnel. Only deploy to a platform when the POC needs to persist without your machine running.

| Signal | Tunnel | Deploy |
|--------|--------|--------|
| "Show this to someone in the next meeting" | Yes | |
| "Leave it running for the team this week" | | Yes |
| "Quick feedback from one person" | Yes | |
| "Client needs to review on their own time" | | Yes |
| "Internal demo, I'll be presenting" | Yes | |
| "Needs a stable URL for integration testing" | | Yes |

### Environment Variable Hygiene
**Context:** Any project that will move from local to deployed.
**Approach:** Never hardcode host, port, or URLs. Use environment variables from day one so the switch from local to deployed is a config change, not a code change.
**Example:**
```bash
# .env.local
API_URL=http://localhost:3000
PORT=3000

# .env.deployed
API_URL=https://my-poc.example.com
PORT=8080
```
```javascript
// Good — works everywhere
const API_URL = process.env.API_URL || 'http://localhost:3000';

// Bad — breaks when deployed
const API_URL = 'http://localhost:3000';
```

### DEPLOY.md as Standard Output
**Context:** Every deployment the Deployer agent performs.
**Approach:** Always produce a `DEPLOY.md` in the project root. The developer should be able to redeploy without the agent. The runbook is the deliverable, not just the deployed URL.
**Example:**
```markdown
# Deploy

## Platform
Cloudflare Tunnel — chosen because this is a quick demo of a full-stack app.

## Prerequisites
- Cloudflare account (free tier)
- `cloudflared` CLI installed (`brew install cloudflare/cloudflare/cloudflared`)
- App running locally on port 3000

## Deploy
cloudflared tunnel --url http://localhost:3000

## Tear Down
Ctrl+C the tunnel process. The URL becomes unreachable immediately.

## Known Limitations
- URL changes each time you restart the tunnel (use named tunnels for a stable URL)
- Dies when your machine sleeps or loses connectivity
- Not suitable for persistent access — use Cloudflare Pages for that
```

### Pre-Deploy Sanity Check
**Context:** Before running any deployment command.
**Approach:** Run through the "works on my machine" checklist from the Deployer agent profile. The most common failures are hardcoded localhost URLs, missing env vars, and CORS.

## Common Pitfalls
- **Premature production** — Docker + Nginx + SSL certs for something three people will look at once. Use a tunnel.
- **Tunnel addiction** — Using a tunnel for a POC that needs to stay up for a week. Your laptop will sleep, your WiFi will drop, and the demo will be down when the stakeholder checks it at 10pm.
- **Secret leaks** — Committing `.env` files or hardcoding API keys because "it's just a POC." POCs become products. Habits formed here carry forward.
- **Port conflicts** — Assuming port 3000/8080/5173 is available. Always make the port configurable.
- **Forgotten CORS** — App works perfectly on localhost, shows a blank screen when accessed through a tunnel because the API rejects cross-origin requests from the tunnel domain.
- **No teardown instructions** — Setting up a tunnel or deploy and then forgetting how to undo it. Every DEPLOY.md needs a teardown section.

## Platform References
- `tailscale.md` — Tailscale Funnel for quick demos within a Tailscale network or publicly
- `cloudflare.md` — Cloudflare Tunnel for quick demos, Cloudflare Pages for persistent static deploys

## Files in This Skill
- `SKILL.md` — This file (skill documentation and patterns)
- `tailscale.md` — Tailscale Funnel platform reference
- `cloudflare.md` — Cloudflare Tunnel and Pages platform reference
