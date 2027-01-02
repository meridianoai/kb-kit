# Aggiornare un clone che hai già — cosa fare dopo un `git pull`

`onboarding.md` è primo impianto: si esegue una volta, sul clone appena fatto. Questo file è
l'altro momento, quello che si ripete: hai già i cloni, sono passati dei giorni, e a monte
qualcosa è cambiato.

**Non ricopia `onboarding.md`.** Dove i due si sovrappongono, qui c'è la condizione e lì la
procedura: i rimandi sono per numero di passo, e quella resta la loro casa.

<!-- kit:normativo -->
**Ogni passo di questa procedura porta la propria verifica, e la verifica deve poter dire di
no.** Non è una regola di stile. «Copia l'hook» non si può controllare; «confronta i due file e
devono coincidere» sì. Un passo che dice cosa fare invece di cosa guardare lascia passare un
clone rotto senza distinguersi da uno che ha funzionato, e chi rilegge la procedura non vede la
differenza: si vede solo eseguendola.

Da cui la seconda metà, che è quella che si dimentica: **un comando che non ha guardato niente
non è un esito**. Una lista vuota, un `grep` che non trova, uno strumento che non è installato
escono tutti come «a posto». Dove un passo qui sotto può finire così, lo dice, e dice cosa
fare invece di leggerlo come un via libera.
<!-- /kit:normativo -->

**Su quali nodi si esegue: su tutti quelli su cui hai un clone**, non una volta sola. Quello
che questa procedura sistema non viaggia con il `pull`: l'attivazione degli hook e il guard su
`main` sono per clone, `git-crypt unlock` è per clone, la configurazione per-clone è
gitignored, le skill si installano per utente sul nodo, e i symlink dipendono dalla
piattaforma. Un `pull` porta il contenuto e nessuna di queste.

**Come si esegue.** Dalla cartella dell'umbrella, e **tenendo a schermo l'output del passo 4**:
i passi 6 e 10 lo rileggono, e a schermo è l'unico posto in cui sta. Il resto no: quello che i
passi 1 e 2 si passano è un file, e sta dentro la directory di git di questo clone apposta,
così un terminale chiuso non lo porta via — e finché il passo 2 non l'ha consumato, rilanciare
il passo 1 non lo sovrascrive.

**Un dettaglio dei comandi che sembra ridondante e non lo è.** I repo si enumerano chiedendoli a
`find`, non con un `for` su un glob. La forma breve — `for d in . */` — in `bash` funziona, e in
`zsh` **muore** con `no matches found: */` quando non c'è nessuna sottocartella **visibile**.

Non è un caso di laboratorio: è un umbrella appena clonato, senza ancora nessun function repo e
senza `hooks/`, cioè il clone che ha più bisogno di questa procedura. Misurato — con la forma
breve, in `zsh`, su un clone così, **muore il primo comando del passo 1** e non ne arriva a
termine nemmeno uno; con `find`, tutti. Se ti viene voglia di accorciarla, questo è il motivo per
cui è scritta così.

**L'ordine non è arbitrario**: prima si porta a casa il contenuto, poi si guarda se i controlli
che lo presidiano sono ancora quelli giusti. Invertirlo fa lavorare con hook vecchi senza
saperlo. Ma il passo 5 sta dove sta apposta: è il primo che *esegue* i controlli appena
arrivati, e va fatto prima di fidarsi di loro per il resto della giornata.

---

## 1. Registra dove sei, poi porta a casa i repo uno per uno

L'umbrella e ogni function repo sono cloni indipendenti: non sono submodule, e un `pull`
nell'umbrella non li tocca.

**Se l'owner ha annunciato la rotazione della chiave di default di un repo, o ti ha mandato il
solo secondo messaggio**, quello che porta lo sha della rotazione già su `main`, e il rientro ti
riguarda (chi lo fa lo dice il passo 7, sezione «Dopo una rotazione della chiave di default»), da
quell'annuncio, o da quel messaggio, fino alla verifica del rientro di quel clone questo passo su
quel repo si fa
**intorno** alla catena del rientro: `git-crypt lock` prima, col clone pulito, perché quando la
rotazione è arrivata il merge qui sotto su un clone sbloccato con la chiave vecchia può fermarsi a
metà (su un clone con la chiave di default già bloccata, per esempio dopo un `FERMO`
della catena, `git-crypt lock` esce 1 con `Error: this repository is already locked.`, e della chiave
di default non c'è niente da bloccare; una named key sbloccata resta sbloccata, con i suoi file in
chiaro sul disco, perché `git-crypt lock` senza `-a` non la blocca); la catena del passo 7 subito dopo, prima del passo 2, che così rilegge
anche quello che il rientro ha portato, e con lei gli altri branch locali, come dice lì. Finché la
rotazione non è su `main` la catena reinstalla la chiave vecchia, che fino a lì è quella giusta, o
si ferma prima, su un branch che porta una concessione (passo 7): il
rientro è finito solo quando lo dice la verifica del passo 7, e la verifica si fa col secondo
messaggio dell'owner, che porta lo sha di un commit di `main` che contiene la rotazione.

```sh
PRIMA="$(git rev-parse --git-dir)/clone-update-prima.txt"
if [ -f "$PRIMA" ] && [ -s "$PRIMA" ]; then
  echo "-- registro già scritto da un giro interrotto: NON lo sovrascrivo --"
  cat "$PRIMA"
else
  find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
    printf '%s\t%s\n' "$d" "$(git -C "$d" rev-parse HEAD)"; done > "$PRIMA"
fi
find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  printf '%s ' "$d"; del=
  if ! git -C "$d" fetch -q; then
    echo "pull NON fatto: il fetch non è riuscito"
  elif ! u=$(git -C "$d" rev-parse -q --verify '@{upstream}' 2>/dev/null); then
    echo "pull NON fatto: l'upstream non si risolve (un branch senza upstream, HEAD staccato, o il branch remoto non c'è più)"
  elif git -C "$d" rev-parse -q --verify HEAD >/dev/null &&
      ! del=$(git -C "$d" diff --no-renames --name-only --diff-filter=D \
      HEAD..."$u" -- .claude/settings.local.json); then
    echo "pull NON fatto: il confronto col remoto non è riuscito"
  elif [ -n "$del" ] && git -C "$d" cat-file -e HEAD:.claude/settings.local.json 2>/dev/null; then
    echo "pull NON fatto: cancellerebbe .claude/settings.local.json, che qui è versionato (passo 8 di onboarding.md)"
  else
    git -C "$d" merge --ff-only --no-overwrite-ignore "$u"
  fi
done
```

È un `git pull --ff-only` in due tempi, e c'è un controllo in mezzo. Il controllo c'è per un file
solo, il settings locale di Claude Code, e per un caso solo: un repo che lo versionava per sbaglio e
da cui qualcuno, a monte, l'ha tolto. Per git quel commit è una cancellazione, e il pull lo
toglierebbe anche dal tuo disco, se non l'avevi modificato, senza un avviso: lo direbbe solo una riga
`delete mode` nel riepilogo. Il gesto che porta a casa quel commit tenendo il file sta nel passo 8 di
`onboarding.md`, e la voce del changelog che lo annuncia la leggeresti solo al passo 9, dopo il
pull. Il resto dei repo il controllo non lo tocca. I due tempi non sono un vezzo: il commit che il
`fetch` ha portato si fissa una volta, in `u`, e il controllo e il merge guardano quello. Un `pull`
scaricherebbe di nuovo, e anche rileggere `@{upstream}` per il merge non basterebbe, perché un
`fetch` partito nel frattempo da un altro terminale o da un editor lo sposta: in tutti e due i casi
un commit arrivato dopo il controllo passerebbe senza. `--no-overwrite-ignore` ferma il merge che
scriverebbe sopra un tuo file ignorato: senza, git lo riscrive e non lo dice. E se qualcosa prima del merge non riesce, il
ciclo salta quel repo, senza aggiornarlo, e passa al successivo. Un repo clonato quando era ancora
vuoto, senza commit, il controllo non lo guarda: lì non c'è nessun file da perdere, e il merge lo
aggiorna.

Il file sta dentro la directory di git di questo clone, non in `.local/` e non in `/tmp`, e
sono due scelte con un motivo ciascuna: il passo 2 lo rilegge, quindi deve sopravvivere a un
terminale chiuso; e il passo 8 elenca ciò che vive in `.local/` per capire cosa è rimasto
indietro, quindi uno scratch messo lì si presenterebbe a quel passo come configurazione da
smaltire.

**E per lo stesso motivo il registro non si riscrive se c'è già.** Rilanciare il primo comando
è la prima cosa che fa chi si è distratto a metà, o chi riapre il terminale e non ricorda a che
punto era: a quel punto il pull è già passato, quindi riscrivere il registro ci metterebbe gli
sha di **adesso** e il passo 2 finirebbe per confrontare `HEAD` con sé stesso. Uscirebbe come
«non c'è niente da rileggere», che è la conclusione opposta a quella vera e non si distingue in
nessun modo da un giro riuscito. Se il registro c'è, quello che contiene è esattamente ciò che
al passo 2 serve: il comando lo dice e lo stampa invece di toccarlo. A rimuoverlo è il passo 2,
quando l'ha consumato.

La guardia è `[ -f ] && [ -s ]` e non `[ -e ]`: un registro **vuoto** lo lascia scrivere. È il
residuo di un passo 1 lanciato dalla cartella sbagliata — il `find` non ha trovato nessun
`.git`, il file è nato vuoto — e conservarlo rimetterebbe in piedi lo stesso identico difetto
da un altro stato. `[ -s ]` da solo non basta, perché è vero anche su una directory.

**Verifica**, e ha la stessa forma dell'azione apposta, così non va ricostruita a mano:

```sh
find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  printf '%s ' "$d"; git -C "$d" status -sb | head -1; done
```

Ogni riga deve avere questa forma, **senza** la parola `behind`:

```
. ## main...origin/main
./admin ## main...origin/main
```

Un `ahead` è il tuo lavoro e non è un problema. Un `behind` dice che quel repo non è stato
aggiornato, ma non perché: la causa la dice la riga che il primo blocco ha stampato accanto a quel
repo, e le più comuni sono queste. **Le righe `pull NON fatto` che non nominano il settings
locale** vanno lette anche senza `behind`. Con `il fetch non è riuscito` la verifica confronta con
quello che il remoto diceva all'ultimo `fetch` riuscito, quindi non può dire che il repo è indietro:
la causa la dice la riga di `git` che la precede, e tolta quella si rilancia il primo blocco. Con
`l'upstream non si risolve`, se la riga della verifica finisce con `[gone]` il branch remoto che quel
branch seguiva è stato cancellato, e il branch va riagganciato a un altro o lasciato (lo si vede
solo con `fetch.prune` acceso: senza, il ref del branch cancellato resta, e il repo risulta a posto
su quello); se non nomina
`origin`, vale il paragrafo in fondo a questo passo. Con `il confronto col remoto non è riuscito` la
causa la dice la riga di `git` che la precede.

- **`fatal: Not possible to fast-forward, aborting.`**, e la verifica dice `ahead` insieme a
  `behind`: hai commit locali che divergono, e quel repo va sistemato prima di proseguire.
- **`error: Your local changes to the following files would be overwritten by merge:`**, coi file
  sotto, e la verifica dice `behind` da solo: non sono commit, è un file che hai modificato e che
  un commit in arrivo cambia o cancella. La modifica si mette da parte con
  `git -C <repo> stash`, poi il primo blocco rilanciato aggiorna il repo, e
  `git -C <repo> stash pop` la riprende. Se il commit in arrivo ha cambiato le stesse righe, o ha
  cancellato il file, `stash pop` si ferma su un conflitto in quel file, che si risolve come quello
  di un merge, e la modifica resta anche nello stash (`The stash entry is kept`) finché non la togli
  con `git -C <repo> stash drop`.
- **`error: The following untracked working tree files would be overwritten by merge:`**, e la
  verifica dice `behind` da solo: un file che non hai mai versionato ha il nome di uno in arrivo, e
  `stash` non lo vede (`No local changes to save`). Lo sposti fuori dal repo, e il primo blocco
  rilanciato aggiorna. Se è `.claude/settings.local.json`, qualcuno l'ha messo in git per sbaglio:
  rimetti il tuo al suo posto, e lo togli dall'indice come dice il passo 8 di `onboarding.md`, «Se il
  file è già versionato».
- **`pull NON fatto: cancellerebbe .claude/settings.local.json`**: è il controllo qui sopra, e il
  pull non è partito. Su quel repo si esegue il gesto per gli altri cloni del passo 8 di
  `onboarding.md`, nel paragrafo «Se il file è già versionato», con la sua verifica e con quello che
  dice per una copia che c'è già in `.local/`, e poi si torna nella cartella dell'umbrella e si
  rilancia il primo blocco di questo passo, che da lì non riscrive il registro. Il gesto prende
  `main` dal remoto: se la riga della verifica di quel repo segue un altro branch, per esempio
  `## u/<nome>...origin/u/<nome>`, la cancellazione arriva da lì, di solito da un tuo commit fatto
  su un altro nodo, e nel gesto il pull si scrive con quel branch al posto di `main`,
  `git pull --no-rebase --ff --no-edit origin u/<nome>`.

