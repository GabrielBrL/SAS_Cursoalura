/*
 * PROGRAMA CADASTRO PRODUTO E CLIENTE
 * Adapted from "Analise da base de cadastro e clientes.sas":
 * the original LIBNAME pointed at a local AluraPlay course folder
 * (/home/u59047362/AluraPlay); here alura.cadastro_produto and
 * alura.cadastro_cliente are built from small inline samples that match
 * the columns the original script reads (nome, sexo, genero, plataforma,
 * data, preco), so the PROC/DATA logic below is unmodified.
 */

libname alura "./_mock_alura";

data alura.cadastro_produto;
	length nome $20 genero $10 plataforma $10;
	input nome $ genero $ plataforma $ data preco;
	datalines;
Soccer Esporte PS4 201709 89.90
ForgottenEcho Aventura PS4 201411 59.90
Fireshock Acao Xbox 201706 129.90
Dataville Simulacao PC 201603 45.00
NightRunner Corrida Switch 201801 99.90
;
run;

data alura.cadastro_cliente;
	length nome $20 sexo $1;
	input nome $ sexo $;
	datalines;
Reginald M
AnaSil F
Adda F
Stacia F
Samuele F
;
run;

* Checa diretorio;
PROC DATASETS
	lib=alura details;
RUN;

*Para receber os atributos da tabela juntamente com seus indices;
PROC CONTENTS
	data=alura.cadastro_produto;
RUN;

PROC CONTENTS
	data=alura.cadastro_cliente;
RUN;

*Para imprimir as informações contidas na tabela;
PROC PRINT
	data=alura.cadastro_produto;
RUN;

PROC PRINT
	data=alura.cadastro_cliente;
RUN;

*Para mostrar a frenquencia de determinados valores dentro dos atributos;
PROC FREQ
	data=alura.cadastro_cliente;
	table nome sexo;
RUN;

*Para mostrar quantas informações existem daquele mesmo tipo em determinado atributo. Exemplo: Quantos nomes existem na tabela;
PROC FREQ
	data=alura.cadastro_produto nlevels;
	table genero plataforma nome;
RUN;

*Para criar variavel;
DATA teste;
set alura.cadastro_produto;
*Condição;

LENGTH lancamento 3;

IF	data > 201606
	THEN lancamento = 1;
	ELSE lancamento = 0;


IF preco > 100
	THEN acimadopreco = "sim";
	ELSE acimadopreco = "nao";
RUN;

*imprime nova base;
PROC PRINT
	data=teste noobs;
RUN;

PROC FREQ
	data=teste;
	table lancamento acimadopreco;
RUN;

*Para mesclar tabelas;
PROC FREQ
	data=teste;
	table genero*lancamento
	/nocol norow nopercent;*sem coluna sem linha e sem porcentagem;
RUN;

*Imprime em forma de lista;
PROC FREQ
	data=alura.cadastro_produto nlevels;
	table nome;
	table nome*genero
	/list;
RUN;

*Cria um novo banco no diretorio;
DATA alura.cadastro_produto_v2;
set teste;*Atribui as modificações feitas anteriormente;
rename lancamento = flag_lancamento
		acimadopreco = flag_precoalto; *renomeia os atributos;
label Genero = "Gênero"
	lancamento = "Marca 1 para lançamentos e 0 para não lançamentos"
	acimadopreco = "sim para acima do preço e não para um preço aceitável";*descreve os atributos;
RUN;

PROC CONTENTS
	data=alura.cadastro_produto_v2; *mostra as modificações da tabela;
RUN;
