#!/usr/bin/env bash
# One-shot setup: official Kling skill + this repo's operator layer + a fresh doc mirror.
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
echo "1/3 installing the OFFICIAL Kling skill (from Kling's own registry)…"
npx skills add klingai-dev/klingai --yes || echo "   (install via https://clawhub.ai/klingai-dev/klingai if npx skills is unavailable)"
echo "2/3 placing the operator guide where the skill expects it…"
mkdir -p "$HOME/.claude/docs" "$HOME/.claude/skills/klingai/references"
cp "$HERE/KLING-OPERATOR-GUIDE.md" "$HOME/.claude/docs/"
cp "$HERE/references/API-CHEATSHEET.md" "$HOME/.claude/skills/klingai/references/" 2>/dev/null || true
echo "3/3 mirroring the current official docs (74+ pages of markdown)…"
"$HERE/scripts/mirror-docs.sh"
cp -R "$HERE/references/api-docs" "$HOME/.claude/skills/klingai/references/" 2>/dev/null || true
echo "Done. Read ~/.claude/docs/KLING-OPERATOR-GUIDE.md §0 BEFORE your first paid generation."
