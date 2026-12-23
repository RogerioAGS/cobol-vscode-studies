       >>SOURCE FORMAT FREE
identification division.
program-id. FOPAG.

environment division.
input-output section.
file-control.
    select arquivo-funcionarios
        assign to "funcionarios.dat"
        organization is line sequential
        file status is ws-status-entrada.

    select arquivo-folha
        assign to "folha_pagamento.csv"
        organization is line sequential
        file status is ws-status-saida.

data division.
file section.
fd arquivo-funcionarios.
01 registro-funcionario pic x(200).

fd arquivo-folha.
01 registro-folha pic x(250).

working-storage section.
01 ws-status-entrada pic xx.
01 ws-status-saida   pic xx.
01 ws-fim             pic x value "N".

01 ws-linha            pic x(200).
01 ws-matricula-texto  pic x(10).
01 ws-nome             pic x(40).
01 ws-salario-texto    pic x(15).
01 ws-dependentes-texto pic x(5).

01 ws-matricula        pic 9(8).
01 ws-dependentes      pic 99.
01 ws-salario          pic 9(9)v99.
01 ws-inss             pic 9(9)v99 value 0.
01 ws-irrf             pic 9(9)v99 value 0.
01 ws-base-irrf        pic 9(9)v99 value 0.
01 ws-deducao-dependentes pic 9(7)v99 value 0.
01 ws-liquido          pic 9(9)v99 value 0.

01 ws-total-bruto      pic 9(11)v99 value 0.
01 ws-total-inss       pic 9(11)v99 value 0.
01 ws-total-irrf       pic 9(11)v99 value 0.
01 ws-total-liquido    pic 9(11)v99 value 0.
01 ws-quantidade       pic 9(5) value 0.

01 ws-valor-editado    pic ZZZZZZZZ9.99.
01 ws-bruto-editado    pic ZZZZZZZZ9.99.
01 ws-inss-editado     pic ZZZZZZZZ9.99.
01 ws-irrf-editado     pic ZZZZZZZZ9.99.
01 ws-liquido-editado  pic ZZZZZZZZ9.99.
01 ws-matricula-editada pic 9(8).

01 ws-saida-linha      pic x(250).
01 ws-pointer          pic 9(4) comp.

procedure division.
principal.
    display "======================================"
    display "       COBOL-BATCH-LAB - FOPAG"
    display "  Folha de pagamento didatica"
    display "======================================"

    open input arquivo-funcionarios
    if ws-status-entrada not = "00"
        display "ERRO ao abrir funcionarios.dat. STATUS: "
                ws-status-entrada
        stop run returning 1
    end-if

    open output arquivo-folha
    if ws-status-saida not = "00"
        display "ERRO ao criar folha_pagamento.csv. STATUS: "
                ws-status-saida
        close arquivo-funcionarios
        stop run returning 1
    end-if

    move "MATRICULA;NOME;BRUTO;INSS;IRRF;LIQUIDO"
      to registro-folha
    write registro-folha

    perform until ws-fim = "S"
        read arquivo-funcionarios
            at end
                move "S" to ws-fim
            not at end
                move registro-funcionario to ws-linha
                perform processar-funcionario
        end-read
    end-perform

    close arquivo-funcionarios
    close arquivo-folha

    display "--------------------------------------"
    display "Funcionarios processados: " ws-quantidade
    move ws-total-bruto to ws-valor-editado
    display "Total bruto:   " ws-valor-editado
    move ws-total-inss to ws-valor-editado
    display "Total INSS:    " ws-valor-editado
    move ws-total-irrf to ws-valor-editado
    display "Total IRRF:    " ws-valor-editado
    move ws-total-liquido to ws-valor-editado
    display "Total liquido: " ws-valor-editado
    display "Arquivo gerado: folha_pagamento.csv"
    display "ATENCAO: aliquotas ficticias para estudo."
    display "======================================"
    stop run.

