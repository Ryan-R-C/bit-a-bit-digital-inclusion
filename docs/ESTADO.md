# Estado — Bit a Bit

Atualizado: 18/12/2026, na auditoria dos repositórios (o "Estado atual" antigo foi para `docs/memoria/historico-estado.md`).

## Onde estamos

- Na `main`: etapas 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 13, 15 e 16 feitas; etapa 2 em parte (PR #14). Status de cada etapa: `docs/plano/README.md`.
- Etapa 9 (design system em código) feita no PR #21, que entra na `main` antes deste arquivo. Pendente dela: 3 componentes e 13 ícones no Figma, textos provisórios até a etapa 10 e logo (decisão 12).
- PR #20 (esboço das 14 telas): aberto, aguarda revisão do Ryan; destrava a etapa 10.
- PRs #15, #16 e #17 (etapas 10, 11 e 12): abertos, mas feitos fora de ordem (antes da 9 e sem a 3). A branch da 12 importa `package:app/app_state.dart`, que não existe, tem estado e botão duplicados, medalha de sequência diária (contra RN-43 e RN-30) e narração como `TODO`. Não construa nada em cima deles.
- PR #19 (etapa 17, site): aberto, mas a etapa está bloqueada pela decisão 12.

## Próximo passo (um só)

- Refazer a etapa 10 (PR #15) a partir de `origin/main`, com o pacote da etapa 9, o esboço do PR #20 aprovado e os achados 15-01 a 15-34 da revisão; a etapa 3 precisa estar decidida.

## Bloqueios e perguntas abertas

- Decisão 12 (nome e `applicationId`) adiada; bloqueia a etapa 17 e a 18.
- Revisão humana e validação por professor dos cinco módulos de conteúdo.
- Destino dos PRs #15 a #17 e #19: decisão do Ryan (a auditoria sugere fechar sem merge e guardar só ideias e textos).

## Trama

- Adotada em 18/12 (PR do plugin `trama-agent`). Depois do merge dos PRs #29 e #30 do trama, o dono aprova a spec com `/trama-agent:approve spec docs/spec/02-rules.md`.
