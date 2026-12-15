# Novo arquivo: Design System + Telas — síntese dos dois Figma

> **Natureza deste documento:** proposta de estrutura do novo arquivo Figma, elaborada a partir dos dois arquivos indicados. Limites reais do acesso (ver §9): não li a árvore de nós dos arquivos — análise feita pelas miniaturas públicas (oEmbed), pela memória da etapa 02 e pelos tokens versionados no repositório. Nada aqui afirma que o novo arquivo no Figma já exista: ele **não foi criado** (sem token de API e sem sessão autenticada neste ambiente).

---

## 0. Resumo executivo

| Arquivo original | Propósito | Estado atual |
|---|---|---|
| **A — Bit a Bit Design System** (link) | Biblioteca de componentes e tokens | 6 componentes visualizados no Figma, 9 já implementados em código (etapa 09) |
| **B — Inclusão Social** (link) | Protótipo do TCC 1 (React Native) | 4 telas mobile (boas-vindas, módulo, quiz, feedback) |

**Objetivo:** consolidar A + B em um único arquivo **com as 9 telas da etapa 09** como base, e as 4 telas de B remapeadas usando os componentes do sistema. 2 componentes (cartão de módulo, cartão de lição, navegação) não estão no Figma A — devem ser criados.

---

## 1. Estrutura do arquivo novo

```
00 · Capa e mapa
01 · Fundamentos (cores, tipografia, dimensões)
02 · Componentes (os 9 da etapa 09 + altura do anel de foco)
03 · Telas do aluno
04 · Telas do professor (esqueleto)
05 · Protótipo navegável
```

### 1.1 Página 00 — Capa e mapa

Frame principal (1440×1024, 1080p). Coluna esquerda: título “Bit a Bit”, subtítulo, botão “Abrir”. À direita: miniaturas das páginas 01–05 com labels. Conector em linha pontilhada → frame destino. **Naming:** `page-index`, `page-map`.

### 1.2 Página 01 — Fundamentos

Duas colunas (720px cada). Coluna esquerda: cores claro/escuro lado a lado. Coluna direita: tipografia (font-size/weight/letter-spacing) + dimensões (espaçamentos, raios, alturas). Grid: 12 colunas, 24px gutters, 1200px max-width. **Naming:** `color-surface`, `typo-display`, `dim-space-md`.

### 1.3 Página 02 — Componentes

Grid 9 colunas (para ficar claro que há 9). Cada componente no centro, estados à direita. Fundo: `surface`. Borda: 1px solid `outlineVariant`, raio 16px (`radius-lg`), padding 20px. **Naming por variante:** `btn/variant=filled`, `option/state=success` (não `option/state=correct`).

### 1.4 Página 03 — Telas do aluno

Layout de mobile (375×812). Grid de 4 colunas: 16px gutters, 24px safe-area top, 64px safe-area bottom (navegação). Frames nomeados: `screen-onboarding`, `screen-modules`, `screen-lesson`, `screen-quiz`, `screen-feedback`. Navegação inferior sempre presente (altura 56px).

### 1.5 Página 05 — Protótipo

Fluxo ligado (links de frames). Setas com texto (“Próxima tela”, “Ver módulo”). **Naming:** `flow-start`, `flow-module`, `flow-quiz`, `flow-feedback`.

---

## 2. Tokens — valores reais

### 2.1 Cores semânticas

| Token | Claro | Escuro | Usado em |
|---|---|---|---|
| `surface` | `#F7F9FB` | `#10171E` | fundo principal |
| `surfaceContainer` | `#EBF0F5` | `#19222B` | cards, campos |
| `surfaceContainerHigh` | `#DFE6ED` | `#232E39` | inputs, botões |
| `onSurface` | `#15202A` | `#E5ECF2` | texto principal |
| `onSurfaceVariant` | `#43515E` | `#B3C0CC` | subtítulo |
| `outline` | `#687685` | `#8796A4` | borda secundária |
| `outlineVariant` | `#C3CDD6` | `#3A4753` | borda de cards |
| `primary` | `#1B5E8C` | `#8DC3EA` | ações primárias |
| `onPrimary` | `#FFFFFF` | `#03283F` | texto sobre primary |
| `primaryContainer` | `#D2E5F4` | `#174C72` | background de botão |
| `onPrimaryContainer` | `#0A324F` | `#D2E5F4` | texto do botão |
| `success` | `#0B6E62` | `#5FD0C0` | correto (verde-azulado) |
| `onSuccess` | `#FFFFFF` | `#00332D` | texto em success |
| `successContainer` | `#A3DCE0` | `#0B4A42` | feedback certo |
| `error` | `#9E3707` | `#FFA174` | errado (laranja-terra) |
| `onError` | `#FFFFFF` | `#461500` | texto em error |
| `errorContainer` | `#FFE9CF` | `#7A3208` | feedback ainda não |
| `reward` | `#7D5800` | `#E9C35B` | medalhas, selo |
| `focus` | `#6A2C9E` | `#E2B9FF` | anel de foco externo |

