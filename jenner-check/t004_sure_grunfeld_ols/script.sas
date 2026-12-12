/*********************************************************************/
/*************************** MODELLO SURE ****************************/
/*********************************************************************/


/***********  SAS 9.4 **********/

/*
++ Testo di riferimento per il software SAS: Manuale SAS/STAT:
http://support.sas.com/documentation/onlinedoc/stat/index.html#stat121
http://support.sas.com/documentation/cdl/en/statug/66103/HTML/default/viewer.htm#titlepage.htm
http://support.sas.com/documentation/cdl/en/statug/66103/PDF/default/statug.pdf

++ Altri manuali sono disponibili alla pagina:
http://support.sas.com/documentation/94/index.html
*/


/* DIRECTORY DI LAVORO: */
/*Modificare inserendo il percorso opportuno:*/

/* LIBNAME User 'C:\Users\daniele.riggi\Desktop\Corso Bicocca Vittadini\07_Esercitazioni Vitta\3a_Esercitazione\SAS - Modelli Sure'; run; */


/*APRIRE LA VISUALIZZAZIONE DELL'OUTPUT IN HTML*/


/*********************************************************
* MODELLO SURE (Seemingly Unrelated Regression Equations) *
*********************************************************/

/* Procedura di SAS: PROC SYSLIN 

Sintassi essenziale:

PROC SYSLIN options ; 
MODEL response = regressors / options ; 
OUTPUT PREDICTED= variable RESIDUAL= variable ; 
STEST equations ; 
TEST equations ; 
*/

/*ESEMPIO 1: dall'help on-line di SAS*/

   *---------Zellner's Seemingly Unrelated Technique------------* 
   | A. Zellner, "An Efficient Method of Estimating Seemingly   | 
   | Unrelated Regressions and Tests for Aggregation Bias,"     | 
   | JASA 57(1962) pp.348-364                                   | 
   |                                                            | 
   | J.C.G. Boot, "Investment Demand: an Empirical Contribution | 
   | to the Aggregation Problem," IER 1(1960) pp.3-30.          | 
   |                                                            | 
   | Y. Grunfeld, "The Determinants of Corporate Investment,"   | 
   | Unpublished thesis, Chicago, 1958                          | 
   *------------------------------------------------------------*; 

/* Questa applicazione si trova nel lavoro di Zellner (1962). 
   Il modello economico di riferimento, sviluppato da Grunfeld, 
   riguarda la domanda di investimenti:
   la domanda corrente di investimenti lordi di un'azienda e' funzione
   (lineare) del suo capitale sociale all'inizio dell'anno e del valore
   delle azioni in circolazione all'inizio dell'anno.
*/
    
/* DESCRIZIONE DEI DATI 'GRUNFELD':
Serie storica (1935 - 1954) relativa a due societa': General Electric e Westinghouse.
Variabili considerate per entrambe le societa':
i = current gross investment (investimento lordo corrente, ossia al tempo t);
c = beginning-of-year capital stock (capitale all'inizio dell'anno, o anche al tempo t-1);
f = value of outstanding shares at the beginning of the year 
   (valore delle azioni all'inizio dell'anno, o anche al tempo t-1).

Per ciascuna societa' la domanda di investimenti lordi e' rappresentata dall'equazione:
i(t) = beta0 + beta1*c(t-1) + beta2*f(t-1) + u(t),     t=1,...., T .
*/

   data grunfeld; 
   /*The prefix GE stands for General Electric and WH stands for Westinghouse */
      input year ge_i ge_f ge_c wh_i wh_f wh_c; 
      label ge_i = 'Gross Investment, GE' 
            ge_c = 'Capital Stock Lagged, GE' 
            ge_f = 'Value of Outstanding Shares Lagged, GE' 
            wh_i = 'Gross Investment, WH' 
            wh_c = 'Capital Stock Lagged, WH' 
            wh_f = 'Value of Outstanding Shares Lagged, WH'; 
      datalines; 
   1935     33.1      1170.6    97.8      12.93     191.5     1.8 
   1936     45.0      2015.8    104.4     25.90     516.0     .8 
   1937     77.2      2803.3    118.0     35.05     729.0     7.4 
   1938     44.6      2039.7    156.2     22.89     560.4     18.1 
   1939     48.1      2256.2    172.6     18.84     519.9     23.5 
   1940     74.4      2132.2    186.6     28.57     628.5     26.5 
   1941     113.0     1834.1    220.9     48.51     537.1     36.2 
   1942     91.9      1588.0    287.8     43.34     561.2     60.8 
   1943     61.3      1749.4    319.9     37.02     617.2     84.4 
   1944     56.8      1687.2    321.3     37.81     626.7     91.2 
   1945     93.6      2007.7    319.6     39.27     737.2     92.4 
   1946     159.9     2208.3    346.0     53.46     760.5     86.0 
   1947     147.2     1656.7    456.4     55.56     581.4     111.1 
   1948     146.3     1604.4    543.4     49.56     662.3     130.6 
   1949     98.3      1431.8    618.3     32.04     583.8     141.8 
   1950     93.5      1610.5    647.4     32.24     635.2     136.7 
   1951     135.2     1819.4    671.3     54.38     723.8     129.7 
   1952     157.3     2079.7    726.1     71.78     864.1     145.5 
   1953     179.5     2371.6    800.3     90.08     1193.5    174.8 
   1954     189.6     2759.9    888.9     68.60     1188.9    213.5 
   ;
run;

  title 'Grunfeld data';
  proc print data=grunfeld(obs=5) label;
  id year;
  run;

 proc corr data=grunfeld(drop=year) noprob;
 run;

 /*NOTA: la procedura SYSLIN consente di applicare vari metodi di stima,
 fra i quali anche il metodo dei minimi quadrati ordinari (OLS), 
 che rappresenta il metodo di stima di default.
 */

 /*Stima dei parametri dei due modelli con il metodo OLS (un'equazione alla volta)*/

 title 'OLS estimation';
 proc syslin data=grunfeld simple out=OLSgrun_resid; 
 /*Nello statment di PROC SYSLIN e' possibile specificare fra le opzioni:
  'out=': per salvare in un file esterno i valori previsti e i residui di regressione
  (questa opzione richede che successivamente venga specificato lo statement 'output',
  ripetuto tante volte quante sono le equazioni, mediante il quale viene dato un nome
  alle colonne che riportano i residui e i valori previsti);
  'sur', 'ols': sono fra i possibili metodi di stima supportati da PROC SYSLIN.
                Se non si specifica nulla, il metodo di stima considerato e' 'ols':
  'simple': per visualizzare le principali statistiche descrittive per le variabili dipendenti;
  */
  /**** EQUAZIONE PER GE ****/
      ge:      model ge_i = ge_f ge_c /stb dw ; 
	  		   output predicted= OLSge_pred residual=OLSge_res; 
  /**** EQUAZIONE PER WH ****/
      westing: model wh_i = wh_f wh_c /stb dw ; 
  	  		   output predicted= OLSwes_pred residual=OLSwes_res; 
 /* Statement 'model': per specificare le M equazioni dei modelli di regressione.
	  Uso: <label>: MODEL var. dip. = regressori / opzioni;
	Fra le possibili opzioni:
	  'dw': per visualizzare la statistica di Durbin-Watson e i coefficienti di autocorrelazione
	        fra i residui. Conviene usare questa opzione nel caso di serie storiche;
	  'noint': per sopprimere l'intercetta dal modello;
	  'stb': per produrre i coefficienti di regressione standardizzati.
 */
   run;
