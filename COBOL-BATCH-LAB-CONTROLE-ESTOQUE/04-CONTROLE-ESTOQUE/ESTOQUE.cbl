       >>SOURCE FORMAT FREE
identification division.
program-id. ESTOQUE.

environment division.
input-output section.
file-control.
    select arquivo-estoque
        assign to "estoque.dat"
        organization is line sequential
        file status is ws-status-estoque.

data division.
file section.
fd arquivo-estoque.
01 registro-arquivo pic x(100).

working-storage section.
01 ws-status-estoque pic xx.
01 ws-fim-arquivo     pic x value "N".
01 ws-opcao           pic x.
01 ws-confirmacao     pic x.
01 ws-data            pic x(10).
01 ws-hora            pic x(8).

01 ws-codigo-texto    pic x(10).
01 ws-descricao       pic x(30).
01 ws-quantidade-texto pic x(10).
01 ws-minimo-texto    pic x(10).
01 ws-preco-texto     pic x(15).

01 ws-codigo          pic 9(5).
01 ws-quantidade      pic 9(5).
01 ws-minimo          pic 9(5).
01 ws-preco           pic 9(7)v99.

01 ws-retorno-validacao pic x.
01 ws-indice           pic 9(4) comp.
01 ws-total-registros  pic 9(4) comp value 0.
01 ws-encontrado       pic x value "N".
01 ws-erro             pic x value "N".

01 ws-tabela.
   05 ws-produto occurs 500 times.
      10 ws-tab-codigo      pic 9(5).
      10 ws-tab-descricao   pic x(30).
      10 ws-tab-quantidade  pic 9(5).
      10 ws-tab-minimo      pic 9(5).
      10 ws-tab-preco       pic 9(7)v99.

01 ws-arq-codigo       pic x(5).
01 ws-arq-descricao    pic x(30).
01 ws-arq-quantidade   pic x(5).
01 ws-arq-minimo       pic x(5).
01 ws-arq-preco        pic x(10).
01 ws-preco-formatado  pic 9(7).99.
01 ws-quantidade-formatada pic 9(5).
01 ws-minimo-formatado pic 9(5).
01 ws-registro-saida   pic x(100).
01 ws-estoque-baixo    pic x value "N".
01 ws-valor-total      pic 9(13)v99 value 0.
01 ws-valor-editado    pic ZZZ,ZZZ,ZZZ,ZZ9.99.

procedure division.
principal.
    display "=========================================="
    display "       COBOL-BATCH-LAB - ESTOQUE"
    display "       Controle de estoque didatico"
    display "=========================================="

    perform carregar-arquivo

    perform until ws-opcao = "0"
        display spaces
        display "--------------- MENU --------------------"
        display "1 - Incluir produto"
        display "2 - Consultar/listar produtos"
        display "3 - Registrar entrada de estoque"
        display "4 - Registrar saida de estoque"
        display "5 - Excluir produto"
        display "6 - Relatorio de estoque baixo"
        display "0 - Sair"
        display "Escolha uma opcao: "
        accept ws-opcao

        evaluate ws-opcao
            when "1"
                perform incluir-produto
            when "2"
                perform listar-produtos
            when "3"
                perform entrada-estoque
            when "4"
                perform saida-estoque
            when "5"
                perform excluir-produto
            when "6"
                perform relatorio-estoque-baixo
            when "0"
                display "Encerrando o sistema..."
            when other
                display "Opcao invalida."
        end-evaluate
    end-perform

    stop run.

carregar-arquivo.
    move 0 to ws-total-registros
    move "N" to ws-fim-arquivo

    open input arquivo-estoque
    evaluate ws-status-estoque
        when "00"
            perform until ws-fim-arquivo = "S"
                read arquivo-estoque
                    at end
                        move "S" to ws-fim-arquivo
                    not at end
                        if ws-total-registros < 500
                            add 1 to ws-total-registros
                            perform interpretar-registro
                        else
                            display "Limite de 500 produtos atingido."
                            move "S" to ws-fim-arquivo
                        end-if
                end-read
            end-perform
            close arquivo-estoque
        when "35"
            display "Arquivo nao encontrado. Criando estoque inicial."
            open output arquivo-estoque
            close arquivo-estoque
        when other
            display "Erro ao abrir estoque.dat: " ws-status-estoque
            stop run returning 1
    end-evaluate.