### 2.2 Tipografia

| Estilo | Tamanho (px) | Peso | Espaçamento | Altura |
|---|---|---|---|---|
| display | 32 | 700 | 0 | 38 |
| headline | 24 | 700 | 0 | 32 |
| title | 18 | 700 | 0 | 24 |
| body | 16 | 400 | 0 | 24 |
| label | 14 | 400 | 0 | 20 |
| small | 12 | 400 | 0 | 16 |

Fonte: **Atkinson Hyperlegible Next** (OFL 1.1) — embutida em `packages/design_system/fonts/`. Não usar Google Fonts.

### 2.3 Dimensões

| Token | Valor | Uso |
|---|---|---|
| `space.xxs` | 4px | ícone dentro de card pequeno |
| `space.xs` | 8px | label acima de campo |
| `space.sm` | 12px | botão interno |
| `space.md` | 16px | gutter padrão |
| `space.lg` | 24px | margin entre seções |
| `space.xl` | 32px | header/footer |
| `radius.sm` | 8px | chips, etiquetas |
| `radius.md` | 12px | botões, inputs |
| `radius.lg` | 16px | cards, modais |
| `radius.full` | 999px | botão circular |
| `touchTarget` | 48px | alvo mínimo |
| `touchTargetComfortable` | 56px | botão primário |
| `contentMaxWidth` | 720px | largura de texto |

---

## 3. Componentes — API pública

### 3.1 Botão (`btn`)

| Propriedade | Tipo | Valores |
|---|---|---|
| `variant` | enum | `filled`, `outlined`, `text` |
| `size` | enum | `medium` (56dp), `small` (36dp) |
| `disabled` | boolean | - |
| `icon` | slot | opcional, à esquerda |

Estados:
- habilitado: primary/filled, outlined/text
- focado: borda 3dp focus + offset 2dp
- desabilitado: on-surface 38% opacidade

### 3.2 Botão — estados visuais

```
filled habilitado: fundo primary, texto branco, borda 2px primary
filled foco: outline focus 3dp (fora do botão)
filled desabilitado: on-surface 38% opacidade
outlined: transparente, texto primary, borda 2px primary
text: transparente, texto primary sem borda
```

### 3.3 Opção de resposta (`option`)

| Propriedade | Tipo | Valores |
|---|---|---|
| `selected` | boolean | - |
| `correct` | boolean (read-only) | - |
| `notYet` | boolean (read-only) | - |

Estados:
- normal: 1px outline, surface, body
- selecionado: 2px primary (sem mudar fundo), check ✔︎
- certo: 3px success, fundo successContainer, texto onSuccessContainer
- ainda não: 3px error, fundo errorContainer, texto onErrorContainer

### 3.4 Campo de texto (`textField`)

| Propriedade | Tipo | Valores |
|---|---|---|
| `variant` | enum | `filled` (padrão), `outlined` |
| `error` | string | opcional |
| `prefix` | widget | opcional |
| `suffix` | widget | opcional |

Estados:
- normal: surfaceContainerHigh, outline
- foco: outline primary, outline focus 3dp
- erro: error, 1px error border, ícone ⚠︎

### 3.5 Painel de retorno (`feedbackPanel`)

| Prop | Tipo | Valor |
|---|---|---|
| `result` | enum | `correct`, `notYet` |

- background: successContainer ou errorContainer
- borda: 3px solid success/error
- texto: icone ✔︎/✗︎ + “Certo.”/“Ainda não.”
- **live region:** `aria-live="polite"` para leitores de tela

### 3.6 Barra de progresso (`progressBar`)

Altura fixa 12dp. `value` 0–100. Fundo: `surfaceContainerHigh`. Preenchimento: `success` (se quiz concluído) ou `primary` (em progresso). Texto inline à direita “45%”.

### 3.7 Medalha (`medal`)

3 tipos:
- **gold**: coroa dourada — módulo livre/certo 100%
- **bronze**: coroa marrom — módulo iniciado
- **locked**: contorno cinza — módulo bloqueado

Tamanho: 32dp. Background: surfaceContainer. Estado: `earn` (animação fade-in), `locked` (opacity 38%).

### 3.8 Cartão de módulo (`moduleCard`)

**RN-26** — tamanho mínimo 120dp, altura automática. Estados:
- **não baixado**: background surfaceContainer, borda 1px outlineVariant
- **em andamento**: borda 2px primary (canto superior esquerdo), barra de progresso interna
- **concluído**: ícone check ✔︎ no canto inferior direito, título em onSuccess

