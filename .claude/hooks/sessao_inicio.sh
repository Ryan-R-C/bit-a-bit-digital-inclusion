#!/usr/bin/env bash
# SessionStart: dá ao Claude o estado atual e a memória do projeto.
# Roda no início da sessão e depois de cada /compact. O que sai em stdout entra no contexto.
set -u
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

entrada=$(cat 2>/dev/null || true)
origem=$(printf '%s' "$entrada" | sed -n 's/.*"source"[[:space:]]*:[[:space:]]*"\([a-z]*\)".*/\1/p')

echo "## Contexto do Bit a Bit (hook SessionStart: ${origem:-startup})"
if [ "${origem:-}" = "compact" ]; then
  echo "O contexto acabou de ser compactado. Antes de seguir, releia docs/memoria/README.md e a memória da última etapa."
fi
echo "- Branch atual: $(git branch --show-current 2>/dev/null || echo '?')"

echo "- Estado atual (docs/ESTADO.md):"
head -n 40 docs/ESTADO.md 2>/dev/null | sed '/^$/d; s/^/  /'

if [ -f docs/memoria/README.md ]; then
  echo "- Memória compartilhada (docs/memoria/README.md), seções Decisões, Achados e Pendências:"
  awk '/^## Índice das etapas/{exit} /^## (Decisões|Achados e armadilhas|Pendências)/{f=1;print;next} /^## /{f=0} f' docs/memoria/README.md \
    | sed '/^$/d; s/^/  /' | head -c 4000 | sed '$d'
  echo "  (cortado em 4 KB; o resto está em docs/memoria/README.md)"
fi

# The last row of the memory index is the latest etapa (5a comes after 8).
ultima=$(awk '/^## Índice das etapas/{f=1;next} /^## /{f=0} f' docs/memoria/README.md 2>/dev/null \
  | grep -o 'etapa-[0-9a-z]*\.md' | tail -1)
if [ -n "${ultima:-}" ]; then ultima="docs/memoria/$ultima"; else ultima=$(ls docs/memoria/etapa-*.md 2>/dev/null | sort | tail -1); fi
if [ -n "${ultima:-}" ]; then
  echo "- Memória da última etapa: $ultima (leia antes de continuar)."
fi

if [ ! -f docs/plano/README.md ]; then
  echo "- Ainda não há plano em docs/plano/. A etapa 0 cria o plano antes de qualquer código."
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "- Flutter não está no PATH desta sessão. Veja em docs/memoria/ como instalar antes de rodar testes."
fi
exit 0
