# Platform: Cloudflare

Cloudflare offers two deployment paths relevant to POCs: **Tunnel** (quick, ephemeral or named) and **Pages** (persistent, static/JAMstack). This reference covers both.

---

## Cloudflare Tunnel

### When to Use
- Quick demo of any stack (static, full-stack, API)
- No Tailscale on the machine or team
- Need a public URL with zero DNS or cert configuration
- Short-lived or semi-persistent (named tunnels can persist)

### When NOT to Use
- Static site that needs to stay up indefinitely — use Cloudflare Pages instead
- You need a custom domain for the POC — possible with named tunnels, but adds setup time

### Prerequisites
- `cloudflared` CLI installed (`brew install cloudflare/cloudflare/cloudflared` on macOS)
- App running locally on a known port
- For named tunnels: a Cloudflare account (free tier is fine)

### Quick Start — Ephemeral Tunnel (fastest)
```bash
# No account needed. Generates a random public URL.
cloudflared tunnel --url http://localhost:3000

# Output:
# +-----------------------------------------------------------+
# | Your quick Tunnel has been created! Visit it at:           |
# | https://random-words-here.trycloudflare.com               |
# +-----------------------------------------------------------+
```
That's it. Share the URL. HTTPS is automatic. Ctrl+C to tear down.

### Named Tunnel (stable URL, semi-persistent)
```bash
# One-time setup: authenticate
cloudflared tunnel login

# Create a named tunnel
cloudflared tunnel create my-poc

# Run it
cloudflared tunnel run --url http://localhost:3000 my-poc

# The URL is stable across restarts (same tunnel name = same route)
```

### Common Gotchas

#### Ephemeral URLs change every time
Each `cloudflared tunnel --url` invocation generates a new random URL. If you need the same URL across restarts, use a named tunnel.

#### WebSocket support requires no extra config
Cloudflare Tunnel passes WebSocket traffic through automatically. No special flags needed.

#### Large request bodies may timeout
Default tunnel timeout is 30 seconds. For file uploads or long-running requests, increase it:
```bash
cloudflared tunnel --url http://localhost:3000 --proxy-connect-timeout 120s
```

#### Still needs your machine running
Like Tailscale, the tunnel dies when your machine sleeps or `cloudflared` stops. For persistent hosting, use Pages or run `cloudflared` as a system service.

#### CORS with tunnels
Your app sees requests coming from the tunnel domain, not localhost. If your API has CORS restrictions, add the tunnel domain to allowed origins — or use a wildcard for POC purposes:
```javascript
// POC-only — don't ship this
app.use(cors({ origin: true }));
```

### Teardown
```bash
# Ephemeral: Ctrl+C

# Named tunnel:
cloudflared tunnel delete my-poc
```

---

## Cloudflare Pages

### When to Use
- Static site, SPA, or JAMstack that needs to stay up without your machine
- Persistent POC for days or weeks
- You want automatic deploys from a git repo (optional)
- Free tier covers most POC needs

### When NOT to Use
- Full-stack app with a backend server — Pages is static only (use Tunnel or Workers for the backend)
- You need the deploy in the next 2 minutes — a tunnel is faster for the first deploy

### Prerequisites
- Cloudflare account (free tier)
- Project builds to a static output directory (e.g., `dist/`, `build/`, `out/`)
- `wrangler` CLI installed (`npm install -g wrangler`) or use the Cloudflare dashboard

### Quick Start — CLI Deploy
```bash
# Login
wrangler login

# Deploy from a build directory
wrangler pages deploy ./dist --project-name my-poc

# Output:
# ✨ Deployment complete! https://my-poc.pages.dev
```

### Quick Start — Git Integration
1. Push your repo to GitHub or GitLab
2. In the Cloudflare dashboard → Pages → Create a project → Connect to Git
3. Set the build command (e.g., `npm run build`) and output directory (e.g., `dist`)
4. Every push to main auto-deploys

### Common Gotchas

#### SPA routing needs a `_redirects` file
If your SPA uses client-side routing (React Router, Vue Router, etc.), create a `_redirects` file in your output directory:
```
/* /index.html 200
```
Without this, direct links to routes like `/dashboard` return 404.

#### Environment variables at build time
Pages injects env vars at build time, not runtime. Set them in the dashboard under Settings → Environment Variables, or in `wrangler.toml`:
```toml
[vars]
API_URL = "https://my-api.example.com"
```

#### Preview deployments
Every branch push generates a preview URL (`<branch>.my-poc.pages.dev`). Useful for sharing work-in-progress without touching the main deploy.

### Teardown
```bash
# Delete via CLI
wrangler pages project delete my-poc

# Or delete in the Cloudflare dashboard → Pages → project → Settings → Delete
```

---

## Decision: Tunnel vs. Pages

| Question | Tunnel | Pages |
|----------|--------|-------|
| Do I need it up in 2 minutes? | Yes | Not ideal |
| Does it need a backend/server? | Yes | No (static only) |
| Should it survive my laptop sleeping? | No (unless system service) | Yes |
| Is it a static site or SPA? | Overkill | Perfect fit |
| Do I need auto-deploy from git? | No | Yes |
| Free without an account? | Yes (ephemeral) | No (need account) |

## DEPLOY.md Template — Tunnel
```markdown
# Deploy

## Platform
Cloudflare Tunnel (ephemeral) — quick demo, public URL.

## Prerequisites
- `cloudflared` installed (`brew install cloudflare/cloudflare/cloudflared`)
- App running locally on port PORT

## Deploy
cloudflared tunnel --url http://localhost:PORT

## Tear Down
Ctrl+C

## Limitations
- URL changes each restart (use named tunnel for stability)
- Dies when machine sleeps
```

## DEPLOY.md Template — Pages
```markdown
# Deploy

## Platform
Cloudflare Pages — persistent static deploy.

## Prerequisites
- Cloudflare account
- `wrangler` installed (`npm install -g wrangler`)
- Project builds to OUTPUT_DIR

## Build
npm run build

## Deploy
wrangler pages deploy ./OUTPUT_DIR --project-name PROJECT_NAME

## Access
https://PROJECT_NAME.pages.dev

## Tear Down
wrangler pages project delete PROJECT_NAME

## Limitations
- Static only — no server-side code (use Workers or Tunnel for APIs)
- Env vars are build-time, not runtime
```
