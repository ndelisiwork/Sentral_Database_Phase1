# Platform: Tailscale Funnel

## When to Use
- You're already on a Tailscale network (or the team is)
- You need a sharable URL in under 2 minutes
- Quick demo, short-lived, you'll be presenting live
- You want HTTPS with zero configuration

## When NOT to Use
- The viewer isn't on your tailnet and you haven't enabled Funnel (Funnel makes it public, but requires Tailscale on your machine)
- The POC needs to stay up without your machine running
- You need a stable, memorable URL for repeated access

## Prerequisites
- Tailscale installed and authenticated (`tailscale status` should show your node)
- Tailscale Funnel enabled on your tailnet (admin console → DNS → Enable Funnel)
- App running locally on a known port

## Quick Start

### Serve to your tailnet only (private)
```bash
# Expose local port 3000 to your tailnet
tailscale serve 3000

# Your app is now at https://<your-machine-name>.<tailnet>.ts.net/
# Only devices on your tailnet can access it
```

### Funnel to the public internet
```bash
# Expose local port 3000 to the public internet
tailscale funnel 3000

# Your app is now at https://<your-machine-name>.<tailnet>.ts.net/
# Anyone with the URL can access it — no Tailscale needed on their end
```

### Serve a specific path
```bash
# Expose local port 3000 at a specific path
tailscale serve --set-path /demo 3000

# Accessible at https://<your-machine-name>.<tailnet>.ts.net/demo
```

## Common Gotchas

### Funnel must be enabled at the admin level
Funnel is off by default. A tailnet admin needs to enable it in the admin console under DNS settings. Without this, `tailscale funnel` will fail with a permissions error.

### HTTPS is automatic but the cert takes a moment
Tailscale provisions a Let's Encrypt cert for your node. On first use, there may be a few seconds of delay. Subsequent uses are instant.

### Your app must listen on the right interface
If your app binds to `127.0.0.1` only, Tailscale Serve can still proxy to it (it connects locally). But if your app binds to a specific non-localhost IP, make sure it's accessible.

### Funnel URLs are tied to your machine name
The URL is `https://<machine-name>.<tailnet>.ts.net`. If you rename your machine in Tailscale, the URL changes. For short-lived demos this doesn't matter.

### Dies with your machine
If your laptop sleeps, disconnects, or Tailscale stops, the URL goes dead. This is by design — Funnel is for live demos, not persistent hosting.

## Teardown
```bash
# Stop serving
tailscale serve off

# Stop funnel
tailscale funnel off
```

## DEPLOY.md Template
```markdown
# Deploy

## Platform
Tailscale Funnel — quick demo, accessible via public URL.

## Prerequisites
- Tailscale installed and running
- Funnel enabled on tailnet (admin console → DNS)
- App running locally on port PORT

## Deploy
tailscale funnel PORT

## Access
https://MACHINE.TAILNET.ts.net/

## Tear Down
tailscale funnel off

## Limitations
- Dies when machine sleeps or Tailscale disconnects
- URL tied to machine name
- Not for persistent access
```
