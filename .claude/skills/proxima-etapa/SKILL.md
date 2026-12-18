---
name: proxima-etapa
description: Retoma a implementação do Bit a Bit na próxima etapa da "Ordem de implementação" do CLAUDE.md, a partir do docs/ESTADO.md e da memória em docs/memoria/, e fecha a etapa gravando a memória antes do /compact.
argument-hint: "[número da etapa, opcional]"
disable-model-invocation: true
---

Trabalhe na etapa $ARGUMENTS da "Ordem de implementação" do CLAUDE.md. Se nenhum número foi passado, use a etapa que o `docs/ESTADO.md` indica como próxima.

1. **Situe-se.** Leia `docs/memoria/README.md`, a memória da última etapa (`docs/memoria/etapa-NN.md`), o `docs/ESTADO.md` e o arquivo da etapa em `docs/plano/`. Rode `git log --oneline -15` e `git status` e confira o que já existe no código. Se o estado escrito não bater com o código, diga isso antes de continuar.
2. **Confira os bloqueios.** Liste as decisões de `docs/questoes-de-produto.md` (ou RN de `docs/regras-de-negocio.md`) de que a etapa depende. Se alguma estiver aberta, pare e pergunte; não invente.
3. **Apresente um plano curto e espere o meu ok.** O que a etapa entrega, arquivos que vai criar, testes previstos e pontos ambíguos (que viram perguntas).
4. **Crie o branch** `etapa-NN/<slug>` a partir de `origin/main`.
5. **Implemente em fatias pequenas, com teste primeiro.** Para cada fatia: escreva o teste, veja falhar, implemente, veja passar. Respeite as "Regras que não se negociam" do CLAUDE.md (menores, acessibilidade, offline, conteúdo como dado).
6. **Confira.** Rode os comandos da seção "Comandos" do CLAUDE.md (testes, análise estática e formatação). Se algum ainda não existir, diga.
7. **Feche a etapa.**
   - Atualize `docs/ESTADO.md` (no máximo 30 linhas): data, o que ficou pronto, o que ficou pendente e a próxima etapa; o histórico vai para `docs/memoria/`. Se os comandos mudaram, atualize "Comandos".
   - Marque o status da etapa em `docs/plano/README.md`.
8. **Registre a memória da etapa.** Escreva `docs/memoria/etapa-NN.md` seguindo o modelo do `docs/memoria/README.md`, com o que precisa sobreviver à compactação: decisões (e por quê), achados sobre o ambiente e as ferramentas, regras de implementação que não estão nas RN, pendências e armadilhas. Atualize no `docs/memoria/README.md` o índice das etapas e as seções de decisões, achados e pendências que valem para o projeto inteiro. Seja conciso.
9. **Entregue.** Commit (`tipo(escopo): resumo`), `git push -u origin HEAD` e PR para `main` com `gh api` (REST; ver CLAUDE.md), com o resumo da etapa, as decisões e as pendências. Não faça merge.
10. **Peça a compactação.** Termine com: o PR, o que ficou de fora, a próxima etapa e o pedido para eu rodar `/compact` antes dela.
