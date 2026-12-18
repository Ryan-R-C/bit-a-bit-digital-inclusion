# Etapa 9 — Design system em código

**Objetivo:** o pacote `design_system` espelhando os tokens e componentes do Figma.
**Depende de:** etapas 2 e 6. **Decisões que bloqueiam:** 2, fechada; 12 (nome, adiada) só para o logo e o ícone. RN-27 (lição bloqueada) e RN-30 (medalhas), fechadas. **Branch:** `etapa-09/design-system-codigo`.

**Status:** feita em 18/12/2026 (PR #21). Plano em 14/12/2026; o Ryan começou a implementação na máquina dele (16 e 17/12) e a sessão na nuvem corrigiu e terminou (ver `docs/memoria/etapa-09.md`).

## Perguntas (respondidas)

O Ryan seguiu as quatro propostas ao implementar (PR #21 e o comentário de 16/12 no PR #15), e a etapa as tomou como aceitas:

1. **Componentes que não estão no Figma** (cartão de módulo, cartão de lição e barra de navegação): fazer em código com os estados da etapa 2, e o Figma copia o código depois.
   - Módulo: não baixado, em andamento e concluído.
   - Lição: disponível, concluída e bloqueada (RN-27).
   - Barra de navegação: três destinos provisórios, **Início**, **Medalhas** e **Ajustes**, a confirmar na etapa 10.
2. **Ícones:** os 13 ícones próprios só existem no Figma. Usar os ícones do Material (já vêm no `material_ui`, sem dependência nova); os próprios entram quando o envio ao Figma voltar.
3. **Catálogo:** página no próprio app, só no modo de desenvolvimento (`kDebugMode`), sem dependência nova. Alternativa: app de exemplo separado (mais um pacote no CI).
4. **Goldens no CI:** gerados no Linux; se o CI diferir por poucos pixels, tolerância de até 0,5% registrada no teste, sem regenerar goldens no CI.

## Fases

Cada fase em fatias pequenas, com teste primeiro (escreva o teste, veja falhar, implemente, veja passar). Rode a verificação do fim a cada fase.

### Fase 1 — Tokens gerados a partir de `design/tokens/`

- [x] Teste: `test/tokens/generated_tokens_test.dart` falha se `lib/src/generated/tokens.g.dart` diferir da saída do gerador (mesmo padrão da tabela de contraste).
- [x] `tool/generate_tokens.dart`: lê `color.light.json`, `color.dark.json`, `typography.json` e `dimension.json` com o leitor de `lib/src/tokens/token_set.dart` (aliases incluídos) e escreve `tokens.g.dart` em Dart puro (sem import do Flutter): cores como `int` ARGB, tamanhos de texto, pesos, entrelinhas, espaçamento, raios, bordas, área de toque, ícones, largura máxima e elevação.
- [x] O arquivo gerado é versionado e formatado (`dart format`).

### Fase 2 — Tema do Flutter

- [x] Testes em `test/app_theme_test.dart`: cada cor do `ColorScheme` e da extensão vem do token de mesmo nome, nos dois temas; `materialTapTargetSize` acolchoado; família da fonte nos estilos de texto.
- [x] `AppTheme.light()` e `AppTheme.dark()` a partir dos tokens; sai a semente única `_provisionalSeed`.
- [x] `AppColors extends ThemeExtension`: certo, "Ainda não", foco e o que mais não couber no `ColorScheme` (com `lerp` e `copyWith`).
- [x] `TextTheme` com os 8 estilos da etapa 2 (14 a 32, entrelinha 1,5 nos textos de leitura).
- [x] Anel de foco `focus` de 3 dp por fora em todo elemento interativo; desabilitado legível (4,5:1), sem opacidade; elevação no tema escuro pela cor do fundo.

### Fase 3 — Fonte embutida

- [x] Baixar do repositório oficial do Google Fonts (`google/fonts`, pasta `ofl/atkinsonhyperlegiblenext`): `AtkinsonHyperlegibleNext[wght].ttf` (variável, 114 KB) e `OFL.txt`. Guardar em `packages/design_system/fonts/` com o nome sem colchetes (ex. `AtkinsonHyperlegibleNext-Variable.ttf`).
- [x] Declarar a fonte no `pubspec.yaml` do pacote e usar `package: design_system` no tema.
- [x] Peso: em fonte variável, o `fontWeight` sozinho pode não mexer no eixo `wght`; definir também `fontVariations: [FontVariation('wght', 400|700)]` nos estilos e conferir no golden.
- [x] Registrar a OFL no `LicenseRegistry` (teste: a licença aparece em `LicenseRegistry.licenses`).
- [x] Conferir que `tool/check_web_build.sh` deixa de avisar sobre `fonts.gstatic.com`. O motor do Flutter ainda cita o endereço como reserva padrão; `app/web/flutter_bootstrap.js` aponta a reserva para o app, e o script agora dá erro se isso faltar.

### Fase 4 — Componentes (depois das respostas às perguntas)

Todos com rótulo para leitor de tela (`Semantics`), área de toque ≥ 48 dp, altura mínima e nunca fixa em volta de texto, e estado dito em palavras além da cor.

- [x] Botão: principal, secundário e texto × normal, foco e desabilitado; altura mínima 56 dp.
- [x] Opção de resposta: normal, selecionada (borda `primary` 2 dp e ícone de marcado, sem fundo), certa, "Ainda não", desabilitada e foco.
- [x] Campo de texto: código da turma e apelido × normal, foco e erro (mensagem de erro anunciada).
- [x] Painel de retorno: certo e "Ainda não", com ícone e palavra.
- [x] Barra de progresso: sempre com o número escrito (0, 40 e 100%).
- [x] Medalha: módulo concluído, 100% numa lição e narração (RN-30) × conquistada e a conquistar.
- [x] Cartão de módulo: não baixado, em andamento e concluído (pergunta 1).
- [x] Cartão de lição: disponível, concluída e bloqueada (RN-27); altura mínima 72 dp (pergunta 1).
- [x] Barra de navegação: três destinos provisórios (pergunta 1).

### Fase 5 — Catálogo

- [x] Página de catálogo com todos os componentes e estados, alternando tema claro e escuro e escala de texto (pergunta 3).
- [x] Teste de widget: o catálogo abre e mostra cada componente.

### Fase 6 — Testes de layout e acessibilidade

- [x] Goldens de cada componente nos temas claro e escuro e com texto a 200% (`TextScaler.linear(2)`), com a fonte real carregada nos testes (`FontLoader` num `flutter_test_config.dart`), não a Ahem.
- [x] Diretrizes do Flutter em cada componente: `textContrastGuideline`, `androidTapTargetGuideline`, `iOSTapTargetGuideline` e `labeledTapTargetGuideline`.
- [x] Sem estouro de layout a 200% (nenhum `RenderFlex overflowed`).
- [x] Tolerância dos goldens no CI, se for preciso (pergunta 4).

### Fase 7 — App e documentação

- [x] `app/` usa o tema novo (os testes do app continuam verdes).
- [x] `docs/design-system.md`: seção "Componentes em código", com a fonte embutida e o gerador de tokens.
- [x] CLAUDE.md "Comandos": `dart run tool/generate_tokens.dart` e `flutter test --update-goldens` em `packages/design_system`.

## Verificação (a cada fase)

Na raiz: `dart format --set-exit-if-changed .` e `flutter analyze`. Em `packages/design_system` e `app`: `flutter test`. Na fase 3 e na 7: `flutter build web --release --no-web-resources-cdn` em `app/` e `tool/check_web_build.sh` na raiz.

## Critério de pronto

Goldens e testes de diretrizes verdes no CI para todos os componentes.
