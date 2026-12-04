---
name: registrar-memoria
description: Grava em docs/memoria/ o que precisa sobreviver à compactação do contexto (decisões, achados, pendências, armadilhas e onde a etapa parou). Use antes de um /compact no meio de uma etapa, quando o contexto estiver cheio ou quando o Ryan pedir para registrar algo na memória.
argument-hint: "[o que registrar, opcional]"
---

Registre na memória do projeto o que precisa sobreviver à compactação. Se `$ARGUMENTS` trouxer um assunto, registre esse assunto.

1. Descubra a etapa em andamento pelo "Estado atual" do CLAUDE.md e pelo branch (`git branch --show-current`).
2. Em `docs/memoria/etapa-NN.md` (crie com o modelo do `docs/memoria/README.md` se não existir), atualize:
   - **Onde parou:** o que está feito, o que está pela metade (arquivos e testes) e o próximo passo exato.
   - **Decisões** tomadas nesta conversa, com o porquê e quem decidiu.
   - **Achados, armadilhas e pendências** novos.
3. O que valer para o projeto inteiro vai também para as seções correspondentes do `docs/memoria/README.md`.
4. Uma linha por item, com data. Não copie código nem trechos longos; aponte o arquivo.
5. Faça commit dos arquivos de memória no branch atual (`docs(memoria): ...`).
6. Responda em até três linhas o que foi registrado e diga que já dá para rodar `/compact`.