- **`git-crypt: error: encrypted file has been tampered with!`** su un clone sbloccato: un file
  che il pull porta non si decifra con la chiave di questo clone, e lo nomina la riga `fatal:
  <file>: smudge filter git-crypt failed`, o `smudge filter git-crypt-<nome> failed` se è un file
  della named key `<nome>`. Di solito l'owner ha ruotato la chiave di default, e il pull si è
  fermato a metà, con file cambiati e cancellati che non hai toccato: l'uscita è nel passo 7, «Se il
  pull si è già fermato a metà». Due casi in cui la causa è un'altra sono questi. Se la riga nomina una
  named key, la rotazione della chiave di default non c'entra, perché le named key non le tocca:
  quel file è danneggiato, o cifrato con un'altra chiave, una dello stesso nome o anche quella di
  default. Se quel clone ha già
  fatto il rientro dopo l'ultima rotazione, e la sua verifica era riuscita, di solito quel file è
  stato cifrato con la chiave vecchia dopo la rotazione, da chi la ha ancora, ed è arrivato su
  `main` e da lì nel commit che il pull porta; lo stesso errore lo dà un file danneggiato. In tutti
  e due i casi l'uscita la fai lo stesso: se trova la traccia del pull scarta le modifiche non
  committate e lascia il clone bloccato e al suo upstream, con tutte le chiavi bloccate, anche quelle
  delle named key; se si ferma con un `FERMO` non ha toccato il clone. La catena no, e nemmeno un `git-crypt unlock` che sblocchi la chiave del file che la riga
  `fatal:` nomina, perché possono fermarsi con l'albero a metà; con GPG `git-crypt unlock` sblocca
  tutte le chiavi che hai, quindi anche quella. Per questi casi questa procedura non ha un rimedio
  misurato: lo dici all'owner nominando il file, e la catena la rifai quando l'owner ti dice di
  rifarla.

Una riga diversa da queste è un'altra causa, e la dice lei: quel repo va sistemato prima di
proseguire.

**Se non stampa nessuna riga** non vuol dire «niente da aggiornare»: vuol dire che nessuna
cartella qui dentro contiene un `.git`, cioè che non sei nella cartella dell'umbrella.

**Se una riga della verifica non nomina `origin` affatto**, quel clone non ha un upstream configurato: il
primo blocco non ha aggiornato niente e il confronto non è stato fatto.

## 2. Rileggi ciò che il pull ha cambiato nell'handbook

Le regole con cui lavori stanno in file che il pull può aver riscritto. Chi prosegue con una
sessione aperta prima del pull continua con quelle di ieri, e nessuno glielo dice.

```sh
PRIMA="$(git rev-parse --git-dir)/clone-update-prima.txt"
if [ -f "$PRIMA" ] && [ -s "$PRIMA" ]; then
  ok=1
  while IFS="$(printf '\t')" read -r d sha; do
    printf '== %s (da %s)\n' "$d" "$sha"
    git -C "$d" diff --stat "$sha"..HEAD -- CLAUDE.md README.md onboarding.md clone-update.md \
      .claude/settings.json .claude/hooks .claude/rules || ok=0
  done < "$PRIMA"
  if [ "$ok" = 1 ]; then rm -f "$PRIMA"
  else echo "-- registro NON rimosso: un repo che elenca non ha risposto --"; fi
else
  echo "-- nessun registro in $PRIMA --"
fi
```

**Verifica**, e sono quattro esiti:

- **righe di diffstat sotto una o più intestazioni `==`**: quei file sono cambiati e vanno
  **riletti prima di proseguire** — questo compreso;
- **le intestazioni `==` senza niente sotto**: nessuno di quei file è cambiato **da quando il
  passo 1 ha scritto il registro**, e questo sì che è un esito, perché il registro è stato
  scritto **prima** del pull. La precisazione non è pedanteria: se hai già portato a termine un
  giro e lo stai rifacendo, quello che il giro prima ti aveva mostrato non ricompare, ed è
  giusto così — ma è quella la ragione dell'elenco vuoto, non «a monte non è mai cambiato
  niente». **Se questo file è arrivato con il `pull` che hai appena fatto, l'handbook sarà
  fra questi**: per leggerlo hai dovuto pullarlo, e quel `pull` è proprio quello che il passo 2
  ti avrebbe raccontato. Su un clone che il runbook ce l'aveva già, e dal giro dopo, non
  succede;
- **`-- registro NON rimosso: ... --`**: il confronto è incompleto e **non** va letto. Sopra c'è
  un `fatal:` che dice su quale repo: o quel clone non c'è più, oppure non sei nella radice
  dell'umbrella, che è dove i path del registro sono relativi. Il registro resta dov'è apposta,
  così rilanciare da lì lo trova ancora. Se quel repo invece non tornerà, il registro va tolto a
  mano (`rm "$PRIMA"`), altrimenti il passo 1 continuerà a dire che c'è un giro interrotto;
- **`-- nessun registro in ... --`**: il passo non ha guardato niente, e non va letto come
  «niente da rileggere». Il path che stampa dice **dove** ha cercato, ed è la prima cosa da
  guardare, perché le cause sono tre e chiedono cose diverse: il passo 1 non è girato; oppure
  questo passo è già girato e la risposta è quella che ti ha dato allora; oppure sei dentro un
  altro repo, e il registro dell'umbrella sta nella directory di git dell'umbrella, non in
  quella del repo in cui sei.

Si usa lo sha registrato al passo 1 e non `ORIG_HEAD`, che non dice da dove il passo 1 è partito.
Un merge che non porta niente lo riscrive uguale a `HEAD`, quindi un passo 1 rilanciato lo azzera e
il confronto esce vuoto; e su un repo che il passo 1 ha saltato resta quello di un'operazione
precedente, e il confronto esce contro un punto qualunque del passato.

**Il registro viene rimosso qui**, e non è pulizia: esiste solo nella finestra fra il passo 1 e
questo. Lasciarlo lì farebbe ripartire il giro successivo da un punto di settimane fa e farebbe
dire al passo 1, ogni volta, che c'è un giro interrotto che non c'è. Gli sha compaiono
nell'intestazione per la stessa ragione: dopo la rimozione sono l'unica traccia del punto da
cui il confronto è partito, e bastano a rifarne uno a mano.

## 3. È nato un function repo che non hai?

La repo map nel `README.md` dell'umbrella è la lista buona. **I path che porta descrivono il
layout di un nodo e non sono il termine di paragone**: quello che si confronta è l'ultimo
segmento, cioè il nome della cartella.

**Quale riga sia l'umbrella lo dice la tabella, non il tuo nodo**: è la riga il cui path è la
**radice** di tutti gli altri, perché i function repo stanno una cartella sotto. È una
proprietà del confronto fra le righe, e non cambia da nodo a nodo. Il criterio comodo —
«l'umbrella è la cartella in cui sei» — non regge: la tua cartella può chiamarsi diversamente
dall'ultimo segmento che la repo map le dà, e allora le righe senza cartella sono **due** e
indistinguibili, quella dell'umbrella e il repo che manca davvero.

```sh
QUI=$(git remote get-url origin 2>/dev/null || true)
while [ "${QUI%/}" != "$QUI" ]; do QUI=${QUI%/}; done
QUI=${QUI%.git}; QUI=${QUI##*/}; QUI=${QUI##*:}
echo "-- repo map: che repo, in che cartella --"
sed -n 's/^|[[:space:]]*`\([^`]*\)`[[:space:]]*|[[:space:]]*`\([^`]*\)`.*/\1 \2/p' README.md \
  | awk -v qui="$QUI" '{ nome[NR]=$1; $1=""; sub(/^ /, ""); sub(/\/+$/, ""); path[NR]=$0 }
    END {
      if (NR == 0) exit
      for (i = 1; i <= NR; i++) {
        radice = 1
        for (j = 1; j <= NR; j++)
          if (j != i && substr(path[j], 1, length(path[i]) + 1) != path[i] "/") radice = 0
        if (radice) { quante++; qual = i }
      }
      if (quante != 1)      print "NON CONCLUDE: nessuna riga fa da radice a tutte le altre"
      else if (qui == "")   print "NON CONCLUDE: non ho letto il nome di questo clone"
      else if (nome[qual] != qui)
        print "NON CONCLUDE: radice della mappa " nome[qual] ", questo clone si chiama " qui
      else conferma = qual
      for (i = 1; i <= NR; i++) {
        cartella = path[i]; sub(/.*\//, "", cartella)
        if (i == conferma) printf "%-22s UMBRELLA (il repo in cui sei)\n", nome[i]
        else               printf "%-22s %s\n", nome[i], cartella
      }
    }'
echo "-- cloni presenti qui dentro --"
find . -mindepth 2 -maxdepth 2 -name .git | sed 's|^\./||; s|/\.git$||' | sort
```

**Perché il `sed` pretende i backtick in tutte e due le colonne**, invece di prendere la
seconda e basta: il `README.md` ha più di una tabella, e le altre hanno anch'esse token fra
backtick nella seconda colonna — nomi di file, non di repo. Con la forma larga la prima lista
esce con dentro roba come `index.md`, e la verifica qui sotto manda a **clonare repo che non
esistono**, senza distinguersi da un passo riuscito. Le due colonne fra backtick sono la forma
della repo map e di nessun'altra tabella di quel file.

E il delimitatore di quel `sed` **non è** `|`, che nel markdown è il separatore di colonna:
usarlo come delimitatore fa uscire `unknown option to 's'` invece di una lista.

**La prima colonna si stampa, e non è decorazione**: è il **nome del repo**, che non è il nome
della cartella e non si deduce da quello. Serve a due cose, e la prima è confermare il
marcatore.

**Il nome di questo clone si chiede all'`origin`, non alla cartella.** La cartella è
esattamente ciò che questo passo ha smesso di usare come criterio, e l'`origin` è l'unico
posto sul nodo dove il nome del repo sta scritto. Senza quel confronto il marcatore direbbe
soltanto «questa riga è la radice **di quello che sono riuscito a leggere**», che su una mappa
letta a metà è una frase vera e inutile.

**Verifica**: la riga marcata `UMBRELLA` è il repo in cui sei — confrontato, non dedotto —
quindi nella seconda lista non comparirà ed è normale. Ogni **altra** riga deve avere la sua
cartella nella seconda lista.

**Se esce una riga `NON CONCLUDE`, il passo non ha concluso niente** e il confronto non vale.
Sono tre, e non dicono la stessa cosa:

- **`nessuna riga fa da radice a tutte le altre`**: un repo della mappa sta fuori
  dall'umbrella, oppure due righe portano lo stesso path, oppure — ed è il caso che si vede
  meno — la riga dell'umbrella non è stata estratta e quelle che restano sono sorelle;
- **`radice della mappa <X>, questo clone si chiama <Y>`**: la riga che risulta radice non è
  questo repo, e quasi sempre vuol dire che **una riga non è stata estratta** — una delle due
  prime colonne non è tutta fra backtick — quindi la radice di ciò che resta è un'altra. È il
  ramo che conta di più: senza, il repo che manca verrebbe marcato `UMBRELLA` e dichiarato
  normale, che è il guasto di partenza in un'altra forma;
- **`non ho letto il nome di questo clone`**: `origin` non ha risposto. O non sei nella
  cartella dell'umbrella, o questo clone non ha un remote.

In tutti e tre leggi la tabella a occhio e dillo a chi mantiene il `README.md`.

**Se la prima lista esce vuota, il passo non è stato eseguito**: la repo map non ha entrambe le
prime due colonne fra backtick, cioè l'estrazione non ha combaciato con niente. Leggila a occhio
e dillo a chi mantiene il `README.md`. Una lista vuota qui non è «non è nato niente».

**La riga senza cartella** è un repo da clonare **dentro** l'umbrella, ed è un clone nuovo a
tutti gli effetti. **Il suo URL non sta scritto in nessuno dei due documenti, e non serve che
ci stia**: ha la stessa forma di quello di questo clone, che è l'unico posto sul nodo dove
forge, protocollo e org sono già scritti giusti. Quello che cambia è l'ultimo segmento, cioè il
nome del repo. Vale finché l'`origin` di questo clone punta al repo dell'org: se punta a un tuo
fork o a un mirror, la forma è quella del fork e l'URL composto è sbagliato.

```sh
MANCA='<nome-del-repo>'   # la prima colonna della riga senza cartella, es. kb-infra
DOVE='<cartella>'         # quella che il comando qui sopra le ha messo accanto, es. infra
ORIGIN=$(git remote get-url origin 2>/dev/null || true)
while [ "${ORIGIN%/}" != "$ORIGIN" ]; do ORIGIN=${ORIGIN%/}; done
FINE=''; case "$ORIGIN" in *.git) FINE='.git' ;; esac
case "$MANCA$DOVE" in
  *'<'*) echo "segnaposto non sostituiti: non ho composto nessun URL" ;;
  *) case "$ORIGIN" in
       '')  echo "nessun origin: o non sei nell'umbrella, o questo clone non ha un remote" ;;
       */*) printf "git clone '%s' './%s'\n" "${ORIGIN%/*}/$MANCA$FINE" "$DOVE" ;;
       *)   printf 'origin senza «/» (%s): non ho composto nessun URL\n' "$ORIGIN" ;;
     esac ;;
esac
```

**Stampa il comando invece di eseguirlo**, perché l'URL lo guardi prima di creare un clone, e
quello che esce si esegue com'è: per questo i due operandi escono **fra apici**, che è ciò che
rende incollabile anche una cartella con uno spazio dentro — senza, quella riga darebbe tre
operandi e un `Too many arguments`.

**E i due segnaposto stanno fra apici** per un'altra ragione: `<` e `>` sono operatori di
redirezione, in `bash` come in `zsh`, e senza apici il blocco non si parsa affatto, quindi non
parte nemmeno il ramo che sta lì per accorgersene.

