# Memória — Etapa 2: Design system no Figma

Período: 10/12 a 11/12/2026. PR: #14 (a confirmar ao abrir).

Tempo gasto: cerca de 2h30 pelo relógio do contêiner (00:52 a 03:25), com várias reconexões do servidor do Figma no meio; o trabalho efetivo foi menor.

## Resultado

- **Tokens versionados (fonte da verdade)** em `design/tokens/`, no formato DTCG 2025.10:
  - `color.light.json` e `color.dark.json`: 25 cores semânticas por tema, com os mesmos nomes;
  - `typography.json`: Atkinson Hyperlegible Next, pesos 400 e 700, 8 estilos (14 a 32);
  - `dimension.json`: espaçamento, raios, bordas, área de toque (48 e 56 dp), ícones, largura máxima de texto e elevação;
  - `contrast.json`: 36 pares conferidos (texto 4,5:1, interface 3:1), cores decorativas e os pares que precisam ser distintos ("Certo" × "Ainda não").
- **Código Dart puro** em `packages/design_system/lib/tokens.dart` (sem import do Flutter):
  - contraste WCAG 2.2;
  - simulação de daltonismo (Machado, Oliveira e Fernandes, 2009, severidade 1,0) e ΔE CIE76;
  - leitor de tokens DTCG com aliases;
  - relatório de contraste em Markdown (`tool/contrast_report.dart`).
- **Testes:** 21 novos em `packages/design_system/test/tokens/` (26 no pacote). Falham se:
  - um par ficar abaixo do mínimo, em qualquer tema ou simulação;
  - "Certo" e "Ainda não" ficarem com ΔE < 20;
  - uma cor não estiver conferida;
  - a área de toque for menor que 48 dp;
  - a escala de texto tiver letra menor que 14 ou entrelinha curta;
  - a tabela do `docs/design-system.md` estiver desatualizada.
- **`docs/design-system.md`:**
  - regras de uso;
  - licença da fonte (OFL 1.1) e a regra de embutir na etapa 9;
  - escala de texto;
  - diretrizes de ilustração com personagens diversos;
  - tabelas de contraste e de daltonismo.
- **Figma:** [Bit a Bit — Design system (nome provisório)](https://www.figma.com/design/XZM3Qz4ShCTDodF5e2sWeM), no time "Projetos". Criado:
  - 3 coleções de variáveis: "Cor · Claro", "Cor · Escuro" e "Dimensão", com 68 variáveis, escopos e sintaxe web;
  - 8 estilos de texto e 2 de sombra;
  - 13 ícones próprios;
  - 6 componentes com todos os estados: botão, opção de resposta, campo de texto, painel de retorno, barra de progresso e medalha.

## Decisões (e por quê)

- **Do stakeholder:**
  - Figma no time "Projetos", e os JSON versionados são a fonte da verdade.
  - No Starter, duas coleções (Claro e Escuro) em vez de modos.
  - Atkinson Hyperlegible Next (OFL), embutida no app.
  - Família do azul `#1B5E8C`.
  - Certo e errado sempre com ícone e texto, conferidos com simulação de daltonismo.
  - Rótulos provisórios; "Ainda não" no lugar de "Errado", por ser mais gentil.
- **Do stakeholder, ao fechar:** o envio ao Figma fica para depois. A etapa fecha com os tokens, o teste e o documento; os três componentes que faltam viram pendência.
- **Do Claude:**
  - **"Certo" em verde-azulado.** A simulação mostrou que, com protanopia, os fundos verde e laranja ficavam quase iguais (ΔE 6).
  - **Opção selecionada sem fundo colorido:** borda `primary` de 2 dp e ícone de marcado. Assim ela não se confunde com o fundo de "Certo".
  - **Desabilitado legível** (4,5:1), sem opacidade.
  - **Anel de foco roxo** (`focus`) de 3 dp, diferente da cor da marca.
  - **Elevação no tema escuro** pela cor do fundo, não pela sombra.
  - **Entrelinha:** 1,5 nos textos de leitura.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Figma no plano Starter:** `addMode` falha com "Limited to 1 modes only". A Atkinson Hyperlegible Next existe no Figma (estilos "Regular" e "Bold", entre outros).
- **Servidor do Figma (MCP):** reconecta com frequência no meio da sessão. Depois de cada reconexão, recarregue as ferramentas com `ToolSearch`. Um script com erro é desfeito por inteiro, sem deixar nada pela metade.
- **`createNodeFromSvg`:** falha com "Failed to convert SVG file" se um elemento tiver o mesmo atributo duas vezes.
- **Pacote `design_system`:**
  - `package:test` não é dependência direta; use `flutter_test`, que expõe a mesma API.
  - `dart run tool/contrast_report.dart` funciona apesar de o pacote depender do Flutter, porque `tokens.dart` não importa o Flutter.

## Regras de implementação que não estão nas RN

- **Fonte da verdade:** os tokens em `design/tokens/` mandam; o Figma espelha. Mudou uma cor:
  1. edite o JSON;
  2. rode `dart run tool/contrast_report.dart` em `packages/design_system`;
  3. cole a saída entre os marcadores do `docs/design-system.md`;
  4. atualize o Figma.
- **Cor nova** precisa entrar em `contrast.json`, num par ou como decorativa; o teste falha se ficar de fora.
- **Texto a 200%:** nenhum componente tem altura fixa em volta de texto. Use altura mínima (56 dp em botão e opção, 72 dp no cartão de lição).
- **Estados:** todo estado de resposta, de lição ou de medalha tem palavra escrita e ícone além da cor.

## Pendências

- **Figma, numa etapa futura** (o Ryan adiou o envio):
  - faltam três componentes: cartão de módulo (não baixado, em andamento, concluído), cartão de lição (disponível, concluída, bloqueada, pela RN-27) e barra de navegação;
  - faltam a página de fundamentos e a vitrine do tema escuro.

  O script que gera esses componentes foi recusado na sessão e não foi aplicado.
- **Esboço das telas:** está sendo feito fora da sessão, para a revisão do Ryan. As etapas 9 e 10 não começaram.
- **Etapa 9:**
  - embutir a Atkinson Hyperlegible Next com o texto da OFL, sem fonte remota;
  - gerar o tema do Flutter a partir de `design/tokens/`;
  - trocar o tema provisório de semente única.
- **Etapa 10:** textos definitivos da interface (os do Figma são provisórios).
- **Decisão 12 (nome):** logo e ícone do app; o nome do arquivo no Figma diz "nome provisório".

## Armadilhas

- **Não diminua o mínimo de ΔE nem de contraste para fazer o teste passar.** Ajuste a cor.
- **Os componentes do Figma usam as variáveis da coleção "Cor · Claro".** Para mostrar o tema escuro, troque os vínculos pelas variáveis de mesmo nome em "Cor · Escuro".

## Próximo passo

As etapas 9 e 10 esperam o esboço das telas que está sendo feito fora da sessão e a revisão do Ryan. A etapa 3 (protótipo e teste com alunos) depende do esboço e do Figma completo.
