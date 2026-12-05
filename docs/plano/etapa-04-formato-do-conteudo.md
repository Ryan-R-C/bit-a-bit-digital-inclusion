# Etapa 4 — Formato do conteúdo

**Objetivo:** definir o pacote de módulo como dado versionado, separado do código, e um validador.
**Depende de:** etapa 1. **Decisões que bloqueiam:** 6 (quantos módulos e quais tipos de desafio), 7 (IA na autoria: como marcar texto e áudio gerados e revisados), 9 (pacote baixado de uma vez), fechadas. Regras: RN-05 a RN-19 (estrutura, versões, fontes, validação por professor, imagens, IA, áudio, tipos de pergunta e explicação). **Branch:** `etapa-04/formato-do-conteudo`.

## Tarefas

- [x] Esquema do pacote (JSON ou YAML com JSON Schema) em `content/schema/`, com chaves em inglês (o texto do conteúdo fica em português): módulo (id estável, versão, eixo e habilidades da BNCC, créditos), lições (texto normal e simplificado, glossário, imagens com texto alternativo e licença, áudio), desafios (tipos herdados do TCC: escolha única, escolha com imagem, montar a resposta; explicação ao errar).
- [x] Campos de revisão: fonte de cada afirmação, "precisa de validação por professor", "gerado com IA e revisado por" (se a decisão 7 permitir).
- [x] Regras de versão do pacote e como o app sabe que há atualização.
- [x] Validador em Dart puro (pacote `packages/content`, sem Flutter), com testes primeiro: estrutura, ids únicos, uma resposta certa nas escolhas únicas, imagens com `alt` e licença, tamanho máximo do pacote.
- [x] Módulo de exemplo mínimo, só para os testes (sem conteúdo didático inventado: texto marcado como exemplo).
- [x] Limite de tamanho por módulo pensando no celular de entrada (imagens comprimidas, áudio em taxa baixa).

## Resultado

Feita em 05/12/2026. Ver `docs/memoria/etapa-04.md` e `content/README.md`. O hash do pacote ficou para a etapa 8, porque pediria a dependência `crypto`.

## Critério de pronto

`dart test` do validador verde; exemplo aprovado; casos ruins recusados com mensagem clara.

## Observação

Esta etapa usa só o Dart do SDK do Flutter (ver "Ambiente" na memória). Se a etapa 6 ainda não existir, o pacote `content` nasce sozinho e a etapa 6 o integra ao workspace.
