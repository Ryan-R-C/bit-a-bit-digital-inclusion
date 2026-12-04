# Bit a Bit — Inclusão Digital (TCC 2.0)

Versão final do app de ensino de computação do TCC do Ryan (fev. 2024, React + Node/Express + MongoDB, usado por alunos do ensino médio da Escola Monsenhor Seckler, em Porto Feliz/SP): novo layout, código reescrito em Flutter e publicação na web, no Google Play e na App Store. Reaproveita o propósito e o conteúdo, não o código. "Bit a Bit" é o nome provisório (decisão 12, em aberto).

## Fontes da verdade

Leia nesta ordem quando precisar de contexto:

1. `docs/memoria/README.md`: memória compartilhada do projeto (decisões, achados, armadilhas, pendências e índice das etapas). **Comece sempre por ela.**
2. `docs/memoria/etapa-NN.md`: o que cada etapa deixou para as próximas.
3. `docs/questoes-de-produto.md`: questões de produto, com as 12 decisões bloqueantes. Cópia do documento no Claude; não edite sem pedido.
4. `docs/plano/`: plano de implementação por etapa (criado na etapa 0).
5. `docs/regras-de-negocio.md`: regras de negócio (RN), escritas depois do fechamento das decisões.
6. Versão do TCC (só leitura): `github.com/Ryan-R-C/computer-education-for-teenagers-app` e `github.com/Ryan-R-C/computer-education-backend`. Clone em `/tmp` com `git clone --depth 1`; nunca versione esse código aqui.

## Regras que não se negociam

1. **Menores de idade.** Alunos de 15 a 17 anos. Valem o ECA Digital (Lei 15.211/2025, em vigor desde 17/03/2026) e a LGPD. O aluno entra com código da turma e apelido; nada de e-mail, telefone, foto ou data de nascimento. Sem chat, perfil público, ranking individual público, anúncios, compras, moedas virtuais, caixas de recompensa ou analytics de terceiros.
2. **Acessibilidade é requisito, não extra.** Leitor de tela, texto escalável sem quebrar layout, contraste, nada só por cor, áreas de toque grandes, narração em áudio e leitura simplificada.
3. **Pior cenário da escola pública.** Celular Android de entrada, computador antigo de laboratório e internet que cai: app leve e offline depois de baixar o módulo.
4. **Conteúdo é dado.** Lições, desafios, glossário e áudio ficam em arquivos versionados, separados do código.
5. **Não invente regra nem decisão.** Enquanto uma das 12 decisões bloqueantes estiver aberta, não implemente o que depende dela. Ambiguidade vira pergunta para o Ryan e entra em "Pendências" na memória.
6. **Nunca escreva conteúdo didático ou habilidade da BNCC de memória.** Confira na fonte oficial e marque o que precisa de validação por professor.

## Arquitetura proposta (pendente das decisões 2, 3 e 4)

- Flutter (Android, iOS e web em `/app`), Clean Architecture por funcionalidade (lições, desafios, turma), domínio em Dart puro testado sem Flutter, estado com Riverpod, banco local com fila de sincronização (em conflito, vale o maior progresso).
- Design system como pacote separado no repositório, espelhando tokens do Figma, com tema claro e escuro.
- Site em HTML (apresentação, guia do professor, privacidade) fora do Flutter, por SEO e acessibilidade.
- Backend: a tabela de decisões recomenda Supabase, mas o diagrama do documento mostra API em Python (FastAPI) com PostgreSQL. Resolver na decisão 4.
- Testes: unitários do domínio, widget, golden (layout), diretrizes de acessibilidade (contraste e área de toque), integração dos fluxos principais. CI no GitHub Actions, com macOS para o build do iOS.

## Como trabalhar: uma etapa por vez, com memória e compactação

Cada item da "Ordem de implementação" é uma etapa. Use `/proxima-etapa` para retomar. O ciclo é:

1. **Situar-se:** leia a memória (`docs/memoria/README.md` e a da última etapa), o "Estado atual" e o plano da etapa; rode `git log --oneline -15` e `git status`.
2. **Plano curto:** apresente o plano da etapa e espere o ok do Ryan.
3. **Implementar** em fatias pequenas, com teste primeiro.
4. **Verificar:** testes, análise estática e formatação (ver "Comandos").
5. **Fechar:** atualize "Estado atual", grave `docs/memoria/etapa-NN.md`, atualize o índice e as decisões em `docs/memoria/README.md`, faça commit e abra o PR da etapa.
6. **Compactar:** peça ao Ryan para rodar `/compact`. Depois da compactação, o hook `SessionStart` reinjeta o estado atual e a memória; releia a memória antes de começar a etapa seguinte. Se o contexto estiver muito cheio no meio de uma etapa, rode `/registrar-memoria` antes de compactar.

## Git e GitHub

- Um branch por etapa, `etapa-NN/<slug>`, e um PR para `main` por etapa. Nunca faça push direto em `main` nem merge de PR: o Ryan revisa e faz o merge.
- Commits no padrão `tipo(escopo): resumo`, em português (ex.: `feat(dominio): pontos por lição concluída`).
- Nas sessões na nuvem o GraphQL do GitHub não está disponível, então `gh pr create` e `gh issue create` falham. Use REST: `gh api repos/{owner}/{repo}/pulls -f title='...' -f head="$(git branch --show-current)" -f base=main -F body=@/tmp/pr.md`.

## Comandos

A preencher quando o projeto Flutter existir (etapa 0 registra como instalar o SDK na nuvem).

## Ordem de implementação

Preliminar, tirada de `docs/questoes-de-produto.md`. A etapa 0 refina esta lista e cria `docs/plano/`.

0. Fundação: entender o projeto, inventário da versão do TCC, plano das etapas e memória.
1. Fechamento das 12 decisões e regras de negócio (`docs/regras-de-negocio.md`).
2. Design system e protótipo no Figma, com teste rápido com alguns alunos, mediado pela escola.
3. Formato do conteúdo como dado e migração dos três módulos.
4. App Flutter: domínio, dados offline e pacotes de conteúdo.
5. Telas, gamificação e narração.
6. Acessibilidade e testes (widget, layout e diretrizes de acessibilidade).
7. Papel de professor, turmas e sincronização.
8. Web: site em HTML e app em `/app`, testados nos computadores do laboratório.
9. Beta fechado: 12 testadores adultos no Google Play por 14 dias e TestFlight.
10. Piloto com uma turma e correções.
11. Publicação, estudo de caso e post.

Fora de escopo agora: tutor de IA para alunos, chat, ranking público, compras e outros idiomas.

## Estado atual

- 04/12/2026: repositório criado com a base: questões de produto, este arquivo, memória compartilhada, skills `/proxima-etapa` e `/registrar-memoria` e hook `SessionStart`. As 12 decisões estão abertas.
  - Próximo passo: etapa 0 (fundação).
