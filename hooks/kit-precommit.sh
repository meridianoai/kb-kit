#!/usr/bin/env bash
kit_main() {
# Tutto il corpo sta dentro `kit_main` per le ragioni scritte in `gate-lock-precheck.sh`, e qui
# il guasto era peggio: `hooks/pre-commit` si accontentava del `[ -f ]` e leggeva il codice di
# uscita con un `|| exit 1`, quindi una copia vuota o troncata di QUESTO file usciva 0, il `||`
# non scattava, e un'esca vera entrava nel commit senza una riga a schermo e senza che nessuno
# dei tre layer avesse guardato. Misurato. Nello stesso giro quel ricevente ha preso `[ -f ] &&
# [ -s ]` e un ramo per i codici fuori contratto, quindi le due meta' vanno lette insieme: il
# file vuoto non lo prende nessun wrap - non c'e' niente da leggere - e lo prende la guardia;
# il file troncato lo prende il wrap, e il codice che ne esce lo smista il ramo. (#277)
# I controlli pre-commit del kit, in un file solo che si copia identico.
#
# Sta qui e non dentro `pre-commit` perche' lo slot `pre-commit` non e' del kit: git ne
# tiene UNO per evento, e il repo che riceve gli hook puo' averne gia' uno suo. Il kit
# spedisce i controlli sotto un nome proprio; chi ha un `pre-commit` suo lo invoca da li'
# invece di farsi sovrascrivere.
#
# Due controlli indipendenti, con rimedi diversi: il lock del review gate e il privacy guard.
# Uscita: 0 si puo' committare, 1 no.
set -uo pipefail

# `CDPATH` neutralizzato UNA volta per tutto il file - e, come dice il capoverso in fondo, per
# ogni processo che il file lancia - prima di qualunque `cd`: bash cerca in
# CDPATH ogni operando la cui prima componente non sia `.` o `..`, e l'operando qui sotto e'
# esattamente uno di quelli - `pre-commit` invoca questo file come `hooks/kit-precommit.sh`,
# relativo alla root, quindi `dirname` risponde `hooks`.
#
# Il danno misurato NON e' quello che ci si aspetta, e vale la pena scriverlo perche' cambia
# cosa si va a cercare: su un match in CDPATH `cd` STAMPA il path risolto su stdout, e quello
# stdout finisce dentro il `$(...)` che costruisce `HERE`, che diventa una stringa di DUE
# righe. Quindi non si leggono i controlli di un altro clone: non si legge niente. Il lock del
# review gate degrada all'avviso non bloccante qui sotto, e il layer 1 rifiuta affermando che
# `privacy-precheck.sh` non c'e' o non si legge - falso, il file c'e' ed e' leggibile - e
# mandando a ricopiarlo, cioe' a un rimedio che non puo' funzionare. Ogni commit rifiutato,
# identico nelle due strade di attivazione.
#
# E non serve nessun altro clone: basta `CDPATH=.` esportato. Ma non basta una voce qualunque, e
# la forma esatta conta perche' decide chi e' esposto: `cd` stampa quando a produrre il match e'
# una VOCE di CDPATH, quindi una voce non vuota che NON contiene un `hooks/` e' innocua quanto
# l'assenza della variabile. `.` invece un `hooks/` ce l'ha sempre, in un repo che ha ricevuto
# questi hook, ed e' una voce come le altre. La voce VUOTA vuol dire la directory corrente e non
# fa stampare, ma e' innocua per la sua POSIZIONE e non per essere vuota: `CDPATH=:altro` non
# morde, `CDPATH=altro:` si', perche' vince la prima voce che matcha. Misurato su otto forme.
#
# `unset` e non `CDPATH=` davanti alla sola `cd`, e la differenza NON e' un argomento sul
# futuro: `unset` toglie la variabile anche dall'EXPORT, quindi i tre processi che questo file
# lancia piu' sotto non se la ritrovano, mentre la forma per-comando gliela lascia. E' la strada
# su cui le due forme si distinguono OGGI - sulla `cd` qui sotto, che e' l'unica del file, sono
# indistinguibili, e senza un test su quella strada questa scelta resterebbe argomentata qui e
# basta.
#
# Il terzo di quei tre e' `$HOME/bin/privacy-precheck`, il guard personale del nodo, che non fa
# parte del kit: da oggi non vede piu' CDPATH, ed e' un cambiamento voluto, non un effetto
# collaterale. La ragione, in una riga: un controllo che risolve una directory per nome con
# CDPATH avvelenato legge le regole di un'ALTRA cartella e passa, e un controllo che passa
# avendo guardato la cosa sbagliata non ha modo di dirlo; uno che non trova le proprie regole
# almeno puo'. Il prezzo e' nominato nel changelog, perche' chi ha un guard personale che
# contava su quella variabile lo scopra dal record e non dal silenzio.
#
# CONTRO CHI vale questa neutralizzazione, perche' non vale contro tutti. Piena sulle due strade
# di attivazione che il kit prescrive, che eseguono questo file con `bash`: li' regge anche se
# chi committa ha una CDPATH `readonly`, perche' `readonly` non attraversa `exec` (misurato).
# Sulla strada NON prescritta - un `pre-commit` del repo che fa `source` di questo file invece
# di eseguirlo - vale due cose in meno: toglie CDPATH anche al codice del chiamante, e con una
# CDPATH `readonly` non regge affatto, perche' `unset` fallisce e la `cd` qui sotto risolve
# altrove come prima. Quel fallimento e' rumoroso (`cannot unset: readonly variable`), quindi e'
# rilevabile e non silenzioso, ma la promessa li' e' dichiarata e non mantenuta. (#290)
unset CDPATH
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Lock del review gate: blocco duro, esce con il proprio messaggio. Va per primo perche'
# se un gate sta girando questo commit e' irrecuperabile comunque, e la sua diagnosi non
# deve arrivare sotto quella del privacy guard, che prescrive tutt'altro rimedio.
#
# Tre stati e non due, ed e' la stessa regola che il layer 1 applica piu' sotto. Il file che NON
# C'E' resta com'era, un avviso sopra un commit che passa: questo giro non lo tocca, e se quel
# ramo debba invece rifiutare - come fa ogni altro controllo spedito dal kit che non gira - e'
# una domanda aperta e ha una issue sua (#134), non una cosa da decidere di passaggio qui.
# Il file che c'e' e NON SI LEGGE e' un altro stato, e prima finiva a `bash`, che rifiutava il
# commit stampando `Permission denied` accanto al PATH ASSOLUTO del nodo - la famiglia della #18.
# Lo stesso guasto aveva trattamenti opposti nei due controlli, perche' il layer 1 il suo
# `[ ! -r ]` con la diagnosi del kit ce l'ha da sempre. Il verdetto non cambia (era un rifiuto e
# resta un rifiuto), cambia che a stamparlo e' il kit. (#271)
if [ ! -f "$HERE/gate-lock-precheck.sh" ]; then
  # nome relativo alla root, dove git esegue gli hook: "$HERE" e' assoluto e porterebbe a
  # schermo utente e filesystem di chi committa, in un messaggio fatto per essere incollato
  echo "avviso: manca hooks/gate-lock-precheck.sh: il controllo sul lock del review gate" >&2
  echo "        non sta girando. Ricopialo dalla cartella hooks/ del kit." >&2
elif [ ! -r "$HERE/gate-lock-precheck.sh" ] || [ ! -s "$HERE/gate-lock-precheck.sh" ]; then
  # `-s` accanto a `-r` e per lo stesso motivo: sono i due modi in cui quel file c'e' e non si
  # puo' usare. Il vuoto non lo prende nient'altro - il corpo di quel file sta dentro una
  # funzione apposta perche' un taglio INTERNO diventi un errore di sintassi, ma di un file
  # vuoto non c'e' niente da leggere, e `bash` ci esce 0, che vuol dire «si puo' committare».
  # Misurato: con quel file vuoto e un gate DAVVERO in corso, il commit passava e atterrava
  # sull'HEAD staccato che il gate teneva. (#277)
  echo "!!! kit-precommit: hooks/gate-lock-precheck.sh c'e' ma non si puo' usare (non si legge," >&2
  echo "    oppure e' vuoto), quindi il controllo sul lock del review gate non sta girando. Il" >&2
  echo "    commit e' rifiutato per questo e non per un lock: se un gate sta davvero girando su" >&2
  echo "    questo repo, questo rifiuto non lo dice. Correggi i permessi di quel file, o" >&2
  echo "    ricopialo dalla cartella hooks/ del kit." >&2
  exit 1
else
  # Il lock dichiara DUE esiti e chi lo riceve ne implementava uno: `|| exit 1` legge come «ha
  # rifiutato, la diagnosi l'ha stampata lui» QUALUNQUE codice non-zero, compresi quelli che non
  # sono suoi. Misurato con quel file corrotto da un errore di sintassi e un diff del tutto
  # innocuo: `bash` esce 2, il commit e' rifiutato, e a schermo c'e' SOLO la riga di `bash` -
  # quella col path assoluto - e nessuna riga del kit. Un contratto a N esiti dichiarati ne ha
  # sempre N+1, e il ramo di troppo non puo' ricadere su uno dei previsti: e' la regola che il
  # layer 1 scrive per esteso piu' sotto, e qui vale per la stessa ragione. (#271)
  bash "$HERE/gate-lock-precheck.sh"
  rc_lock=$?
  case "$rc_lock" in
    0) ;;
    1) exit 1 ;;
    *)
      echo "!!! kit-precommit: il controllo sul lock del review gate e' uscito $rc_lock, che non" >&2
      echo "    e' fra i codici del suo contratto (0 si puo' committare, 1 no). Non si sa quindi" >&2
      echo "    se abbia guardato il lock, e QUESTO rifiuto non viene da lui: viene dal codice di" >&2
      echo "    uscita. Se sopra c'e' una riga '!!! commit rifiutato:', l'ha fatto in tempo a" >&2
      echo "    stamparla e vale quello che dice; questo messaggio non la sostituisce." >&2
      if [ "$rc_lock" -eq 2 ]; then
        echo "    2 e' il codice con cui bash esce quando lo script che sta eseguendo ha un" >&2
        echo "    errore di sintassi: in quel caso la riga di errore qui sopra e' di bash, non di" >&2
        echo "    questo guard, e non e' un errore del tuo commit." >&2
      fi
      echo "    Cosa guardare, invece di dedurre la causa dal numero: 'bash -n" >&2
      echo "    hooks/gate-lock-precheck.sh' dice se quel file e' sintatticamente valido, e il" >&2
      echo "    confronto con la copia del kit dice se e' quella giusta." >&2
      exit 1 ;;
  esac
