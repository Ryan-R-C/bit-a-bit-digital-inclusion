# Revisão por professor

Lista do que um professor precisa conferir antes de cada lição sair de `draft` (RN-09, RN-10 e RN-12). Ao validar, **a própria pessoa** preenche `teacherValidation` na lição (nome ou iniciais e data). O mesmo vale para `aiAssistance.reviewedBy` e `reviewedOn`: só quem revisou de fato preenche, nunca o Claude nem o stakeholder (decisão de 09/12/2026).

Para uma lição ficar `ready`, falta também a narração (etapa 11). Um módulo só entra no `content/catalog.json` com todas as lições `ready`.

## História da Computação (`content/modules/historia-da-computacao/`)

Rascunho feito com IA (Claude) na etapa 5a, em 09/12/2026, a partir das capturas de tela do TCC e das fontes listadas em `module.json`. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana. As habilidades da BNCC foram propostas na etapa 5c e precisam ser validadas.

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

Propostas na etapa 5c (09/12/2026), a partir do [anexo ao Parecer CNE/CEB nº 2/2022](https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf). Nenhuma habilidade do ensino médio trata da história da computação; as duas abaixo são as mais próximas.

- [ ] **EF05CO10** (5º ano, eixo Cultura Digital, como recomposição): "Expressar-se crítica e criativamente na compreensão das mudanças tecnológicas no mundo do trabalho e sobre a evolução da sociedade." Página 36 do PDF.
- [ ] **EM13CO09** (ensino médio): "Identificar tecnologias digitais, sua presença e formas de uso, nas diferentes atividades no mundo do trabalho." Página 68 do PDF. A ligação é fraca: as lições falam do ENIAC, das programadoras e do computador pessoal, não do mundo do trabalho de hoje. Decidir se fica.

### Imagens