**I due rami dell'`origin` che non compongono niente dicono cose diverse**, e la differenza è
quella fra un clone e la cartella sbagliata: `nessun origin` vuol dire che non c'è niente da cui
copiare la forma — o non sei nell'umbrella, o quel clone non ha un remote; `origin senza «/»`
vuol dire che il remote c'è ma non ha la forma da cui si ricava un vicino, e allora l'URL va
chiesto a chi mantiene la repo map.

**Il `.git` finale si tiene se c'è**, così l'URL composto ha la stessa forma di quello che
questo clone usa già ed è confrontabile a occhio. Non serve a farlo esistere: su un path locale
`git` risolve da sé `<nome>` in `<nome>.git`.

**Poi su quel clone servono i passi 7, 8 e 9 di `onboarding.md`** — `git-crypt unlock` se tiene
materiale cifrato (7), l'attivazione degli hook su quel clone (8) e il guard su `main` (9).
Nessuno dei tre si propaga da un altro repo. **Non «la fase 2 per intero»**: quella arriva fino
al 12, e gli ultimi tre non riguardano il clone appena fatto — il 10 è la convenzione dei
branch, l'11 l'installazione per-utente delle skill, che è la stessa cosa che dice il passo 11
di questo documento, e il 12 la porta d'ingresso del materiale, che vive nella root
dell'umbrella e non in un function repo.

**E sul clone appena fatto vanno guardate quattro cose che nessun errore ti dirà.** Della fase 1
di `onboarding.md` serve anche il passo **2**, e la fase 2 non lo contiene:
l'identità git di questi repo è agganciata a un **path**, con un `includeIf` su una cartella. Un
clone finito fuori da quella cartella non riceve quella configurazione, e non succede niente di
visibile: committi nei repo dell'org con l'identità del tuo `--global`, e te ne accorgi da una PR.
Il termine di paragone è l'umbrella, che quella configurazione ce l'ha per definizione.

```sh
NUOVO='./<cartella-appena-clonata>'
if [ ! -e "$NUOVO/.git" ]; then
  echo "-- $NUOVO non e' un clone: niente qui sotto ha misurato niente --"
else
  for r in . "$NUOVO"; do
    printf -- '-- %s --\n' "$r"
    for k in user.email commit.gpgsign; do
      printf '  %-16s %s\n' "$k" \
        "$(git -C "$r" config --show-origin "$k" || echo '(NON impostata)')"
    done
  done
  git -C "$NUOVO" check-attr text eol -- README.md
  git -C "$NUOVO" ls-files -s | awk -F'\t' '$1 ~ /^120000 /{print $2}' | while IFS= read -r f; do
    printf 'symlink versionato: %-24s %s\n' "$f" \
      "$([ -L "$NUOVO/$f" ] && echo ok || echo 'ARRIVATO COME FILE DI TESTO')"
  done
fi
```

**Il segnaposto va fra apici, e non è pignoleria**: `<` e `>` sono operatori di redirezione, in
`bash` come in `zsh`. Senza apici il blocco **non si parsa affatto** — `syntax error`, e in uno
script non parte nemmeno la guardia che sta sulla riga dopo. Con gli apici la riga regge, e se
scordi di sostituirla la guardia scatta e ti stampa il segnaposto.

Il ramo in testa esiste perché non sostituire quel valore **non** dà un errore solo. Misurato,
senza quel ramo: `user.email` risponde `NON impostata`, cioè dice una cosa falsa; `check-attr`
muore con un `fatal:`; e la sonda sui symlink stampa il `fatal:` di `git` ma **esce 0 senza
nessuna riga**, che è la stessa risposta di un repo che symlink non ne versiona. Tre esiti
diversi, e nessuno dei tre si presenta come «non ho misurato».

**Si chiede `--show-origin` e non il solo valore**, ed è la differenza fra misurare e sembrare di
farlo: due valori **uguali** non dicono che l'`includeIf` copre il clone nuovo, dicono solo che
rispondono uguale — e rispondono uguale anche su un nodo dove quella regola non esiste e a
parlare è il tuo `--global`. È il caso della porta accanto, non uno di laboratorio. Il file da
cui la risposta arriva lo distingue; il valore no.

**E si cicla sulle due chiavi una per una, invece di chiederle insieme** con
`--show-origin --get-regexp`: quella forma stampa una riga per ogni chiave **impostata** e tace
su quelle che non lo sono, quindi una chiave assente sparisce dall'output invece di dirlo. Il
ciclo costa due righe e risponde `(NON impostata)`, che è un esito.

**Verifica**, e i due blocchi si leggono uno contro l'altro, guardando **il file** prima del
valore:

- **identità**: `user.email` deve arrivare, nei due blocchi, **dallo stesso file**, e quel file
  dev'essere quello che l'`includeIf` include — non il tuo `~/.gitconfig`. Se il clone nuovo
  risponde dal tuo globale mentre l'umbrella risponde dal file dell'org, quel clone è **fuori**
  dalla cartella coperta: o lo sposti dentro, o adatti il passo 2 di `onboarding.md`, e fino ad
  allora non committarci. Se rispondono tutti e due **dal tuo globale**, l'`includeIf` su questo
  nodo non c'è affatto — il passo 2 non è mai stato fatto — e i due valori uguali non sono un via
  libera: è la forma che questo passo esiste per non far leggere come tale. `NON impostata` da
  tutte e due le parti è la stessa cosa, vista da un nodo che non ha nessuna identità git;
- **firma**: vale solo se l'org la richiede, e a dirlo è il blocco `## Conventions` del
  `CLAUDE.md` dell'umbrella — dove, se c'è ancora il segnaposto del template al posto della
  risposta, non è «non la richiede»: è che nessuno l'ha dichiarato, e vale il ramo del passo 10.
  Se la richiede, `commit.gpgsign` dev'essere `true` da tutte e due le parti, e la configurazione
  è il passo **3** di `onboarding.md`, che sta in fase 1 accanto al passo 2; se non la richiede,
  `(NON impostata)` da tutte e due è la risposta giusta e non un difetto. Sta accanto all'identità
  perché sta nello **stesso file** incluso per path: le due si perdono insieme, ed è ciò che
  rende una cartella sbagliata cara più di quanto sembri;
- **fine riga**: `check-attr` deve rispondere `text: auto` **e** `eol: lf`. Un `unspecified` su
  `eol` vuol dire che quel repo non normalizza ancora: segnalalo, e finché non è sistemato
  committaci con `core.autocrlf=false`. È l'unica delle quattro che parla del repo e non del tuo
  nodo, e infatti è la stessa domanda per chiunque lo cloni;
- **symlink versionati**: `ARRIVATO COME FILE DI TESTO` vuol dire che su questo nodo
  `core.symlinks` non è attivo (`onboarding.md`, prerequisiti di piattaforma): il file esiste,
  contiene un path, e quello che doveva trovare non lo trova nessuno. **Se non stampa nessuna
  riga** quel repo non versiona symlink, ed è un esito legittimo — non una conferma.

Il perimetro finisce qui, e non è per fretta: questo passo verifica lo stato che **questa
procedura ha appena creato**, non tutto ciò che l'onboarding ha impostato una volta sul nodo.
Riverificare tutto a ogni giro, su tutti i cloni, vorrebbe dire ricopiare `onboarding.md`, che è
il vincolo che questo documento si dà in apertura.

## 4. Guarda **come** sono attivi gli hook, perché decide cosa il pull ha aggiornato

```sh
find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  printf '%s hooksPath=%s\n' "$d" "$(git -C "$d" config --get core.hooksPath || echo '(nessuno)')"
  ls -1 "$d/.git/hooks/" 2>/dev/null | grep -v '\.sample$' | sed "s|^|  $d/.git/hooks/|"
done
```

Tieni a schermo questo output: serve anche ai passi 6 e 10.

- **`hooksPath` risponde qualcosa**: il passo 1 ha aggiornato anche gli hook, perché sono file
  tracciati della cartella che git guarda. **Ma non è finita**, e sono le due cose dei passi 5 e
  6: lo slot `.git/hooks/` resta popolato e **accecato** (git guarda una directory sola), e il
  guard su `main` non è tracciato, quindi nessun pull lo aggiorna mai.
- **`hooksPath` non risponde niente**: sei sulla strada della copia in `.git/hooks/`, e la copia
  **non** si aggiorna da sola.

  **Verifica** in quel caso: `diff .git/hooks/pre-commit hooks/pre-commit`, e lo stesso con
  `prepare-commit-msg` e con `pre-merge-commit` al posto di `pre-commit`, **eseguiti dentro
  quel repo**, perché i due path sono relativi alla sua radice. Lanciato dalla cartella
  dell'umbrella confronta gli hook dell'umbrella, che è un altro repo e spesso è sull'altra
  strada: risponde `No such file or directory` e non ha misurato niente. Se i due file
  differiscono, il file committato è nuovo e quello che gira è vecchio — e nessuno strumento lo
  dice, perché quelli che confrontano la tua copia col template guardano il primo. Ricopia se lo
  slot è del kit, oppure riallinea a mano le righe se lo slot è tuo: la procedura è il passo 8 di
  `onboarding.md`, che resta la sua casa.

  Se `diff` non stampa niente ed esce 0, i due coincidono. Se dice che uno dei due non esiste,
  **non è «il ramo non si applica»**, e i due versi vogliono cose opposte. Manca
  `.git/hooks/pre-commit`: con `hooksPath` vuoto quel repo al commit non esegue niente, ed è il
  passo 8 di `onboarding.md` da fare lì. Manca `hooks/pre-commit`: quel repo non porta gli hook
  del kit, il confronto non si può fare, e quello che c'è nello slot **gira lo stesso** — è roba
  tua o di un altro strumento, e non c'è niente da riallineare a un template. Manca solo
  `.git/hooks/prepare-commit-msg`: i controlli girano a ogni `git commit`, e non quando un `git rebase
  --continue` crea un commit; si copia lì `hooks/prepare-commit-msg` del repo. Manca solo
  `.git/hooks/pre-merge-commit`: i controlli non girano quando un `git merge` senza conflitti crea il
  commit; si copia lì `hooks/pre-merge-commit` del repo.

## 5. Lancia la catena una volta e **leggi l'exit code**

È il passo che trova subito un hook arrivato col pull e che su questo nodo non gira. Un guard
che non parte non si distingue da uno che ha guardato e non ha trovato niente, se non
guardandone l'uscita. Il modo `tree` è di sola lettura e non tocca niente:

```sh
find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  out=$( cd "$d" && bash hooks/privacy-precheck.sh tree 2>&1 ); rc=$?
  printf '%s exit=%s\n' "$d" "$rc"
  printf '%s\n' "$out" | grep -e '^OK: ' -e '^!!! ' -e '^report: ' -e 'not blocked, because' \
    -e 'versioned file(s)' -e 'hooks/privacy-precheck\.sh: '
done
```

**Verifica**, e i codici vogliono dire cose diverse:

- **0**: la passata è andata. Le righe sotto dicono **cosa** ha risposto: se dicono che non c'era
  niente da scansionare, quello 0 non ha guardato niente e non è un verde; se dicono
  `versioned file(s) are not on disk here and were not read`, quei file mancano da questo clone e
  non li ha letti: `git status` li elenca, salvo quelli esclusi da una sparse checkout;
- **1**: un detector ha parlato. Non è un guasto del clone: è materiale da sistemare, e le
  righe `!!! leak:` dicono quale; dove sta lo dice lo stesso comando lanciato in quel repo;
- **3**: **il guard ha rifiutato la propria esecuzione**, e il rifiuto non parla di un leak.
  Rilancia quel solo comando, `bash hooks/privacy-precheck.sh tree`, dentro quel repo per leggere la
  diagnosi per intero. Se dice `versioned file(s) on disk cannot be opened`, è di questo clone: un
  file che nomina non si legge, si correggono i permessi e si rilancia. Altrimenti è il caso che
  questo passo esiste per trovare: un'utility di sistema che si comporta diversamente su questo
  nodo, oppure una dichiarazione del repo che non torna, e allora di solito su quel repo non passa
  nemmeno un commit. Segnala la diagnosi a chi ti ha onboardato: è materia di chi mantiene gli hook, non
  di questo clone;
- **127 o «file non trovato»**: quel repo non ha `hooks/`, cioè non ha mai eseguito il passo 8 di
  `onboarding.md`. Non è un guasto arrivato col pull, ma nemmeno un via libera.

Se vuoi sapere se un **commit** passerebbe, e non solo se l'audit dell'albero gira, la catena si
esercita da un indice usa e getta. Vale un repo alla volta: eseguilo **dentro il repo in cui stai
per committare**, non dalla root per tutti.

```sh
IDX=$(mktemp -u); GIT_INDEX_FILE=$IDX git read-tree HEAD
GIT_INDEX_FILE=$IDX git add -A .
GIT_INDEX_FILE=$IDX bash hooks/kit-precommit.sh; echo "exit=$?"
rm -f "$IDX"
```