fi

# Chi ha impostato `fail` si ricorda, layer per layer: i tre leggono liste diverse e solo il
# primo legge la dichiarazione di `.kit-tier`, quindi il rimedio in fondo si sceglie sulla
# causa e non sul fatto che qualcosa abbia fallito. (#47)
fail=0
fail_1=0
fail_2a=0
fail_2b=0

# Layer 1: generic, public-safe detectors (committed)
# Se il file non c'e' `bash` esce 127, se non si legge 126, e il blocco scattava attribuendo
# a questo layer un leak che nessuno ha visto: da quando il rimedio nomina la causa, quella
# diventa un'affermazione ("vedi `leak:` qui sopra") su un output che non esiste, e prescrive di
# dichiarare una stringa che non c'e'. Il layer 1 DICHIARA 0, 1 o 3 - i tre codici elencati
# dalla sua intestazione - quindi "non ha girato" e' uno stato suo e si
# rifiuta con la propria diagnosi. Tre sono quelli dichiarati e non quelli possibili: quello
# che il layer 1 puo' emettere e' un insieme piu' grande, e il ramo che se ne occupa sta piu'
# sotto (#269). L'esito non cambia, il
# commit era gia' rifiutato; cambia che non si passa piu' per un errore di bash, che stampa
# il path assoluto accanto a cui ha cercato - la famiglia della #18. (#47)
#
# Il 3 e' arrivato con la dichiarazione di tier (#123) e l'enumerazione qui sopra diceva
# ancora "0 o 1": e' l'argomento con cui questo file distingue i codici PROPRI del layer 1 da
# quelli di `bash`, quindi tenerla vera non e' cosmetica. Il codice nuovo e' 3 e non 2
# apposta: `bash` esce 2 su un errore di sintassi dello script che sta eseguendo, e una copia
# corrotta di `privacy-precheck.sh` sarebbe arrivata qui sotto il codice che vuol dire
# "diagnosi gia' stampata", senza che nessuno avesse stampato niente.
if [ ! -r "$HERE/privacy-precheck.sh" ]; then
  echo "!!! kit-precommit: privacy-precheck.sh non c'e' o non si legge, accanto a questo file,"
  echo "    quindi il layer 1 non sta girando: nessun detector generico ha guardato questo"
  echo "    diff. Il commit e' rifiutato per questo e non per un leak, quindi non c'e' niente"
  echo "    da dichiarare in .kit-tier. Ricopialo dalla cartella hooks/ del kit."
  exit 1
