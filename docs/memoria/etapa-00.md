# Memória — Etapa 00: Fundação

Período: 04/12/2026. PR: ver índice no `docs/memoria/README.md`.

## Resultado

- `docs/inventario-tcc.md`: telas, fluxos, formato do conteúdo, tipos de pergunta, regras de progresso, coleções, defeitos e o que reaproveitar.
- `docs/plano/README.md` e `docs/plano/etapa-00` a `etapa-23`: 24 etapas (as 11 originais divididas para caber numa sessão cada), com dependências e decisões que bloqueiam.
- Flutter 3.50.1 (Dart 3.14.0) instalado e testado nesta sessão em `/opt/flutter` (fora do repo). Nenhum código do app foi escrito.

## Decisões (e por quê)

- 04/12/2026: plano com 24 etapas em vez de 11. Por quê: as etapas originais 4, 5, 7 e 9 a 11 não cabem numa sessão; o beta, o teste com alunos e o piloto têm espera externa e foram separados das correções. Origem: Claude, a pedido do Ryan (etapa 0).
- 04/12/2026: três trilhas paralelas depois da etapa 1: design (2, 3, 9), conteúdo (4, 5, 15, 16) e código (6, 7, 8), juntando-se na etapa 10.
- 04/12/2026: o validador de conteúdo (etapa 4) é Dart puro, para rodar no CI sem Flutter e ser reaproveitado pelo app.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Conteúdo do TCC fora do Git:** os módulos, lições e perguntas estavam só no MongoDB; os repos não têm seed nem dump. Só 7 capturas de tela em `docs/` do repo do app mostram texto real.
- O TCC tinha 14 lições (2 + 4 + 8), 3 tipos de pergunta (`choise`/`option`, `select`, `image`) e progresso = lições concluídas, sem nota mínima. Detalhes no inventário.
- **Instalar o Flutter na nuvem** (funcionou em 1,5 min, 2,6 GB):
  ```bash
  curl -sSfL https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz | tar -xJ -C /opt
  git config --global --add safe.directory /opt/flutter
  export PATH=/opt/flutter/bin:$PATH && flutter --disable-analytics
  ```
  A versão estável atual fica em `https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json` (`current_release.stable`).
- Com isso, `flutter create`, `flutter test`, `flutter analyze` e `flutter build web` funcionaram num projeto descartável (build web em ~50 s). O Chromium do Playwright é detectado como "Chrome".
- **Sem Android SDK** na sessão; `dl.google.com` responde, então dá para instalar as command-line tools quando a etapa 6 ou 18 precisar. Sem toolchain de Linux desktop (não é alvo).
- `pub.dev`, `storage.googleapis.com` e `github.com` acessíveis pela rede da sessão. `basenacionalcomum.mec.gov.br` respondeu 403 a `curl`: para conferir a BNCC, tentar outra fonte oficial ou baixar o PDF por outro caminho.
- O hook `SessionStart` mostra só as primeiras 60 linhas das seções Decisões, Achados e Pendências do README da memória: mantê-las curtas.

## Regras de implementação que não estão nas RN

- Os defeitos do TCC listados no inventário viram casos de teste do domínio (etapa 7).
- Fonte embutida no app; nada de Google Fonts em tempo de execução (o TCC enviava o IP do aluno ao Google).
- Imagens do conteúdo ficam dentro do pacote do módulo, com licença e texto alternativo.

## Pendências

- Acesso ao MongoDB do TCC para exportar `tasks`, `subtasks`, `questions` e `options` (sem isso, a etapa 5 vira reescrita).
- Origem e licença das imagens das lições e de `src/assets/` do TCC.
- No tipo "montar a resposta", a ordem das palavras deve contar?
- Registros do uso na escola em 2024 (número de alunos, observações), para o estudo de caso.
- Ambiente pessoal `bit-a-bit-digital-inclusion` criado com o script que instala o Flutter; escolher esse ambiente nas próximas sessões.

## Armadilhas

- Não confiar nos textos das capturas do TCC como fato: têm erros de digitação e simplificações históricas. Conferir na fonte.
- No TCC, `types.ts` diz `selectImage` e o código usa `image`: o valor real só aparece no export do banco.

## Próximo passo

Etapa 1: o Ryan responde as 12 decisões e as pendências acima; escrever `docs/regras-de-negocio.md`.
