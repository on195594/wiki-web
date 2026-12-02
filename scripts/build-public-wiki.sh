#!/usr/bin/env bash
# Intended for a disposable Cloudflare/CI checkout. Never deploy or push here.
set -euo pipefail
wiki="$(mktemp -d)"
trap 'rm -rf -- "$wiki"' EXIT
export GIT_TERMINAL_PROMPT=0
git clone --quiet --depth=1 --single-branch --branch main https://github.com/on195594/wiki.git "$wiki"
for file in index.md SCHEMA.md _meta/topic-index.md; do
  test -s "$wiki/$file" || { echo "Missing required Wiki file: $file" >&2; exit 1; }
done
sha="$(git -C "$wiki" rev-parse HEAD)"
echo "[build:wiki] Source: on195594/wiki@$sha"
WIKI_ROOT="$wiki" npm run build:site
printf '{"wiki":"%s","web":"%s"}\n' "$sha" "$(git rev-parse HEAD)" > dist/wiki-version.json
