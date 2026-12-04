# Plano de implementação

Criado na etapa 0 (04/12/2026), refinando a "Ordem de implementação" do `docs/questoes-de-produto.md` e do CLAUDE.md. As 11 etapas originais viraram 24, para que cada uma caiba numa sessão de trabalho. Cada etapa tem um arquivo `etapa-NN-<slug>.md` com as tarefas.

## Como ler

- **Decisões que bloqueiam:** números das 12 decisões de `docs/questoes-de-produto.md` (seção "Decisões bloqueantes"). Enquanto uma delas estiver aberta, a etapa não começa (regra 5 do CLAUDE.md). Em 04/12/2026 todas estão abertas, e a etapa 1 existe para fechá-las.
- **Espera externa:** etapas que dependem de gente fora da sessão (escola, alunos, testadores, lojas). A sessão prepara e registra; o resultado chega depois e é tratado na etapa seguinte.
- **Status:** `feita`, `em andamento`, `bloqueada` (por decisão aberta) ou `a fazer`.

## Fechamento padrão de toda etapa

Igual aos passos 7 a 10 da skill `/proxima-etapa`:

1. Testes, análise estática e formatação passando (a partir da etapa 6).
2. "Estado atual" do CLAUDE.md e o status nesta tabela atualizados.
3. `docs/memoria/etapa-NN.md` gravado e o índice e as seções do `docs/memoria/README.md` atualizados.
4. Commit, push do branch `etapa-NN/<slug>` e PR para `main` por `gh api`. Sem merge.
5. Pedido para o Ryan rodar `/compact`.

## Etapas

