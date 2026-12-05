# Etapa 1 — Decisões e regras de negócio

**Objetivo:** fechar as 12 decisões bloqueantes e escrever as regras de negócio (RN) que o domínio vai implementar.
**Depende de:** etapa 0. **Decisões que bloqueiam:** esta etapa fecha todas. **Branch:** `etapa-01/decisoes-e-regras`. **Status:** feita (04/12/2026), com a decisão 12 adiada.

## Tarefas

- [ ] Registrar a resposta do Ryan para cada uma das 12 decisões na tabela "Decisões" do `docs/memoria/README.md` (data, decisão, porquê, origem).
- [ ] Atualizar a coluna "Status" da tabela de decisões em `docs/questoes-de-produto.md` (o arquivo exige confirmação para editar) e avisar na memória.
- [ ] Resolver a inconsistência Supabase × FastAPI (decisão 4) e corrigir o texto da arquitetura no CLAUDE.md.
- [ ] Responder as pendências do inventário: acesso ao MongoDB do TCC, licença das imagens, ordem no tipo "montar a resposta", registros do uso na escola.
- [ ] Escrever `docs/regras-de-negocio.md`, com RN numeradas (RN-01, RN-02…), cada uma com origem (decisão ou documento de produto). Cobrir no mínimo:
  - entrada do aluno (código da turma, apelido, o que acontece ao trocar de aparelho ou limpar dados);
  - estrutura do conteúdo (módulo, lição, desafio, glossário, áudio) e versões de pacote;
  - tipos de pergunta e como cada um é corrigido;
  - conclusão de lição (há nota mínima? pode refazer?), pontos, níveis e medalhas;
  - meta coletiva da turma;
  - progresso offline, fila e conflito ("vale o maior progresso");
  - papel do professor (criar turma, escolher módulos, ver progresso agregado ou por apelido);
  - retenção e exclusão de dados (fim do ano letivo, pedido da escola);
  - proibições (lista "Não usar" e regra 1 do CLAUDE.md).
- [ ] Marcar cada RN que precisa de validação jurídica ou de professor.
- [ ] Ajustar `docs/plano/` conforme as decisões (por exemplo, tirar etapas 15 e 16 do lançamento ou o iOS das etapas 18 e 19) e tirar o "bloqueada" das etapas destravadas.

## Entregáveis

`docs/regras-de-negocio.md`; decisões na memória; plano ajustado.

## Critério de pronto

As 12 decisões com status (fechada ou adiada com prazo), RN revisadas pelo Ryan e nenhuma pergunta aberta que bloqueie as etapas 2, 4 e 6.

## Perguntas já conhecidas

Ver "Pendências" do `docs/memoria/README.md` e a seção final do `docs/inventario-tcc.md`.