fi
# Uscita 3 = il layer 1 ha rifiutato la PROPRIA CONFIGURAZIONE - la dichiarazione in
# `.kit-tier`, o una neutralizzazione che non e' girata - non trovato un leak.
# I due esiti non si sommano: il rimedio in fondo segue la causa (#47), e per un leak dice di
# dichiarare il valore. Su un rifiuto della configurazione quel rimedio manda a dichiarare una
# stringa che nessuno ha stampato, a caccia di una riga `leak:` che non esiste - cioe'
# esattamente il difetto che la #57 ha misurato sulla vecchia allowlist per-clone. La regola
# le e' sopravvissuta e vale di qualunque configurazione: un rifiuto della propria non si
# traveste da leak. La diagnosi l'ha gia' stampata `privacy-precheck.sh`, ed e'
# completa: si esce senza aggiungerci sopra il calderone, come fa il lock del gate qui sopra.
#
# Il contratto del layer 1 ha QUATTRO esiti possibili e ne dichiara tre, e per un po' questo
# file ne ha implementati tre: il `3` aveva il suo ramo, lo `0` passava, e **tutto il resto**
# finiva nel ramo del leak. Fra "tutto il resto" c'e' proprio il `2` di `bash`, cioe' il caso
# che il commento qui sopra nomina come ragione per cui il codice nuovo e' 3 e non 2. Con una
# copia corrotta di `privacy-precheck.sh` e un diff del tutto innocuo, il messaggio in fondo
# affermava tre cose false insieme - che ci fosse una riga `leak:` sopra, che il rimedio
# dipendesse da quale detector la nomina, e che dichiarare un valore in `.kit-tier` c'entrasse
# qualcosa - sopra un messaggio di sintassi di `bash`. (#269)
#
# La regola generale, ed e' il motivo per cui questo e' un `case` e non tre `[ ]`: chi RICEVE
# un contratto a codici di uscita ha bisogno di un ramo per **cio' che il contratto non
# prevede**, e quel ramo non puo' ricadere su uno dei casi previsti. Se ci ricade, un guasto si
# traveste da diagnosi normale, e chi legge segue un rimedio che non c'entra.
#
# E un codice di uscita dice COME E' FINITO l'ultimo comando, non SE lo script e' arrivato in
# fondo: sono due domande diverse, e nessun valore della prima risponde alla seconda. Un layer 1
# che muore a meta' eredita il codice del comando su cui si e' fermato, che puo' essere 0 o 1
# esattamente come quello di una passata completa - quindi DUE DEI TRE CODICI DICHIARATI sono
# ambigui, e il ramo qui sotto, che copre cio' che il contratto non prevede, non li tocca.
#
# Misurato sui 672 punti di troncatura di quel file, con un'esca vera staged: 214 escono 0 senza
# aver nominato niente, 4 escono 0 DOPO aver stampato `!!! leak:`, 19 escono 1 senza aver
# nominato niente, 435 escono 2. Un file VUOTO - la forma piu' comune di copia fallita, un `cp`
# interrotto, un `>` che tronca - sta con i 214, e il `[ ! -r ]` qui sopra non lo ferma perche'
# guarda la leggibilita' e non il contenuto. Prima di questo ramo i 218 passavano, nei quattro
# peggiori col leak a schermo sopra un commit riuscito, e i 19 arrivavano al calderone come un
# leak. (#271)
#
# Quindi al codice non si crede da solo: si richiede il SEGNALE POSITIVO che il layer 1 stampa
# arrivando in fondo. Non e' un meccanismo nuovo, sono righe che stampa gia'; quello che e' nuovo
# e' che il segnale sia APPAIATO al codice, ed e' l'appaiamento a chiudere il caso peggiore. `0`
# vuol dire «arrivato in fondo senza bloccare», e su quel percorso stampa sempre una riga `OK:
# privacy-precheck (`; `1` vuol dire «un detector ha parlato», e quel codice nasce in un punto
# solo, la riga `!!! leak:`. I quattro troncamenti che stampano il leak escono 0, quindi la riga
# del leak non li salva: a 0 manca la riga che il percorso pulito stampa sempre. Misurato
# nell'altro verso, ed e' cio' che rende la coppia esatta invece che prudente: nessun troncamento
# esce 1 avendo stampato `!!! leak:`, e nessuno esce 3 - i rifiuti della configurazione stampano
# la propria diagnosi prima di uscire, quindi il 3 non e' ambiguo e non ha bisogno di segnale.
#
# Il segnale si cerca A INIZIO RIGA, ed e' load-bearing: le righe che i detector ristampano dal
# diff portano davanti il numero di riga (`12:...`), quindi senza l'ancora un payload che
# contenga il testo del segnale lo fabbrica. Non e' teorico e non e' nemmeno difficile: con il
# layer 1 troncato dopo i detector, una riga staged che porti insieme un'esca e la stringa `OK:
# privacy-precheck (` fa uscire 0 con il leak a schermo, e senza ancora il commit passa - cioe'
# il caso peggiore che questo ramo esiste per chiudere, rimesso da un carattere. Misurato.
#
# `case` e non `printf | grep -q`, e non e' una preferenza: `grep -q` esce al primo match e
# chiude la pipe, quindi su un output piu' grande del buffer `printf` prende SIGPIPE e sotto
# `pipefail` la pipeline risponde non-zero AVENDO trovato la riga. E' la forma che questo repo
# vieta per nome due volte in `scripts/review-gate` (#36), e qui morde proprio sul ramo del leak,
# dove la riga cercata e' la PRIMA e sotto ci sono fino a 20 righe per detector: misurato non
# deterministico fra i 70 e i 100 KB di output, cioe' due diagnosi diverse per lo stesso commit a
# due tentativi. `case` confronta in memoria, senza pipe e senza un processo in piu'.
#
# I due segnali sono quindi pattern di `case` e non regex, e l'ancora non e' un `^` dentro la
# stringa - li' sarebbe un carattere qualunque da confrontare - ma la FORMA del pattern: inizio
# stringa, oppure subito dopo un newline. L'espansione e' fra virgolette, quindi cio' che
# contengono si confronta ALLA LETTERA: un `*` o un `[` in un segnale futuro resterebbe se stesso
# invece di diventare un metacarattere. Misurato, perche' la prima stesura di questo commento
# affermava il contrario e prescriveva una cautela che non serve.
#
# Il costo, ed e' visibile a chi committa: l'output del layer 1 non arriva piu' a schermo mentre
# gira, ma subito dopo. Cio' che continua a passare in diretta e' lo stderr - l'errore di `bash`
# su una copia rotta, che e' proprio la riga che queste diagnosi commentano, e quello dei comandi
# che quel file invoca. Su stdout non resta niente in diretta: quel file non ci scrive mai
# direttamente su stderr (misurato: zero `>&2`).
require_end_line() {   # <segnale>: cio' che il layer 1 stampa arrivando in fondo con QUESTO codice
  case "$out_1" in
    "$1"*|*$'\n'"$1"*) return 0 ;;
  esac
  # Cosa questo ramo SA: un numero, e che nell'output manca la riga che quel codice porta con se'
  # quando lo script arriva in fondo. Da li' «e' morto a meta'» e' la spiegazione, non un fatto
  # osservato - l'altra e' che quella riga sia cambiata nel produttore senza che questo file lo
  # sappia - e le due si distinguono col controllo qui sotto. Il ramo gemello otto righe sopra
  # dice «non si sa se sia arrivato in fondo» per la stessa ragione, imparata un giro prima: un
  # messaggio non afferma cio' che il codice non ha guardato. (#269, #271)
  echo "!!! kit-precommit: il layer 1 e' uscito $rc_1, ma nel suo output manca la riga che stampa"
  echo "    su ogni percorso che arriva in fondo con quel codice."
  echo "    Quindi non ci e' arrivato - una copia vuota o troncata esce cosi', col codice"
  echo "    dell'ultimo comando che ha fatto in tempo a eseguire - oppure quella riga e' cambiata"
  echo "    nel produttore, e allora i due file non sono della stessa copia del kit."
  echo "    QUESTO rifiuto non viene da un detector e non dice niente del tuo diff: il layer 1"
  echo "    non l'ha guardato tutto. Se sopra c'e' una riga 'leak:', ha fatto in tempo a"
  echo "    stamparla e vale quello che dice; questo messaggio non la sostituisce."
  echo "    Cosa guardare, invece di scegliere fra le due: 'bash -n hooks/privacy-precheck.sh'"
  echo "    dice se quel file e' sintatticamente valido - una copia troncata spesso lo e' - e il"
  echo "    confronto con la copia del kit dice se e' quella giusta e se e' intera."
  exit 1
}
out_1="$(bash "$HERE/privacy-precheck.sh" staged)"
rc_1=$?
[ -z "$out_1" ] || printf '%s\n' "$out_1"
case "$rc_1" in
  0) require_end_line 'OK: privacy-precheck (' ;;
  1) require_end_line '!!! leak: '; fail=1; fail_1=1 ;;
  3) exit 1 ;;
  *)
    # Quello che questo ramo sa e' UN NUMERO, e la prima stesura ne ha dedotto due cose che
    # non aveva guardato: che sopra non ci fosse nessuna riga `leak:`, e che la causa fosse
    # una copia corrotta. Sono false tutte e due su stati raggiungibili, e la prima e' la
    # peggiore perche' su `d6248bc` la frase corrispondente era VERA. Bash esegue un comando
    # alla volta, quindi una copia TRONCATA fa girare i detector, stampare `!!! leak: email`,
    # e solo dopo morire sul costrutto incompleto: li' la riga c'e', e la smentita le finisce
    # due righe sotto. Misurato, e trovato da una passata di review su questo stesso blocco -
    # cioe' la specie che il blocco corregge, rimessa dalla correzione.
    #
    # Quindi si dice cosa il codice HA verificato, e per il resto si da' un CONTROLLO invece
    # di una causa: `bash -n` distingue il file rotto da quello sano, e il confronto col kit
    # distingue la copia sbagliata da quella giusta. Su un 130 o un 143 - il layer 1 ucciso da
    # un segnale - il file e' intatto e prescrivere di ricopiarlo manderebbe altrove.
    echo "!!! kit-precommit: il layer 1 e' uscito $rc_1, che non e' fra i codici che il suo"
    echo "    contratto dichiara (0 niente da bloccare, 1 un detector ha parlato, 3 ha"
    echo "    rifiutato la propria configurazione). Non si sa quindi se sia arrivato in fondo,"
    echo "    e QUESTO rifiuto non viene da un detector: viene dal codice di uscita. Se sopra"
    echo "    c'e' una riga 'leak:', il layer 1 ha fatto in tempo a stamparla e vale quello"
    echo "    che dice; questo messaggio non la sostituisce."
    if [ "$rc_1" -eq 2 ]; then
      echo "    2 e' il codice con cui bash esce quando lo script che sta eseguendo ha un"
      echo "    errore di sintassi: in quel caso la riga di errore qui sopra e' di bash, non"
      echo "    di questo guard, e non e' un errore del tuo commit."
    fi
    echo "    Cosa guardare, invece di dedurre la causa dal numero: 'bash -n"
    echo "    hooks/privacy-precheck.sh' dice se quel file e' sintatticamente valido, e il"
    echo "    confronto con la copia del kit dice se e' quella giusta. Un file valido e"
    echo "    identico a quella del kit che esce cosi' e' un caso da segnalare a monte."
    # Si esce qui, come fanno il ramo del 3, quello del file illeggibile e `require_end_line`,
    # quindi i layer 2a e 2b NON girano: prima giravano, ed e' un cambiamento che il changelog
    # dichiara. La ragione e' la stessa di tutti i rami gemelli - non mettere questa diagnosi
    # nel calderone in fondo, che prescrive rimedi per layer che hanno parlato.
    exit 1 ;;
