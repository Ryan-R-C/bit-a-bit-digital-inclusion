# Memória — Etapa 5a: História da Computação

Período: 09/12/2026. PR: #8.

## Resultado

- **Validador** (`packages/content`, 102 testes):
  - lição `draft` num módulo do catálogo é erro (`draftInCatalog`);
  - módulo fora do catálogo com todas as lições `draft` só gera o aviso `unpublishedDraft`; com alguma `ready`, continua `notInCatalog` (erro);
  - em `draft`, `aiAssistance` sem `reviewedBy` e `reviewedOn` gera só o aviso `aiNotReviewed`; com só um dos dois, é erro; em `ready`, os dois são obrigatórios;
  - a lição 2 do exemplo passou a `ready`, com narração (`media/example-lesson-2.opus`), e o catálogo do exemplo foi refeito.
- **Módulo** `content/modules/historia-da-computacao/` (versão 1, fora do catálogo, 200 KB):
  - lições `eniac`, `programadoras-do-eniac` e `computador-pessoal` (com o Patinho Feio da Poli-USP), todas `draft`, sem narração e com `aiAssistance` sem revisão;
  - 11 perguntas (7 de escolha única com texto, 1 com imagem e 3 de montar a resposta), 6 termos no glossário, 8 fontes, 2 imagens;
  - validador: 0 erros, 11 avisos esperados (rascunho, BNCC vazia, sem professor, sem revisão, sem narração).
- Lista de revisão: `docs/conteudo/revisao-professor.md`, com cada ponto a conferir.
- **Tempo:** cerca de 25 minutos de trabalho do Claude depois do ok (15h26 às 15h50), incluindo a mudança no validador. A pesquisa das fontes e das imagens levou a maior parte. A revisão humana e a validação por professor não estão contadas e devem ser o gargalo das etapas 5b, 5c, 15 e 16.

## Decisões (e por quê)

Do stakeholder, em nome do Ryan, em 09/12/2026:

1. Módulo do catálogo só tem lições `ready`. Fora do catálogo, módulo só com `draft` é rascunho não publicado (aviso).
2. RN-12: "pacote" é o módulo publicado. Em `draft`, `reviewedBy` e `reviewedOn` podem faltar, com aviso. **Regra firme: só quem revisou de fato (o Ryan ou o professor) preenche esses campos e `teacherValidation`; nem o Claude nem o stakeholder.**
3. Três lições. Na lição 3, um trecho sobre o primeiro computador feito no Brasil, só com fonte oficial.

Do Claude:

- Nenhuma foto que aparece nas capturas do TCC, mesmo de domínio público (RN-11): ficaram de fora as fotos do ENIAC que o TCC usava. Entraram a troca de válvula (Exército dos EUA, domínio público, com a legenda em inglês cortada porque dizia 19 mil válvulas e a fonte diz 18 mil) e o primeiro mouse (SRI, CC BY-SA 3.0).
- Onde as fontes divergem, a lição diz só o que a fonte citada diz ("a USP aponta o Patinho Feio como o primeiro computador brasileiro"; "num concurso de 1986, o Kenbak-1 foi escolhido") e a divergência vai para a lista do professor.
- `credits` do módulo registra "Rascunho do texto com IA (aguardando revisão humana)".

Aprovadas pelo stakeholder, em nome do Ryan, depois do merge do PR #8: a frase do Patinho Feio atribuída à USP, a imagem do SRI em CC BY-SA 3.0 com crédito e o hook pelo índice. A BNCC fica pendente até o PDF do MEC responder; tentar de novo em cada etapa de conteúdo.

## Achados sobre o ambiente, as ferramentas e as fontes

- O site do MEC (`gov.br/mec`) respondeu "Acesso Temporariamente Interrompido" ao PDF do Complemento à BNCC (Computação), mesmo com outro User-Agent; `basenacionalcomum.mec.gov.br` deu 403. As cópias em sites de secretarias estaduais não são o documento oficial; não foram usadas.
- A API do Wikimedia Commons deu 429 (limite por IP compartilhado). As páginas `commons.wikimedia.org/wiki/File:...` e os arquivos originais em `upload.wikimedia.org` funcionaram; miniaturas com tamanho fora da lista dão 400.
- `cwebp` não está instalado; o Pillow (Python) converte para WebP.
- Fontes boas e acessíveis: Penn Engineering (ENIAC e as programadoras), Computer History Museum (Revolution), SRI, Jornal da USP e Revista Pesquisa FAPESP.

## Regras de implementação que não estão nas RN

- Cada parágrafo, termo do glossário e pergunta cita `sourceIds`. Conversões e definições feitas por nós (pés para metros, tradução da sigla, definições do glossário) vão para a lista do professor.
- Imagem com texto embutido é cortada ou trocada (o texto não é acessível e pode contradizer a fonte).
- Para mudar arquivos de um módulo do catálogo, recalcule `sizeBytes` e `sha256` (o validador mostra o hash certo).

## Pendências

- Revisão humana do texto (Ryan) e validação por professor das 3 lições.
- Habilidades da BNCC Computação: tentar de novo o PDF oficial do MEC e mapear a partir dele.
- Narração: etapa 11. Só então as lições podem ficar `ready` e o módulo entrar no catálogo.

## Armadilhas

- A RN-11 vale para a foto, não só para o arquivo: baixar de novo uma foto de domínio público que o TCC usava ainda é reaproveitar imagem do TCC.
- O hook `SessionStart` escolhia a "memória da última etapa" pela ordem do nome (`etapa-08` vinha depois de `etapa-05a`). Agora usa a última linha do índice em `docs/memoria/README.md`: mantenha o índice em ordem cronológica.
- `durationSeconds` e `audio` não entram em lições sem narração; não invente valores.

## Próximo passo

Etapa 5b (História da Internet). A etapa 2 (Figma) pode andar em paralelo.
