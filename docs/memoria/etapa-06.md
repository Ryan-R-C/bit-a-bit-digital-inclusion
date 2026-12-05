# Memória — Etapa 06: Projeto Flutter e CI

Período: 05/12/2026. PR: #5.

## Resultado

- **Workspace do Dart na raiz** (`pubspec.yaml`):
  - membros: `app/`, `packages/content`, `packages/design_system` e `packages/domain`;
  - um só `pubspec.lock`, versionado na raiz;
  - o Flutter fica fixado em `3.50.1` (`environment.flutter`), e o CI lê a versão daí.
- **`app/`** (Flutter, só web e Android):
  - Riverpod (`ProviderScope`) e uma tela inicial provisória;
  - pastas por funcionalidade em `lib/features/` (`lessons`, `challenges`, `classroom`, cada uma com `data/` e `presentation/`), descritas em `lib/features/README.md`;
  - web com `lang="pt-BR"` e título provisório.
- **`packages/domain`**: Dart puro e vazio, à espera das regras da etapa 7. Um teste garante que ele não depende do Flutter.
- **`packages/design_system`**: temas claro e escuro provisórios, derivados de uma cor-semente. Testes de contraste AA (4,5:1) e de área de toque de 48 dp.
- **Lints estritos** num só `analysis_options.yaml` na raiz, com `flutter_lints` e as regras estritas que já valiam no pacote de conteúdo.
- **Testes:**
  - `content`: 79;
  - `domain`: 3;
  - `design_system`: 5;
  - `app`: 5, incluindo as diretrizes de acessibilidade do Flutter (contraste e área de toque) e o teste de dependências proibidas.
- **CI** em `.github/workflows/ci.yml`, em cada PR e push para `main`:
  - formatação, análise e testes;
  - `content:validate`;
  - build web sem CDN, com `tool/check_web_build.sh`;
  - APK de depuração.

## Decisões (e por quê)

Aprovadas pelo stakeholder, em nome do Ryan, em 05/12/2026:
- **Nomes provisórios:**
  - pacote do app: `app`;
  - `applicationId`: `io.github.ryanrc.digitalinclusion`;
  - título: "Inclusão Digital (provisório)".

  O `applicationId` deve ser revisto quando a decisão 12 fechar e antes de qualquer envio ao Google Play; isso está registrado na etapa 18.
- **Dependências:** `flutter_riverpod` e `flutter_lints`.
- **Web:** o CanvasKit vai empacotado no build (`--no-web-resources-cdn`), pensando nos computadores do laboratório e na privacidade. A fonte de reserva ainda vem de `fonts.gstatic.com`; o CI só avisa, e a fonte própria fica para a etapa 9.
- **Origem das respostas:** as respostas e aprovações desde 04/12/2026 foram dadas pelo stakeholder, em nome do Ryan. As origens nas RN e na memória foram trocadas para isso.
- **Decisões do Claude na etapa 4 aprovadas** depois do merge do PR #4:
  - fonte obrigatória em parágrafos e verbetes;
  - campo desconhecido é erro;
  - hash do catálogo com `crypto` na etapa 8;
  - mensagens do validador em inglês.

Decisões do Claude nesta etapa, aprovadas pelo stakeholder, em nome do Ryan, depois do merge do PR #5 (registro em `etapa-07.md`):
- **`material_ui`:** no Flutter 3.50, `package:flutter/material.dart` está obsoleto (desde a 3.47) e o Material passou para o pacote `material_ui`. Ele é publicado por flutter.dev e é o que o `flutter create` já coloca. Não estava na lista aprovada; tirá-lo obrigaria a usar uma API obsoleta.
- **Teste de dependências proibidas:** procura por trechos do nome no `pubspec.lock`, inclusive nas dependências indiretas: `analytics`, `firebase`, `crashlytics`, anúncios, compras, `google_fonts`, `mixpanel`, `amplitude`, `appsflyer`, `adjust_sdk`, `facebook` e `segment_`.
- **Temas provisórios:** derivados da cor-semente `#1B5E8C`, só para haver tema claro e escuro testados; os tokens vêm do Figma na etapa 9.
- **`cupertino_icons` removido**, porque não há iOS no lançamento.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Flutter 3.50.1:** `flutter create` já gera o app com `material_ui` e com `build.gradle.kts`.
- **Build web:** o `flutter build web --no-web-resources-cdn` leva cerca de 50 s aqui. A pasta `build/web` fica com 40 MB, dos quais 37 MB são do CanvasKit/skwasm. O app baixa só os arquivos que o navegador usa, não a pasta toda.
- **`flutter.js`:** continua citando `www.gstatic.com/flutter-canvaskit` como padrão, mas, com `"useLocalCanvasKit":true` no `flutter_bootstrap.js`, não usa esse endereço. A checagem olha essa chave.
- **Android:** este ambiente na nuvem não tem Android SDK, então o APK só é construído no CI (`ubuntu-latest` com Java 17).
- **Push de workflows:** o push de `.github/workflows/` passou.
- **Versões das actions:** o `gh api` não lê outros repositórios nesta sessão. As versões (`checkout@v7`, `setup-java@v6`, `subosito/flutter-action@v2`) foram conferidas com `git ls-remote`.

## Regras de implementação que não estão nas RN

- **Dependências:** dependência nova passa pelo Ryan. Ao adicionar uma, rode o teste de dependências proibidas.
- **Domínio:** `packages/domain` nunca importa Flutter (há teste). As dependências apontam para o domínio: `presentation` → `data` → `domain`.
- **Lints:** cada pacote novo entra na lista `workspace:` do `pubspec.yaml` da raiz e tem `resolution: workspace`. Não crie `analysis_options.yaml` por pacote; vale o da raiz.

## Pendências

- **Etapa 9:** fonte própria embutida no app, para a web não buscar a fonte de reserva no Google; depois disso, o aviso do CI vira erro.
- **Etapas 12 a 18:** o build web tem 40 MB por causa das variantes do CanvasKit. Vale medir o que o navegador baixa de fato.
- **Etapa 18:** `applicationId` definitivo antes de qualquer envio ao Google Play.

## Armadilhas

- **Onde rodar os comandos:**
  - `flutter build` roda dentro de `app/`; na raiz, dá "Target file lib/main.dart not found";
  - `flutter analyze` e `dart format` rodam na raiz.
- **`pubspec.lock`:** agora é um só, na raiz. Não recrie um por pacote.
- **Material:** use `import 'package:material_ui/material_ui.dart';`, não `package:flutter/material.dart` (obsoleto, e a análise acusa).

## Próximo passo

- etapa 7 (domínio): desbloqueada, depende das etapas 1 e 6, ambas feitas;
- etapa 5a (História da Computação);
- etapa 2 (Figma, sem logo).
