       >>SOURCE FORMAT FREE
identification division.
program-id. VALIDAR-CODIGO.

data division.
working-storage section.
01 ws-contador pic 99.
01 ws-caractere pic x.

linkage section.
01 lk-codigo pic x(10).
01 lk-retorno pic x.

procedure division using lk-codigo lk-retorno.
    move "N" to lk-retorno

    if function trim(lk-codigo) = spaces
        goback
    end-if

    perform varying ws-contador from 1 by 1
        until ws-contador > 10
        move lk-codigo(ws-contador:1) to ws-caractere
        if ws-caractere not = spaces
            and (ws-caractere < "0" or ws-caractere > "9")
                goback
        end-if
    end-perform

    if function numval(lk-codigo) >= 1
       and function numval(lk-codigo) <= 99999
        move "S" to lk-retorno
    end-if

    goback.
end program VALIDAR-CODIGO.
