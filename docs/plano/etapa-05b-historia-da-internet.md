# Etapa 5b — Reescrita do módulo História da Internet

**Objetivo:** reescrever o módulo História da Internet do TCC no formato novo, revisado. Eixo proposto da BNCC Computação: Mundo Digital e Cultura Digital (a conferir).
**Depende de:** etapa 5a (processo de reescrita e revisão já testado). **Decisões que bloqueiam:** 6, fechada. **Branch:** `etapa-05b/historia-da-internet`.

O banco do TCC não foi recuperado: o módulo é reescrito a partir das capturas de tela do TCC (`docs/` do repo do app) e de fontes oficiais (RN-08). Se o export aparecer, entra só como referência. No TCC, o módulo tinha 4 lições; o número novo sai do roteiro.

## Tarefas

- [x] Levantar nas capturas do TCC o que existia: ARPANET e a ligação entre universidades (lição "Como surgiu a Internet?" do TCC). Ver `docs/inventario-tcc.md`.
- [x] Roteiro do módulo: lições, perguntas dos três tipos (RN-14) e glossário.
- [x] Para cada lição: texto, versão simplificada, perguntas com explicação (RN-19) e fonte para cada afirmação (RN-09). Rascunho com IA só com revisão humana (RN-12).
- [ ] Mapear o módulo às habilidades da BNCC Computação do ensino médio **a partir do documento oficial** (nunca de memória) e marcar para validação.
- [x] Imagens: nenhuma do TCC (RN-11); só próprias ou de licença aberta, com fonte, licença e texto alternativo.
- [x] Marcar todas as lições como "a validar com professor" (RN-10) e acrescentar o módulo a `docs/conteudo/revisao-professor.md`.
- [x] Rodar o validador da etapa 4.

## Critério de pronto

Módulo aprovado pelo validador; todas as afirmações com fonte; nenhuma imagem sem licença conhecida; lista de revisão do professor atualizada.

## Resultado (09/12/2026, PR #9)

- Módulo `content/modules/historia-da-internet/` (versão 1, fora do catálogo, 144 KB): lições `arpanet`, `nasce-a-web` e `internet-no-brasil`, todas `draft`, sem narração e com `aiAssistance` sem revisão; 12 perguntas (8 de escolha única com texto, 1 com imagem e 3 de montar a resposta), 8 termos no glossário, 7 fontes e 2 imagens CC BY-SA 3.0.
- O mito de que a ARPANET foi feita para resistir a uma guerra nuclear, que estava no TCC, foi corrigido com a fonte (Internet Society).
- Validador: 0 erros; 11 avisos esperados no módulo novo.
- Lista de revisão do professor atualizada, com o que mudou em relação ao TCC.
- BNCC: pendente (PDF do MEC ainda inacessível em 09/12/2026).