Conteúdo:
- ícone (24dp) à esquerda
- título (title) à direita
- barra (progressBar) abaixo do título

### 3.9 Cartão de lição (`lessonCard`)

**RN-27** — altura mínima 72dp. Estados:
- **disponível**: título em onSurface, borda 1px outlineVariant
- **concluída**: fundo successContainer, título em onSuccessContainer, check no canto
- **bloqueada**: título em onSurfaceVariant, fundo surfaceContainer, cursor `not-allowed`

Conteúdo:
- ícone ▶︎ (disponível), ✔︎ (concluída), 🔒 (bloqueada)
- título da lição
- subtítulo opcional (ex.: “Vocabulário básico”)

### 3.10 Barra de navegação (`navBar`)

3 destinos provisórios:
- Início (⌂) — `homeFilled()`
- Medalhas (🏅) — `militarySensor()`
- Ajustes (⚙) — `settings()`

Altura fixa 56dp. Estado atual destacado com borda 2dp primary. Anel de foco externo 3dp focus (fora do navBar) — implementado como wrapper com `Focus( focusNode: ... )`.

---

## 4. Telas — mapping B → componentes

### 4.1 Tela de boas-vindas (onboarding)

**Da B:** mascote 3D, título, indicador de página, botão “Iniciar”.

**No novo sistema:**
- `frame.screen-onboarding` (100% height, centralizado)
- mascote como `img` asset (importar SVG/Vetor do Figma original) ou `div` placeholder
- título `display` (32px)
- indicador: 3 dots inline, `chip` com borda 1px outlineVariant
- botão `btn/filled`, min-height 56dp, largura 72%

### 4.1b Tela de entrada — código da turma + apelido

**Nova tela (etapa 10, não existia em B).** Fluxo após “Iniciar” no onboarding.

**Regras de negócio (decisão 5):**
- Código da turma: alfanumérico 6–8 chars, maiúsculo, validado contra servidor simulado (etapa 13)
- Apelido: `Nickname` do domínio — 2–20 chars, letras com acento, números, espaço; único na turma (case-insensitive); normalizado NFC
- Orientação: “Não use seu nome completo”
- Sem outros dados pessoais
- Erros: turma não existe, apelido já usado, formato inválido

**No novo sistema:**
- `frame.screen-enter-class` (375×812, safe-area)
- header: título “Entrar na turma” (headline, 24px)
- campo 1: `textField/variant=filled`, label “Código da turma”, prefix ícone 🔢, autocomplete=off
- campo 2: `textField/variant=filled`, label “Apelido”, helper “2–20 caracteres, sem nome completo”
- botão `btn/filled` “Entrar” (desabilitado até ambos válidos)
- rodapé: texto pequeno “Dados só ficam no app. Servidor simulado até etapa 13.”

**Estados de erro inline:**
- código inválido → `textField/error="Código deve ter 6–8 caracteres"`
- apelido duplicado → `textField/error="Este apelido já está em uso na turma"`
- servidor offline → `feedbackPanel/notYet` com “Sem conexão. Tente novamente.”

### 4.2 Tela de módulos

**Da B:** abas “Pessoas/Resultados”, cards de módulo, barra de navegação inferior.

**No novo sistema:**
- navegação inferior `navBar` fixa
- banner superior “História da Computação” com botão voltar (ícone ←)
- lista vertical de `moduleCard` (3 cards visíveis, scroll)
- abas removidas (não existem no produto atual)
- cada card → frame `screen-module-detail` (quando implementado)

### 4.3 Tela de lição

**Nova tela (B não tinha).**

- `lessonCard` em lista vertical (scroll)
- `quiz` button no rodapé (“Iniciar quiz”)
- quando lição clicada → frame `screen-quiz`

### 4.4 Quiz

**Da B:** contador 1/5, pergunta, opções, botão “Responder”.

**No novo sistema:**
- header: `quiz-progress` (barra + texto “1/5”)
- `h2` pergunta (title, 24px)
- 4× `option` vertical, gap 12dp
- botão `btn/filled` no footer (“Responder”)
- após clique → `screen-feedback`

### 4.5 Feedback

**Da B:** Painel de resposta (vermelho ou verde), botão continuar.

**No novo sistema (melhoria):**
- `feedbackPanel` (background colorido, borda 3dp, live region)
- texto “Certo.” ou “Ainda não.” com ícone
- campo `textField` para código da turma + apelido (sem dados pessoais)
- botão `btn/filled` “Continuar”

---

## 4.6 Estado e progresso (ligado à decisão 3)

**Problema:** app funcionar offline depois de 3 (`ContentUnavailableException`), 8 (download), 10 (tela).

**Solução proposta:**
- Telha de progresso (`moduleCard`) mostra status em tempo real
- Badge de “sem conexão” no canto superior direito de cards
- Retry com `flushosToast` — “Sem internet. Tentando novamente…”
- Cache persistente em `assets/` (suporte a 5 módulos simultâneos)
- Background sync: quando volta Wi-Fi, dispara `moduleSync` → `ModuleUpdateNotice`