| # | Etapa | Objetivo | Entregáveis | Depende de | Decisões que bloqueiam | Critério de pronto | Status |
|---|---|---|---|---|---|---|---|
| 0 | [Fundação](etapa-00-fundacao.md) | Entender o projeto e planejar | Inventário do TCC, plano, memória, caminho de instalação do Flutter | — | — | PR aberto com inventário, plano e memória | feita |
| 1 | [Decisões e regras de negócio](etapa-01-decisoes-e-regras.md) | Fechar as 12 decisões e escrever as RN | Decisões na memória e no documento de produto; `docs/regras-de-negocio.md` | 0 | Fecha todas | 12 decisões com status, RN numeradas e revisadas pelo Ryan | a fazer |
| 2 | [Design system no Figma](etapa-02-design-system-figma.md) | Tokens e componentes acessíveis | Arquivo no Figma com tokens (claro e escuro), tipografia e componentes base | 1 | 2, 8, 10, 12 | Contraste conferido em todos os pares de cor; componentes com estados e áreas de toque ≥ 48 dp | bloqueada |
| 3 | [Protótipo e teste com alunos](etapa-03-prototipo-e-teste.md) | Validar o fluxo do aluno antes do código | Protótipo navegável; roteiro de teste mediado pela escola | 2 | 5, 8 | Protótipo pronto e roteiro aprovado pelo Ryan (espera externa: o teste em si) | bloqueada |
| 4 | [Formato do conteúdo](etapa-04-formato-do-conteudo.md) | Conteúdo como dado versionado | Esquema do pacote de módulo, pasta `conteudo/`, validador em Dart puro com testes, módulo de exemplo | 1 | 6, 7, 9 | Validador aprova o exemplo e recusa casos ruins, com testes | bloqueada |
| 5 | [Migração dos três módulos](etapa-05-migracao-modulos-tcc.md) | Trazer o conteúdo do TCC revisado | 3 módulos no formato novo, com fontes, licenças e marcação para professor | 4 | 6 | 14 lições validadas pelo validador; cada fato com fonte; pendências de professor listadas | bloqueada |
| 6 | [Projeto Flutter e CI](etapa-06-projeto-flutter-e-ci.md) | Esqueleto do código e da entrega | `app/`, pacotes `dominio`, `design_system` e `conteudo`; lints; CI; "Comandos" no CLAUDE.md | 1 | 2, 3, 10 | CI verde com teste, análise e formatação; build web | bloqueada |
| 7 | [Domínio](etapa-07-dominio.md) | Regras em Dart puro | Entidades e regras de correção, pontos, níveis, medalhas, progresso e conflito | 6, 1 (RN) | 5, 9 | Cobertura das RN por testes, inclusive os defeitos do TCC | bloqueada |
| 8 | [Dados offline](etapa-08-dados-offline.md) | Funcionar sem internet | Banco local, download e verificação de pacotes, fila de sincronização local | 7, 4 | 9, 10 | Módulo baixado funciona sem rede em teste; fila persiste entre aberturas | bloqueada |
| 9 | [Design system em código](etapa-09-design-system-codigo.md) | Espelhar o Figma | Pacote `design_system` com tokens, temas, componentes, catálogo e golden tests | 2, 6 | 2, 12 | Componentes com golden e testes de diretrizes de acessibilidade | bloqueada |
| 10 | [Telas do aluno](etapa-10-telas-do-aluno.md) | Fluxo principal no app | Entrada, trilha, lição, perguntas e resultado, com Riverpod | 3, 7, 8, 9 | 3, 5 | Fluxo completo offline em teste de widget | bloqueada |
| 11 | [Gamificação e narração](etapa-11-gamificacao-e-narracao.md) | Recompensa saudável e áudio | Pontos, níveis e medalhas na tela; narração offline; leitura simplificada; processo de geração do áudio | 10, 5 | 7 | Áudio toca sem rede; nada da lista "Não usar" presente | bloqueada |
| 12 | [Acessibilidade e testes](etapa-12-acessibilidade-e-testes.md) | Garantir a inclusão | Rótulos, texto a 200%, testes de diretrizes, integração, roteiro manual com leitores de tela | 10, 11 | 10 | Testes de diretrizes verdes em todas as telas; roteiro manual executado no Android | bloqueada |
| 13 | [Backend e turmas](etapa-13-backend-e-turmas.md) | Turma, código e professor no servidor | Esquema, regras de acesso por turma, login de professor, expiração de dados, testes | 7 | 1, 4, 5, 8 | Testes das regras de acesso; aluno de uma turma não lê outra | bloqueada |
| 14 | [Professor e sincronização](etapa-14-professor-e-sincronizacao.md) | Papel de professor e progresso sincronizado | Telas do professor; sincronização com conflito "maior progresso"; meta coletiva | 13, 8, 10 | 4, 8, 9 | Sincronização testada com rede caindo; professor vê só dados da sua turma | bloqueada |
| 15 | [Módulos novos (parte 1)](etapa-15-modulos-novos-1.md) | Pensamento computacional; internet e dados | 2 módulos no formato, com BNCC conferida | 5 | 6, 7 | Validador aprova; habilidades da BNCC citadas da fonte oficial; marcação para professor | bloqueada |
| 16 | [Módulos novos (parte 2)](etapa-16-modulos-novos-2.md) | Segurança e golpes; IA no dia a dia | 2 módulos no formato | 15 | 6, 7 | Igual à etapa 15 | bloqueada |
| 17 | [Site e web](etapa-17-site-e-web.md) | Site em HTML e app em `/app` | Site (apresentação, guia do professor, privacidade), deploy estático, relatório do laboratório | 12, 14 | 1, 10, 12 | Site com Lighthouse de acessibilidade ≥ 95; app abre nos computadores do laboratório | bloqueada |
| 18 | [Preparação das lojas](etapa-18-preparacao-das-lojas.md) | Tudo que as lojas pedem | Política de privacidade final, validação jurídica, classificação, segurança dos dados, ícones, assinatura, CI de release | 17 | 1, 10, 11, 12 | Build assinado enviado ao teste fechado; validação jurídica registrada | bloqueada |
| 19 | [Beta fechado](etapa-19-beta-fechado.md) | 12 testadores adultos por 14 dias | Lista de testadores, formulário de retorno, teste fechado e TestFlight abertos | 18 | 10, 11 | Teste fechado ativo com 12 testadores (espera externa: 14 dias) | bloqueada |
| 20 | [Correções do beta](etapa-20-correcoes-do-beta.md) | Tratar o retorno do beta | Triagem e correções | 19 | — | Bloqueadores corrigidos; versão candidata ao piloto | bloqueada |
| 21 | [Piloto](etapa-21-piloto.md) | Uma turma real | Autorização da escola, aviso aos responsáveis, pré e pós-teste, turma criada | 20, 15/16 se entrarem | 1, 6 | Material aprovado pela escola (espera externa: o piloto) | bloqueada |
| 22 | [Correções do piloto](etapa-22-correcoes-do-piloto.md) | Tratar o retorno do piloto | Análise agregada, correções | 21 | — | Correções feitas; dados agregados guardados | bloqueada |
| 23 | [Publicação e estudo de caso](etapa-23-publicacao-e-estudo-de-caso.md) | Lançar e contar a história | Publicação nas lojas e na web; estudo de caso; post | 22 | 1, 10, 11, 12 | App publicado; estudo de caso no repositório | bloqueada |

## Ordem e paralelismo

- A etapa 1 destrava todas as outras.
- Depois dela há três trilhas que podem andar em paralelo: **design** (2 → 3 → 9), **conteúdo** (4 → 5 → 15 → 16) e **código** (6 → 7 → 8). Elas se juntam na etapa 10.
- O teste com alunos (3), o beta (19) e o piloto (21) têm espera externa. Enquanto esperam, as outras trilhas continuam.
- Se a decisão 6 ficar em "só os três módulos", as etapas 15 e 16 saem do lançamento.
- Se a decisão 10 ficar em "web e Android", o iOS sai das etapas 18 e 19 e volta depois da 23.
