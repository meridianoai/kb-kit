# Aggiornare un'istanza quando il kit cambia

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto. **Lo stesso vale per un numero nella forma `#NNN`**: è una segnalazione sul registro di
quel repository, e sta qui per dire che il punto è aperto e ha una casa, non per mandarti a
leggerla.

Il kit cambia; le istanze non si aggiornano da sole. Il giro è sempre lo stesso, e la skill
`kb:update` lo esegue al posto tuo, da una sessione aperta nella radice dell'istanza: dopo
aver aggiornato il kit le dici «aggiorna questa kb al kit nuovo», e si ferma solo dove serve una
persona. Questa pagina resta la procedura che la skill esegue e cita:

1. **Aggiorna il kit col gesto del canale da cui l'hai**: `claude plugin update kb@kb-kit` se
   l'hai installato come plugin di Claude Code, `git pull` se è un clone tuo. Il clone che il
   plugin tiene in `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit` non
   si aggiorna con `git pull`: porterebbe avanti il clone e non la copia che le sessioni
   caricano, e lanceresti gli strumenti di una versione e le skill di un'altra senza che niente
   lo segnali; lo stesso fa `claude plugin marketplace update kb-kit`. Se i due sono allineati lo
   dice un confronto: la versione che `claude plugin list` mostra per `kb@kb-kit` deve essere
   quella nell'oggetto dell'ultimo commit del clone, `kb-kit <versione> - generato da <commit>`,
   che stampa questo comando, dove `<config>` è la cartella di configurazione di Claude Code, di
   solito `~/.claude`:

   ```sh
   git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s
   ```

   `claude plugin update` porta avanti tutti e due, e una sessione già aperta vede le
   skill nuove solo dopo `/reload-plugins` o alla prossima sessione: è ciò che la CLI chiede
   stampando `Restart to apply changes`. Poi **`CHANGELOG.md`**: dice cosa è cambiato e quali voci
   richiedono un'azione (marcate ISTANZE).
2. `scripts/template-check`, **su ogni repo dell'istanza**: lanciato sulla radice guarda solo
   quella e non dice di non aver guardato i repo che vivono sotto. Prima si chiede quali sono e da
   quale template vengono: senza `--template` lo strumento lo deduce, e la prima riga che stampa
   è `(template dedotto: <template>; ...)`.

   ```sh
   printf '%s: ' <istanza>; scripts/template-check <istanza> 2>&1 | sed -n 1p
   find <istanza> -mindepth 2 -maxdepth 2 -name .git | while read -r g; do
     d=$(dirname "$g"); printf '%s: ' "$d"; scripts/template-check "$d" 2>&1 | sed -n 1p
   done
   ```

   I repo si enumerano con `find` e non con un `for` su un glob, che in zsh muore su un'istanza
   senza sottocartelle, e per il loro `.git`, non per un `index.md`: un tier senza overlay
   l'`index.md` non ce l'ha, ed è un repo da aggiornare come gli altri. Un repo è della radice
   solo se la radice lo dichiara, nel `.gitignore` dell'umbrella di un'org o in `triage.json`
   di una radice personale: lo strumento deduce dalla posizione, e un repo qualunque clonato lì
   sotto risponderebbe come uno dei suoi. La radice è l'umbrella
   di un'org («org-annex/umbrella», i suoi repo rispondono «org-annex/function-repo»), la radice
   di una kb personale (`personal-umbrella`, i suoi repo rispondono `personal-tier`; le
   organizzazioni che stanno sotto di lei hanno il proprio aggiornamento), o un tier da solo
   (`personal-tier`, compreso il capofila di una kb senza radice: i tier affiancati hanno ciascuno
   il proprio giro; un tier da solo con un `index.md` fa fermare lo strumento, che senza una radice
   sopra non lo distingue da un function repo, e si confronta con `--template personal-tier`).
   Una radice personale nata prima del suo template non ha l'hook di avvio da cui lo strumento la
   riconosce, e risponde `personal-tier` o si ferma: il segno che non è un tier sono i repo
   clonati sotto di lei, e che non è un umbrella di un'org a cui mancano `onboarding.md` e
   `clone-update.md` è che nessuno di loro risponde «org-annex/function-repo»; allora la si
   confronta con `--template personal-umbrella`, e i tier sotto si richiedono dopo che l'hook è
   arrivato nella radice. Poi il confronto su ciascuno,
   col template dedotto o confermato:
   `scripts/template-check <repo> --template <template>`, dove `<template>` è `umbrella`,
   `function-repo`, `personal-umbrella` o `personal-tier`.

   File mancanti, righe normative dei dotfile assenti, documento derivato da una versione
   precedente, copia di `hooks/` (anche su una kb personale, dove però un repo senza la cartella
   `hooks/` non viene segnalato), di `.claude/hooks/` o del workflow `.github/workflows/kit-checks.yml`
   indietro, voce di `.claude/settings.json`
   che registra un hook assente, `paths:` di una regola di `.claude/rules/` ristretto, blocco
   normativo residuo in un file da cui il kit lo ha spostato o riscritto, o in una skill.
   Residuo è anche un blocco scritto da te fra i marcatori del kit: lì si tolgono i marcatori e
   il testo resta. **Confronta ciò che un clone riceve al prossimo commit, non il disco**: lo
   chiede a git (`git add -A` su una copia dell'indice, che resta com'è) e usa il disco solo per
   spiegare una riga. Un file sistemato sul disco che il prossimo commit non consegna (un bit
   skip-worktree, un pattern della sparse checkout, un lucchetto lasciato da un git ucciso)
   resta una divergenza, con una riga che dice la differenza; uno sbagliato solo sul disco, che
   un clone riceve giusto, non esce (salvo due casi: un markdown di una skill che sul disco Claude Code carica e nessun clone riceve, e un `.gitignore` tolto dal disco col bit assume-unchanged, o cambiato sul disco con un bit sulla sua voce, che esce perché il prossimo commit ne ignorerebbe le regole). Fino a `0 divergenze` e `0 controlli non eseguiti`, su ciascuno: un'uscita
   **3** vuol dire che non ha trovato divergenze ma non ha guardato tutto, e che cosa lo dicono
   le `Nota` sopra il riepilogo che dicono di non aver confrontato, cercato o eseguito qualcosa.
   Non tutte le `Nota` contano: tre restano fuori ed escono anche con uscita 0, cioè una cartella
   `hooks/` assente anche dall'indice di git, una skill che è un link a una cartella fuori dal repo che si legge e un markdown cifrato
   su un clone senza la chiave, e nessuna di loro è la causa di un 3, anche quando è la più
   vicina al riepilogo.
