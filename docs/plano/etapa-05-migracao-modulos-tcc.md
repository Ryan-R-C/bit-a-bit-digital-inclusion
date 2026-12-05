# Etapa 5 — Migração dos três módulos do TCC

**Objetivo:** trazer História da Computação, História da Internet e Arquitetura de Computadores para o formato novo, revisados.
**Depende de:** etapa 4. **Decisões que bloqueiam:** 6. **Pré-requisito:** o export do MongoDB do TCC (pendência da etapa 1). **Branch:** `etapa-05/migracao-modulos-tcc`.

## Tarefas

- [ ] Receber o export (`mongoexport` das coleções `tasks`, `subtasks`, `questions`, `options`) fora do repositório; nunca versionar o dump bruto.
- [ ] Script de conversão descartável (fora do repo ou em `ferramentas/`, sem dados) do formato do Mongo para o pacote novo.
- [ ] Para cada uma das 14 lições: corrigir a escrita; conferir cada afirmação numa fonte confiável e registrá-la; escrever a versão simplificada; marcar o que precisa de professor.
- [ ] Mapear cada módulo às habilidades da BNCC Computação do ensino médio **a partir do documento oficial** (nunca de memória) e marcar para validação.
- [ ] Imagens: identificar a origem e a licença de cada uma; trocar as de licença incerta; guardar a cópia no pacote; escrever o texto alternativo.
- [ ] Rodar o validador da etapa 4.
- [ ] Lista para o professor revisor em `docs/conteudo/revisao-professor.md`.

## Critério de pronto

Os três módulos aprovados pelo validador; todas as afirmações com fonte; nenhuma imagem sem licença conhecida.

## Se o banco não for recuperado

Os módulos são reescritos a partir das capturas de tela do TCC e das fontes, e o trabalho cresce: dividir em uma etapa por módulo (5a, 5b, 5c) e avisar no plano.