`0` passerebbe, `1` verrebbe rifiutato. L'indice sta **fuori** dal repo apposta, e `git status
-s` deve rispondere identico prima e dopo: se non lo fa, quel comando ha toccato il tuo indice
vero e va capito perché prima di andare avanti.

**E la stessa insidia della prima parte vale anche qui, in una forma che si vede meno.** L'indice
usa e getta parte da `HEAD`, quindi su un working tree pulito non c'è nessuna differenza da dare
in pasto alla catena: la risposta è `nothing to scan`, exit 0, e **non ha misurato niente**. Ha
senso solo dove hai davvero delle modifiche da committare, ed è lì che va rilanciato. Su un
albero pulito quello 0 dice «non c'era niente da guardare», non «passerebbe».

## 6. Il guard su `main`: la sonda dice che c'è, non che è aggiornato

**Il guard è generato sul clone e non è tracciato**, quindi nessun pull lo aggiorna, su nessuna
delle due strade del passo 4. È l'unico file di quella cartella con questa proprietà, ed è
proprio quello che il ramo «`hooksPath` è impostato» fa credere già aggiornato.

**Verifica, prima parte**: la sonda del passo 9 di `onboarding.md`. Non si ricopia qui, e va
eseguita in ogni repo: deve stampare **per intero** la frase discriminante ed uscire 1. Un
`No such file or directory` sul path che git guarda davvero vuol dire che su quel repo il guard
non c'è affatto, ed è il passo 9 di `onboarding.md` che va rifatto lì.

**Verifica, seconda parte, ed è quella che manca a chi si ferma alla sonda**: rilancia
l'installer del passo 9 di `onboarding.md`, quello che ti ha dato chi ti ha onboardato o quello
del clone del kit che il plugin di Claude Code tiene sul disco, dopo aver aggiornato il plugin
con `claude plugin update kb@kb-kit`: un installer indietro riscrive il guard con uno più vecchio,
e risponde `aggiornato:` lo stesso.
Rilanciarlo su un clone già protetto è innocuo e risponde `invariato:` se il guard è aggiornato,
`aggiornato:` se la tua copia era indietro. È così che si sa non solo *se* c'è, ma se è la
versione giusta.

**Vuole il path del repo come argomento**, anche dentro il repo, e senza path **non fa niente**:

```sh
INSTALLER=~/percorso/dell/installer   # lo stesso del passo 9 di `onboarding.md`

find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  out=$(bash "$INSTALLER" "$d" 2>&1 || true)
  printf '%s\n' "$out" | grep -E '^(installed|invariato|aggiornato|sovrascritto|rifiutato|skip)' \
    || printf 'NESSUN ESITO: %s\n' "$d"
done
```

**Deve uscire una riga per ogni repo**, e i repo sono l'umbrella **più** ogni function repo:
il `find` è quello del passo 1, che include la cartella in cui sei. Su un nodo con tre function
repo sono quattro righe, non tre. Il guard su `main` serve anche all'umbrella.

Le quattro parti che sembrano ornamentali non lo sono. Il `grep` serve perché l'installer stampa
anche il proprio blocco di verifica, una volta per repo: senza, gli esiti annegano. Il `2>&1`
perché `rifiutato:` e `skip` escono su **stderr**, quindi fuori dal filtro finirebbero a schermo
ma non nel conto, e mancherebbero proprio le righe che dicono che qualcosa non è andato. Il
`|| true` perché l'installer esce diverso da zero **quando rifiuta**, e sotto `set -euo pipefail`
il ciclo si fermerebbe lì: i repo dopo sparirebbero dall'elenco senza che niente lo dica. Il ramo
`NESSUN ESITO` perché un repo che non produce nessuna riga di esito è il caso che il conto da
solo non distingue da un repo assente.

**Il `grep` qui è in pipeline e nella sonda del passo 9 di `onboarding.md` no, ed è voluto.** Là
davanti al `grep` ci sarebbe il guard, che esce 1 proprio quando funziona: sotto `pipefail` la
pipeline risponderebbe 1 anche a guard presente, ed è per questo che lì si usa un `case`. Qui
davanti al `grep` c'è un `printf`, che esce sempre 0, perché l'uscita dell'installer è già stata
assorbita dal `|| true` una riga sopra. È lo stato di `grep` che decide, ed è quello che si vuole
leggere.

Una riga `rifiutato:` arriva qui **senza** le **otto** righe di spiegazione che l'installer le
stampa accanto, che il `grep` scarta: rilancialo su quel solo repo per leggerle, perché è lì che
sta la distinzione fra «quell'hook protegge altro» e «è una variante di questo guard», e le due
vogliono azioni opposte.

**Se l'installer lanciato senza path ti risponde stampando quel blocco e uscendo 0**, è una copia
indietro: quel testo si legge come una conferma e non ha guardato nessun repo. Chiedine una
aggiornata a chi te l'ha data prima di leggere questa verifica come fatta.

**Se l'installer su questo nodo non ce l'hai**, la seconda verifica non è stata eseguita: la
sonda ti ha detto che un guard risponde, e la domanda sulla versione va a chi te l'ha fornito.
Non leggerla come «è aggiornato».

## 7. File cifrati: quali sono, e i due casi della chiave che si confondono

```sh
find . -maxdepth 2 -name .git | sed 's|/\.git$||' | sort | while IFS= read -r d; do
  printf '%s  pattern nel .gitattributes: %s   chiave in questo clone: %s\n' "$d" \
    "$(grep -ql 'filter=git-crypt' "$d/.gitattributes" 2>/dev/null && echo si || echo no)" \
    "$([ -d "$d/.git/git-crypt" ] && echo si || echo no)"
  ( cd "$d" && git-crypt status -e 2>&1 | head -20 )
done
```

**Le due colonne vengono prima dell'elenco perché l'elenco da solo non risponde a niente**:
`git-crypt status -e` non stampa nulla sia su un repo che non tiene segreti, sia su un repo che
li tiene e in cui oggi nessun file corrisponde al pattern. Un silenzio che vuol dire due cose
opposte non è un esito.

**Verifica**, e sono tre combinazioni:

- **pattern `no`**: quel repo non dichiara file cifrati. Non c'è niente da fare, ed è normale;
- **pattern `si`, chiave `si`**: questo clone è sbloccato. Conferma con `ls .git/git-crypt/keys`
  dalla radice del repo: elenca le chiavi sbloccate in questo clone, `default` e il nome di ogni
  named key, e ci devono essere tutte quelle che `access-matrix.md` dà al tuo ruolo per quel repo.
  Vale anche per una chiave che non cifra ancora nessun file, e anche quando l'elenco qui sopra è
  vuoto. Se su un clone che sblocchi adesso `git-crypt unlock` esce con `encrypted file has been
  tampered with!` e `git status` mostra un file come cancellato (` D`), il blob di quel file non si
  decifra con la chiave che il `.gitattributes` gli assegna, di solito perché è ancora cifrato con
  quella di prima: non committare quella cancellazione, e dillo a chi ti ha onboardato. Se invece a
  fermarsi così è il pull su un clone già sbloccato, di solito la causa è opposta, una rotazione
  della chiave: il rientro è nella sezione «Dopo una rotazione della chiave di default», qui sotto.
  Su un clone che quel rientro l'ha già fatto è di solito un file cifrato con la chiave vecchia
  arrivato dopo la rotazione, o un file danneggiato. Se la riga `fatal:` del pull dice `smudge
  filter git-crypt-<nome> failed`, rientro fatto o no, il file è della named key `<nome>`, che la
  rotazione non tocca. Su un clone già rientrato, e per un file di una named key su qualunque clone,
  rientrato o no, vale la riga su `tampered` del passo 1;
- **pattern `si`, chiave `no`**, e sono due stati diversi. Se quel repo **cifra già** (ha
  `.git-crypt/` versionato, oppure un file qualunque il cui blob in HEAD porta i
  dieci byte esatti dell'intestazione `\0GITCRYPT\0`: `git cat-file blob HEAD:<file> | head -c
  10 | od -An -tx1 | tr -d ' \n'` stampa `00474954435259505400`, mentre un testo in chiaro che
  cominci per `GITCRYPT` non li ha), questo clone **non** può leggerne i file cifrati: se sei già key holder è `git-crypt
  unlock`, cioè il passo 7 di `onboarding.md`, che vale anche dopo il primo impianto; se non
  lo sei ancora, i blob restano illeggibili, non modificarli e non committarli. Se invece
  quel repo **non ha ancora cifrato niente**, è il primo stadio, lo stato normale di un repo
  appena nato: non c'è nessun `unlock` da fare, e sui cloni con gli hook attivi il pre-commit
  del kit rifiuta intanto ogni file che un pattern prende, perché entrerebbe in chiaro. `git-crypt init` non si esegue in
  nessuno dei due casi da qui: nel primo creerebbe una seconda chiave, nel secondo è il
  secondo stadio e lo accende chi detiene le chiavi.

**Dove sta la chiave, e perché il path conta.** Da `git-crypt` 0.6 in poi la chiave di questo
clone vive in `.git/git-crypt/`, dentro la directory di git; le versioni precedenti usavano
`.git-crypt/` nella working tree. Guardare il posto sbagliato dà un `no` su un clone sbloccato,
cioè manda a rifare un `unlock` già fatto. Da non confondere con `.git-crypt/keys/`, che è
un'altra cosa ancora: sono le chiavi dei key holder, committate, e ci sono in tutti i cloni.

**Se `git-crypt` non è installato su questo nodo** l'elenco esce con «command not found»: le due
colonne restano vere — sono `grep` e una directory — ma l'elenco dei file non l'hai avuto.

**I due casi della chiave nuova sono opposti e si confondono.** Una `.gpg` comparsa sotto
`.git-crypt/keys/` è **un altro** key holder aggiunto, e non chiede niente a te. `unlock` serve
solo se il key holder nuovo **sei tu**.

### Dopo una rotazione della chiave di default: il rientro

Quando una persona esce, l'owner può **ruotare** la chiave di default di un repo: la cambia e
ricifra con la nuova i file già versionati. Te lo dice due volte, o una sola se te lo dice a
rotazione già fatta (più sotto), e i due messaggi chiedono cose
diverse.

- **L'annuncio**, prima di ruotare. Chiede tre cose, in quest'ordine, e valgono per ognuno dei
  tuoi cloni di quel repo, su ogni nodo. Il lavoro sui file della chiave di default che sta solo nel
  clone, cioè i commit non spinti, su qualunque branch, compreso uno che concede la chiave di
  default a qualcuno (`git-crypt add-gpg-user` senza `-k`), le modifiche non committate e quello che
  hai messo in uno `stash` (lo elenca `git stash list`), lo committi e lo spingi, o lo scarti:
  prima di ruotare l'owner fa mergiare o chiudere i branch del remoto che cambiano o aggiungono
  quei file, o che concedono la chiave di default, e quello che non è sul remoto il suo elenco non
  lo vede. Uno `stash` non basta: dopo la
  rotazione `git stash pop` non lo riapplica, anche per uno stash fatto prima dell'annuncio, e va in
  conflitto su un file cambiato, mentre su un file aggiunto si ferma con `encrypted file has been
  tampered with!`. Poi lo dici all'owner, che lancia l'elenco quando avete risposto. **Se hai
  concesso la chiave di default a qualcuno su un branch che non è su `main`**, nella risposta gli
  dici anche a chi, con il nome della persona, e anche se quel branch lo scarti o l'hai già scartato,
  cancellato o riscritto: l'elenco trova una concessione solo finché il branch la porta, e la persona
  che ci ha sbloccato tiene la chiave vecchia finché l'owner non sa di lei. Dalla tua risposta
  all'annuncio, che tu abbia concesso la chiave o no, in ogni clone fino al suo rientro, **non
  committi file della chiave di default**, su nessun branch: un commit fatto dopo l'elenco gli sfugge, e al rientro quel branch si ferma in uno dei due casi senza
  rimedio descritti più sotto. E **non concedi la chiave di default** a nessuno: la concessione
  cifra per quella persona la chiave che il clone ha, e da un clone non ancora rientrato è la
  vecchia, cioè quella che ha anche chi è uscito. Si rifà dopo il rientro, e su un branch che porta
  una concessione fatta prima della rotazione la catena si ferma, anche nel clone della persona a
  cui concedeva, salvo che quella concessione sia già su `main`: che cosa si fa, e che cosa vuol dire
  quell'eccezione, lo dice «Un branch che porta una concessione», più sotto. E dall'annuncio, o dal
  solo secondo messaggio per chi l'annuncio non lo riceve (più sotto), il passo 1 su quel repo si fa
  a clone bloccato, con la catena qui sotto subito dopo, come dice il passo 1. Finché la rotazione non è arrivata, la catena porta il `main` di
  prima e l'`unlock` reinstalla la chiave vecchia, quindi il rientro non è ancora finito; su un
  branch che porta una concessione si ferma prima dell'`unlock` (più sotto).
- **La rotazione è su `main`**, con lo sha di un commit di `main` che la contiene. Da lì la catena
  porta la rotazione, e la verifica qui sotto, che pretende quel commit, dice se il rientro è finito.

Il rientro riguarda chi riceve la chiave di default di quel repo, come `access-matrix.md` dice per
il suo ruolo: un clone che ha solo named key non lo fa, e aggiorna col passo 1 come sempre. Non lo
si legge da `ls .git/git-crypt/keys` a metà strada: dopo il `lock` del passo 1 la chiave di default
non c'è più neanche nel clone di chi il rientro lo deve fare. Se il tuo ruolo la chiave di default
non la riceve e l'avevi da una concessione su un branch, il rientro non lo fai. Se il pull che porta
la rotazione si è fermato a metà sul clone in cui hai sbloccato, ne esci come dice «Se il pull si è
già fermato a metà», più sotto; se quel clone non l'hai pulito e bloccato, come l'owner ti chiede,
lo dici all'owner. Se la catena si ferma con il secondo `FERMO`, per esempio perché il branch porta
ancora la concessione, il blocco di «Un branch che porta una concessione», più sotto, non lo
lanci se l'owner non te lo dice: quel blocco si fa solo dopo il secondo messaggio, che tu non
ricevi. Lo dici all'owner, con le `.gpg` che il `FERMO` elenca, e aspetti la sua risposta: se è la
concessione che ti dava la chiave di default, a toglierla dal branch sul remoto è lui. Fino ad allora
è un'attesa, non un guasto da riparare da solo. Quali named key sono sbloccate lo dice `ls
.git/git-crypt/keys`, dalla radice del repo, e i file di quelle che elenca sono in chiaro sul disco.
Quelle che non elenca, su quel branch non le sblocchi, e la catena rifatta da sola si ferma
di nuovo sullo stesso `FERMO` finché il tuo branch locale porta quella `.gpg`, anche dopo che l'owner
l'ha tolta dal branch sul remoto. Dopo la sua risposta, anche quando ti dice di averla tolta, la
catena su quel branch la rifai solo come ti dice lui, e se non te lo dice glielo chiedi.
Prima di ogni `git-crypt lock -a --force` di questo passo si esportano le named key, come dice il
paragrafo prima della catena, più sotto. Se la catena si ferma sull'`unlock` con l'albero a metà, per
esempio perché su `main` c'è ancora una concessione per te fatta prima della rotazione, il clone
torna pulito e bloccato con `git-crypt lock -a --force` e poi `git reset --hard`, e lo dici
all'owner; anche lì il `lock -a --force` ha bloccato le named key, e per riaverle aspetti che l'owner
ti dica che cosa fare. La chiave vecchia la puoi
ancora ricavare dalla storia, e quello che cifri con lei lo legge chi è uscito: file della chiave di
default non ne committi più, da nessun clone. Il rientro lo fa anche chi la chiave
di default l'ha avuta da una concessione su un branch che non è su `main`, se la chiave la deve
avere e da quel branch ha sbloccato: il suo clone ha la chiave vecchia, e per questo l'owner, se sa
della concessione, gli manda i messaggi anche se su `main` non è fra i key holder, e il solo
secondo se lo viene a sapere a rotazione già fatta; se sei in quel caso e non li hai ricevuti,
chiedili all'owner. Se ricevi il solo secondo messaggio, perché l'owner l'ha saputo a rotazione già
su `main`, l'annuncio non arriva, e i file della chiave di default che da quel clone hai committato prima del rientro di quel clone, e
che non sono arrivati su `main` prima della rotazione, **non li spingi**: sono cifrati con la
chiave vecchia e li legge chi è uscito. E fino al rientro di quel clone **non concedi** la chiave di
default da lì, né spingi una concessione già committata lì: consegnerebbe la chiave vecchia. Il
passo 1 su quel repo lo fai a clone bloccato, come chi l'annuncio l'ha ricevuto, e il `lock` vuole il
clone pulito. Le modifiche non committate ai file della chiave di default non le committi, perché il
commit le cifrerebbe con la chiave vecchia, e uno `stash` dopo la rotazione non si riapplica: o le
scarti, o copi quei file fuori dal repo, li riporti all'ultimo commit con `git restore --staged
--worktree <file>`, che vale anche per una modifica già aggiunta con `git add` e un file nuovo
aggiunto così lo toglie dal disco, e dopo il rientro rifai le modifiche, guardando la copia, sul
file com'è adesso, e le committi con la chiave nuova; poi cancelli la copia, che è in chiaro. Un
file nuovo che non hai mai aggiunto con `git add` non c'entra: `git restore` risponde `did not
match`, il `lock` non lo guarda, e committato dopo il rientro si cifra con la chiave nuova. Rimettere la copia al posto
del file cancellerebbe quello che altri ci hanno cambiato dopo la rotazione, e il diff di un file
cifrato non lo mostra. Sul branch che porta i file della chiave di default committati da quel clone
e non arrivati su `main` prima della rotazione il rientro si ferma come per un file cambiato o
aggiunto prima della rotazione (più sotto), lì la chiave di default non la sblocchi, e lo dici
all'owner.
Su un clone sbloccato
con la chiave vecchia il pull che porta la rotazione, il merge del passo 1 come un `git pull`, può
fermarsi con `encrypted file has been tampered with!`, uscire 128 e lasciare l'albero a metà,
con file che risultano cancellati (` D`). **Quella cancellazione non si committa.** Se ti succede
prima del secondo messaggio, la rotazione è arrivata: vale «Se il pull si è già fermato a metà», qui
sotto, e lo sha per la verifica lo chiedi all'owner.

**Prima si esportano le named key di quel clone, tutte.** Alcune uscite qui sotto bloccano con `git-crypt
lock -a --force`, che le cancella dal clone, e `unlock` non le ridà per forza: una nata in quel clone e mai
registrata è l'unica copia, e una registrata può essere un'altra chiave con lo stesso nome. Per ogni nome che
`ls "$(git rev-parse --git-dir)/git-crypt/keys/"` elenca, tranne `default`: `git-crypt export-key -k <nome>
<file>`, con il file fuori dal repo. Se dopo un `unlock` i file di una named key non si leggono, si rimette
la sua con `git-crypt unlock <file>`, ad albero pulito: se l'`unlock` l'ha lasciato a metà, prima
`git-crypt lock -a --force` e `git reset --hard`, come dicono i casi qui sotto. A rientro finito e verificato
quei file si cancellano: sono chiavi.

Il rientro è questa catena, la stessa su `main` e su qualunque altro branch, e si fa su ogni repo
ruotato dalla radice di quel repo e col clone pulito:

```sh
{ [ ! -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ] || git-crypt lock; } &&
  git fetch origin '+refs/heads/main:refs/remotes/origin/main' &&
  m=$(git rev-parse --verify refs/remotes/origin/main) &&
  d=$(git diff --no-renames --name-only --diff-filter=D HEAD..."$m" -- ':/.claude/settings.local.json') &&
  s=$(git ls-files -o -- ':/.claude/settings.local.json') &&
  if [ -n "$d" ] && git cat-file -e HEAD:.claude/settings.local.json 2>/dev/null; then
    echo "FERMO: il merge toglierebbe .claude/settings.local.json"; false
  elif [ -n "$s" ] && ! git diff --no-renames --quiet --diff-filter=d HEAD..."$m" -- ':/.claude/settings.local.json'; then
    echo "merge NON fatto: scriverebbe sopra .claude/settings.local.json"; false
  else git merge "$m"; fi &&
  k=$(git diff --no-renames --name-only "$m" HEAD -- ':/.git-crypt/keys/default/') &&
  if [ -n "$k" ]; then
    printf 'FERMO: chiavi della chiave di default diverse dal main del remoto:\n%s\n' "$k"; false
  else git-crypt unlock; fi
