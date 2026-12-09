# Etapa 5c — Reescrita do módulo Arquitetura de Computadores

**Objetivo:** reescrever o módulo Arquitetura de Computadores do TCC no formato novo, revisado. Eixo proposto da BNCC Computação: Mundo Digital (a conferir).
**Depende de:** etapa 5b (processo de reescrita e revisão já testado). **Decisões que bloqueiam:** 6, fechada. **Branch:** `etapa-05c/arquitetura-de-computadores`.

O banco do TCC não foi recuperado: o módulo é reescrito a partir das capturas de tela do TCC (`docs/` do repo do app) e de fontes oficiais (RN-08). Se o export aparecer, entra só como referência. No TCC, o módulo tinha 8 lições; o número novo sai do roteiro.

## Tarefas

- [x] Levantar nas capturas do TCC o que existia: CPU, memória RAM e ROM (citadas na tela inicial do TCC). Ver `docs/inventario-tcc.md`.
- [x] Roteiro do módulo: lições, perguntas dos três tipos (RN-14) e glossário.
- [x] Para cada lição: texto, versão simplificada, perguntas com explicação (RN-19) e fonte para cada afirmação (RN-09). Rascunho com IA só com revisão humana (RN-12).
- [x] Mapear o módulo às habilidades da BNCC Computação do ensino médio **a partir do documento oficial** (nunca de memória) e marcar para validação.
- [x] Imagens: nenhuma do TCC (RN-11); só próprias ou de licença aberta, com fonte, licença e texto alternativo.
- [x] Marcar todas as lições como "a validar com professor" (RN-10) e acrescentar o módulo a `docs/conteudo/revisao-professor.md`.
- [x] Rodar o validador da etapa 4.

## Critério de pronto

Módulo aprovado pelo validador; todas as afirmações com fonte; nenhuma imagem sem licença conhecida; lista de revisão do professor atualizada.

## Resultado (09/12/2026, PR #10)

- Módulo `content/modules/arquitetura-de-computadores/` (versão 1, fora do catálogo, 266 KB): lições `partes-do-computador`, `memorias-e-armazenamento` e `como-a-cpu-trabalha`, todas `draft`, sem narração e com `aiAssistance` sem revisão; 13 perguntas (9 de escolha única com texto, 1 com imagem e 3 de montar a resposta), 14 termos no glossário, 11 fontes e 3 fotos de licença aberta.
- BNCC conferida no PDF oficial: EF05CO05, EF15CO06 e EF05CO07, como recomposição. **Não há habilidade do ensino médio sobre arquitetura**; o Ryan decide com o professor se o módulo entra no lançamento.
- Em commit separado, habilidades propostas para os módulos da 5a e da 5b.
- Validador: 0 erros; 10 avisos esperados no módulo novo.
- Lista de revisão do professor atualizada, com a página do PDF de cada habilidade.