| Imagem | Licença | Origem |
|---|---|---|
| `media/eniac-changing-a-tube.webp` | Domínio público (foto do Exército dos EUA) | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:ENIAC-changing_a_tube.jpg); legenda original cortada |
| `media/sri-first-mouse-prototype.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:SRI_Computer_Mouse.jpg), SRI International |

Nenhuma das duas aparece nas capturas de tela do TCC (RN-11). As fotos do ENIAC que o TCC usava (uma vista da sala com um homem diante dos painéis, as duas programadoras ao lado da máquina e as quatro mulheres segurando painéis) ficaram de fora.

## História da Internet (`content/modules/historia-da-internet/`)

Rascunho feito com IA (Claude) na etapa 5b, em 09/12/2026, a partir da captura de tela do TCC ("Como surgiu a Internet?") e das fontes listadas em `module.json`. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana. As habilidades da BNCC foram propostas na etapa 5c e precisam ser validadas.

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

Propostas na etapa 5c (09/12/2026), a partir do mesmo PDF oficial.

- [ ] **EM13CO07** (ensino médio): "Compreender as diferentes tecnologias, bem como equipamentos, protocolos e serviços envolvidos no funcionamento de redes de computadores, identificando suas possibilidades de escala e confiabilidade." Página 68 do PDF. O módulo toca em equipamentos (IMP, servidor), pacotes e serviços (e-mail, Web), mas pelo lado histórico.
- [ ] **EF06CO07** (6º ano, como recomposição): "Entender o processo de transmissão de dados, como a informação é quebrada em pedaços, transmitida em pacotes através de múltiplos equipamentos, e reconstruída no destino." Página 44 do PDF. A lição 1 explica os pacotes em um parágrafo.
- [ ] **EF08CO06** (8º ano, como recomposição): "Entender como é a estrutura e funcionamento da internet." Página 52 do PDF.

### Imagens

| Imagem | Licença | Origem |
|---|---|---|
| `media/first-imp-front-panel.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Interface_Message_Processor_Front_Panel.jpg), FastLizard4; miniatura de 960 px (o original deu erro 429) |
| `media/first-web-server.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:First_Web_Server.jpg), Coolcaesar |
Nenhuma aparece nas capturas de tela do TCC (RN-11). As duas têm texto em inglês na própria peça (placa do IMP e etiqueta do servidor); o texto alternativo traduz o que importa. Conferir se fica claro para o aluno.

## Arquitetura de Computadores (`content/modules/arquitetura-de-computadores/`)

Rascunho feito com IA (Claude) na etapa 5c, em 09/12/2026, a partir do texto da tela inicial do TCC ("Sabe o que faz a memória RAM, memória ROM e a CPU?") e das fontes listadas em `module.json`. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana. As habilidades da BNCC estão propostas, mas precisam ser validadas (ver abaixo).

Valem os mesmos itens de "Para todas as lições" do módulo História da Computação.

### O que mudou em relação a 2024

- [ ] No TCC, o módulo tinha 8 lições (o conteúdo não foi recuperado; só a tela inicial cita RAM, ROM e CPU). A versão nova tem 3 lições.
- [ ] As imagens de HD, memória, placa-mãe, RAM, ROM, modem e circuito do TCC não foram usadas (RN-11).

### Lição 1: As partes do computador (`partes-do-computador`)

- [ ] **Hardware e software:** a definição segue a habilidade EF02CO04 da BNCC ("componentes físicos (hardware) e programas que fornecem as instruções (software) para o hardware").
- [ ] **Componentes:** processador, memória principal e entrada e saída, como na aula 01 do IMD/UFRN. A fonte também chama o processador de "cérebro do computador"; a lição usa a palavra entre aspas.
- [ ] **Exemplos de entrada:** a fonte do IMD lista o monitor também como entrada (provavelmente pensando em tela de toque). A lição deixou o monitor só como saída. Conferir.
- [ ] **Placa-mãe:** a aula 05 do IMD/UFRN (de 2011) cita conexões para processador, RAM, HD e entrada e saída. A lição não fala de chipset nem de slots.
- [ ] **Sistema operacional:** segue a explicação oficial da EF05CO07 na BNCC, inclusive os exemplos Windows, Linux e macOS. O Android não foi citado porque a fonte não o cita; o professor pode querer acrescentar, já que os alunos usam celular.

### Lição 2: Memória RAM, ROM e armazenamento (`memorias-e-armazenamento`)

- [ ] **Bit e byte:** "1 byte = 8 bits" vem do NIST (EUA). A diferença entre 1 MB = 1.048.576 bytes (memória) e 1 MB = 1.000.000 bytes (armazenamento) também vem do NIST, que diz que é o costume da maioria dos fabricantes. Decidir se esse parágrafo fica (ele não está na versão simplificada).
- [ ] **RAM = memória principal:** a lição diz que é na RAM que ficam os programas e os dados em uso. As fontes do IMD falam de "memória principal" (aula 01) e de RAM como exemplo de memória volátil (aula 03); juntar as duas ideias é nosso.
- [ ] **ROM e BIOS:** "a ROM guarda as instruções que dão a partida no sistema, como a BIOS" vem da apostila hospedada na UFES (Murilo Parreira Leal, 2008). Nos computadores atuais, essas instruções costumam ficar em memória flash regravável. A lição cita a flash no parágrafo seguinte, mas não diz isso. Conferir se precisa.
- [ ] **ROM de fábrica:** a lição diz "na ROM do tipo original", porque a aula 03 do IMD explica que existem ROMs regraváveis (PROM, EEPROM, flash).
- [ ] **HD de 1956:** IBM 350, 3,75 MB em 50 discos (Computer History Museum).
- [ ] **SSD:** "confiável, gasta pouca energia e tem bom desempenho" é a nossa leitura do Computer History Museum ("reliability, low-power, and performance advantages"). A lição não diz que o SSD é sempre mais rápido.
- [ ] A apostila da UFES é de outro autor hospedada na página de um professor da UFES. Se o professor preferir, ela pode ser trocada por outra fonte para a BIOS.

### Lição 3: Como a CPU trabalha (`como-a-cpu-trabalha`)

- [ ] **Buscar, decodificar e executar:** a aula 02 do IMD descreve 7 microinstruções (endereçar, ler, escrever no registrador de instruções, decodificar, ler operandos, executar, escrever o resultado). A lição resume em três passos. Conferir se o resumo é aceitável.
- [ ] **Clock:** "cada instrução leva um ou mais ciclos" e "a velocidade não depende só da frequência" vêm da aula 15 de Sistemas Digitais do IMD. "Hertz = ciclos por segundo" e "giga = um bilhão" vêm do SI (Inmetro). A conta "2,9 GHz = 2,9 bilhões de ciclos por segundo" é nossa, a partir da foto.
- [ ] **Binário:** "dois níveis de tensão" e o exemplo da letra "A" (65, ou 1000001) vêm da explicação oficial da habilidade EF04CO05 na BNCC.

### BNCC Computação

**Este módulo não tem habilidade própria do ensino médio.** As 26 habilidades do ensino médio (EM13CO01 a EM13CO26) não tratam de arquitetura de computadores; o tema está no ensino fundamental, no eixo Mundo Digital. Por decisão do stakeholder, as habilidades abaixo foram citadas como **recomposição no ensino médio**:

- [ ] **EF05CO05** (5º ano): "Identificar os componentes principais de um computador (dispositivos de entrada/saída, processadores e armazenamento)." Página 34 do PDF.
- [ ] **EF15CO06** (1º ao 5º ano): "Conhecer os componentes básicos de dispositivos computacionais, entendendo os princípios de seu funcionamento." Página 40 do PDF.
- [ ] **EF05CO07** (5º ano): "Reconhecer a necessidade de um sistema operacional para a execução de programas e gerenciamento do hardware." Página 34 do PDF.
- [ ] **Decisão para o Ryan, com o professor:** o módulo entra no lançamento como recomposição? Se não, ele fica fora do catálogo até haver uma habilidade do ensino médio que o justifique.

Fonte: [anexo ao Parecer CNE/CEB nº 2/2022](https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf). As páginas são as do leitor de PDF.

### Imagens

| Imagem | Licença | Origem |
|---|---|---|
| `media/motherboard.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:A790GXH-128M-Motherboard.jpg), Evan-Amos; miniatura de 960 px |
| `media/hard-drive-opened.webp` | CC BY-SA 3.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Laptop-hard-drive-exposed.jpg), Evan-Amos; miniatura de 960 px |
| `media/cpu-celeron.webp` | CC BY-SA 4.0 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Intel_CPU_Celeron_G3930_Kaby_Lake_top.jpg), Eric Gaba (Sting); reduzida para 800 px |

