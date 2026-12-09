# Memória — Etapa 5c: Arquitetura de Computadores

Período: 09/12/2026. PR: #10.

## Resultado

- **Módulo** `content/modules/arquitetura-de-computadores/` (versão 1, fora do catálogo, 266 KB):
  - lições `partes-do-computador` (com o sistema operacional), `memorias-e-armazenamento` e `como-a-cpu-trabalha`, todas `draft`, sem narração e com `aiAssistance` sem revisão;
  - 13 perguntas (9 de escolha única com texto, 1 com imagem e 3 de montar a resposta), 14 termos no glossário, 11 fontes, 3 fotos de licença aberta (placa-mãe e HD aberto em CC BY-SA 3.0; processador em CC BY-SA 4.0);
  - BNCC: EF05CO05, EF15CO06 e EF05CO07, como recomposição no ensino médio;
  - validador: 0 erros, 10 avisos esperados (rascunho, sem professor, sem revisão, sem narração).
- **BNCC dos módulos da 5a e da 5b**, em commit separado: História da Computação com EF05CO10 e EM13CO09; História da Internet com EM13CO07, EF06CO07 e EF08CO06. O aviso `noBnccSkills` sumiu dos dois.
- Lista de revisão: seção nova em `docs/conteudo/revisao-professor.md` e seções de BNCC dos dois módulos anteriores reescritas, cada habilidade com a página do PDF.
- Sem mudança de código; todos os testes continuam passando.
- **Tempo:** pelo relógio do contêiner, cerca de 10 minutos depois do ok (19h50 às 20h00), com a mesma ressalva da 5b: o relógio parece andar devagar em relação ao trabalho feito. A maior parte foi a pesquisa das fontes (sobretudo uma fonte para o clock) e a espera pelo Wikimedia Commons. A revisão humana e a validação por professor não estão contadas.

## Decisões (e por quê)

Do stakeholder, em nome do Ryan, em 09/12/2026:

1. BNCC deste módulo: citar EF05CO05, EF15CO06 e EF05CO07 como recomposição no ensino médio, a validar com professor. **O módulo não tem habilidade própria do ensino médio**; o Ryan decide com o professor se ele entra no lançamento como recomposição.
2. Propor neste PR, num commit separado, as habilidades da 5a e da 5b, todas a validar. Registrar o endereço que funcionou e as páginas do PDF; não versionar o PDF.
3. Três lições; o sistema operacional fica na lição 1.

Do Claude:

- O campo `description` de cada habilidade traz o texto oficial, sem marcação. A marcação "recomposição, a validar" fica na lista do professor, porque o formato não tem campo para isso.
- História da Computação: nenhuma habilidade do ensino médio trata de história; EF05CO10 (recomposição) e EM13CO09 (ligação fraca, marcada para decidir).
- Fontes principais em português: aulas de Arquitetura de Computadores do Instituto Metrópole Digital (UFRN), a própria explicação oficial da BNCC (sistema operacional e binário) e o SI do Inmetro (hertz e giga). A conta "2,9 GHz = 2,9 bilhões de ciclos por segundo" usa o que está escrito na foto do processador.
- O monitor ficou só como saída, embora a aula do IMD o liste também como entrada. Está na lista do professor.
- Fotos com marca (Intel Celeron) mantidas, com o texto traduzido no texto alternativo; a lista do professor pergunta se ele prefere uma peça sem marca.

## Achados sobre o ambiente, as ferramentas e as fontes

- **PDF oficial da BNCC Computação que funcionou:** `https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf` (200, 1,4 MB, em 09/12/2026). Os endereços antigos continuam com 404, e o `basenacionalcomum.mec.gov.br` com 403. O PDF tem a tabela de referências cruzadas quebrada: o `pdftotext` avisa, mas extrai, e o texto sai sem espaços entre as palavras (o `pypdf` também). Por isso, os textos das habilidades foram reescritos com os espaços à mão.
- **Páginas do PDF (as do leitor):**
  - página 20: EF02CO04;
  - página 31: explicação da EF04CO05 (dois níveis de tensão; o "A" na tabela ASCII);
  - página 34: EF05CO05, EF05CO06 e EF05CO07;
  - página 35: explicações da EF05CO05 e da EF05CO07;
  - página 36: EF05CO10;
  - página 40: EF15CO05, EF15CO06 e EF15CO07;
  - página 44: EF06CO07;
  - página 52: EF08CO06;
  - página 62: as habilidades de 6º ao 9º ano por etapa (EF69CO07, EF69CO10);
  - página 66: EM13CO03;
  - página 68: EM13CO07 e EM13CO09.
- **No ensino médio**, as habilidades (EM13CO01 a 26) são organizadas por competência, não por eixo. Nenhuma trata de arquitetura nem de história da computação.
- **Fontes:**
  - Os PDFs das aulas do IMD/UFRN baixam direto, mas o índice do site pede login; os nomes dos arquivos foram achados por busca. O material diz "Todos os direitos reservados": só citamos, não copiamos texto nem figuras.
  - Intel (`intel.com` e `intel.com.br`) responde 403.
  - O PDF do SI no `gov.br/inmetro` dá 404; a cópia no `gov.br/suframa` funcionou.
- **Wikimedia Commons:** a API de busca deu 429 em 3 de 4 buscas. Duas miniaturas de 960 px deram 429 e baixaram depois de cerca de 20 s, num laço em segundo plano.

## Pendências

- **Ryan, com o professor:** decidir se o módulo de Arquitetura entra no lançamento como recomposição (não há habilidade do ensino médio).
- Validar com professor todas as habilidades propostas nos três módulos.
- Revisão humana do texto (Ryan) e validação por professor das 3 lições.
- Narração: etapa 11.

## Armadilhas

- O texto extraído do PDF da BNCC vem sem espaços: confira cada palavra ao copiar uma habilidade.
- `du -sh` superestima o tamanho do módulo (conta blocos); some os bytes dos arquivos.

## Próximo passo

As três reescritas estão em rascunho. Pela trilha de conteúdo, a próxima é a etapa 15 (Pensamento Computacional), que depende só da 5c. A etapa 2 (Figma) pode andar em paralelo e destrava a 9. Nenhuma lição entra no catálogo antes da revisão humana, da validação por professor e da narração (etapa 11).

## Aprovação

- 09/12/2026: o stakeholder, em nome do Ryan, mesclou o PR #10 com o CI verde e aprovou as decisões do Claude na 5c: texto oficial das habilidades no campo `description`, monitor só como dispositivo de saída e foto do processador sujeita à preferência do professor. As 9 lições dos três módulos seguem em `draft`, sem campos de revisão.
- Continua pendente com o Ryan: decidir com o professor se Arquitetura de Computadores entra no lançamento como recomposição.
