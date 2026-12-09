# Etapa 5a — Reescrita do módulo História da Computação

**Objetivo:** reescrever o módulo História da Computação do TCC no formato novo, revisado. Eixo proposto da BNCC Computação: Cultura Digital (a conferir).
**Depende de:** etapa 4. **Decisões que bloqueiam:** 6, fechada. **Branch:** `etapa-05a/historia-da-computacao`.

O banco do TCC não foi recuperado: o módulo é reescrito a partir das capturas de tela do TCC (`docs/` do repo do app) e de fontes oficiais (RN-08). Se o export aparecer, entra só como referência. No TCC, o módulo tinha 2 lições; o número novo sai do roteiro.

## Tarefas

- [x] Levantar nas capturas do TCC o que existia: ENIAC, o papel das mulheres na computação e o primeiro computador pessoal (temas citados na tela inicial do TCC). Ver `docs/inventario-tcc.md`.
- [x] Roteiro do módulo: lições, perguntas dos três tipos (RN-14) e glossário.
- [x] Para cada lição: texto, versão simplificada, perguntas com explicação (RN-19) e fonte para cada afirmação (RN-09). Rascunho com IA só com revisão humana (RN-12).
- [ ] (pendente: o PDF do MEC estava bloqueado em 09/12/2026) Mapear o módulo às habilidades da BNCC Computação do ensino médio **a partir do documento oficial** (nunca de memória) e marcar para validação.
- [x] Imagens: nenhuma do TCC (RN-11); só próprias ou de licença aberta, com fonte, licença e texto alternativo.
- [x] Marcar todas as lições como "a validar com professor" (RN-10) e acrescentar o módulo a `docs/conteudo/revisao-professor.md`.
- [x] Rodar o validador da etapa 4.
- [x] Registrar na memória quanto tempo a reescrita levou, para calibrar as etapas 5b, 5c, 15 e 16.

## Critério de pronto

Módulo aprovado pelo validador; todas as afirmações com fonte; nenhuma imagem sem licença conhecida; lista de revisão do professor atualizada.

## Resultado (09/12/2026)

- Validador (`packages/content`): lição `draft` em módulo do catálogo é erro; módulo fora do catálogo só com `draft` gera o aviso "rascunho não publicado"; em `draft`, `aiAssistance` pode vir sem revisão (aviso). 102 testes.
- Módulo `content/modules/historia-da-computacao/` (versão 1, rascunho fora do catálogo): 3 lições (`eniac`, `programadoras-do-eniac`, `computador-pessoal`), 11 perguntas dos três tipos, 6 termos no glossário, 8 fontes, 2 imagens de licença aberta. Validador: 0 erros, 11 avisos esperados.
- Lição 3 inclui o Patinho Feio (Poli-USP, 1972), com fonte do Jornal da USP e da Revista Pesquisa FAPESP.
- Lista de revisão: `docs/conteudo/revisao-professor.md`.
- Pendentes: revisão humana do texto (Ryan ou professor), validação por professor, narração (etapa 11) e BNCC (documento oficial inacessível).
