# Etapa 16: Módulo Segurança Digital e Golpes

## Resultado

Rascunho do módulo novo `seguranca-e-golpes` em `content/modules/seguranca-e-golpes/`. Ele está fora do catálogo, com as 3 lições em `draft`, `aiAssistance` sem revisor e nenhum campo de revisão preenchido.

- **Lição 1, Como os golpes funcionam:** engenharia social, sinais de golpe, phishing, temas do dia a dia e imitação com IA. Tem 5 perguntas.
- **Lição 2, Proteger contas e dados pessoais:** senhas, verificação em duas etapas, códigos, dados pessoais pela definição da LGPD e exposição. Tem 5 perguntas.
- **Lição 3, Desconfiar, conferir e pedir ajuda:** falso parente, canais oficiais, denunciar, o que fazer se caiu, MED, Pix por engano, adulto de confiança e SaferNet. Tem 6 perguntas.

Ao todo são 16 perguntas, 14 de escolha com texto e 2 de montar a resposta, todas com explicação e fonte.

- **Fontes (8):**
  - cinco fascículos da Cartilha de Segurança para Internet do CERT.br/NIC.br (Golpes, Evite Fraudes e Caiu? Veja o que Fazer, de 2026; Autenticação, de 2022; Proteção de Dados, de 2024);
  - o guia "Internet com Responsa: só para Adolescentes" (NIC.br/CGI.br, 2025);
  - a página do Canal de Ajuda da SaferNet;
  - o anexo da BNCC Computação.
- **Glossário:** 10 termos.
- **Figuras:** 3 mensagens falsas desenhadas por `tool/content/draw_scam_examples.py`, em CC BY 4.0, com "EXEMPLO DE GOLPE", nomes fictícios e links `.test`. O script gera arquivos idênticos a cada execução.
- **Lista do professor:** seção nova em `docs/conteudo/revisao-professor.md`, com a página de cada afirmação e a tabela de exemplos datados ("revisar até 09/12/2027").
- **Verificação:** o validador deu 0 erros e 50 avisos (10 deste rascunho). Formatação e análise sem problemas, e todos os testes passaram.
- **Tempo:** cerca de 5 minutos depois do ok, pelo relógio do contêiner, com a mesma ressalva das etapas anteriores.

## Decisões (e por quê)

- **Sem o catálogo do detector:** ele só foi planejado e ainda não tem repositório (stakeholder). O módulo usa só fontes oficiais, e o catálogo entra numa versão 2.
- **BNCC, a validar com professor:**
  - principais: EM13CO08 (página 68), EM13CO14 (página 70) e EM13CO25 (página 74);
  - recomposição: EF07CO07 (página 48), EF08CO08 e EF08CO10 (página 54);
  - EM13CO26 (direito digital, página 74) fica como candidata.
