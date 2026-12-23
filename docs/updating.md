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
   clonati sotto di lei, e che non è un umbrella di un'org rigoroso a cui mancano `onboarding.md` e
   `clone-update.md` è che nessuno di loro risponde «org-annex/function-repo» (un umbrella del profilo
   semplice quei due file non li riceve, e lo strumento lo riconosce da `.kit-profile`); allora la si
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

   **Per un'istanza di org nata da `setup-instance` la fusione la fa `scripts/update-instance`**, su
   tutti i file e tutti i repo insieme (la sezione «Il profilo d'uso di un'istanza di org» più sotto):
   la ricetta che segue resta il gesto per una kb personale e per un repo che lo strumento rifiuta.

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
5. Se il repo ha un workflow a branch: nel profilo rigoroso passa dal gate prima di mergiare
   (`docs/gate.md`); nel semplice da una PR, che un maintainer unisce perché un aggiornamento tocca
   la classe protetta (`CLAUDE.md`, `.claude/`, `hooks/`, `.github/`). Il profilo che conta è quello
   che l'istanza ha **all'inizio del giro**, letto da `main`: il passaggio dal rigoroso al semplice
   passa ancora dal gate, anche se sul branch `.kit-profile` dice già semplice.
6. Se la chat di claude.ai è già configurata, il rilascio nuovo ci arriva con un gesto a parte, a ogni aggiornamento e in tutti e
   due i profili. In un'org l'Owner preme «Re-sync» sul catalogo dei plugin, in «Marketplaces» (se il catalogo
   fissa uno `sha`, prima lo si alza con una PR); su un account individuale chi lo
   usa aggiorna il plugin, salvo che abbia acceso l'aggiornamento automatico. Il dettaglio sta nel punto 1 della sezione «La chat di
   claude.ai» di `templates/org-annex/README.md`. Senza, la chat resta alle skill di prima e niente lo segnala.

I passi 2 e 4 sono deterministici e gratuiti: falli anche quando pensi di non aver toccato
niente, perché è così che ci si accorge di aver toccato qualcosa.

## Il profilo d'uso di un'istanza di org

Il kit ha due profili d'uso. Nel **semplice**, il default, chi contribuisce chiede a Claude, da
Claude Code o dalla chat, e la modifica arriva a `main` con una PR che si unisce quando i controlli
sul forge sono verdi, salvo i file che unisce un maintainer. Nel **rigoroso** restano gli hook
attivati su ogni clone, il guard su `main`, il review gate e l'onboarding completo. Ogni repo lo
dichiara in `.kit-profile` (`profile: simple` o `profile: strict`), e il valore è lo stesso in tutti
i repo dell'istanza.

**Un'istanza nata prima dei profili è rigorosa e non dichiara niente, e al primo aggiornamento passa
al semplice, salvo che dichiari il rigoroso.** Se vuoi restare rigoroso, scrivi `profile: strict` in
`.kit-profile` di ogni repo prima di aggiornare. Che cosa cambia nei due casi lo stampa

```sh
python3 <clone del kit>/scripts/update-instance --explain
```

e la skill `kb:update` te lo mostra e ti chiede quale scegli prima di toccare qualunque file: senza
una risposta non scrive niente.

**Il passaggio lo esegue `scripts/update-instance`**, per un'istanza nata da `setup-instance`:

```sh
python3 <clone del kit>/scripts/update-instance <manifest.json> <umbrella> --kit "$K" [--profile simple|strict]
python3 <clone del kit>/scripts/update-instance <manifest.json> <umbrella> --kit "$K" [--profile simple|strict] --apply
```

con `K` il clone con la storia del passo 3 e il manifest con cui l'istanza è nata (le chiavi le
documenta `setup-instance` in testa al proprio file). Ricostruisce l'istanza com'era quando il kit
l'ha toccata l'ultima volta e come nascerebbe oggi nel profilo scelto, e applica alla tua copia la
differenza fra le due, file per file, con la fusione a tre vie del passo 3: è l'algoritmo di
`copier update`. Un'istanza in cui non hai scritto niente arriva così allo stesso stato di una nuova;
il testo che hai scritto resta, e dove il kit ha cambiato la stessa riga lo strumento lascia il
conflitto. Prima di scrivere verifica, fra l'altro, tre cose, e si ferma (uscita 2) se una manca: ogni repo pulito,
lo stesso profilo dichiarato in tutti (altrimenti dice quale repo dichiara che cosa), e un manifest
che ricostruisce la nascita di ogni repo file per file (altrimenti un valore sbagliato finirebbe nelle
righe nuove del kit). Vuole clonati sotto l'umbrella tutti i function repo del manifest. Non
committa e non tocca il forge: i comandi del forge li stampa in coda. Lavora sull'istanza intera:
se anche un solo repo non è nato da `setup-instance` la rifiuta, e allora tutti i repo si fondono
file per file con la ricetta del passo 3. I comandi del forge, in quel caso, li stampa
`python3 <kit>/scripts/update-instance <manifest> <umbrella> --forge --profile simple`, che non
ricostruisce e non scrive niente.

**Passando al semplice**, in quest'ordine (ADR 0018 del kit, Decisione 7):

1. lo strumento scrive `.kit-profile` in ogni repo, porta i due `CLAUDE.md` e gli altri file con due
   testi al testo del semplice, e toglie i file del solo rigoroso: dall'umbrella `onboarding.md`,
   `clone-update.md`, le regole `claims.md`, `kit-drift.md`, `nested-repo-writes.md` e
   `review-gate.md`, la skill di blocco e il link `.agents/skills`; dai function repo
   `repo-declarations.md`. Dove ci avevi scritto testo tuo, resta il solo testo tuo, da rileggere;
2. i branch personali di lunga durata `u/<username>` si uniscono o si chiudono, perché accanto a loro
   la forma per blocco `u/<username>/<slug>` non esiste (git non ammette lo stesso
   `u/<username>` come branch e come prefisso di un altro);
3. nei `CLAUDE.md` e nel `README.md` togli la sezione che avevi scritto tu per dire come una modifica
   arriva a `main`, e ogni riga che nomina una persona come chi unisce: il blocco «Come si porta una
   modifica a main» del kit le sostituisce. Lo strumento te le mostra;
4. sul forge il workflow dei controlli arriva coi file; dopo il merge di questo aggiornamento, e non
   prima (un ruleset che chiede un controllo che `main` ancora non ha fermerebbe la PR
   dell'aggiornamento stesso), la policy degli eventi di Actions su ogni repo pubblico, la
   cancellazione del branch, e il ruleset **dove il piano lo regge**, con `.github/CODEOWNERS` per la
   classe protetta (la chiave `maintainers` del manifest). Lo strumento stampa i comandi;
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
   si porta a `"log/"`, e il suo `agent_writable`, se c'è, prende `log/`, o triage e cura continuano a
   scrivere in `log.md`. Un function repo che cifra `log.md` (la variante a overlay cifrato)
   aggiunge al suo `.gitattributes` la riga che cifra le voci, `log/*.md`, che lo strumento propone,
   e da un clone sbloccato la regola in testa a `log.md`, che lo strumento non legge; finché la riga
   non c'è, la voce di journal va in coda a `log.md`, che è cifrato;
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
