/*************************************************************/
/*---------------- MODELLI MULTILIVELLO ---------------------*/
/*************************************************************/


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

/* LIBNAME User 'C:\Users\daniele.riggi\Desktop\Esame Vitta - Statistical Modeling\esercitazioni\4a_Esercitazione - Modello Multilevel\SAS - Multilevel\02_Dati'; run; */


/*APRIRE LA VISUALIZZAZIONE DELL'OUTPUT IN HTML*/


/*************************************************************/
/*---------------- MODELLI MULTILIVELLO ---------------------*/
/*************************************************************/
/*Importazione del file 'nlschools.txt' come 'File delimitato'*/

/* DATASET DESCRIPTION:

This dataset contains 2287 rows and the following columns: 
lang = language test score (dependent variable)
IQ = Verbal IQ 
class = class ID (133 classi in tutto)
GS = Class size: number of eighth-grade pupils recorded in the class 
   (there may be others: see COMB, and some may have been omitted with missing values). 
SES = Social-economic status of pupil's family. 
COMB = were the pupils taught in a multi-grade class (0/1)? 
   Classes which contained pupils from grades 7 and 8 are coded 1, but only eighth-graders were tested. 

Ruolo delle variabili:
 
lang = variabile dipendente di primo livello;
IQ = variabile indipendente di primo livello;
SES = variabile indipendente di primo livello;
GS = variabile indipendente di secondo livello;
COMB = variabile indipendente di secondo livello.
   */

title 'Eighth-Grade Pupils in the Netherlands';
data nlschools;
set nlschools;
label lang = "language test score" 
      IQ = "verbal IQ"
	  class = "class ID"
	  GS = "class size"
	  SES = "family socio-economic status"
	  COMB= "dummy of multi-grade class";
run;

proc print data=nlschools(obs=10) label; 
run;

/*---------- ANALISI PRELIMINARE ---------*/

/*Distribuzione di frequenze delle classi*/
proc freq data=nlschools nlevels;
/*
'nlevels'= per visualizzare il numero di livelli (=valori o categorie)
           della variabile di cui si costruisce la distribuzione di frequenze.
*/
table class;
run;


/*Determinazione degli indici di statistica descrittiva*/
title2 'Descriptive indices';
 proc means data= nlschools;
 run;
/*n.b.: poiche' nel file di origine le colonne "id", "class", "COMB" 
contengono valori scritti fra virgolette, sono interpretate automaticamente da SAS
come variabili in formato stringa. Pertanto non vengono coinvolte nel computo
degli indici di statistica descrittiva.*/

/*Determinazione delle medie di gruppo*/
 proc means data= nlschools;
 class class /ascending;
 run;

/*Matrice di correlazione*/
title2 'Correlation matrix';
proc corr data=nlschools; 
run;


/* BOXPLOTS di lang entro classi*/
/*Procedura preliminare: ordinamento dei dati in base a 'class'*/
title2 'Box plots of lang distribution within classes';
 proc sort data=nlschools;
by class;
run;

   proc boxplot data=nlschools;
      plot lang*class;
      inset nobs mean / header = 'Overall Stats' pos=sw;
   run;


/*------------------- MODELLI MULTILIVELLO CON PROC MIXED --------------------*/

/* SINTASSI ESSENZIALE:

PROC MIXED < options > ; 
CLASS variables ; 
ID variables ; 
MODEL dependent = < fixed-effects > < / options > ; 
RANDOM random-effects < / options > ; 
*/

/*-------- Modello preliminare: 1-way ANOVA ad effetti fissi ------------*/
   /*N.B.: non si tratta di un modello multilivello, poiche' in esso
   la struttura gerarchica dei dati, in questo caso a due livelli, 
   non viene rappresentata mediante l'introduzione degli effetti casuali.
   Tuttavia puo' rappresentare un passo preliminare importante
   per comprendere al meglio le analisi successive. 
   La procedura MIXED permette comunque di costruire anche modelli che
   contengono solo effetti fissi. */

title '1-way fixed-effects ANOVA';
proc mixed data = nlschools;
  class class;
  model lang = class / solution chisq cl;
 /*Alcune opzioni dello statement 'model':
  'solution' = per visualizzare le stime degli effetti fissi;
  'chisq' = per visualizzare i test di significativita' per gli effetti fissi;
  'cl' = per visualizzare gli intervalli di confidenza per gli effetti fissi basati sulla
         statistica t di Student.
  */
run;


/*--- Costruzione di alcuni modelli multilivello ---*/
/*-------- Empty model: 1-way ANOVA ad effetti casuali ------------*/

/* 
LANGij =  0j + rij   
where 
0j =  00 + u0j 

rij ~ N(0, 2) 
u0j ~ N(0, 2)


*/


title 'Empty model';
proc mixed data = nlschools cl covtest noitprint;
/* Alcune opzioni:
'cl' = per visualizzare gli intervalli di confidenza per le componenti di varianza
		(metodo di Wald, basato sulla distribuzione Chi-Quadrato);
'covtest' = per visualizzare gli standard error asintotici e il test Z di Wald per
            le componenti di varianza;
'noitprint' = per sopprimere in output la visualizzazione della cronologia delle iterazioni.
'method=' = per specificare il metodo di stima. Per default è REML (REstricted Maximum Likelihood).
            Altra possibile opzione: ML.
*/
  ods output SolutionR =RandomEffects;
  /*'ods output SolutionR=' = per salvare in un file di dati esterni le previsioni BLUP degli
     effetti casuali con gli intervalli di previsione.*/
  class class;
  model lang =  / solution chisq cl;
  random intercept / subject = class type = un solution cl;  
 /*Alcune opzioni dello statement 'random' (per indicare i parametri casuali del modello):
  'subject=' = per specificare l'unità di secondo livello; 
  'type=' = per specificare il tipo di struttura della matrice di var-cov degli effetti casuali.
            Opzione: 'un'= matrice di var-cov non strutturata;
  'solution' = per visualizzare le previsioni puntuali degli effetti casuali, ossia i valori previsti
               dei residui di secondo livello;
  'cl' = per visualizzare gli intervalli di confidenza per gli effetti casuali costruiti con
         la distributione t di Student.
  */
run;
quit;
