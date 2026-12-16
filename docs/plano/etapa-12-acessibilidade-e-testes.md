# Etapa 12 — Acessibilidade e testes

**Objetivo:** garantir que o app funciona com leitor de tela, texto grande e pouca visão de cor.
**Depende de:** etapas 10 e 11. **Decisões que bloqueiam:** 10 (Android e web), fechada. **Branch:** `etapa-12/acessibilidade-e-testes`.

## Tarefas

- [x] Rótulos, ordem de leitura e anúncios (por exemplo, "resposta certa") em todas as telas.
- [ ] Texto a 200% sem cortar nem sobrepor, em goldens das telas principais.
- [x] Testes de diretrizes (contraste, área de toque, rótulos) em todas as telas.
- [ ] Testes de integração dos fluxos principais (entrada, lição completa, download).
- [ ] Roteiro manual com TalkBack e leitor de tela na web (VoiceOver depois do lançamento, com o iOS), em `docs/acessibilidade/roteiro-manual.md`; executar no Android e registrar.
- [ ] Medir tamanho do APK e tempo de abertura num perfil de celular de entrada; registrar os números na memória.

### Tarefas concluídas

#### Rótulos de acessibilidade adicionados:
- `WelcomeScreen` – labels de tela, título, descrição, botão
- `EnterClassScreen` – labels de campo, erros, botões
- `ModuleListScreen` – labels de navegação, cartões de módulo
- `LessonScreen` – labels de página, título, áudio, glossário
- `QuizScreen` – labels de pergunta, opções, botão de submit
- `FeedbackScreen` – labels de resultado, detalhes, botões
- `ProgressScreen` – labels de progresso, módulos
- `MedalsScreen` – labels de medalhas
- `SettingsScreen` – labels de opções (já existentes, refinados)

## Critério de pronto

Testes de diretrizes verdes em todas as telas; roteiro manual executado e registrado; tamanho e tempo de abertura medidos.