```

Si ferma al primo comando che fallisce, e allora l'`unlock` non parte: dopo un merge in conflitto,
su un branch, un `unlock` rifiuta l'albero non pulito finché il conflitto è aperto, e dopo `git merge
--abort`, se il branch la rotazione non l'aveva ancora, con GPG installerebbe in silenzio la chiave
vecchia, e col file di un job potrebbe uscire con
`tampered` lasciando l'albero a metà (qui sotto perché). Il
`lock` lo fa solo se il clone ha la chiave di default, quindi la stessa catena vale anche dopo il
passo 1, dove la chiave di default è già bloccata. Il secondo blocco `if`, dopo il merge, confronta le `.gpg` della
chiave di default del branch con quelle del `main` del remoto. Se differiscono, il branch porta
ancora una `.gpg` scritta prima della rotazione, di solito una concessione, e chi la sblocca riceve
la chiave vecchia, in questo clone o dopo che il branch rispinto l'ha riportata su `main`; oppure gli
manca una `.gpg` che `main` ha, di solito per un conflitto risolto tenendo una cancellazione, e
rispinto la toglierebbe a chi la rotazione aveva riaggiunto. Può essere anche una concessione buona,
rifatta dopo il rientro da un altro clone e non ancora su `main`: una `.gpg` non dice con quale chiave
è stata scritta, e la catena non le distingue. Si ferma con `FERMO` e le elenca, prima dell'`unlock`, e che cosa si fa lo dice «Un branch che porta una
concessione», più sotto. I confronti nominano il path con `:/`, cioè dalla radice del
repo: senza, da una sottocartella non troverebbero niente, e la catena farebbe il merge che toglie
il settings locale dal disco, o sbloccherebbe senza fermarsi. Il primo blocco `if` rifà, contro `main`, il controllo del passo 1 su
`.claude/settings.local.json`, che guarda l'upstream del branch: come lì, si ferma se `main`
toglie il file **e** il branch lo versiona ancora. Si ferma anche se il branch non lo versiona, tu ne hai
una copia e `main` lo ha aggiunto o cambiato: il merge ci scriverebbe sopra senza dirlo, e
`--no-overwrite-ignore` non basta, perché vale solo in un fast-forward. Controllo e merge usano lo
stesso commit, fissato in `m` subito dopo il `fetch`: un `fetch` partito nel frattempo da un altro
terminale sposterebbe il `main` del remoto fra i due. Il `fetch` nomina `main` perché un clone
fatto con `--single-branch` su un altro branch non lo scaricherebbe, e un `main` rimasto a prima
della rotazione porterebbe il merge del commit vecchio e l'`unlock` della chiave vecchia. Se la catena si ferma con
`FERMO: il merge toglierebbe .claude/settings.local.json`, il merge toglierebbe dal disco il tuo settings locale, e al suo posto si fa il gesto del
passo 8 di `onboarding.md` per quel file, che porta `main` tenendo la tua copia; poi di nuovo la
catena, non `git-crypt unlock` da solo, e **solo se la verifica del gesto, nello stesso passo, non
risponde niente**. La catena, col gesto fatto, passa il primo controllo e fa il confronto delle
`.gpg` prima dell'`unlock`, che da solo lo salterebbe; e lanciato da solo dopo un pull del gesto non
riuscito, che può lasciare l'albero pulito, installerebbe in silenzio la chiave vecchia.

`lock` toglie dal clone la chiave vecchia, e da lì git porta i file cifrati così come sono, senza
decifrarli; il merge porta i file ricifrati; `unlock` installa la chiave nuova. Blocca la sola
chiave di default: una named key resta sbloccata, e la rotazione non la tocca. Il clone di un job
chiude la catena con `git-crypt unlock <file>`, il file della chiave esportata nuova che l'owner
gli consegna. Dopo un `git-crypt lock -a --force`, che blocca anche le named key, come quello
dell'uscita da un pull fermato a metà o di un rimedio di questa sezione che lo prescrive, a
quell'`unlock` passa i file di tutte le sue chiavi, quello della chiave di default nuova se la
riceve e quelli delle sue named key, o le named key restano bloccate.

**Su un branch diverso da `main`** — il tuo `u/<utente>`, l'`agent/<nome>` di un job — il pull del
branch può non portare la rotazione, e i suoi file cifrati possono restare quelli della chiave vecchia. Se il
branch non la contiene, `git-crypt unlock` con GPG legge le chiavi dei key holder dall'albero del branch, che sono ancora
quelle di prima, e **installa in silenzio la chiave vecchia**: esce 0, i file si leggono, e un file
della chiave di default che committi da lì lo legge chi è uscito; col file della chiave nuova, come quello di un job, può uscire invece
`tampered`. Per questo la catena porta il `main` del remoto sul branch con un merge, invece di tirare il
branch. **Ogni altro branch locale che tieni** lo porti avanti
con la stessa catena, uno alla volta, e ci passi **con la chiave di default bloccata**, con la
stessa guardia della catena sul `lock`: su un clone con la chiave di default già bloccata, come dopo
un `FERMO`, `git-crypt lock` da solo esce 1 con `Error: this repository is already locked.`, anche se
una named key è sbloccata, e lo switch dopo `&&` non partirebbe.

```sh
{ [ ! -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ] || git-crypt lock; } &&
  git switch --no-overwrite-ignore <branch>
```

Poi la catena, che trova la chiave di default già bloccata; il branch su cui lavori per ultimo, allo stesso
modo. Se la chiave di default è sbloccata e il clone non è pulito, il `lock` rifiuta e lo switch
non parte: si pulisce,
come prima della catena, e si rifà.

**Se a fermarti è `.claude/settings.local.json`**, metti da parte la tua copia, dalla radice del repo, e
rilanci:

```sh
mkdir -p .local &&
  if [ -e .local/settings.local.json.rientro ]; then
    echo "FERMO: in .local/ c'è già una copia .rientro"; false
  else mv .claude/settings.local.json .local/settings.local.json.rientro; fi
