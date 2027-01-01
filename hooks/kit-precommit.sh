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
# Cinque controlli indipendenti, con rimedi diversi: il lock del review gate, il rifiuto di un binario
# aggiunto a una kb che ha dichiarato il suo archivio (#1426), il rifiuto di un
# file dichiarato cifrato il cui blob staged e' in chiaro (#570) o il cui nome, area o chiave non
# tornano (#1308), il rifiuto delle impostazioni personali di Claude Code (#929), e il privacy guard.
# Uscita: 0 si puo' committare, 1 no. Con le due opzioni piu' sotto non e' un commit, e le uscite sono scritte li'.
# Gli esiti qui li legge il file, e un `grep` che non trova niente esce 1: con errexit acceso
# finiva li', e il commit era rifiutato sotto la riga `clean` o senza una riga. Ad accenderlo e'
# l'ambiente di chi committa (un `set -e` nel file che `BASH_ENV` nomina, `SHELLOPTS` esportata) o
# un `pre-commit` del repo che prende questo file con `source`, che puo' avere anche una trap ERR.
# Di chi fa `source` pero' la shell deve restare com'era, o i controlli suoi che contano su
# `set -e` smettono di fermare il commit, senza dirlo: per questo, li', l'ultima riga esegue
# `kit_main` in una subshell. Opzioni, trap, variabili e funzioni di qui muoiono con lei, salvo
# `kit_main` stessa, che ha un nome suo apposta; e un rifiuto finisce anche chi chiama (#296).
trap - ERR
set +e -uo pipefail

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
# futuro: `unset` toglie la variabile anche dall'EXPORT, quindi i processi che questo file
# lancia piu' sotto non se la ritrovano, mentre la forma per-comando gliela lascia. E' la strada
# su cui le due forme si distinguono OGGI - sulla `cd` qui sotto, che e' l'unica del file, sono
# indistinguibili, e senza un test su quella strada questa scelta resterebbe argomentata qui e
# basta.
#
# Uno di quelli e' `$HOME/bin/privacy-precheck`, il guard personale del nodo, che non fa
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
# di eseguirlo - vale una cosa in meno: con una CDPATH `readonly` non regge affatto, perche' `unset` fallisce e la `cd` qui sotto risolve
# altrove come prima. Quel fallimento e' rumoroso (`cannot unset: readonly variable`), quindi e'
# rilevabile e non silenzioso, ma la promessa li' e' dichiarata e non mantenuta. (#290)
unset CDPATH
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Le estensioni che decidono che cos'e' un binario in una kb (#1426): un elenco solo, per il commit, per il forge e per
# `scripts/ingest-audit`, che le chiede con `--original-extensions`. Dove un percorso e' cifrato decide solo questo elenco, quindi
# fuori resta cio' che e' anche una chiave o un testo (`.key`, `.pub`, `.dot`, `.pot`)
orig_est_testo="md markdown txt rst adoc csv tsv json jsonl ndjson yaml yml toml ini cfg conf log xml sql html htm css js py sh tex bib ics vcf srt vtt"
orig_est_immagine="png jpg jpeg jpe jfif gif webp svg svgz ico icns bmp tif tiff heic heif avif"
orig_est_altro="pdf doc docx docm dotx odt ott rtf pages xls xlsx xlsm xlsb xltx ods numbers ppt pptx pptm ppsx potx odp epub msg psd ai eps indd mp4 m4v mov avi mkv webm mpg mpeg wmv mp3 wav m4a aac ogg oga opus flac wma aiff amr zip tar gz tgz bz2 xz 7z rar zst db sqlite sqlite3 duckdb parquet p7m m7m tsd dotm xps oxps xlt xltm pps ppsm potm odg vsd vsdx mpp mdb accdb pst dwg azw3 3gp caf"
# Due usi che non sono un commit (#1433). `--added-originals <base>` fa il solo controllo sui binari, su cio' che l'indice ha
# e <base> no: lo lancia il forge, su un checkout della testa. Esce 0, 1 se ne trova, 2 se non ha guardato (1 se non riesce
# nemmeno a cominciare): a distinguerli e' la riga che stampa, ed e' quella che il workflow cerca. Ogni altro
# argomento si ignora, come prima: chi lancia questo file da un `pre-commit` suo puo' passargli dei nomi di file.
orig_base=""
case "${1:-}" in
  --original-extensions) printf 'originals: %s %s\n' "$orig_est_immagine" "$orig_est_altro"; exit 0 ;;
  --added-originals)
    orig_base="$(git rev-parse -q --verify "${2:-}^{commit}" 2>/dev/null)" && [ "$#" -eq 2 ] \
      || { echo "kit-precommit: l'uso e' '--added-originals <commit di base>', e quel commit deve esserci in questo clone" >&2; exit 2; } ;;
esac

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
if [ -n "$orig_base" ]; then
  :   # non e' un commit: un gate in corso non c'entra
elif [ ! -f "$HERE/gate-lock-precheck.sh" ]; then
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

# Un file che il repo DICHIARA cifrato, committato da un clone che non cifra, entra in chiaro
# nella storia. Misurato su git-crypt 0.7.0, con il `.gitattributes` del template e questi
# hook attivi: senza `git-crypt init` il commit esce 0, sopra stampa `OK: privacy-precheck
# (staged): clean`, e il blob in HEAD e' il testo in chiaro. Il filtro `git-crypt` lo esegue
# git al `git add` SOLO se `.git/config` lo definisce, e `.gitattributes` da solo non lo
# definisce: e' una dichiarazione, e un clone che non ha mai eseguito `git-crypt init` - lo
# stato NORMALE di un'istanza appena nata, che cifra in un secondo stadio - la legge e non fa
# niente. Nessuno dei controlli qui sopra guardava: la direzione dell'errore era quella
# cattiva, una conferma esplicita sopra un segreto in chiaro. (#570)
#
# Si misura lo STATO, non la dichiarazione, e si misura quello che il commit SCRIVE: i modi e i
# path vengono da `git diff --cached --raw -z` (un path che comincia con `:` o che contiene un
# `*` o un a capo, passato a `ls-files` come pathspec, veniva letto come magia o come glob e il
# file saltava il controllo: misurato in review), gli attributi da `git check-attr --cached`,
# cioe' dal `.gitattributes` nell'INDEX e non da quello del working tree (una modifica non
# staged al `.gitattributes` non e' nel commit, e col working tree il tree committato
# dichiarava il file e il blob era in chiaro), e il blob e' quello nell'index (`:0:<path>`,
# e `:0:` e non `:` apposta: con il solo `:` un path che comincia con una cifra e due punti,
# come `2:z.md`, viene letto come lo stadio 2 del file `z.md`, e `cat-file` fallisce; con
# `:0:` davanti si legge intero. Misurato: `::x.md` invece si legge bene anche col solo `:`). Per ogni blob regolare dichiarato `filter=git-crypt` (o `git-crypt-<chiave>`,
# la forma a chiave nominata) si pretende che i primi DIECI BYTE siano esattamente
# `\0GITCRYPT\0`, confrontati in esadecimale: togliere i NUL e confrontare il resto accettava
# `GITCRYPT` seguito da due a capo e `\0\0GITCRYPT` (misurato in review). git-crypt mette
# quell'intestazione a ogni file cifrato, anche vuoto (22 byte, misurato). Guardare
# `.git/config` direbbe se il filtro e' CONFIGURATO, non se ha girato su QUESTO blob: un blob
# messo in index senza passare dal filtro (staging prima del pattern o del filtro, un rename)
# resta in chiaro col filtro a posto, e quello stato ha un rimedio suo (`git add
# --renormalize`), diverso dagli altri due.
#
# TRE stati, con tre rimedi, e il secondo e' quello che costava di piu' sbagliare: (a) la
# chiave non c'e', col filtro o senza (`scripts/install-crypt-clean` ne configura uno dove la chiave
# manca), e in niente di cio' che questo clone conosce c'e' un file cifrato -> accendi (i due comandi del
# secondo stadio). Non e' «il repo non ha mai cifrato», che da qui non si sa: HEAD puo' essere un branch di prima
# della cifratura, e allora si guardano tutti i rami e i tag del clone, qualunque nome abbiano (#1329); ma un
# clone vecchio o di un ramo solo non li ha tutti, quindi il messaggio lo dice e da' il comando che li scarica;
# (b) chiave e filtro a posto, e blob in chiaro -> `git add --renormalize`; (c) chiave o filtro
# mancanti qui, ma la CHIAVE DI QUESTO FILTRO e' versionata (`.git-crypt/keys/<nome>/`, `default`
# per il filtro senza nome: ci sono titolari GPG) - cioe' un clone non sbloccato, o un clone
# dell'owner dopo `git-crypt lock` -> `git-crypt unlock`, e MAI `init`: `init` con lo stesso
# nome su un repo che ha gia' quella chiave ne genera un'altra, e i file cifrati con la prima
# non si aprono piu'. Misurato in review: il messaggio della prima stesura mandava a `init`
# anche li', e dopo averlo eseguito il clone del titolare falliva il pull con `smudge filter
# git-crypt failed`. Lo stesso rimedio vale se la chiave non e' versionata ma sta in questo clone,
# in un altro worktree o qui senza il filtro. E (c') la chiave non c'e' ne' e' versionata, col filtro
# o senza, ma in HEAD o in un altro ramo ci sono gia' file con l'intestazione, o un ramo non si e' potuto leggere: da qui non si sa con QUALE chiave (l'intestazione non la
# nomina, e una chiave simmetrica senza titolari GPG non lascia niente nel repo), quindi il
# messaggio porta le due uscite - `unlock` se la chiave esiste su un altro clone, `init -k
# <nome>` se e' nuova - invece di sceglierne una. Misurato in review: su un repo cifrato con la
# chiave senza nome, un dominio appena dichiarato `filter=git-crypt-ops` finiva in (c) e il
# messaggio vietava proprio l'`init -k ops` che serviva; e `init -k ops` non tocca la chiave
# senza nome, i file cifrati con quella restano leggibili.
#
# Il pattern che ha preso il file si nomina, perche' chi legge deve decidere fra le uscite e
# la decisione dipende da QUALE riga lo dichiara. `git check-attr` non lo dice: si ricostruisce
# copiando in un file di attributi temporaneo le sole righe `pattern filter=<valore>` del
# `.gitattributes` alla radice (quello nell'index), ciascuna con un attributo numerato, e
# chiedendo a git quale valore vince via `core.attributesFile`. E' lo stesso motore di
# matching che ha applicato il filtro, quindi «ultima riga che combacia» e' la stessa riga nei
# due casi. L'attributo si chiama `kit-crypt-riga` e nessuna riga dei template lo definisce;
# se un `.gitattributes` del repo lo definisse avrebbe la precedenza (i file del repo vincono
# su `core.attributesFile`) e il nome stampato sarebbe sbagliato: il rifiuto no. Si guarda
# SOLO la radice e SOLO le righe semplici: una riga in un `.gitattributes` di sottocartella,
# una macro `[attr]`, un pattern fra virgolette con `\"` dentro, dichiarano lo stesso e il
# rifiuto non dipende da questo passo, ma il messaggio allora dice che non ha ricostruito la
# riga invece di inventarne una.
#
# L'INTESTAZIONE NON BASTA dove la chiave non c'e': chi aggiunge testo in coda a un
# file cifrato la conserva, e il testo entrava in chiaro con uscita 0 (#1256, misurato). Un
# clone che non cifra non puo' produrre un blob cifrato NUOVO: puo' solo riportarne uno che la
# storia ha gia' (un merge, un cherry-pick, una rinomina, il ritorno a una versione di prima).
# Quindi li' un blob con l'intestazione passa se e' raggiungibile da un ref o dalle teste delle
# operazioni in corso, e altrimenti si rifiuta. Non si esenta il commit di merge in blocco:
# un'aggiunta in coda fatta risolvendo un conflitto passerebbe. `refs/stash` resta fuori,
# perche' `git stash` scrive commit senza passare da nessun hook. L'elenco degli oggetti si
# chiede una volta sola, e solo se un caso cosi' c'e'. La domanda e' sulla chiave e non sul filtro,
# che si configura anche dove la chiave manca (`scripts/install-crypt-clean`): li' questo controllo
# taceva (#1310). Limite: dove la chiave c'e' e `git-crypt` non e' nel PATH, il blob non si prova.
#
# QUATTRO CONTROLLI SUL NOME E SULLA CHIAVE (#1308), perche' un documento riservato salvato senza
# livello nel nome entrava in chiaro col commit a 0. `scripts/crypt-audit --index` fa le stesse
# domande a tutto l'indice, e la suite confronta le due risposte.
#   - un nome che dice un livello (`x.secret.md`, `x.confidential.csv`, `secrets.md`) o ci somiglia
#     (`x.SECRET.md`, `x.secret`, `x.secret (1).md`, `x.secret1.md`, `x-secret.md`, `secrets.yaml`, una cartella
#     `x.secret/`), in chiaro e sotto nessun pattern: rifiutato. Chi lo vuole in chiaro lo dichiara con
#     `/<path> -filter`. Non riconosce un errore di battitura, ne' la parola in un altro punto del nome
#     (`secret-contratto.pdf`, una cartella `secret/`);
#   - un file in chiaro in un'area che il repo dichiara sensibile, con l'attributo `kit-sensitive` nel
#     `.gitattributes` (`finance/** kit-sensitive`, e `finance/**/*.md -kit-sensitive` per le schede):
#     rifiutato. Le aree le dichiara il repo: senza, questo controllo non guarda niente;
#   - un nome `.secret.` sotto la chiave `confidential` (o `confidential-2`, il nome che prende dopo una
#     revoca), che si da' a piu' persone: rifiutato, anche se a metterlo li' e' la riga di una cartella. Sotto una terza chiave no: quella e' una scelta dichiarata;
#   - un blob che la chiave del suo pattern non apre, dove questo clone la chiave ce l'ha: rifiutato.
#     E' `git mv` da un livello all'altro senza ricifrare. Se la chiave c'e' lo dice il suo file e non
#     `filter.<nome>.clean`, che puo' essere configurato anche dove la chiave manca (#1310).
# Un blob vuoto non ha niente da proteggere, e uno con l'intestazione non e' in chiaro: i primi due
# non li contano. I link simbolici non entrano in questi quattro.
#
# IL LIVELLO TOLTO (#1399). `a.secret.md` rinominato `a.md` entrava in chiaro: per i controlli qui sopra e' un file
# qualunque. Si rifiuta un file in chiaro, fuori da ogni pattern, in tre casi:
#   - ha lo stesso testo di un file cifrato che la storia di questo clone conosce, con qualunque nome: la rinomina, la
#     copia, la cancellazione in un commit e l'aggiunta in quello dopo;
#   - nell'ultimo commit lo stesso path era cifrato: `git mv` senza `git add` porta il blob cifrato sotto il nome nuovo, e
#     la prima modifica lo rimetteva in chiaro;
#   - e' un file nuovo, e il suo nome e' quello di un cifrato che questo commit toglie, nella stessa cartella e senza il livello: vale
#     anche col testo cambiato, perche' chi rinomina una pagina di solito ne aggiorna la data.
# Il testo si confronta senza aprire quasi niente: un blob cifrato e' lungo 22 byte piu' del suo testo, quindi si aprono i
# soli cifrati di quella misura, e di cio' che esce si guarda l'id. Dove la misura non torna con nessuno la risposta e' un no
# anche senza chiave; dove torna e il blob non si apre (clone bloccato, chiave che manca, storia che non si legge) lo
# strumento dice NON HO GUARDATO e lascia passare, perche' da li' non si sa.
# Declassare apposta e' legittimo, e si dichiara: `/<path> kit-declassified=<id del blob>` nel `.gitattributes`. Vale per quel
# file e per quel testo, non spegne nessun altro controllo, e chi rilegge la PR la vede. Il messaggio stampa la riga pronta.
# Non si ferma un testo che `main`, il ramo remoto del proprio o l'ultimo commit hanno gia' in chiaro nei loro file.
# CONTRO CHI vale: contro la distrazione, da un clone sbloccato con gli hook attivi. NON vede un testo ricopiato e modificato
# sotto un altro nome, in un'altra cartella o in un file che c'era gia', ne' uno a cui git ha cambiato gli a capo all'ingresso (un CRLF, se il nome resta diverso).
#
# CONTRO CHI vale: presidia la CONVENZIONE DICHIARATA, cioe' i file che un pattern prende, i nomi
# che dicono un livello e le aree dichiarate sensibili. Un segreto incollato dentro un altro file
# questo controllo non lo vede, e i layer qui sotto vedono solo una chiave privata con l'intestazione e i
# termini della denylist: una password o un token passano (#1283). Non si accumula con i layer
# della privacy: e' un difetto del CLONE (o dello stato dell'index), non del contenuto del
# diff, e il suo rimedio non c'entra con dichiarazioni di tier o denylist, quindi esce con il
# proprio messaggio come fa il lock. Il prezzo, dichiarato: un leak nello stesso commit si
# vede al giro dopo. E vale sui cloni dove questi hook sono ATTIVI, e per i commit che lanciano `pre-commit`, piu'
# quello di `git rebase --continue`, che git crea senza e per cui lo lancia `hooks/prepare-commit-msg` (#1299). Non
# guardano niente, qui, `--no-verify`, `git am` e `git rebase --apply`; ne' un rebase, un cherry-pick o un revert
# senza conflitti, che riscrivono cio' che un commit ha gia', ne' un fast-forward. Per un merge senza conflitti lo lancia
# `hooks/pre-merge-commit`, salvo che porti solo cio' che `main`, o il ramo remoto del proprio, ha gia' (#580). Un clone senza
# `core.hooksPath` non esegue niente di questo file, e un `.git/info/attributes` vince sul
# `.gitattributes` senza che git abbia un modo di escluderlo: chi lo scrive cambia la risposta sul suo clone.
#
# Se una delle interrogazioni a git fallisce, o la cartella temporanea non si crea, il
# controllo NON ha guardato, e un controllo che non ha guardato rifiuta dicendolo invece di
# lasciar passare col verdetto di un commit pulito: e' la regola del segnale positivo che il
# layer 1 applica piu' sotto. Prima la pipe stava dentro un `< <(...)` e il suo codice si
# perdeva (misurato in review con un `git` che fallisce su `check-attr`: commit a 0).
#
# `--no-verify` qui NON e' un falso positivo, e il messaggio lo dice: il blob in chiaro resta
# nella storia, e la cifratura accesa dopo cifra i commit successivi, non quello.
# La riga con i due comandi dello stato (a) e' quella che un test della suite asserisce alla
# lettera: e' l'ingresso del secondo stadio, e chi lo rende una procedura guidata (#578)
# allinea QUELLA riga e il test insieme.
#
# Niente array: questi hook girano anche sulla bash 3.2 di macOS, dove `"${a[@]}"` su un
# array vuoto e' un errore sotto `set -u` (banco rifatto li': stesso esito). `od -An -tx1`
# e non `$(... | tr -d '\000')`: bash scarta i NUL avvertendo su stderr, e qui i NUL sono
# proprio cio' che si confronta. `head -c` e non `grep -q`: il codice della pipe non si
# legge (#36), si confronta la stringa catturata.
# La cartella temporanea: `mktemp` dove `TMPDIR` lo permette, altrimenti dentro `.git/`, che
# esiste e si scrive per forza (git ci sta per scrivere il commit). Il ripiego c'e' perche' il
# layer 2a piu' sotto ha un ramo suo per un `TMPDIR` che non si scrive, e questo controllo non
# deve coprirglielo rifiutando prima con un'altra diagnosi; e perche' un controllo che puo'
# girare lo stesso gira. Se non si scrive nemmeno li', non si e' guardato niente e si rifiuta.
#
# La trap toglie questa cartella e il file dei pattern del layer 2a, che e' una copia della
# denylist del clone, anche quando lo script e' interrotto mentre legge (Ctrl-C, TERM, HUP): i
# `rm` piu' sotto li raggiunge solo chi arriva in fondo. Le due variabili si svuotano PRIMA, o un
# `pat` esportato da chi committa farebbe togliere un file suo. HUP ha una riga sua, col codice
# che avrebbe comunque (129): la bash 5.2 che aspetta una pipe dentro `$(...)` lo riceve due
# volte, e la seconda la ferma prima della trap su EXIT (misurato). Durante la pulizia i tre
# segnali si ignorano, o un secondo Ctrl-C la lascerebbe a meta'. SIGKILL resta scoperto.
crypt_tmpd=""; pat=""
trap 'trap "" HUP INT TERM; [ ! -d "$crypt_tmpd" ] || rm -rf "$crypt_tmpd"; [ ! -f "$pat" ] || rm -f "$pat"' EXIT
trap 'exit 129' HUP
crypt_tmpd="$(mktemp -d "${TMPDIR:-/tmp}/kit-crypt.XXXXXX" 2>/dev/null)"
if [ -z "$crypt_tmpd" ] || [ ! -d "$crypt_tmpd" ]; then
  crypt_tmpd="$(git rev-parse --git-dir 2>/dev/null)/kit-crypt.$$"
  mkdir -p "$crypt_tmpd" 2>/dev/null || crypt_tmpd=""
