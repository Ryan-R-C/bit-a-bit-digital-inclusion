# Perguntas e correção

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-14 | Há três tipos de pergunta: escolha única com texto, escolha única com imagem e montar a resposta com palavras. Um tipo novo exige mudar estas regras. | Inventário | — |
| RN-15 | Na escolha única (texto ou imagem), a resposta está certa quando a opção escolhida é a opção correta. Cada pergunta tem exatamente uma opção correta. | Inventário; Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (exatamente uma) | — |
| RN-16 | Em "montar a resposta", a resposta está certa só quando as palavras escolhidas são exatamente as da resposta, **na mesma ordem**. Palavras a mais (distratores) ou a menos tornam a resposta errada. | stakeholder, em nome do Ryan; Inventário (distratores) | professor |
| RN-17 | Cada resposta está certa ou errada; não há acerto parcial. | Inventário | professor |
| RN-18 | Não dá para enviar uma resposta vazia. O resultado de uma pergunta nunca é herdado da pergunta anterior. | Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (corrige o defeito 3 do inventário) | — |
| RN-19 | Depois de cada erro, o app mostra a resposta certa e uma explicação curta. Por isso, toda pergunta tem explicação no pacote. | stakeholder, em nome do Ryan; Inventário (campo `description` existia e não era usado) | professor |
| RN-20 | O resultado de cada resposta é indicado por texto e ícone, nunca só por cor, e é anunciado ao leitor de tela. | CLAUDE.md, regra 2; Inventário (layout) | — |
