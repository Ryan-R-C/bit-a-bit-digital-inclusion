# Estado — Bit a Bit

Atualizado: 22/12/2026, depois do merge da etapa 10 (o "Estado atual" antigo foi para `docs/memoria/historico-estado.md`).

## Onde estamos

- Na `main`: etapas 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 13, 15 e 16 feitas; etapa 2 em parte (PR #14). Status de cada etapa: `docs/plano/README.md`.
- Etapa 9 (design system em código) feita no PR #21. Pendente dela: 3 componentes e 13 ícones no Figma e logo (decisão 12).
- Etapa 10 (telas do aluno) feita no PR #24, refeita sem código do PR #15. Pendente dela: resultados da etapa 3, cliente real da turma (etapa 14), leitura simplificada e narração (etapa 11).
- PR #20 (esboço das 14 telas, `docs/esboco-telas.html`): desenho aprovado pelo Ryan em 18/12 e ajustes da revisão feitos em 19/12; espera o merge.
- PRs #15, #16 e #17 (etapas 10, 11 e 12): ainda abertos, mas feitos fora de ordem (antes da 9 e sem a 3). A branch da 12 importa `package:app/app_state.dart`, que não existe, tem estado e botão duplicados, medalha de sequência diária (contra RN-43 e RN-30) e narração como `TODO`. Decidido em 18/12: fechar os três sem merge e refazer as etapas 10 a 12. Não construa nada em cima deles.
- PR #19 (etapa 17, site): aberto, com os ajustes da revisão feitos em 19/12. Decidido em 18/12: o nome da escola e a cidade saem do site até haver autorização por escrito, e o site não vai ao ar por enquanto. Publicar também depende da decisão 12 e da validação jurídica da política de privacidade.

## Próximo passo (um só)

- Etapa 11 (gamificação e narração), depois de o Ryan escolher o formato do áudio e aprovar a dependência do player. O roteiro do teste com alunos e o pedido de autorização à escola (etapa 3) andam em paralelo.

## Bloqueios e perguntas abertas

- Decisão 12 (nome e `applicationId`) adiada; bloqueia a etapa 17 e a 18.
- Revisão humana e validação por professor dos cinco módulos de conteúdo.

## Trama

- Adotada em 18/12 (PR do plugin `trama-agent`). Quando existir a tag `trama-agent-v0.1.0` no trama, o dono aprova a spec com `/trama-agent:approve spec docs/spec/02-rules.md`.