fi
if [ -z "$crypt_tmpd" ] || [ ! -d "$crypt_tmpd" ]; then
  echo "!!! kit-precommit: non riesco a creare una cartella temporanea (ne' in TMPDIR ne' in .git/),"
  echo "    quindi il controllo sui file dichiarati cifrati NON sta girando. Il commit e' rifiutato"
  echo "    per questo e non per un file in chiaro: un controllo che non ha guardato non lascia"
  echo "    passare."
  exit 1
fi
crypt_non_guardato() {  # $1 = quale interrogazione a git e' fallita
  rm -rf "$crypt_tmpd"
  echo "!!! kit-precommit: '$1' e' fallito, quindi il controllo sui file dichiarati cifrati"
  echo "    NON ha guardato questo commit. Il commit e' rifiutato per questo e non per un file"
  echo "    in chiaro: un controllo che non ha guardato non lascia passare. L'errore di git e'"
  echo "    qui sopra."
  exit 1
}
git diff --cached --raw -z --diff-filter=d > "$crypt_tmpd/raw" || crypt_non_guardato "git diff --cached --raw"
# I blob regolari e, a parte, i link simbolici. Un link git non lo passa mai per un filtro (il
# suo blob e' il path di destinazione), quindi sotto un pattern cifrato il suo testo resta in
# chiaro su ogni clone, sbloccato o no: non ha nessuno dei rimedi dei file, e ha un rifiuto
# suo, piu' sotto (#1198). Un sottomodulo non e' un blob. Il record di `--raw -z` e' `:srcmode dstmode srcsha
# dstsha status\0path\0`, e con R o C porta due path: quello che il commit scrive e' il secondo.
# Anche le scritture dell'elenco si controllano: un `printf` che fallisce (disco pieno) lascia
# un elenco corto che `[ -s ]` legge come «niente da guardare» (gate).
: > "$crypt_tmpd/paths" || crypt_non_guardato "la scrittura dell'elenco dei file staged"
: > "$crypt_tmpd/links" || crypt_non_guardato "la scrittura dell'elenco dei link staged"
while IFS= read -r -d '' crypt_meta && IFS= read -r -d '' crypt_p1; do
  crypt_path="$crypt_p1"
  case "${crypt_meta##* }" in
    R*|C*) IFS= read -r -d '' crypt_p2 || break; crypt_path="$crypt_p2" ;;
  esac
  # i campi del record, per nome: il SECONDO e' il modo di destinazione, cioe' quello che
  # il commit scrive (su un file nuovo il primo e' `000000`, e non e' quello che si guarda)
  IFS=' ' read -r crypt_srcmode crypt_dstmode crypt_resto <<< "${crypt_meta#:}"
  case "$crypt_dstmode" in
    100644|100755) printf '%s\0' "$crypt_path" >> "$crypt_tmpd/paths" \
                     || crypt_non_guardato "la scrittura dell'elenco dei file staged" ;;
    120000) printf '%s\0' "$crypt_path" >> "$crypt_tmpd/links" \
              || crypt_non_guardato "la scrittura dell'elenco dei link staged" ;;
  esac
done < "$crypt_tmpd/raw"
# Gli attributi del repo, senza quelli globali e di sistema: un `-filter` nella configurazione di chi committa
# spegnerebbe il rifiuto sul suo solo clone. Le stesse opzioni di `scripts/crypt-audit`
crypt_attributi() { GIT_ATTR_NOSYSTEM=1 git -c core.attributesFile=/dev/null check-attr --cached --stdin -z "$@"; }
# I commit che questo merge unisce, uno per riga: `MERGE_HEAD` come nome sarebbe solo il primo. In un merge senza conflitti
# git scrive quel file dopo aver lanciato `hooks/pre-merge-commit`, che li passa in KIT_MERGE_HEADS (#580).
# A meta' di un rebase c'e' anche MERGE_HEAD se si rifa' un'unione (`--rebase-merges`): li' `git merge --abort` esce 0, butta
# via l'unione e lascia il rebase aperto (misurato)
crypt_in_rebase() { [ -d "$(git rev-parse --git-path rebase-merge)" ] || [ -d "$(git rev-parse --git-path rebase-apply)" ]; }
crypt_teste() {
  local f; f="$(git rev-parse --git-path MERGE_HEAD)"
  if [ -f "$f" ]; then cat "$f"; elif [ -n "${KIT_MERGE_HEADS:-}" ]; then printf '%s\n' "$KIT_MERGE_HEADS"; fi
}
# Che cosa butta l'abort di cio' che e' a meta', con le parole di `hooks/prepare-commit-msg` (#1414). Le modifiche non in staging le butta
# il solo rebase; i commit gia' fatti, anche a mano, li toglie anche un cherry-pick o un revert di piu' commit (misurato). $1 e' il rientro.
crypt_abort_butta() {
  if crypt_in_rebase; then
    echo "$1L'abort butta i conflitti gia' risolti e i commit fatti in questo rebase, tutte le modifiche non"
    echo "$1committate ai file tracciati, e i file nuovi gia' in staging: prima copia fuori dal repo cio' che ti serve."
  elif [ -n "$(crypt_teste)" ]; then
    echo "$1L'abort butta i conflitti gia' risolti, le altre modifiche in staging e i file nuovi gia' in staging:"
    echo "$1prima copia fuori dal repo cio' che ti serve."
  else
    echo "$1L'abort butta i conflitti gia' risolti e i commit gia' fatti in questa operazione, le altre"
    echo "$1modifiche in staging e i file nuovi gia' in staging: prima copia fuori dal repo cio' che ti serve."
  fi
}
# Vero se un ramo che questo merge unisce porta gia' $1 identico: il testo sta gia' nella storia. Vale per il solo merge: un
# cherry-pick, un revert, un rebase o uno squash il link lo scrivono in un commit nuovo. Il path e' letterale, o `:z.md` non
# combacerebbe con niente. (#1296)
crypt_unito() {
  local t rc
  while IFS= read -r t; do      # una riga per ramo
    [ -n "$t" ] || continue
    git --literal-pathspecs diff-index --cached --quiet "$t" -- "$1"
    rc=$?
    case "$rc" in 0) return 0 ;; 1) ;; *) crypt_non_guardato "git diff-index --cached" ;; esac
  done <<< "$(crypt_teste)"
  return 1
}
crypt_link=""          # i link simbolici che il commit scrive sotto un pattern cifrato (#1198)
crypt_link_unito=""    # quelli che ci arrivano da un ramo unito, che li ha gia' cosi': non li scrive questo commit
if [ -s "$crypt_tmpd/links" ]; then
  crypt_attributi filter < "$crypt_tmpd/links" > "$crypt_tmpd/attrs-links" \
    || crypt_non_guardato "git check-attr --cached"
  while IFS= read -r -d '' crypt_path && IFS= read -r -d '' crypt_attr && IFS= read -r -d '' crypt_val; do
    case "$crypt_val" in
      git-crypt|git-crypt-*)
        if crypt_unito "$crypt_path"; then crypt_link_unito="$crypt_link_unito
    - $crypt_path (filtro '$crypt_val')"
        else crypt_link="$crypt_link
    - $crypt_path (filtro '$crypt_val')"; fi ;;
    esac
  done < "$crypt_tmpd/attrs-links"
