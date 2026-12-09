# Revisão por professor

Lista do que um professor precisa conferir antes de cada lição sair de `draft` (RN-09, RN-10 e RN-12). Ao validar, **a própria pessoa** preenche `teacherValidation` na lição (nome ou iniciais e data). O mesmo vale para `aiAssistance.reviewedBy` e `reviewedOn`: só quem revisou de fato preenche, nunca o Claude nem o stakeholder (decisão de 09/12/2026).

Para uma lição ficar `ready`, falta também a narração (etapa 11). Um módulo só entra no `content/catalog.json` com todas as lições `ready`.

## História da Computação (`content/modules/historia-da-computacao/`)

Rascunho feito com IA (Claude) na etapa 5a, em 09/12/2026, a partir das capturas de tela do TCC e das fontes listadas em `module.json`. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana e sem habilidades da BNCC.

### Para todas as lições

- [ ] Linguagem adequada para alunos de 15 a 17 anos (frases curtas, termos explicados no glossário).
- [ ] Leitura simplificada fiel ao texto principal.
- [ ] Perguntas: a opção certa é a única certa; as erradas não confundem de propósito; a explicação ajuda depois do erro (RN-19).
- [ ] Em "montar a resposta", a ordem certa é a da `answer` (RN-16).
- [ ] Textos alternativos das imagens descrevem o que importa para a lição.

### Lição 1: O ENIAC, um computador do tamanho de uma sala (`eniac`)

- [ ] **Tamanho:** a fonte (Penn Engineering) diz sala de 30 por 50 pés; a lição converte para "cerca de 9 por 15 metros". O TCC dizia "180 m²", que não bate com a fonte (30 × 50 pés ≈ 139 m²). Conferir a conversão.
- [ ] **Válvulas:** Penn Engineering diz 18 mil; outras fontes falam em mais de 17 mil ou em 19 mil (a legenda original da foto, que foi cortada). A lição usa 18 mil.
- [ ] **Data:** a lição diz "anunciado em 14 de fevereiro de 1946" (Penn). Algumas fontes citam a dedicação formal em 15 de fevereiro.
- [ ] **"Primeiro computador eletrônico de uso geral":** é a formulação da Penn. O TCC dizia "a primeira máquina considerada um computador"; a versão nova evita essa afirmação, que é discutível.
- [ ] Tradução da sigla: "Integrador e Computador Numérico Eletrônico" (tradução nossa de "Electronic Numerical Integrator and Computer").
- [ ] Termo do glossário "Computador de uso geral": a definição é nossa, a partir da fonte.

### Lição 2: As programadoras do ENIAC (`programadoras-do-eniac`)

- [ ] Nomes completos das seis programadoras, conforme Penn Engineering.
- [ ] "Quatro delas se formaram em Matemática": contagem nossa a partir da página da Penn (Kathleen McNulty, Jean Jennings, Frances Bilas e Ruth Lichterman). A página não diz o curso de Marlyn Wescoff.
- [ ] Termo do glossário "Breakpoint": a fonte só diz que Betty Holberton é lembrada por inventar os breakpoints na depuração; a definição é nossa.
- [ ] A lição não usa as fotos das programadoras que o TCC usava (RN-11). Se o professor quiser uma foto delas, escolher outra, de licença aberta.

### Lição 3: Do laboratório para casa: o computador pessoal (`computador-pessoal`)

