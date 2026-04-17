# 5 Rivers Lab — Kubernetes Training site

Hands-on 8-week CKA curriculum, rendered as a static MkDocs Material site and
packaged to run as a single Nginx container.

**Live:** https://k8.5riverslab.io (behind 5RL SSO)

---

## What's in this repo

```
kubernetes-training-site/
├── mkdocs.yml                   # Site config (Material theme, nav, plugins)
├── overrides/                   # Small theme tweaks
│   └── main.html
├── docs/                        # All site content
│   ├── index.md                 # Homepage (hero, course modules)
│   ├── getting-started.md
│   ├── dashboard.md             # Progress tracker (localStorage)
│   ├── setup/unraid-k3s.md      # Week 0 — K3s-in-Docker
│   ├── week-01/ ... week-08/    # Lab / Exercises / Solutions per week
│   ├── reference/               # kubectl cheat sheet, YAML templates, CKA tips
│   ├── print/index.md           # Single printable cheat-sheet page
│   ├── assets/                  # Logo + favicon (SVG)
│   ├── stylesheets/extra.css    # Training-course UI
│   └── javascripts/progress.js  # Dashboard progress tracker
├── Dockerfile                   # Multi-stage: mkdocs build + nginx serve
├── docker-compose.yml           # Local dev (builds from source, binds :8088)
├── deploy/
│   └── 5rl-stack.compose.yml    # Production compose for the 5RL Unraid stack
├── .github/workflows/
│   └── build-and-publish.yml    # CI: build + push to GHCR on push to main
├── build.sh                     # Optional: build static site without docker-compose
└── README.md
```

---

## Deployment overview

```
┌──────────────────────┐     push to main     ┌──────────────────────────┐
│  Edit docs/ locally  │ ───────────────────▶ │  GitHub Actions          │
│  Open PR / merge     │                      │  build + publish image   │
└──────────────────────┘                      │  ghcr.io/5riverslab/     │
                                              │   kubernetes-training-   │
                                              │   site:latest            │
                                              └────────────┬─────────────┘
                                                           │ docker pull
                                                           ▼
                                              ┌──────────────────────────┐
                                              │  Unraid (5RL stack)      │
                                              │  Traefik → VoidAuth SSO  │
                                              │  → k8-training container │
                                              └────────────┬─────────────┘
                                                           ▼
                                               https://k8.5riverslab.io
```

No local builds on Unraid. Everything goes through CI.

---

## Local development

```bash
# Rebuild from source and serve on http://localhost:8088
docker compose up -d --build

# Or live-reload authoring (no container, no rebuild)
docker run --rm -p 8000:8000 -v "$PWD":/docs squidfunk/mkdocs-material:latest
# then open http://localhost:8000
```

Or without Docker:

```bash
pip install mkdocs==1.6.1 mkdocs-material==9.5.49 pymdown-extensions==10.14
mkdocs serve
```

---

## Production deploy (one-time setup)

This repo ships the prod compose at `deploy/5rl-stack.compose.yml`. On the
Unraid host it lives at `/mnt/user/appdata/5riverslabs/docker-compose.k8-training.yml`
alongside the rest of the 5RL stack (`docker-compose.infra.yml`, etc.).

**Infrastructure expected on the host:**

- Traefik (`5rl-traefik`) with the `web` and `internal` networks created
- VoidAuth (`5rl-voidauth`) with the `voidauth-forwardauth@docker` middleware
- Cloudflare Tunnel (`5rl-cloudflared`) with a public hostname
  `k8.5riverslab.io` → `http://5rl-traefik:80`

**Deploy / refresh from the host:**

```bash
cd /mnt/user/appdata/5riverslabs

# Pull the latest image from GHCR
docker compose \
  -f docker-compose.infra.yml \
  -f docker-compose.k8-training.yml \
  pull k8-training-site

# Recreate the container with the new image
docker compose \
  -f docker-compose.infra.yml \
  -f docker-compose.k8-training.yml \
  up -d k8-training-site
```

`pull_policy: always` on the service means `up -d` will also pick up a newer
`:latest` on each invocation.

---

## Update workflow

1. Edit anything under `docs/`
2. `git commit` + `git push` (or open a PR and merge)
3. GitHub Actions builds a new image tagged `latest` + `sha-<shortsha>` and
   pushes to `ghcr.io/5riverslab/kubernetes-training-site`
4. On Unraid, run the pull + up -d commands above (or wire a webhook / cron)

---

## Notes

- The progress tracker on the **Dashboard** is 100% client-side (`localStorage`).
  Nothing is sent to a server. Clearing browser data resets progress.
- `--strict` is on in the container build: broken internal links will fail the
  build in CI. That's deliberate — catches typos before you deploy.
- Nginx serves with long-cache on static assets, no-cache on HTML, gzip on, and
  a `/healthz` endpoint for Docker's built-in healthcheck.

---

## Troubleshooting

**CI build fails with "broken link" or "page not found".**
`mkdocs build --strict` caught a bad internal reference. The error names the
file and the bad reference. Fix and re-push.

**Container pulls but site 502s behind Traefik.**
From the Unraid host:
```bash
docker exec 5rl-traefik wget -qO- http://5rl-k8-training-site/healthz
```
Should return `ok`. If not, the container isn't on the `web` network — check
`docker inspect 5rl-k8-training-site --format '{{range $k,$v := .NetworkSettings.Networks}}{{$k}} {{end}}'`.

**Page loads but SSO never challenges.**
Check that the Traefik router labels include
`voidauth-forwardauth@docker` as a middleware, and that VoidAuth (`5rl-voidauth`)
is running and reachable from Traefik.

**Dashboard hero looks plain.**
Confirm `extra_css: [stylesheets/extra.css]` is still in `mkdocs.yml`. CI's
`--strict` doesn't catch missing CSS, only broken links.
