# COBOL-BATCH-LAB

Laboratório de estudos COBOL com foco em processamento batch, arquivos sequenciais, regras de negócio, relatórios e práticas comuns em ambientes mainframe.

## Projeto 01 — FOPAG (Folha de Pagamento)

O primeiro exercício lê um arquivo sequencial de funcionários, calcula valores ilustrativos de INSS e IRRF, calcula o salário líquido e gera um arquivo CSV.

> **Aviso didático:** as faixas, alíquotas e deduções implementadas são fictícias. Não representam a legislação tributária/previdenciária vigente e não devem ser utilizadas para calcular folha de pagamento real.

### Estrutura

```text
COBOL-BATCH-LAB/
├── 01-FOLHA-PAGAMENTO/
│   ├── FOPAG.cbl
│   └── funcionarios.dat
├── 02-BALANCE-LINE/
├── 03-CONTROL-BREAK/
├── 04-CONTROLE-ESTOQUE/
├── COPYBOOKS/
├── .vscode/
├── .gitignore
└── README.md
```

As pastas dos projetos 02 a 04 serão preenchidas nas próximas etapas.

## Requisitos

- Visual Studio Code
- GnuCOBOL instalado e disponível no `PATH`
- Terminal PowerShell, CMD, Linux ou macOS

Verifique a instalação:

```bash
cobc --version
```

## Como compilar no VS Code

Abra a pasta `COBOL-BATCH-LAB` no VS Code.

No terminal, entre na pasta do primeiro projeto:

```powershell
cd 01-FOLHA-PAGAMENTO
```

Compile:

```powershell
cobc -x -free -Wall FOPAG.cbl -o FOPAG.exe
```

Execute no PowerShell:

```powershell
.\FOPAG.exe
```

No CMD:

```cmd
FOPAG.exe
```

No Linux/macOS, compile sem a extensão `.exe`:

```bash
cobc -x -free -Wall FOPAG.cbl -o FOPAG
./FOPAG
```

O programa espera encontrar `funcionarios.dat` no diretório de execução e cria `folha_pagamento.csv` nesse mesmo diretório.

## Formato do arquivo de entrada

Cada linha contém quatro campos separados por ponto e vírgula:

```text
MATRICULA;NOME;SALARIO;DEPENDENTES
```

Exemplo:

```text
100001;ANA SILVA;2500.00;1
100002;BRUNO COSTA;4200.50;0
```

Use ponto como separador decimal. Os dados de exemplo estão em `01-FOLHA-PAGAMENTO/funcionarios.dat`.

## Saída

O programa gera `folha_pagamento.csv`, com as colunas:

- MATRICULA
- NOME
- BRUTO
- INSS
- IRRF
- LIQUIDO

Também exibe no terminal a quantidade de funcionários processados e os totais.

## Conceitos COBOL praticados

- Divisões do programa COBOL
- `SELECT`, `FD` e arquivos `LINE SEQUENTIAL`
- `OPEN`, `READ`, `WRITE` e `CLOSE`
- `FILE STATUS`
- `WORKING-STORAGE`
- `UNSTRING` e `STRING`
- `PERFORM` e parágrafos
- `EVALUATE`
- `COMPUTE`, `ADD` e `MOVE`
- Validação de campos numéricos com `TEST-NUMVAL`
- Geração de arquivo de saída

## Observações técnicas

Este exercício foi escrito em formato livre (`>>SOURCE FORMAT FREE`) para facilitar a edição no VS Code com GnuCOBOL.

Em mainframe IBM z/OS, a organização de arquivos, JCL, compilador, convenções de fonte e acesso a datasets são diferentes. O programa é um exercício local com GnuCOBOL, não um job z/OS pronto para produção.

## Próximas etapas

1. Balance Line: comparar arquivos mestre e movimento.
2. Control Break: gerar subtotais por filial.
3. Controle de Estoque: incluir, consultar e atualizar registros.
4. Evoluir os programas com COPYBOOKS, testes e documentação.

## Licença

MIT — consulte o arquivo `LICENSE`.