Nenhuma aparece no TCC (RN-11): as imagens do TCC eram ilustrações, e estas são fotos. As fotos de Evan-Amos também são oferecidas sob a GFDL; usamos a CC BY-SA. A foto do processador mostra marca e modelo (Intel Celeron); conferir se o professor prefere uma peça sem marca visível.

## Pensamento Computacional (`content/modules/pensamento-computacional/`)

Módulo novo (não existia no TCC). Rascunho feito com IA (Claude) na etapa 15, em 09/12/2026, só a partir de dois documentos oficiais: o Parecer CNE/CEB nº 2/2022 e o seu anexo, a BNCC Computação. Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana. As páginas abaixo são as do leitor de PDF.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração, sem revisão humana. As habilidades da BNCC estão propostas e precisam ser validadas (ver abaixo).

Valem os mesmos itens de "Para todas as lições" do módulo História da Computação.

### Para todo o módulo

- [ ] Os desafios usam só os três tipos de pergunta das RN (RN-14): 9 de escolha com texto, 2 de escolha com imagem e 3 de montar a resposta. Conferir se a dificuldade serve para alunos de 15 a 17 anos; vários exemplos da BNCC usados aqui foram escritos para o ensino fundamental.
- [ ] Nas perguntas de escolha com imagem, o enunciado repete em texto a sequência da lição, para quem usa leitor de tela e para quem não voltou à lição.

### Lição 1: Decompor problemas (`decompor-problemas`)

