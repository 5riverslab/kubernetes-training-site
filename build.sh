#!/usr/bin/env bash
# 5 Rivers Lab — build the static site with a throwaway Python container.
# Produces ./site/ ready for any static host (or just upload it somewhere).
# Runs mkdocs in strict mode so broken links / missing files fail the build.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

echo "==> Building MkDocs site in a python:3.12-slim container"
docker run --rm \
  -v "$HERE":/work \
  -w /work \
  python:3.12-slim bash -c '
    set -e
    pip install --quiet --no-cache-dir \
      mkdocs==1.6.1 mkdocs-material==9.5.49 pymdown-extensions==10.14
    mkdocs build --clean --strict --site-dir /work/site
  '

echo ""
echo "==> Done. Static site is in ./site/"
echo "    Preview locally:   docker run --rm -p 8088:80 -v \"$HERE/site\":/usr/share/nginx/html nginx:1.27-alpine"
echo "    Or build + run:    docker compose up -d --build"