esac

# Layer 2a: per-clone private denylist (gitignored), one extended-regex per line.
# Path canonico della skill privacy-guard; `hooks/privacy-patterns.local` resta come
# fallback per i cloni non ancora migrati.
# I messaggi nominano la SORGENTE, non il path risolto: i due path dichiarati sono relativi
# e si stampano come sono, mentre il valore di PRIVACY_DENYLIST porterebbe a schermo utente
# e filesystem di chi committa, in un output che si incolla - la famiglia della #18. (#28)
#
# Tutti e due i path dichiarati sono relativi alla ROOT DEL WORKING TREE, non risolti accanto
# a questo script: git esegue gli hook da li' in tutte e due le strade di attivazione, ed e'
# la stessa regola che `privacy-precheck.sh` usa per la dichiarazione di tier e che
# `pre-commit` usa per il proprio entry point. Il fallback risolveva con `$HERE` e stampava un
# path della root: le due coincidono finche' la cartella degli hook sta dentro il repo, e con
# `core.hooksPath` assoluto fuori dal working tree no. Misurato: la denylist nel `hooks/` del
# repo non veniva nemmeno letta, quindi il layer 2a spariva in silenzio e il commit passava
# col token dentro, e nel verso opposto il file si trovava ma il path stampato non esisteva. (#48)
#
# `PRIVACY_DENYLIST` e' una DICHIARAZIONE esplicita di chi committa, non un tentativo: se il
# path non esiste, la condizione sotto non distingueva "non e' stato dichiarato niente" da "e'
# stato dichiarato qualcosa che non c'e'", e scartava la dichiarazione insieme al suo nome. I
# due versi misurati: senza nessun'altra lista il layer 2a spariva e il commit usciva 0 col
# token dentro; con la legacy presente il rifiuto nominava `hooks/privacy-patterns.local
# (legacy fallback)` e mandava a togliere il token da un file che chi committa non aveva
# nominato. Nello stesso blocco, permessi 000 e riga malformata rifiutano gia' (#39): un path
# sbagliato e' lo stesso errore a un carattere di distanza e non puo' avere l'esito opposto.
# Il valore NON si stampa: e' un path del nodo di chi committa, la famiglia della #18. (#55)
DENY="${PRIVACY_DENYLIST:-.local/privacy-denylist.txt}"
DENY_SRC="$DENY"
[ -z "${PRIVACY_DENYLIST:-}" ] || DENY_SRC="the file named by PRIVACY_DENYLIST"
if [ -n "${PRIVACY_DENYLIST:-}" ] && [ ! -f "$DENY" ]; then
  echo "!!! kit-precommit: PRIVACY_DENYLIST is set, but there is no file at that path."
  echo "    Layer 2a is NOT running: a declaration that does not resolve is either this"
  echo "    layer disappearing in silence, or another list applied under the name of the"
  echo "    one you declared. Fix the variable or unset it. The value is not printed here:"
  echo "    it is a path on the committer's node."
  exit 1
