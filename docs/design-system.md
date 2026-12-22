# Design system

Regras de uso do design system do app (etapa 2). A fonte da verdade são os tokens versionados em `design/tokens/`; o arquivo no Figma espelha esses tokens e traz os componentes. A etapa 9 transforma os tokens em tema e componentes do Flutter no pacote `packages/design_system` (seção "Componentes em código").

- **Figma:** [Bit a Bit — Design system (nome provisório)](https://www.figma.com/design/XZM3Qz4ShCTDodF5e2sWeM), no time "Projetos". O plano Starter permite um modo por coleção, então as cores estão em duas coleções com os mesmos nomes: "Cor · Claro" e "Cor · Escuro". Os componentes usam as variáveis do tema claro.
- **Tokens:** formato DTCG (Design Tokens Format Module 2025.10), em JSON:
  - `color.light.json` e `color.dark.json`: cores dos dois temas, com os mesmos nomes;
  - `typography.json`: família, pesos e escala de texto;
  - `dimension.json`: espaçamento, raios, bordas, tamanhos (área de toque) e elevação;
  - `contrast.json`: pares de cor conferidos e o mínimo de cada um (não é DTCG; é a lista que o teste lê).
- **Teste:** `packages/design_system/test/tokens/token_files_test.dart` lê os tokens e falha se um par ficar abaixo do mínimo, nos dois temas e nas três simulações de daltonismo; se "Certo" e "Ainda não" ficarem parecidos demais; se a área de toque for menor que 48 dp; se a escala de texto tiver letra menor que 14 ou entrelinha curta; ou se a tabela abaixo estiver desatualizada.

## Fonte

**Atkinson Hyperlegible Next**, do Braille Institute, com licença **SIL Open Font License 1.1** (OFL): pode ser usada, embutida e redistribuída no app, inclusive em produto comercial, desde que a licença acompanhe a fonte e ela não seja vendida sozinha. Foi desenhada para leitura com baixa visão e diferencia letras e números parecidos (I, l e 1; O e 0), o que ajuda no código da turma.

- **Etapa 9:** a fonte vai **embutida no app** (arquivos da fonte no pacote, com o texto da OFL junto). Nada de Google Fonts nem de outra fonte remota em tempo de execução, na web ou no Android. O CI já avisa se o build da web citar `fonts.gstatic.com`.
- Pesos usados: 400 (regular) e 700 (negrito).

## Cores

- A cor da marca é a família do azul `#1B5E8C`.
- **Certo e "Ainda não" nunca só pela cor.** Todo estado de resposta tem ícone (certo ou tentar de novo), palavra escrita ("Certo", "Ainda não") e borda de 2 dp. A cor é a terceira pista, não a única.
- "Certo" usa um verde-azulado e "Ainda não" um laranja. Na simulação, o verde puro e o laranja ficavam quase iguais com protanopia; o verde-azulado se separa melhor.
- A opção **selecionada** não tem fundo colorido: borda `primary` de 2 dp e ícone de marcado. Assim ela não se confunde com o fundo de "Certo".
- **Desabilitado continua legível** (4,5:1). O leitor de tela anuncia "indisponível".
- **Foco do teclado:** anel `focus` (roxo) de 3 dp por fora do componente, diferente da cor da marca, em todo elemento interativo.
- `outlineVariant` é só decoração (divisórias); nunca é a única pista de um componente.
- No tema escuro, a elevação vem da cor do fundo (`surfaceContainer`), não da sombra.

## Texto

| Estilo | Tamanho | Entrelinha | Peso | Uso |
|---|---|---|---|---|
| `display` | 32 | 1,25 | 700 | Números grandes: nível, pontos, porcentagem |
| `headline` | 26 | 1,3 | 700 | Título da tela |
| `title` | 22 | 1,3 | 700 | Título de módulo, de lição e do painel de retorno |
| `titleSmall` | 18 | 1,4 | 700 | Título de cartão e enunciado da pergunta |
| `bodyLarge` | 18 | 1,5 | 400 | Texto das lições |
| `body` | 16 | 1,5 | 400 | Texto de interface e das opções |
| `label` | 16 | 1,25 | 700 | Botão, aba e rótulo de campo |
| `caption` | 14 | 1,5 | 400 | Legenda e dica; menor tamanho permitido |

**Texto a 200%:** nenhum componente tem altura fixa em volta de texto. Tudo usa altura mínima (botão e opção 56 dp, cartão de lição 72 dp) e cresce com o texto, que quebra em várias linhas. Larguras máximas: 720 dp para texto corrido em telas largas.

## Espaço, toque e forma

- **Espaçamento:** 4, 8, 12, 16, 24, 32 e 48 dp.
- **Área de toque:** mínimo 48 × 48 dp em qualquer elemento interativo; botões e opções de resposta com 56 dp de altura.
- **Raios:** 8 (campo), 12 (botão e opção), 16 (cartão e painel) e pílula (progresso, medalha).
- **Bordas:** 1 dp normal, 2 dp para selecionado, certo e "Ainda não", 3 dp para o foco.

## Componentes no Figma

| Componente | Estados |
|---|---|
| Botão | Principal, Secundário e Texto × Normal, Foco e Desabilitado |
| Opção de resposta | Normal, Selecionada, Certa, Ainda não, Desabilitada e Foco |
| Campo de texto | Código da turma e Apelido × Normal, Foco e Erro |
| Painel de retorno | Certo e Ainda não |
| Barra de progresso | 0, 40 e 100% (sempre com o número escrito) |
| Medalha | Módulo concluído, 100% numa lição e Narração (RN-30) × Conquistada e A conquistar |

**Faltam no Figma** (pendência para uma etapa futura; o envio ao Figma foi adiado pelo Ryan; os três já existem em código, ver abaixo): cartão de módulo (não baixado, em andamento e concluído), cartão de lição (disponível, concluída e bloqueada, pela RN-27) e barra de navegação. Também ficaram para depois as páginas de fundamentos e a vitrine do tema escuro no Figma. O arquivo tem ainda 13 ícones próprios de 24 dp como componentes.

Os textos dos componentes ("Continuar", "Ainda não", "Não use seu nome completo." etc.) são **provisórios**; os definitivos entram na etapa 10. "Ainda não" no lugar de "Errado" é decisão do stakeholder: é mais gentil para quem está aprendendo.

## Componentes em código (etapa 9)

O pacote `packages/design_system` exporta tudo em `package:design_system/design_system.dart`.

- **Tokens gerados:** `lib/src/generated/tokens.g.dart` (Dart puro, sem Flutter) sai de `design/tokens/` por `dart run tool/generate_tokens.dart`; o teste `generated_tokens_test.dart` falha se o arquivo estiver desatualizado. Não edite o arquivo gerado.
- **Tema:** `AppTheme.light()` e `AppTheme.dark()` só com cores dos tokens. O que o `ColorScheme` não nomeia fica em `AppColors` (extensão do tema): "Certo" (`success`), "Ainda não" (`notYet`, das cores `error`), medalha (`reward`) e foco (`focus`). Leia com `AppColors.of(context)`.
- **Fonte:** Atkinson Hyperlegible Next variável (eixo `wght`), embutida em `packages/design_system/fonts/` com a licença OFL, registrada por `registerDesignSystemLicenses()` no `main`. Os estilos definem o peso também em `fontVariations`. Na web, `app/web/flutter_bootstrap.js` aponta a fonte reserva para o próprio app, e o app não busca nada em `fonts.gstatic.com` (`tool/check_web_build.sh` confere).
<<<<<<< HEAD
=======
- **Foco:** anel de 3 dp na cor `focus`, a 2 dp da borda, pintado por fora (`AppFocusRing`); o componente não muda de tamanho ao receber foco. Só aparece com foco de teclado (`FocusManager.instance.highlightMode`), como nos controles do Flutter: tocar num campo de texto não mostra o anel.
>>>>>>> c94bf49a9ea0e7134610a3c93c5a8d2802a1ded2
- **Ícones:** os do Material, até os 13 ícones próprios do Figma serem exportados.

| Componente | Estados | Como o estado aparece além da cor |
|---|---|---|
| `AppButton` | `filled`, `outlined`, `text` × habilitado e desabilitado | Desabilitado com cores sólidas (4,5:1), sem opacidade |
| `AppAnswerOption` | `normal`, `selected`, `correct`, `notYet`, `disabled` | Ícone de marcado, borda de 2 dp e as palavras "Certo" e "Ainda não" |
| `AppTextField` | normal, foco, erro e desabilitado | Mensagem de erro escrita, lida pelo leitor de tela |
| `AppFeedbackPanel` | `correct`, `notYet` | Ícone e título "Certo" ou "Ainda não"; região ao vivo para o leitor de tela |
| `AppProgressBar` | 0 a 100% | Número escrito ao lado ("40%") |
| `AppMedal` | três medalhas da RN-30 × `earned`, `locked` | "Conquistada" ou "A conquistar"; cadeado; `description` diz como se ganha |
| `AppModuleCard` | `notDownloaded`, `inProgress`, `done` | "Não baixado", "Em andamento · 40%", "Concluído"; concluído abre de novo |
| `AppLessonCard` | `available`, `done`, `blocked` | "Disponível", "Concluída", "Bloqueada: conclua a lição anterior" (RN-27, sem ação) |
| `AppNavigationBar` | três destinos: Trilha, Medalhas e Leitura | Rótulos sempre visíveis e ícone cheio no selecionado |

Cartão de módulo e de lição têm altura mínima de 72 dp (`size.lessonCard`); botão e opção, 56 dp. Nada tem altura fixa em volta de texto.

**Catálogo:** `DesignCatalogPage` mostra todos os componentes e estados, com tema escuro e texto a 200%. No app, só em modo debug, na rota `/catalogo` (`flutter run -d chrome --route /catalogo` em `app/`).

**Testes do pacote:** comportamento e leitor de tela (`test/components/components_test.dart`); goldens de cada componente nos temas claro e escuro e a 200% (`test/components/goldens/`, com a fonte real e tolerância de 0,5%); diretrizes do Flutter de contraste de texto, área de toque Android e iOS e rótulo em toque, em claro, escuro, claro e escuro a 200% e claro a 200% numa largura de 320 dp (celular de entrada), sem estouro de layout. Depois de mudar um componente de propósito, rode `flutter test --update-goldens` em `packages/design_system` e confira as imagens antes do commit.

## Ilustração

As ilustrações em si ficam para depois; estas são as diretrizes para quem desenhar:

- **Pessoas diversas:** jovens de 15 a 17 anos de várias cores de pele, tipos de cabelo, corpos e jeitos de vestir, com e sem deficiência visível (cadeira de rodas, aparelho auditivo, óculos, bengala). Meninas e meninos em papéis técnicos na mesma proporção.
- **Contexto da escola pública:** celular simples, computador de laboratório, sala de aula comum. Nada que pareça escritório de tecnologia caro.
- **Sem estereótipo** de "hacker de capuz", de gênero ou de região.
- **Estilo** plano, com contorno e poucas cores do tema, legível em tela pequena e nos dois temas. Nada de informação só na cor.
- **Toda ilustração tem texto alternativo** que diz o que ela ensina; ilustração só decorativa fica escondida do leitor de tela.
- **Leveza:** WebP até 200 KB (limite do conteúdo, etapa 4).
- **Autoria própria ou licença aberta,** com crédito registrado. Nenhuma imagem do TCC.

## Tabela de contraste

Gerada por `dart run tool/contrast_report.dart` em `packages/design_system`, a partir dos tokens. Mínimos da WCAG 2.2: texto 4,5:1 (1.4.3); elementos de interface, bordas e ícones 3:1 (1.4.11). A última coluna é o menor contraste entre as simulações de protanopia, deuteranopia e tritanopia (Machado, Oliveira e Fernandes, 2009, severidade 1,0): todos os pares mantêm o mínimo.

<!-- contrast-table:start -->
| Texto ou elemento | Fundo | Uso | Mínimo | Claro | Escuro | Pior caso com daltonismo (claro / escuro) |
|---|---|---|---|---|---|---|
| `onSurface` | `surface` | Texto principal no fundo de tela | 4,50:1 | 15,64:1 | 15,14:1 | 15,46:1 / 15,04:1 |
| `onSurfaceVariant` | `surface` | Texto secundário e opção desabilitada no fundo de tela | 4,50:1 | 7,72:1 | 9,74:1 | 7,52:1 / 9,64:1 |
| `primary` | `surface` | Link e texto de destaque no fundo de tela | 4,50:1 | 6,57:1 | 9,56:1 | 6,02:1 / 9,18:1 |
| `success` | `surface` | "Certo" com ícone no fundo de tela | 4,50:1 | 5,82:1 | 9,69:1 | 5,38:1 / 9,13:1 |
| `error` | `surface` | "Ainda não" com ícone no fundo de tela | 4,50:1 | 6,63:1 | 9,11:1 | 5,82:1 / 7,88:1 |
| `reward` | `surface` | Medalha com rótulo no fundo de tela | 4,50:1 | 6,09:1 | 10,68:1 | 5,82:1 / 9,93:1 |
| `outline` | `surface` | Borda de campo e de opção no fundo de tela | 3,00:1 | 4,40:1 | 5,96:1 | 4,30:1 / 5,89:1 |
| `focus` | `surface` | Anel de foco no fundo de tela | 3,00:1 | 8,07:1 | 10,85:1 | 7,71:1 / 10,52:1 |
| `onSurface` | `surfaceContainer` | Texto principal no fundo de cartão | 4,50:1 | 14,40:1 | 13,50:1 | 14,28:1 / 13,45:1 |
| `onSurfaceVariant` | `surfaceContainer` | Texto secundário e opção desabilitada no fundo de cartão | 4,50:1 | 7,11:1 | 8,68:1 | 6,95:1 / 8,67:1 |
| `primary` | `surfaceContainer` | Link e texto de destaque no fundo de cartão | 4,50:1 | 6,05:1 | 8,53:1 | 5,56:1 / 8,25:1 |
| `success` | `surfaceContainer` | "Certo" com ícone no fundo de cartão | 4,50:1 | 5,35:1 | 8,64:1 | 4,97:1 / 8,21:1 |
| `error` | `surfaceContainer` | "Ainda não" com ícone no fundo de cartão | 4,50:1 | 6,10:1 | 8,12:1 | 5,34:1 / 6,98:1 |
| `reward` | `surfaceContainer` | Medalha com rótulo no fundo de cartão | 4,50:1 | 5,60:1 | 9,52:1 | 5,33:1 / 8,80:1 |
| `outline` | `surfaceContainer` | Borda de campo e de opção no fundo de cartão | 3,00:1 | 4,05:1 | 5,31:1 | 3,97:1 / 5,30:1 |
| `focus` | `surfaceContainer` | Anel de foco no fundo de cartão | 3,00:1 | 7,42:1 | 9,67:1 | 7,12:1 / 9,32:1 |
| `onSurface` | `surfaceContainerHigh` | Texto principal no fundo de campo | 4,50:1 | 13,11:1 | 11,58:1 | 13,04:1 / 11,46:1 |
| `onSurfaceVariant` | `surfaceContainerHigh` | Texto secundário e opção desabilitada no fundo de campo | 4,50:1 | 6,47:1 | 7,45:1 | 6,34:1 / 7,41:1 |
| `primary` | `surfaceContainerHigh` | Link e texto de destaque no fundo de campo | 4,50:1 | 5,51:1 | 7,31:1 | 5,08:1 / 7,08:1 |
| `success` | `surfaceContainerHigh` | "Certo" com ícone no fundo de campo | 4,50:1 | 4,88:1 | 7,41:1 | 4,54:1 / 7,04:1 |
| `error` | `surfaceContainerHigh` | "Ainda não" com ícone no fundo de campo | 4,50:1 | 5,55:1 | 6,97:1 | 4,84:1 / 5,95:1 |
| `reward` | `surfaceContainerHigh` | Medalha com rótulo no fundo de campo | 4,50:1 | 5,10:1 | 8,17:1 | 4,83:1 / 7,50:1 |
| `outline` | `surfaceContainerHigh` | Borda de campo e de opção no fundo de campo | 3,00:1 | 3,69:1 | 4,55:1 | 3,62:1 / 4,52:1 |
| `focus` | `surfaceContainerHigh` | Anel de foco no fundo de campo | 3,00:1 | 6,76:1 | 8,29:1 | 6,51:1 / 7,95:1 |
| `onPrimary` | `primary` | Texto sobre primary (botão principal e opção selecionada) | 4,50:1 | 6,94:1 | 8,07:1 | 6,34:1 / 7,85:1 |
| `onPrimaryContainer` | `primaryContainer` | Texto sobre primaryContainer (botão principal e opção selecionada) | 4,50:1 | 10,27:1 | 7,03:1 | 9,89:1 / 6,64:1 |
| `primary` | `primaryContainer` | Ícone e borda de primary sobre primaryContainer (botão principal e opção selecionada) | 3,00:1 | 5,37:1 | 4,81:1 | 5,00:1 / 4,60:1 |
| `onSuccess` | `success` | Texto sobre success (opção certa) | 4,50:1 | 6,14:1 | 7,46:1 | 5,67:1 / 7,24:1 |
| `onSuccessContainer` | `successContainer` | Texto sobre successContainer (opção certa) | 4,50:1 | 8,36:1 | 8,29:1 | 8,23:1 / 8,08:1 |
| `success` | `successContainer` | Ícone e borda de success sobre successContainer (opção certa) | 3,00:1 | 4,05:1 | 5,44:1 | 3,93:1 / 5,30:1 |
| `onError` | `error` | Texto sobre error (opção "Ainda não") | 4,50:1 | 6,99:1 | 7,75:1 | 6,14:1 / 7,11:1 |
| `onErrorContainer` | `errorContainer` | Texto sobre errorContainer (opção "Ainda não") | 4,50:1 | 12,02:1 | 7,14:1 | 11,57:1 / 6,69:1 |
| `error` | `errorContainer` | Ícone e borda de error sobre errorContainer (opção "Ainda não") | 3,00:1 | 5,93:1 | 4,64:1 | 5,29:1 / 4,26:1 |
| `onReward` | `reward` | Texto sobre reward (medalha) | 4,50:1 | 6,43:1 | 8,30:1 | 6,13:1 / 8,06:1 |
| `onRewardContainer` | `rewardContainer` | Texto sobre rewardContainer (medalha) | 4,50:1 | 10,99:1 | 8,73:1 | 10,77:1 / 8,51:1 |
| `reward` | `rewardContainer` | Ícone e borda de reward sobre rewardContainer (medalha) | 3,00:1 | 5,19:1 | 6,39:1 | 5,07:1 / 6,24:1 |

Diferença de cor (ΔE CIE76) entre "Certo" e "Ainda não"; mínimo 20:

| Par | Uso | Tema | Visão típica | Protanopia | Deuteranopia | Tritanopia |
|---|---|---|---|---|---|---|
| `success` × `error` | Ícone e borda de "Certo" e de "Ainda não" | claro | 85 | 39 | 52 | 92 |
| `successContainer` × `errorContainer` | Fundo da opção certa e da opção "Ainda não" | claro | 32 | 21 | 28 | 37 |
| `success` × `error` | Ícone e borda de "Certo" e de "Ainda não" | escuro | 77 | 31 | 47 | 90 |
| `successContainer` × `errorContainer` | Fundo da opção certa e da opção "Ainda não" | escuro | 64 | 33 | 43 | 69 |
<!-- contrast-table:end -->