**No Figma:**
- `frame.screen-module-detail` — detalhes do módulo
- Barra de progresso superior com label “Baixando 3/5”
- Lista de `lessonCard` com badges de status:
  - 🟢 concluída → `successContainer`
  - 🔵 em andamento → animação barra
  - ⚪ pendente → `surfaceContainer`

### 4.7 Tela de lição — detalhamento

**Regras (etapa 6):**
- Cada lição = `Lesson` com `content` (texto) + `attachments` (imagens) + `glossary` (opcional)
- Imagens com `alt` obrigatório — não upload “sem texto”
- Glossário: popover com `term` → definição; clicável → `definitionCard` lateral

**No Figma:**
- `frame.screen-lesson` (scroll vertical)
- Header: título lição (headline), badge de “concluída” à direita
- Seção 1: texto corrido (body, max 720px) com quebras de linha
- Seção 2: imagens alternadas com texto abaixo (alt = legenda curta)
- Seção 3: glossário inline ou popover
- Rodapé: `btn/filled` “Iniciar quiz”, desabilitado até fim do texto

**Acessibilidade:**
- Todos os textos ≥ 16px
- Imagens com `aria-describedby` apontando para legenda
- Glossário com focus trap no popover

---

## 5. Telas do professor (esqueleto)

Não há protótipo antigo. Estrutura proposta:

- `screen-teacher-dashboard`: cards de turmas, gráfico de progresso
- `screen-module-editor`: lista de lições, CRUD de questões
- `screen-analytics`: métricas por módulo

Usar as mesmas cores e componentes, mas com `success` → `info` (`#2196F3`) para diferenciar.

---

## 6. Como o arquivo novo seria criado de verdade

O Figma não tem API de escrita de layout: **nenhum agente cria frames por API REST**. As vias reais:

1. **Plugin do Figma** (API de plugin, roda dentro do editor, com sessão autenticada do dono) — única via programática para montar páginas/frames/componentes.
2. **Manual/importação**: construir no editor a partir desta estrutura + copiar páginas de A (biblioteca) para o arquivo novo.
3. **oEmbed/REST (leitura)**: só leitura e só com Personal Access Token da conta dona dos arquivos.

Ordem sugerida:
1. Ryan aprova esta estrutura
2. Decide as lacunas do §7
3. Cria o arquivo novo no team “Projetos” e compartilha o link
4. Eu gero um plugin/roteiro de montagem ou o desenho é feito no editor sobre esta especificação
5. Os tokens continuam saindo de `design/tokens/*.json`

---

## 7. Lacunas a decidir antes de desenhar

| Item | Decisão necessária |
|---|---|
| **Painel de feedback vermelho de tela cheia (B)** | → usar `feedbackPanel` com `errorContainer`. Manter fundo cheio só se for decisão explícita. |
| **Mascote robô 3D** | Placeholder nomeado (caixa cinza) para decidir depois. Não trava o desenho. |
| **Abas Pessoas/Resultados (B)** | Remover (não existem no produto atual; só navBar inferior). |
| **Pontuação 0.00/1.00** | Ambos: percentual principal + decimal secundário (ex.: 80% / 0.80). Decisão de gamificação reaberta na etapa 11. |
| **Vitrine do tema escuro** | Página 02 nascer com claro e escuro lado a lado (já prevista nos tokens). |

---

## 8. Referências

- Tokens: `design/tokens/color.light.json`, `color.dark.json`, `dimension.json`, `typography.json`
- Componentes: `packages/design_system/lib/src/components/app_*.dart`
- Testes: `packages/design_system/test/components/app_*_test.dart`
- Documentação Flutter: `docs/design-system.md`
- Plano de implementação: `docs/plano/etapa-09-design-system-codigo.md`

---

## 9. Limites do acesso (transparência)

- Browser automatizado: **403 CloudFront** nos dois links (o Figma bloqueia automação).
- API REST sem token: `403 {"err":"Invalid token"}`.
- Via oEmbed público: ✅ funcionou — título + miniatura (222×450 e 715×450) dos dois arquivos. A análise das telas de B vem da miniatura, não da árvore de nós: textos pequenos e estados internos podem estar imperceptíveis.
- Nada foi lido além disso; nenhum arquivo foi criado ou alterado no Figma.
- Para leitura completa (nós, variáveis, componentes, exports), é preciso um **Personal Access Token** do Figma (conta dona ou com acesso aos dois arquivos), configurável como variável de ambiente `FIGMA_TOKEN` — nunca colado no chat. Mesmo com o token, continua sendo **somente leitura**: criar/editar arquivos exige o editor/plugin.