fi
crypt_nel_clone() {  # $1 = una chiave: vero se sta in un qualunque worktree di questo clone
  local comune d
  comune="$(git rev-parse --git-common-dir)" || return 1
  for d in "$comune" "$comune"/worktrees/*; do [ ! -f "$d/git-crypt/keys/$1" ] || return 0; done
  return 1
}
# «Cifra gia'?», chiesto a HEAD, a tutti i rami e i tag del clone e al ramo di un merge a meta', e non a un ramo per nome:
# quello principale non si chiama sempre `main`, ne' il remoto `origin`. Gira solo sulla strada del rifiuto, una volta per
# commit, e dalla rete non scarica niente: un clone parziale chiederebbe al remoto un file alla volta, dentro un commit e
# in silenzio. `crypt_monco` vale 1 se qualcosa non si e' letto.
crypt_monco=0; crypt_cercato=0; crypt_cifrato=""
crypt_elenca_rami() {  # in `crypt_tmpd/rami` HEAD, poi un ref per albero, senza lo stash e senza chi nomina un altro ref (`origin/HEAD`)
  local t sha GIT_ALLOW_PROTOCOL=none LC_ALL=C
  export GIT_ALLOW_PROTOCOL LC_ALL
  { echo HEAD && git for-each-ref --format='%(refname) %(symref)' 2> "$crypt_tmpd/errori" && crypt_teste; } \
    | awk 'NF == 1 && $1 != "refs/stash" { print $1 "^{tree} " $1 }' \
    | git cat-file --batch-check='%(objectname) %(rest)' > "$crypt_tmpd/ref" 2> "$crypt_tmpd/errori-ref" \
    || { crypt_monco=1; head -n 1 "$crypt_tmpd/errori-ref" >&2; }
  # un ref rotto (vuoto, o senza uno sha) git lo salta, lo dice in un avviso ed esce 0. Un `origin/HEAD` che non nomina niente no
  if grep -v 'dangling symref' "$crypt_tmpd/errori" >&2; then crypt_monco=1; fi
  awk '$2 != "missing" && !v[$1]++ { print $2 }' "$crypt_tmpd/ref" > "$crypt_tmpd/rami" \
    || crypt_non_guardato "la scrittura dell'elenco dei rami"
  # senza un albero qui e' giusto che siano un HEAD che non c'e' e un ref che nomina un file; un altro non si e' letto
  while read -r t sha; do
    [ "$sha" = missing ] || continue
    t="${t%???????}"      # via `^{tree}`
    [ "$t" != HEAD ] || git rev-parse -q --verify HEAD > /dev/null || continue
    [ "$(git cat-file -t "$t^{}" 2>/dev/null)" != blob ] || continue
    crypt_monco=1; echo "error: $t: il suo contenuto in questo clone non c'e'" >&2; break
  done < "$crypt_tmpd/ref"
}
# Il primo file con l'intestazione, `<ref>:<path>`, in `crypt_cifrato`. Non passa da pattern ne' attributi: «cifra gia'» e' una
# proprieta' della STORIA. Letto dall'index spariva a un commit che toglie i file cifrati, filtrato per attributi spariva a un
# commit che cambia i pattern (gate, tre giri). `git grep` da' i candidati, per la parte stampabile dell'intestazione; i dieci
# byte si verificano su ciascuno, senza tetto (un tetto diceva «mai cifrato» dopo N file in chiaro, gate).
crypt_cerca_cifrato() {
  local t sha righe visti=" " GIT_ALLOW_PROTOCOL=none LC_ALL=C
  export GIT_ALLOW_PROTOCOL LC_ALL
  crypt_cercato=1
  for righe in 1p '2,$p'; do                          # HEAD da solo: se basta, gli altri non si leggono
    sed -n "$righe" "$crypt_tmpd/rami" | tr '\n' '\000' > "$crypt_tmpd/gruppo"
    [ -s "$crypt_tmpd/gruppo" ] || continue
    # un oggetto che manca lascia l'uscita di `git grep` a 0 o 1: lo dice solo l'errore che stampa
    xargs -0 sh -c 'git -c submodule.recurse=false grep --no-color -l -z --text -F -e GITCRYPT "$@" -- .; [ $? -le 1 ]' sh \
      < "$crypt_tmpd/gruppo" > "$crypt_tmpd/altrove" 2> "$crypt_tmpd/errori" || crypt_monco=1
    if [ -s "$crypt_tmpd/errori" ]; then crypt_monco=1; head -n 3 "$crypt_tmpd/errori" >&2; fi
    # una riga per candidato, nello stesso ordine: lo stesso file su cento rami si apre una volta. Un path con un a capo qui
    # non si trova, e si apre per nome
    tr '\n\000' '\001\n' < "$crypt_tmpd/altrove" | git cat-file --batch-check='%(objectname)' > "$crypt_tmpd/altrove-sha" \
      || crypt_monco=1
    while IFS= read -r -d '' t && IFS= read -r sha <&3; do
      case "$sha" in *" missing") sha="$t" ;; esac
      case "$visti" in *" $sha "*) continue ;; esac
      visti="$visti$sha "
      case "$(git cat-file blob "$sha" 2>/dev/null | head -c 10 | od -An -tx1 | tr -d ' \n')" in
        00474954435259505400) crypt_cifrato="$t"; return 0 ;;
      esac
    done < "$crypt_tmpd/altrove" 3< "$crypt_tmpd/altrove-sha"
  done
}
crypt_viste="
"                      # le chiavi gia' cercate, una riga `<chiave> <ref>` ciascuna: cento file sotto un pattern sono una ricerca sola
crypt_ref_con_chiave() {  # $1 = una chiave: in `crypt_ref` il primo ref che la porta versionata
  # `ls-tree`, un ramo alla volta: dove una cartella manca dal clone fallisce, e `cat-file` risponde come se non ci fosse
  local t voci a_capo="
" GIT_ALLOW_PROTOCOL=none
  export GIT_ALLOW_PROTOCOL
  case "$crypt_viste" in
    *"$a_capo$1 "*) crypt_ref=${crypt_viste#*"$a_capo$1 "}; crypt_ref=${crypt_ref%%"$a_capo"*}; return 0 ;;
  esac
  crypt_ref=""
  while IFS= read -r t; do
    if ! voci="$(git ls-tree -d --name-only "$t" -- ".git-crypt/keys/$1" 2> "$crypt_tmpd/errori")"; then
      [ "$crypt_monco" = 1 ] || head -n 1 "$crypt_tmpd/errori" >&2      # il primo errore basta
      crypt_monco=1
    fi
    [ -z "$voci" ] || { crypt_ref="$t"; break; }
  done < "$crypt_tmpd/rami"
  crypt_viste="$crypt_viste$1 $crypt_ref$a_capo"
}
crypt_ref_breve() {  # il nome che si puo' dare a `git checkout`: `tags/v1`, e non `v1`, se c'e' anche un ramo `v1`
  case "$1" in
    refs/*) git -c core.warnAmbiguousRefs=true for-each-ref --format='%(refname:short)' "$1" ;;
    *) printf '%s' "$1" ;;
  esac
}
# Da un elenco di id, uno per riga, quelli dei blob con l'intestazione. Un processo solo per tutti: `resta` conta i byte, cosi'
# una riga di contenuto non si legge mai come una risposta di git
crypt_con_intestazione() {
  git cat-file --batch | LC_ALL=C tr '\000' '\001' | LC_ALL=C awk '
    resta <= 0 { if ($2 == "missing") next; id = $1; resta = $3 + 1; prima = 1; next }
    { if (prima && substr($0, 1, 10) == "\001GITCRYPT\001") print id; prima = 0; resta -= length($0) + 1 }'
}
crypt_e_cifrato() { [ -n "$(printf '%s\n' "$1" | crypt_con_intestazione)" ]; }

# GLI ORIGINALI STANNO IN UN ARCHIVIO, NON IN GIT (#1426). Una kb dichiara in `.kit-archives` dove tiene documenti, immagini,
# registrazioni ed esportazioni, una riga `archive:` per archivio; in git entra testo, e un `originals.md` che dice che cosa
# sono e dove stanno. Qui si ferma un commit che AGGIUNGE un binario. Vale dove quel file c'e' nell'indice: il kit, un sito, una cartella di strumenti e
# una kb che non l'ha ancora scritto non lo hanno, e li' questo controllo tace.
#
# Che cos'e' un binario lo decide prima l'estensione, in due elenchi chiusi: un testo per mestiere (`.md`, `.csv`, `.json`) non
# si ferma mai, nemmeno in UTF-16; un documento, un'immagine, un audio, un video, un archivio compresso o un database si ferma
# sempre, perche' un `.svg` per git e' testo e un `.pdf` puo' non avere byte nulli all'inizio. Di tutto il resto si chiede a git
# con `--numstat`, la stessa domanda da cui parte `privacy-precheck.sh`. Di un file cifrato git vede solo byte, quindi fuori dai
# due elenchi passa: e' li' che stanno le credenziali (`.p12`, `.kdbx`). `blob_kind` di quel file non serve: risponde a «come si
# legge», e una scansione o un foglio di calcolo resterebbero da fermare comunque.
#
# Passano: `.git-crypt/`; un'immagine fino a 1 MB nella cartella che `.kit-archives` dichiara con `images:`; cio' che l'ultimo
# commit o un ramo unito ha gia', anche cambiato; e un file spostato, rinominato o cifrato, cioe' accanto a uno tolto nello
# stesso commit, con gli stessi byte, o con la stessa estensione e lo stesso peso (un cifrato pesa 22 byte in piu').
# CONTRO CHI vale: contro la distrazione, sui commit che lanciano `pre-commit`. Chi scrive dal sito o senza hook lo incontra sul
# forge, dove `kit-checks.yml` lancia questo stesso pezzo sulla PR (#1433). Li' conta cio' che la PR aggiunge in tutto: un
# file che un suo commit aggiunge e un altro toglie non c'e'. E da due commit fusi in uno non si sa piu' se un file tolto e uno
# aggiunto sono lo stesso, spostato e poi cambiato: basta che l'estensione sia la stessa, e uno tolto ne fa passare uno.
# Una dichiarazione tolta insieme a un binario aggiunto vale ancora: quella dell'ultimo commit, o della base. Chi la toglie
# davvero lo fa in un commit, o in una PR, senza binari.
orig_dich=":0:.kit-archives"; orig_tolta=""
if ! git rev-parse -q --verify "$orig_dich" > /dev/null 2>&1; then orig_dich="${orig_base:-HEAD}:.kit-archives"; orig_tolta=si; fi
if git rev-parse -q --verify "$orig_dich" > /dev/null 2>&1; then
  orig_non_guardato() {   # $1 = il comando che e' fallito
    rm -rf "$crypt_tmpd"
    if [ -n "$orig_base" ]; then
      echo "!!! kit-precommit: '$1' e' fallito: i binari aggiunti NON sono stati cercati. L'errore e' qui sopra."
      exit 2
    fi
    echo "!!! kit-precommit: '$1' e' fallito, quindi il controllo sui binari aggiunti a questa kb NON ha guardato"
    echo "    questo commit. Il commit e' rifiutato per questo, e non per un file: l'errore e' qui sopra."
    exit 1
  }
  orig_valori() {   # $1 = la chiave: i valori che `.kit-archives` le da' nell'indice, uno per riga, senza quelli da compilare
    git cat-file blob "$orig_dich" | LC_ALL=C tr -d '\r' | LC_ALL=C sed "1s/^$(printf '\357\273\277')//" \
      | LC_ALL=C sed -n "s/^[[:space:]]*$1[[:space:]]*:[[:space:]]*//p" | LC_ALL=C sed -e 's/[[:space:]]*$//' -e '/^</d' -e '/^$/d'
  }
  orig_immagini="$(orig_valori images | LC_ALL=C sed -n 1p)"; orig_immagini="${orig_immagini#./}"; orig_immagini="${orig_immagini%/}"
  # un file e' aggiunto se non c'e' ne' nell'ultimo commit ne' in un ramo che questo merge unisce
  orig_rami=0; : > "$crypt_tmpd/orig-raw"
  for orig_t in "$orig_base" $([ -n "$orig_base" ] || crypt_teste); do
    git diff --cached --raw -z --no-renames --no-abbrev ${orig_t:+"$orig_t"} >> "$crypt_tmpd/orig-raw" \
      || orig_non_guardato "git diff --cached --raw"
    orig_rami=$((orig_rami + 1))
  done
  git diff --cached --numstat -z --no-renames --diff-filter=AT --no-ext-diff --no-textconv ${orig_base:+"$orig_base"} > "$crypt_tmpd/orig-num" \
    || orig_non_guardato "git diff --cached --numstat"
  # un path per riga, con un a capo scritto \001. In uscita: `<specie> <sha> <estensione> <path>`, con la specie D per un file
  # tolto, I per un'immagine, S per un'altra estensione da fermare, G per cio' che dice git
  { LC_ALL=C tr '\n\000' '\001\n' < "$crypt_tmpd/orig-num"; echo "//"; LC_ALL=C tr '\n\000' '\001\n' < "$crypt_tmpd/orig-raw"; } \
    | LC_ALL=C awk -v rami="$orig_rami" -v tes="$orig_est_testo" -v imm="$orig_est_immagine" -v alt="$orig_est_altro" '
      BEGIN {
        split(tes, a, " "); for (i in a) testo[a[i]]
        split(imm, b, " "); for (i in b) immagine[b[i]]
        split(alt, c, " "); for (i in c) altro[c[i]]
      }
      $0 == "//" && !raw { raw = 1; next }
      !raw { if (substr($0, 1, 4) == "-\t-\t") binario[substr($0, 5)]; next }
      meta == "" { meta = substr($0, 2); next }
      { split(meta, m, " "); meta = ""; p = $0
        nome = p; sub(/^.*\//, "", nome); est = ""
        if (match(nome, /[.][^.]*$/)) est = tolower(substr(nome, RSTART + 1))
        gsub(/[ \001]/, "_", est); if (est == "") est = "-"
        # una volta sola: in un merge un file tolto esce per ogni ramo che lo aveva
        if (m[5] == "D") { if (m[1] ~ /^100/ && !tolto[p]++) print "D", m[3], est, p; next }
        if (m[2] !~ /^100/ || (m[5] != "A" && m[1] ~ /^100/) || p ~ /^[.]git-crypt\// || ++visto[p] < rami || est in testo) next
        if (est in immagine) print "I", m[4], est, p
        else if (est in altro) print "S", m[4], est, p
        else if (p in binario) print "G", m[4], est, p }' > "$crypt_tmpd/orig-candidati" || orig_non_guardato "awk"
  orig_elenco=""; orig_comando=""; orig_impronta=""
  if LC_ALL=C grep -q '^[ISG]' "$crypt_tmpd/orig-candidati"; then
    # il peso, e quali sono cifrati
    LC_ALL=C cut -d ' ' -f 2 "$crypt_tmpd/orig-candidati" > "$crypt_tmpd/orig-id"
    git cat-file --batch-check='%(objectsize)' < "$crypt_tmpd/orig-id" > "$crypt_tmpd/orig-peso" \
      || orig_non_guardato "git cat-file --batch-check"
    LC_ALL=C paste -d ' ' "$crypt_tmpd/orig-peso" "$crypt_tmpd/orig-candidati" > "$crypt_tmpd/orig-pesi"
    LC_ALL=C sed -n 's/^G \([0-9a-f]*\) .*/\1/p' "$crypt_tmpd/orig-candidati" | crypt_con_intestazione > "$crypt_tmpd/orig-cifrati" \
      || orig_non_guardato "git cat-file --batch"
    KIT_IMMAGINI="$orig_immagini" LC_ALL=C awk -v forge="$orig_base" '
      BEGIN { d = ENVIRON["KIT_IMMAGINI"] }
      giro == 0 { cifrato[$1]; next }
      { p = $0; for (i = 0; i < 4; i++) sub(/^[^ ]* /, "", p) }
      giro == 1 { if ($2 == "D") { tolti[$4 " " $1]++; stessa[$4]++; chiave[$3, ++uguali[$3]] = $4 " " $1 }; next }
      $2 == "D" || ($2 == "G" && $3 in cifrato) { next }
      # un\047immagine ammessa passa da sola, e non prende il posto di una tolta
      $2 == "I" && $1 + 0 <= 1048576 && d != "" && index(p, d "/") == 1 { next }
      # prima ogni file con gli stessi byte di uno tolto, poi gli altri: uno tolto ne fa passare uno, in qualunque ordine
      giro == 2 { if (uguali[$3] > 0) { c = chiave[$3, uguali[$3]--]; tolti[c]--; sub(/ .*/, "", c); stessa[c]--; passato[p] }; next }
      p in passato { next }
      # sul forge conta la sola estensione
      forge != "" { if (stessa[$4]-- <= 0) print p; next }
      { n = split($1 " " ($1 - 22) " " ($1 + 22), q, " ")
        for (i = 1; i <= n; i++) if (tolti[$4 " " q[i]] > 0) { tolti[$4 " " q[i]]--; next }
        print p }' giro=0 "$crypt_tmpd/orig-cifrati" giro=1 "$crypt_tmpd/orig-pesi" \
      giro=2 "$crypt_tmpd/orig-pesi" giro=3 "$crypt_tmpd/orig-pesi" > "$crypt_tmpd/orig-fermati" \
      || orig_non_guardato "awk"
    while IFS= read -r orig_p; do
      orig_riga="$orig_p"; orig_p="$(printf '%s.' "$orig_p" | LC_ALL=C tr '\001' '\n')"; orig_p="${orig_p%.}"
      # un \001 che era nel nome, e non al posto di un a capo
      [ "$orig_p" = "$orig_riga" ] || git --literal-pathspecs ls-files --error-unmatch -- "$orig_p" > /dev/null 2>&1 || orig_p="$orig_riga"
      # un a capo o un altro carattere di controllo sul forge comincerebbe una riga sua, che il log puo' leggere come un comando
      orig_detto="$orig_p"
      if [ -n "$orig_base" ]; then case "$orig_p" in *[[:cntrl:]]*) orig_detto="$(printf '%q' "$orig_p")" ;; esac; fi
      orig_elenco="$orig_elenco
    - $orig_detto"
      orig_comando="$orig_comando $(printf '%q' "$orig_p")"
    done < "$crypt_tmpd/orig-fermati"
  fi
  if [ -n "$orig_elenco" ]; then
    rm -rf "$crypt_tmpd"
    orig_archivi="$(orig_valori archive | LC_ALL=C sed -e 's/[[:space:]]*|[[:space:]]*/: /' -e 's/[[:space:]]*|[[:space:]]*/. Ci va: /' -e 's/^/       - /')"
    orig_impronta=sha256sum; command -v sha256sum > /dev/null 2>&1 || orig_impronta="shasum -a 256"
    orig_cosa="questo commit"; orig_esito=" Il commit e' rifiutato per questo."; orig_passi="Dalla radice del repo:"
    orig_cred="e poi"
    [ -z "$orig_base" ] || { orig_cosa="questa modifica"; orig_esito=""; orig_passi="Che cosa fare:"
      orig_cred="e se non e' cifrata cambiala presso il servizio che l'ha data, perche' e' gia' nella storia. Poi"; }
    echo "!!! kit-precommit: $orig_cosa aggiunge a git file che questa kb tiene in un archivio.$orig_elenco"
    echo "    In git entra testo. Un documento, un'immagine, una registrazione o un'esportazione stanno in un archivio, e qui una"
    echo "    riga dice che cosa contengono e dove stanno.$orig_esito"
    echo "    Una credenziale non va in un archivio: per lei vale il solo passo 4, senza una copia da verificare, $orig_cred"
    echo "    torna qui cifrata, col livello nel nome (certificato.secret.p12). Se e' dentro un PDF, un'immagine, un archivio"
    echo "    compresso o un database, scrivi i suoi valori in un '.secret.md'. Se questo repo non cifra ancora, chiedi a chi"
    echo "    possiede la kb dove metterla."
    echo "    $orig_passi"
    if [ -n "$orig_archivi" ]; then
      echo "    1. Copia ogni file nel suo archivio:"
      printf '%s\n' "$orig_archivi"
    else
      echo "    1. '.kit-archives' non dice dov'e' l'archivio di questa kb, o non si legge: chiedilo a chi la possiede, scrivilo"
      echo "       li' in una riga 'archive:', e copiaci ogni file."
    fi
    if [ -n "$orig_base" ]; then
      echo "    2. Apri la copia scaricata da li', e controlla che abbia la stessa impronta, lo sha256, del file di partenza."
    else
      echo "    2. Apri la copia scaricata da li', e controlla che abbia la stessa impronta del file che hai qui:"
      echo "        $orig_impronta --$orig_comando"
    fi
    echo "       Un servizio puo' riscrivere un documento d'ufficio: se la copia e' giusta, nella riga va la sua impronta."
    echo "    3. Scrivi una riga per file in '_raw/originals.md': nome, che cosa contiene, quando serve aprirlo,"
    echo "       archivio, posto nell'archivio, sha256. Un'area con un '_raw/' suo ha li' i suoi elenchi."
    # detto sempre: quali lo siano non si ricava dal nome ne' dalla cartella (gate, giri 1 e 3)
    echo "       Di un file riservato la riga va invece in '_raw/originals.secret.md' o '_raw/originals.confidential.md',"
    echo "       secondo chi deve leggerla. Se la cifratura non e' accesa resta in '_raw/originals.md', e dice solo la"
    echo "       categoria, nella colonna del nome, l'archivio, a chi chiederlo, in quella del posto, e 'riservato' in quella dello sha256."
    if [ -n "$orig_base" ]; then
      echo "    4. Solo a copia verificata, togli i file con un'altra modifica: di una PR, sul suo branch e prima di unirla. Il"
      echo "       controllo riparte da solo."
    else
      echo "    4. Togli i file dal commit, e ricommitta:"
      echo "        git --literal-pathspecs rm --cached --$orig_comando"
      echo "       Restano sul tuo disco: '--cached' li toglie solo da git. Cancellali quando la copia e' verificata."
    fi
    if [ -n "$orig_immagini" ]; then
      echo "    Un logo o una foto di profilo, fino a 1 MB, puo' stare in '$orig_immagini/'."
    else
      echo "    Un logo o una foto di profilo, fino a 1 MB, puo' stare nella cartella che '.kit-archives' dichiara con 'images:'."
    fi
    if [ -n "$orig_tolta" ]; then
      echo "    '.kit-archives' qui viene tolto, e vale ancora com'era. Se questo repo non deve piu' dichiarare archivi, toglilo"
      echo "    da solo, senza aggiungere file come questi, e prima."
    fi
    exit 1
  fi
fi
if [ -n "$orig_base" ]; then
  # la riga dice al workflow che questa copia conosce l'opzione: una di prima la ignora, ed esce 0 senza aver guardato
  rm -rf "$crypt_tmpd"
  if git rev-parse -q --verify "$orig_dich" > /dev/null 2>&1; then echo "-- binari aggiunti: nessuno --"
  else echo "-- binari aggiunti: non cercati, perche' ne' la testa ne' la base dichiarano archivi in '.kit-archives' --"; fi
  exit 0
fi
# La riga del `.gitattributes` che dichiara il path $1, con l'attributo $2: fra virgolette se serve
crypt_riga() {
  local p="$1"
  case "$p" in
    *[[:space:]\"\\\[*?]*)
      p="$(printf '%s.' "$p" | LC_ALL=C sed -e 's/[\\]/&&&&/g' -e 's/"/\\"/g' -e 's/[[*?]/\\\\&/g' -e "s/$(printf '\t')/\\\\t/g" \
           | LC_ALL=C awk 'NR > 1 { printf "\\n" } { printf "%s", $0 }')"
      printf '"/%s" %s' "${p%.}" "$2" ;;
    *) printf '/%s %s' "$p" "$2" ;;
  esac
}
# «Il livello tolto» (#1399): vedi l'intestazione. Riempie `crypt_passa`, `crypt_passa_righe` e `crypt_ignoti`
crypt_livello_tolto() {
  local d="$crypt_tmpd" meta p m1 m2 s1 s2 st v1 v2 n i id nome misura k aperto chiavi parziale="" a_capo="
"
  # chi non cifra niente, e non lo faceva nell'ultimo commit, non ha niente da portare fuori
  [ -d "$(git rev-parse --git-dir)/git-crypt" ] || git grep -q --cached 'filter=git-crypt' -- ':(top,glob)**/.gitattributes' \
    || git grep -q 'filter=git-crypt' HEAD -- ':(top,glob)**/.gitattributes' 2> /dev/null || return 0
  # un clone parziale puo' non avere i file che un'unione porta fuori dal suo sparse-checkout: `--stat` li prende tutti insieme.
  # Quelli della storia no, li chiederebbe al remoto uno alla volta: da qui in poi non si scarica niente
  if [ -n "$(git config --get-regexp '^remote[.].*[.]promisor$')" ]; then
    parziale=1
    git diff --cached --stat --no-renames --no-ext-diff --no-textconv > /dev/null || crypt_non_guardato "git diff --cached --stat"
  fi
  local GIT_ALLOW_PROTOCOL=none; export GIT_ALLOW_PROTOCOL
  git diff --cached --raw -z --no-renames --no-abbrev > "$d/lt-diff" || crypt_non_guardato "git diff --cached --raw --no-renames"
  chiavi="$(git rev-parse --git-dir)/git-crypt/keys"
  : > "$d/lt-paths"; : > "$d/lt-id"; : > "$d/lt-tolti"; : > "$d/lt-tolti-id"; : > "$d/lt-colpi"; : > "$d/lt-ignoti"
  while IFS= read -r -d '' meta && IFS= read -r -d '' p; do
    IFS=' ' read -r m1 m2 s1 s2 st <<< "${meta#:}"
    case "$m1" in 100*) ;; *) s1=0 ;; esac                           # era un link o un submodule: come se non ci fosse
    case "$st $m1" in "D 100"*) printf '%s\0' "$p" >> "$d/lt-tolti"; printf '%s\n' "$s1" >> "$d/lt-tolti-id" ;; esac
    case "$m2" in 100644|100755) ;; *) continue ;; esac
    case "${p##*/}" in .gitattributes|.gitignore|.gitkeep) continue ;; esac
    printf '%s\0' "$p" >> "$d/lt-paths"; printf '%s %s\n' "$s2" "$s1" >> "$d/lt-id"
  done < "$d/lt-diff"
  [ -s "$d/lt-paths" ] || return 0
  crypt_attributi filter kit-declassified < "$d/lt-paths" > "$d/lt-attr" || crypt_non_guardato "git check-attr --cached"
  # i candidati: `<numero> <id> <id nell'ultimo commit>`. Il numero e' la posizione del path in `lt-paths`
  : > "$d/lt-cand"; n=0
  while IFS= read -r -d '' p && IFS= read -r -d '' v1 && IFS= read -r -d '' v1 \
        && IFS= read -r -d '' p && IFS= read -r -d '' v2 && IFS= read -r -d '' v2 && read -r s2 s1 <&3; do
    n=$((n + 1))
    case "$v1" in git-crypt|git-crypt-*) continue ;; esac          # sotto un pattern: lo guarda il primo controllo
    [ "$v2" != "$s2" ] || continue                                  # dichiarato, con questo testo
    case "$crypt_nomi$a_capo" in *"$a_capo    - $p$a_capo"*) continue ;; esac
    printf '%s %s %s\n' "$n" "$s2" "$s1" >> "$d/lt-cand"
  done < "$d/lt-attr" 3< "$d/lt-id"
  [ -s "$d/lt-cand" ] || return 0
  LC_ALL=C tr '\n\000' '\001\n' < "$d/lt-paths" > "$d/lt-righe" || crypt_non_guardato "tr"     # un path per riga, con un a capo scritto \001
  # lo stesso path, cifrato nell'ultimo commit
  awk 'NF == 3 { if ($3 !~ /^0*$/) print $3; next } { print }' "$d/lt-cand" "$d/lt-tolti-id" | sort -u | crypt_con_intestazione > "$d/lt-prima" \
    || crypt_non_guardato "git cat-file --batch"
  awk 'NR == FNR { c[$1]; next } $3 in c { print $1, "nell'"'"'ultimo commit questo file era cifrato" }' \
    "$d/lt-prima" "$d/lt-cand" >> "$d/lt-colpi" || crypt_non_guardato "awk"
  # il nome di un cifrato che il commit toglie, senza il livello, su un file che l'ultimo commit non ha: la scheda in chiaro
  # accanto alla parte riservata c'era gia', e aggiornarla mentre la parte se ne va non porta fuori niente. Un cifrato che
  # l'indice ha ancora, con un altro nome, non e' uscito
  if [ -s "$d/lt-tolti" ]; then
    git ls-files -s | LC_ALL=C cut -d ' ' -f 2 > "$d/lt-indice" || crypt_non_guardato "git ls-files -s"
    LC_ALL=C tr '\n\000' '\001\n' < "$d/lt-tolti" > "$d/lt-tolti-righe" || crypt_non_guardato "tr"
    LC_ALL=C awk 'FILENAME == ARGV[1] { c[$1]; next }
      FILENAME == ARGV[2] { delete c[$1]; next }
      FILENAME == ARGV[3] { if ($3 ~ /^0*$/) nuovo[$1]; next }
      FILENAME == ARGV[4] { if (FNR in nuovo) num[$0] = FNR; next }
      FILENAME == ARGV[5] { id[FNR] = $1; next }
      !(id[FNR] in c) { next }
      { n = split($0, pezzi, "/"); nome = pezzi[n]; cartella = substr($0, 1, length($0) - length(nome))
        gsub(/[.]secret[.]/, ".", nome); gsub(/[.]confidential[.]/, ".", nome); senza = cartella nome
        if (senza == $0 || !(senza in num)) next
        gsub(/[\001\002]/, " ")
        print num[senza] " il nome e'"'"' quello di " $0 ", che questo commit toglie, senza il livello" }' \
      "$d/lt-prima" "$d/lt-indice" "$d/lt-cand" "$d/lt-righe" "$d/lt-tolti-id" "$d/lt-tolti-righe" >> "$d/lt-colpi" || crypt_non_guardato "awk"
  fi
  # lo stesso testo di un cifrato della storia: prima la misura, poi la chiave
  cut -d ' ' -f 2 "$d/lt-cand" | git cat-file --batch-check='%(objectsize)' | paste -d ' ' "$d/lt-cand" - > "$d/lt-misure" \
    || crypt_non_guardato "git cat-file --batch-check"
  if [ -n "$parziale" ]; then
    echo "error: questo clone e' parziale, e la storia non ce l'ha intera" > "$d/lt-err"; false
  else git rev-list --objects --exclude=refs/stash --all $(crypt_teste) 2> "$d/lt-err" \
       | git cat-file --batch-check='%(objecttype) %(objectsize) %(objectname) %(rest)' 2>> "$d/lt-err" > "$d/lt-storia"
  fi
  if [ $? = 0 ]; then
    LC_ALL=C awk 'NR == FNR { if ($4 > 0) m[$4 + 22]; next } $1 == "blob" && $2 in m' "$d/lt-misure" "$d/lt-storia" > "$d/lt-pari" \
      || crypt_non_guardato "awk"
    cut -d ' ' -f 3 "$d/lt-pari" | crypt_con_intestazione > "$d/lt-cifrati" || crypt_non_guardato "git cat-file --batch"
    LC_ALL=C awk 'NR == FNR { c[$1]; next } $3 in c' "$d/lt-cifrati" "$d/lt-pari" > "$d/lt-da-aprire" || crypt_non_guardato "awk"
    while IFS=' ' read -r st misura id nome; do
      aperto=""
      for k in "$chiavi"/*; do
        [ -f "$k" ] && command -v git-crypt > /dev/null 2>&1 || continue
        k="${k##*/}"; [ "$k" != default ] || k=""
        if v1="$(git cat-file blob "$id" | git-crypt smudge ${k:+"--key-name=$k"} 2> /dev/null | git hash-object --stdin)"; then
          aperto=1; break
        fi
      done
      if [ -n "$aperto" ]; then
        awk -v h="$v1" '$2 == h { print $1 }' "$d/lt-cand" > "$d/lt-uguali" || crypt_non_guardato "awk"
        while read -r i; do
          printf '%s ha lo stesso testo di %s, che nella storia e'"'"' cifrato\n' "$i" "$(printf '%s' "$nome" | LC_ALL=C tr '\002' ' ')"
        done < "$d/lt-uguali" >> "$d/lt-colpi"
      else
        awk -v m="$((misura - 22))" '$4 == m { print $1 }' "$d/lt-misure" >> "$d/lt-ignoti" || crypt_non_guardato "awk"
      fi
    done < "$d/lt-da-aprire"
    # un clone con `--depth` la storia di prima non ce l'ha, e `rev-list` non lo dice
    [ "$(git rev-parse --is-shallow-repository)" != true ] || { echo "error: questo clone ha la storia tagliata" > "$d/lt-err"; false; }
  else false; fi || {
    head -n 1 "$d/lt-err" >&2
    awk '$4 > 0 { print $1 }' "$d/lt-misure" >> "$d/lt-ignoti" || crypt_non_guardato "awk"
  }
  [ -s "$d/lt-colpi" ] || [ -s "$d/lt-ignoti" ] || return 0
  # cio' che questo ramo, `main` o il ramo remoto del proprio hanno gia' in chiaro nei loro file non lo porta questo commit
  : > "$d/lt-chiari"
  for v1 in HEAD '@{upstream}' refs/remotes/origin/main refs/remotes/origin/HEAD refs/heads/main; do
    case "$v1" in @*) v1="$(git rev-parse --symbolic-full-name "$v1" 2> /dev/null)"; case "$v1" in refs/remotes/*) ;; *) continue ;; esac ;; esac
    git rev-parse -q --verify "$v1^{commit}" > /dev/null || continue
    # un clone parziale senza i tree (`--filter=tree:0`) i file di un ramo non li sa elencare: quel ramo non assolve nessuno
    git ls-tree -r "$v1" > "$d/lt-albero" 2> "$d/lt-err" || { [ -z "$parziale" ] || continue; cat "$d/lt-err" >&2; crypt_non_guardato "git ls-tree"; }
    LC_ALL=C cut -f 1 "$d/lt-albero" | cut -d ' ' -f 3 >> "$d/lt-chiari"        # se si rompe assolve meno file, non di piu'
  done
  # per ogni file preso: il suo numero, `<id>` e la ragione (l'ultima scritta: lo stesso testo vince sul nome), separati da \002.
  # Il path si riprende da `lt-paths`, dove e' intero: `lt-righe` confonde un a capo con un \001
  LC_ALL=C awk -v s="$(printf '\002')" 'FILENAME == ARGV[1] { pari[$1]; next }
    FILENAME == ARGV[2] { i = $1; sub(/^[0-9]+ /, ""); r[i] = $0; next }
    FILENAME == ARGV[3] { id[$1] = $2; next }
    (FNR in id) && ((FNR in r) || (FNR in pari)) { print FNR s id[FNR] s r[FNR] }' \
    "$d/lt-ignoti" "$d/lt-colpi" "$d/lt-cand" "$d/lt-righe" > "$d/lt-esito" || crypt_non_guardato "awk"
  n=0
  while IFS="$(printf '\002')" read -r i id v1; do
    while [ "$n" -lt "$i" ]; do IFS= read -r -d '' p <&3; n=$((n + 1)); done
    ! grep -q "^$id\$" "$d/lt-chiari" || continue
    [ "$(git cat-file -s "$id")" != 0 ] && ! crypt_e_cifrato "$id" || continue
    if [ -n "$v1" ]; then
      crypt_passa="$crypt_passa$a_capo    - $p: $v1"
      crypt_passa_righe="$crypt_passa_righe$a_capo        $(crypt_riga "$p" "kit-declassified=$id")"
    else crypt_ignoti="$crypt_ignoti$a_capo    - $p"; fi
  done < "$d/lt-esito" 3< "$d/lt-paths"
}
crypt_chiaro=""        # i file dichiarati cifrati il cui blob staged e' in chiaro, uno per riga
crypt_accendi=""       # i filtri (uno per riga, senza doppioni) dei file nello stato (a)
crypt_rinormalizza=0   # quanti nello stato (b)
crypt_restore=""       # gli stessi, come argomenti di `git restore` (#1400)
crypt_passa=""         # i file che portano in chiaro cio' che era cifrato, uno per riga (#1399)
crypt_passa_righe=""   # per ciascuno, la riga che lo dichiara
crypt_ignoti=""        # quelli di cui da qui non si sa
crypt_sblocca=0        # quanti nello stato (c)
crypt_da_ramo=0        # 1 se una di quelle chiavi e' versionata su un altro ramo, e non qui
crypt_altrove=0        # 1 se a dire che cifra gia' e' un altro ramo, con la chiave o con un file cifrato
crypt_alterati=""      # i file con l'intestazione e un contenuto nuovo, dove il filtro non c'e' (#1256)
crypt_altra=""         # i blob cifrati che la chiave del loro pattern non apre (#1308)
crypt_nomi=""          # i nomi che dicono un livello, in chiaro e sotto nessun pattern (#1308)
crypt_area=""          # i file in chiaro in un'area dichiarata sensibile (#1308)
crypt_largo=""         # i nomi `.secret.` sotto la chiave `confidential` (#1308)
crypt_in_corso=0       # 1 se c'e' un merge, cherry-pick, revert o rebase a meta'
crypt_nonso=0          # quanti nello stato (c'): cifra gia', ma con quale chiave da qui non si vede
if [ -s "$crypt_tmpd/paths" ]; then
  crypt_attributi filter < "$crypt_tmpd/paths" > "$crypt_tmpd/attrs" \
    || crypt_non_guardato "git check-attr --cached"
  while IFS= read -r -d '' crypt_path && IFS= read -r -d '' crypt_attr && IFS= read -r -d '' crypt_val; do
    case "$crypt_val" in
      git-crypt|git-crypt-*) ;;
      *) continue ;;
    esac
    # La chiave di questo pattern sta nel clone? git-crypt la cerca in `--git-dir`, che in un worktree
    # collegato non e' la cartella comune: idem qui. Il clone CIFRA se ha la chiave e il filtro: il solo
    # filtro non basta (`install-crypt-clean` ne configura uno dove la chiave manca, #1310), e la sola
    # chiave nemmeno (`git-crypt lock -a` da un altro worktree toglie il filtro a tutti). Un `process` svuotato a
    # mano non si guarda: con `required`, che git-crypt accende, li' `git add` si ferma (misurato).
    crypt_key=default; crypt_opt=""; crypt_ha=0; crypt_cifra=0
    case "$crypt_val" in git-crypt-*) crypt_key="${crypt_val#git-crypt-}"; crypt_opt="--key-name=$crypt_key" ;; esac
    [ ! -f "$(git rev-parse --git-dir)/git-crypt/keys/$crypt_key" ] || crypt_ha=1
    if [ "$crypt_ha" = 1 ] && [ -n "$(git config --get "filter.$crypt_val.clean")" ]; then crypt_cifra=1; fi
    case "$(git cat-file blob ":0:$crypt_path" 2>/dev/null | head -c 10 | od -An -tx1 | tr -d ' \n')" in
      00474954435259505400)
        # C'e'? Allora il blob deve aprirsi con lei.
        if [ "$crypt_ha" = 1 ] && command -v git-crypt >/dev/null 2>&1; then
          git cat-file blob ":0:$crypt_path" | git-crypt smudge ${crypt_opt:+"$crypt_opt"} >/dev/null 2>&1 \
            || crypt_altra="$crypt_altra
    - $crypt_path (chiave '$crypt_key')"
          continue
        fi
        [ "$crypt_cifra" = 0 ] || continue
        if [ ! -f "$crypt_tmpd/storia" ]; then
          set -- --exclude=refs/stash --all
          while IFS= read -r crypt_line; do
            [ -z "$crypt_line" ] || { set -- "$@" "$crypt_line"; crypt_in_corso=1; }
          done <<< "$(crypt_teste)"
          for crypt_t in CHERRY_PICK_HEAD REVERT_HEAD REBASE_HEAD; do
            # REBASE_HEAD resta anche dopo `git rebase --quit`: vale solo col rebase a meta'.
            if [ "$crypt_t" = REBASE_HEAD ] && [ ! -d "$(git rev-parse --git-path rebase-merge)" ] \
               && [ ! -d "$(git rev-parse --git-path rebase-apply)" ]; then continue; fi
            crypt_t="$(git rev-parse --git-path "$crypt_t")"
            [ -f "$crypt_t" ] || continue
            while IFS= read -r crypt_line; do
              [ -z "$crypt_line" ] || set -- "$@" "$crypt_line"
            done < "$crypt_t"
            crypt_in_corso=1
          done
          git rev-list --objects "$@" > "$crypt_tmpd/storia" || crypt_non_guardato "git rev-list --objects"
        fi
        crypt_sha="$(git rev-parse -q --verify ":0:$crypt_path")" && [ -n "$crypt_sha" ] \
          || crypt_non_guardato "git rev-parse del blob staged"
        grep -q "^$crypt_sha" "$crypt_tmpd/storia"
        case $? in
          0) ;;
          1) crypt_alterati="$crypt_alterati
    - $crypt_path (filtro '$crypt_val')" ;;
          *) crypt_non_guardato "la lettura degli oggetti gia' nella storia" ;;
        esac
        continue ;;
    esac
    # In chiaro. Quale riga lo dichiara, dal `.gitattributes` alla radice nell'index.
    crypt_pattern=""
    if git cat-file blob :0:.gitattributes > "$crypt_tmpd/ga" 2>/dev/null; then
      : > "$crypt_tmpd/righe"
      crypt_n=0
      while IFS= read -r crypt_line || [ -n "$crypt_line" ]; do
        crypt_line="${crypt_line%$'\r'}"                       # un file CRLF: git legge \r come spazio
        crypt_line="${crypt_line//$'\t'/ }"
        crypt_line="${crypt_line#"${crypt_line%%[! ]*}"}"   # senza gli spazi in testa
        case "$crypt_line" in ''|'#'*|'['*) continue ;; esac    # vuota, commento, macro
        case " $crypt_line " in *" filter=$crypt_val "*) ;; *) continue ;; esac
        case "$crypt_line" in
          '"'*) crypt_rest="${crypt_line#\"}"; crypt_pat="\"${crypt_rest%%\"*}\""
                case "$crypt_pat" in *'\'*) continue ;; esac ;;  # un escape dentro le virgolette: non si ricostruisce
          *)    crypt_pat="${crypt_line%% *}" ;;
        esac
        crypt_n=$((crypt_n + 1))
        printf '%s kit-crypt-riga=%s\n' "$crypt_pat" "$crypt_n" >> "$crypt_tmpd/righe"
      done < "$crypt_tmpd/ga"
      crypt_hit="$(git -c core.attributesFile="$crypt_tmpd/righe" check-attr --cached kit-crypt-riga -- "$crypt_path" 2>/dev/null | sed 's/.*: //')"
      case "$crypt_hit" in
        ''|*[!0-9]*) ;;
        *) crypt_pattern="$(sed -n "${crypt_hit}p" "$crypt_tmpd/righe" | sed 's/ kit-crypt-riga=[0-9]*$//')" ;;
      esac
    fi
    [ -n "$crypt_pattern" ] || crypt_pattern="(riga non ricostruita: non e' una riga semplice 'pattern filter=$crypt_val' del .gitattributes alla radice)"
    if [ "$crypt_cifra" = 1 ]; then
      crypt_rinormalizza=$((crypt_rinormalizza + 1))
      # un `sed` che si rompe lascerebbe ':(top,literal)' da solo, che e' tutto il repo
      crypt_hit="$(printf '%s.' "$crypt_path" | sed "s/'/'\\\\''/g")" && [ -n "${crypt_hit%.}" ] || crypt_non_guardato "sed"
      crypt_restore="$crypt_restore ':(top,literal)${crypt_hit%.}'"
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: il filtro '$crypt_val' e' configurato, ma il blob staged e' in chiaro"
      continue
    fi
    # La chiave di QUESTO filtro e' versionata? `.git-crypt/keys/<nome>/` (titolari GPG), in
    # index, in HEAD o in un altro ramo: allora (c). Altrimenti il repo ha gia' file cifrati, in HEAD o in un altro ramo?
    # allora (c'). La chiave si cerca in tutti i rami anche se HEAD ha file cifrati: possono esserlo con un'altra chiave.
    crypt_gia=""; crypt_ref=""
    crypt_t="$(GIT_ALLOW_PROTOCOL=none git ls-tree --name-only HEAD -- ".git-crypt/keys/$crypt_key" 2>/dev/null)"
    if [ -n "$crypt_t" ] || [ -n "$(git ls-files -z -- ".git-crypt/keys/$crypt_key/" | head -c 1)" ]; then
      crypt_gia="chiave"
    # Non versionata, ma in questo clone c'e': in un altro worktree, o qui senza il filtro. `init` ne creerebbe un'altra.
    elif crypt_nel_clone "$crypt_key"; then
      crypt_gia="clone"
    fi
    # Anche se sta nell'index e non in HEAD, cioe' in un merge a meta': in questo branch non c'e' ancora, e si dice dove sta.
    if [ -z "$crypt_gia" ] || { [ "$crypt_gia" = "chiave" ] && [ -z "$crypt_t" ]; }; then
      [ -f "$crypt_tmpd/rami" ] || crypt_elenca_rami
      crypt_ref_con_chiave "$crypt_key"
      if [ -n "$crypt_ref" ]; then crypt_gia="chiave"; crypt_da_ramo=1
      elif [ -z "$crypt_gia" ]; then
        [ "$crypt_cercato" = 1 ] || crypt_cerca_cifrato
        if [ -n "$crypt_cifrato" ]; then crypt_gia="blob"; crypt_ref="${crypt_cifrato%%:*}"
        elif [ "$crypt_monco" = 1 ]; then crypt_gia="monco"; fi
      fi
      case "$crypt_ref" in ''|HEAD) ;; *) crypt_altrove=1 ;; esac
      crypt_ref="$(crypt_ref_breve "$crypt_ref")"
    fi
    if [ "$crypt_gia" = "chiave" ]; then
      crypt_sblocca=$((crypt_sblocca + 1))
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: questo repo cifra gia' con la chiave '$crypt_key' (versionata${crypt_ref:+ in $crypt_ref, e non in questo branch}), e questo clone NON e' sbloccato"
    elif [ "$crypt_gia" = "clone" ]; then
      crypt_sblocca=$((crypt_sblocca + 1))
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: la chiave '$crypt_key' sta gia' in questo clone, qui senza il filtro o in un altro worktree (git worktree list): si committa dal worktree che cifra, se c'e', o da un clone nuovo sbloccato con quella chiave, come dice qui sotto"
    elif [ "$crypt_gia" = "blob" ]; then
      crypt_nonso=$((crypt_nonso + 1))
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: questo repo cifra gia' (file con l'intestazione in $crypt_ref), ma la chiave '$crypt_key' non risulta fra quelle versionate: o sta su un altro clone, o e' nuova"
    elif [ "$crypt_gia" = "monco" ]; then
      crypt_nonso=$((crypt_nonso + 1))
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: qui la chiave '$crypt_key' non c'e', e non tutti i rami di questo clone si sono potuti leggere (l'errore e' qui sopra): se questo repo cifra gia', da qui non si sa"
    else
      case "$crypt_accendi" in
        "$crypt_val"|"$crypt_val"$'\n'*|*$'\n'"$crypt_val"|*$'\n'"$crypt_val"$'\n'*) ;;
        '') crypt_accendi="$crypt_val" ;;
        *)  crypt_accendi="$crypt_accendi
$crypt_val" ;;
      esac
      crypt_chiaro="$crypt_chiaro
    - $crypt_path, preso dal pattern $crypt_pattern: questo clone non ha la chiave, o il filtro, '$crypt_val', e nessun ramo o tag che questo clone conosce ha un file cifrato"
    fi
  done < "$crypt_tmpd/attrs"
  # Le classi di caratteri scritte per esteso, e il confronto in `LC_ALL=C`: cosi' maiuscole e byte
  # fuori codifica non dipendono dal locale di chi committa.
  crypt_s='[sS][eE][cC][rR][eE][tT]'
  crypt_c='[cC][oO][nN][fF][iI][dD][eE][nN][tT][iI][aA][lL]'
  # Dopo un punto basta il livello, qualunque segno lo segua: `x.secret (1).md` e' la copia di un browser.
  # Anche una cifra attaccata: chi numera i riservati scrive `x.secret1.md`, che nessun pattern prende (#1401).
  crypt_re_nome="[.]($crypt_s[sS]?|$crypt_c)([^a-zA-Z]|\$)|(^|[ _-])($crypt_s[sS]?|$crypt_c)(-?[0-9]+)?([.]|\$)"
  crypt_re_dir="[.]($crypt_s[sS]?|$crypt_c)([^a-zA-Z/][^/]*)?/"
  crypt_dice_livello() {   # $1 = path: vero se il nome, o una sua cartella, dice un livello o ci somiglia
    local LC_ALL=C
    [[ "${1##*/}" =~ $crypt_re_nome ]] || [[ "$1" =~ $crypt_re_dir ]]
  }
  crypt_attributi filter kit-sensitive < "$crypt_tmpd/paths" > "$crypt_tmpd/attrs-nomi" \
    || crypt_non_guardato "git check-attr --cached"
  while IFS= read -r -d '' crypt_path && IFS= read -r -d '' crypt_attr && IFS= read -r -d '' crypt_val \
        && IFS= read -r -d '' crypt_path && IFS= read -r -d '' crypt_attr && IFS= read -r -d '' crypt_sens; do
    case "$crypt_val" in
      git-crypt|git-crypt-*)
        # dopo una revoca la chiave condivisa si chiama `confidential-2`, poi `-3`: e' sempre quella
        if [[ "$crypt_val" =~ ^git-crypt-confidential(-[0-9]+)?$ ]]; then
          case "${crypt_path##*/}" in
            secrets.md|*.secret.*) crypt_largo="$crypt_largo
    - $crypt_path" ;;
          esac
        fi
        continue ;;
    esac
    crypt_dove=""
    case "$crypt_sens" in unspecified|unset|false) ;; *) crypt_dove=area ;; esac
    # i file di git il livello nel nome non lo possono portare, nemmeno in una cartella che lo dice
    case "${crypt_path##*/}" in .gitattributes|.gitignore|.gitkeep) continue ;; esac
    if [ "$crypt_val" != unset ] && crypt_dice_livello "$crypt_path"; then crypt_dove=nome; fi
    [ -n "$crypt_dove" ] || continue
    crypt_n="$(git cat-file -s ":0:$crypt_path")" || crypt_non_guardato "git cat-file -s del blob staged"
    [ "$crypt_n" != 0 ] || continue
    case "$(git cat-file blob ":0:$crypt_path" 2>/dev/null | head -c 10 | od -An -tx1 | tr -d ' \n')" in
      00474954435259505400) continue ;;
    esac
    if [ "$crypt_dove" = nome ]; then crypt_nomi="$crypt_nomi
    - $crypt_path"
    else crypt_area="$crypt_area
    - $crypt_path"; fi
  done < "$crypt_tmpd/attrs-nomi"
  crypt_livello_tolto
  # col disco pieno i suoi elenchi escono corti, e un elenco corto si legge come «niente da guardare»
  printf 'x\n' 2> /dev/null > "$crypt_tmpd/lt-fine" && [ -s "$crypt_tmpd/lt-fine" ] || crypt_non_guardato "la scrittura degli elenchi di lavoro"