```

Se stampa `FERMO`, non andare avanti: quella copia può essere l'unica che hai. Guardale tutte e due, poi
dai un altro nome alla `.rientro` e rilancia.

Lo switch lo nomina con `would be overwritten by checkout`, la catena con `merge NON fatto`. Se la catena
rilanciata si ferma con `CONFLICT (modify/delete)` su quel file, il tuo branch l'aveva tolto: `git rm
.claude/settings.local.json`, `git commit --no-edit`, e di nuovo la catena. Il `lock`, anche quello della catena, rifiuta
con `Working directory not clean` se il branch su cui sei lo versiona e tu l'hai cambiato: lì, prima di
rilanciare, serve anche `git restore --staged --worktree .claude/settings.local.json`, che butta ciò che ne
avevi messo in staging: se è diverso dal file, prima guardalo con `git show :.claude/settings.local.json`.
**Quando su quel branch hai finito**, cioè dopo l'ultimo comando che questo passo ti fa dare lì, compresi
`git merge --abort` e `git reset --hard`, che se la rimetti prima possono portarla via, rimetti la tua al
posto di quella che c'è:

```sh
mkdir -p .claude && mv .local/settings.local.json.rientro .claude/settings.local.json
```

Se quel branch il file lo versiona, prima del tuo prossimo commit lo togli dall'indice, come dice il
passo 8 di `onboarding.md`, «Se il file è già versionato»: altrimenti quel commit ci porta la tua copia.

**Un branch che porta una concessione della chiave di default fatta prima della rotazione** non si
porta avanti così com'è: la concessione è la chiave vecchia cifrata per una persona, la catena non
la toglie, e il branch rispinto e mergiato la consegnerebbe di nuovo. Succede su un branch che
l'owner ha chiuso, e anche su uno che ha mergiato prima della rotazione con uno squash o un rebase:
dal branch i due casi non si distinguono, e il rimedio è lo stesso. Dove quella persona ha di nuovo
una `.gpg` su `main`, perché la rotazione l'ha riaggiunta o l'owner gliel'ha concessa di nuovo, il
merge della catena va in conflitto su quella `.gpg`; dove non ce l'ha, la catena si ferma con il
secondo `FERMO` e la elenca. Vale per ogni clone che
tiene quel branch, compreso quello della persona a cui concedeva, se ci ha sbloccato: lì il
rientro sul branch reinstallerebbe la chiave vecchia. Vale anche per un branch che toglie la `.gpg`
di un key holder che la rotazione ha riaggiunto: il merge va in conflitto su quella `.gpg`.

**Il conflitto su una `.gpg` non si risolve con `git add`**: in quello add/add di una concessione
l'albero tiene la `.gpg` del branch, cioè la vecchia, e il branch rispinto la riporterebbe su `main`
sopra quella buona. Da ogni conflitto su una `.gpg` della catena si esce con `git merge --abort`,
che lascia il clone con la chiave di default bloccata, come l'ha lasciato la catena, che le named
key non le blocca. Da quello del gesto del passo 8 di `onboarding.md`, dopo il primo
`FERMO`, no: lì `merge --abort` rifiuta se il settings locale non è ignorato, e se lo è, come nei
repo del kit, riesce e rimette in `.claude/` la copia versionata sul branch al posto della tua. Il
gesto stesso dice come si chiude.

**Prima che la rotazione sia su `main`, cioè prima del secondo messaggio, il blocco qui sotto non si
fa.** La catena si ferma con il secondo `FERMO` anche su un branch la cui concessione l'owner non ha
ancora mergiato o chiuso, e il blocco toglierebbe la concessione dal branch e, una volta spinto,
dall'elenco che l'owner lancia prima di ruotare: l'owner non saprebbe più che c'era. Quel branch
resta bloccato, e lo riprendi dopo il secondo messaggio, quando l'owner l'ha mergiato o chiuso.
Chi il rientro non lo fa, e la catena la lancia per le sue named key, il blocco non lo lancia se
l'owner non glielo dice: i messaggi della rotazione non gli arrivano, e dopo il `FERMO` lo dice
all'owner, come dice il paragrafo su chi la chiave di default l'aveva da una concessione e non la
riceve, più sopra.

Dopo il secondo messaggio, dopo il conflitto come dopo il `FERMO`, questo blocco porta le `.gpg`
della chiave di default del branch a come sono sul `main` del remoto, e il resto del branch resta.
Blocca la chiave di default se non lo è già, con la stessa guardia della catena:

```sh
{ [ ! -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ] || git-crypt lock; } &&
  git fetch origin '+refs/heads/main:refs/remotes/origin/main' &&
  git restore --source=refs/remotes/origin/main --staged --worktree -- .git-crypt/keys/default/ &&
  { git diff --cached --quiet || git commit -m "chiavi della chiave di default come sul main del remoto"; }
```

Poi la catena, che dopo il merge rifà il confronto e, se il blocco ha fatto il suo lavoro, non si
ferma. Il blocco toglie dal branch anche una concessione buona, rifatta dopo il rientro da un altro
clone: dopo il rientro di questo clone la si rifà da qui, come ogni concessione, e il branch spinto
la riporta. Se la concessione non è ancora stata rifatta su `main`, la persona a cui concedeva non è fra
i key holder della chiave nuova, e la sua catena si ferma sull'`unlock` con `Error: no GPG secret key
available to unlock this repository.`, o, se è anche key holder GPG di una named key, esce 0 e
sblocca solo le named key, senza la chiave di default, e la verifica qui sotto lo dice con `NON
CONCLUSIVA`: la rifà quando l'owner gliel'ha concessa di nuovo. Non si
cancella il branch: con la concessione sparirebbero anche gli altri commit che porta.

**Il confronto lo fa la catena, quindi vede solo i branch che passano da lei**: un conflitto risolto
a mano e un `unlock` lanciato da solo lo saltano, e il branch spinto da lì riporta la chiave vecchia
su `main`, dove nessun controllo la cerca più. **E confronta il branch con `main`**: una concessione
che l'owner ha mergiato su `main` dopo la rotazione sta da tutti e due i lati con la chiave vecchia, e
la catena non si ferma. Quella la ripara l'owner, e la persona a cui concedeva non usa più il clone
su cui aveva sbloccato prima del riparo.

Un branch locale rimasto indietro e aperto dopo l'`unlock` si ferma con `encrypted file has been
tampered with!` e lascia l'albero a metà; da lì si rientra con `git reset --hard`, `git-crypt lock`,
`git switch -f <branch>` (lo switch fallito lascia non tracciati i file che quel branch ha e `main`
no e che ha scritto prima di fermarsi, come la `.gpg` di chi la rotazione ha tolto o un file che il
branch aggiunge, e senza `-f` lo fermano di nuovo) e la catena.

**Se il branch ha cambiato o aggiunto un file della chiave di default prima della rotazione** e non
è stato mergiato prima, il rientro si ferma, in due modi. Su un file **cambiato** il merge va in conflitto:
`git merge --abort` riporta l'albero com'era prima del merge, e il clone resta con la chiave di
default **bloccata**, come l'ha lasciato la catena, che le named key non le blocca. Su un file
**aggiunto** il merge passa e l'`unlock` esce con `tampered`: lì `git-crypt lock` e `git reset
--hard` rifiutano, e il clone torna pulito e bloccato con `git-crypt lock -a --force`, che blocca
anche le named key, comprese quelle che il tuo ruolo riceve, e poi `git reset --hard`. In tutti e due i casi su quel branch la chiave di default **non la sblocchi**, e lo dici
all'owner: dopo il
conflitto `unlock` con GPG installerebbe in silenzio la chiave vecchia, e col file di un job
uscirebbe con `tampered` e lascerebbe l'albero a metà, perché il merge annullato lascia
l'albero del branch; dopo il file aggiunto installerebbe la nuova, ma uscirebbe di nuovo con
`tampered` e lascerebbe l'albero a metà. Dopo il file aggiunto il `lock -a --force` ha bloccato anche
le named key: le sblocca di nuovo la catena su `main`, dopo lo switch di «Ogni altro branch locale
che tieni», più sopra, con GPG da sé e nel clone di un job se all'`unlock` passi i file di tutte le
sue chiavi, e tornando poi su quel branch con lo switch restano sbloccate, con i loro file in chiaro
sul disco. Se lo switch a `main` esce con `fatal: invalid reference: main`, per esempio su un clone fatto con
`--single-branch` su un altro branch e senza un `main` locale, la catena lanciata dopo girerebbe su
quel branch: lì non la lanci, e aspetti che l'owner ti dica che cosa fare. Per il file cambiato e per
il file aggiunto questa procedura su quel branch non ha un rimedio misurato, ed è il motivo per cui l'owner, prima di ruotare, chiede di mergiare o chiudere i branch
che cambiano o aggiungono file della chiave di default. Un branch che un file della chiave di default
l'ha **cancellato** prima della
rotazione si ferma invece con `CONFLICT (modify/delete)` su quel file, perché la rotazione su `main`
l'ha ricifrato, e quel caso un'uscita ce l'ha: `git rm <file>`, `git commit --no-edit`, e la
catena. Un file di una named key, cambiato, aggiunto o cancellato prima della rotazione, da solo il
rientro non lo ferma: la rotazione non lo tocca, e la catena porta avanti quel branch come gli
altri. A chi il rientro non lo fa, e la catena la lancia per le sue named key, un file della chiave di
default aggiunto prima della rotazione non la ferma: sul branch quel file resta cifrato con la chiave
vecchia, che ha anche chi è uscito. Quel branch non lo spingi, e lo dici all'owner.

**Se il pull si è già fermato a metà**, prima si esportano le named key, come
sopra la catena; da qui `git-crypt unlock` rifiuta l'albero non pulito, e `git reset
--hard` da solo non basta: toglie i file cambiati e cancellati, ma non quelli nuovi che il pull
aveva già scritto, come la `.gpg` di un key holder che la rotazione aggiunge, e la catena si ferma
di nuovo su di loro. Il merge del passo 1 è un fast-forward, quindi si ferma a metà solo su un
branch che non ha commit suoi rispetto al remoto, e da lì si arriva, a clone bloccato, al commit del
remoto a cui il pull voleva arrivare, o a uno più avanti se nel frattempo il remoto è avanzato. Si
lancia da dentro il repo che si è fermato, quello che il passo 1 nomina sulla sua riga, in bash o in
zsh: in una shell come dash si ferma con `read: Illegal option -d` e con il `FERMO` della traccia,
senza toccare il clone. Il blocco entra da sé nella radice di quel repo, quindi va bene anche da una
sua sottocartella:

```sh
( cd "$(git rev-parse --show-toplevel)" &&
  h=$(git rev-parse HEAD) && u=$(git rev-parse --verify '@{upstream}') &&
  { git merge-base --is-ancestor "$h" "$u" ||
    { echo "FERMO: questo branch ha commit suoi rispetto al remoto"; false; }; } &&
  t=$(git diff --no-renames --name-only -z "$h" "$u" | while IFS= read -r -d '' f; do
    if ! { [ -e "$f" ] || [ -L "$f" ]; }; then git cat-file -e "$h:$f" 2>/dev/null
    elif git cat-file -e "$h:$f" 2>/dev/null; then git --literal-pathspecs diff --quiet "$u" -- "$f"
    else [ "$(if [ -L "$f" ]; then l=$(readlink -- "$f"; printf x); printf '%s' "${l%?x}" |
        git hash-object --stdin; else git hash-object -- "$f"; fi)" = \
      "$(git rev-parse -q --verify "$u:$f")" ]
    fi && printf x; done; true) &&
  { [ -n "$t" ] ||
    { echo "FERMO: in questo repo non c'è la traccia di un pull fermato a metà"; false; }; } &&
  { [ ! -d "$(git rev-parse --git-dir)/git-crypt/keys" ] || git-crypt lock -a --force; } &&
  git reset --hard "$u" &&
  if git cat-file -e "$h:.claude/settings.local.json" 2>/dev/null &&
    ! git cat-file -e "$u:.claude/settings.local.json" 2>/dev/null; then
    mkdir -p .claude && git show "$h:.claude/settings.local.json" > .claude/settings.local.json
  fi )