- [ ] **Definição de pensamento computacional:** texto do Parecer, página 14, com as palavras quase iguais. Os três eixos estão na mesma página.
- [ ] **Decomposição e vantagens:** explicação oficial da EF15CO04, página 39 (a mesma explicação aparece na EF06CO04, página 43).
- [ ] **Café da manhã:** exemplo da própria BNCC, página 39, incluindo as duas formas de combinar as receitas.
- [ ] **Festa na escola:** exemplo nosso, aplicando a técnica da página 39 (o plano aprovado pedia um evento da escola). Conferir se faz sentido para a turma.
- [ ] **Refinamento:** explicação oficial da EM13CO02, página 67 (refinamento vertical e horizontal, "esboço geral para níveis crescentes de detalhamento"). A lição não usa os termos "vertical" e "horizontal" nem "requisitos" e "especificação".
- [ ] **Pergunta do app de lista de tarefas:** exemplo nosso de refinamento horizontal (protótipo que ganha funções aos poucos).

### Lição 2: Padrões e generalização (`padroes-e-generalizacao`)

- [ ] **Padrões ajudam a generalizar e criar algoritmos:** Parecer, página 27, que cita a BNCC de Matemática.
- [ ] **Completar a sequência de figuras:** atividade sugerida pela BNCC na educação infantil (página 7). Aqui ela serve de aquecimento; conferir se não fica infantil demais.
- [ ] **Sequência de pontos (1, 3, 5, 7):** exemplo nosso. A regra (somar 2) não aparece no texto da lição, só na explicação da pergunta.
- [ ] **Generalização, área do retângulo, média de dois números, variáveis e instâncias:** explicação oficial da EF06CO06, página 43.
- [ ] **Reúso e bibliotecas de código:** explicação oficial da EM13CO01, página 67.
- [ ] **Pergunta da média de outra turma:** exemplo nosso; o cálculo da média das provas de uma turma aparece na BNCC, página 43.

### Lição 3: Algoritmos: sequência, decisão e repetição (`algoritmos`)

- [ ] **Definição de algoritmo:** Parecer, página 27 ("sequência finita de procedimentos que permite resolver um determinado problema").
- [ ] **Explicar uma tarefa é criar um algoritmo; precisão:** BNCC, páginas 39 (EF15CO02) e 21.
- [ ] **Repetição com número conhecido** ("ande um passo 10 vezes"): BNCC, página 21. **Repetição com condição** ("enquanto a próxima posição estiver vazia"): página 23. **Repetição dentro de repetição** (janelas do prédio): página 31.
- [ ] **Seleção e o semáforo:** explicação oficial da EF05CO04, página 35, com o trecho do algoritmo copiado da BNCC. **Condição verdadeira ou falsa** ("cinco é maior que seis"): página 39.
- [ ] **Algoritmos corretos com custos diferentes e criptografia em bancos e eleições:** explicação oficial da EM13CO03, páginas 66 e 67. A lição não fala de tempo polinomial nem exponencial.
- [ ] **Lista em ordem alfabética:** a BNCC (página 39) diz só que "a organização adequada pode facilitar a busca por um objeto"; o exemplo da lista de nomes é nosso.
- [ ] **Algoritmo do ás numa pilha de cartas:** exemplo da BNCC, página 43, reescrito em passos para a pergunta de montar a resposta. Conferir se a ordem pedida é a única aceitável.

### BNCC Computação

**Habilidades do ensino médio** (página 66; explicações na página 67):

- [ ] **EM13CO01:** "Explorar e construir a solução de problemas por meio da reutilização de partes de soluções existentes."
- [ ] **EM13CO02:** "Explorar e construir a solução de problemas por meio de refinamentos, utilizando diversos níveis de abstração desde a especificação até a implementação."
- [ ] **EM13CO03:** "Identificar o comportamento dos algoritmos no que diz respeito ao consumo de recursos como tempo de execução, espaço de memória e energia, entre outros."

**Recomposição** (habilidades do ensino fundamental que a lição retoma):