3. Rigenera i file derivati che il changelog indica e risostituisci i placeholder. Quali
   siano non è scritto qui: sono i markdown del template che portano un footer di versione,
   e si chiedono con `grep -rlE '[Vv]ersione[^*]*\*\*[0-9]{4}-[0-9]{2}-[0-9]{2}' templates/`.

   **Il modo che non perde ciò che hai scritto tu è una fusione a tre vie**, e vale per ogni
   file che il template spedisce e che la tua istanza ha già, non solo per i derivati, salvo
   `triage.json` della radice di una kb personale, che è il manifest della tua kb e del template
   prende solo la forma (`template-check` ne verifica la presenza): la tua
   copia, il template alla versione da cui la tua copia viene (la **base**), il template della
   versione del kit che hai installato. È ciò che fanno gli strumenti che aggiornano un progetto
   nato da un template (`copier update`, `cruft update`). Serve la storia del kit: il clone del
   plugin è superficiale e non ce l'ha, e se ne fa uno a parte, in una cartella temporanea.

   **La base**, in quest'ordine. Se il repo nomina il commit del kit da cui è stato costruito o
   allineato l'ultima volta, è quello: `setup-instance` lo scrive nel commit di nascita
   (`Istanza dal template ... del kit (<commit>)`), e la skill di aggiornamento nel commit con cui
   chiude (`Allineamento al kit (<commit>)`). Se non lo nomina, o la storia che hai non lo
   contiene, è la versione del template **più vicina alla tua copia** fra quelle che la storia del
   kit ha avuto: una data non basta, perché un'istanza nata da un kit non aggiornato porta un testo
   più vecchio della data, e una base più nuova del testo vero fa tenere in silenzio il testo
   vecchio come se fosse tuo. `<template>` è la cartella del template nel kit
   (`templates/org-annex/umbrella`, `templates/org-annex/function-repo`,
   `templates/personal-umbrella` o `templates/personal-tier`);
   `<path>` il path dentro di lei; `<copia>` quello nel tuo repo (la cartella della
   skill rinominata, `community-profile.md` per una community), scritto **dalla cartella da cui
   lanci la ricetta**: dalla radice dell'umbrella, `<function>/CLAUDE.md` per il `CLAUDE.md` di un
   function repo. Il `<path nel repo>` della ricerca dei segnaposto più sotto è invece lo stesso
   file visto dalla radice del suo repo, `CLAUDE.md`:

   ```sh
   H=$(mktemp -d)
   git clone -q "$(git -C <clone del kit> remote get-url origin)" "$H/kit"
   K="$H/kit"
   N=$(git -C <clone del kit> rev-parse HEAD)
   A=$(git -C <repo> log --format=%s | grep -oE 'kit \([0-9a-f]{7,40}\)$' | head -1 | sed -E 's/.*\((.*)\)/\1/')
   f="<template>/<path>"; fb="$f"   # per una variante del rigoroso: fb = il file col nome dell'istanza (per CLAUDE-strict.md, "<template>/CLAUDE.md"), vedi sotto
   if [ -f <copia> ] && [ ! -L <copia> ] && git -C "$K" ls-tree "$N" -- "$f" | grep -qE '^100(644|755) '; then
     if [ -n "$A" ] && git -C "$K" cat-file -e "$A:$f" 2>/dev/null; then B=$A; P=$f
     elif [ -n "$A" ] && git -C "$K" cat-file -e "$A:$fb" 2>/dev/null; then B=$A; P=$fb
     else
       set -- $(for p in "$f" "$fb"; do git -C "$K" log --reverse --format=%H "$N" -- "$p" | while read -r c; do
             printf '%s %s %s\n' "$(git -C "$K" show "$c:$p" 2>/dev/null | diff - <copia> | grep -c '^[<>]')" "$c" "$p"
           done; done | sort -n -s -k1,1 | head -1 | cut -d' ' -f2,3)
       B=${1:-}; P=${2:-}
     fi
     test -n "$B" && git -C "$K" show "$B:$P" > "$H/base" && git -C "$K" show "$N:$f" > "$H/nuovo" &&
       case "$f" in
         */.gitattributes) git merge-file -p --diff3 -L istanza -L base -L kit <copia> "$H/base" "$H/nuovo" > "$H/gitattributes" ;;
         *) git merge-file --diff3 -L istanza -L base -L kit <copia> "$H/base" "$H/nuovo" ;;
       esac
   else
     echo "<copia>: non si fonde: non è un file regolare nella copia o nel template, o \$K non ha \$N"
   fi
   ```

   **Il `CLAUDE.md` di un'org ha due testi nel template, uno per profilo d'uso**: `CLAUDE.md` è quello del
   semplice e `CLAUDE-strict.md` quello del rigoroso, e l'istanza porta uno solo dei due, col nome
   `CLAUDE.md`. Per un repo che dichiara `profile: strict` in `.kit-profile` il `<path>` del template è
   `CLAUDE-strict.md`, non `CLAUDE.md`: fonderlo col testo del semplice gli toglierebbe le regole del
   rigoroso. **La base si cerca però anche sul path di prima**: la storia di `CLAUDE-strict.md` comincia col giro che l'ha
   introdotto, e prima di quel giro il testo del rigoroso stava in `CLAUDE.md`. Per un repo rigoroso si imposta
   `f` su `CLAUDE-strict.md` e `fb` su `<template>/CLAUDE.md`: la ricetta prende la base da `f` se il commit
   base `A` lo porta, da `fb` se `A` è anteriore, e se `A` manca cerca la base più vicina alla copia su tutti e due.
   Con `fb` uguale a `f` per una base anteriore la base coincide col testo nuovo, la fusione non porta niente
   ed esce 0. Mai `CLAUDE.md` come `f` per un repo rigoroso: lì `CLAUDE.md` è il testo del semplice. Per un repo che dichiara `profile: simple` il `<path>` è `CLAUDE.md`, e se la sua copia è
   ancora il testo di prima la fusione non basta (porta divergenze che `template-check` elenca): passare
   al semplice è una scelta di chi mantiene l'istanza, e la procedura che la fa per te arriva in un giro
   successivo.

   **Lo stesso vale per gli altri file con due testi**: il `README.md` e il `.refs-allow` dell'umbrella
   (`README-strict.md`, `.refs-allow-strict`), e `.claude/rules/intake.md` e `.frontmatter-rules` del function
   repo (`.claude/rules/intake-strict.md`, `.frontmatter-rules-strict`). Per un repo rigoroso `f` è la variante e `fb` il file col nome
   dell'istanza; l'elenco vivo è `VARIANTI_PER_PROFILO` in `scripts/template-check`. **E un repo semplice
   non riceve i file del solo rigoroso** (`SOLO_NEL_PROFILO`, nello stesso strumento): se li porta,
   `template-check` li dice `DIVERGE`, e non si fondono: se sono la copia del kit si tolgono, se ci avete scritto
   testo vostro si tolgono i blocchi fra i marcatori `kit:normativo` e si tiene il resto, come la riga dice.

   **Si fondono solo i file regolari**, ed è la prima condizione della ricetta: la copia è un file
   regolare e non un link, e il template alla versione installata lo spedisce come file (modo
   `100644` o `100755`). Un link, come `.agents/skills`, che il template spedisce come link alla
   cartella `.claude/skills`, non si fonde: `git merge-file` su un link a una cartella esce con un
   errore, e su un link a un file scrive attraverso il link, nel file a cui punta. Quei path, e ogni
   altro che non sia un file regolare, li confronta `template-check` al passo 2, e il gesto è quello
   della riga che stampa. Lo stesso messaggio esce se la storia clonata non ha `N`: prima della prima
   fusione, `git -C "$K" cat-file -e "$N^{commit}"` deve uscire 0.

   **`.gitattributes` il blocco non lo scrive nella copia**: decide che cosa si cifra e come si
   normalizza, quindi la ricetta lo fonde in un file a parte, `$H/gitattributes`, e quello si guarda
   contro la tua copia (`diff <copia> "$H/gitattributes"`) prima di scriverlo al suo posto.

   Se hai già un clone del kit con la storia, salta solo la riga del clone: `H` serve lo stesso, per
   i file di lavoro, e `K` lo metti a quel clone, mentre `N` resta la riga della ricetta, cioè la
   `HEAD` del clone del kit che hai installato, e quel clone la deve contenere. `N` è la versione che hai installato, non la punta del remoto: se nel frattempo ne è uscita
   un'altra, il testo fuso resta quello degli strumenti con cui lo confronti. `git merge-file`
   scrive il risultato nella tua copia ed esce col numero dei conflitti. Un conflitto resta solo
   dove il kit e la tua copia hanno cambiato la stessa riga: se la tua parte è il testo vecchio del
   kit coi segnaposto sostituiti, o soltanto ricomposto, prendi quella del kit e risostituisci i
   segnaposto; se porta testo che la base non ha, cercalo nello stesso file del template e nella
   storia fino alla base (`git -C "$K" log -S'<una sua riga>' --oneline "$B" -- "$f"`): se tutto
   il testo c'è, è probabilmente kit più vecchio, se non c'è è tuo e lo tieni. La storia orienta e
   non prova (una riga tua può essere uguale a una del kit), quindi guarda ogni testo tuo che stai
   per togliere prima di toglierlo. Su tutti i template o sulla storia dopo la base la stessa riga
   si può trovare altrove, e ti farebbe buttare una tua aggiunta. Le righe nuove del kit arrivano coi
   segnaposto che l'istanziazione aveva sostituito, e non tutti il passo 2 li trova: si cercano
   nelle righe aggiunte (`git -C <repo> diff HEAD -- <path nel repo> | grep '^+' | grep -oE '<[^<>!/[:space:]][^<>]*(>|$)' | sort -u`,
   col path del file dentro il repo della copia: un path scritto da un'altra cartella risponde vuoto
   senza errore, e così senza `HEAD` un file già passato da `git add`). La ricerca prende anche un segnaposto con gli spazi (`<descrizione dei domini
   dati>`) e uno che va a capo, che esce troncato a fine riga, e che il passo 2 non segnala; lascia
   fuori i marcatori di commento e i tag di chiusura, e porta qualche riga di codice che non è un
   segnaposto. Ciascuno si sostituisce, si chiede, o resta se è del lettore. Se `B` esce vuoto (la storia non
   ha nessuna versione di quel file) o la storia non si può clonare, la fusione non si fa: il
   derivato si rigenera dal template di adesso e le tue aggiunte si riportano a mano,
   confrontando la tua copia con quella nuova. Dillo, perché lì nessuno strumento ti avvisa di
   averne persa una.
