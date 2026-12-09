# Memória — Etapa 15: módulo Pensamento Computacional

Período: 09/12/2026. PR: #11.

## Resultado

- `content/modules/pensamento-computacional/` (versão 1, cerca de 42 KB), rascunho fora do catálogo:
  - Lição 1, `decompor-problemas`: definição oficial de pensamento computacional, decomposição e vantagens, café da manhã (exemplo da BNCC), festa na escola (exemplo nosso) e refinamento.
  - Lição 2, `padroes-e-generalizacao`: padrões em figuras e em números, generalização (área do retângulo, média), variáveis e instâncias, reúso.
  - Lição 3, `algoritmos`: sequência, repetição (com número conhecido, com condição e aninhada), seleção (semáforo), custo dos algoritmos e criptografia, organização que facilita a busca.
  - 14 perguntas: 9 de escolha com texto, 2 de escolha com imagem e 3 de montar a resposta; 12 termos no glossário; 2 fontes (`bncc-computacao` e `parecer-cne-ceb-2-2022`).
  - 10 figuras próprias em CC BY 4.0 (3 sequências e 7 opções), WebP sem perdas, de 88 B a 1,2 KB.
- `tool/content/draw_pattern_figures.py`: desenha as figuras de novo; a saída é determinística (conferido com SHA-256).
- Seção nova em `docs/conteudo/revisao-professor.md`, com a página de cada afirmação.
- Validador: 0 erros e 40 avisos (os 10 esperados por módulo em rascunho). Testes: content 102, domain 116, data 60, design_system 5, app 18; formatação e análise sem problemas.
- Tempo: cerca de 5 minutos depois do ok, pelo relógio do contêiner (20:12 a 20:17). O relógio parece andar devagar em relação ao trabalho feito, como na 5b e na 5c.

## Decisões (e por quê)

- **BNCC (stakeholder):** EM13CO01, EM13CO02 e EM13CO03 como principais; EF15CO04, EF06CO06 e EF15CO02 como recomposição; todas a validar com professor, com página do PDF. EM13CO04 e EM13CO05 ficam para um módulo futuro.
- **Figuras (stakeholder):** ilustração própria em CC BY 4.0, com crédito ao projeto; o script fica no repositório para gerar de novo; texto alternativo descreve o padrão sem dar a resposta; nenhum padrão depende de cor.
- **Sem tipo novo de pergunta (stakeholder).** Como a pergunta não tem imagem no enunciado, a sequência aparece no corpo da lição, e o enunciado das perguntas de imagem repete a sequência em texto (Claude).
- **Só fontes oficiais (Claude):** os exemplos da própria BNCC (café da manhã, área do retângulo, janelas do prédio, semáforo, ás na pilha de cartas) cobrem o módulo; os poucos exemplos nossos estão marcados na lista do professor.
- **Os "quatro pilares" (decomposição, padrões, abstração e algoritmos) não foram usados (Claude):** a origem acadêmica (Brackmann, 2017) não foi lida na fonte. O Parecer fala em decomposição, generalização e transformação (página 28), e o módulo segue o Parecer e a BNCC.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Parecer CNE/CEB nº 2/2022**, texto do relator: `https://www.gov.br/mec/pt-br/cne/pdf/bncc-ensino-medio/parecer-cne-ceb-no-2-2022-aprovado-em-17-de-fevereiro-de-2022` (34 páginas). O PDF não foi versionado. Páginas usadas:
  - 14: definição de pensamento computacional e dos três eixos;
  - 27: algoritmo como "sequência finita de procedimentos" e padrões para generalizar (citando a BNCC de Matemática);
  - 28: técnicas de decomposição, generalização e transformação.
- **Anexo da BNCC Computação** (mesmo endereço da 5c). Páginas usadas nesta etapa:
  - 7: completar sequências de figuras (educação infantil);
  - 21, 23 e 31: repetição com número conhecido, com condição e aninhada;
  - 35: seleção e o semáforo (EF05CO04);
  - 38 e 39: EF15CO02 e EF15CO04, com explicações (decomposição, café da manhã, condições);
  - 42 e 43: EF06CO04 e EF06CO06, com explicações (área do retângulo, média, variáveis, ás na pilha de cartas);
  - 66 e 67: EM13CO01 a EM13CO06, com explicações.
- **BNCC+ (UFPA, 2026)**, TCC de Sistemas de Informação, 16 páginas: app em Flutter que organiza materiais por eixo da BNCC, com perfis de aluno e professor e o documento oficial dentro do app. Foi avaliado só por um professor de Matemática, com questionário adaptado do SUS e sem escore. Não foi usado com alunos nem mediu aprendizagem. A sugestão do avaliador foi ampliar os materiais para outras etapas. Para nos diferenciar: desafios com correção e explicação, offline, acessibilidade e teste com alunos (etapas 3, 19 e 21).
- `ImageFont.load_default(size=...)` do Pillow 13 desenha o ponto de interrogação sem fonte externa.

## Regras de implementação que não estão nas RN

- Figura nova ou alterada: mude o script e o texto alternativo no `module.json` juntos, rode o script e depois o validador.
- Sequências em escala 1 (a de formas tem 1016 px, perto do limite de 1024); opções em escala 2 (240 px).

## Pendências

- Revisão humana (Ryan) e validação por professor das 3 lições e das 6 habilidades.
- Narração: etapa 11.
- Crédito "Projeto Bit a Bit" nas figuras: atualizar quando a decisão 12 fechar.
- EM13CO04 e EM13CO05: candidatas a módulo futuro.

## Armadilhas

- Na pergunta de montar a resposta, a ordem conta (RN-16): evite respostas com duas ordens corretas (por exemplo, "base × altura" e "altura × base").
- O texto extraído dos PDFs do MEC vem sem espaços: confira cada habilidade.

## Aprovação

O PR #11 foi mesclado na `main` pelo stakeholder, com o CI verde, e as decisões do Claude nesta etapa foram aprovadas. As 12 lições dos quatro módulos seguem em `draft`, sem campos de revisão; o script das figuras fica em `tool/content/`.

## Próximo passo

Pela trilha de conteúdo, a etapa 16 (Segurança e Golpes), que depende da 15. A etapa 2 (Figma) pode andar em paralelo e destrava a 9. Nenhuma lição entra no catálogo antes da revisão humana, da validação por professor e da narração (etapa 11).