interpretar-registro.
    move spaces to ws-arq-codigo
                   ws-arq-descricao
                   ws-arq-quantidade
                   ws-arq-minimo
                   ws-arq-preco

    unstring registro-arquivo
        delimited by ";"
        into ws-arq-codigo
             ws-arq-descricao
             ws-arq-quantidade
             ws-arq-minimo
             ws-arq-preco
    end-unstring

    if function test-numval(ws-arq-codigo) = 0
       and function test-numval(ws-arq-quantidade) = 0
       and function test-numval(ws-arq-minimo) = 0
       and function test-numval(ws-arq-preco) = 0
        compute ws-tab-codigo(ws-total-registros) =
            function numval(ws-arq-codigo)
        move ws-arq-descricao
          to ws-tab-descricao(ws-total-registros)
        compute ws-tab-quantidade(ws-total-registros) =
            function numval(ws-arq-quantidade)
        compute ws-tab-minimo(ws-total-registros) =
            function numval(ws-arq-minimo)
        compute ws-tab-preco(ws-total-registros) =
            function numval(ws-arq-preco)
    else
        display "Registro invalido ignorado na carga: "
                function trim(registro-arquivo)
        subtract 1 from ws-total-registros
    end-if.

incluir-produto.
    if ws-total-registros >= 500
        display "Limite de produtos atingido."
        exit paragraph
    end-if

    display "Codigo numerico (1 a 99999): "
    accept ws-codigo-texto
    call "VALIDAR-CODIGO" using
        ws-codigo-texto ws-retorno-validacao

    if ws-retorno-validacao not = "S"
        display "Codigo invalido."
        exit paragraph
    end-if

    compute ws-codigo = function numval(ws-codigo-texto)
    perform localizar-produto
    if ws-encontrado = "S"
        display "Ja existe produto com esse codigo."
        exit paragraph
    end-if

    display "Descricao (ate 30 caracteres): "
    accept ws-descricao
    if ws-descricao = spaces
        display "Descricao obrigatoria."
        exit paragraph
    end-if

    display "Quantidade inicial: "
    accept ws-quantidade-texto
    if function test-numval(ws-quantidade-texto) not = 0
        display "Quantidade invalida."
        exit paragraph
    end-if
    compute ws-quantidade = function numval(ws-quantidade-texto)

    display "Estoque minimo: "
    accept ws-minimo-texto
    if function test-numval(ws-minimo-texto) not = 0
        display "Estoque minimo invalido."
        exit paragraph
    end-if
    compute ws-minimo = function numval(ws-minimo-texto)

    display "Preco unitario (ex.: 25.90): "
    accept ws-preco-texto
    if function test-numval(ws-preco-texto) not = 0
        display "Preco invalido."
        exit paragraph
    end-if
    compute ws-preco = function numval(ws-preco-texto)

    if ws-preco <= 0
        display "O preco deve ser maior que zero."
        exit paragraph
    end-if

    add 1 to ws-total-registros
    move ws-codigo to ws-tab-codigo(ws-total-registros)
    move ws-descricao to ws-tab-descricao(ws-total-registros)
    move ws-quantidade to ws-tab-quantidade(ws-total-registros)
    move ws-minimo to ws-tab-minimo(ws-total-registros)
    move ws-preco to ws-tab-preco(ws-total-registros)

    perform gravar-arquivo
    display "Produto incluido com sucesso."
    perform mostrar-data-hora.

localizar-produto.
    move "N" to ws-encontrado
    perform varying ws-indice from 1 by 1
        until ws-indice > ws-total-registros
        if ws-tab-codigo(ws-indice) = ws-codigo
            move "S" to ws-encontrado
            exit perform
        end-if
    end-perform.

listar-produtos.
    if ws-total-registros = 0
        display "Estoque vazio."
        exit paragraph
    end-if

    display "CODIGO DESCRICAO                      QTD   MIN   PRECO"
    display "---------------------------------------------------------"
    perform varying ws-indice from 1 by 1
        until ws-indice > ws-total-registros
        move ws-tab-preco(ws-indice) to ws-preco-formatado
        display ws-tab-codigo(ws-indice) " "
                ws-tab-descricao(ws-indice) " "
                ws-tab-quantidade(ws-indice) " "
                ws-tab-minimo(ws-indice) " "
                ws-preco-formatado
    end-perform
    perform mostrar-data-hora.

entrada-estoque.
    perform solicitar-codigo
    if ws-encontrado not = "S"
        display "Produto nao encontrado."
        exit paragraph
    end-if

    display "Quantidade a adicionar: "
    accept ws-quantidade-texto
    if function test-numval(ws-quantidade-texto) not = 0
        display "Quantidade invalida."
        exit paragraph
    end-if

    compute ws-quantidade = function numval(ws-quantidade-texto)
    if ws-quantidade <= 0
        display "Informe quantidade maior que zero."
        exit paragraph
    end-if

    add ws-quantidade to ws-tab-quantidade(ws-indice)
    perform gravar-arquivo
    display "Entrada registrada."
    perform mostrar-data-hora.