fi
rm -rf "$crypt_tmpd"
crypt_prima_su_main() {   # il controllo sul forge legge le regole anche dalla base: una PR non assolve il proprio file (#1313)
  echo "    Dove il repo ha i controlli del kit sul forge (.github/workflows/kit-checks.yml), la riga"
  echo "    arriva su main PRIMA del file, con una PR a parte: nella stessa, il controllo e' rosso."
}
crypt_clone_nuovo() {   # la stampa ogni ramo che manda a un altro clone (#1327)
  echo "    Un clone nuovo non ha gli hook, e senza committa qualunque cosa, anche in chiaro: prima di"
  echo "    tutto attivaceli e copiaci .local/privacy-denylist.txt. Poi sbloccalo, prima di portarci le"
  echo "    modifiche: 'git-crypt unlock' vuole l'albero pulito."
}
crypt_come_si_scrive() {
  echo "    La '/' davanti ci vuole: senza, il nome di un file della radice vale in ogni cartella, anche"
  echo "    in una cifrata. Un path con uno spazio, '[', '*', '?', '\"' o '\\' va fra virgolette, e li' gli"
  echo "    ultimi cinque si scrivono '\\\\[', '\\\\*', '\\\\?', '\\\"' e '\\\\\\\\': i primi tre, da soli, prenderebbero"
  echo "    anche altri file. Un tab o un a capo vuole le virgolette, e si scrive '\\t' o '\\n'."
}
if [ -n "$crypt_nomi" ]; then
  echo "!!! kit-precommit: il nome di questo file dice che e' riservato, o ci somiglia, ma nessun"
  echo "    pattern git-crypt del .gitattributes lo cifra: entrerebbe IN CHIARO nella storia."
  printf '%s\n' "${crypt_nomi#$'\n'}"
  echo "    Se e' riservato, il livello si scrive '.secret.' o '.confidential.', in minuscolo, nel"
  echo "    nome del file e prima dell'estensione vera ('contratto.secret.md'; un numero sta prima del"
  echo "    livello, 'contratto1.secret.md'), e il .gitattributes"
  echo "    deve avere la riga che lo cifra: quella che il template del kit porta. Rinominalo con"
  echo "    'git mv', poi 'git add --renormalize -- <file>'. Se non e' riservato, cambiagli nome, o"
  echo "    dichiaralo in chiaro con una riga '/<path> -filter' in fondo al .gitattributes della radice, nello"
  echo "    stesso commit; in un'area sensibile la riga e' '/<path> -filter -kit-sensitive'."
  crypt_prima_su_main
  crypt_come_si_scrive