fi
# Il fallback qui sotto scatta SOLO a variabile non impostata: la catena dei due path
# dichiarati non e' il cestino di una dichiarazione fallita. Dice questo e non "da qui in giu'
# la variabile non e' valorizzata", che sarebbe falso sul percorso in cui e' valorizzata e il
# file esiste - da li' si prosegue con la lista dichiarata.
if [ ! -f "$DENY" ]; then
  DENY="hooks/privacy-patterns.local"
  DENY_SRC="hooks/privacy-patterns.local (legacy fallback)"
fi
# Nella configurazione in cui la regola cambia - questo file non sta nel `hooks/` del working
# tree e la denylist legacy e' rimasta accanto a lui - il layer 2a smetterebbe di girare senza
# dire niente, cioe' il pass silenzioso si sposterebbe invece di sparire. Non ci si arriva
# altrimenti: dal `hooks/` del working tree i due path sono lo stesso file.
# Il messaggio dice cosa ha VISTO e non perche': la condizione e' "$HERE non e' hooks/", e
# nominare una causa sola sarebbe la stessa specie di difetto che il giro della #48 correggeva.
# Il file si nomina, la cartella no: sarebbe il path del nodo. (#48)
#
# QUALE strada ci arriva, misurato invece che dedotto: il `pre-commit` che il kit spedisce
# invoca `hooks/kit-precommit.sh` RELATIVO ALLA ROOT, quindi lo script che gira e' sempre
# quello del working tree e "$HERE" e' sempre `<root>/hooks` - anche con `core.hooksPath`
# fuori dal repo, che il commento diceva essere la strada abituale e non lo e'. Il ramo esiste
# solo con un entry point che risolve accanto a se' (`dirname $0`), cioe' la forma vecchia che
# `template-check` accetta ancora (#27). Nelle due strade spedite la stessa denylist fuori
# posto non viene vista affatto e il commit esce 0 col token dentro: il buco e' pre-esistente
# a questo giro e sta nella copertura del rilevamento, non in questo ramo. (#131)
#
# Rifiuta, e prima era un avviso su stderr sopra un commit riuscito. Toglierne il silenzio
# senza togliere il pass lasciava chi non legge stderr esattamente dove stava prima, con una
# riga in piu' che non ha letto; e la dottrina che questo file dichiara nel ramo del `mktemp`
# fallito ("layer 2a must not disappear in silence") era applicata quattro volte e non alla
# quinta. Il puntatore e' al ramo e non a una distanza in righe: la distanza invecchia al primo
# giro che tocca il file, ed era gia' sbagliata quando l'ha trovata il gate.
# La ragione per cui il pass poteva essere accettabile era che altri layer guardavano lo
# stesso commit. Non vale piu': i detector di dati personali sono usciti dal path di commit
# nel regime privato, quindi in un repo che dichiara `tier: private` questo e' l'unico
# presidio bloccante sui token. Il rimedio e' quello che l'avviso stampava gia'. Resta fuori
# il caso della denylist ASSENTE, che e' un'assenza voluta e non un layer che doveva
# girare. (#59)
if [ ! -f "$DENY" ] && [ -f "$HERE/privacy-patterns.local" ]; then
  echo "!!! kit-precommit: c'e' un privacy-patterns.local accanto a questo file, che non sta"
  echo "    nel hooks/ del working tree. Il layer 2a legge la denylist dalla root, quindi quel"
  echo "    file non sta filtrando niente e questo layer NON sta girando: spostalo in"
  echo "    .local/privacy-denylist.txt, che e' il path canonico e si risolve da li'."
  exit 1
