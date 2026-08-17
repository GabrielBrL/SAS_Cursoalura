/*
 * Adapted from "Cruza as informações da tabela cliente e a base de
 * operações utilizando SQL.sas": the original LIBNAME pointed at a local
 * course folder (/home/u59047362/AluraPlay) and read
 * alura.cadastro_cliente_v3 / alura.operacoes_201709; here both tables are
 * built inline with matching CPF roots (cadastro_cliente_v3.cpf is the
 * punctuated 14-char CPF, operacoes_201709.CPF is the 11-digit root the
 * script extracts with substr(cpf,1,11)), so the PROC SQL join/aggregate
 * logic below is unmodified. Kept the script's final (most complete) query
 * — the one that writes alura.CADASTRO_CLIENTE_JOGOS — and dropped the two
 * earlier throwaway versions of the same join the original file also runs
 * as scratch work.
 */

libname alura "./_mock_alura";

data alura.cadastro_cliente_v3;
	length cpf $14;
	input cpf $;
	datalines;
020.017.343-01
437.566.711-51
629.681.648-43
581.223.868-21
961.145.928-70
;
run;

data alura.operacoes_201709;
	input cpf data_retirada :date9. data_retorno :date9. custo_reparo;
	format data_retirada data_retorno date9.;
	datalines;
20017343 01SEP2017 05SEP2017 0
20017343 10SEP2017 25SEP2017 15
43756671 03SEP2017 04SEP2017 0
62968164 12SEP2017 13SEP2017 0
62968164 20SEP2017 22SEP2017 30
58122386 05SEP2017 06SEP2017 0
;
run;

PROC SQL;
	create table contratos_cpf as
	select CPF, count(*) as Quantidade_jogos
	from alura.operacoes_201709
	group by cpf;
QUIT;

DATA cad_cli_cpf_raiz;
set alura.cadastro_cliente_v3;
CPF_RAIZ = input(substr(cpf,1,11), COMMAX11.0);
RUN;

/* Cruzamento das bases usando o PROC SQL */

PROC SQL;
	create table cadastro_cliente_jogos as
	select a.*, b.Quantidade_jogos
	from alura.cadastro_cliente_v3 as A
	left join (
		select CPF, count(*) as Quantidade_jogos
		from alura.operacoes_201709
		group by cpf
	) as B
	on input(substr(a.cpf,1,11), COMMAX11.0) = b.CPF;
QUIT;

PROC PRINT data=alura.operacoes_201709; RUN;

/* Código auxiliar */

PROC SQL;
	create table contratos_validos_cpf as
	select CPF,
		count(*) as Total_contratos,
		sum(CASE WHEN DATA_RETORNO - DATA_RETIRADA > 30 or CUSTO_REPARO > 0
			THEN 0
			ELSE 1
			END) as Contratos_validos
	from alura.operacoes_201709
/* 	having flag_valida = 1 */
	group by cpf
;QUIT;

/* Adicionando a base de clientes o total de jogos e a qualidade de operações válidas */

PROC SQL;
	create table alura.CADASTRO_CLIENTE_JOGOS as
	select a.*, b.Total_contratos, b.Contratos_validos
	from alura.cadastro_cliente_v3 as A
	left join (
		select CPF,
		count(*) as Total_contratos,
		sum(CASE WHEN DATA_RETORNO - DATA_RETIRADA > 30 or CUSTO_REPARO > 0
			THEN 0
			ELSE 1
			END) as Contratos_validos
		from alura.operacoes_201709
		group by cpf
		) as B
	on input(substr(a.cpf,1,11), COMMAX11.0) = b.CPF;
QUIT;

PROC PRINT data=alura.CADASTRO_CLIENTE_JOGOS noobs; RUN;
