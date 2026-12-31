# Etapa 12 — Acessibilidade e testes

**Objetivo:** garantir que o app funciona com leitor de tela, texto grande e pouca visão de cor.
**Depende de:** etapas 10 e 11. **Decisões que bloqueiam:** 10 (Android e web), fechada. **Branch:** `etapa-12/acessibilidade-e-testes`.

## Tarefas

- [ ] Rótulos, ordem de leitura e anúncios (por exemplo, "resposta certa") em todas as telas.
- [ ] Texto a 200% sem cortar nem sobrepor, em goldens das telas principais. Telas do professor com goldens a 200% (PR da branch `etapa-12/teacher-goldens`).
- [ ] Testes de diretrizes (contraste, área de toque, rótulos) em todas as telas. Diálogos e estados das telas do professor cobertos no PR da branch `etapa-12/teacher-dialogs`; pendente: os dias do calendário têm 43 dp de largura, abaixo de 48 dp.
- [ ] Testes de integração dos fluxos principais (entrada, lição completa, download).
- [ ] Roteiro manual com TalkBack e leitor de tela na web (VoiceOver depois do lançamento, com o iOS), em `docs/accessibility/manual-script.md` (#58; nome em inglês pela regra 7 do `CLAUDE.md`); executar no Android e registrar.
- [ ] Medir tamanho do APK e tempo de abertura num perfil de celular de entrada; registrar os números na memória.

## Critério de pronto

Testes de diretrizes verdes em todas as telas; roteiro manual executado e registrado; tamanho e tempo de abertura medidos.
