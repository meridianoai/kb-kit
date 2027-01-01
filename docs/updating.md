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
   stampando `Restart to apply changes`. **Dal plugin conviene accendere l'aggiornamento automatico del
   catalogo**, che per un catalogo aggiunto con `marketplace add` nasce spento: in una sessione, `/plugin`,
   scheda Marketplaces, `kb-kit`, «Enable auto-update». Da lì la copia installata si aggiorna da sola, con il ritardo che dice
   «Come si viene a sapere che c'è da aggiornare», più sotto: il confronto qui sopra resta da fare.
   Poi **`CHANGELOG.md`**: dice cosa è cambiato e quali voci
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
   clonati sotto di lei, e che non è un umbrella di un'org rigoroso a cui mancano `onboarding.md` e
   `clone-update.md` è che nessuno di loro risponde «org-annex/function-repo» (un umbrella del profilo
   semplice quei due file non li riceve, e lo strumento lo riconosce da `.kit-profile`); allora la si
   confronta con `--template personal-umbrella`, e i tier sotto si richiedono dopo che l'hook è
   arrivato nella radice. Poi il confronto su ciascuno,
   col template dedotto o confermato:
   `scripts/template-check <repo> --template <template>`, dove `<template>` è `umbrella`,
   `function-repo`, `personal-umbrella` o `personal-tier`.

   File mancanti, righe normative dei dotfile assenti o annullate da un'altra riga, documento derivato da una versione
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
   un clone riceve giusto, non esce (salvo due casi: un markdown di una skill che sul disco Claude Code carica e nessun clone riceve, e un `.gitignore` tolto dal disco col bit assume-unchanged, o cambiato sul disco con un bit sulla sua voce, che esce perché il prossimo commit ne ignorerebbe le regole). Fino a `0 divergenze` e `0 controlli non eseguiti`, su ciascuno (a un function repo che cifra `log.md` resta una riga attesa: la sezione sul profilo d'uso, più sotto): un'uscita
   **3** vuol dire che non ha trovato divergenze ma non ha guardato tutto, e che cosa lo dicono
   le `Nota` sopra il riepilogo che dicono di non aver confrontato, cercato o eseguito qualcosa.
   Non tutte le `Nota` contano: tre restano fuori ed escono anche con uscita 0, cioè una cartella
   `hooks/` assente anche dall'indice di git, una skill che è un link a una cartella fuori dal repo che si legge e un markdown cifrato
   su un clone senza la chiave, e nessuna di loro è la causa di un 3, anche quando è la più
   vicina al riepilogo.

   Un'operazione di git lasciata a metà (un merge, un rebase, un cherry-pick, un revert, un conflitto non risolto) è
   una `Nota` che conta: la si conclude o la si annulla, come dice `git status`, e si rilancia. I marcatori di un
   conflitto (`<<<<<<<`, `=======`, `>>>>>>>`) rimasti in un file escono `DIVERGE` col numero delle righe, ma solo nei file in
   cui un aggiornamento scrive: quelli del template, i markdown delle skill, il `CODEOWNERS`, gli slot degli hook. Nelle altre pagine
   dell'istanza nessuno strumento del kit li cerca. Una riga di sette `=` o di sette `|` da sola può essere un titolo o una
   tabella: esce `FORMA?`, e non conta.
3. Rigenera i file derivati che il changelog indica e risostituisci i placeholder. Quali
   siano non è scritto qui: sono i markdown del template che portano un footer di versione,
   e si chiedono con `grep -rlE '[Vv]ersione[^*]*\*\*[0-9]{4}-[0-9]{2}-[0-9]{2}' templates/`.

   **Per un'istanza di org la fusione la fa `scripts/update-instance`**, su tutti i file e tutti i
   repo clonati insieme (la sezione «Il profilo d'uso di un'istanza di org» più sotto): col
   manifest se l'istanza è nata da `setup-instance`, e senza manifest, con `--file-by-file`, se è
   nata a mano. Quale delle due vale lo dice `scripts/update-instance <umbrella> --status`, prima di
   scrivere qualunque cosa. La ricetta che segue resta il gesto per una kb personale, ed è ciò che
   `--file-by-file` esegue su ogni path del template: sceglie il testo del profilo dove il file ne ha
   due, toglie i file del solo rigoroso da un repo che passa al semplice, riconosce la skill
   rinominata (dal testo del template che porta, e fra più d'una che lo porta dal nome che la guida prescrive), fonde il
   `.gitattributes` di un function repo con l'overlay cifrato contro la sua variante,
   `.gitattributes-encrypted-overlay`, e non contro il file standard (che uscirebbe uguale, senza
   la riga che cifra le voci di `log/`), e con `--maintainers` scrive `.github/CODEOWNERS`. In un
   punto fa di più della ricetta: una riga che avevi riempito al posto di un segnaposto non è un
   conflitto, quindi dove il kit la toglie o la cambia il valore va via, e lo strumento elenca in
   una `nota` i valori che non restano in nessun'altra riga riempita.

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
   chiude (`Allineamento al kit (<commit>)`, con ` (#<n>)` in coda se la PR si è unita con un merge `squash`). Se non lo nomina, o la storia che hai non lo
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
   A=$(git -C <repo> log --format=%s | grep -oE 'kit \([0-9a-f]{7,40}\)( \(#[0-9]+\))?$' | head -1 | sed -E 's/^kit \(([0-9a-f]+)\).*/\1/')
   f="<template>/<path>"; fb="$f"; fs=""   # per una variante del rigoroso: fb = il file col nome dell'istanza (per CLAUDE-strict.md, "<template>/CLAUDE.md"); fs solo per un repo che passa dal rigoroso al semplice: vedi sotto
   if [ -f <copia> ] && [ ! -L <copia> ] && git -C "$K" ls-tree "$N" -- "$f" | grep -qE '^100(644|755) '; then
     if [ -n "$A" ] && [ -n "$fs" ] && git -C "$K" cat-file -e "$A:$fs" 2>/dev/null; then B=$A; P=$fs
     elif [ -n "$A" ] && git -C "$K" cat-file -e "$A:$f" 2>/dev/null; then B=$A; P=$f
     elif [ -n "$A" ] && git -C "$K" cat-file -e "$A:$fb" 2>/dev/null; then B=$A; P=$fb
     else
       set -- $(for p in "$f" "$fb" ${fs:+"$fs"}; do git -C "$K" log --reverse --format=%H "$N" -- "$p" | while read -r c; do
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
   ed esce 0. Mai `CLAUDE.md` come `f` per un repo rigoroso: lì `CLAUDE.md` è il testo del semplice. Per un repo che dichiara `profile: simple` il `<path>` è `CLAUDE.md`.

   **Un repo che passa dal rigoroso al semplice** (la sezione «Il profilo d'uso di un'istanza di org» più
   sotto) ha la copia nel testo del rigoroso, quindi la base va presa dal testo del rigoroso all'ancora: si
   imposta `f` su `<template>/CLAUDE.md`, `fb` uguale, e `fs` su `<template>/CLAUDE-strict.md`. La ricetta
   prende la base da `fs` se l'ancora lo porta, e se l'ancora è anteriore alla variante da `f`, che allora
   era il testo del rigoroso; senza ancora cerca la più vicina su tutti e due. Con la base giusta la
   fusione porta il testo del semplice e tiene il vostro; con il testo semplice all'ancora come base,
   scambierebbe tutto il rigoroso per testo vostro. Per gli altri file con due testi, lo stesso con la loro
   variante come `fs`.

   **Lo stesso vale per gli altri file con due testi**: il `README.md` e il `.refs-allow` dell'umbrella
   (`README-strict.md`, `.refs-allow-strict`), e `.claude/rules/intake.md` e `.frontmatter-rules` del function
   repo (`.claude/rules/intake-strict.md`, `.frontmatter-rules-strict`). Per un repo rigoroso `f` è la variante e `fb` il file col nome
   dell'istanza; l'elenco vivo è `VARIANTI_PER_PROFILO` in `scripts/template-check`. **E un repo semplice
   non riceve i file del solo rigoroso** (`SOLO_NEL_PROFILO`, nello stesso strumento): se li porta,
   `template-check` li dice `DIVERGE`, e non si fondono: se sono la copia del kit si tolgono, se ci avete scritto
   testo vostro se ne tiene il solo testo vostro, le righe che il file del kit alla base non ha
   (`git diff --no-index <base> <copia>`, quelle con `+`), da rileggere e mettere dove serve: i blocchi fra i
   marcatori `kit:normativo` non sono il solo testo del kit in quei file.

   **Si fondono solo i file regolari**, ed è la prima condizione della ricetta: la copia è un file
   regolare e non un link, e il template alla versione installata lo spedisce come file (modo
   `100644` o `100755`). Un link, come `.agents/skills`, che il template spedisce come link alla
   cartella `.claude/skills`, non si fonde: `git merge-file` su un link a una cartella esce con un
   errore, e su un link a un file scrive attraverso il link, nel file a cui punta. Un `CLAUDE.md` che
   tieni come link, per esempio ad `AGENTS.md`, si fonde lì: `<copia>` è il file a cui il link porta, e
   `<path>` resta quello del `CLAUDE.md` nel template, che in un repo rigoroso è un altro (qui sotto).
   Gli altri link, e ogni path che non sia un file regolare, li confronta `template-check` al passo 2, e il gesto è quello
   della riga che stampa. Lo stesso messaggio esce se la storia clonata non ha `N`: prima della prima
   fusione, `git -C "$K" cat-file -e "$N^{commit}"` deve uscire 0.

   **`.gitattributes` il blocco non lo scrive nella copia**: decide che cosa si cifra e come si
   normalizza, quindi la ricetta lo fonde in un file a parte, `$H/gitattributes`, e quello si guarda
   contro la tua copia (`diff <copia> "$H/gitattributes"`) prima di scriverlo al suo posto. Una riga
   vostra che cifra una cartella si tiene anche quando il template non la porta, pure dentro un
   conflitto col lato del kit vuoto: toglierla farebbe
   entrare in chiaro i file nuovi di quella cartella. Se il template ha una riga con lo stesso
   pattern, è quella del template che va sopra tutte le righe che cifrano, e la vostra resta dov'è:
   vince l'ultima, e spostare la vostra cambierebbe la chiave delle cartelle in mezzo.

   Se hai già un clone del kit con la storia, salta solo la riga del clone: `H` serve lo stesso, per
   i file di lavoro, e `K` lo metti a quel clone, mentre `N` resta la riga della ricetta, cioè la
   `HEAD` del clone del kit che hai installato, e quel clone la deve contenere. `N` è la versione che hai installato, non la punta del remoto: se nel frattempo ne è uscita
   un'altra, il testo fuso resta quello degli strumenti con cui lo confronti. `git merge-file`
   scrive il risultato nella tua copia ed esce col numero dei conflitti. **`log.md` non si passa dalla ricetta intero**: del
   kit è la sola testa, fino alla prima voce (`## [YYYY-MM-DD] ...`), e la ricetta cambierebbe anche la voce di nascita
   dell'istanza dove il template ha cambiato quella d'esempio. Si riporta a mano la testa, e una voce già scritta resta
   com'è. Un conflitto resta solo
   dove il kit e la tua copia hanno cambiato la stessa riga: se la tua parte è il testo vecchio del
   kit coi segnaposto sostituiti, o soltanto ricomposto, prendi quella del kit e risostituisci i
   segnaposto (non in `.gitattributes` per una riga che cifra: quella si tiene, come qui sopra); se porta testo che la base non ha, cercalo nello stesso file del template e nella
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
   parte, ma lo decidi tu e lo dici, invece di lasciarlo senza che nessuno lo sappia. Rimandare ha
   un costo da quando l'istanza ha il workflow dei controlli: sul forge gli stessi strumenti
   (`refs-audit`, `frontmatter-audit`, `index-audit`, `deixis-audit`, `rules-audit`) sono rossi a ogni
   uscita diversa da 0 e da 3 (e a un 3 che prima dell'intervallo non c'era), quindi un rilievo di prima che ne fa uscire 1 uno tiene rosso «kit:
   controlli» su `main`, e nel profilo semplice, col ruleset, da lì si unisce solo una PR che lo corregge. Quelli che
   l'aggiornamento porta, perché toglie file e regole, si chiudono in questo giro: un testo datato
   (una voce di journal, un brief) che cita un file tolto non si riscrive, e il riferimento si
   dichiara in `.refs-allow` col motivo; un documento vivo che lo cita si corregge; una voce di
   `.refs-allow` o di `.refs-ignore` che esce `INUTILE` si toglie, dal clone sbloccato, salvo
   che in quella voce un `#` attaccato cominci un commento: lì si mette uno spazio prima del `#`, e la voce resta. Le righe
   `LARGHE` e `RIDONDANTI` non bloccano e nessuna cifra le conta: la prima dice quali voci coprono
   riferimenti a file che mancano in una cartella del repo, e vale la pena leggerla, perché fra
   quelli può esserci un rimando rotto; la seconda quali voci non servono più, e anche quelle si
   tolgono solo dal clone sbloccato. Un avviso «nell'altro repo non c'è» parla di un rimando a un altro repo
   dell'istanza, e dice quale repo e quale commit ha guardato: prima di correggerlo si fa `git fetch` in quel
   clone. La riga `ALTRI REPO` conta quelli trovati e quelli no, e da sola non chiede niente. Dove quel clone manca, una `NOTA` dice quanti rimandi non si sono controllati, e `0 avvisi` lì non li comprende.
5. Se il repo ha un workflow a branch: nel profilo rigoroso passa dal gate prima di mergiare
   (`docs/gate.md`); nel semplice da una PR, che un maintainer unisce perché un aggiornamento tocca
   la classe protetta (`CLAUDE.md`, `.claude/`, `hooks/`, `.github/`). Il profilo che conta è quello
   che l'istanza ha **all'inizio del giro**, letto da `main`: il passaggio dal rigoroso al semplice
   passa ancora dal gate, anche se sul branch `.kit-profile` dice già semplice. Vale anche per il
   branch: un'istanza rigorosa lavora sul branch personale `u/<username>` che ha già, portato a
   `main` di adesso (`git switch --no-overwrite-ignore u/<username>`, poi `git merge --ff-only --no-overwrite-ignore refs/heads/main`; se uno dei due rifiuta e nomina un file, quello sta solo su questo disco: non si va avanti, e che cosa farne lo decide chi aggiorna), e non ne apre uno nuovo accanto; prima guarda che
   non porti commit che `main` non ha, dai due lati: dopo `git fetch`, `git log --oneline
   refs/heads/main..refs/remotes/origin/u/<username>` e, se il branch c'è anche in locale, `git log --oneline
   refs/heads/main..refs/heads/u/<username>` non stampano commit (un errore perché il branch da quel lato non c'è non è
   «niente»: vale l'altro comando). Quelli sono lavoro non unito, e il merge in avanti veloce da
   solo non li vede. `<username>` è quello del forge; senza un forge è il nome che usi già nei tuoi branch o voci di `log/`,
   o uno che scegli, sempre ridotto a lettere senza accento, cifre e trattini singoli, mai in testa o in coda. Per un aggiornamento il
   tetto dei giri si stima con `n = 1` (4 a livello 3, 2 a livello 1 o 2), e dopo l'ultimo `PASS` dovuto si corregge
   senza rilanciare solo un errore di fatto in una frase scritta dall'aggiornamento, e il messaggio del merge lo dice. Del gate tre
   cose stanno in `docs/gate.md` e si leggono lì: da un clone che decifra il gate non parte, e si
   lancia da un clone fatto apposta, che la chiave non l'ha mai avuta (sezione «Tre cose che il gate fa e che conviene
   sapere», coi comandi); bloccare il proprio con `git-crypt lock -a` cancella le chiavi dal clone, e si fa solo
   dopo la verifica che la stessa sezione chiede, e si sblocca appena il gate ha finito, prima di correggere un file e prima del merge; chi produce il verdetto lo dicono le variabili d'ambiente di chi lancia (sezione
   «Chi produce il verdetto»); e il merge che il gate non fa ha la forma della sezione «Merge
   quando il gate non mergia da sé».
6. Se la chat di claude.ai è già configurata, il rilascio nuovo ci arriva con un gesto a parte, a ogni aggiornamento e in tutti e
   due i profili. In un'org l'Owner preme «Re-sync» sul catalogo dei plugin, in «Marketplaces» (se il catalogo
   fissa uno `sha`, prima lo si alza con una PR); su un account individuale chi lo
   usa aggiorna il plugin, salvo che abbia acceso l'aggiornamento automatico. Il dettaglio sta nel punto 1 della sezione «La chat di
   claude.ai» di `templates/org-annex/README.md`. Senza, la chat resta alle skill di prima e niente lo segnala.

I passi 2 e 4 sono deterministici e gratuiti: falli anche quando pensi di non aver toccato
niente, perché è così che ci si accorge di aver toccato qualcosa.

## Come si viene a sapere che c'è da aggiornare

I ritardi sono due, e ciascuno ha il suo segnale.

| Che cosa è indietro | Che cosa lo risolve | Chi agisce |
|---|---|---|
| la copia installata del plugin, rispetto all'ultimo kb-kit | l'aggiornamento automatico del catalogo (punto 1), una volta acceso | chi ha installato il plugin, una volta sola per macchina |
| i file della kb, rispetto alla copia installata | l'avviso all'avvio, qui sotto, e poi `kb:update` | chi apre una sessione nella radice della kb, e chi unisce le modifiche |

Con l'aggiornamento automatico Claude Code scarica la versione nuova dopo il primo messaggio di una sessione,
con un ritardo casuale fino a dieci minuti, e la carica alla sessione dopo o con `/reload-plugins`. Vale per le sessioni
interattive, e se non riesce a scaricarla non lo dice. È ciò che riporta la sua documentazione.

**L'avviso all'avvio** è un piccolo programma del plugin, `scripts/update-notifier`, che Claude Code lancia
quando si apre una sessione nuova. Dice all'agente che la kb è indietro, gli suggerisce di proporre `kb:update`, e di farlo solo
se dici di sì. L'avviso lo legge l'agente e non compare sullo schermo; da solo non aggiorna niente. Esce al massimo una volta al giorno per
ogni clone della kb, non va in rete e non scrive niente nella kb.

- **Quando parla**: nella radice di un'istanza di org o di una kb personale, o in un tier che non ha una radice sopra, se
  la radice, o almeno uno dei repo che dichiara e che sono clonati nelle cartelle subito sotto di lei, le stesse che guarda il
  ciclo del punto 2 qui sopra, viene da una versione del kit da cui i file del suo
  template, o gli hook, sono cambiati. Un'org li dichiara nel `.gitignore`, una kb personale in `triage.json`. Se i repo sono a
  versioni diverse dice quanti sono indietro e qual è la versione più vecchia.
- **Quando tace anche se qualcosa è cambiato nel kit**: se da allora è cambiata solo una parte che non sta nella kb, per
  esempio uno strumento. Le voci **ISTANZE (manuale)** del changelog possono chiedere un gesto lo stesso, e l'avviso non le annuncia.
- **Quando tace perché non lo sa**: se nessun commit del repo dice da quale kit viene (l'oggetto che finisce con
  `kit (<commit>)`), o ne dice uno che la copia installata non conosce, per esempio perché la kb è più avanti del plugin.
  Tace anche in un repo clonato da solo che ha un `index.md` e nessun segno di che cosa sia: può essere un tier o un vecchio function repo.
  E non conta un tier il cui `path` in `triage.json` contiene una barra inversa, cioè un carattere scritto in codice: una
  lettera accentata come `\u00e0` invece che com'è, o delle virgolette nel nome della cartella.
- **Quando tace di proposito**: in una sessione ripresa (`--continue`, `--resume`) o dopo `/clear`, in una sottocartella, in un
  function repo, in un tier sotto una radice, in un worktree collegato, in una sessione non interattiva (`claude -p`), in
  una sessione sul cloud, e quando l'ultimo allineamento di un altro branch del clone, anche del remoto, non
  risulta indietro: l'aggiornamento di solito c'è già, e va unito. Vale anche se quel branch nomina un kit che la copia
  installata non conosce, perché il caso comune è un collega che ha aggiornato la kb con un plugin più nuovo: se invece è un
  branch abbandonato, l'avviso torna quando lo si cancella.
- **Chi non lo riceve**: Codex, le skill installate coi link per utente, e la chat di claude.ai. Lì il segnale resta
  quello di prima: `scripts/template-check`, o `scripts/update-instance <umbrella> --status` per un'istanza di org. Su Windows
  serve `sh`, che arriva con Git for Windows; senza, l'avviso non parte. Su Windows non è stato provato.

Non ha un interruttore suo. `disableAllHooks` nelle impostazioni di Claude Code lo spegne, ma insieme agli altri hook, compresi
quelli che una kb registra per sé, come il controllo «leggi prima di scrivere».

**Chi aggiorna a mano** chiude ogni repo con un commit il cui oggetto finisce con `kit (<commit>)`, anche dove non c'è
altro da committare (`git commit --allow-empty`): è ciò che l'avviso legge, e senza direbbe il repo indietro ogni giorno.

## Portare fuori da git gli originali che ci sono già

In git entra testo, e gli originali stanno negli archivi che il repo dichiara in `.kit-archives`. La regola vale per
ciò che entra da adesso: **i binari che un repo ha già restano dove sono**, si leggono, si spostano e si modificano come
prima (le due cose insieme, in due commit, e nella stessa PR senza cambiare estensione), e nessuno strumento chiede di toglierli. Chi possiede la kb può decidere di portarli fuori, un gruppo alla volta.
L'ordine è la parte che conta: si toglie un file solo quando la sua copia è stata aperta e confrontata.

1. **L'elenco.** Da un clone sbloccato, nella radice del repo, tutto ciò che non ha un'estensione da testo:

   ```sh
   git -c core.quotePath=false ls-files | grep -ivE '\.(md|markdown|txt|rst|adoc|log|csv|tsv|jsonl?|ndjson|ya?ml|toml|ini|cfg|conf|xml|sql|html?|css|js|py|sh|tex|bib|ics|vcf|srt|vtt)$'
   ```

   Restano gli script e i file di configurazione senza estensione. Una credenziale resta in git, cifrata, e un logo resta se `.kit-archives` dichiara la sua cartella con `images:`.
2. **Copia** ogni file nell'archivio scelto. Un file cifrato, da un clone sbloccato, esce in chiaro: va in un archivio
   che apre solo chi può leggerlo, e se cifrarlo anche lì lo decide chi possiede la kb.
3. **Verifica la copia**: la scarichi dall'archivio, la apri, e confronti il suo sha256 con quello del file nel repo
   (`sha256sum <file>`, su macOS `shasum -a 256 <file>`). Se sono diversi, la copia non è quel file e si rifà; fa
   eccezione un documento d'ufficio, che un servizio può riscrivere mentre lo riceve: se la copia è giusta, nella riga va il suo.
4. **Scrivi la riga** in `_raw/originals.md` (di un'area con un `_raw/` suo, lì dentro), o nel suo gemello cifrato per un file riservato, nella forma che dice la
   regola del repo, e correggi chi lo citava: `git grep -nF '<nome del file>'` li trova. Committa.
5. **Solo adesso** lo togli, con `git rm -- <file>` e un secondo commit. `refs-audit` dice se è rimasto un link rotto.
   In un'istanza di org togliere un file lo unisce chi decide, come ogni cancellazione.

Togliere un file non lo toglie dalla storia: chi clona lo scarica ancora, e chi poteva leggerlo può ancora. Riscrivere la
storia costringe a rifare ogni clone, e il kit non lo chiede.

**Un tier personale ha anche un `.gitignore` da cambiare.** Quello di prima ignorava tutto tranne un elenco: un documento
fuori dall'elenco restava sul disco senza che niente lo dicesse, e ora si vede. Sostituisci quel file con quello del
template, **tenendo in fondo le righe che avevi scritto tu**, poi guarda `git status` prima di qualunque `git add`: i file
che compaiono sono quelli che il tier non ha mai versionato. **Fra loro possono esserci token e cache in chiaro**, di solito
in `credentials/` e in `tools/`: quelli si ignorano per nome, subito. Degli altri si decide se entrano o se vanno in un archivio.
Finché il `*` di prima resta, `template-check` lo dice.

## Il profilo d'uso di un'istanza di org

Il kit ha due profili d'uso. Nel **semplice**, il default, chi contribuisce chiede a Claude, da
Claude Code o dalla chat, e la modifica arriva a `main` con una PR che si unisce quando i controlli
sul forge sono verdi, salvo i file che unisce un maintainer. Nel **rigoroso** restano gli hook
attivati su ogni clone, il guard su `main`, il review gate e l'onboarding completo. Ogni repo lo
dichiara in `.kit-profile` (`profile: simple` o `profile: strict`), e il valore è lo stesso in tutti
i repo dell'istanza.

**Un'istanza nata prima dei profili è rigorosa e non dichiara niente, e al primo aggiornamento passa
al semplice, salvo che dichiari il rigoroso.** Se vuoi restare rigoroso, passa `--profile strict` allo
strumento, che scrive la dichiarazione, oppure scrivi e committa `profile: strict` in
`.kit-profile` di ogni repo prima di aggiornare. Che cosa cambia nei due casi lo stampa

```sh
python3 <clone del kit>/scripts/update-instance --explain
```

e la skill `kb:update` te lo mostra e ti chiede quale scegli prima di toccare qualunque file: senza
una risposta non scrive niente.

**Il passaggio lo esegue `scripts/update-instance`**. Per un'istanza nata da `setup-instance`, col
manifest (per una nata a mano, più sotto, senza):

```sh
python3 <clone del kit>/scripts/update-instance <manifest.json> <umbrella> --kit "$K" [--profile simple|strict]
python3 <clone del kit>/scripts/update-instance <manifest.json> <umbrella> --kit "$K" [--profile simple|strict] --apply
```

con `K` il clone con la storia del passo 3 e il manifest con cui l'istanza è nata (le chiavi le
documenta `setup-instance` in testa al proprio file). Ricostruisce l'istanza com'era quando il kit
l'ha toccata l'ultima volta e come nascerebbe oggi nel profilo scelto, e applica alla tua copia la
differenza fra le due, file per file, con la fusione a tre vie del passo 3: è l'algoritmo di
`copier update`. Un'istanza in cui non hai scritto niente arriva così allo stesso stato di una nuova, salvo la voce di nascita del journal, che resta la sua, e `.gitattributes`, che si propone e non si scrive;
il testo che hai scritto resta, e dove il kit ha cambiato la stessa riga lo strumento lascia il
conflitto. Prima di scrivere verifica, fra l'altro, tre cose, e si ferma (uscita 2) se una manca: ogni repo pulito,
lo stesso profilo dichiarato in tutti (altrimenti dice quale repo dichiara che cosa), e un manifest
che ricostruisce la nascita di ogni repo file per file (altrimenti un valore sbagliato finirebbe nelle
righe nuove del kit). Un function repo del manifest che non è clonato sotto l'umbrella non lo
ferma: lo salta, lo nomina e con `--apply` esce 1, e quel repo lo aggiorna poi chi lo ha clonato,
con lo stesso manifest e lo stesso profilo; una funzione che l'umbrella non ha mai avuto invece lo
ferma, perché quella si apre con `kb:setup`. Non committa e non tocca il forge: i comandi del forge li stampa in
coda. Col manifest ricostruisce l'istanza intera: se anche un solo repo non è nato da
`setup-instance` la rifiuta, e allora tutti i repo si fondono file per file, senza manifest:

```sh
python3 <clone del kit>/scripts/update-instance <umbrella> --status
python3 <clone del kit>/scripts/update-instance <umbrella> --file-by-file --kit "$K" [--profile simple|strict] [--maintainers @chi-unisce,...]
python3 <clone del kit>/scripts/update-instance <umbrella> --file-by-file --kit "$K" [--profile simple|strict] [--maintainers @chi-unisce,...] --apply
```

`--status` dice come è nato ogni repo e quale strada vale, e si lancia prima di scrivere un
manifest, che alla strada file per file non serve. `--file-by-file` legge i repo dal clone
(l'umbrella, e le sottocartelle che sono un repo, che il suo `.gitignore` ignora e che portano un
segno del template: un altro repo clonato lì sotto, o uno che git non legge, lo nomina e non lo tocca), prende come
base il template al commit che il repo nomina, o se non lo nomina la versione più vicina alla
copia, e stampa lo stesso piano con le stesse uscite. Vuole in `--kit` un clone con la storia
intera: con uno superficiale si ferma, e si ferma se un repo è già allineato a un kit più nuovo di
quello installato, quando il clone dato come `--kit` quel commit lo porta. Se non lo porta, il repo
esce «senza un'ancora che la storia del kit abbia»: un'ancora che il clone non conosce può essere
di un kit più nuovo, e prima di applicare si aggiorna il clone. Sotto quell'intestazione una riga `changelog:` dice da
quale kit in poi leggere le voci entrate dopo (quelle manuali le elenca sempre `template-check`): è un limite inferiore, ricavato dai file uguali a una versione del template, e non
un'ancora. Dice fin dove arrivano i file, non che qualcuno abbia letto le voci di prima, quindi se a mano sono stati
portati file da un kit più nuovo si parte più indietro: quelli rimasti indietro possono essere fra i file che la riga dice
di stimare o di non aver confrontato. **Un function repo che cifra `log.md` (l'overlay cifrato) non arriva a `0 divergenze`**: gli
resta la sola riga `manca la riga 'log.md merge=union'`, che la sua variante toglie di proposito e
che non si aggiunge; lì si guarda anche che `git check-attr filter -- log.md log/<una voce>.md`
risponda lo stesso filtro per tutti e due, cioè che la riga che cifra le voci del journal ci sia.
Il comando risponde per il nome che gli si dà, non per ogni voce possibile: lo si lancia sul nome
della voce che si sta per committare.
Se non c'è, lo strumento lo dice con una riga `ATTENZIONE` nel piano di quel repo: o la si scrive
prima del commit, o in `log/` di quel repo non si scrive niente e il journal resta in `log.md`
(il punto sul journal, più sotto). Un'altra `ATTENZIONE`, «da decidere PRIMA di unire», esce sulle due strade dove il
`.gitattributes` di un repo non cifra un nome che per i testi del kit dice un file cifrato, come `*.confidential.*`, o dove git non sa dirlo: o la riga
entra con lo stesso aggiornamento, o finché manca nessun file prende quel nome. Guarda pochi nomi campione, alla radice del repo: un
`.gitattributes` dentro una cartella, che lì spegne il filtro, non lo vede. Un'istanza che non ha scritto niente di suo
qui non arriva byte per byte allo stato di una nuova: le righe nuove del kit portano i segnaposto,
che lo strumento elenca e che si sostituiscono a mano. Due limiti: senza un commit nominato dal repo
un file che avevi tolto apposta torna come un file nuovo del kit, e il piano lo marca; e un function
repo non clonato si riconosce solo dal `.gitignore` dell'umbrella, che lo strumento legge per dire
quali cartelle mancano, o sono un link, fra quelle scritte con la barra finale (`<nome>/`). Un repo coi segni di un function
repo che sta un livello più sotto (`repos/<nome>`), o che è un link, se git lo legge lo strumento lo nomina e non lo aggiorna: si clona nella radice dell'umbrella, col suo nome nel `.gitignore`. I file che un repo cifra lo strumento non li legge: il cambio del kit lì lo
porta a mano chi ha la chiave, dal clone sbloccato, con la ricetta del passo 3. La coda del forge, da sola, la stampa
`python3 <clone del kit>/scripts/update-instance <umbrella> --forge --profile simple`, che non
ricostruisce e non scrive niente: senza manifest prende i nomi dei repo sul forge da `origin` di
ogni clone (dove c'è anche un remoto `upstream` diverso una `Nota` lo dice: se `origin` è un fork, i comandi vanno scritti per il
repo dell'istanza), e legge `CODEOWNERS` dall'indice, quindi vale già dopo `git add`.

**Un giro interrotto dopo `--apply`** (la sessione caduta, lo strumento ucciso, «FERMO A METÀ»). Vale
sulle due strade. I repo restano con file cambiati e non committati, e lo strumento, rilanciato, si
ferma su «non e' pulito». `git status` non basta a dire di chi è un file: una cartella nuova la mostra in
una riga sola, e un file dell'aggiornamento può portare già una correzione a mano. Quindi non si sceglie
che cosa tenere: si mette da parte tutto, si rilancia, e si riporta il lavoro fatto a mano.

1. Si chiede a chi aggiorna se qualcun altro, o un'altra sessione, sta lavorando adesso in quei repo. Se
   sì, si aspetta che abbia finito. Se in un repo `git status` dice che c'è un merge o un rebase aperto, o
   `git -C <repo> diff --cached --name-only` stampa qualcosa, non viene dallo strumento, che non mette niente in
   staging: si chiede di chi è, e si aspetta che lo concluda o lo tolga dallo staging.
2. In ogni repo sporco, compreso l'umbrella (`.`), si mette da parte tutto. I commit già fatti restano, e i file
   che git ignora non si toccano. Fa eccezione un giro che si è fermato mentre scriveva `.gitignore`: vanno da parte
   anche quelli, e il passo 4 li elenca, insieme alle cartelle dei function repo, che restano dove sono:

   ```sh
   git -C <repo> add -A && git -C <repo> stash push -q -m "aggiornamento interrotto"
   ```

3. Si rilanciano il piano e `--apply`. Un repo che quel giro aveva già completato e committato esce «niente
   da cambiare». Un `ostacolo` su un file nuovo in un path che il repo ignora può essere un resto di quel giro:
   si guarda, e se è il testo del kit si toglie a mano. Si va avanti quando
   `--apply` è arrivato in fondo: esce 0, o 1 senza «FERMO A META'».
4. Prima di committare, in ogni repo si cercano i file che erano cambiati e che adesso sono diversi da com'erano. Si fa
   per ciascuno degli stash «aggiornamento interrotto» che `git -C <repo> stash list` elenca, col suo numero al posto di
   `<n>`: se anche la ripresa si è interrotta sono più d'uno, e il lavoro a mano può stare nel più vecchio. Si lancia
   per tutti prima di riportare qualcosa.

   ```sh
   git -C <repo> add -A &&
     git -C <repo> diff --name-only -z --no-renames 'stash@{<n>}^' 'stash@{<n>}' |
     xargs -0 git -C <repo> -c core.quotePath=false --literal-pathspecs diff --cached --no-renames --name-status -R 'stash@{<n>}' --
   ```

   Ogni riga è lavoro fatto a mano, e si riporta. In un repo che cifra, per primo `.gitattributes`. Prima di riportarla
   si guarda se un commit arrivato dopo il passo 2, per esempio con un pull, ha cambiato lo stesso file: lo dice
   `git -C <repo> diff 'stash@{<n>}^' HEAD -- <file>`, se stampa qualcosa. Ciò che stampa è lavoro di un altro e si tiene, e
   si riporta il resto. Si chiede a chi aggiorna prima di rimettere (`A`) o cancellare (`D`) quel file, e quando i due hanno
   cambiato la stessa riga, lo stesso link o un file che non è testo. Si chiede anche per un file che esce da più di uno
   stash, perché il secondo riportato coprirebbe il primo.

   - `A`, un file scritto: `git -C <repo> restore --source='stash@{<n>}' -- <file>` lo rimette com'era, permessi e
     link compresi;
   - `M` o `T`, un file cambiato: `git -C <repo> diff -R 'stash@{<n>}' -- <file>` dice che cosa era diverso, nel
     testo, nel permesso o nel link, e lo si riporta sul testo nuovo;
   - `D`, un file cancellato: si cancella di nuovo.

   Possono non esserlo il file che lo strumento stava scrivendo quando si è fermato e, se nel frattempo il kit è
   stato aggiornato, i file del kit. Finito un repo, `git -C <repo> reset -q` toglie dallo staging ciò che ci ha
   messo il confronto.
5. Quando chi aggiorna conferma che non manca niente, quegli stash si tolgono, dal numero più alto:
   `git -C <repo> stash drop 'stash@{<n>}'`.

**Non si committa per far ripartire lo strumento.** Quel commit dichiara allineato un repo scritto a metà, e
i file rimasti vecchi passano per testo dell'istanza, senza che il piano o `template-check` li nominino
tutti. Se è già successo, si fondono con la ricetta del passo 3, scrivendo `A=<commit>` al posto della
sua riga `A=$(…)`, col commit del kit dell'allineamento di prima, perché da sola prende quello del commit a metà. L'elenco, dal più nuovo, lo dà
`git -C <repo> log --format=%s | grep -oE 'kit \([0-9a-f]{7,40}\)'`: è il primo diverso sotto quello del commit a metà.

**Passando al semplice**, in quest'ordine (ADR 0018 del kit, Decisione 7):

1. lo strumento scrive `.kit-profile` in ogni repo, porta i due `CLAUDE.md` e gli altri file con due
   testi al testo del semplice, e toglie i file del solo rigoroso: dall'umbrella `onboarding.md`,
   `clone-update.md`, le regole `claims.md`, `kit-drift.md`, `nested-repo-writes.md` e
   `review-gate.md`, la skill di blocco e il link `.agents/skills`; dai function repo
   `repo-declarations.md`. Dove ci avevi scritto testo tuo, resta il solo testo tuo, da rileggere;
2. nei `CLAUDE.md` e nel `README.md` togli la sezione che avevi scritto tu per dire come una modifica
   arriva a `main`, e ogni riga che nomina una persona come chi unisce: il blocco «Come si porta una
   modifica a main» del kit le sostituisce. Lo strumento te le mostra;
3. dopo il merge dell'aggiornamento in un repo, il branch personale di lunga durata `u/<username>` si chiude, perché
   accanto a lui la forma per blocco `u/<username>/<slug>` non esiste (git non ammette lo stesso `u/<username>` come
   branch e come prefisso di un altro). Ciascuno chiude il proprio, dal suo clone:

   ```sh
   git -C <repo> fetch --prune origin '+refs/heads/*:refs/remotes/origin/*'
   git -C <repo> switch --no-overwrite-ignore main && git -C <repo> merge --ff-only --no-overwrite-ignore refs/remotes/origin/main
   git -C <repo> merge-base --is-ancestor refs/remotes/origin/u/<username> refs/remotes/origin/main &&
     git -C <repo> push --force-with-lease=u/<username>:"$(git -C <repo> rev-parse refs/remotes/origin/u/<username>)" origin :u/<username>
   git -C <repo> merge-base --is-ancestor refs/heads/u/<username> refs/heads/main && git -C <repo> branch -d u/<username>
   ```

   `origin` è il nome del remoto. Cancellano, dal forge e dal clone, solo un branch che `main` contiene già; se da un lato non
   c'è più, git risponde `Not a valid object name`. Poi `git -C <repo> branch -a` non lo deve elencare. Se lo elenca e un
   comando ha stampato un altro errore, si risolve quello; se il clone è superficiale, prima `git -C <repo> fetch --unshallow`. Se no porta commit che `main` non ha
   (`git -C <repo> log refs/heads/main..refs/heads/u/<username>`, o `refs/remotes/origin/main..refs/remotes/origin/u/<username>`), e prima si uniscono. Dopo un merge `squash` quei
   commit ci sono sempre: col sì di chi possiede il branch lo tolgono questi, solo se unirlo non cambierebbe niente in `main`:

   ```sh
   [ "$(git -C <repo> merge-tree --write-tree refs/remotes/origin/main refs/remotes/origin/u/<username>)" = "$(git -C <repo> rev-parse 'refs/remotes/origin/main^{tree}')" ] &&
     git -C <repo> push --force-with-lease=u/<username>:"$(git -C <repo> rev-parse refs/remotes/origin/u/<username>)" origin :u/<username>
   [ "$(git -C <repo> merge-tree --write-tree refs/heads/main refs/heads/u/<username>)" = "$(git -C <repo> rev-parse 'refs/heads/main^{tree}')" ] &&
     git -C <repo> branch -D u/<username>
   ```

   `merge-tree --write-tree` vuole git 2.38 o più nuovo: con uno più vecchio non cancellano niente;
4. sul forge il workflow dei controlli arriva coi file; dopo il merge di questo aggiornamento, e non
   prima (un ruleset che chiede un controllo che `main` ancora non ha fermerebbe la PR
   dell'aggiornamento stesso), la policy degli eventi di Actions su ogni repo pubblico, la
   cancellazione del branch, e il ruleset **dove il piano lo regge**, con `.github/CODEOWNERS` per la
   classe protetta (la chiave `maintainers` del manifest, o `--maintainers` sulla strada file per
   file). Lo strumento stampa i comandi. **Il ruleset di un repo si applica solo dopo aver visto verde
   il controllo «kit: controlli» sull'ultimo commit del suo `main`**: lo rende obbligatorio, e
   applicato su un `main` rosso ferma da quel momento ogni PR che non corregge quel rosso. Si legge il controllo per nome
   (`gh api 'repos/<org>/<repo>/commits/main/check-runs?check_name=kit:%20controlli'`, col filtro che
   lo strumento stampa), che è ciò che il ruleset chiede, e non l'esito della run; `null`
   vuol dire che il controllo sta ancora girando, e una risposta vuota che non ha ancora girato: in
   nessuno dei due casi è verde, e si aspetta;
5. per ogni repo si **misura** in quale dei due casi è, e si dice: **protetto** se è pubblico, o privato
   su un piano che applica il ruleset, e il ruleset è stato accettato
   (`gh api repos/<org>/<repo>/rules/branches/main`, col filtro che lo strumento stampa, dice che una PR
   è obbligatoria, che lo è la review dei code owner e che è richiesto il controllo «kit: controlli»: non
   bastano i tipi delle regole, perché un ruleset che c'era già può chiedere una PR e un altro controllo);
   **consultivo** in ogni altro caso: privato sul piano gratuito (il forge
   risponde 403), piano non misurato (il campo `plan` arriva solo a chi è owner), ruleset rifiutato. In
   un repo consultivo i controlli segnalano e non fermano, e la classe protetta è una regola scritta
   nel `CLAUDE.md`: nessuno strumento ferma una PR che la tocca, la ferma chi unisce. E anche un repo
   protetto ferma chi **non** è code owner, e solo dove il repo ha `.github/CODEOWNERS` col blocco della
   classe protetta (senza, la review dei code owner non scatta): con un code owner solo, una PR aperta da lui, o dal suo
   agente nella chat, che agisce col suo account, si unisce senza review, e lì la ferma solo la regola;
6. gli hook attivati e il guard su `main` dei cloni che li hanno possono restare;
7. se la chat scrive, chi è Owner dell'org claude.ai, o chi usa un account individuale, la configura come dice la
   sezione «La chat di claude.ai» di `templates/org-annex/README.md`. Dall'umbrella, dalla chat, non si scrive;
8. il journal: le voci nuove vanno in `log/`, una per file, e `log.md` resta con quelle di prima,
   senza niente da spostare; un `triage.json` che dichiara `"journal": "log.md"` per un function repo
   si porta a `"log/"`, o triage e cura continuano a scrivere in `log.md`; nel suo `agent_writable`, se
   c'è, entra `log/` ed esce `log.md`, che non riceve più voci. Un function repo che cifra `log.md` (la
   variante a overlay cifrato) aggiunge al suo `.gitattributes` la riga che cifra le voci, `log/*.md`,
   che lo strumento propone, e da un clone sbloccato la regola in testa a `log.md`, che lo strumento non
   legge; finché la riga non c'è, la voce di journal va in coda a `log.md`, che è cifrato. Le due cose si combinano repo
   per repo: un repo che non cifra passa subito a `log/`, in `triage.json` e in `agent_writable`; uno
   che cifra passa a `"journal": "log/"` solo nel commit che porta quella riga, e fino ad
   allora il suo `agent_writable` non cambia; poi ne esce `log.md`, se c'è, e `log/` non ci entra, perché i
   file cifrati li scrive chi ha la chiave;
9. nei repo che cifrano, i file sotto un pattern cifrato restano scritti da chi ha la chiave, dal clone
   sbloccato. Una chiave nuova si concede con `git-crypt add-gpg-user -n`, poi branch e PR che unisce un
   maintainer, perché senza `-n` git-crypt fa un commit su `main` che il ruleset rifiuta; chi ha già
   concesso chiavi controlla `.git-crypt/keys/` contro la tabella delle chiavi dell'access matrix;
10. il branch del job di ingestion, se c'è, lo unisce una persona: il kit non spedisce un passo che lo
    unisca da solo, e dove l'istanza l'ha aggiunto valgono le tre condizioni di `docs/hosting.md`.

**Restando rigoroso** cambia solo che arriva il workflow dei controlli sul forge, e su un repo
pubblico serve la policy degli eventi, e il journal passa a `log/` come al punto 8 qui sopra, che vale
nei due profili: il resto è un aggiornamento come gli altri, e sui cloni
`clone-update.md` dell'umbrella. Nel semplice quel file non c'è: dopo il pull non c'è niente da
eseguire sul clone, e i controlli girano sul forge.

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