saida-estoque.
    perform solicitar-codigo
    if ws-encontrado not = "S"
        display "Produto nao encontrado."
        exit paragraph
    end-if

    display "Quantidade a retirar: "
    accept ws-quantidade-texto
    if function test-numval(ws-quantidade-texto) not = 0
        display "Quantidade invalida."
        exit paragraph
    end-if

    compute ws-quantidade = function numval(ws-quantidade-texto)
    if ws-quantidade <= 0
        display "Informe quantidade maior que zero."
        exit paragraph
    end-if

    if ws-quantidade > ws-tab-quantidade(ws-indice)
        display "Saldo insuficiente. Operacao cancelada."
        exit paragraph
    end-if

    subtract ws-quantidade from ws-tab-quantidade(ws-indice)
    perform gravar-arquivo
    display "Saida registrada."
    perform mostrar-data-hora.

solicitar-codigo.
    display "Informe o codigo do produto: "
    accept ws-codigo-texto
    call "VALIDAR-CODIGO" using
        ws-codigo-texto ws-retorno-validacao
    if ws-retorno-validacao = "S"
        compute ws-codigo = function numval(ws-codigo-texto)
        perform localizar-produto
    else
        move "N" to ws-encontrado
        display "Codigo invalido."
    end-if.

excluir-produto.
    perform solicitar-codigo
    if ws-encontrado not = "S"
        display "Produto nao encontrado."
        exit paragraph
    end-if

    display "Confirma exclusao (S/N)? "
    accept ws-confirmacao
    if ws-confirmacao not = "S" and ws-confirmacao not = "s"
        display "Exclusao cancelada."
        exit paragraph
    end-if

    perform varying ws-indice from ws-indice by 1
        until ws-indice >= ws-total-registros
        move ws-produto(ws-indice + 1)
          to ws-produto(ws-indice)
    end-perform
    subtract 1 from ws-total-registros
    perform gravar-arquivo
    display "Produto excluido."
    perform mostrar-data-hora.

relatorio-estoque-baixo.
    move "N" to ws-estoque-baixo
    display "===== PRODUTOS COM ESTOQUE BAIXO ====="
    perform varying ws-indice from 1 by 1
        until ws-indice > ws-total-registros
        if ws-tab-quantidade(ws-indice) <= ws-tab-minimo(ws-indice)
            display ws-tab-codigo(ws-indice) " "
                    ws-tab-descricao(ws-indice)
                    " QTD: " ws-tab-quantidade(ws-indice)
                    " MIN: " ws-tab-minimo(ws-indice)
            move "S" to ws-estoque-baixo
        end-if
    end-perform
    if ws-estoque-baixo = "N"
        display "Nenhum produto abaixo do minimo."
    end-if
    perform mostrar-data-hora.

gravar-arquivo.
    open output arquivo-estoque
    if ws-status-estoque not = "00"
        display "ERRO ao abrir arquivo para gravacao: "
                ws-status-estoque
        stop run returning 1
    end-if

    perform varying ws-indice from 1 by 1
        until ws-indice > ws-total-registros
        move ws-tab-codigo(ws-indice) to ws-arq-codigo
        move ws-tab-descricao(ws-indice) to ws-arq-descricao
        move ws-tab-quantidade(ws-indice) to ws-quantidade-formatada
        move ws-quantidade-formatada to ws-arq-quantidade
        move ws-tab-minimo(ws-indice) to ws-minimo-formatado
        move ws-minimo-formatado to ws-arq-minimo
        move ws-tab-preco(ws-indice) to ws-preco-formatado
        move ws-preco-formatado to ws-arq-preco

        move spaces to ws-registro-saida
        string
            ws-arq-codigo ";"
            ws-arq-descricao ";"
            ws-arq-quantidade ";"
            ws-arq-minimo ";"
            ws-arq-preco
            into ws-registro-saida
        end-string
        move ws-registro-saida to registro-arquivo
        write registro-arquivo
    end-perform

    close arquivo-estoque
    if ws-status-estoque not = "00"
        display "Erro ao fechar arquivo: " ws-status-estoque
    end-if.

mostrar-data-hora.
    accept ws-data from date YYYYMMDD
    accept ws-hora from time
    display "Data: " ws-data " Hora: " ws-hora.
