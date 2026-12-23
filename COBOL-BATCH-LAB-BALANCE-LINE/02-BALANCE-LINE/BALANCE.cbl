       >>SOURCE FORMAT FREE
identification division.
program-id. BALANCE.

environment division.
input-output section.
file-control.
    select arquivo-mestre
        assign to "mestre.dat"
        organization is line sequential
        file status is ws-status-mestre.

    select arquivo-movimento
        assign to "movimento.dat"
        organization is line sequential
        file status is ws-status-movimento.

    select arquivo-atualizado
        assign to "mestre_atualizado.dat"
        organization is line sequential
        file status is ws-status-saida.

    select arquivo-rejeitados
        assign to "movimentos_rejeitados.dat"
        organization is line sequential
        file status is ws-status-rejeitados.

data division.
file section.
fd arquivo-mestre.
01 registro-mestre pic x(200).

fd arquivo-movimento.
01 registro-movimento pic x(250).

fd arquivo-atualizado.
01 registro-atualizado pic x(250).

fd arquivo-rejeitados.
01 registro-rejeitado pic x(300).

working-storage section.
01 ws-status-mestre       pic xx.
01 ws-status-movimento    pic xx.
01 ws-status-saida        pic xx.
01 ws-status-rejeitados  pic xx.

01 ws-fim-mestre          pic x value "N".
01 ws-fim-movimento       pic x value "N".
01 ws-chave-mestre        pic x(8).
01 ws-chave-movimento     pic x(8).
01 ws-operacao            pic x.
01 ws-nome                pic x(40).
01 ws-cidade              pic x(30).
01 ws-saldo-texto         pic x(15).

01 ws-mestre-chave        pic x(8).
01 ws-mestre-nome         pic x(40).
01 ws-mestre-cidade       pic x(30).
01 ws-mestre-saldo        pic x(15).

01 ws-mov-chave           pic x(8).
01 ws-mov-operacao        pic x.
01 ws-mov-nome            pic x(40).
01 ws-mov-cidade          pic x(30).
01 ws-mov-saldo           pic x(15).

01 ws-linha-saida         pic x(250).
01 ws-linha-rejeitada     pic x(300).
01 ws-motivo              pic x(100).
01 ws-contador-inclusao   pic 9(5) value 0.
01 ws-contador-alteracao  pic 9(5) value 0.
01 ws-contador-exclusao   pic 9(5) value 0.
01 ws-contador-sem-mudanca pic 9(5) value 0.
01 ws-contador-rejeicao   pic 9(5) value 0.
01 ws-pointer             pic 9(4) comp.

procedure division.
principal.
    display "=============================================="
    display "       COBOL-BATCH-LAB - BALANCE LINE"
    display "       Atualizacao de arquivo mestre"
    display "=============================================="

    open input arquivo-mestre
    if ws-status-mestre not = "00"
        display "ERRO ao abrir mestre.dat: " ws-status-mestre
        stop run returning 1
    end-if

    open input arquivo-movimento
    if ws-status-movimento not = "00"
        display "ERRO ao abrir movimento.dat: "
                ws-status-movimento
        close arquivo-mestre
        stop run returning 1
    end-if

    open output arquivo-atualizado
    if ws-status-saida not = "00"
        display "ERRO ao criar mestre_atualizado.dat: "
                ws-status-saida
        close arquivo-mestre
        close arquivo-movimento
        stop run returning 1
    end-if

    open output arquivo-rejeitados
    if ws-status-rejeitados not = "00"
        display "ERRO ao criar movimentos_rejeitados.dat: "
                ws-status-rejeitados
        close arquivo-mestre
        close arquivo-movimento
        close arquivo-atualizado
        stop run returning 1
    end-if

    perform ler-mestre
    perform ler-movimento

    perform until ws-fim-mestre = "S"
              and ws-fim-movimento = "S"

        evaluate true
            when ws-fim-mestre = "S"
                perform tratar-movimento-sem-mestre

            when ws-fim-movimento = "S"
                move registro-mestre to registro-atualizado
                write registro-atualizado
                add 1 to ws-contador-sem-mudanca
                perform ler-mestre

            when ws-chave-mestre < ws-chave-movimento
                move registro-mestre to registro-atualizado
                write registro-atualizado
                add 1 to ws-contador-sem-mudanca
                perform ler-mestre

            when ws-chave-mestre > ws-chave-movimento
                perform tratar-movimento-sem-mestre

            when other
                perform tratar-chaves-iguais
        end-evaluate
    end-perform

    close arquivo-mestre
    close arquivo-movimento
    close arquivo-atualizado
    close arquivo-rejeitados

    display "----------------------------------------------"
    display "RESUMO DO PROCESSAMENTO"
    display "Inclusoes:             " ws-contador-inclusao
    display "Alteracoes:            " ws-contador-alteracao
    display "Exclusoes:             " ws-contador-exclusao
    display "Registros preservados: " ws-contador-sem-mudanca
    display "Movimentos rejeitados: " ws-contador-rejeicao
    display "----------------------------------------------"
    display "Saida: mestre_atualizado.dat"
    display "Rejeicoes: movimentos_rejeitados.dat"
    display "=============================================="
    stop run.

