# COBOL-BATCH-LAB — Projeto 04: Controle de Estoque

Aplicação didática de controle de estoque em COBOL com GnuCOBOL. O programa mantém um cadastro de produtos em arquivo sequencial e oferece operações de inclusão, consulta, entrada, saída, exclusão e relatório de estoque baixo.

## Estrutura

```text
COBOL-BATCH-LAB-04-CONTROLE-ESTOQUE/
├── 04-CONTROLE-ESTOQUE/
│   ├── ESTOQUE.cbl
│   ├── VALIDAR-CODIGO.cbl
│   └── estoque.dat
├── .vscode/
│   └── tasks.json
├── .gitignore
├── LICENSE
└── README.md
```

## Requisitos

- Visual Studio Code
- GnuCOBOL instalado e disponível no `PATH`
- Terminal PowerShell, CMD, Linux ou macOS

Verifique:

```bash
cobc --version
```

## Compilar no VS Code — Windows

Abra a pasta do projeto no VS Code e execute no terminal:

```powershell
cd 04-CONTROLE-ESTOQUE
cobc -x -free -Wall ESTOQUE.cbl VALIDAR-CODIGO.cbl -o ESTOQUE.exe
```

Execute:

```powershell
.\ESTOQUE.exe
```

Linux/macOS:

```bash
cd 04-CONTROLE-ESTOQUE
cobc -x -free -Wall ESTOQUE.cbl VALIDAR-CODIGO.cbl -o ESTOQUE
./ESTOQUE
```

Os arquivos `ESTOQUE.cbl` e `VALIDAR-CODIGO.cbl` precisam ser compilados juntos porque o programa principal chama o subprograma de validação.

## Funcionalidades

1. Incluir produto
2. Consultar/listar produtos
3. Registrar entrada de estoque
4. Registrar saída de estoque
5. Excluir produto com confirmação
6. Relatório de produtos com quantidade menor ou igual ao estoque mínimo
0. Sair

As alterações são persistidas em `estoque.dat`.

## Layout do arquivo estoque.dat

Cada linha possui cinco campos separados por ponto e vírgula:

```text
CODIGO;DESCRICAO;QUANTIDADE;ESTOQUE_MINIMO;PRECO
```

Exemplo:

```text
00100;TECLADO USB;25;5;79.90
```

O arquivo de teste já contém cinco produtos.

## Conceitos COBOL praticados

- `ACCEPT` para entrada de dados e data/hora
- `CALL` com parâmetros via `LINKAGE SECTION`
- `OCCURS` para tabela interna de produtos
- `SEARCH` não é usado nesta primeira versão; a busca é feita com `PERFORM VARYING`
- `OPEN`, `READ`, `WRITE` e `CLOSE`
- `FILE STATUS`
- `UNSTRING` e `STRING`
- `EVALUATE`, `IF`, `PERFORM`
- Validação de campos numéricos
- Persistência em arquivo sequencial
- Entrada e saída de estoque com validação de saldo

## Como funciona a persistência

Na inicialização, o programa carrega `estoque.dat` para uma tabela interna de até 500 produtos. Após cada operação que altera o cadastro, regrava o conteúdo da tabela no arquivo. O arquivo original é aberto em modo `OUTPUT` somente depois que a operação foi validada.

Faça cópia de segurança do arquivo de dados antes de experimentar alterações.

## Observações e limitações didáticas

- O armazenamento é sequencial e o programa carrega até 500 produtos na memória.
- O código do produto é numérico e limitado a 1–99999.
- A exclusão remove o item da tabela em memória e regrava o arquivo.
- Para simplificar, não há trilha histórica de movimentações nem controle de concorrência entre usuários.
- Para uso real, implemente cópia temporária + substituição atômica, backup, trilha de auditoria, validação rigorosa de limites e tratamento de falhas de gravação.
- `ACCEPT FROM DATE` e `ACCEPT FROM TIME` são recursos do GnuCOBOL; detalhes podem variar entre compiladores.
- O arquivo sequencial local não é um arquivo VSAM. O exercício simula persistência em arquivo; VSAM requer ambiente e recursos próprios do z/OS.

## GitHub

Se este for um repositório novo:

```bash
git init
git add .
git commit -m "Adiciona exercicio COBOL Controle de Estoque"
git branch -M main
git remote add origin https://github.com/SEU-USUARIO/COBOL-BATCH-LAB.git
git push -u origin main
```

Se já existe um repositório com os projetos 01, 02 e 03, adicione a pasta `04-CONTROLE-ESTOQUE` à estrutura existente e faça commit e push nesse repositório.

## Licença

MIT.
