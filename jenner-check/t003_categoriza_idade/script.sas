/*
 * Adapted from "Categoriza a variavel idade.sas": the original LIBNAME
 * pointed at a local course folder (/home/u59047362/AluraPlay) and read
 * alura.cadastro_cliente_v3; here that table is built inline with an
 * "idade" column spanning a realistic customer age range, so the
 * PROC RANK / PROC SORT / PROC SUMMARY / PROC SQL logic below is
 * unmodified.
 */

libname alura "./_mock_alura";

data alura.cadastro_cliente_v3;
	input idade @@;
	datalines;
19 22 25 28 31 34 37 40 43 46
49 52 55 58 61 64 21 26 33 45
;
run;

/* Classificação da variável idade */

/* Cria uma variavel que classifica a Idade em 5 faixas */

PROC RANK
	data=alura.cadastro_cliente_v3
	out=base_ranks /* Cria uma base da tabela alura.cadastro_cliente_v3 */
	groups=5; /* Número de grupos para cada intervalo, nesse caso, intervalos de idade */
	var idade; /* Variavel dos intervalos */
	ranks Faixa_Idade; /* Nova variavel para a classe */
RUN;

PROC FREQ
	data=base_ranks;
	table Faixa_Idade;
RUN;

/* Necessario ordenar a base_ranks */
PROC SORT
	data=base_ranks;
	by Faixa_Idade;
RUN;

/* PROC UNIVARIATE */
/* 	data=base_ranks; */
/* 	var Idade; */
/* 	by Faixa_Idade; */
/* RUN; */

/* PROC MEANS */
/* 	data=base_ranks noprint; */
/* 	var Idade; */
/* 	by Faixa_Idade; */
/* 	output out=base_faixas_idades  */
/* 		(drop=_TYPE_ _FREQ_) */
/* 		N=Quantidade */
/* 		MIN=Minimo */
/* 		MAX=Maximo; */
/* RUN; */


/* Resume a base_ranks por idade e seus intervalos */
PROC SUMMARY
	data=base_ranks;
	var Idade;
	by Faixa_Idade;
	output out=base_faixas_idades /* Gera um output data */
		(drop=_TYPE_ _FREQ_) /* Retira as variaveis _TYPE_ e _FREQ_ */
		N=Quantidade /* Renomeia o N para Quantidade */
		MIN=Minimo /* Renomeia MIN para Minimo */
		MAX=Maximo /* Renomeia MAX para Maximo */;
RUN;


PROC SQL;
	CREATE TABLE alura.FAIXAS_IDADE AS
	SELECT
		Faixa_Idade label="Faixas de idade",
		count(*) AS Quantidade label="Quantidade de idades",
		min(idade) AS Minimo label="Idade mínima",
		max(idade) AS Maximo label="Idade máxima"
	FROM base_ranks
	group by Faixa_Idade
;QUIT;

PROC PRINT data=alura.FAIXAS_IDADE noobs; RUN;