- [ ] **EF15CO04** (1º ao 5º ano): "Aplicar a estratégia de decomposição para resolver problemas complexos, dividindo esse problema em partes menores, resolvendo-as e combinando suas soluções." Página 38.
- [ ] **EF06CO06** (6º ano): "Comparar diferentes casos particulares (instâncias) de um mesmo problema, identificando as semelhanças e diferenças entre eles, e criar um algoritmo para resolver todos, fazendo uso de variáveis (parâmetros) para permitir o tratamento de todos os casos de forma genérica." Página 42.
- [ ] **EF15CO02** (1º ao 5º ano): "Construir e simular algoritmos, de forma independente ou em colaboração, que resolvam problemas simples e do cotidiano com uso de sequências, seleções condicionais e repetições de instruções." Página 38.

Ficaram de fora, por decisão do stakeholder, a EM13CO04 (metaprogramação) e a EM13CO05 (limites da computação), ambas na página 66; são candidatas a um módulo futuro.

Fontes: [anexo ao Parecer CNE/CEB nº 2/2022](https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf) e [Parecer CNE/CEB nº 2/2022](https://www.gov.br/mec/pt-br/cne/pdf/bncc-ensino-medio/parecer-cne-ceb-no-2-2022-aprovado-em-17-de-fevereiro-de-2022).

### Imagens

As 10 figuras são ilustrações próprias do projeto, em CC BY 4.0, desenhadas por `tool/content/draw_pattern_figures.py`: três sequências (formas, pontos e setas) e sete opções de resposta (três formas e quatro setas). Cinza-escuro sobre branco: nenhum padrão depende de cor.

- [ ] O texto alternativo de cada sequência descreve os quadros, mas não diz qual é o próximo; o das opções diz só a figura. Conferir se está claro para quem usa leitor de tela.
- [ ] O crédito diz "Projeto Bit a Bit", que ainda é nome de trabalho (decisão 12).


## Segurança Digital e Golpes (`content/modules/seguranca-e-golpes/`)

Módulo novo (não existia no TCC). Rascunho feito com IA (Claude) na etapa 16, em 09/12/2026, a partir de:

- cinco fascículos da Cartilha de Segurança para Internet do CERT.br/NIC.br;
- o guia "Internet com Responsa: só para Adolescentes", do NIC.br/CGI.br (2025);
- a página do Canal de Ajuda da SaferNet Brasil;
- o anexo da BNCC Computação.

Nenhuma frase foi escrita sem fonte, mas todas precisam de revisão humana. As páginas abaixo são as do leitor de PDF.

Os fascículos estão sob a licença CC BY-NC-ND 4.0, por isso o texto foi escrito com palavras nossas e nada foi copiado, nem texto nem imagem.

**Estado:** 3 lições `draft`, fora do catálogo, sem narração e sem revisão humana. As habilidades da BNCC estão propostas e precisam ser validadas (ver abaixo).

Valem os mesmos itens de "Para todas as lições" do módulo História da Computação.

### Para todo o módulo

- [ ] **Tipos de desafio:** só os três tipos de pergunta das RN (RN-14), sendo 14 de escolha com texto e 2 de montar a resposta. As perguntas sobre as mensagens de exemplo repetem a mensagem no enunciado.
- [ ] **Tom para 15 a 17 anos:** sem alarmismo e sem culpar quem caiu. Conferir se a linguagem não ficou infantil nem assustadora.
- [ ] **Nada que ensine a aplicar golpe:** o módulo só mostra como reconhecer, se proteger e pedir ajuda.
- [ ] **O detector de golpes do Ryan:** ainda não tem repositório. O catálogo dele entra numa versão 2 do módulo.

### Exemplos datados: revisar até 09/12/2027

Os golpes mudam depressa. Cada exemplo abaixo diz o ano da fonte no texto, e a data de acesso de todas as fontes é 09/12/2026. Até a data de revisão, confira se o exemplo ainda é atual e, se for preciso, troque a fonte e suba a `version` do módulo.

| Exemplo | Onde está | Fonte | Revisar até |
|---|---|---|---|
| Temas de golpe do dia a dia (CPF cancelado, encomenda retida, oferta de emprego, pagamento pendente, pontos expirando, atualização de aplicativo) e temas do momento (Black Friday, grandes eventos) | Lição 1 | "Golpes: Não se Deixe Enganar", março de 2026, páginas 9 e 10 | 09/12/2027 |
| Imitação de voz e rosto com inteligência artificial | Lição 1, pergunta `fake-voice` | o mesmo fascículo, páginas 4 e 12 | 09/12/2027 |
| Falso parente com número novo pedindo Pix | Lição 3, figura e pergunta `new-number` | "Golpes: Evite Fraudes", março de 2026, página 12 | 09/12/2027 |
| Pix "por engano" e MED | Lição 3, pergunta `pix-by-mistake` | "Golpes: Evite Fraudes", página 14, e "Golpes: Caiu? Veja o que Fazer", maio de 2026, página 6 | 09/12/2027 |
| Métodos de verificação em duas etapas (SMS só se não houver outro) | Lição 2 | "Autenticação", novembro de 2022, páginas 4 a 6 | 09/12/2027 (fascículo mais antigo: conferir se há versão nova) |
| Horário e canais do Canal de Ajuda da SaferNet | Lição 3 | página do Canal de Ajuda | 09/12/2027 |

### Lição 1: Como os golpes funcionam (`como-os-golpes-funcionam`)

As páginas desta lição são do fascículo "Golpes: Não se Deixe Enganar", salvo quando indicado.

- [ ] **Golpistas criando truques novos:** página 2.
- [ ] **Engenharia social e a lista de sentimentos:** página 6.
- [ ] **As três perguntas de alerta:** página 3. **"Assuma que é golpe até que se prove o contrário":** página 4.
- [ ] **Sinais no tom da mensagem:** página 7.
- [ ] **Phishing e a origem do nome:** fascículo "Golpes: Evite Fraudes", página 6.
- [ ] **Temas do dia a dia e temas do momento:** páginas 9 e 10.
- [ ] **Dados vazados e imitação com IA:** páginas 11 e 12. A frase "cair num golpe não é sinal de falta de inteligência" é nossa e se apoia na página 4 ("golpistas estão cada vez mais convincentes").
- [ ] **"Desconfie. Informe-se. Verifique." e buscar informações:** páginas 2 e 5.
- [ ] **Mensagem da encomenda:** exemplo nosso, montado com o tema da página 9 e os sinais da página 7.

### Lição 2: Proteger contas e dados pessoais (`proteger-contas-e-dados`)

As páginas desta lição são do fascículo "Autenticação", salvo quando indicado.

- [ ] **Por que golpistas querem as suas contas:** "Golpes: Evite Fraudes", página 4.
- [ ] **Senha forte:** página 8. **Uma senha por conta:** página 7. **Como guardar as senhas:** página 9.
- [ ] **Senha de exemplo:** a da pergunta `strong-password` (`girafa7-caneca!lua`) é nossa. Conferir se não incentiva os alunos a copiá-la.
- [ ] **Verificação em duas etapas e seus métodos:** páginas 4 a 6.
- [ ] **Não passar senhas nem códigos de verificação:** página 12. **Entrar na conta direto, sem links:** página 16.
- [ ] **Mensagem do código:** exemplo nosso, com "Banco Exemplo" como nome fictício.
- [ ] **Dados pessoais, conceito da LGPD:** "Proteção de Dados", página 22.
- [ ] **Reduzir a exposição:** "Proteção de Dados", página 3, e "Golpes: Não se Deixe Enganar", página 13. **Permissões dos aplicativos:** "Proteção de Dados", página 5.
- [ ] **Bloquear a tela:** página 13.

### Lição 3: Desconfiar, conferir e pedir ajuda (`desconfiar-conferir-e-pedir-ajuda`)

- [ ] **"Confirme primeiro, transfira depois" e o falso parente:** "Golpes: Evite Fraudes", página 12. **A "senha" combinada com a família:** "Golpes: Não se Deixe Enganar", página 12.
- [ ] **Sites, apps e perfis oficiais:** "Golpes: Evite Fraudes", páginas 7 e 8.
- [ ] **Não responder, denunciar e bloquear:** "Golpes: Evite Fraudes", página 9.
- [ ] **"A culpa não é sua":** o guia "Internet com Responsa" diz "Isso não é culpa sua!" na página 12, mas sobre cyberbullying, ameaças e abordagens estranhas. Aplicar a frase a golpes é uma escolha nossa, pedida pelo stakeholder.
- [ ] **Agir rápido:** "Golpes: Caiu? Veja o que Fazer", página 2.
- [ ] **Contar a um adulto de confiança, da família ou da escola:**
  - o guia "Internet com Responsa" diz isso na página 23, sobre vazamento de imagens;
  - na página 41, pede ajuda de um adulto de confiança para registrar o boletim de ocorrência;
  - na página 42, diz "fale com alguém e procure uma rede de apoio".
  - Duas partes são nossas e foram pedidas pelo stakeholder: citar o professor e usar a frase "falar com o banco" como exemplo de passo que precisa de um adulto. Conferir com a escola qual é o caminho combinado.
- [ ] **Passos depois do golpe:** "Golpes: Caiu? Veja o que Fazer":
  - cortar o contato, na página 4;
  - trocar as senhas, na página 5;
  - contestar o Pix pelo MED, na página 6;
  - guardar as provas, na página 9;
  - registrar o boletim de ocorrência, na página 10;
  - avisar os contatos, na página 12.
- [ ] **Pix por engano:** "Golpes: Evite Fraudes", página 14.
- [ ] **Canal de Ajuda da SaferNet:**
  - descrição da página da SaferNet (orientação gratuita, anônima e sigilosa, por profissionais, por chat ou e-mail);
  - guia "Internet com Responsa", página 40 ("ajuda gratuita, segura e anônima").
  - O guia lista outros canais (Disque 100, CVV, Pode Falar, Escola Segura, MPF). A lição não os cita, para não misturar golpe com outras violências: conferir se o professor quer incluir algum.

### BNCC Computação

**Habilidades do ensino médio:**

- [ ] **EM13CO08** (página 68): "Entender como mudanças na tecnologia afetam a segurança, incluindo novas maneiras de preservar sua privacidade e dados pessoais on-line, reportando suspeitas e buscando ajuda em situações de risco."
- [ ] **EM13CO14** (página 70): "Avaliar a confiabilidade das informações encontradas em meio digital, investigando seus modos de construção e considerando a autoria, a estrutura e o propósito da mensagem."
- [ ] **EM13CO25** (página 74): "Dialogar em ambientes virtuais com segurança e respeito às diferenças culturais e pessoais, reconhecendo e denunciando atitudes abusivas."

**Recomposição** (habilidades do ensino fundamental que a lição retoma):

- [ ] **EF07CO07** (7º ano, página 48): "Identificar problemas de segurança cibernética e experimentar formas de proteção."
- [ ] **EF08CO08** (8º ano, página 54): "Distinguir os tipos de dados pessoais que são solicitados em espaços digitais e os riscos associados."
- [ ] **EF08CO10** (8º ano, página 54): "Discutir questões sobre segurança e privacidade relacionadas ao uso dos ambientes virtuais."

Ficou de fora, por decisão do stakeholder, a EM13CO26 (direito digital, página 74), que é candidata a um módulo futuro.

Fonte: [anexo ao Parecer CNE/CEB nº 2/2022](https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf).

### Imagens

As três mensagens de exemplo são ilustrações próprias, em CC BY 4.0, desenhadas por `tool/content/draw_scam_examples.py`. Seguem as regras aprovadas pelo stakeholder:

- só nomes fictícios ("Entregas Exemplo", "Banco Exemplo"), sem marca nem logotipo;
- nenhum número de telefone;
- links só no domínio reservado `.test`, que não funciona;
- o aviso "EXEMPLO DE GOLPE" em cada figura.

O texto alternativo descreve a mensagem e os sinais de golpe.

- [ ] Conferir se as mensagens parecem reais o bastante para o aluno reconhecer o golpe, sem servir de modelo para alguém aplicá-lo.
