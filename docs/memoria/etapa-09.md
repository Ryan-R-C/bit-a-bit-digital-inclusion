# Memória — Etapa 9: Design system em código

Plano por fases feito numa sessão na nuvem em 14/12/2026. O Ryan implementou na máquina dele (16 e 17/12, PR #21, separado do PR #15). Em 18/12, outra sessão na nuvem revisou, corrigiu e terminou. Plano em `docs/plano/etapa-09-design-system-codigo.md`.

## Resultado

- **Tokens:** a função `generateTokensSource` (`lib/src/tokens/token_codegen.dart`, Dart puro) gera `lib/src/generated/tokens.g.dart` a partir de `design/tokens/`. A escrita fica com `tool/generate_tokens.dart` e o teste `generated_tokens_test.dart` confere a sincronia. Token novo: `size.lessonCard` (72 dp).
- **Tema:** `AppTheme.light()` e `AppTheme.dark()` só com tokens, mais a extensão `AppColors` (success, notYet, reward, focus). Os 8 estilos de texto usam a fonte do pacote e o peso também em `fontVariations`.
- **Fonte:** Atkinson Hyperlegible Next variável e `OFL.txt` em `packages/design_system/fonts/`. `registerDesignSystemLicenses()` é chamada no `main` do app.
- **Componentes:** 9, mais `AppFocusRing`/`AppFocusable` e `CardShell`. Tabela e regras em `docs/design-system.md`, na seção "Componentes em código".
- **Catálogo:** `DesignCatalogPage` e `catalogSections`, que os testes também usam. No app, rota `/catalogo` só em debug.
- **Testes do pacote:** 125. São 19 de comportamento e leitor de tela, 27 goldens, 45 de diretrizes (contraste de texto, toque Android e iOS, rótulo; claro, escuro, claro e escuro a 200% e claro a 200% em 320 dp, sem estouro), catálogo, tema, fonte e tokens.
- **Web:** `app/web/flutter_bootstrap.js` aponta `fontFallbackBaseUrl` para o próprio app. `tool/check_web_build.sh` dá erro se a reserva puder vir de `fonts.gstatic.com`. Conferido no Chromium: zero requisições externas.

## Revisão do que veio da máquina do Ryan (PR #21 antes de 18/12)

O CI falhava na formatação e o analisador mostrava 116 problemas. Corrigido assim:

- **36 arquivos de `app`, `content`, `data` e `domain` só reformatados**, por outra versão do `dart format`. Voltaram ao estado do `main`.
- **APIs que não existem:** `TextScaler` usado como widget, `SizeTokens.md`, `ButtonStyle.textAlign`, `FontLoader.addFontFromAsset`, `find.ancestorOfTypeOf`, um `Button` sem export e a atribuição a `widget.focusNode`. O pacote foi reescrito mantendo os nomes públicos (`AppButton`, `AnswerOptionState`, `ModuleCardState`…) para o PR #15 aproveitar.
- **Fonte não aplicada:** o tema usava `AtkinsonHyperlegibleNext`, mas o `pubspec` declara `Atkinson Hyperlegible Next` (achado 15-26), e faltava o `package`.
- **O mesmo `FocusNode` preso em dois `Focus`** (15-06). O anel agora só escuta o nó.
- **`docs/design-system.md` estragado:** tabelas com `||`, valores de contraste trocados e a seção de ilustração apagada. Voltou ao `main`, com a seção nova.
- **Gerador na raiz** (`tool/generate_tokens.dart`), importando um pacote que a raiz não tem. Foi para dentro do pacote.

## Decisões (e por quê)

- **As 4 perguntas do plano ficaram como propostas:** os 3 componentes que faltam no Figma em código, os ícones do Material, o catálogo só em debug e a tolerância de 0,5% nos goldens. O Ryan seguiu as quatro ao implementar.
- **Estado em palavras visíveis,** não só para o leitor de tela (15-30): "Certo" e "Ainda não" na opção; "Conquistada" e "A conquistar" na medalha; "Não baixado", "Em andamento · 40%" e "Concluído" no módulo; "Bloqueada: conclua a lição anterior" na lição.
- **Módulo concluído continua tocável** (RN-23 permite refazer; 15-21). Lição bloqueada não tem ação (RN-27).
- **Títulos sem limite de linhas** (15-31): os goldens a 200% mostram a quebra.
- **Anel de foco pintado por fora** (`CustomPaint`), sem mudar o tamanho do componente. O campo de texto também tem o anel, além da borda `primary`.
- **Barra de progresso em `primary` sobre `surfaceContainerHigh`.** A versão do Ryan usava `success` sobre `rewardContainer`, sem par de contraste nos tokens.
- **Medalhas com ícones diferentes** (troféu, estrela, fone), para não depender da cor. Os nomes são provisórios até a etapa 10 e seguem a RN-30.
- **Fonte reserva da web numa pasta vazia, de propósito:** `fontFallbackBaseUrl` aponta para `assets/fallback-fonts/`, que o build não tem. Um caractere fora da Atkinson vira quadrado (e um 404 por fonte), mas nada vai ao `fonts.gstatic.com`. Não "conserte" voltando ao Google; se faltar glifo, embuta um subconjunto da Noto nessa pasta. Revisão do PR #21.
- **Peso fora das centenas:** `AppTheme.textStyle` usa o `FontWeight` mais próximo e põe o valor exato no eixo `wght` (teste com 450).
- **`referencia-rapida.md` apagado** na revisão do PR #21: repetia o CLAUDE.md, já estava desatualizado e gravava um caminho local do computador do Ryan.
- **`BorderWidthTokens.standard`** no lugar de `default`, que é palavra reservada do Dart.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Fonte nos testes:** o `flutter test` usa a Ahem por padrão. O `flutter_test_config.dart` carrega a Atkinson com a família `packages/design_system/Atkinson Hyperlegible Next` e o `MaterialIcons-Regular.otf` do SDK (`bin/cache/artifacts/material_fonts`), achado subindo a partir do `flutter_tester`.
- **Assets:** no teste do próprio pacote, `rootBundle` acha `packages/design_system/fonts/OFL.txt`.
- **Matcher obsoleto:** no Flutter 3.50, `containsSemantics` está obsoleto. `isSemantics(hasTapAction: false)` exige a ausência da ação (conferido com um teste que deveria falhar e falhou).
- **Fonte reserva na web:** o motor da web sempre cita `fonts.gstatic.com` em `main.dart.js` como reserva padrão. O `grep` antigo nunca passaria; o certo é configurar `fontFallbackBaseUrl` no `flutter_bootstrap.js`.

## Pendências

- No Figma (envio adiado pelo Ryan): os 3 componentes novos, copiados do código, e a exportação dos 13 ícones próprios em SVG para trocar os do Material.
- Etapa 10: textos definitivos dos componentes, destinos da barra de navegação e refazer o PR #15 sobre o `main` com este pacote (achados 15-01 a 15-34).
- Da revisão do PR #21 (18/12), para a etapa 10: destinos da barra de navegação pelo esboço aprovado ("Trilha, Medalhas, Leitura", não "Início, Medalhas, Ajustes"); trocar o padrão muda os goldens da barra. As outras duas sugestões (diretrizes no escuro a 200% e em 320 dp; anel de foco só com teclado) entraram neste PR, em 19/12.
- Logo e ícone: decisão 12.

## Armadilhas

- Mudou `design/tokens/`? Rode `dart run tool/generate_tokens.dart` e `dart run tool/contrast_report.dart` em `packages/design_system`.
- Mudou um componente de propósito? Rode `flutter test --update-goldens` e **olhe as imagens** antes do commit. Golden regerado sem olhar esconde regressão.
- Não diminua os mínimos de contraste nem de área de toque para um teste passar.
- Não faça commit de reformatação de pacotes que você não mexeu. Confira a versão do Flutter (3.50.1) antes.

## Próximo passo

Etapa 10 (telas do aluno), refazendo o PR #15 a partir do `main` depois do merge do #21.
