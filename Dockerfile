# syntax=docker/dockerfile:1.7
#
# 5 Rivers Lab — Kubernetes Training site
# Two-stage build:
#   1) python + mkdocs-material → render ./docs to /site
#   2) nginx:alpine → serve /site on :80
#
# Build & run:
#   docker build -t k8-5riverslab-site:latest .
#   docker run --rm -p 8080:80 k8-5riverslab-site:latest
# then open http://localhost:8080

# ---------- Stage 1: build ----------
FROM python:3.12-slim AS build

WORKDIR /build

# Install MkDocs Material + the plugins/extensions used by mkdocs.yml.
# Pinning keeps rebuilds deterministic across your Unraid rebuilds.
RUN pip install --no-cache-dir \
      "mkdocs==1.6.1" \
      "mkdocs-material==9.5.49" \
      "pymdown-extensions==10.14"

# Copy only what mkdocs needs, keeps image small
COPY mkdocs.yml /build/mkdocs.yml
COPY overrides  /build/overrides
COPY docs       /build/docs

RUN mkdocs build --clean --strict --site-dir /site

# ---------- Stage 2: serve ----------
FROM nginx:1.27-alpine AS runtime

# Sane defaults: gzip on, long cache for assets, no cache for HTML
COPY <<'EOF' /etc/nginx/conf.d/default.conf
server {
  listen 80 default_server;
  listen [::]:80 default_server;
  server_name _;

  root /usr/share/nginx/html;
  index index.html;

  # Gzip
  gzip on;
  gzip_vary on;
  gzip_min_length 256;
  gzip_types text/plain text/css application/javascript application/json
             image/svg+xml application/xml text/xml font/woff font/woff2;

  # Long cache for versioned static assets
  location ~* \.(?:css|js|svg|png|jpg|jpeg|gif|ico|woff2?|ttf|eot)$ {
    expires 30d;
    access_log off;
    add_header Cache-Control "public, max-age=2592000, immutable";
  }

  # HTML should never be cached (so updates are visible immediately)
  location ~* \.html$ {
    add_header Cache-Control "no-cache, no-store, must-revalidate";
    expires off;
  }

  # Friendly URLs: if /foo doesn't exist, try /foo/index.html
  location / {
    try_files $uri $uri/ $uri/index.html =404;
  }

  # Minimal security headers (tweak as needed behind your reverse proxy)
  add_header X-Content-Type-Options nosniff;
  add_header Referrer-Policy strict-origin-when-cross-origin;
  add_header X-Frame-Options SAMEORIGIN;

  # Health check endpoint for Unraid / Cloudflare
  location = /healthz {
    access_log off;
    add_header Content-Type text/plain;
    return 200 "ok\n";
  }
}
EOF

COPY --from=build /site /usr/share/nginx/html

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost/healthz || exit 1

CMD ["nginx", "-g", "daemon off;"]