fi
if [ -n "$crypt_area" ]; then
  echo "!!! kit-precommit: questo file entrerebbe IN CHIARO in un'area che il .gitattributes dichiara"
  echo "    sensibile (l'attributo 'kit-sensitive')."
  printf '%s\n' "${crypt_area#$'\n'}"
  echo "    Se e' riservato, dagli il livello nel nome, prima dell'estensione: '.secret.' o"
  echo "    '.confidential.' ('estratto-conto.confidential.md'). Se in quell'area puo' stare in"
  echo "    chiaro, dichiaralo con una riga '/<path> -kit-sensitive' dopo quella dell'area, nello"
  echo "    stesso commit."
  crypt_prima_su_main
  crypt_come_si_scrive
fi
if [ -n "$crypt_largo" ]; then
  echo "!!! kit-precommit: il nome di questo file dice '.secret.', ma il .gitattributes lo mette sotto"
  echo "    la chiave 'confidential' (o 'confidential-2' e cosi' via, dopo una revoca), che si da' a"
  echo "    piu' persone: lo aprirebbe chi non deve."
  printf '%s\n' "${crypt_largo#$'\n'}"
  echo "    Nel .gitattributes vince l'ultima riga che prende il path: la riga con"
  echo "    'filter=git-crypt-confidential', o col numero, va sopra quelle di '*.secret.*' e 'secrets.md' (e un"
  echo "    .gitattributes in una sottocartella vince su quello della radice). Spostata la riga,"
  echo "    'git add -- <il .gitattributes cambiato>' e poi 'git add --renormalize -- <file>', che lo ricifra."
  echo "    Prima, il file sul disco deve leggersi in chiaro."
