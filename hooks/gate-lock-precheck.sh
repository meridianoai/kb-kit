#!/usr/bin/env bash
kit_main() {
# Tutto il corpo sta dentro `kit_main`, e la forma di queste tre righe e' misurata, non estetica:
#
#   - la funzione si apre SUBITO dopo lo shebang. Una definizione di funzione e' UN comando solo,
#     quindi bash la legge tutta prima di eseguire qualunque cosa, e un taglio dentro il corpo
#     diventa un errore di sintassi - il codice fuori contratto che il ricevente gia' tratta -
#     invece di un'uscita 0, che qui vuol dire «si puo' committare». I commenti stanno DENTRO per
#     la stessa ragione: ogni riga sopra la funzione e' un punto di taglio che lascia un file
#     valido che non fa niente, e i punti scoperti crescono di quanto e' lunga l'intestazione
#     lasciata sopra;
#   - la graffa di chiusura e la chiamata stanno sulla STESSA riga. Separate, un file che perde
#     l'ultima riga resta valido e non fa niente: il corpo c'e' e non lo chiama nessuno, che e'
#     il passaggio silenzioso che tutto questo lavoro toglie. Unite, quel taglio porta via anche
#     la chiusura della funzione, quindi diventa un errore di sintassi come tutti gli altri;
#   - il nome e' `kit_main` e non `main`: e' una funzione globale, e un repo che facesse `source`
#     di questo file invece di eseguirlo si vedrebbe sovrascritto il proprio `main`. Misurato.
#
# Resta scoperto un taglio solo, il file ridotto al solo shebang: e' valido, non fa niente, e non
# e' vuoto, quindi non lo prende nemmeno il `[ -s ]` del ricevente. Le cifre della passata stanno
# nel CHANGELOG e nell'ADR e non qui: il denominatore e' `wc -l` di QUESTO file, quindi scriverlo
# qui dentro lo falsifica nell'atto di scriverlo. (#277)
# Rifiuta il commit mentre un review gate tiene questo repo su HEAD staccato.
#
# Il gate lavora in place: per tutta la review il repo e' su HEAD staccato, e un commit
# fatto in quella finestra atterra su un HEAD che nessun branch seguira'. Il push del
# branch poi riesce senza portarlo, quindi il lavoro sembra salvo e non lo e'. Il gate
# recupera quei commit su un branch di rescue, ma questo li evita prima.
#
# Non blocca il gate stesso: il lock viene rilasciato prima del merge finale, che il gate fa con
# gli hook spenti. Un merge fatto a mano su HEAD staccato passa di qui, da `hooks/pre-merge-commit`.
#
# Uscita: 0 si puo' committare, 1 no.
set -uo pipefail

gd=$(git rev-parse --absolute-git-dir 2>/dev/null) || exit 0
lock="$gd/review-gate.lock"
[ -e "$lock" ] || exit 0

# formato scritto dal gate: "<pid> <host> <data ora>"
read -r pid host when < "$lock" 2>/dev/null || true
if [ -n "${when:-}" ]; then quando="dal $when"; else quando="da quando non si sa"; fi

# Il lock si dichiara abbandonato solo quando lo si puo' sapere: pid numerico, stesso
# host, processo sparito. Se manca uno dei tre non si indovina, si blocca: un lock
# scaduto per soglia mentre il gate e' ancora vivo riaprirebbe esattamente il buco che
# questo hook chiude, e proprio sulle review lunghe, cioe' i diff grossi.
#
# Le due misure restano separate perche' il blocco raccoglieva sotto lo stesso consiglio
# due stati diversi: un gate DAVVERO in corso, dove aspettare e' il rimedio giusto, e un
# lock che questo nodo non puo' attribuire a nessuno - altro host, pid illeggibile, file
# troncato - dove aspettare non conclude mai, perche' non c'e' niente che finisca. La
# decisione di non indovinare non cambia: cambia cosa il messaggio dice di fare. (#34)
attribuibile=0
abbandonato=0
if [ -n "${pid:-}" ] && [ -z "${pid//[0-9]/}" ] && [ "${host:-}" = "$(hostname)" ]; then
  attribuibile=1
  kill -0 "$pid" 2>/dev/null || abbandonato=1
fi

# Il rimedio e' un comando da incollare, e la risoluzione del path la fa git quando il
# comando gira, non questo hook quando stampa: cosi' vale da qualunque directory del repo
# e dai worktree collegati, e non porta a schermo utente e filesystem di chi committa, che
# e' la famiglia della #18. Stampato con apici singoli, cioe' letterale. (#28)
rimedio='rm "$(git rev-parse --git-path review-gate.lock)"'

if [ "$abbandonato" -eq 0 ]; then
  if [ "$attribuibile" -eq 1 ]; then
    echo "!!! commit rifiutato: un review gate risulta in corso su questo repo, $quando." >&2
    echo "    Finche' gira, il repo e' su HEAD staccato e questo commit non sarebbe" >&2
    echo "    raggiungibile da nessun branch. Aspetta che finisca e rifallo." >&2
  else
    echo "!!! commit rifiutato: c'e' un lock di review gate ($quando) che questo nodo non" >&2
    echo "    puo' attribuire a nessun processo: l'ha scritto un altro host, oppure non se" >&2
    echo "    ne legge il pid. Aspettare non serve, perche' cosi' non finira'." >&2
    echo "    Accertati che nessun gate stia girando, nemmeno dove il lock e' nato; guarda" >&2
    echo "    dove sei con  git status  e, se sei su HEAD staccato, torna sul tuo branch." >&2
    echo "    Poi rimuovilo:" >&2
    echo "      $rimedio" >&2
  fi
  exit 1
fi

# Lock abbandonato: il gate che l'aveva preso non c'e' piu' (kill -9, riavvio). Il trap
# del gate copre TERM/HUP/INT, quindi qui si e' rotto qualcosa di piu' brusco, e il
# ripristino del branch potrebbe non essere avvenuto.
#
# Un rebase stacca HEAD da se', e finendo riporta il branch da cui e' partito: li' HEAD staccato non e' il segno
# lasciato dal gate, e il rimedio «torna sul tuo branch» a meta' rebase fallisce (#1299).
if git symbolic-ref -q HEAD >/dev/null \
   || grep -q '^refs/heads/' "$(git rev-parse --git-path rebase-merge/head-name)" 2>/dev/null; then
  echo "avviso: c'e' un lock di review gate abbandonato ($quando), il processo che lo" >&2
  echo "        teneva non esiste piu'. Sei su un branch, o in un rebase partito da un branch: il commit passa." >&2
  echo "        Rimuovilo:  $rimedio" >&2
  exit 0
fi

echo "!!! commit rifiutato: un review gate e' morto su questo repo (lock $quando) e ha" >&2
echo "    lasciato il repo su HEAD staccato. Un commit qui non sarebbe raggiungibile." >&2
echo "    Guarda dove sei con  git status  e torna sul tuo branch, poi:" >&2
echo "      $rimedio" >&2
exit 1
}; kit_main "$@"
