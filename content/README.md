# Conteúdo do app

Os módulos são dados versionados, separados do código (regra 4 do CLAUDE.md e RN-05, RN-06). O formato foi definido na etapa 4. Os três módulos do TCC entram nas etapas 5a, 5b e 5c; `historia-da-computacao` (etapa 5a), `historia-da-internet` (etapa 5b) e `arquitetura-de-computadores` (etapa 5c) são, por enquanto, rascunhos não publicados, fora do catálogo, assim como os módulos novos `pensamento-computacional` (etapa 15) e `seguranca-e-golpes` (etapa 16). As figuras das sequências do primeiro são desenhadas por `tool/content/draw_pattern_figures.py`, e as mensagens de exemplo do segundo por `tool/content/draw_scam_examples.py` (Python com Pillow; o segundo usa a fonte DejaVu Sans; ver o cabeçalho de cada script).

As chaves dos arquivos ficam em inglês. O texto que o aluno e o professor veem fica em português.

## Estrutura

```
content/
  catalog.json                 lista de módulos publicados (id, versão, tamanho e cada arquivo com SHA-256)
  rules.json                   números das regras: mínimo para concluir, pontos e pontos por nível
  schema/                      JSON Schema, para o editor autocompletar e apontar erros
  modules/<module-id>/
    module.json                dados do módulo, fontes, imagens, glossário e ordem das lições
    lessons/<lesson-id>.json   uma lição: texto, leitura simplificada, narração e perguntas
    media/                     imagens (.webp) e narrações
```

Em cada arquivo, a primeira linha pode apontar o esquema, para o editor ajudar. Por exemplo, `"$schema": "../../schema/module.schema.json"` no `module.json`.

**Fonte da verdade.** O esquema só ajuda o editor. Quem decide se um pacote vale é o validador em `packages/content`, que também confere:

- se as referências existem;
- se cada escolha única tem uma só opção correta;
- o tamanho dos arquivos;
- o catálogo, inclusive o tamanho e o SHA-256 de cada arquivo;
- as regras em `rules.json`.

Há um exemplo completo em `packages/content/test/fixtures/content/`. É só para os testes e não traz conteúdo didático.

## Regras do formato

| O quê | Regra | RN |
|---|---|---|
| Ids | Letras minúsculas, números e hífens (`historia-da-internet`). O id do módulo é o nome da pasta, e o id da lição é o nome do arquivo. Um id publicado nunca muda, porque o progresso dos alunos fica guardado por id. | RN-06 |
| Ordem das lições | É a ordem da lista `lessons` do `module.json`. A trava ("só abre depois de concluir a anterior") é do domínio, não do pacote. | RN-27 |
| Fontes | Todo parágrafo e todo verbete do glossário citam pelo menos uma fonte de `sources`. Habilidades da BNCC citam a fonte oficial. | RN-09 |
| Validação por professor | Sem `teacherValidation`, a lição está "a validar com professor" e o validador avisa. O campo guarda só o nome ou as iniciais escolhidos pelo professor, até 40 caracteres. | RN-10 |
| IA | Texto feito com ajuda de IA tem `aiAssistance` na lição; narração gerada tem `aiAssistance` no `audio`. Os dois registram quem revisou e quando. **Só quem revisou de fato (Ryan ou professor) preenche `reviewedBy` e `reviewedOn`.** Numa lição `draft`, os dois podem faltar juntos, com o aviso "não revisado"; numa `ready`, são obrigatórios. | RN-12 |
| Rascunho e publicação | Módulo do catálogo só tem lições `ready`. Módulo fora do catálogo com todas as lições `draft` é um rascunho não publicado (só aviso); com alguma `ready`, é erro. "Pacote" da RN-12 é o módulo publicado. | RN-10, RN-12 |
| Imagens | Em WebP, até 200 KB, com `alt`, `license` e `credit`. Nenhuma imagem do TCC entra. | RN-11 |
| Narração | Mono, 32 kbps, MP3 (`.mp3`; Ryan's decision on 23/12/2026, replacing Opus). Com `status: "ready"`, é obrigatória; com `status: "draft"`, a falta só gera aviso. | RN-05, RN-13 |
| Perguntas | `singleChoiceText`, `singleChoiceImage` ou `buildAnswer`. Toda pergunta tem `explanation`. | RN-14, RN-19 |
| Escolha única | Pelo menos duas opções e exatamente uma com `isCorrect: true`. | RN-15 |
| Montar a resposta | `answer` é a resposta na ordem certa e usa só palavras de `words`; as palavras que sobram são os distratores. | RN-16 |
| Tamanho | O módulo inteiro (a pasta) tem até 15 MB. | RN-33 |

O validador recusa campos desconhecidos, para pegar erros de digitação.

## Versões e atualização

- `version` do módulo é um número inteiro que sobe de 1 em 1 a cada mudança publicada, inclusive correção de vírgula. Mudou qualquer arquivo da pasta: sobe a versão.
- `catalog.json` lista, para cada módulo, `id`, `title` (igual ao `title` do `module.json`; a Trilha o mostra antes de o módulo ser baixado), `version`, `sizeBytes` (soma dos arquivos da pasta) e `files`: cada arquivo da pasta com `path` (relativo à pasta do módulo), `sizeBytes` e `sha256` (64 dígitos hexadecimais minúsculos). O validador confere se o catálogo bate com as pastas e, quando um hash não confere, mostra o certo.
- O app compara o catálogo com os módulos baixados e só **avisa** que há módulo novo ou versão nova, com o tamanho em MB e a sugestão de baixar no Wi-Fi da escola. O aluno escolhe quando baixar. O download continua de onde parou se a rede cair, confere o hash de cada arquivo e só troca a versão quando a nova termina; até lá, a versão antiga continua funcionando (RN-33).
- O progresso continua depois de uma atualização, porque está ligado aos ids: conclusão, melhor nota, maior número de acertos e medalhas ficam. A tentativa em andamento é descartada, sem penalizar o aluno.
- O endereço de onde o app baixa o conteúdo é configuração (`--dart-define=CONTENT_BASE_URL=...` no build), nunca fixo no código. O app busca `catalog.json`, `rules.json` e `modules/<id>/<arquivo>` a partir dele.
- `schemaVersion` é a versão do formato, hoje `1`. Mudança que quebra o formato sobe esse número e exige versão nova do app; o app ignora módulos com `schemaVersion` que não conhece.

## Regras do jogo (`rules.json`)

| Campo | Valor hoje | Limites | RN |
|---|---|---|---|
| `passingPercent` | 70 | 1 a 100 | RN-22 |
| `pointsPerCompletedLesson` | 10 | 0 ou mais | RN-28 |
| `pointsPerCorrectAnswer` | 1 | 0 ou mais | RN-28 |
| `pointsPerLevel` | 50 | 1 ou mais | RN-29 |

O app baixa `rules.json` junto com o catálogo e guarda para usar sem internet. Um arquivo inválido é recusado, e o app continua com as regras anteriores.

## Como validar

```bash
cd packages/content && dart run content:validate ../../content
```

O comando sai com código 0 quando não há erros e com 1 quando há. Avisos não bloqueiam.

## Como preparar imagens e narração

Uma forma de chegar aos limites, com ferramentas livres:

```bash
cwebp -q 75 -resize 1024 0 entrada.png -o media/figura.webp
```

```bash
ffmpeg -i narracao.wav -ac 1 -c:a libmp3lame -b:a 32k media/licao.mp3
```

Narration with a synthesized voice (Piper, free and offline), lesson by lesson: see `docs/narration.md`.