4. `scripts/refs-audit <istanza>`: fino a `0 avvisi` e `0 voci inutili`. Un avviso o una voce
   inutile che c'era già prima di aggiornare non l'ha portato l'aggiornamento: puoi toglierlo in questo giro o in uno a
   parte, ma lo decidi tu e lo dici, invece di lasciarlo senza che nessuno lo sappia.
5. Se il repo ha un workflow a branch, passa dal gate prima di mergiare (`docs/gate.md`).

I passi 2 e 4 sono deterministici e gratuiti: falli anche quando pensi di non aver toccato
niente, perché è così che ci si accorge di aver toccato qualcosa.

**Un'istanza non tiene nessun documento della propria deriva**, ed è una decisione dichiarata
(ADR 0002, addendum 2026-09-08): il record è l'output del passo 2, che si rifà invece di essere
aggiornato. Un foglio scritto a mano decadrebbe **anche su un repo fermo**, perché a muoversi è
il lato kit: misurato su due repo con **zero commit** fra il 2026-09-03 e il 2026-09-08, il cui
conteggio è cambiato lo stesso perché il 2026-09-05 il kit ha cominciato a spedire
`.deixis-rules` nel template del function repo. Ciò che quel passo NON sa dire è se le voci
`ISTANZE (manuale)` del changelog le hai lette: quello lo dichiari tu, in `.changelog-seen` nella
radice del repo, col comando che lo strumento stampa sotto l'elenco. È una riga che lo strumento
legge, non il foglio che qui si scarta. Dice «lette» e non «fatte», e una voce aggiunta dopo sotto
quella riga non esce più.
