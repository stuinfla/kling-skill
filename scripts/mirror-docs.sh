#!/usr/bin/env bash
# Mirror Kling's complete official API docs (markdown) into references/api-docs/.
# Kling publishes every doc page as raw markdown (their 2026-07 upgrade) indexed at llms.txt —
# so the knowledge base is fetched fresh, never redistributed, never stale.
set -euo pipefail
DEST="$(dirname "$0")/../references/api-docs"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 Chrome/126.0 Safari/537.36"
mkdir -p "$DEST"
curl -sf -A "$UA" https://kling.ai/document-api/llms.txt -o "$DEST/llms.txt"
OK=0; FAIL=0
for url in $(grep -oE 'https://kling.ai/document-api/[^)]+\.md' "$DEST/llms.txt" | sort -u); do
  rel="${url#https://kling.ai/document-api/}"
  mkdir -p "$DEST/$(dirname "$rel")"
  if curl -sf -A "$UA" "$url" -o "$DEST/$rel"; then OK=$((OK+1)); else FAIL=$((FAIL+1)); echo "FAILED: $url" >&2; fi
  sleep 0.25
done
echo "mirrored OK=$OK FAIL=$FAIL -> $DEST"
