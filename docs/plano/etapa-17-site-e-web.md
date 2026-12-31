# Etapa 17 — Site e web

**Objetivo:** site em HTML (apresentação, guia do professor, política de privacidade) e o app Flutter em `/app`, testados nos computadores do laboratório.
**Depende de:** etapas 12 e 14. **Decisões que bloqueiam:** 12 (nome e domínio, adiada). As decisões 1 e 10 estão fechadas. **Branch:** `etapa-17/site-e-web`.

## Tarefas

- [x] Site estático em HTML e CSS, sem JavaScript obrigatório, em `site/`: apresentação, guia do professor, política de privacidade (rascunho para validação jurídica). Feito em rascunho, sem publicar (PR #19).
- [ ] Build web do app servido em `/app`, com cache para funcionar depois do primeiro acesso; testar os modos JavaScript e WebAssembly. Feito no PR do branch `etapa-17/web-app-offline`: o app abre sem rede depois da primeira visita, sob `/app/`, conferido em JavaScript e WebAssembly no Chromium (`docs/web.md`); Firefox, Safari e os computadores do laboratório não foram testados. A hospedagem espera a decisão 12.
- [ ] Hospedagem estática e deploy pelo CI.
- [ ] Lighthouse (acessibilidade e desempenho) no site e no app; teste com leitor de tela na web e registro das limitações. Lighthouse e árvore de acessibilidade medidos localmente no branch `etapa-17/lighthouse` (`docs/lighthouse.md`); falta o teste com NVDA/TalkBack.
- [ ] Roteiro para testar nos computadores do laboratório (navegador e versão, tempo de carga, uso offline) e registro do resultado. Roteiro escrito em `docs/lab-test-script.md` (em inglês, pela regra 7 do `CLAUDE.md`); falta executar na escola e registrar o resultado na memória. Quem executa, o endereço (precisa de HTTPS para o uso offline) e a autorização da escola ficam com o Ryan.

## Andamento

Só o primeiro item foi feito: o site está em rascunho em `site/` e não foi publicado. A etapa depende das etapas 12 e 14 e da decisão 12 (nome e domínio, adiada), e o site não vai ao ar por enquanto, pela decisão do Ryan de 18/12/2026, que também tirou do site o nome da escola e a cidade até haver autorização por escrito. A política de privacidade continua à espera da validação jurídica.

## Critério de pronto

Site publicado com acessibilidade ≥ 95 no Lighthouse; relatório do laboratório na memória.
