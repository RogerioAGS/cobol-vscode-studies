# COBOL-BATCH-LAB — Projeto 03: Control Break

Exercício de relatório batch em COBOL com GnuCOBOL. O programa lê um arquivo de vendas ordenado por filial, imprime os detalhes, calcula subtotal a cada mudança de filial e apresenta o total geral.

## Estrutura

```text
COBOL-BATCH-LAB-03-CONTROL-BREAK/
├── 03-CONTROL-BREAK/
│   ├── RELATORIO.cbl
│   └── vendas.dat
├── .vscode/
│   └── tasks.json
├── .gitignore
├── LICENSE
└── README.md
```

## Requisitos

- Visual Studio Code
- GnuCOBOL instalado e disponível no `PATH`

Verifique:

```bash
cobc --version
```

## Compilar e executar no Windows / VS Code

```powershell
cd 03-CONTROL-BREAK
cobc -x -free -Wall RELATORIO.cbl -o RELATORIO.exe
.\RELATORIO.exe
```

Linux/macOS:

```bash
cd 03-CONTROL-BREAK
cobc -x -free -Wall RELATORIO.cbl -o RELATORIO
./RELATORIO
```

O arquivo de entrada deve estar no diretório corrente. O relatório é criado como `relatorio_filiais.txt`.

## Layout do arquivo vendas.dat

Cada linha possui quatro campos separados por ponto e vírgula:

```text
CODIGO_FILIAL;NOME_FILIAL;NUMERO_VENDA;VALOR
```

Exemplo:

```text
0001;FILIAL CENTRO;10001;1250.00
```

O arquivo deve estar ordenado em ordem crescente pelo código da filial. Registros de uma mesma filial devem ficar agrupados. O programa valida dados numéricos e sinaliza registros com valor negativo ou filial fora de ordem.

## O que é Control Break?

Control Break é uma técnica de processamento sequencial. O programa mantém a chave do grupo atual (neste exemplo, filial). Quando a chave do próximo registro muda:

1. Imprime a quantidade e o subtotal do grupo anterior.
2. Inicializa os acumuladores do novo grupo.
3. Continua a leitura e acumulação.
4. Ao final do arquivo, fecha o último grupo e imprime o total geral.

## Resultado esperado com os dados de teste

| Filial | Quantidade | Subtotal |
|---|---:|---:|
| 0001 — CENTRO | 3 | R$ 3.980,75 |
| 0002 — ABC | 3 | R$ 4.595,90 |
| 0003 — LITORAL | 3 | R$ 4.670,75 |
| **Total geral** | **9** | **R$ 13.247,40** |

## Conceitos COBOL praticados

- `SELECT`, `FD` e arquivos `LINE SEQUENTIAL`
- `OPEN`, `READ`, `WRITE` e `CLOSE`
- `FILE STATUS`
- Quebra de controle por chave
- Acumuladores de grupo e total geral
- `UNSTRING`, `STRING` e `FUNCTION TRIM`
- `PERFORM`, `IF` e validação numérica
- Formatação de relatório

## Limitações didáticas

Este é um exercício local para GnuCOBOL. Em produção, recomenda-se validar também duplicidades, consistência do nome da filial dentro do grupo, campos excedentes, erros de escrita e ordenação completa do arquivo antes do processamento. O exemplo não substitui regras contábeis ou financeiras reais.

Em IBM z/OS, a execução normalmente envolve JCL, datasets, convenções de compilação e procedimentos próprios do ambiente mainframe.

## GitHub

Se estiver criando um repositório novo:

```bash
git init
git add .
git commit -m "Adiciona exercicio COBOL Control Break"
git branch -M main
git remote add origin https://github.com/SEU-USUARIO/COBOL-BATCH-LAB.git
git push -u origin main
```

Se já possui o repositório dos projetos 01 e 02, copie a pasta `03-CONTROL-BREAK` para dentro dele e faça `git add`, `commit` e `push` no repositório existente.

## Licença

MIT.
