# Etapa 2 — Design system no Figma

**Objetivo:** tokens e componentes acessíveis, desenhados no Figma, prontos para virar código na etapa 9.
**Depende de:** etapa 1. **Decisões que bloqueiam:** 2 (tecnologia, para os tokens casarem com o tema do Flutter), 8 (se o professor usa o mesmo app), 10 (plataformas e tamanhos de tela), todas fechadas. A decisão 12 (nome) está adiada: a etapa começa sem ela, e o logo e o ícone esperam o nome. **Branch:** `etapa-02/design-system-figma`.

## Tarefas

- [ ] Criar o arquivo no Figma (servidor MCP do Figma) e registrar o link na memória.
- [ ] Variáveis de cor para tema claro e escuro, com contraste conferido (texto ≥ 4,5:1; texto grande e elementos de interface ≥ 3:1).
- [ ] Tipografia com escala que aguente texto a 200%; fonte embutida, de licença aberta e sem Google Fonts em tempo de execução.
- [ ] Espaçamento, raios e elevação.
- [ ] Componentes: botão, opção de resposta (normal, selecionada, certa, errada, desabilitada), cartão de módulo, cartão de lição, barra de progresso, medalha, painel de retorno, campo de texto (código da turma e apelido), barra de navegação.
- [ ] Estado certo/errado sempre com ícone e texto, nunca só cor.
- [ ] Áreas de toque de no mínimo 48 × 48 dp.
- [ ] Componente de medalha genérico (a lista de medalhas é a pergunta P-05 das RN).
- [ ] Diretrizes de ilustração com personagens diversos (as ilustrações em si podem vir depois).
- [ ] Exportar os tokens num formato que a etapa 9 leia (por exemplo, JSON de variáveis) e versionar em `design/tokens/`.

## Entregáveis

Arquivo no Figma; `design/tokens/` com os tokens exportados; nota curta em `docs/` com as regras de uso.

## Critério de pronto

Todos os pares de cor de texto e fundo com contraste conferido e anotado; componentes com todos os estados.
