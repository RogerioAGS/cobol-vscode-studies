# COBOL-BATCH-LAB — Projeto 02: Balance Line

Exercício de processamento batch em COBOL com GnuCOBOL. O programa combina dois arquivos sequenciais previamente ordenados por chave:

- `mestre.dat`: cadastro atual.
- `movimento.dat`: instruções de inclusão (`I`), alteração (`U`) e exclusão (`D`).

O resultado é gravado em `mestre_atualizado.dat`. Movimentos inválidos são registrados em `movimentos_rejeitados.dat`.

## Estrutura

```text
COBOL-BATCH-LAB-02-BALANCE-LINE/
├── 02-BALANCE-LINE/
│   ├── BALANCE.cbl
│   ├── mestre.dat
│   └── movimento.dat
├── .vscode/
│   └── tasks.json
├── .gitignore
├── LICENSE
└── README.md
```

## Requisitos

- Visual Studio Code
- GnuCOBOL instalado e acessível pelo `PATH`
- Terminal PowerShell, CMD, Linux ou macOS

Confirme a instalação:

```bash
cobc --version
```

## Compilar e executar no VS Code (Windows)

Abra a pasta do projeto no VS Code. No terminal:

```powershell
cd 02-BALANCE-LINE
cobc -x -free -Wall BALANCE.cbl -o BALANCE.exe
.\BALANCE.exe
```

No Linux/macOS:

```bash
cd 02-BALANCE-LINE
cobc -x -free -Wall BALANCE.cbl -o BALANCE
./BALANCE
```

Os arquivos de entrada precisam estar no diretório corrente no momento da execução. Os arquivos de saída são criados nesse mesmo diretório.

## Layout dos arquivos

### mestre.dat

Cada registro possui quatro campos separados por `;`:

```text
CHAVE(8);NOME(40);CIDADE(30);SALDO
```

Exemplo:

```text
00000001;ANA SILVA;SAO PAULO;1500.00
```

### movimento.dat

Cada registro possui cinco campos:

```text
CHAVE(8);OPERACAO(1);NOME(40);CIDADE(30);SALDO
```

Operações:

| Código | Significado | Regra |
|---|---|---|
| `I` | Inclusão | A chave não pode existir no mestre |
| `U` | Alteração | A chave precisa existir no mestre |
| `D` | Exclusão | A chave precisa existir no mestre |

## Regra fundamental: arquivos ordenados

**Os dois arquivos precisam estar ordenados em ordem crescente pela chave de oito dígitos.** O algoritmo faz leitura sequencial com look-ahead e compara as chaves atuais; ele não ordena os arquivos automaticamente.

As chaves devem ser únicas dentro de cada arquivo. O exemplo de teste já atende a essa condição.

## Resultado esperado com os dados fornecidos

Após executar, `mestre_atualizado.dat` deverá conter:

```text
00000001;ANA SILVA;SAO PAULO;1500.00
00000002;BRUNO COSTA;SANTO ANDRE;2450.00
00000004;FERNANDO ALVES;MAUA;1900.00
00000005;DANIEL LIMA;SAO BERNARDO;3250.00
00000006;GABRIELA ROCHA;SANTO ANDRE;2100.00
00000007;ELISA MOURA;DIADEMA;2750.25
```

O movimento para a chave `00000003` exclui o cadastro. O movimento de exclusão para a chave `00000008` é rejeitado porque essa chave não existe no mestre.

O resumo esperado é:

- Inclusões: 2
- Alterações: 2
- Exclusões: 1
- Registros preservados: 2
- Movimentos rejeitados: 1

## Conceitos COBOL praticados

- `SELECT`, `FD`, `FILE SECTION` e `LINE SEQUENTIAL`
- `OPEN`, `READ`, `WRITE` e `CLOSE`
- `FILE STATUS`
- Leitura antecipada (look-ahead)
- Comparação de chaves
- `EVALUATE`
- `PERFORM`
- `UNSTRING` e `STRING`
- Inclusão, alteração e exclusão lógica no arquivo de saída
- Arquivo de rejeições e contadores de processamento

## Limitações didáticas

Este programa é uma base de estudo. Para uso real, acrescente validação de todos os campos e limites de tamanho, tratamento de registros duplicados e fora de ordem, recuperação/restart, logs, controle de retorno de escrita e estratégia de backup/renomeação do arquivo de saída.

O programa não atualiza o arquivo mestre original diretamente: gera um novo arquivo, preservando o arquivo de entrada. Isso é uma prática mais segura para o exercício.

Este é um exercício local com GnuCOBOL. Em IBM z/OS, a execução e os arquivos normalmente envolvem JCL, datasets, convenções de compilação e recursos próprios do ambiente mainframe.

## GitHub

```bash
git init
git add .
git commit -m "Adiciona exercicio COBOL Balance Line"
git branch -M main
git remote add origin https://github.com/SEU-USUARIO/COBOL-BATCH-LAB.git
git push -u origin main
```

Substitua `SEU-USUARIO` pelo seu usuário do GitHub. Se você já criou o repositório com o projeto 01, prefira adicionar esta pasta ao repositório original em vez de criar outro repositório.

## Licença

MIT.
