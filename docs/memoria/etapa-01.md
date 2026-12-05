# Memória — Etapa 01: Decisões e regras de negócio

Período: 04/12/2026. PR: #3, para `main`. O #2 (empilhado sobre o #1) foi mesclado em `etapa-00/fundacao` antes de a base mudar para `main`, e por isso foi substituído.

## Resultado

- 11 das 12 decisões fechadas e a 12 (nome) adiada. A coluna "Status" de `docs/questoes-de-produto.md` foi atualizada com permissão do Ryan; só essa coluna mudou.
- `docs/regras-de-negocio.md`: RN-01 a RN-49, cada uma com origem e marcação de validação (professor ou jurídico), e 8 perguntas abertas (P-01 a P-08), com a etapa que cada uma bloqueia e uma proposta.
- Plano ajustado:
  - a etapa 5 virou 5a, 5b e 5c (uma por módulo);
  - as etapas 15 e 16 ficaram com um módulo cada;
  - o iOS saiu das etapas 12, 18, 19 e 23;
  - a coluna "Decisões que bloqueiam" virou "Bloqueios abertos";
  - os status foram atualizados.
- CLAUDE.md: arquitetura sem FastAPI, nome de trabalho, ordem das 26 etapas.

## Decisões (e por quê)

Respostas de 04/12/2026 (origem: stakeholder, em nome do Ryan, na etapa 1).

1. **Objetivo:** portfólio com piloto real numa turma, sem compromisso de suporte longo.
2. **Tecnologia:** Flutter.
3. **Estado:** Riverpod.
4. **Backend:** Supabase, com regras por turma no banco e entrada anônima do aluno vinculada à turma. O diagrama do documento de produto no Claude (FastAPI + PostgreSQL) ficou desatualizado. O texto foi corrigido no CLAUDE.md; o documento no Claude não foi mexido.
5. **Conta do aluno:** código da turma + apelido.
6. **Conteúdo no lançamento:** os 3 módulos revisados mais 2 novos (pensamento computacional; segurança e golpes). "IA no dia a dia" e "como a internet e os dados funcionam" ficam para depois do lançamento.
7. **IA:** só do lado do autor, sempre com revisão humana.
8. **Professor:** papel de professor no próprio app, também na web.
9. **Offline:** funciona sem internet depois de baixar o módulo.
10. **Plataformas:** web e Android primeiro; iOS depois.
11. **Lojas:** conta pessoal no Google Play; iOS por parceria. Nenhuma conta nem pagamento agora: isso fica com o Ryan na etapa do beta.
12. **Nome:** adiado.
    - O Ryan pediu "Bit a Bit" se não houvesse conflito e, se houvesse, "Trilha Digital".
    - **Os dois têm conflito** (ver "Achados"). Não troquei nada para "Trilha Digital", para não renomear duas vezes.
    - "Bit a Bit" segue só como nome de trabalho do repositório.
    - Escolher antes do logo (etapas 2 e 9) e no máximo antes da etapa 17.

Regra nova de conclusão de lição (stakeholder, em nome do Ryan), marcada "validar com professor":
- conclui com pelo menos 70% de acertos;
- refazer é ilimitado e vale a melhor tentativa;
- errar nunca tira pontos;
- explicação depois de cada erro.

Está nas RN-19 e RN-21 a RN-25.

Pendências do inventário respondidas pelo stakeholder, em nome do Ryan:
- **MongoDB:** pendente com ele. O plano não depende do banco: o conteúdo é reescrito das capturas e das fontes oficiais, e o dump, se aparecer, é só referência (RN-08).
- **Imagens do TCC:** origem desconhecida, nenhuma é reaproveitada (RN-11).
- **"Montar a resposta":** a ordem conta (RN-16).
- **Uso na escola em 2024:** pendente com ele. Até lá, nenhum documento cita números de uso de 2024 (RN-49).

Decisões do Claude nesta etapa (revisar no PR):
- Dividir a etapa 5 em três, porque reescrever 14 lições numa sessão não cabe.
- RN propostas: RN-15 (exatamente uma opção correta), RN-18, RN-21 e RN-42. **Aprovadas pelo stakeholder, em nome do Ryan, em 05/12/2026.**
- 05/12/2026: o stakeholder, em nome do Ryan concordou em adiar a decisão 12, com "Bit a Bit" só como nome de trabalho. A busca de novos nomes fica para depois. As P-01 a P-08 ele responde antes da etapa 7.

