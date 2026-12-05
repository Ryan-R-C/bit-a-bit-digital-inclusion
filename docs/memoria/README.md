# Memória do projeto

Documento compartilhado entre as sessões do Claude Code, as conversas no claude.ai e quem mais trabalhar no projeto. Guarda o que precisa sobreviver à compactação do contexto e não está no código, nas regras de negócio nem no plano.

O hook `SessionStart` mostra o resumo deste arquivo no início de cada sessão e depois de cada `/compact`. Leia-o inteiro antes de começar uma etapa.

## Como usar

- **Curto, datado e factual.** Uma linha por item, com data (DD/MM/AAAA) e, nas decisões, o porquê e quem decidiu.
- **Não duplique.** O que está no código, nas RN ou no plano fica lá; aqui vai só o ponteiro.
- **Ao fechar cada etapa**, grave `docs/memoria/etapa-NN.md` (modelo abaixo), acrescente a linha no índice e mova para cá as decisões, os achados e as pendências que valem para o projeto inteiro.
- **Antes de um `/compact` no meio de uma etapa**, rode `/registrar-memoria`.
- **Conversas fora do Claude Code** (por exemplo, no claude.ai) que mudarem alguma decisão devem ser registradas aqui, com a origem.

## Decisões

| Data | Decisão | Por quê | Quem / origem |
|---|---|---|---|
| 04/12/2026 | Repositório público `Ryan-R-C/bit-a-bit-digital-inclusion`, separado dos repos do TCC | Segue o padrão dos outros projetos do portfólio; o nome pode mudar com a decisão 12 | Ryan, ao criar o projeto |
| 04/12/2026 | Fluxo por etapas com memória em `docs/memoria/` e `/compact` ao fim de cada etapa | Manter o contexto pequeno sem perder decisões | Ryan, ao criar o projeto |
| 04/12/2026 | Plano com 24 etapas em `docs/plano/` (as 11 originais divididas) | Cada etapa cabe numa sessão; esperas externas separadas das correções | Claude, etapa 0 |

As 12 decisões bloqueantes de produto estão em `docs/questoes-de-produto.md`, todas abertas em 04/12/2026. Quando uma for fechada, registre aqui.

## Achados e armadilhas

- 04/12/2026: a versão do TCC está em dois repositórios públicos: `computer-education-for-teenagers-app` (React + TypeScript, Create React App, styled-components) e `computer-education-backend` (Node + Express). O WebFetch no GitHub foi bloqueado na conversa do claude.ai, mas `git clone --depth 1` funcionou numa sessão na nuvem.
- 04/12/2026: inconsistência no documento de produto: a tabela recomenda Supabase como backend (decisão 4), e o diagrama de arquitetura mostra API em Python (FastAPI) com PostgreSQL. Resolver ao fechar a decisão 4.
- 04/12/2026: **o conteúdo do TCC não está nos repos**, só no MongoDB (sem seed nem dump). Inventário em `docs/inventario-tcc.md`.
- 04/12/2026: **Flutter na nuvem:** ambiente pessoal `bit-a-bit-digital-inclusion` instala o Flutter 3.50.1 em `/opt/flutter` com links em `/usr/local/bin`. No ambiente Default, instalar à mão (comandos em `etapa-00.md`). Sem Android SDK por enquanto.
- 04/12/2026: nas sessões do Claude Code na nuvem o GraphQL do GitHub não está disponível; use `gh api` (REST) para PRs e issues (aprendido no projeto Gradus).

## Pendências

- As 12 decisões bloqueantes (`docs/questoes-de-produto.md`).
- Export do MongoDB do TCC (`tasks`, `subtasks`, `questions`, `options`); licença das imagens; ordem no tipo "montar a resposta"; registros do uso na escola em 2024.
- Validação jurídica (ECA Digital e LGPD) antes do lançamento.
- Validação do mapeamento da BNCC Computação com um professor.

## Índice das etapas

| Etapa | Memória | Data | Resumo |
|---|---|---|---|
| 0 | `etapa-00.md` | 04/12/2026 | Fundação: inventário do TCC, plano de 24 etapas, ambiente com Flutter |

## Modelo de `etapa-NN.md`

```markdown
# Memória — Etapa NN: título

Período: DD/MM a DD/MM/AAAA. PR: #N.

## Resultado
O que ficou pronto, com caminhos de arquivos e números (testes, tamanho do app etc.).

## Decisões (e por quê)

## Achados sobre o ambiente, as ferramentas e as fontes

## Regras de implementação que não estão nas RN

## Pendências

## Armadilhas

## Próximo passo
```