ler-mestre.
    read arquivo-mestre
        at end
            move "S" to ws-fim-mestre
            move high-values to ws-chave-mestre
        not at end
            move spaces to ws-mestre-chave
                           ws-mestre-nome
                           ws-mestre-cidade
                           ws-mestre-saldo
            unstring registro-mestre
                delimited by ";"
                into ws-mestre-chave
                     ws-mestre-nome
                     ws-mestre-cidade
                     ws-mestre-saldo
            end-unstring
            move ws-mestre-chave to ws-chave-mestre
    end-read.

ler-movimento.
    read arquivo-movimento
        at end
            move "S" to ws-fim-movimento
            move high-values to ws-chave-movimento
        not at end
            move spaces to ws-mov-chave
                           ws-mov-operacao
                           ws-mov-nome
                           ws-mov-cidade
                           ws-mov-saldo
            unstring registro-movimento
                delimited by ";"
                into ws-mov-chave
                     ws-mov-operacao
                     ws-mov-nome
                     ws-mov-cidade
                     ws-mov-saldo
            end-unstring
            move ws-mov-chave to ws-chave-movimento
    end-read.

tratar-movimento-sem-mestre.
    evaluate ws-mov-operacao
        when "I"
            if function test-numval(ws-mov-chave) = 0
               and function test-numval(ws-mov-saldo) = 0
               and ws-mov-nome not = spaces
               and ws-mov-cidade not = spaces
                perform montar-registro-movimento
                move ws-linha-saida to registro-atualizado
                write registro-atualizado
                add 1 to ws-contador-inclusao
            else
                move "Dados invalidos para inclusao" to ws-motivo
                perform registrar-rejeicao
            end-if

        when "U"
            move "Alteracao rejeitada: chave nao existe no mestre"
              to ws-motivo
            perform registrar-rejeicao

        when "D"
            move "Exclusao rejeitada: chave nao existe no mestre"
              to ws-motivo
            perform registrar-rejeicao

        when other
            move "Operacao invalida; use I, U ou D" to ws-motivo
            perform registrar-rejeicao
    end-evaluate

    perform ler-movimento.

tratar-chaves-iguais.
    evaluate ws-mov-operacao
        when "U"
            if function test-numval(ws-mov-saldo) = 0
               and ws-mov-nome not = spaces
               and ws-mov-cidade not = spaces
                perform montar-registro-movimento
                move ws-linha-saida to registro-atualizado
                write registro-atualizado
                add 1 to ws-contador-alteracao
            else
                move "Dados invalidos para alteracao" to ws-motivo
                perform registrar-rejeicao
                move registro-mestre to registro-atualizado
                write registro-atualizado
                add 1 to ws-contador-sem-mudanca
            end-if

        when "D"
            add 1 to ws-contador-exclusao

        when "I"
            move "Inclusao rejeitada: chave ja existe no mestre"
              to ws-motivo
            perform registrar-rejeicao
            move registro-mestre to registro-atualizado
            write registro-atualizado
            add 1 to ws-contador-sem-mudanca

        when other
            move "Operacao invalida; use I, U ou D" to ws-motivo
            perform registrar-rejeicao
            move registro-mestre to registro-atualizado
            write registro-atualizado
            add 1 to ws-contador-sem-mudanca
    end-evaluate

    perform ler-mestre
    perform ler-movimento.

montar-registro-movimento.
    move spaces to ws-linha-saida
    move 1 to ws-pointer
    string
        ws-mov-chave delimited by size
        ";" delimited by size
        function trim(ws-mov-nome) delimited by size
        ";" delimited by size
        function trim(ws-mov-cidade) delimited by size
        ";" delimited by size
        function trim(ws-mov-saldo) delimited by size
        into ws-linha-saida
        with pointer ws-pointer
    end-string.

registrar-rejeicao.
    move spaces to ws-linha-rejeitada
    move 1 to ws-pointer
    string
        function trim(registro-movimento) delimited by size
        ";"
        function trim(ws-motivo) delimited by size
        into ws-linha-rejeitada
        with pointer ws-pointer
    end-string
    move ws-linha-rejeitada to registro-rejeitado
    write registro-rejeitado
    add 1 to ws-contador-rejeicao.