```

Prima di toccare il clone il blocco cerca la traccia che un pull fermato a metà lascia: un file che
il commit a cui arriva cambia, e che sul disco manca rispetto a `HEAD`, o è già com'è in quel
commit. Se non la trova si ferma con `FERMO: in questo repo non c'è la traccia di un pull fermato a
metà`, senza toccare niente: è quello che succede lanciandolo dalla cartella dell'umbrella per un
function repo, o in un repo il cui pull non si è fermato, salvo i casi, qui sotto, in cui la stessa
traccia la lascia un file tuo o la sparse checkout. Lo stampa anche nel repo giusto quando il pull
si è fermato prima di toccare qualunque file, per esempio su un commit che porta solo un file nuovo
che non si decifra: è il caso della riga su `tampered` del passo 1. Nel repo il cui pull la rotazione
aveva fermato lo stampa dopo un `git reset --hard`, che ha rimesso com'erano prima del pull i file
cambiati e
cancellati, se il pull non aveva scritto file nuovi che il remoto ha ancora tali e quali: con quelli
sul disco il blocco va avanti. Se `git status` mostra ancora file non tracciati che non hai creato
tu, li aveva scritti il pull, e il remoto nel frattempo li ha tolti o cambiati: li sposti fuori dal
repo. Da lì si fa la catena, che blocca da sé la chiave di default, o, se il rientro non ti riguarda, `git-crypt lock`
e di nuovo il passo 1; salvo che il pull si sia fermato con `tampered` su un clone che aveva già
finito il rientro dopo l'ultima rotazione, con la verifica riuscita, qualunque file nomini la riga
`fatal:`, o su un file di una named key: lì vale la riga su `tampered` del passo 1, e la catena
no. La stessa traccia la lascia un
file che hai cancellato tu fra quelli che il
remoto cambia, o uno che la sparse checkout tiene fuori dal disco, o uno che hai cambiato o creato
tu proprio com'è nel remoto, e lì il blocco va avanti anche in un repo il cui pull non è partito, e
ne scarta le modifiche non committate. Succede solo in un repo rimasto indietro rispetto al suo
upstream: dopo il passo 1, uno che il passo 1 non ha aggiornato, e accanto ha stampato perché, o che
un `fetch` ha portato avanti dopo; senza il passo 1, anche uno che un `fetch` qualunque ha lasciato
indietro. Per questo il blocco si lancia solo dalla cartella del repo che si è fermato.

Il blocco arriva a `@{upstream}`, dove arrivano il passo 1 e un `git pull` senza argomenti. Se il
pull fermato l'hai lanciato tu nominando un branch, per esempio `git pull origin main` da un tuo
`u/<nome>`, prima del blocco porti quel branch del remoto con `git fetch origin
'+refs/heads/main:refs/remotes/origin/main'`, e nel blocco scrivi
`--verify refs/remotes/origin/main` al posto di `--verify '@{upstream}'`; per un altro branch, il
suo nome al posto di `main` in tutti e tre i punti. Il `fetch` porta il commit che il remoto ha
adesso: se dopo il pull fermato è avanzato, il blocco arriva lì, più avanti di dove il pull voleva arrivare. Senza la sostituzione il blocco guarda
l'upstream, e senza il `fetch`, in un clone fatto con `--single-branch` su un altro branch, dove
quel pull non aggiorna ciò che `git rev-parse refs/remotes/origin/main` legge, guarda il `main` di prima, o non lo
trova: in tutti e due i casi non
arriva dove il pull voleva arrivare, e o si ferma senza toccare il clone, o torna a un commit
vecchio e lascia i file nuovi che quel pull aveva scritto, e la catena si ferma di nuovo su di loro.
Gli sha si fissano una volta, in `h` e `u`, e i controlli e il reset guardano quelli: un `fetch`
partito nel frattempo da un altro terminale sposterebbe `@{upstream}` fra i due, come nel passo 1.

L'ultimo `if` c'è per il settings locale di Claude Code: se il commit a cui il reset arriva lo
toglie, e il tuo branch lo versionava, il reset lo toglierebbe anche dal disco, e qui lo rimette,
fuori dall'indice, come fa il gesto del passo 8 di `onboarding.md`. Succede con un `git pull`
lanciato a mano, che quella cancellazione la porta e l'aveva già tolto dal disco, o con un upstream
che un `fetch` ha portato avanti dopo il passo 1.

**Scarta anche le modifiche non committate, comprese le tue**, anche al settings locale se il tuo
branch lo versiona; uno ignorato e non versionato resta. Per questo il clone si pulisce prima di
tirare la rotazione, non dopo. Va bene anche su un clone già bloccato, per esempio dopo un `git
reset --hard` e una catena fermata sui file nuovi: lì `git-crypt lock -a --force` toglie le sole
named key che la catena, che blocca la sola chiave di default, ha lasciato, o nessuna, ed esce 0, e
su un clone mai sbloccato, dove uscirebbe 1 perché la cartella delle chiavi
non c'è, si salta. Blocca tutte le chiavi, e non la sola di default come la catena, perché il `git
reset --hard` non passi dal filtro di una named key: su un file di una named key che non si decifra
uscirebbe 128 senza toccare `HEAD`. Se il
blocco stampa `FERMO: questo branch ha commit suoi rispetto al remoto`, a fermarsi a metà non è
stato il passo 1 ma un `git pull`: il blocco non ha toccato il clone, per quel caso questa procedura
non ha un'uscita misurata, e lo dici all'owner, senza lanciare la catena. Se esce 0 e `git status`
mostra file non tracciati che non hai creato tu, li aveva scritti il pull, e il remoto, avanzato nel
frattempo, li ha tolti: li sposti fuori dal repo. Poi la catena, salvo che il pull si sia fermato con
`tampered` su un clone che aveva già finito il rientro dopo l'ultima rotazione, con la verifica
riuscita, qualunque file nomini la riga `fatal:`, o su un file di una named key: lì vale la riga su
`tampered` del passo 1, e la catena no. Se il rientro non ti riguarda, la catena la fai solo se il tuo
ruolo ha named key. Quando arriva all'`unlock`, la catena sblocca di nuovo anche le named key che
l'uscita ha bloccato, con GPG da sé e nel clone di un job se all'`unlock` passi i file di tutte le sue
chiavi, come dice la catena. Se si ferma sull'`unlock` con l'albero a metà, il clone torna pulito e
bloccato con `git-crypt lock -a --force` e poi `git reset --hard`, e lo dici all'owner. Quel `lock -a
--force` ha bloccato anche le named key: se il rientro non lo fai, per riaverle aspetti che l'owner
ti dica che cosa fare.

**Verifica**: dopo l'`unlock`, `git status --porcelain` non stampa niente, e la chiave del clone
decifra i file della chiave di default del branch su cui sei, che deve contenere il commit della
rotazione e il `main` del remoto. Prima, la variabile `ROTAZIONE` deve contenere lo sha che l'owner
ti ha comunicato col secondo messaggio: `ROTAZIONE=<sha>`. Poi, dalla radice del repo, in bash o in
zsh:

```sh
(
  set -o pipefail || exit
  [ -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ] ||
    { echo "NON CONCLUSIVA: questo clone non ha la chiave di default"; exit; }
  git fetch -q origin '+refs/heads/main:refs/remotes/origin/main' ||
    { echo "NON CONCLUSIVA: git fetch non è riuscito"; exit; }
  git rev-parse -q --verify "${ROTAZIONE-}^{commit}" >/dev/null ||
    { echo "NON CONCLUSIVA: ROTAZIONE non indica un commit che questo clone ha"; exit; }
  git merge-base --is-ancestor "$ROTAZIONE" HEAD ||
    { echo "NON CONCLUSIVA: questo branch non contiene il commit della rotazione"; exit; }
  git merge-base --is-ancestor refs/remotes/origin/main HEAD ||
    { echo "NON CONCLUSIVA: questo branch non contiene origin/main"; exit; }
  out=$(git ls-files -z | git check-attr -z --stdin filter | {
    n=0; no=0
    while IFS= read -r -d '' f && IFS= read -r -d '' a && IFS= read -r -d '' v; do
      [ "$v" = git-crypt ] && [ ! -L "$f" ] || continue
      n=$((n + 1))
      b=$(git rev-parse -q --verify "HEAD:$f") &&
        [ "$(git cat-file blob "$b" | head -c 10 | od -An -tx1 | tr -d ' \n')" = 00474954435259505400 ] &&
        git cat-file blob "$b" | git-crypt smudge >/dev/null 2>&1 ||
        { no=$((no + 1)); printf '%s\n' "$f"; }
    done
    echo "file della chiave di default in HEAD: $n, che la chiave di questo clone non decifra: $no"
  }) || { echo "NON CONCLUSIVA: git ls-files o git check-attr non è riuscito"; exit; }
  printf '%s\n' "$out"
)
```

Dopo un rientro riuscito l'ultima riga conta più di zero file, e zero che la chiave non decifra.
Pretende il commit della rotazione perché è la sola cosa che distingue un rientro fatto dopo la
rotazione da uno fatto prima: un rientro fatto fra l'annuncio e il push dell'owner porta il `main`
di prima e reinstalla la chiave vecchia, che quel `main` lo decifra tutto, e senza quel commit la
verifica chiuderebbe con zero file non decifrati. Se `ROTAZIONE` non indica un commit che il clone
ha dopo il `fetch` qui dentro, l'ultima riga è `NON CONCLUSIVA`: o la rotazione non è ancora sul
`main` del remoto, e il rientro si rifà quando c'è, o lo sha è sbagliato. Prova che il branch
contiene quel commit, non che quel commit contenga la rotazione: lo sha si prende dal messaggio
dell'owner. Guarda `HEAD`, e non il `main` del remoto, perché i pattern e i link che decidono quali
file guardare sono quelli di questo branch, e solo su `HEAD` stanno nello stesso albero dei file.
Per questo pretende che il branch contenga il commit della rotazione: se non lo contiene, l'ultima
riga è `NON CONCLUSIVA`, ed è il caso in cui il rientro è stato fatto prima che la rotazione fosse
sul remoto, o in cui si è tirato il branch invece di fare il merge del `main` del remoto. Da lì si
rifà la catena. Pretende anche il `main` del remoto, che scarica prima di guardare: se non ci
riesce, o se nel frattempo qualcuno ha spinto su `main`, l'ultima riga è `NON CONCLUSIVA` anche dopo
un rientro riuscito, e anche lì si rifà la catena. Ma se il pull si è fermato con `tampered` su un
clone che aveva già finito il rientro dopo l'ultima rotazione, con la verifica riuscita, qualunque
file nomini la riga `fatal:`, o su un file di una named key, la catena non la decide questa
verifica, qualunque riga stampi: vale la riga su `tampered` del passo 1, e la catena no. Con la
chiave vecchia su un branch che contiene il commit della rotazione e il `main` del remoto, la
verifica elenca tutti i file della chiave di default sopra l'ultima riga, e anche quello è un no;
non elenca un file cifrato anche lui con la chiave vecchia. **Se ne elenca solo una parte**, quelli elencati questo clone non li decifra: sono in chiaro, cifrati con un'altra chiave o
danneggiati. Il conteggio non ne distingue le cause, e fra quelle misurate ci sono: un file che il branch
ha aggiunto prima della rotazione, uno dei due casi senza rimedio qui sopra; un file cifrato con la
chiave vecchia dopo la rotazione, da chi la ha ancora, e arrivato su `main`, che può fermare il pull
anche di un clone già rientrato (passo 1); un file che un pattern prende, committato in chiaro da un clone
mai sbloccato; e, con la chiave vecchia in questo clone, i file ricifrati con la nuova, quando il
branch porta anche un file cifrato con la vecchia. Rifare l'uscita e la catena non cambia niente: lo
dici all'owner nominando i file elencati, e da lì quei file non li committi. Se la catena si è
fermata sull'`unlock` con l'albero a metà, il clone torna pulito e bloccato con `git-crypt lock -a
--force`, che blocca anche le named key, e poi `git reset --hard`, e su quel branch la chiave di
default non la sblocchi. Se i file elencati sono tutti file che il branch ha aggiunto prima della
rotazione, o dopo da un clone non ancora rientrato, che si ferma come loro (più sopra), vale il
paragrafo del file aggiunto, qui sopra, che dice anche come riavere le named key con la catena su
`main` e che cosa fare se lo switch a `main` esce con `fatal: invalid reference: main`. Per le altre
cause la catena la rifai quando l'owner ti dice di rifarla. Su un clone
senza la chiave di default l'ultima riga è `NON CONCLUSIVA`: se il tuo ruolo la riceve, vuol dire
che il rientro non è finito, perché la chiave di default è stata bloccata, dal `lock` del passo 1,
dall'uscita o dalla catena, e non ancora sbloccata, e si fa la catena, salvo su un branch col file cambiato o aggiunto
senza rimedio qui sopra, dove la chiave di default non la sblocchi e lo dici all'owner, e dopo il file
aggiunto le named key le riprendi come dice quel paragrafo, e salvo che il pull si sia fermato con
`tampered` su un clone che aveva già finito il rientro dopo quella rotazione, con la verifica
riuscita, qualunque file nomini la riga `fatal:`, o su un file di una named key, dove vale la riga
su `tampered` del passo 1. Se il tuo ruolo la riceve e il clone
sblocca con GPG, non con il file di un job: se la catena, rifatta dopo il secondo messaggio, è
uscita 0 e la chiave di default ancora non c'è, che succede a chi ha anche una named key, o si è
fermata sull'`unlock` con `Error: no GPG secret key available to unlock this repository.`, nessuna
chiave privata che GPG trova su questo nodo è fra i key holder della chiave nuova: o l'owner non ti
ha riaggiunto, o ti ha riaggiunto con una chiave che GPG qui non trova, cioè un'altra tua chiave, o
la stessa fuori dal portachiavi che GPG usa su questo nodo. Rifarla così non cambia niente. Le
impronte dei key holder della chiave nuova sono i nomi dei file sotto `.git-crypt/keys/default/0/`,
e quelle delle chiavi private che GPG vede qui le stampa `gpg --list-secret-keys`: se fra le prime
c'è una tua chiave che GPG qui non vede, la rendi visibile a GPG su questo nodo e rifai la catena;
altrimenti lo dici all'owner. Se si è fermata prima dell'`unlock`, per esempio su un `fetch` che non
riesce, la causa la dice il messaggio di quel comando: con `FERMO`, o con un merge in conflitto su
un file della chiave di default o su una `.gpg` sotto `.git-crypt/keys/default/`, vale quello che questa sezione
dice per quel caso; altrimenti, tolta la causa, si rifà la catena. Se il tuo ruolo ha solo named
key, vuol dire che il rientro non lo riguarda. Leggere un file in chiaro non basta, perché con la
chiave vecchia i file di un branch rimasto indietro si leggono lo stesso; e la verifica non prova un
file solo, perché `git-crypt smudge` lascia passare un blob in chiaro o un path che non esiste, e su
un file di una named key direbbe di no anche dopo un rientro riuscito. Se `git ls-files` o `git
check-attr` non riescono, anche dopo aver dato una parte dei file, l'ultima riga è `NON CONCLUSIVA`
al posto del conteggio. Un'ultima riga che manca, o che conta zero file in un repo che ne cifra,
vuol dire che non ha guardato niente: succede in una shell come dash, che non ha `pipefail` e si
ferma con `Illegal option -o pipefail` prima di guardare.

## 8. La configurazione per-clone che il pull può aver mandato in pensione

È la categoria che **nessuno strumento vede**, per costruzione: quei file sono gitignored, quindi
il confronto col template è verde qualunque cosa ci sia sul tuo clone. Un giro può aver ritirato
un file per-clone, o averne reso obbligatorio uno nuovo, e il tuo clone resta com'era.

Due elenchi, e la verifica è come si leggono insieme.

```sh
if [ -f hooks/privacy-precheck.sh ]; then
  sed -n '1,20p' hooks/privacy-precheck.sh          # cosa dichiara di leggere
  git ls-files --others --ignored --exclude-standard -- hooks/ .local/   # cosa c'e' qui
