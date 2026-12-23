#!/usr/bin/env bash
# SessionStart: gives Claude the current status and the project memory.
# Runs at session start and after each /compact. Whatever goes to stdout enters the context.
set -u
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

entrada=$(cat 2>/dev/null || true)
origem=$(printf '%s' "$entrada" | sed -n 's/.*"source"[[:space:]]*:[[:space:]]*"\([a-z]*\)".*/\1/p')

echo "## Bit a Bit context (SessionStart hook: ${origem:-startup})"
if [ "${origem:-}" = "compact" ]; then
  echo "The context was just compacted. Before going on, reread docs/memoria/README.md and the memory of the last stage."
fi
echo "- Current branch: $(git branch --show-current 2>/dev/null || echo '?')"

echo "- Current status (docs/STATUS.md):"
head -n 40 docs/STATUS.md 2>/dev/null | sed '/^$/d; s/^/  /'

if [ -f docs/memoria/README.md ]; then
  echo "- Shared memory (docs/memoria/README.md), sections Decisões, Achados and Pendências (decisions, findings, open items):"
  awk '/^## Índice das etapas/{exit} /^## (Decisões|Achados e armadilhas|Pendências)/{f=1;print;next} /^## /{f=0} f' docs/memoria/README.md \
    | sed '/^$/d; s/^/  /' | head -c 4000 | sed '$d'
  echo "  (cut at 4 KB; the rest is in docs/memoria/README.md)"
fi

# The last row of the memory index is the latest etapa (5a comes after 8).
ultima=$(awk '/^## Índice das etapas/{f=1;next} /^## /{f=0} f' docs/memoria/README.md 2>/dev/null \
  | grep -o 'etapa-[0-9a-z]*\.md' | tail -1)
if [ -n "${ultima:-}" ]; then ultima="docs/memoria/$ultima"; else ultima=$(ls docs/memoria/etapa-*.md 2>/dev/null | sort | tail -1); fi
if [ -n "${ultima:-}" ]; then
  echo "- Memory of the last stage: $ultima (read it before going on)."
fi

if [ ! -f docs/plano/README.md ]; then
  echo "- There is no plan in docs/plano/ yet. Stage 0 creates the plan before any code."
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "- Flutter is not on this session's PATH. See docs/memoria/ for how to install it before running tests."
fi
exit 0