fi
if [ -f "$DENY" ]; then
  # Il guard deve rifiutare anche quando la lista non si riesce ad APRIRE, non solo quando
  # non si riesce a interpretarla: la validazione qui sotto guarda la lista dopo averla
  # letta, e una lettura fallita lascia il file dei pattern vuoto, che `[ -s ]` scarta in
  # silenzio. Stesso esito della #39 per un'altra strada, misurato con una denylist a
  # permessi 000: `grep: Permission denied` sopra un commit riuscito, col token dentro.
  pat="$(mktemp "${TMPDIR:-/tmp}/privacy-patterns.XXXXXX" 2>/dev/null)"
  if [ -z "$pat" ]; then
    echo "!!! kit-precommit: cannot create a temp file, so the per-clone denylist is not"
    echo "    being applied. Refusing: layer 2a must not disappear in silence."
    exit 1
  fi
  # commenti e righe vuote NON sono pattern: una riga vuota matcherebbe qualunque cosa.
  # `grep` esce 1 quando non resta nessuna riga (una lista di soli commenti), e quello e'
  # legittimo: illeggibile e' il 2, ed e' perche' si guarda "> 1" e non "!= 0". Con `pipefail`
  # l'uscita della pipe resta quella di `grep`, perche' `sed` esce 0: la distinzione 1/2 non si
  # perde aggiungendo uno stadio.
  #
  # Il trim c'e' perche' le righe finivano in `grep -f` COSI' COME SONO. Uno spazio in coda o
  # in testa entra nella regex e la spegne senza dirlo; un file CRLF mette `\r` in coda a OGNI
  # riga e spegne la lista INTERA. In tutti e due i casi il commit stampa il verdetto di un
  # commit pulito, cioe' e' la #58 dal verso silenzioso: li' una dichiarazione di esenzione
  # spenta fa bloccare qualcosa che doveva passare e chi lo subisce se ne accorge, qui una
  # dichiarazione di blocco spenta fa passare qualcosa che doveva essere fermato. Il caso CRLF
  # non e' ipotetico: `onboarding.md` prevede Windows nei prerequisiti e prescrive
  # `core.autocrlf=false`, che non tocca un file gitignored scritto a mano.
  #
  # DOPO il filtro e non prima: una riga di soli spazi trimmata diventa una riga vuota, che
  # matcha tutto. Il filtro la toglie gia' (`[[:space:]]` comprende il `\r`, quindi copre anche
  # la riga vuota di un file CRLF), quindi cio' che arriva a `sed` ha almeno un carattere non
  # bianco e il trim non puo' produrre una riga vuota. Su una DENYlist il trim allarga il
  # match, cioe' sbaglia verso il bloccare; e c'e' un TERZO esito, misurato e non ipotetico:
  # una riga che finisce con uno spazio ESCAPATO (`TOKEN\ `, ERE valida che matcha `TOKEN `)
  # diventa `TOKEN\`, cioe' un backslash in coda, e la validazione qui sotto la prende con
  # uscita 2 - quel clone rifiuta OGNI commit finche' non corregge la riga. E' rumoroso e
  # nomina la lista, quindi non e' il pass silenzioso che questo giro toglie, ma va detto: si
  # sceglie il rifiuto diagnosticato invece di un trim che sappia di escape, perche' quello
  # sarebbe il caso da spiegare a chi scrive la lista che questa strada evitava, e sbaglierebbe
  # comunque su `\\ `. Chi vuole davvero uno spazio nel pattern lo scrive
  # `[[:space:]]`. `scripts/refs-audit` legge le proprie liste con `.strip()` e non ha il
  # problema; l'allowlist per-clone che aveva la stessa lacuna (la #58) non esiste piu', e la
  # dichiarazione committata che l'ha sostituita non puo' averla, perche' il suo valore non
  # arriva mai a contenere uno spazio o un `\r`. Questa lista resta l'unica che ha ancora
  # BISOGNO del trim - scritte a mano e lette il kit ne ha altre, le liste di `refs-audit` qui
  # sopra e `.kit-tier` - quindi il trim qui e' l'unico rimasto e non aspetta nessuno. (#129)
  grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$DENY" \
    | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' > "$pat"
  if [ "$?" -gt 1 ]; then
    rm -f "$pat"
    echo "!!! kit-precommit: the per-clone denylist cannot be read."
    echo "    Source: $DENY_SRC"
    echo "    Layer 2a is NOT running: a list the guard cannot read is a layer that"
    echo "    disappears in silence. Fix its permissions or remove the file."
    exit 1
  fi
  if [ -s "$pat" ]; then
    # Una riga malformata NON e' un dettaglio: `grep` esce 2, la condizione dell'if sotto e'
    # falsa, e questo layer non gira senza stampare un verdetto suo, quindi l'output resta
    # quello di un commit pulito. L'unica traccia e' un errore di grep che per giunta nomina
    # il file TEMPORANEO, non la lista. E' il layer che tiene i token specifici, cioe' quello
    # per cui il guard esiste: un refuso lo spegne per intero. Quindi la lista si valida
    # contro input vuoto prima di usarla (valida -> 1, malformata -> 2) e un guard che non sa
    # leggere la propria lista rifiuta. E' la stessa regola con cui `privacy-precheck.sh`
    # rifiuta una dichiarazione che non sa risolvere, per un danno che qui va nel verso
    # opposto, e vale per tutte e tre le sorgenti perche' a essere validato e' cio' che e'
    # stato risolto, non da dove viene. (#39)
    printf '' | grep -qEif "$pat" 2>/dev/null
    if [ "$?" -gt 1 ]; then
      rm -f "$pat"
      echo "!!! kit-precommit: the per-clone denylist is not a valid extended-regex list."
      echo "    Source: $DENY_SRC"
      echo "    Layer 2a is NOT running: left as is, it would let a real leak through with"
      echo "    only a grep error above a successful commit. Fix it (one extended regex per"
      echo "    line) or remove it."
      exit 1
    fi
    # solo le righe AGGIUNTE: altrimenti rimuovere un leak fa fallire il guard
    if git diff --cached -U0 | grep "^+" | grep -v "^+++" | grep -nEif "$pat"; then
      echo "!!! leak: matched $DENY_SRC"; fail=1; fail_2a=1
    fi
  fi
  rm -f "$pat"
