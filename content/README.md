# Conteúdo do app

Os módulos são dados versionados, separados do código (regra 4 do CLAUDE.md e RN-05, RN-06). O formato foi definido na etapa 4. Ainda não há nenhum módulo: os três módulos do TCC entram nas etapas 5a, 5b e 5c.

As chaves dos arquivos ficam em inglês. O texto que o aluno e o professor veem fica em português.

## Estrutura

```
content/
  catalog.json                 lista de módulos publicados (id, versão, tamanho)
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
- o catálogo.

Há um exemplo completo em `packages/content/test/fixtures/content/`. É só para os testes e não traz conteúdo didático.

## Regras do formato

| O quê | Regra | RN |
|---|---|---|
| Ids | Letras minúsculas, números e hífens (`historia-da-internet`). O id do módulo é o nome da pasta, e o id da lição é o nome do arquivo. Um id publicado nunca muda, porque o progresso dos alunos fica guardado por id. | RN-06 |
| Ordem das lições | É a ordem da lista `lessons` do `module.json`. A trava ("só abre depois de concluir a anterior") é do domínio, não do pacote. | RN-27 |
| Fontes | Todo parágrafo e todo verbete do glossário citam pelo menos uma fonte de `sources`. Habilidades da BNCC citam a fonte oficial. | RN-09 |
| Validação por professor | Sem `teacherValidation`, a lição está "a validar com professor" e o validador avisa. O campo guarda só o nome ou as iniciais escolhidos pelo professor, até 40 caracteres. | RN-10 |
| IA | Texto feito com ajuda de IA tem `aiAssistance` na lição; narração gerada tem `aiAssistance` no `audio`. Os dois registram quem revisou e quando. | RN-12 |
| Imagens | Em WebP, até 200 KB, com `alt`, `license` e `credit`. Nenhuma imagem do TCC entra. | RN-11 |
| Narração | Em mono, a 32 kbps, em `.opus`, `.ogg`, `.mp3` ou `.m4a`. Com `status: "ready"`, é obrigatória; com `status: "draft"`, a falta só gera aviso. | RN-05, RN-13 |
| Perguntas | `singleChoiceText`, `singleChoiceImage` ou `buildAnswer`. Toda pergunta tem `explanation`. | RN-14, RN-19 |
| Escolha única | Pelo menos duas opções e exatamente uma com `isCorrect: true`. | RN-15 |
| Montar a resposta | `answer` é a resposta na ordem certa e usa só palavras de `words`; as palavras que sobram são os distratores. | RN-16 |
| Tamanho | O módulo inteiro (a pasta) tem até 15 MB. | RN-33 |

O validador recusa campos desconhecidos, para pegar erros de digitação.

## Versões e atualização

- `version` do módulo é um número inteiro que sobe de 1 em 1 a cada mudança publicada, inclusive correção de vírgula. Mudou qualquer arquivo da pasta: sobe a versão.
- `catalog.json` lista `id`, `version` e `sizeBytes` (soma dos arquivos da pasta) de cada módulo. O validador confere se o catálogo bate com as pastas.
- O app compara o catálogo com os módulos baixados. Quando a versão do catálogo é maior, há atualização, e o módulo é baixado inteiro de novo (RN-33). Como e quando o app avisa o aluno fica para a etapa 8. O progresso continua, porque está ligado aos ids.
- `schemaVersion` é a versão do formato, hoje `1`. Mudança que quebra o formato sobe esse número e exige versão nova do app; o app ignora módulos com `schemaVersion` que não conhece.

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
ffmpeg -i narracao.wav -ac 1 -c:a libopus -b:a 32k media/licao.opus
```