- **Figuras:** só nomes fictícios, sem marca, logotipo ou número de telefone, com links no domínio reservado `.test` (RFC 2606) e o aviso "EXEMPLO DE GOLPE". O texto alternativo descreve a mensagem e os sinais.
- **Datas sem mudar o formato:** o ano da fonte vai no texto, a data de acesso fica na fonte e a lista do professor ganha a tabela "revisar até", 12 meses depois do acesso.
- **Tom:** sem alarmismo e sem culpar quem caiu. A lição 3 manda contar a um adulto de confiança, da família ou da escola, como o professor, e cita a SaferNet. Nada ensina a aplicar golpe.
- **CERT.br como fonte principal:** a página de golpes do Banco Central (`bcb.gov.br/meubc/golpes`) é um aplicativo em JavaScript, e o `curl` só traz a casca. O CERT.br é o grupo nacional de resposta a incidentes, mantido pelo NIC.br, que é entidade civil e não órgão do governo. Por isso a lista do professor diz de onde vem cada afirmação.
- **Os outros canais do guia ficaram fora da lição** (Disque 100, CVV, Pode Falar, Escola Segura, MPF), para não misturar golpe com outras violências. Fica para o professor decidir.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Fascículos da Cartilha:** ficam em `https://cartilha.cert.br/fasciculos/<nome>/fasciculo-<nome>.pdf` e a lista está em `https://cartilha.cert.br/fasciculos/`. A licença é CC BY-NC-ND 4.0 (`https://cartilha.cert.br/cc/`): cite e escreva com palavras próprias, sem copiar texto nem imagem. A data de cada fascículo fica na última página.
- **Guia "Internet com Responsa":** está em `https://cgi.br/media/docs/publicacoes/13/pt-br/20251114145445/internet_com_responsa_adolescentes.pdf`, com 44 páginas. Os canais de ajuda e denúncia ficam nas páginas 40 a 42, e o adulto de confiança aparece nas páginas 23, 41 e 42.
- **SaferNet:** o Canal de Ajuda fica em `https://new.safernet.org.br/helpline` (o endereço `canaldeajuda.org.br` redireciona para lá).
- **Fonte das figuras:** a fonte que vem com o Pillow 13 (Aileron, de `load_default`) não tem acentos. O script das mensagens usa a DejaVu Sans de `/usr/share/fonts/truetype/dejavu/`.
- **Habilidades de segurança na BNCC:** EF04CO08 (página 30), EF15CO09 (página 40), EF07CO07 (página 48), EF08CO07 a 10 (página 54), EF09CO05 (página 58), EM13CO08 (página 68), EM13CO14 (página 70), EM13CO17 (página 70), EM13CO20 (página 72), EM13CO25 e EM13CO26 (página 74).

## Regras de implementação que não estão nas RN

- **Figura nova ou alterada:** mude o script e o texto alternativo no `module.json` juntos.
- **Regras das figuras de golpe:** nunca use nome real, telefone ou link que funcione. Sempre ponha "EXEMPLO DE GOLPE" na figura.
- **Exemplo de golpe:** precisa de ano no texto e de uma linha na tabela "revisar até" da lista do professor.

## Pendências

- **Revisão:** revisão humana (Ryan) e validação por professor das 3 lições e das 6 habilidades.
- **Revisão periódica:** revisar os exemplos datados até 09/12/2027. O fascículo "Autenticação" é de 2022: conferir se há versão nova.
- **Catálogo do detector:** encaixá-lo na versão 2 do módulo quando o projeto existir.
- **Narração:** etapa 11.
- **Crédito das figuras:** "Projeto Bit a Bit" muda quando a decisão 12 fechar.
- **Módulo futuro:** EM13CO26 é candidata.

## Armadilhas

- **A frase "a culpa não é sua":** no guia, ela está no contexto de cyberbullying e ameaças. A aplicação a golpes está marcada como nossa na lista do professor.
- **Pix:** não use exemplos com nome de banco ou app real. "Pix" aparece só como o nome do meio de pagamento.

## Aprovação

O PR #12 foi mesclado na `main` pelo stakeholder, com o CI verde, e as decisões do Claude nesta etapa foram aprovadas. Os cinco módulos do lançamento seguem em `draft`, com as 15 lições sem campos de revisão; as mensagens falsas levam "EXEMPLO DE GOLPE" e links no domínio `.test`.

## Próximo passo

Os cinco módulos do lançamento (RN-07) estão em rascunho, e a trilha de conteúdo acabou. As etapas livres agora são:

- a **13 (Backend e turmas)**, que depende só da 7 e define o formato do código da turma, o CORS, o `Range` e o `CONTENT_BASE_URL`;
- a **2 (Figma)**, que destrava a 3 e a 9.

A 17 (Site e web) segue bloqueada pela decisão 12 e pelas etapas 12 e 14. Nenhuma lição entra no catálogo antes da revisão humana, da validação por professor e da narração (etapa 11).