## Achados sobre o ambiente, as ferramentas e as fontes

**Checagem do nome em 04/12/2026.** Nas lojas, a busca foi feita com `curl` na página de busca do Google Play e na API de busca do iTunes (país BR). No INPI, a busca foi feita em `busca.inpi.gov.br/pePI`, Marcas, com pesquisa exata e radical, depois do login anônimo.

**"Bit a Bit": conflito.**
- Google Play: há o app brasileiro de educação **"Bit a Bit: aprenda IA"** (`br.ia.doug.bitabit.twa`), que ensina IA em lições curtas em português e foi atualizado em 29/10/2026.
- App Store (BR): nenhum app com esse nome.
- INPI, pesquisa exata: nenhum processo.
- INPI, pesquisa radical:
  - **"MODERNA bit a bit"**, da Santillana Educação Ltda., processos 940416972 (NCL 09), 940417065 (NCL 16) e 940417111 (NCL 41), depositados em 05/08/2025 e aguardando exame de mérito. As classes 09 e 41 cobrem software e educação, as mesmas deste app.
  - "BIT A BIT INFORMÁTICA" (819699926), extinto.

**"Trilha Digital": conflito.**
- INPI: **registro em vigor** "Trilha Digital", processo 919352952, depositado em 06/03/2020 por Jacarandá Serviços de Pesquisa e Treinamento Socioambiental Ltda., na NCL 41 (educação e treinamento).
- Lojas: nenhum app com esse nome exato; existem "Trilha Flow" (Google Play) e "Trilha.ia: Controle de gastos" (App Store), de outras categorias.

**Ressalvas.**
- A busca do INPI é indicativa e eu não sou advogado.
- Por isso a checagem do nome definitivo deve incluir a pesquisa radical e as classes 09 e 41, e uma consulta jurídica antes do registro.
- O `basenacionalcomum.mec.gov.br` continua sem acesso por `curl` (403, desde a etapa 0).

## Regras de implementação que não estão nas RN

- **Testes:** todo teste de regra de negócio cita o número da RN no nome.
- **Perguntas abertas:** uma RN que depende de pergunta aberta (P-NN) não é implementada; a etapa fica bloqueada até a resposta.
- **Nomes provisórios:** o `applicationId` e os nomes de pacote são neutros e provisórios até a decisão 12. O `applicationId` não muda depois da primeira publicação no Google Play.

## Pendências

- **Decisão 12 (nome):** propor ao Ryan outros nomes e checar cada um nas lojas e no INPI (exata, radical, NCL 09 e 41).
- **P-01 a P-08 de `docs/regras-de-negocio.md`:** bloqueiam as etapas 7, 11, 13 e 14, não as etapas 2, 4 e 6.
- **Revisão das RN pelo Ryan:** é o critério de pronto da etapa 1.
- **Pendências com o Ryan:**
  - export do MongoDB do TCC (opcional, só referência);
  - registro do uso na escola em 2024 (texto do TCC).
- **GitHub:** o app Claude ainda não tem acesso de escrita ao repositório.
  - Os branches `etapa-00/fundacao` e `etapa-01/decisoes-e-regras` existem só no container.
  - Quando o Ryan liberar: fazer push dos dois, abrir o PR da etapa 0 para `main` e o da etapa 1 com base em `etapa-00/fundacao`.
  - Não rodar `/compact` antes disso.

## Armadilhas

- **PR empilhado:** quando o PR da etapa 0 entrar na `main`, mude a base do PR da etapa 1 para `main` (`gh api -X PATCH repos/Ryan-R-C/bit-a-bit-digital-inclusion/pulls/N -f base=main`).
- **Documento de produto:** o diagrama e a tabela de módulos de `docs/questoes-de-produto.md` ainda mostram FastAPI e 4 módulos novos. Vale o que está no CLAUDE.md, nas RN e nesta memória.

## Próximo passo

As trilhas podem começar em paralelo:
- etapa 2 (design system no Figma, sem o logo);
- etapa 4 (formato do conteúdo);
- etapa 6 (projeto Flutter e CI).

A sugestão é começar pela etapa 4: as etapas 5a a 5c e 8 dependem dela, e ela não precisa de Figma nem de conta externa.