- [ ] **Pergunta do TCC** ("instituto que criou a apresentação que inspirou a Xerox e a Apple"): a resposta é o SRI. A fonte do SRI diz que a demonstração influenciou Apple, Microsoft e Xerox.
- [ ] **Primeiro computador pessoal:** o tema é discutível. A lição diz só o que a fonte diz: num concurso de 1986 de um museu de Boston, o Kenbak-1 foi escolhido. O Computer History Museum também cita o Micral (1973) como o primeiro com microprocessador, e o Altair 8800 (1975) costuma ser lembrado; a lição não fala deles.
- [ ] **Patinho Feio:** o Jornal da USP e a Revista Pesquisa FAPESP o chamam de "primeiro computador brasileiro"; a Pesquisa FAPESP de 2002 diz "primeiro minicomputador brasileiro". Há textos não oficiais que citam uma máquina anterior do ITA ("Zezinho", 1961), sem fonte oficial encontrada. Por isso a lição diz "A USP aponta o Patinho Feio como o primeiro computador brasileiro". Conferir a formulação.
- [ ] "Cisne Branco", distrator da pergunta de montar, é o nome do projeto que, segundo a Pesquisa FAPESP, seria o primeiro computador brasileiro e não foi concluído. A explicação da pergunta não fala dele; decidir se vale explicar.
- [ ] Termo do glossário "Computador pessoal": definição nossa.

### BNCC Computação

- [ ] **Pendente:** o documento oficial (Anexo ao Parecer CNE/CEB nº 2/2022, Computação — Complemento à BNCC) não pôde ser baixado do site do MEC em 09/12/2026 (resposta "Acesso Temporariamente Interrompido"). O campo `bncc` do módulo está vazio. Quando o documento estiver acessível, mapear as habilidades do ensino médio **a partir dele** e marcar cada uma como "validar com professor".

### Imagens