fi
if [ -n "$crypt_altra" ]; then
  echo "!!! kit-precommit: questo file e' cifrato, ma la chiave che il .gitattributes gli assegna non"
  echo "    lo apre: chi ha quella chiave non lo leggerebbe."
  printf '%s\n' "${crypt_altra#$'\n'}"
  echo "    Se l'hai rinominato da un livello all'altro, il contenuto e' rimasto sotto la chiave di"
  echo "    prima: 'git add --renormalize -- <file>' lo ricifra, da un clone che le ha tutte e due."
  echo "    Prima, il file sul disco deve leggersi in chiaro."
  echo "    Se viene da un branch di prima che la chiave nascesse o cambiasse, rifai la modifica da"
  echo "    main, da un clone sbloccato con le chiavi di adesso."
  crypt_clone_nuovo
  echo "    Se la chiave e' stata ruotata e questo clone ha ancora quella di prima, il file puo' essere"
  echo "    giusto: e' il clone che deve prendere la chiave nuova, come dice chi l'ha ruotata, e fino ad"
  echo "    allora da qui non si committano file cifrati."
fi
if [ -n "$crypt_passa" ]; then
  echo "!!! kit-precommit: questo file entrerebbe IN CHIARO, e ha il testo, il posto o il nome di uno cifrato."
  printf '%s\n' "${crypt_passa#$'\n'}"
  echo "    Se e' ancora riservato, rimettigli il livello nel nome: 'git mv -- <file> <nome>.secret.<estensione>'"
  echo "    (o '.confidential.'), poi 'git add --renormalize -- <il file col nome nuovo>'. Se il file riservato"
  echo "    c'e' ancora e questo e' una copia, togli la copia: 'git restore --staged -- <file>', e cancellala dal"
  echo "    disco. Se la copia sta dentro un file che c'era gia', togli quel testo e aggiungilo di nuovo."
  echo "    Se non e' piu' riservato, lo dice chi risponde del documento, non un agente da solo: la riga qui"
  echo "    sotto va in fondo al .gitattributes della radice, com'e', e poi 'git add :/.gitattributes', nello"
  echo "    stesso commit. Vale per questo file con questo testo, e chi rilegge la PR la vede."
  printf '%s\n' "${crypt_passa_righe#$'\n'}"
  echo "    Se i testi sono uguali per caso la riga e' la stessa. Si toglie quando il file e' arrivato su main."
  if ! crypt_in_rebase && [ -n "$(crypt_teste)" ]; then
    echo "    Ma qui c'e' un merge: se il testo in chiaro sta gia' nei commit del ramo che unisci, rimettere il livello"
    # con un file anche sotto un pattern i due comandi per annullare si stampano in fondo, e l'abort da solo si ferma (#1403)
    if [ "$crypt_rinormalizza" -gt 0 ]; then
      echo "    qui non lo toglie da li'. Annulla coi due comandi in fondo a questo messaggio, e rifai il ramo senza."
    else
      echo "    qui non lo toglie da li'. Annulla con 'git merge --abort', e rifai il ramo senza."
      crypt_abort_butta "    "
    fi
  fi