processar-funcionario.
    initialize ws-matricula-texto
               ws-nome
               ws-salario-texto
               ws-dependentes-texto
               ws-matricula
               ws-dependentes
               ws-salario
               ws-inss
               ws-irrf
               ws-base-irrf
               ws-deducao-dependentes
               ws-liquido

    unstring ws-linha
        delimited by ";"
        into ws-matricula-texto
             ws-nome
             ws-salario-texto
             ws-dependentes-texto
    end-unstring

    if function test-numval(ws-matricula-texto) not = 0
        display "Registro ignorado: matricula invalida."
        exit paragraph
    end-if

    if function test-numval(ws-salario-texto) not = 0
        display "Registro ignorado: salario invalido - "
                function trim(ws-nome)
        exit paragraph
    end-if

    if function test-numval(ws-dependentes-texto) not = 0
        display "Registro ignorado: dependentes invalidos - "
                function trim(ws-nome)
        exit paragraph
    end-if

    compute ws-matricula = function numval(ws-matricula-texto)
    compute ws-salario = function numval(ws-salario-texto)
    compute ws-dependentes =
        function numval(ws-dependentes-texto)

    if ws-salario <= 0
        display "Registro ignorado: salario deve ser positivo - "
                function trim(ws-nome)
        exit paragraph
    end-if

    perform calcular-inss
    perform calcular-irrf

    compute ws-liquido = ws-salario - ws-inss - ws-irrf

    add 1 to ws-quantidade
    add ws-salario to ws-total-bruto
    add ws-inss to ws-total-inss
    add ws-irrf to ws-total-irrf
    add ws-liquido to ws-total-liquido

    perform gravar-folha

    move ws-salario to ws-valor-editado
    display "Processado: " function trim(ws-nome)
            " | Bruto: " ws-valor-editado.

calcular-inss.
    *> Tabela progressiva FICTICIA para fins didaticos.
    *> Nao representa as aliquotas oficiais brasileiras.
    evaluate true
        when ws-salario <= 1500
            compute ws-inss = ws-salario * 0.075
        when ws-salario <= 3000
            compute ws-inss =
                (1500 * 0.075) +
                ((ws-salario - 1500) * 0.09)
        when ws-salario <= 5000
            compute ws-inss =
                (1500 * 0.075) +
                (1500 * 0.09) +
                ((ws-salario - 3000) * 0.12)
        when other
            compute ws-inss =
                (1500 * 0.075) +
                (1500 * 0.09) +
                (2000 * 0.12) +
                ((ws-salario - 5000) * 0.14)
    end-evaluate.

calcular-irrf.
    *> Deducao por dependente e faixas tambem sao ficticias.
    compute ws-deducao-dependentes =
        ws-dependentes * 150.00
    compute ws-base-irrf =
        ws-salario - ws-inss - ws-deducao-dependentes

    if ws-base-irrf <= 2000
        move 0 to ws-irrf
    else
        evaluate true
            when ws-base-irrf <= 3000
                compute ws-irrf =
                    (ws-base-irrf * 0.075) - 150
            when ws-base-irrf <= 4500
                compute ws-irrf =
                    (ws-base-irrf * 0.15) - 375
            when other
                compute ws-irrf =
                    (ws-base-irrf * 0.225) - 712.50
        end-evaluate
    end-if

    if ws-irrf < 0
        move 0 to ws-irrf
    end-if.

gravar-folha.
    move spaces to ws-saida-linha
    move 1 to ws-pointer

    move ws-matricula to ws-matricula-editada
    move ws-salario to ws-bruto-editado
    move ws-inss to ws-inss-editado
    move ws-irrf to ws-irrf-editado
    move ws-liquido to ws-liquido-editado

    string
        ws-matricula-editada delimited by size
        ";" delimited by size
        function trim(ws-nome) delimited by size
        ";" delimited by size
        function trim(ws-bruto-editado) delimited by size
        ";" delimited by size
        function trim(ws-inss-editado) delimited by size
        ";" delimited by size
        function trim(ws-irrf-editado) delimited by size
        ";" delimited by size
        function trim(ws-liquido-editado) delimited by size
        into ws-saida-linha
        with pointer ws-pointer
    end-string

    move ws-saida-linha to registro-folha
    write registro-folha.
