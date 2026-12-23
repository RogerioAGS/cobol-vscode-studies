# COBOL-BATCH-LAB

Laboratório de rotinas batch em **COBOL** para VS Code, reunindo quatro programas clássicos de processamento em lote com comentários didáticos, *copybooks* e massas de teste.

## 🎯 Objetivo

Consolidar práticas de programação batch corporativa — cálculos, cruzamento de arquivos, quebras de controle e atualização cadastral — com compilação reproduzível e validação por ficheiros esperados.

## 🗂️ Estrutura do Repositório

```text
cobol-batch-lab/
├── 01-fopag/
├── 02-balance-line/
├── 03-control-break/
├── 04-controle-estoque/
├── .gitignore
└── README.md
```

## 📚 Programas Incluídos

- **01 — Folha de Pagamento (`FOPAG`):** cálculos salariais, descontos, leitura de ficheiros e emissão de contracheque
- **02 — Balance Line:** processamento sequencial ordenado de ficheiros `MESTRE` e `MOVIMENTO` com relatório de conferência
- **03 — Control Break:** relatórios agrupados com subtotais por filial e total geral
- **04 — Controle de Estoque:** cadastro, movimentação e atualização de saldos

## 🛠️ Tecnologias e Ferramentas

- **Linguagem:** COBOL
- **Compilação:** GnuCOBOL (`cobc -free`)
- **Editor e Versionamento:** VS Code, Git e GitHub

## ⚙️ Como Compilar e Executar (PowerShell)

1. Clone o repositório:
   ```powershell
   git clone [https://github.com/RogerioAGS/cobol-batch-lab.git](https://github.com/RogerioAGS/cobol-batch-lab.git)
   ```
2. Compile o módulo desejado indicando a respetiva pasta de *copybooks*:
   ```powershell
   cobc -x -free -I 01-fopag/copybooks 01-fopag/src/fopag.cbl -o 01-fopag/fopag.exe
   cobc -x -free -I 02-balance-line/copybooks 02-balance-line/src/balance_line.cbl -o 02-balance-line/balance_line.exe
   cobc -x -free -I 03-control-break/copybooks 03-control-break/src/control_break.cbl -o 03-control-break/control_break.exe
   cobc -x -free -I 04-controle-estoque/copybooks 04-controle-estoque/src/controle_estoque.cbl -o 04-controle-estoque/controle_estoque.exe
   ```
3. Execute o binário correspondente:
   ```powershell
   .\02-balance-line\balance_line.exe
   ```
