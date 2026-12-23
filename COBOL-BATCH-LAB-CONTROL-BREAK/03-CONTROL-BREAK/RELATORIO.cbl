       >>SOURCE FORMAT FREE
identification division.
program-id. RELATORIO.

environment division.
input-output section.
file-control.
    select arquivo-vendas
        assign to "vendas.dat"
        organization is line sequential
        file status is ws-status-entrada.

    select arquivo-relatorio
        assign to "relatorio_filiais.txt"
        organization is line sequential
        file status is ws-status-saida.

data division.
file section.
fd arquivo-vendas.
01 registro-venda pic x(200).

fd arquivo-relatorio.
01 linha-relatorio pic x(200).

working-storage section.
01 ws-status-entrada pic xx.
01 ws-status-saida   pic xx.
01 ws-fim            pic x value "N".

01 ws-linha           pic x(200).
01 ws-filial          pic x(4).
01 ws-filial-anterior pic x(4).
01 ws-nome-filial     pic x(30).
01 ws-num-venda-texto pic x(10).
01 ws-valor-texto     pic x(15).

01 ws-num-venda       pic 9(8).
01 ws-valor           pic 9(9)v99.

01 ws-subtotal-filial pic 9(11)v99 value 0.
01 ws-total-geral     pic 9(13)v99 value 0.
01 ws-qtd-filial      pic 9(6) value 0.
01 ws-qtd-geral       pic 9(8) value 0.
01 ws-qtd-rejeitada   pic 9(6) value 0.

01 ws-valor-editado   pic ZZZ,ZZZ,ZZZ,ZZ9.99.
01 ws-qtd-editada     pic ZZZ,ZZ9.
01 ws-linha-saida     pic x(200).
01 ws-pointer         pic 9(4) comp.
01 ws-cabecalho       pic x(70)
   value "RELATORIO DE VENDAS POR FILIAL - CONTROL BREAK".

procedure division.
principal.
    display "=============================================="
    display "      COBOL-BATCH-LAB - CONTROL BREAK"
    display "      Relatorio de vendas por filial"
    display "=============================================="

    open input arquivo-vendas
    if ws-status-entrada not = "00"
        display "ERRO ao abrir vendas.dat: " ws-status-entrada
        stop run returning 1
    end-if

    open output arquivo-relatorio
    if ws-status-saida not = "00"
        display "ERRO ao criar relatorio_filiais.txt: "
                ws-status-saida
        close arquivo-vendas
        stop run returning 1
    end-if

    move ws-cabecalho to linha-relatorio
    write linha-relatorio
    move all "-" to linha-relatorio
    write linha-relatorio

    perform ler-venda

    if ws-fim = "N"
        move ws-filial to ws-filial-anterior
        perform escrever-cabecalho-filial
    end-if

    perform until ws-fim = "S"
        if ws-filial = ws-filial-anterior
            add ws-valor to ws-subtotal-filial
            add 1 to ws-qtd-filial
            add ws-valor to ws-total-geral
            add 1 to ws-qtd-geral
            perform escrever-detalhe
        else
            perform fechar-filial
            move ws-filial to ws-filial-anterior
            perform escrever-cabecalho-filial
            add ws-valor to ws-subtotal-filial
            add 1 to ws-qtd-filial
            add ws-valor to ws-total-geral
            add 1 to ws-qtd-geral
            perform escrever-detalhe
        end-if

        perform ler-venda
    end-perform

    if ws-qtd-filial > 0
        perform fechar-filial
    end-if

    move all "-" to linha-relatorio
    write linha-relatorio
    move "RESUMO GERAL" to linha-relatorio
    write linha-relatorio

    move ws-qtd-geral to ws-qtd-editada
    move spaces to linha-relatorio
    string
        "Quantidade de vendas: "
        function trim(ws-qtd-editada)
        into linha-relatorio
    end-string
    write linha-relatorio

    move ws-total-geral to ws-valor-editado
    move spaces to linha-relatorio
    string
        "Total geral: R$ "
        function trim(ws-valor-editado)
        into linha-relatorio
    end-string
    write linha-relatorio

    move ws-qtd-rejeitada to ws-qtd-editada
    move spaces to linha-relatorio
    string
        "Registros rejeitados: "
        function trim(ws-qtd-editada)
        into linha-relatorio
    end-string
    write linha-relatorio

    close arquivo-vendas
    close arquivo-relatorio

    display "Processamento concluido."
    display "Vendas validas: " ws-qtd-geral
    display "Registros rejeitados: " ws-qtd-rejeitada
    display "Relatorio gerado: relatorio_filiais.txt"
    stop run.

ler-venda.
    move "N" to ws-fim
    perform until ws-fim = "S"
        read arquivo-vendas
            at end
                move "S" to ws-fim
            not at end
                move registro-venda to ws-linha
                perform validar-venda
                if ws-fim not = "S" and ws-filial not = spaces
                    exit perform
                end-if
        end-read
    end-perform.

validar-venda.
    move spaces to ws-filial
                   ws-nome-filial
                   ws-num-venda-texto
                   ws-valor-texto

    unstring ws-linha
        delimited by ";"
        into ws-filial
             ws-nome-filial
             ws-num-venda-texto
             ws-valor-texto
    end-unstring

    if ws-filial = spaces
       or ws-nome-filial = spaces
       or function test-numval(ws-num-venda-texto) not = 0
       or function test-numval(ws-valor-texto) not = 0
        add 1 to ws-qtd-rejeitada
        display "Registro rejeitado: dados invalidos."
        move spaces to ws-filial
        exit paragraph
    end-if

    compute ws-num-venda =
        function numval(ws-num-venda-texto)
    compute ws-valor = function numval(ws-valor-texto)

    if ws-valor < 0
        add 1 to ws-qtd-rejeitada
        display "Registro rejeitado: valor negativo."
        move spaces to ws-filial
        exit paragraph
    end-if

    if ws-filial-anterior not = spaces
       and ws-filial < ws-filial-anterior
        display "ATENCAO: arquivo fora de ordem na filial "
                ws-filial
        add 1 to ws-qtd-rejeitada
        move spaces to ws-filial
        exit paragraph
    end-if.

escrever-cabecalho-filial.
    move spaces to linha-relatorio
    string
        "FILIAL: "
        function trim(ws-filial)
        " - "
        function trim(ws-nome-filial)
        into linha-relatorio
    end-string
    write linha-relatorio

    move "VENDA       VALOR" to linha-relatorio
    write linha-relatorio
    move all "-" to linha-relatorio
    write linha-relatorio

    move 0 to ws-subtotal-filial
    move 0 to ws-qtd-filial.

fechar-filial.
    move ws-qtd-filial to ws-qtd-editada
    move spaces to linha-relatorio
    string
        "Quantidade de vendas da filial: "
        function trim(ws-qtd-editada)
        into linha-relatorio
    end-string
    write linha-relatorio

    move ws-subtotal-filial to ws-valor-editado
    move spaces to linha-relatorio
    string
        "SUBTOTAL DA FILIAL: R$ "
        function trim(ws-valor-editado)
        into linha-relatorio
    end-string
    write linha-relatorio
    move spaces to linha-relatorio
    write linha-relatorio.


escrever-detalhe.
    move ws-num-venda to ws-qtd-editada
    move ws-valor to ws-valor-editado
    move spaces to linha-relatorio
    string
        function trim(ws-qtd-editada)
        "     R$ "
        function trim(ws-valor-editado)
        into linha-relatorio
    end-string
    write linha-relatorio.
