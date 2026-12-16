# Memória — Etapa 9: Design system em código (em andamento)

Iniciada em 14/12/2026 numa sessão na nuvem, que só planejou. A implementação continua na máquina do Ryan, no branch `etapa-09/design-system-codigo`. Plano por fases em `docs/plano/etapa-09-design-system-codigo.md`.

## Onde a etapa parou

- Feito: situação, conferência dos bloqueios e plano detalhado em 7 fases.
- Nenhum código ainda. Próximo passo: o Ryan responde às 4 perguntas abertas do plano; depois, fase 1 (gerador de tokens).
- O `/proxima-etapa 9` do Ryan foi tomado como o ok para começar, apesar de a memória da etapa 2 dizer que a 9 esperava o esboço das telas. Se o esboço mudar algum componente, ajustar depois.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Fonte:** `https://raw.githubusercontent.com/google/fonts/main/ofl/atkinsonhyperlegiblenext/` tem `AtkinsonHyperlegibleNext[wght].ttf` (variável, eixo `wght` de 200 a 800, 114 KB), a itálica e `OFL.txt`. O repositório `googlefonts/atkinson-hyperlegible-next` deu 403 pela API na nuvem. Na URL, os colchetes vão como `%5B` e `%5D`.
- **fontTools** não está instalado no contêiner na nuvem; com a fonte variável de 114 KB, não é preciso gerar instâncias estáticas.
- **Ícones:** os 13 ícones próprios da etapa 2 só existem no Figma; nenhum SVG está versionado.
- **Tema atual:** `packages/design_system/lib/src/app_theme.dart` ainda usa `ColorScheme.fromSeed` com `#1B5E8C`; `tokens.dart` (Dart puro) já lê os JSON DTCG com aliases.

## Pendências

- As 4 perguntas abertas do plano (componentes fora do Figma, ícones, catálogo, tolerância dos goldens).
- As da etapa 2 continuam: os 3 componentes no Figma, o esboço das telas e a decisão 12 (logo e ícone).

## Armadilhas

- Em fonte variável, confira no golden se o negrito saiu de fato (`fontVariations` com `wght`).
- Golden com a fonte Ahem (padrão do `flutter_test`) não mostra quebra de linha real: carregue a fonte do pacote nos testes.
- Não diminua os mínimos de contraste nem de área de toque para um teste passar.
