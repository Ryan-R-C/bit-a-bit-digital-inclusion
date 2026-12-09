# Memória — Etapa 5b: História da Internet

Período: 09/12/2026. PR: #9.

## Resultado

- **Módulo** `content/modules/historia-da-internet/` (versão 1, fora do catálogo, 144 KB):
  - lições `arpanet`, `nasce-a-web` e `internet-no-brasil`, todas `draft`, sem narração e com `aiAssistance` sem revisão;
  - 12 perguntas (8 de escolha única com texto, 1 com imagem e 3 de montar a resposta), 8 termos no glossário, 7 fontes (Internet Society, DARPA, Computer History Museum, duas páginas do CERN, RNP e NIC.br), 2 imagens CC BY-SA 3.0 (painel do primeiro IMP e o primeiro servidor da Web);
  - validador: 0 erros, 11 avisos esperados (rascunho, BNCC vazia, sem professor, sem revisão, sem narração).
- Lista de revisão: seção nova em `docs/conteudo/revisao-professor.md`, com "O que mudou em relação ao que foi ensinado em 2024".
- Sem mudança de código; todos os testes continuam passando.
- **Tempo:** pelo relógio do contêiner, cerca de 6 minutos depois do ok (19h34 às 19h40). O relógio pareceu andar devagar em relação ao trabalho feito, então trate o número com cautela. A maior parte foi a pesquisa das fontes e a espera pelo Wikimedia Commons. A revisão humana e a validação por professor não estão contadas.

## Decisões (e por quê)

Do stakeholder, em nome do Ryan, em 09/12/2026:

1. Três lições. Pacotes e TCP/IP ficam para o módulo "Como a internet e os dados funcionam", depois do lançamento (a lição 1 só cita os pacotes em uma frase, para explicar por que a rede continuava funcionando).
2. Corrigir na lição 1, com a fonte, o mito de que a ARPANET foi criada para resistir a uma guerra nuclear (estava no TCC) e registrar a correção na lista do professor.
3. Na lição 3, só o que a RNP e o NIC.br dizem; datas divergentes vão para a lista do professor.

Do Claude:

- Divergência 1991 (NIC.br) × 1992 (RNP) sobre a chegada da internet: a lição mostra as duas, cada uma atribuída à sua fonte.
- A mensagem "LO" (história conhecida) ficou de fora: nenhuma fonte citada a traz. A lição usa o que o Computer History Museum diz: a primeira tentativa travou o computador do SRI.
- Imagens com texto na própria peça (placa do IMP, etiqueta do servidor) foram mantidas, com o texto traduzido no texto alternativo. Diferente da legenda cortada na 5a: aqui o texto é parte do objeto e não contradiz a fonte.

## Achados sobre o ambiente, as ferramentas e as fontes

- PDF da BNCC no MEC: os endereços do `gov.br/mec` agora respondem 404 (`{"error_type": "NotFound"}`) e o `basenacionalcomum.mec.gov.br` continua 403.
- Wikimedia Commons: o arquivo original deu 429 três vezes, mesmo depois de 2 minutos; a miniatura de tamanho padrão (`/thumb/.../960px-...`, o tamanho da prévia da página) baixou na hora. Outros tamanhos de miniatura também deram 429.
- A página do CERN mudou para `home.cern/science/computing/the-birth-of-the-web/` (o endereço antigo `birth-web` dá 404).
- O conteúdo do site do NIC.br está em CC BY-SA 4.0 (rodapé da página), caso se queira citar trechos.

## Aprovação

Aprovado pelo stakeholder, em nome do Ryan, depois do merge do PR #9 (CI verde): o trabalho da 5b e a correção do mito da guerra nuclear. As lições seguem em `draft`, sem campos de revisão preenchidos.

## Pendências

- Revisão humana do texto (Ryan) e validação por professor das 3 lições.
- BNCC: tentar de novo o PDF oficial na 5c.
- Narração: etapa 11.

## Armadilhas

- Descrições do Commons podem ter erros (a da foto do servidor diz que a Web foi inventada "em 1991"); use só a fonte oficial para os fatos.

## Próximo passo

Etapa 5c (Arquitetura de Computadores). A etapa 2 (Figma) pode andar em paralelo.
