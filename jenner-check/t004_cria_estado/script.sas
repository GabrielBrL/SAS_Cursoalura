/*
 * Adapted from "Cria a varialvel Estado no.sas no cadastro_cliente_v2.sas":
 * the original LIBNAME pointed at a local course folder
 * (/home/u59047362/AluraPlay) and read alura.cadastro_cliente; here that
 * table is built inline with the CPF and cep columns the script reads
 * (cep as a zero-padded 8-digit string, matching the substr(cep,1,2)
 * lookup below), so the PROC FORMAT / DATA step logic is unmodified.
 */

libname alura "./_mock_alura";

data alura.cadastro_cliente;
	length cpf $14 cep $9;
	input cpf $ cep $;
	datalines;
020.017.343-01 04117-975
437.566.711-51 05573-951
629.681.648-43 30071-530
581.223.868-21 08501-183
961.145.928-70 64117-975
439.045.671-48 78118-242
549.960.571-32 77294-125
727.227.518-15 11750-118
871.854.642-80 60251-031
723.112.033-59 35773-524
;
run;

*Aplica um novo formato;
PROC FORMAT;
	VALUE estados_
		low - 09 	= "Grande SP"
		10 - 19 	= "Interior SP"
		19 <-< 29 	= "Rio de Janeiro"
		30 - 39 	= "Minas Gerais"
		80 - high 	= "Região Sul"
		OTHER 		= "Demais Estados";
RUN;


DATA teste1;
set alura.cadastro_cliente (obs=15 keep=CPF cep);*obs serve para limitar o numeros de observações ou linhas
e keep para manter apenas as variaveis ou atributos da tabela mencionadas;
/* Há tambem o DROP que retira as variaveis da tabela  */
	/*Transforma o cep numerico em string*/  /*Aplica o formato acima, necessita do ponto*/
Estado = put(input(substr(cep, 1, 2), best.), estados_.);

RUN;

PROC FORMAT;
	*Inicio do CEP => lista numerica ordenada;
	INVALUE estadosnum_
		low   -  "09" 	= 1
		"10"  -  "19" 	= 2
		"20"  -  "28" 	= 3
		"30"  -  "39" 	= 4
		"80"  -  "87" 	= 5
		OTHER 			= 6;
	*Lista numerica => Nome do estado;
	VALUE estadotxt_
		1 	  = "Grande SP"
		2 	  = "Interior SP"
		3 	  = "Rio de Janeiro"
		4 	  = "Minas Gerais"
		5     = "Região Sul"
		OTHER = "Demais Estados";
RUN;

*Crio uma base com minha variável Estado;
DATA alura.cadastro_cliente_v2;
set alura.cadastro_cliente;

Estado = input(substr(cep, 1, 2), estadosnum_.);
format Estado estadotxt_.;

RUN;

PROC FREQ
	data=alura.cadastro_cliente_v2;
	table estado;
RUN;