fi
if [ -n "$crypt_ignoti" ]; then
  echo "avviso: kit-precommit: NON HO GUARDATO se questi file hanno lo stesso testo di un file cifrato. La"
  echo "    misura e' quella di uno che da qui non si apre, o qui la storia non c'e' tutta: puo' essere un caso."
  printf '%s\n' "${crypt_ignoti#$'\n'}"
  echo "    Se il testo viene da un file riservato entrerebbe IN CHIARO: non spingere il commit, e chiedi a chi ha la chiave."
fi
if [ -n "$crypt_nomi$crypt_area" ]; then
  echo "    Se un file qui sopra era gia' in un commit, le sue versioni di prima restano in chiaro nella"
  echo "    storia anche dopo la correzione: una credenziale che stava li' si cambia."
fi
if [ -n "$crypt_nomi$crypt_area$crypt_largo$crypt_altra$crypt_passa" ]; then
  echo "    'git commit --no-verify' non e' un'uscita: quello che entra cosi' resta nella storia."
  [ -n "$crypt_link$crypt_alterati$crypt_chiaro" ] || exit 1
fi
if [ -n "$crypt_link_unito" ]; then
  echo "avviso: kit-precommit: questo merge porta un link simbolico sotto un pattern cifrato, da un ramo"
  echo "    che l'ha gia' identico. git-crypt non cifra i link: il suo bersaglio si legge IN CHIARO nella"
  echo "    storia di quel ramo. Non l'ha messo questo commit, che per questo non viene rifiutato: lo"
  echo "    toglie, o lo dichiara non cifrato, chi mantiene il repo, su main se il link sta gia' li'."
  printf '%s\n' "${crypt_link_unito#$'\n'}"
fi
if [ -n "$crypt_link" ]; then
  echo "!!! kit-precommit: questo commit mette un link simbolico sotto un pattern cifrato."
  echo "    git-crypt non cifra i link: di un link git versiona il bersaglio, e quel testo entra"
  echo "    IN CHIARO nella storia, anche da un clone sbloccato."
  printf '%s\n' "${crypt_link#$'\n'}"
  echo "    Tieni il link fuori dai path che il pattern prende, o versiona li' il file invece del"
  echo "    link. Se il link deve stare proprio li' e il suo bersaglio non e' riservato, lo dichiara"
  echo "    chi mantiene il .gitattributes, con una riga '/<path del link> -filter -diff' sotto quella"
  echo "    del pattern, nello stesso file, e col path a partire dalla cartella di quel file: da quel"
  echo "    momento quel path non e' piu' dichiarato cifrato. Quella riga deve arrivare su main PRIMA del"
  echo "    link, con una modifica a parte: il controllo sul forge legge i pattern anche dalla base, dove"
  echo "    la riga non c'e' ancora."
  crypt_come_si_scrive
  [ -n "$crypt_alterati$crypt_chiaro" ] || exit 1
fi
if [ -n "$crypt_alterati" ]; then
  echo "!!! kit-precommit: questo commit cambia un file cifrato da un clone che non sa cifrare."
  echo "    Il file comincia come un file cifrato, ma questo contenuto non e' in nessun branch ne'"
  echo "    tag, e qui manca la chiave, o git-crypt: se hai aggiunto del testo, entrerebbe IN CHIARO."
  printf '%s\n' "${crypt_alterati#$'\n'}"
  echo "    'git commit --no-verify' non e' un'uscita: lo lascerebbe in chiaro nella storia."
  echo "    Metti da parte fuori dal repo cio' che hai aggiunto, poi:"
  if [ "$crypt_in_corso" = 1 ]; then
    echo "    - qui c'e' un merge, un cherry-pick, un revert o un rebase a meta': annullalo con"
    # con un file anche in chiaro sotto un pattern di cui qui c'e' la chiave l'abort da solo si ferma, e i due comandi stanno
    # in fondo. Si ferma anche se il file sul disco non e' quello in staging, e con git 2.43 dopo `--renormalize` (#1410, misurato)
    if crypt_in_rebase; then
      echo "      'git rebase --abort' e rifallo senza modificare quel file."
    else
      if [ "$crypt_rinormalizza" -gt 0 ]; then
        echo "      i due comandi in fondo a questo messaggio e rifallo senza modificare quel file."
      else
        echo "      'git merge --abort' (o lo stesso '--abort' dell'altro comando) e rifallo senza"
        echo "      modificare quel file."
      fi
      echo "      Se l'abort si ferma con 'not uptodate', copia fuori dal repo il file che nomina, lancia,"
      echo "      dalla radice, 'git restore --staged --worktree -- <il file che nomina>', che butta le"
      echo "      modifiche a quel file, e ripetilo."
    fi
    crypt_abort_butta "      "
    echo "      NON riportare il file a HEAD al posto dell'abort: butteresti la versione che"
    echo "      l'operazione sta portando."
  else
    echo "    - riporta il file com'era: 'git restore --staged --worktree --source=HEAD -- <file>'"
    echo "      (butta le modifiche al file);"
    echo "    - se il file non c'e' in HEAD, toglilo con 'git rm --cached -- <file>'; se l'avevi"
    echo "      rinominato, riporta anche il nome di prima col comando qui sopra."
  fi
  echo "    La modifica si rifa' da un clone sbloccato."
  crypt_clone_nuovo
  [ -n "$crypt_chiaro" ] || exit 1
fi
if [ -n "$crypt_chiaro" ]; then
  echo "!!! kit-precommit: questo commit scriverebbe IN CHIARO nella storia un file che il repo"
  echo "    dichiara cifrato. Un segreto committato cosi' resta leggibile a chiunque abbia il"
  echo "    repo, anche dopo che la cifratura viene accesa: cifra i commit dopo, non questo."
  printf '%s\n' "${crypt_chiaro#$'\n'}"
  echo "    'git commit --no-verify' non e' un'uscita: lascerebbe il blob in chiaro nella storia."
  if [ -n "$crypt_accendi" ]; then
    echo "    Da qui si vede solo cio' che questo clone ha scaricato. Se la cifratura e' gia' accesa altrove,"
    echo "    'git-crypt init' creerebbe una seconda chiave, e i file cifrati con la prima qui non si"
    echo "    aprirebbero piu'."
    crypt_remoti="$(git remote)"
    if [ -n "$crypt_remoti" ]; then
      echo "    Prima di tutto scarica i rami e i tag che mancano, poi ripeti il commit: se uno porta gia'"
      echo "    dei file cifrati, questo messaggio cambia. Il remoto di un altro repo non serve, e i suoi rami"
      echo "    farebbero dire che cifra questo."
      printf '%s\n' "$crypt_remoti" | while IFS= read -r crypt_t; do
        echo "        git fetch --tags $crypt_t '+refs/heads/*:refs/remotes/$crypt_t/*'"
      done
    else
      echo "    Questo clone non ha un remoto da cui scaricare: se ce ne sono altri, chiedi a chi li tiene."
    fi
    echo "    Per un repo che non ha ancora cifrato, due uscite:"
    echo "    - accendi la cifratura in questo repo, poi rifai lo staging del file:"
    printf '%s\n' "$crypt_accendi" | while IFS= read -r crypt_f; do
      case "$crypt_f" in
        git-crypt) echo "        git-crypt init && git-crypt add-gpg-user <fingerprint della chiave dell'owner>" ;;
        *) echo "        git-crypt init -k ${crypt_f#git-crypt-} && git-crypt add-gpg-user -k ${crypt_f#git-crypt-} <fingerprint della chiave dell'owner>" ;;
      esac
    done
    echo "        git add --renormalize -- <file>"
    echo "      (il secondo comando serve: 'git add' da solo puo' non riscrivere un blob gia' staged);"
    echo "    - oppure, se questo repo per ora NON cifra, tieni il file fuori dal repo finche' non"
    echo "      cifra. Togliergli il livello dal nome lo farebbe solo entrare in chiaro: si fa se il"
    echo "      file non e' riservato. '.secret.' e '.confidential.' nel nome, e un pattern di"
    echo "      cartella, dichiarano un file cifrato, e usarli senza cifratura promette una"
    echo "      protezione che non c'e'. Un file a nome fisso (.mcp.json) non si rinomina: non si"
    echo "      versiona finche' il repo non cifra."
  fi
  if [ "$crypt_sblocca" -gt 0 ]; then
    echo "    Per un repo che cifra gia' con quella chiave, NON eseguire 'git-crypt init' (ne' con"
    echo "    '-k' con lo stesso nome): creerebbe una seconda chiave e i file cifrati con la prima"
    echo "    non si aprirebbero piu'. Serve la chiave di questo repo: 'git-crypt unlock' se sei"
    echo "    gia' fra i titolari (o dopo 'git-crypt lock'), altrimenti chiedi a chi la detiene di"
    echo "    aggiungerti, e intanto non committare quel file."
    if [ "$crypt_da_ramo" = 1 ]; then
      echo "    Questo branch la chiave versionata non ce l'ha, e 'git-crypt unlock' senza argomenti la"
      echo "    cerca fra i file del branch aperto: nel clone nuovo si lancia dal ramo che la porta,"
      echo "    nominato qui sopra, e poi si passa a questo branch. Un codice al posto del nome e' il commit che"
      echo "    stai unendo, e si apre con 'git checkout <codice>'. Un ramo, o un commit, che sta solo in"
      echo "    questo clone, in uno nuovo c'e' dopo che l'hai spinto."
    fi
  fi
  if [ "$crypt_nonso" -gt 0 ]; then
    if [ "$crypt_monco" = 1 ]; then
      echo "    Prima di tutto rimedia all'errore qui sopra e ripeti il commit: letti tutti i rami,"
      echo "    questo messaggio puo' cambiare. Un clone parziale non ha i file degli altri rami: li' si vede"
      echo "    da un clone intero."
    fi
    echo "    Per un repo che cifra gia' con una chiave che da qui non si vede, o che da qui non si sa se"
    echo "    cifra, due casi e li distingui tu: se quella chiave esiste gia' su un altro clone, serve 'git-crypt"
    echo "    unlock' con quella chiave (chiedila a chi la detiene) e NON 'init', che ne creerebbe"
    echo "    una seconda; se invece e' una chiave NUOVA che nessuno ha mai creato (un dominio"
    echo "    appena dichiarato con filter=git-crypt-<nome>), la crei con 'git-crypt init -k <nome>'"
    echo "    ('git-crypt init' per quella senza nome), che non tocca le chiavi esistenti, poi"
    echo "    'git add --renormalize -- <file>'."
  fi
  if [ "$crypt_altrove" = 1 ]; then
    echo "    Se il ramo nominato qui sopra e' di un altro repo, preso da un secondo remoto, non dice niente"
    echo "    di questo: togli quel remoto con 'git remote remove' e ripeti il commit. Se qui torna un nome"
    echo "    preso da li', toglilo: 'git branch -d -r <nome>' per un ramo, 'git tag -d <nome>' per un tag."
  fi
  if [ $((crypt_sblocca + crypt_nonso)) -gt 0 ]; then
    echo "    Se serve 'git-crypt unlock', qui si ferma: vuole l'albero pulito, e ci sono le modifiche di"
    echo "    questo commit. Lascia questo clone com'e' e fanne uno nuovo."
    crypt_clone_nuovo
    echo "    La chiave, se sta solo qui, la esporta 'git-crypt export-key', con '-k <nome>' se ha un"
    echo "    nome, in un file fuori dal repo: si lancia dal worktree che ha la chiave. Nel clone nuovo"
    echo "    rifai le modifiche, .gitattributes compreso (senza la sua riga il file entrerebbe in chiaro)."
  fi
  if [ "$crypt_rinormalizza" -gt 0 ]; then
    echo "    Con il filtro configurato un blob in chiaro e' stato messo in index senza passare dal"
    echo "    filtro (staging fatto prima del pattern o del filtro, oppure un rename):"
    echo "    'git add --renormalize -- <file>' lo rifa' cifrato."
    # git-crypt ricifra il file sul disco, git lo vede diverso dall'indice e l'abort non parte (128, `not uptodate`), anche dopo
    # `--renormalize`. `rebase --abort` invece riscrive tutto, e non ne ha bisogno (#1400, misurato)
    crypt_gesto=""
    if crypt_in_rebase; then :
    elif [ -n "$(crypt_teste)" ]; then crypt_gesto=merge
    elif [ -f "$(git rev-parse --git-path CHERRY_PICK_HEAD)" ]; then crypt_gesto=cherry-pick
    elif [ -f "$(git rev-parse --git-path REVERT_HEAD)" ]; then crypt_gesto=revert; fi
    if [ -n "$crypt_gesto" ]; then
      [ "$crypt_gesto" != merge ] || {
        echo "    Ma qui c'e' un merge: se il testo in chiaro sta gia' nei commit del ramo che unisci, ricifrarlo qui"
        echo "    non lo toglie da li'. Annulla, e rifai il ramo senza."
      }
      echo "    Per annullare, 'git $crypt_gesto --abort' da solo si fermerebbe con 'not uptodate': prima si riportano"
      echo "    all'ultimo commit i file in chiaro qui sopra, e nessun altro. Uno che l'ultimo commit non ha si cancella,"
      echo "    come farebbe l'abort: se ci hai scritto tu, prima copialo fuori dal repo."
      crypt_abort_butta "    "
      echo "    I due comandi:"
      echo "        git restore --staged --worktree --$crypt_restore"
      echo "        git $crypt_gesto --abort"
    fi
  fi
  exit 1