| Imagem | Licença | Origem |
|---|---|---|
| `media/eniac-changing-a-tube.webp` | Domínio público (foto do Exército dos EUA) | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:ENIAC-changing_a_tube.jpg); legenda original cortada |
| `media/sri-first-mouse-prototype.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:SRI_Computer_Mouse.jpg), SRI International |

Nenhuma das duas aparece nas capturas de tela do TCC (RN-11). As fotos do ENIAC que o TCC usava (uma vista da sala com um homem diante dos painéis, as duas programadoras ao lado da máquina e as quatro mulheres segurando painéis) ficaram de fora.

## História da Internet (`content/modules/historia-da-internet/`)

Rascunho feito com IA (Claude) na etapa 5b, em 09/12/2026, a partir da captura de tela do TCC ("Como surgiu a Internet?") e das fontes listadas em `module.json`. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana e sem habilidades da BNCC.

Valem os mesmos itens de "Para todas as lições" do módulo História da Computação.

### O que mudou em relação ao que foi ensinado em 2024

A lição do TCC dizia que a ARPANET era "uma rede de comunicação de computadores com finalidades militares" e que ela existia "para segurança, caso houvesse algum acidente com a máquina a informação ainda existiria em outros computadores". A versão nova corrige e detalha:

- [ ] **Mito da guerra nuclear (corrigido a pedido do stakeholder):** a Internet Society diz que a ideia de que a ARPANET foi feita para resistir a uma guerra nuclear é um boato, que veio de um estudo separado da RAND. A lição 1 diz isso com a fonte.
- [ ] **Objetivo da ARPANET:** a lição diz que ela ligava centros de pesquisa para trocar informações e compartilhar computadores caros (Internet Society e DARPA). A DARPA também cita "comunicações seguras" entre os objetivos; a lição não usa "finalidades militares", porque as fontes falam de uma agência de pesquisa do Departamento de Defesa ligando centros de pesquisa.
- [ ] **Continuar funcionando quando um computador falha:** a DARPA explica que isso levou aos pacotes. A lição mantém a ideia do TCC, mas sem ligá-la à guerra.
- [ ] **Sigla:** o TCC dizia "Rede de Agencias de Projetos de Pesquisa Avançada". A lição explica só a sigla ARPA (Advanced Research Projects Agency) com a tradução nossa "Agência de Projetos de Pesquisa Avançada".
- [ ] A foto da tela do TCC (pessoas num terminal com impressora) não foi usada (RN-11).

### Lição 1: ARPANET, a primeira rede (`arpanet`)

- [ ] **Datas:** primeiro computador ligado em setembro de 1969 (Internet Society); primeira ligação UCLA→SRI em 29/10/1969 (Computer History Museum e DARPA). A Internet Society diz "um mês depois", sem dia.
- [ ] **Primeira tentativa travou o SRI:** é o que diz o Computer History Museum. A história conhecida da mensagem "LO" não foi usada, porque nenhuma das fontes citadas a traz.
- [ ] **IMP como primeiro roteador:** a DARPA chama os IMPs de "os primeiros roteadores". A explicação "aparelhos que encaminham as mensagens na rede" é nossa.
- [ ] **E-mail em 1972:** a Internet Society diz que Ray Tomlinson, da BBN, escreveu em março de 1972 o programa básico de e-mail, e que o e-mail foi a maior aplicação da rede por mais de uma década.
- [ ] Definições do glossário ("Rede de computadores", "Pacote", "E-mail"): nossas, a partir das fontes.

### Lição 2: A Web nasce (`nasce-a-web`)

- [ ] **Internet × Web:** a Internet Society diz que a internet é uma infraestrutura geral, sobre a qual surgiram novas aplicações, como a Web. A frase "a Web é um serviço que funciona sobre a internet" é a nossa forma de dizer isso.
- [ ] **Datas da Web (CERN):** proposta em março de 1989; primeiro servidor e navegador no fim de 1990; software liberado para colegas do CERN em março de 1991 e anunciado em agosto de 1991; domínio público em 30/04/1993. A lição usa 1989 como ano da invenção, como o CERN.
- [ ] **Domínio público:** a lição diz "liberado para todo mundo usar". Conferir se a explicação é suficiente.
- [ ] **Etiqueta do servidor:** tradução nossa de "This machine is a server. DO NOT POWER IT DOWN!!".
- [ ] A descrição da foto no Wikimedia Commons diz que Berners-Lee inventou a Web "em 1991"; a lição segue o CERN (1989). A descrição não é usada no app.
- [ ] Definições do glossário ("Web", "Hipertexto", "Navegador", "Servidor"): nossas, a partir das fontes.

### Lição 3: A internet chega ao Brasil (`internet-no-brasil`)

Só usa o que a RNP e o NIC.br dizem.

- [ ] **Data da chegada (divergência):** o NIC.br diz que em 1991 "logou-se pela primeira vez o acesso à Internet, e de forma permanente". A RNP diz que em 1992 "a internet chega ao Brasil", com a primeira rede alcançando dez estados e o Distrito Federal. A lição mostra as duas versões, atribuídas a cada fonte. Decidir se fica assim.
- [ ] **1989:** o domínio .br delegado à equipe da Fapesp (NIC.br) e a criação da RNP pelo CNPq em setembro (RNP). A RNP se chamava "Rede Nacional de Pesquisa" no início; hoje é "Rede Nacional de Ensino e Pesquisa".
- [ ] **1995:** abertura da internet comercial (RNP) e criação do CGI.br (NIC.br).
- [ ] **ECO-92:** o NIC.br fala do "terceiro setor"; a lição diz "organizações da sociedade". O NIC.br também cita as BBSs, que a lição não menciona.
- [ ] **Números de domínios:** 851 em janeiro de 1996 e mais de 7.500 em dezembro (NIC.br).
- [ ] Definição do glossário "Domínio": nossa.

### BNCC Computação

- [ ] **Pendente**, como no módulo anterior. Em 09/12/2026, na etapa 5b, os endereços do PDF no `gov.br/mec` responderam "não encontrado" e o `basenacionalcomum.mec.gov.br` respondeu 403.

### Imagens

| Imagem | Licença | Origem |
|---|---|---|
| `media/first-imp-front-panel.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Interface_Message_Processor_Front_Panel.jpg), FastLizard4; miniatura de 960 px (o original deu erro 429) |
| `media/first-web-server.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:First_Web_Server.jpg), Coolcaesar |
Nenhuma aparece nas capturas de tela do TCC (RN-11). As duas têm texto em inglês na própria peça (placa do IMP e etiqueta do servidor); o texto alternativo traduz o que importa. Conferir se fica claro para o aluno.