fi

# Layer 2b: personal global denylist, if present
if [ -x "$HOME/bin/privacy-precheck" ]; then
  ( "$HOME/bin/privacy-precheck" ) || { fail=1; fail_2b=1; }
fi

if [ "$fail" -ne 0 ]; then
  echo
  echo "Blocked by privacy guard."
  # Il rimedio segue la CAUSA. La dichiarazione la legge il solo layer 1, quindi prescriverla
  # a chiunque venga bloccato e' giusto per uno dei tre e inerte per gli altri due: chi la
  # prova non vede cambiare niente e resta con --no-verify come sola uscita, cioe' l'esito
  # che la #32 ha appena tolto di mezzo, reintrodotto dal messaggio invece che dal codice.
  # Quando ne fallisce piu' d'uno si stampano tutti, ognuno sotto il proprio layer: due
  # rimedi attribuiti si leggono come due cause, due rimedi anonimi come una contraddizione.
  # E' la forma che il lock del gate usa gia', uscendo con il proprio messaggio invece di
  # finire nel calderone. (#47)
  #
  # Il layer 1 ha TRE detector e due soli rimedi possibili, quindi il messaggio dice a quale
  # detector ciascuno si applica invece di prescriverne uno solo: su `private-key` non c'e'
  # niente da dichiarare, e una prescrizione che dicesse di dichiararlo sarebbe la stessa
  # affermazione falsa che la #57 ha misurato, spostata di un detector.
  # I nomi si scrivono NUDI e non nella forma `leak: <nome>` che il detector stampa: la suite
  # distingue chi ha parlato cercando quella stringa nell'output, e un rimedio che la contiene
  # la soddisferebbe da solo - cioe' quelle asserzioni smetterebbero di misurare, restando
  # verdi. Misurato: con la forma citata un test della suite e' uscito rosso, e una passata di
  # mutazione ha poi mostrato che il nome di `private-key` non lo prendeva nessuno. Il test che
  # presidia questa riga misura tutte e due le direzioni.
  if [ "$fail_1" -ne 0 ]; then
    echo "- layer 1, the committed generic detectors ('leak: <detector>' above). Which remedy"
    echo "  applies depends on WHICH detector that line names:"
    echo "  * email, ipv4 - if this repo contains that value BY DESIGN (typically its own mail"
    echo "    domain), declare it in .kit-tier, one per line and LITERAL, as it appears in the"
    echo "    file: 'allow: <value>'. That file is COMMITTED, so the declaration holds on every"
    echo "    clone instead of being redone on each one. And if this repo's content IS personal"
    echo "    data by trade, the declaration to make is 'tier: private': those two detectors"
    echo "    then leave the commit path entirely."
    echo "  * private-key - there is nothing to declare and no declaration reaches it: no"
    echo "    private key is legitimate content of a repo."
  fi
  if [ "$fail_2a" -ne 0 ]; then
    echo "- layer 2a, the per-clone denylist ('leak: matched ...' above). Nothing declared in"
    echo "  .kit-tier reaches this layer, and no tier switches it off: either it is a real"
    echo "  leak, or that pattern no longer belongs in the list and the remedy is to remove it"
    echo "  from $DENY_SRC."
  fi
  if [ "$fail_2b" -ne 0 ]; then
    echo "- layer 2b, the personal guard in ~/bin/privacy-precheck. It is not part of the kit"
    echo "  and neither list above reaches it: its remedy is wherever that guard keeps its own"
    echo "  patterns."
  fi
  echo "Use 'git commit --no-verify' ONLY for a confirmed false positive: repeated, it is how a"
  echo "guard stops protecting while staying installed."
  exit 1
fi
}; kit_main "$@"
