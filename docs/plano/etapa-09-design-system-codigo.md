# Etapa 9 — Design system em código

**Objetivo:** o pacote `design_system` espelhando os tokens e componentes do Figma.
**Depende de:** etapas 2 e 6. **Decisões que bloqueiam:** 2, fechada; 12 (nome, adiada) só para o logo e o ícone. **Branch:** `etapa-09/design-system-codigo`.

## Tarefas

- [ ] Gerar ou escrever os tokens a partir de `design/tokens/` (cores, tipografia, espaçamento), com tema claro e escuro.
- [ ] Fonte embutida no pacote, com licença registrada.
- [ ] Componentes da etapa 2, cada um com rótulo para leitor de tela e área de toque ≥ 48 dp.
- [ ] Catálogo de componentes (app de catálogo ou página no próprio app de desenvolvimento).
- [ ] Golden tests de cada componente nos dois temas e com texto a 200%.
- [ ] Testes de diretrizes de acessibilidade do Flutter (contraste de texto, área de toque, rótulos).

## Critério de pronto

Goldens e testes de diretrizes verdes no CI para todos os componentes.
