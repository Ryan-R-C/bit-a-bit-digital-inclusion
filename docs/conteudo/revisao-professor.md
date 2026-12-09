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