fi

# LE IMPOSTAZIONI PERSONALI DI CLAUDE CODE (#929). `.claude/settings.local.json` e' di una persona, su un clone solo, e i
# `.gitignore` del kit lo ignorano. Se un commit lo mette in git, l'aggiornamento degli altri cloni lo scrive sopra il loro,
# perche' git sovrascrive un file ignorato senza dirlo, e il contenuto perso non sta in nessun commit.
# Blocca e non avvisa: la forma basta, perche' un caso in cui quel file e' contenuto di un repo
# non c'e' (cio' che vale per tutti sta in `.claude/settings.json`), e il danno, su un altro clone, non si ripara.
#
# Ferma chi lo AGGIUNGE, e spostare la cartella che lo contiene e' aggiungerlo altrove. Toglierlo passa sempre, e un repo che
# lo versiona ancora si usa come prima: l'ultimo commit ce l'ha gia'. Due casi in piu':
#   - in un'unione, un lato l'ha tolto dopo il punto in cui i due si sono staccati, e il risultato ce l'ha ancora: fermato. E'
#     il conflitto modify/delete chiuso con `git add`, e vale in tutti e due i versi;
#   - in un'unione, il ramo che entra l'ha preso da `main`, che lo versiona gia': passa. Un ramo nato prima deve potersi
#     aggiornare, e toglierlo nell'unione lo cancellerebbe a tutti al ritorno su `main`.
# CONTRO CHI vale: contro la distrazione, sui commit che lanciano `pre-commit` (sopra, per il controllo sui cifrati, c'e'
# l'elenco di quelli che non lo lanciano). Chi scrive dalla chat o senza hook lo vede «kit: controlli», su una PR o su `main`.
# Quando il file lo porta git, da un ramo, arriva tardi per chi unisce: sul disco c'e' gia' quello del ramo, e lo si dice.
pers_ha() { git rev-parse -q --verify "$1:$2" > /dev/null 2>&1; }   # chiede se c'e', senza leggerne il contenuto
pers_teste="$(crypt_teste)"
pers_main=refs/remotes/origin/main
git rev-parse -q --verify "$pers_main" > /dev/null || pers_main=refs/remotes/origin/HEAD
git rev-parse -q --verify "$pers_main" > /dev/null 2>&1 || pers_main=refs/heads/main
pers_base() {   # $1 e $2 = due rami, $3 = il path: vero se c'era dove i due si sono staccati
  local b
  for b in $(git merge-base --all "$1" "$2" 2>/dev/null); do ! pers_ha "$b" "$3" || return 0; done
  return 1
}
pers_entra() {   # $1 = un path dell'indice: vero se questo commit lo mette in git
  local t
  for t in $pers_teste; do
    if pers_ha HEAD "$1" && pers_ha "$t" "$1"; then continue; fi
    ! pers_base HEAD "$t" "$1" || return 0
  done
  ! pers_ha HEAD "$1" || return 1
  pers_ha "$pers_main" "$1" || return 0
  for t in $pers_teste; do
    if pers_ha "$t" "$1" && pers_base "$pers_main" "$t" "$1"; then return 1; fi
  done
  return 0
}
# senza la variabile: `git --literal-pathspecs commit` la passa all'hook, e il pattern non troverebbe niente senza un errore
pers_file() { env -u GIT_LITERAL_PATHSPECS git ls-files -z -- ':(top,glob)**/.claude/settings.local.json'; }
pers_elenco=""; pers_comando=""
pers_file > /dev/null || {
  echo "!!! kit-precommit: 'git ls-files' e' fallito, quindi il controllo sulle impostazioni personali di Claude Code NON ha"
  echo "    guardato questo commit, che e' rifiutato per questo. L'errore di git e' qui sopra."
  exit 1
}
while IFS= read -r -d '' pers_p; do
  pers_entra "$pers_p" || continue
  pers_elenco="$pers_elenco
    - $pers_p"
  pers_comando="$pers_comando $(printf '%q' "$pers_p")"
done < <(pers_file)
if [ -n "$pers_elenco" ]; then
  echo "!!! kit-precommit: questo commit mette in git le impostazioni personali di Claude Code.$pers_elenco"
  echo "    Sono di una persona, su un clone solo. Con quel file in git, un aggiornamento riscrive quello di chi ne ha uno"
  echo "    suo, senza un avviso e senza lasciarne una copia. Il commit e' rifiutato per questo."
  echo "    Toglilo dal commit, dalla radice del repo, e poi ricommitta:"
  echo "        git rm -f --cached --$pers_comando"
  echo "    Il file resta sul tuo disco com'e' adesso: '--cached' lo toglie solo da git."
  echo "    Ma guardalo, se l'ha portato git da un altro ramo: se prima ne avevi uno tuo, ci ha gia' scritto sopra."
  echo "    Cio' che vale per tutti sta in .claude/settings.json, che si versiona."
  exit 1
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
# Uscita 3 = il layer 1 ha rifiutato di RISPONDERE - la dichiarazione in `.kit-tier` che non
# sa risolvere, la lettura di cio' che doveva guardare, uno stadio che non e' girato - non
# trovato un leak.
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
# Il segnale si cerca A INIZIO RIGA, ed e' load-bearing: di cio' che trova il layer 1 stampa il
# NOME DEL FILE, dietro quattro spazi, quindi senza l'ancora un file il cui nome contenga il testo
# del segnale lo fabbrica: con il layer 1 troncato dopo i detector il leak esce a schermo, il
# codice e' 0, e senza ancora il commit passa - cioe' il caso peggiore che questo ramo esiste per
# chiudere, rimesso da un carattere. Una copia di prima della #1286 stampa la riga trovata,
# dietro il suo numero, e li' basta il contenuto. Misurato.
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
    echo "    rifiutato di rispondere). Non si sa quindi se sia arrivato in fondo,"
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
    # solo le righe AGGIUNTE: altrimenti rimuovere un leak fa fallire il guard.
    #
    # Che cosa si legge lo decide `privacy-precheck.sh`, che lo scrive per esteso in testa, e
    # questo layer lo CHIEDE a lui (modo `added`) invece di averne una copia: le righe che il
    # commit aggiunge, prese dal diff per posizione (#1013), e per intero i file che git
    # tratta da binari e che sono testo (#581), in tutto il repo. Negli altri binari questa
    # lista NON guarda, ed e' un limite dichiarato, non un file pulito: nei dati compressi un
    # pattern corto combacia per caso, e un commit con un'immagine verrebbe rifiutato per
    # niente.
    #
    # La risposta finisce con una riga sentinella, e qui la si pretende: un lettore che non
    # arriva in fondo non la stampa, e nemmeno una copia di quel file che il modo `added` non
    # lo conosce. In tutti e due i casi questo layer rifiuta invece di leggere un elenco
    # vuoto come «niente da guardare». La sentinella e' scritta anche qui, apposta: e' il
    # contratto fra i due file, e se cambia in uno solo lo dice il rifiuto qui sotto.
    #
    # Il `grep` gira nel locale di chi committa, che e' quello in cui la lista e' stata scritta
    # (un pattern con una lettera accentata, senza distinzione fra maiuscole e minuscole, vale
    # solo li'), e con `-a`: cio' che arriva e' testo per costruzione, e senza, su una riga con
    # un byte fuori codifica `grep` direbbe solo che un file binario combacia, invece di
    # stampare la riga.
    #
    # La sentinella si cerca e si toglie PER POSIZIONE e a byte, non con un pattern: la
    # risposta e' lunga quanto cio' che il commit aggiunge, e su una stringa di decine di
    # megabyte un pattern costa secondi dove un confronto in coda non costa niente.
    deny_end='kit-precheck-end-of-stream'
    deny_lines() {   # da `deny_out` a `deny_added`, o un fallimento se la sentinella non chiude
      local LC_ALL=C
      local n=${#deny_out} m=${#deny_end}
      deny_added=""
      [ "$deny_out" != "$deny_end" ] || return 0
      [ "$n" -gt "$m" ] || return 1
      [ "${deny_out:$((n - m - 1))}" = $'\n'"$deny_end" ] || return 1
      deny_added="${deny_out:0:$((n - m - 1))}"
    }
    deny_out="$(bash "$HERE/privacy-precheck.sh" added)"
    deny_rc=$?
    if [ "$deny_rc" -ne 0 ] || ! deny_lines; then
      rm -f "$pat"
      echo "!!! kit-precommit: reading the staged changes did not succeed, so"
      echo "    the per-clone denylist has not been applied to this commit."
      echo "    Source: $DENY_SRC"
      echo "    Layer 2a is NOT running: a layer that did not look must not let a commit"
      echo "    through. The reading is done by hooks/privacy-precheck.sh, asked from here,"
      echo "    and it exited $deny_rc without the answer this file expects. Either a question"
      echo "    to git failed, or a tool the content is piped through did not run to the end -"
      echo "    if git printed an error it is above; otherwise check that 'tr' and 'awk' run"
      echo "    here - or the two files are not from the same copy of the kit: recopy both,"
      echo "    together, from the hooks/ folder of the kit."
      exit 1
    fi
    # L'esito del `grep` si legge, non si usa da vero o falso: 1 e' «nessuna riga combacia»,
    # e da 2 in su e' un `grep` che non e' arrivato in fondo, che non deve valere «nessun
    # token». Lo stesso per un `grep` che dice di aver trovato e non stampa niente.
    deny_hits=""
    deny_grc=1
    if [ -n "$deny_added" ]; then
      deny_hits="$(printf '%s\n' "$deny_added" | grep -a -nEif "$pat")"
      deny_grc=$?
    fi
    if [ "$deny_grc" -gt 1 ] || { [ "$deny_grc" -eq 0 ] && [ -z "$deny_hits" ]; }; then
      rm -f "$pat"
      echo "!!! kit-precommit: looking for the patterns of the list in what this commit adds did"
      echo "    not succeed, so the per-clone denylist has not been applied to this commit."
      echo "    Source: $DENY_SRC"
      echo "    Layer 2a is NOT running: a layer that did not look must not let a commit"
      echo "    through. If 'grep' printed an error it is above; check that it runs here."
      exit 1
    fi
    if [ -n "$deny_hits" ]; then
      # Dove, e quale riga della lista: mai il testo trovato. Un termine di questa lista e' per
      # definizione cio' che non deve uscire da qui, e la riga che lo contiene puo' portare
      # anche altro; stampata, finisce nel terminale e nel transcript di una sessione. Per
      # correggere bastano il file e la riga, e per una voce che non ci deve piu' stare il suo
      # numero nella lista, che chi committa puo' aprire. (#1286)
      printf '%s\n' "$deny_hits" | bash "$HERE/privacy-precheck.sh" places \
        || echo "    (the places could not be listed)"
      deny_n=0; deny_which=""
      while IFS= read -r deny_line || [ -n "$deny_line" ]; do
        deny_n=$((deny_n + 1))
        # la stessa pulizia che la lista riceve qui sopra: commenti e righe vuote non sono pattern
        deny_line="${deny_line#"${deny_line%%[![:space:]]*}"}"
        deny_line="${deny_line%"${deny_line##*[![:space:]]}"}"
        case "$deny_line" in ''|'#'*) continue ;; esac
        if printf '%s\n' "$deny_hits" | sed 's/^[0-9]*://' | grep -a -Ei -e "$deny_line" >/dev/null 2>&1; then
          deny_which="$deny_which, $deny_n"
        fi
      done < "$DENY"
      [ -z "$deny_which" ] || echo "    matched by line ${deny_which#, } of the list, counting every line of it"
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
  # Il valore trovato non si stampa, quindi si dice come si vede: aprendo il file.
  #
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
  if [ $((fail_1 + fail_2a)) -ne 0 ]; then
    echo "What was found is not printed, because it may be a secret: open the file at the line above."
  fi
  if [ "$fail_1" -ne 0 ]; then
    echo "- layer 1, the committed generic detectors ('leak: <detector>' above). Which remedy"
    echo "  applies depends on WHICH detector that line names:"
    echo "  * email, ipv4 - if this repo contains that value BY DESIGN (typically its own mail"
    echo "    domain), declare it in .kit-tier, one per line and LITERAL, as it appears in the"
    echo "    file: 'allow: <value>'. That file is COMMITTED, so the declaration holds on every"
    echo "    clone instead of being redone on each one. And if this repo's content IS personal"
    echo "    data by trade, the declaration to make is 'tier: private': those two detectors"
    echo "    then leave the commit path entirely."
    echo "  * private-key - there is nothing to declare and no declaration reaches it: in the"
    echo "    clear, no private key is legitimate content of a repo. Take it out of the file, or"
    echo "    put it in a file that git-crypt encrypts, where this detector does not look."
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
}; if [ "${BASH_SOURCE[0]}" = "$0" ]; then kit_main "$@"; else ( kit_main "$@" ) || exit $?; fi