else
  echo "-- niente hooks/privacy-precheck.sh in questo repo --"
fi
```

**Se esce la riga `-- niente hooks/privacy-precheck.sh in questo repo --`** il secondo elenco non
compare, ed è voluto: la verifica qui sotto smista quell'elenco **contro** la prima lista, e
senza la prima lista non smista niente. Il ramo parla del **file**, non della cartella, e i due
casi mandano nello stesso posto, che non è questo passo: quel repo non porta gli hook del kit —
`hooks/` assente del tutto, o presente senza quel file — e la domanda va a chi te li ha dati. Non
è il passo 8 di `onboarding.md` da rifare: quel passo **attiva** una cartella che arriva col
clone, non la crea, e puntargli `core.hooksPath` accecherebbe `.git/hooks/` per eseguire una
directory che non c'è. Senza il ramo, `sed` uscirebbe `can't read
hooks/privacy-precheck.sh` e il secondo comando stamperebbe la sua lista come se niente fosse.

Il primo comando legge l'**intestazione** del file, che nomina i propri path per iscritto. Non
usare l'output di `privacy-precheck.sh tree` per questo: le righe che dicono cosa ha letto le
stampa **solo** un repo che dichiara un proprio `.kit-tier`, quindi su un repo senza quel file
esce la sola riga del verdetto e non c'è niente da cui dedurre alcunché.

**Verifica**, e il secondo elenco si legge riga per riga in tre casi:

- **`hooks/pre-push`** è il guard su `main` del passo 6, non configurazione del privacy guard.
  Compare qui perché è gitignored, ed è la riga che **non** va toccata: applicare alla lettera
  «via ciò che non serve» significherebbe rimuovere il guard che hai appena verificato;
- un file che la **prima** lista nomina: è ancora letto, lascialo dov'è;
- un file che la prima lista **non** nomina e che non è `hooks/pre-push`: non lo legge più
  nessuno. L'intestazione spesso dice anche perché — un giro l'ha ritirato — e in quel caso la
  ricetta per migrare sta nella voce `ISTANZE` di quel giro, che è il passo 9.

E la direzione opposta, che è quella che passa inosservata: **un file che la prima lista dichiara
necessario e che il secondo elenco non contiene**. Lì il guard gira senza ciò che gli serve, e il
suo verdetto vale meno di quanto sembri.

**Se il secondo comando non stampa niente**, su questo clone non c'è nessun file per-clone: è un
esito legittimo solo se la prima lista non ne dichiara nessuno come necessario.

## 9. Solo se su questo nodo hai anche il clone del kit

**Se hai installato il plugin di Claude Code** (passo 11 di `onboarding.md`) ce l'hai già:
`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, di solito
`~/.claude/plugins/marketplaces/kb-kit`. Se non hai né il plugin né un clone, questo passo non
è tuo: quello che serve arriva da chi ti ha onboardato, e non si aggira correggendo qui la
copia di un documento che il kit rigenera.

Se ce l'hai: aggiornalo, con `claude plugin update kb@kb-kit` se è quello del plugin e con
`git pull` se è un clone tuo. Sul clone del plugin un `git pull` porta avanti il clone e non la
copia che le sessioni caricano, quindi lanceresti gli strumenti di una versione e le skill di
un'altra; lo stesso fa `claude plugin marketplace update kb-kit`. Se i due sono allineati lo dice
un confronto: la versione che `claude plugin list` mostra per `kb@kb-kit` deve essere quella
nell'oggetto dell'ultimo commit del clone, `kb-kit <versione> - generato da <commit>`, che stampa
questo comando, dove `<config>` è la cartella di configurazione di Claude Code, di solito
`~/.claude`:

```sh
git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s
```

Se le due versioni non coincidono, il gesto è `claude plugin update kb@kb-kit`, e poi il confronto
si rifà. Poi lancia lo strumento di confronto col template su ciascun repo dell'org,
perché sulla radice guarda solo l'umbrella e non dice di non aver guardato gli altri,
e leggi le voci `ISTANZE` del suo changelog. Sono **due** cose, e la seconda si dimentica: il
changelog **e il tracker del kit**. Il changelog dice cosa è cambiato e cosa rifare; il tracker
dice cosa è **noto e non ancora corretto**, che è ciò che nessun file spedito può dirti. Se
questa org ha scritto da qualche parte con che cadenza si assorbe un giro del kit, quella è
un'aggiunta sua e sta dove l'ha messa: qui c'è cosa si guarda, non ogni quanto.

**Verifica**: lo strumento esce 0 su ogni repo, cioè risponde `0 divergenze` **e** `0 controlli
non eseguiti`, e le voci `ISTANZE` più recenti della tua copia sono state lette. `0 divergenze` da
solo non basta: con uscita 3 lo strumento non ha trovato divergenze ma non ha guardato tutto, e che
cosa lo dicono le `Nota` sopra il riepilogo che dicono di non aver confrontato, cercato o eseguito
qualcosa. Non tutte le `Nota` contano: tre restano fuori ed escono anche con uscita 0, cioè una
cartella `hooks/` assente anche dall'indice di git, una skill che è un link a una cartella fuori dal repo che si legge e un markdown
cifrato su un clone senza la chiave, e nessuna di loro è la causa di un 3, anche quando è la più
vicina al riepilogo. Se una `Nota` che conta nomina un file di quel repo, si
sistema lì; se nomina la copia del kit, non si corregge nella copia e si segnala al kit.

**Da dove partire nella lettura.** Le voci che nessuno strumento può consegnarti, quelle marcate
`ISTANZE (manuale)`, lo strumento le elenca in coda. Quando le hai lette, esegui dalla radice del
repo il comando che stampa sotto l'elenco, e committa `.changelog-seen`: dalla volta dopo elenca
solo quelle più recenti. Il file vale per il repo in cui sta, quindi si fa su ciascuno.

Dice che hai letto, non che hai fatto, e la voce che nomina vale per la sua posizione: una voce
aggiunta dopo sotto quella riga non esce più. Le altre voci `ISTANZE` non passano da lì: quelle hanno
un file su cui lo strumento risponde, oppure stanno nel changelog. Per quelle il solo appiglio è la
**versione nel footer dei tuoi documenti derivati** — `onboarding.md` e questo: le voci datate dopo
la più vecchia delle due sono quelle che non hai assorbito.

E va detto cosa quell'appiglio **non** garantisce, o si legge come un marcatore: la versione si
muove quando cambia quel documento, non a ogni giro. Un giro che non ha toccato nessuno dei due
la lascia ferma, quindi la data è un **pavimento** — sotto ci sono sicuramente voci nuove, sopra
può essercene qualcuna lo stesso. Nel dubbio si legge una voce in più.

**E `.changelog-seen` è l'unico stato che tieni, per scelta.** La regola sta in
`.claude/rules/kit-drift.md` dell'umbrella, blocco «La deriva dal kit non si annota: si rimisura», insieme
alla misura che l'ha decisa e ai gradi contro cui vale. Qui basta la conseguenza per questo
passo: **non cercare un foglio da aggiornare e non scriverne uno**, neanche come tabella dentro
un altro documento o come voce di backlog. Rilancia lo strumento e leggi il suo output.

Il passo 8 di questa stessa procedura è l'altra metà, quella su cui lo strumento non può dire
niente: lì i file sono gitignored per costruzione, quindi il verde non è una risposta.

## 10. Cosa puoi fare da questo nodo, e da cosa dipende

Il ruolo di questo nodo è dichiarato nel blocco `## Node ownership` del `CLAUDE.md`
dell'umbrella, che il passo 2 ti ha già detto se è cambiato. Su un nodo che non è il primary una
sessione agente non riceve i permessi di scrittura sui file.

**Se quel blocco porta ancora i segnaposto del template** — un nome di nodo fra parentesi
angolari invece di un nome vero — non ha una risposta da darti: non è che sei primary, è che
nessuno l'ha mai dichiarato. Segnalalo a chi ti ha onboardato invece di dedurlo.

Che «da shell e da editor si lavora normalmente» sia vero **dipende da questo clone**, e il
passo 4 ha già stampato da cosa: se lo slot `.git/hooks/pre-commit` ospita un blocker che
rifiuta ogni commit, quella frase è vera solo perché `core.hooksPath` lo sta accecando. Tolto
`hooksPath`, non lo è più.

**Verifica**: nell'output del passo 4, per ogni repo, guarda le due righe insieme — cosa risponde
`hooksPath` e cosa c'è nello slot. Sono i due pezzi della stessa risposta, e guardarne uno solo
la dà sbagliata in tutte e due le direzioni.

## 11. Le skill installate per-utente

Le skill "engine" si installano per-utente sul tuo nodo, mai copiate dentro i repo dell'org
(passo 11 di `onboarding.md`). Come le hai installate decide se questo giro le ha aggiornate.

**Dal plugin di Claude Code**, il pull di questi repo non le tocca, e nemmeno il ciclo qui sotto,
che guarda le sole skill installate a mano: si aggiornano con

```sh
claude plugin update kb@kb-kit
```

che quando non c'è niente di nuovo risponde `kb is already at the latest version`. La versione
nuova si vede in una sessione aperta dopo, o in una già aperta dopo `/reload-plugins`.

**A mano, in `~/.claude/skills`**, lo dice questo ciclo:

```sh
find ~/.claude/skills -mindepth 1 -maxdepth 1 2>/dev/null | sort | while IFS= read -r s; do
  n=$(basename "$s")
  if [ ! -L "$s" ]; then printf '%-24s copia: nessun pull la tocca\n' "$n"; continue; fi
  t=$( cd "$s" 2>/dev/null && pwd -P )
  if [ -z "$t" ]; then printf '%-24s symlink ROTTO: non punta a niente di raggiungibile\n' "$n"
  else printf '%-24s symlink, contenuto puntato tracciato: %s\n' "$n" \
         "$(git -C "$t" ls-files --error-unmatch . >/dev/null 2>&1 && echo si || echo NO)"
  fi
done
```

**Verifica**, e sono tre esiti, non due:

- **symlink, contenuto tracciato `si`**: si è aggiornata con il pull del clone in cui vive;
- **symlink, contenuto tracciato `NO`**: **non** si aggiorna, e questo è il caso che sembra a
  posto e non lo è. Un link non fa niente da solo: ad aggiornare è il `pull` del repo che
  possiede quei file, e se quei file non sono tracciati da nessuno non li aggiorna nessuno.
  Vale come una copia;
- **copia**: resta indietro, va reinstallata dalla sua sorgente.

Se il ciclo non stampa niente, su questo nodo non hai installato nessuna skill **a mano**, e per
questa strada non c'è niente da aggiornare. Quelle del plugin non le vede: `claude plugin list`
dice se ce ne sono.

**Dove punta il symlink si chiede con `cd` e `pwd -P`, non con `readlink -f`**: quella flag è
un'estensione GNU e sui BSD più vecchi, macOS compreso, non c'è. Dove manca, la variabile resta
vuota — e `git -C ""` **non fallisce**: git tratta la stringa vuota come «non cambiare
directory», quindi la domanda finirebbe per essere posta alla cartella in cui sei, che è un repo,
e **ogni** skill uscirebbe «tracciata». Un verde per tutte, che è la direzione peggiore.

## 12. I file direttivi sopra l'umbrella

Il passo 8 di `onboarding.md` esclude, clone per clone, le istruzioni delle cartelle **sopra** la
radice dell'umbrella (il `CLAUDE.md`, il `CLAUDE.local.md`, il `CLAUDE.md` dentro `.claude/` e le
regole sotto `.claude/rules/`), che una sessione di Claude Code caricherebbe anche se non sono
dell'org. Un `pull` non lo rifà e non ti dice che serve, e l'esclusione resta indietro in tre casi:
sopra l'umbrella è comparso un file direttivo dopo l'onboarding, hai spostato i cloni (i path
dell'esclusione sono assoluti), o hai un function repo clonato dopo, per esempio al passo 3, che
non ha ancora la sua. Il primo si scopre solo eseguendo il ciclo, quindi **il ciclo si esegue a
ogni aggiornamento**: la parte del passo 8 che comincia con «Su questo clone una sessione di
Claude Code carica anche file direttivi», dalla radice dell'umbrella. Poi, in `claudeMdExcludes`
di ogni clone, aggiungi i path che stampa e che mancano, e togli quelli delle cartelle sopra
l'umbrella che non stampa più; le voci che ci hai messo tu per altro restano. Su un clone che
quella parte non l'ha mai fatta, compreso un function repo clonato dopo, si fa per intera, anche
la verifica che il `.gitignore` tenga il file fuori da git.

**Verifica**: quella della stessa parte del passo 8 di `onboarding.md`, per intero, compreso il
caso che `claude -p "/context"` non vede, cioè le regole con `paths:`. Se il ciclo non stampa
niente, sopra l'umbrella non c'è niente da escludere.

---
Questo documento è la copia, dentro questo repo, del template
`org-annex/umbrella/clone-update.md` del kit di architettura dell'org, che è documentazione
interna e non viaggia con questi repo. Versione **2027-01-02**: la data è quella della revisione
del template, il suffisso distingue più revisioni nello stesso giorno.

Serve a chi mantiene la copia per sapere da dove viene; a te che leggi non chiede niente.
