# Offline e sincronização

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-33 | O aluno baixa o módulo inteiro de uma vez (lições, imagens, glossário e áudio). Depois do download, o módulo funciona sem internet. | D9; Produto (offline) | — |
| RN-34 | O progresso é gravado primeiro no aparelho e entra numa fila de sincronização que sobrevive ao fechamento do app. A fila é enviada quando a rede volta. | D9; Produto (arquitetura) | — |
| RN-35 | Em conflito entre o aparelho e o servidor, vale o maior progresso, lição por lição: a lição fica concluída se estiver concluída em algum lado, e o resultado guardado é a melhor tentativa entre os dois. Pontos, nível e medalhas são recalculados a partir desse resultado, e nada volta atrás. | Produto ("vale o maior progresso"); RN-24 | — |
