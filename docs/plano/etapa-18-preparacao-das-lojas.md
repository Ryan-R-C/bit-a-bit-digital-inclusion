# Etapa 18 — Preparação das lojas

**Objetivo:** cumprir o que o Google Play exige e automatizar o build de release. A App Store fica para depois do lançamento (decisão 10).
**Depende de:** etapa 17. **Decisões que bloqueiam:** 12 (nome, adiada). As decisões 1, 10 e 11 estão fechadas. **Branch:** `etapa-18/preparacao-das-lojas`.

## Tarefas

- [ ] Validação jurídica (ECA Digital e LGPD) da política de privacidade e do fluxo de entrada; registrar quem validou e quando.
- [ ] Classificação etária e de conteúdo; seção de segurança dos dados do Google.
- [ ] Ícone, capturas de tela e textos das lojas.
- [ ] Assinatura do Android com segredo no GitHub (nunca no repositório).
- [ ] CI de release: Android (AAB).
- [ ] Conta pessoal no Google Play criada e paga pelo Ryan (RN-48). Nenhuma conta da Apple agora.
- [ ] `applicationId` definitivo, com o nome da decisão 12. O provisório, `io.github.ryanrc.digitalinclusion` (etapa 6), precisa ser revisto assim que a decisão 12 fechar e **antes de qualquer envio ao Google Play**, porque depois do primeiro envio ele não muda mais (pedido do stakeholder, em nome do Ryan, em 05/12/2026).

## Critério de pronto

Build assinado enviado ao teste fechado; validação jurídica registrada.
