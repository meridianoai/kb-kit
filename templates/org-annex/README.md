# Template org-annex — istanziare un company-brain per una nuova org

> Questo README resta nel kit: è la guida di istanziazione, non un file che viaggia
> dentro l'istanza. Solo i file elencati nei passi vengono copiati.

Scheletro del company-brain di un'org (azienda, community, brand), estratto da
un'istanza reale validata sul campo (pilota 2026-07: 3 ingest a freddo + review gate).
Architettura: ADR 0001 (tre strati) + ADR 0002 (distribuzione multi-persona).

Struttura: un repo **umbrella "handbook"** condiviso con tutti gli onboardati (zero
segreti) + un repo per **funzione**, ciascuno self-contained (contenuto + harness +
credenziali), con git-crypt per-repo, acceso in un secondo stadio (passo 4).

## Quante case servono, e come si decide

Il passo 1 chiede di creare `kb-meta` più un repo per ogni funzione iniziale, e non dice quante
siano. Senza un criterio ogni istanza lo ri-deriva da capo, e sbaglia in un modo che nessuno
strumento segnala: un repo di troppo è un muro nel grafo, uno di meno è un perimetro che mente.

**Il vincolo che rende la domanda non ovvia è di questo kit, e non compare in nessun framework
di processo.** L'overlay è **per function repo**, e i riferimenti fra repo sono seam espliciti
`repo + path` che si seguono a mano: **ogni repo è un muro nel grafo**, un punto dove
l'indicizzazione si ferma e chi legge salta a mano. Un'istanza che ragioni solo con un framework
di processo — APQC, Porter, una capability map — **sovra-partiziona per costruzione**, perché
quei framework di grafi non parlano e sono scritti per organizzazioni che quelle funzioni le
hanno come cose distinte. Tredici categorie applicate a un'azienda di tre persone producono
confini che esistono nel framework e non nell'azienda.

**Il numero giusto di repo è il minimo che soddisfa tre condizioni**, e non uno per categoria. Le
tre sono le sole per cui valga la pena **esaminare** un repo nuovo: un **proprietario** diverso,
un'**audience** diversa, un **regime** diverso (altra soglia di sensibilità, consegna separata). Se
non ne cambia nessuna la domanda non si pone: la casa è una **cartella** dentro un repo che esiste
già, costa zero e non spezza il grafo. Quale delle tre **obblighi** ad aprirlo lo dice il capoverso
qui sotto, ed è la riga che decide.

**Le tre non sono simmetriche, ed è la riga che decide.** Proprietario e regime li regge anche
una cartella: chi mantiene una sottocartella lo si dichiara, e un pattern di `.gitattributes`
cifra un path, non un repo. L'audience no, perché **git concede il clone per repo**: due materiali
in chiaro che devono essere visti da due insiemi di persone diversi non possono stare nello stesso
repo, qualunque cosa dica la loro collocazione dentro di esso. Per i soli segreti una named key
basta (passo 6), perché si dà ad alcune persone dentro lo stesso repo. Quindi **l'audience è l'unica delle tre
che obbliga ad aprire un repo**; le altre due sono ragioni per valutarlo, non per farlo.

**Il volume non è fra le tre**, ed è la trappola in cui cade per prima l'analisi che si mette a
contare i file. Un materiale voluminoso può essere lo specchio di un sistema che ha già il suo
record altrove, e allora non giustifica niente perché non deve nemmeno entrare: la domanda su
cosa non entra affatto la porta il blocco «Ingresso di materiale» di `.claude/rules/intake.md`
del function repo.

**Il framework serve come vocabolario, non come unità di partizione.** Ancorare i nomi a uno
standard ha due vantaggi reali: un confine contestato si discute contro un riferimento invece che
contro un'opinione, e chi arriva riconosce le categorie senza che gliele spieghino. Quello che non
fa è dire quante case aprire.

**Due domande, in quest'ordine, quando due funzioni restano candidate.**

1. *Quale funzione smette di funzionare se questo materiale sparisce?* Se la risposta è «nessuna,
   ma sarebbe un peccato», è contesto e non materiale di quella funzione.
2. *Nessuna risponde?* Ci si ferma e si apre una decisione, non si deposita «intanto» nel repo
   più vicino. Un file entrato nel repo sbagliato resta nella history di quel repo, e l'unica
   uscita è ricrearlo altrove lasciando l'originale dov'era.

Sono le stesse due che il blocco `## Perimetro` del `CLAUDE.md` di function repo spedisce a ogni
istanza. **Il perimetro va dichiarato lì e non solo nell'handbook dell'org**, e la ragione è
meccanica: il reviewer del review gate ha davanti quel file, quindi è l'unico posto in cui una
riga di perimetro diventa citabile.

### Il nome di una funzione si prova contro due vocabolari

Quello del **mestiere** e quello del **dominio dell'istanza**, e il secondo può bocciare il
candidato migliore del primo. Un default spedito senza questa avvertenza fa adottare il nome
sbagliato proprio alle istanze il cui dominio collide, cioè quelle che se ne accorgeranno più
tardi.

Il caso misurato sta sulla categoria commerciale, e quello che vale non è il nome scelto: è il
**modo** in cui i due candidati migliori sono caduti.

- **`commercial` è caduto per una collisione esterna.** Ha la provenienza migliore sulla carta —
  il *Chief Commercial Officer* unifica sales, marketing, pricing e business development — ma
  nell'ambito in cui una SaaS vende, «Commercial» indica un **segmento di mercato**: l'handbook
  pubblico di GitLab definisce *Commercial Sales* come la vendita per mid-market e SMB,
  contrapposta a *Enterprise*. Un repo così chiamato si legge come «il team che vende alle PMI».
- **`field` è caduto per una collisione interna**, ed è il caso più istruttivo perché aveva la
  provenienza **migliore di tutte**: è l'ombrello con cui lo stesso handbook tiene insieme
  Enterprise Sales, Commercial Sales, Customer Success, Channel Partners, Alliances e Field
  Operations. È inutilizzabile in un'istanza il cui prodotto è la gestione di interventi **sul
  campo**, dove quella parola è già vocabolario di dominio.

**Le due provenienze, con la fonte e la data**, perché è quello che questa sezione chiede a
chiunque proponga un nome: <https://handbook.gitlab.com/handbook/sales/commercial/> per il primo,
<https://handbook.gitlab.com/handbook/sales/> per il secondo, entrambe consultate il 2026-08-25.
Una provenienza scritta come «l'handbook di una nota azienda» non è verificabile, quindi non è
una provenienza: è un'opinione con un testimone.

**La collisione interna si misura contro il corpus, e prima del documento che la discute.** Ogni
affermazione del tipo «questo nome non compare» diventa falsa nel momento in cui la si scrive:
va dichiarata insieme al corpus su cui è stata fatta e al momento in cui è stata fatta.

### Il set di default, e perché oggi ha una voce sola

Un set di default è un **default**, non la struttura giusta per tutti: si adotta finché le tre
condizioni non dicono altro, e ogni voce porta la provenienza del proprio nome, così chi la
contesta discute contro un riferimento.

| categoria | nome di default | provenienza |
|---|---|---|
| commerciale (vendita, marketing, pricing, partnership) | `gtm` | *go-to-market*, termine di mestiere diffuso; scelto dopo che `commercial` e `field` sono caduti per collisione |

**La voce è una sola apposta.** Le altre non sono state misurate da nessuna istanza, e un elenco
scritto a tavolino sarebbe l'unica parte di questo kit che nessuno può smentire: quando
un'istanza chiude la scelta di un nome con le sue alternative scartate, quella voce entra qui con
la sua provenienza. Gli esempi del passo 1 (`marketing`, `brand`, `admin`) restano esempi, non
default: non hanno avuto quel giro.

**Il difetto residuo di `gtm`, dichiarato invece che taciuto**: è un acronimo, quindi non porta
con sé la propria definizione, che è ciò che una convenzione di naming di solito chiede. Si
paga una volta, nella prima riga del `README.md` di quel repo. E in una lettura larga
«go-to-market» comprende anche il prodotto, quindi il **Perimetro** di quel repo deve dire
esplicitamente che il prodotto non è suo.

**La condizione che fa crescere il set, e va letta prima di copiarlo.** Quante funzioni servano
dipende dallo **stadio** dell'org, non dalla sua dimensione: con **un prodotto solo** la strategia
di prodotto è la strategia dell'azienda e la discovery di prodotto è la discovery che conta,
quindi un repo a parte per la strategia non ha oggetto. **Con due oggetti da far crescere quella
conclusione cade**, e il repo che prima non aveva oggetto ce l'ha. È la condizione da rileggere
quando l'org cambia stadio: senza, la domanda torna ogni sei mesi e ogni volta si risponde da
capo.

## Passi di istanziazione

0. **Invoca la skill `kb:setup`**, che il kit spedisce accanto alle altre sette ed è
   l'unica cosa installata nel momento in cui si istanzia: niente di quello che segue esiste
   ancora. La skill fa le domande (quanti repo, con quali nomi, con quale perimetro), scrive
   un manifest che leggi e confermi, e passa la parte meccanica a `scripts/setup-instance`,
   che costruisce tutto in locale, committa nell'ordine giusto, esegue i sei strumenti e
   **si ferma prima del forge**. Lo strumento vuole un **clone git** del kit, perché chiede
   a git quali file il template spedisce, e la copia che una sessione carica dal plugin non lo
   è: lanciato da lì esce 3 dicendo `NON HO GUARDATO`. La skill passa allo strumento con
   `--kit` il clone che il plugin tiene già sul disco, quello della marketplace
   (`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`). Dal plugin la
   skill compare come `kb:setup`; coi link per-utente del clone diretto, su Claude Code, si invoca col nome del link, `/kb-setup`. I passi qui sotto
   restano la specifica di quello che la skill fa, e il modo di farlo a mano se la skill non
   parte; chi li esegue a mano accanto a
   una skill che non sa di avere fa il lavoro due volte, ed è il modo in cui una skill
   installata resta inerte.
1. Crea la GitHub org (o namespace) e i repo remoti: `kb-meta` + `kb-<function>` per
   ogni funzione iniziale. **Quante siano lo decide la sezione «Quante case servono» qui
   sopra**, non un elenco di esempio: `marketing`, `brand`, `admin` sono esempi e non default.

   **Prima di scegliere il nome, interroga il forge.** Lo slug dell'organizzazione può
   essere già di qualcun altro, ed è successo: su un'istanziazione reale lo slug scelto
   apparteneva a un'altra azienda, e il nome vero è finito diverso dallo slug usato per
   cartelle, skill e titoli. Da quel momento `<org>` (lo slug) e `<github-org>` (il nome sul
   forge) sono **due valori**, e lo sono fin dall'inizio anche quando coincidono: chi li
   scrive l'uno per l'altro lo scopre alla prima istanza in cui divergono. Lo slug va negli
   identificatori (`<org>-block`, `~/.gitconfig-<org>`), il nome sul forge nei titoli
   `<org>/kb-…` (è il nome del repo) e nei comandi `gh`, e in prosa va il nome per esteso
   dell'organizzazione: è così che la skill li sostituisce.

   ```sh
   gh api users/<slug> --jq '"\(.login) \(.type)"'   # 404 = libero; altrimenti chi lo ha
   ```

   Non `gh api orgs/<slug>`: lo spazio dei nomi del forge è uno solo per utenti e
   organizzazioni, e quella forma risponde 404 anche su uno slug occupato da un **utente**
   (misurato). `users/` risponde per entrambi, e `.login` restituisce la grafia esatta.

   **Due ordini possibili, e il secondo è quello che la skill esegue.** Remoto-prima: crea
   l'org e i repo sul forge, poi clona (passo 2) e copia i template (passo 3). Locale-prima:
   costruisci tutto in locale, `git init`, i primi commit, gli strumenti a zero, e **solo
   allora**, da ogni repo, i comandi del forge. Nel profilo semplice:

   ```sh
   gh repo create <github-org>/<repo> --private --source=. --remote=origin
   git push -u origin main
   gh repo edit <github-org>/<repo> --delete-branch-on-merge
   ```

   Nel rigoroso:

   ```sh
   gh repo create <github-org>/<repo> --private --source=. --remote=origin
   REVIEW_GATE_OK=1 git push -u origin main
   ```

   Il primo crea il remoto e imposta `origin`; il secondo è la prima spinta di `main`. **Nel
   profilo semplice** la spinta non porta il bypass, perché su `main` non c'è guard e dopo ci si
   arriva da una PR; e il terzo fa cancellare al forge il branch di ogni PR unita, perché i branch
   `u/<username>/<slug>` dalla chat non si cancellano.
   **Nel rigoroso** la spinta porta il bypass dichiarato perché il guard su `main` (lo installa
   `setup-instance`, e nella strada a mano il passo di `onboarding.md` che installa il guard) la
   rifiuta, anche su un remoto dove `main` non esiste ancora:
   `blocked: push senza review-gate su refs/heads/main.` Da lì in poi `main` si aggiorna dal
   review gate, salvo i bypass che il kit dichiara caso per caso, come quello che
   `docs/onboarding-owner.md` prescrive dopo `git-crypt add-gpg-user`. Il primo comando non
   porta `--push` perché nel rigoroso la spinta che farebbe passa dallo stesso guard, e nei due
   profili perché le variabili dei controlli sul forge, dove servono, si impostano prima della
   spinta. Questo ordine mette
   tutta la parte fragile prima di qualunque cosa irreversibile sul forge.

   **Per una prova a secco** non serve creare niente di reale: un repository nudo per repo,
   in una directory temporanea, fa da remote al posto del primo comando:

   ```sh
   git init --bare -b main <directory>/<github-org>/<repo>.git
   git remote add origin <directory>/<github-org>/<repo>.git
   ```

   Così il resto della guida vale identico, salvo i comandi `gh` che parlano col forge, come
   quelli delle label qui sotto: in una prova a secco non si eseguono. Due parti del percorso
   non sono un dettaglio. Il `-b main`: senza, su un git che non ha `init.defaultBranch`
   configurato, il nudo nasce puntando a `master`, e chi lo clona riceve un clone senza file.
   E la cartella `<github-org>/`: per aggiungere un function repo,
   `setup-instance --add-function` confronta il nome dell'org sul forge con il percorso di
   `origin` dell'umbrella, ed esce 2 se non lo trova. È il modo di esercitare l'istanziazione
   prima di farla sul serio.

   **Crea le quattro label di stato su ogni repo** appena i repo esistono sul forge (nel
   percorso locale-prima, subito dopo i comandi del forge), e non dopo aver onboardato qualcuno.
   Le label **non si propagano fra repo**: ognuno ha le sue, e un repo nuovo nasce senza.
   Nel rigoroso l'`onboarding.md` che l'istanza materializza copiando `umbrella/` le nomina nella
   sezione «Il tracker delle issue è il canale fra sessioni», e nel semplice le spiega la sezione
   «Il tracker delle issue» del `README.md` dell'umbrella: tutti e due ci appoggiano sopra la
   convenzione del canale, quindi senza questo passo l'istanza nasce con un documento che manda chi
   arriva a cercare quattro label che nessuno ha mai creato. **Non lo segnala nessuno strumento**:
   `template-check` confronta file e non interroga il forge.

   ```sh
   for r in <github-org>/<repo>...; do
     gh label create needs-answer     -R "$r" -f -d "aspetta una risposta da chi è assegnato"
     gh label create needs-decision   -R "$r" -f -d "aspetta una decisione, e non è di chi l'ha aperta"
     gh label create blocked-upstream -R "$r" -f -d "aspetta qualcosa che deve muoversi fuori da qui"
     gh label create blocking         -R "$r" -f -d "aspetta una risposta, e intanto un lavoro è fermo"
   done
   ```

   **E dopo, la verifica**, che `-f` non fa per te: il comando non dice se ha creato o
   aggiornato, e il forge aggiunge a ogni repo nuovo delle label sue, quindi si filtra sui
   quattro nomi. Deve stampare `4` per ogni repo:

   ```sh
   gh label list -R <github-org>/<repo> --limit 100 --json name --jq '[.[].name | select(. == "needs-answer" or . == "needs-decision" or . == "blocked-upstream" or . == "blocking")] | length'
   ```

   Su un nodo che ha un controllo sul canale `gh` (un hook che scansiona il corpo prima di
   inviare) il ciclo `for` può non passare, perché una variabile dentro `-R` non è leggibile
   come `<github-org>/<repo>` da chi controlla: un comando per riga, uno per repo, passa, ed è la
   forma in cui la skill li stampa.

   `-f` crea se la label manca e la aggiorna se c'è, quindi il comando si rilancia
   sull'elenco intero senza sapere quali repo sono già a posto. **Qui va bene proprio
   perché i repo sono appena nati**: su un'org che le quattro label ce le ha già, e che si
   è scritta glosse proprie, lo stesso `-f` gliele sovrascrive. Non è un comando da
   rilanciare per abitudine su un'istanza in esercizio.

   **Il significato delle quattro sta in quella sezione e non si ricopia qui** (nel rigoroso quella di `onboarding.md`, che è la più lunga): quello è il documento che legge chi le usa,
   questo è il posto in cui si esegue il comando. **Leggila anche tu**, perché due delle cose
   che dice diventano azioni tue e non sue: che l'asse dell'input è **aperto** (un valore nuovo
   si crea su tutti i repo insieme, ed è un comando che sai lanciare solo tu), e che la
   descrizione di `blocking` qui sopra vale un riallineamento — non dovuto, e in ogni caso
   `gh label edit blocking -R <github-org>/<repo> --description '...'`, che tocca quella e nessun'altra.

   **Se un repo dell'istanza vive senza tracker, il ripiego lo dichiari tu.** Nel rigoroso
   `onboarding.md` dice a chi arriva di chiedertelo, e finché non l'hai scritto da qualche parte quella
   domanda non ha una risposta. Scrivila nell'handbook, dove l'istanza dichiara i propri
   canali: dove si registrano le decisioni di quel repo, e chi le rilegge. Il kit non ha un
   default da proporre, ed è una scelta dell'org e non una convenzione che uno strumento
   possa verificare.
   **I controlli sul forge non chiedono niente**, se il kit lo prendi dal repository di
   distribuzione. Ogni repo porta `.github/workflows/kit-checks.yml`, che su ogni PR verso `main` (su un
   repo pubblico solo con la policy che la coda stampa, al passo 4) e dopo ogni push su `main`, tranne quelli fatti col `GITHUB_TOKEN` di un altro workflow, fa, senza modello, i controlli che gli hook fanno su un clone, per chi
   scrive dalla chat, dall'API o dal sito e non passa da nessun hook: il privacy guard sull'albero,
   gli audit, il controllo dei file riservati entrati in chiaro (`crypt-audit`: sotto un pattern cifrato, col livello
   nel nome e nessun pattern che li cifri, o in un'area dichiarata `kit-sensitive`; rileva e
   non previene: il blob è già nella storia del branch), la ricerca delle credenziali in chiaro (`secret-audit`, che le trova
   quando sono già sul forge), le impostazioni personali di Claude Code di qualcuno entrate in git, i binari aggiunti a un repo che dichiara i suoi archivi, e
   `template-check`, che al massimo avvisa. **Su un repo privato un giro costa un minuto di
   Actions, e una modifica di solito due**, circa 0,012 dollari; su uno pubblico niente (`docs/hosting.md` del kit, «Quanto costano i
   controlli sul forge»). Gli strumenti li prende da un clone del kit, e il file è uguale in ogni
   istanza: di default il repository di distribuzione, pubblico, dal suo branch principale, senza
   nessuna credenziale. **Solo chi tiene un kit altrove**, per esempio una copia privata, lo dichiara
   con due variabili del repository, e con un segreto se quel repository è privato:

   ```sh
   gh variable set KB_KIT_REPO -R <github-org>/<repo> --body <owner>/<repository del kit>
   gh variable set KB_KIT_REF  -R <github-org>/<repo> --body <tag, branch o commit del kit>
   gh secret set KB_KIT_TOKEN  -R <github-org>/<repo>     # solo per un kit privato
   ```

   Si impostano fra `gh repo create` e la prima spinta, che fa già partire il workflow. Un kit
   privato senza il segreto esce rosso, con un messaggio che lo nomina: è voluto, perché un
   controllo che non ha preso gli strumenti non ha guardato niente. Il segreto vale solo insieme a `KB_KIT_REPO`, e lo legge
   solo il job che clona il kit, che non vede i file della PR; quel job costa un minuto in più a giro. Che cosa vale il
   controllo dipende dal piano del forge: sul piano gratuito segnala e non ferma il merge; con un
   ruleset che lo rende obbligatorio, ferma il merge solo se anche `.github/` è protetta dalla
   review di chi mantiene l'istanza, perché una PR può aggiungere un workflow suo che registra un
   check con lo stesso nome.

   **Nel semplice, con GitHub Team o con repo pubblici, il ruleset su `main`**, che rende
   obbligatori la PR, «kit: controlli» verde e la review dei code owner. Il kit l'ha provato su un
   repo pubblico: il forge accetta il corpo, una PR fuori dalla classe protetta si unisce col solo
   controllo verde, una PR sulla classe aperta da chi non è code owner resta ferma anche per un admin;
   su GitHub Team con repo privati non è provato. `setup-instance` lo stampa
   per ogni repo, e scrive `.github/CODEOWNERS` se il manifest porta `maintainers`, i nomi sul forge
   di chi unisce la classe protetta: senza quel file il ruleset non protegge `.github/`, e una PR
   può registrare un check col nome di quello richiesto. Provato con un code owner solo: la review
   ferma chi non è fra quei nomi, e una PR aperta da lui si è unita senza review; con più nomi non è
   provato se la PR di un maintainer chieda la review di un altro, e dove non la chiede la ferma solo
   la regola del `CLAUDE.md`. Su un repo pubblico serve anche la policy
   degli eventi di Actions che la coda stampa prima della spinta: dal 2 dicembre 2026 GitHub blocca
   per default `pull_request_target`, l'evento con cui il workflow gira sulle PR, e senza la policy
   nessuna PR riceve i controlli. Sul piano gratuito con repo privati il forge risponde
   `403`, e i controlli restano consultivi. Nel rigoroso questo ruleset non si mette, perché chiede la
   PR e il gate spinge `main` da un clone: la protezione di `main` del rigoroso è quella che la
   coda del suo profilo dice di tentare.

2. Clona in locale: prima `kb-meta` (umbrella), poi ogni `kb-<function>` DENTRO
   l'umbrella (cloni annidati gitignored, NON submodule), con il nome della funzione come
   cartella: `git clone <url di kb-<function>> <function>`. Il `.gitignore` dell'umbrella
   esclude quel nome, e senza l'ultimo argomento git clona in `kb-<function>/`, che resta
   fuori. Nel percorso locale-prima questo
   passo non c'è: i repo nascono già in locale, annidati nello stesso modo, e il remoto
   arriva alla fine.
3. Copia i template: `umbrella/` dentro il clone di `kb-meta`, `function-repo/` dentro
   ogni function repo. L'umbrella porta anche `company-profile.md` (da rinominare
   `community-profile.md` per una community) e, nel profilo rigoroso, i **due documenti
   derivati**: **`onboarding.md`**, che è la procedura lato collaboratore, e
   **`clone-update.md`**, che è cosa fare su un clone che esiste già quando il repo a monte è
   cambiato. Viaggiano dentro l'istanza per lo stesso motivo: né chi viene onboardato né chi
   aggiorna un clone ha questo kit. Il function repo porta il suo `README.md`, controparte
   umana del `CLAUDE.md`.

   **Nel profilo semplice alcuni file non si copiano**, perché sono procedure e regole del
   rigoroso e rimandano a sezioni che il `CLAUDE.md` del semplice non porta: dall'umbrella
   `onboarding.md`, `clone-update.md`, le quattro regole di `.claude/rules/` (`claims.md`,
   `kit-drift.md`, `nested-repo-writes.md`, `review-gate.md`), la skill
   `.claude/skills/org-block/` e il link `.agents/skills`; dal function repo
   `.claude/rules/repo-declarations.md`. L'elenco vivo è `SOLO_NEL_PROFILO` in
   `scripts/template-check`, che in un repo semplice li dice `DIVERGE` se ci sono. Chi entra in
   un'istanza semplice trova i suoi tre passi nella sezione «Onboarding» del `README.md`
   dell'umbrella. Poi:
   - **Due specie di placeholder, e vanno distinte prima di toccarli.** Quelli che
     sostituisci tu all'istanziazione (`<org>`, `<github-org>`, `<function>`, `<domain>`,
     `<primary-node>` nel solo rigoroso, `<path-umbrella>`, `<owner>`, `<content-owner>`, `<ruolo>`,
     `<servizi>`, `<YYYY-MM-DD>`)
     e quelli che **devono restare**, perché sono del lettore e li riempie lui quando
     esegue: `<tuo-github-username>`, `<id>` nei comandi gpg, `<Nome Cognome>`, `<la tua
     email dell'org>`, `<FPR>`, `<persona>`, `<repo>`. Sostituire i secondi produce un
     documento che dice a tutti di usare i dati di uno.
   - Sostituisci TUTTI i placeholder della prima specie: `<org>`, `<github-org>`, `<function>` (e
     `<function-1>`/`<function-2>` nell'access-matrix: una colonna per function repo),
     `<domain>` (una voce per ogni cartella di dominio), `<primary-node>` e `<nodi mirror>` (che porta
     solo il `CLAUDE.md` del rigoroso),
     `<path-umbrella>`, `<owner>`, `<content-owner>`, `<ruolo>`, `<servizi>`, `<YYYY-MM-DD>`,
     `<descrizione ...>`.
   - `.kit-profile`, alla radice di ogni repo, dichiara il **profilo d'uso** del repo con una
     riga sola: `profile: simple`, il default che il template porta, o `profile: strict` per il
     profilo rigoroso (hook attivati su ogni clone, gate prima del merge, merge umano per le
     classi che la politica del gate gli assegna). Lo
     stesso valore in tutti i repo dell'istanza. `template-check` esce `MANCA` se il file non
     c'è e `DIVERGE` se dichiara un valore che non conosce. Una modifica a questo file la deve
     unire una persona: nel profilo rigoroso lo impone anche il gate, che su questo file chiede
     il merge umano; nel semplice lo impone soltanto un forge configurato per farlo.
   - `.kit-archives`, alla radice di ogni repo, dichiara gli archivi in cui stanno documenti, immagini,
     registrazioni ed esportazioni, che in git non entrano: una riga `archive:` per archivio, col nome, il
     servizio e il posto, e che cosa ci va. Ne serve almeno uno, e lo sceglie chi possiede l'istanza: come si
     sceglie lo dice `docs/organization.md` del kit, «Gli archivi». `template-check` esce `MANCA` senza il file e
     `DIVERGE` finché non è compilato.
   - `CLAUDE.md` ha due testi, uno per profilo d'uso: `CLAUDE.md` nel template è quello del profilo
     semplice, corto, e accanto sta `CLAUDE-strict.md`, quello del rigoroso. Copia **uno solo** dei due,
     col nome `CLAUDE.md`, nel repo: per il rigoroso, `CLAUDE-strict.md` ricopiato come `CLAUDE.md`. L'altro non
     è un file in più dell'istanza e non si porta. `template-check` chiede il testo del profilo che `.kit-profile`
     dichiara, e se il repo non ne dichiara uno che il kit legge non confronta i blocchi di quel file e lo dice.
     `scripts/setup-instance` sceglie da solo, con la chiave `kit_profile` del manifest. Allo stesso modo hanno
     due testi il `README.md` e il `.refs-allow` dell'umbrella (`README-strict.md`, `.refs-allow-strict`), e la
     regola `.claude/rules/intake.md` e il `.frontmatter-rules` del function repo (`intake-strict.md`,
     `.frontmatter-rules-strict`). I file `-strict` non si copiano mai col loro nome: l'elenco vivo è
     `VARIANTI_PER_PROFILO` in `scripts/template-check`.
   - Nel `.gitignore` dell'umbrella: una riga per ogni function repo.
   - Rinomina la cartella skill in `<org>-<function>-ops` e allinea `name:` nel
     frontmatter (DEVE coincidere col nome cartella; description su UNA riga fisica,
     senza `:`); elimina il blocco-nota di istanziazione dentro SKILL.md.
   - Nell'umbrella del rigoroso: rinomina allo stesso modo `.claude/skills/org-block/` in
     `<org>-block`. Se l'umbrella ha già una skill scritta a mano per il ciclo di
     lavorazione di un blocco, non sostituirla: la nota di istanziazione dentro
     `.claude/skills/org-block/SKILL.md` dice cosa fare invece (aggiungere il blocco
     `kit:normativo` alla skill esistente, senza fonderle).
   - `.gitattributes-encrypted-overlay` **si cancella dall'istanza, sempre, al primo
     stadio**: è una variante, non un file in più, e non è una scelta di questo stadio.
     Dichiara cifrati `index.md` e il journal (`log.md` e le voci di `log/`), e il pre-commit del passo 5 rifiuta di
     committarli in chiaro su un repo che non ha acceso la cifratura, cioè rifiuta il
     **primo commit** di quel repo (misurato). Una funzione il cui overlay è esso stesso
     sensibile (admin, finance) la adotta al secondo stadio del passo 4, insieme a
     `git-crypt init`: lì sostituisce `.gitattributes` (overlay cifrato, NIENTE
     merge=union) e i file dell'overlay si rinormalizzano.
   - Il `.gitattributes` di un function repo cifra il singolo file, dal livello nel nome
     (`*.secret.*`, `*.confidential.*`), e non porta righe di cartella: una cartella cifrata per
     intero è un'eccezione, si aggiunge nel commit che la crea e si dichiara nella soglia del
     `CLAUDE.md` di quel repo. La variante `.gitattributes-encrypted-overlay` una riga
     `<domain>/**` ce l'ha: finché un dominio dati non esiste si cancella, perché prenderebbe una
     cartella chiamata letteralmente `<domain>`. Una cartella in cui i documenti sono quasi sempre
     riservati si dichiara con l'attributo `kit-sensitive`, che non cifra: sui cloni con gli hook
     attivi il pre-commit rifiuta un file che ci entrerebbe in chiaro (`docs/encryption.md`, «Dichiarare un'area sensibile»).
   - `credentials/`, `references/`, `_raw/`, `people/`, `orgs/`, `concepts/` si creano
     on demand (col primo servizio o il primo ingest): non sono nel template.
   - **`.frontmatter-rules`, `.index-rules` e `.deixis-rules`**: sono i tre file con cui un repo
     dichiara di sé quello che `scripts/frontmatter-audit`, `scripts/index-audit` e
     `scripts/deixis-audit` non possono sapere — quali chiavi le note devono portare, dove sta
     l'indice dell'overlay con quali file sono sue pagine, e quali file sono strato curato. Il
     function repo li porta tutti e tre, l'umbrella il primo e il terzo (non ha overlay).
     **Si copiano come sono, e si eseguono DOPO IL PRIMO COMMIT** — stessa condizione di
     `refs-audit`, e per la stessa ragione: entrambi chiedono a git quali file esistono, quindi
     prima del primo commit `git ls-files` è vuoto e non c'è niente da guardare. Prima,
     misurato: `frontmatter-audit` stampa **due `INUTILE`** su regole che presidiano benissimo, e
     `index-audit` stampa un rilievo — «l'indice dichiarato non e' un file versionato del repo» —
     e esce **1** su un repo istanziato correttamente. Non è un difetto tuo e non c'è niente da
     correggere: è troppo presto.
     Dopo il primo commit, così come li spedisce il kit i primi due escono a zero su un repo
     appena istanziato, dove `concepts/` non esiste ancora — `index-audit` stampa `VUOTO`
     sull'indice e esce 0. La riga `fresh` di `.frontmatter-rules` arriva commentata proprio per
     non rompere quello zero: il segnaposto `<YYYY-MM-DD>` una data non è, e il commento accanto
     dice quando toglierla. **Il terzo file no, e su un function repo esce 3**: una pagina
     curata un repo appena nato non ce l'ha ancora, perché le cartelle di pagine nascono col
     primo ingest e le cartelle di dominio col primo materiale. Non è un difetto tuo e non c'è niente da
     correggere: diventa 0 quando dichiari la prima area, e un'area si dichiara **dopo** la
     passata sull'esistente. Sull'umbrella invece esce a zero, perché i due documenti che
     dichiara — `access-matrix.md` e `company-profile.md` — il template li spedisce.
     Quello che aggiungi tu viene dopo, e `.claude/rules/repo-declarations.md` del function repo
     rigoroso dice cosa e quando, nella sezione «Che cosa questo repo dichiara di sé». Senza uno dei tre file lo
     strumento corrispondente esce **3** stampando `NON HO GUARDATO`, che non è un pass. E
     che i tre dichiarino la stessa pagina su tutti gli assi che la riguardano lo verifica
     `scripts/rules-audit`, il quarto controllo: una pagina dichiarata su un asse solo esce
     pulita dagli altri tre, perché due non la stanno guardando.
   - **`triage.json`, se questa istanza fa triage o cura le pagine con la skill di cura.** Non
     è un file del template e il kit non ne spedisce nessuna copia: lo scrive l'host, ed è ciò
     che dice alla skill di triage quali repo esistono e cosa ciascuno accetta, alla skill di
     cura e a `scripts/curate-page` quale sia lo strato curato di ogni repo, e al review gate,
     se l'istanza lo tara, quanto costa un diff di ciascun repo. Dice anche a `scripts/refs-audit`
     quali sono gli altri repo, per i rimandi da uno all'altro. Senza, la skill di
     triage si ferma e chiede, e `curate-page` esce 2 con `nessun manifest` (misurato). La
     convenzione è la root dell'umbrella, la
     stessa cartella in cui ogni persona creerà sul proprio clone lo staging `_triage/` —
     quello **non lo crei tu**: è gitignored, quindi non arriva col clone, e nel rigoroso lo crea il
     passo «Il materiale in ingresso» di `onboarding.md`. Nel semplice quel passo non c'è: da
     Claude Code la cartella la crea chi fa il triage, e dalla chat lo staging è il materiale della
     conversazione. **Forma e chiavi stanno in `triage/references/manifest.md`**, che
     per ognuna dice anche perché non è derivabile; qui non si ricopiano, perché una copia
     della tabella sarebbe sbagliata dal primo cambiamento che nessuno le riporta.

     **In un'istanza che nasce non si scrive adesso, mentre copi i template: si scrive prima del primo
     giro di triage o di cura.** (Un'istanza che esiste già, con più repository e senza questo file, lo
     scrive quando si aggiorna: le cartelle ci sono, e finché manca `refs-audit` non controlla i rimandi
     da un repo all'altro.) Dichiara lo strato curato, cioè dove la cura scrive e dove il triage
     deposita solo nelle cartelle `_raw/`, e mentre copi i template quelle cartelle non sono ancora decise. È lo stesso momento che `scripts/setup-instance` stampa in
     coda e che la skill `kb:setup` ripete.

     **Non crearlo vuoto, da compilare più avanti**: un manifest che non dice niente fa lavorare
     le due skill su un file vuoto. Si scrive quando serve a uno di quelli che lo leggono. Finché non c'è, `refs-audit` non sa
     quali siano gli altri repo e lo dice in una `NOTA`, che non cambia l'uscita.

     **La sua presenza non dice che l'istanza fa triage**, perché il file serve anche alla
     sola cura. Nel rigoroso il passo «Il materiale in ingresso» di `onboarding.md` manda chi si
     onboarda a chiederlo a te, e a chiederti dove sta il manifest se l'istanza lo tiene altrove;
     nel semplice quel passo non c'è, e le due cose gliele dici tu. Dove sta è una decisione
     dell'istanza e non una convenzione del kit, e se lo tieni altrove dillo a chi onboardi.
4. **La cifratura ha due stadi, e il primo è non accenderla.** Un repo appena istanziato ha i
   pattern dichiarati nel `.gitattributes` (`*.secret.*`, `*.confidential.*`,
   `secrets.md`, `.mcp.json`), il filtro `git-crypt` **non configurato** e nessuna chiave. È lo stato **normale**
   di un'istanza, non un'eccezione: creare una chiave e configurarla non è immediato, e quella
   frizione messa qui scoraggia l'uso di tutto il resto. Quello che rende sicuro questo stato
   è uno dei controlli del passo 5, **sui cloni che li hanno attivati**: finché il filtro non
   è configurato, il pre-commit **rifiuta** ogni file che un pattern prende, nel commit in cui
   lo prende, perché senza
   filtro entrerebbe nella storia in chiaro con una riga `OK` sopra (misurato su git-crypt
   0.7.0, prima del controllo), e il rifiuto nomina il pattern e i due comandi del secondo
   stadio. Un clone senza hook non esegue nessun controllo, ed è la ragione per cui il passo
   5 è raccomandato e l'onboarding del rigoroso lo prescrive a ogni persona; nel semplice il
   controllo sul forge vede il file dopo, sulla PR, e non lo ferma prima. Quindi finché non la accendi i
   suffissi `.secret.` e `.confidential.` non si usano, e `.mcp.json`, che i template dichiarano cifrato e che non
   si può rinominare, non si versiona: un file così non entra.

   **Il secondo stadio si accende quando esiste qualcosa da proteggere**, nei repo che devono
   tenerlo e non negli altri: `git-crypt init` + `git-crypt add-gpg-user <KEYID dell'owner>`,
   PRIMA di aggiungere il primo segreto. **Nel profilo semplice, con il ruleset su `main` del passo
   1, quella forma si ferma a metà**: `add-gpg-user` senza `-n` fa da sé un commit su `main`, e il
   forge rifiuta la spinta («Changes must be made through a pull request»), con la chiave del repo
   già generata sul clone. Lì la sequenza è `git-crypt init` (che scrive la chiave nel solo `.git`
   del clone e non lascia niente da committare), `git-crypt add-gpg-user -n <KEYID dell'owner>`
   (che mette in staging `.git-crypt/` senza committare), poi un branch
   `u/<github-username>/<slug>`, il commit, la spinta del branch e una PR, che **unisce un
   maintainer**: tocca `.git-crypt/`, che sta nella classe protetta, perché una chiave concessa
   e poi tolta lascia a chi l'aveva la storia e ciò che ha già letto. Senza ruleset (un repo privato sul piano gratuito) anche la forma senza `-n` si
   spinge, ma è la stessa scrittura diretta su `main` che il semplice non fa: la strada resta la
   PR. Se l'overlay di quel repo è esso stesso sensibile
   (admin, finance), è qui che si adotta la variante `.gitattributes-encrypted-overlay` del
   kit al posto di `.gitattributes`, con `git add --renormalize` sui file dell'overlay che
   dichiara cifrati. Fra i due stadi possono passare mesi, e chi esegue il
   secondo può non essere chi ha eseguito il primo; la procedura guidata è lavoro a sé
   (`#578`), e il meccanismo sta in `docs/encryption.md`. Due cose che l'accensione non fa:
   non cifra ciò che è già nella storia (con il controllo attivo un file dichiarato non ci
   arriva più in chiaro da quando il pattern lo dichiara; ciò che era già in storia quando il
   pattern è stato aggiunto resta com'è, e lo elenca il comando del changelog del kit; e un
   segreto incollato in un file che nessun pattern prende passa, se né il nome né l'area lo
   dicono riservato e se non è una chiave privata con l'intestazione, la sola forma che il commit
   riconosce), e `init` da solo non rende il repo leggibile a nessun
   altro: `add-gpg-user` è il passo che concede.

   **La verifica che conta è una sola, e non è `check-attr`.** `git check-attr filter --
   <file>` legge `.gitattributes` e non sa niente di `.git/config`: risponde `git-crypt`
   anche se git-crypt non è installato, se `init` è fallito o se il clone non è
   sbloccato. È condizione necessaria e **non sufficiente**: fermarsi lì significa
   committare segreti in chiaro credendo di averli cifrati, in silenzio.

   Quella conclusiva guarda il blob nell'index, ed è la stessa misura che il pre-commit fa
   su ogni file dichiarato, dieci byte esatti letti in esadecimale:

   ```sh
   git config --get-regexp '^filter\.git-crypt'   # deve esistere: senza, git non cifra niente
   git add <file> && git cat-file -p :0:<file> | head -c 10 | od -An -tx1 | tr -d ' \n'
   # su un file nuovo deve stampare 00474954435259505400, cioe' \0GITCRYPT\0
   ```
5. (Raccomandato nel rigoroso, dove `setup-instance` lo fa da sé; nel semplice gli hook restano nel
   repo e li attiva chi li vuole, perché i controlli girano sul forge) attiva gli hook del kit sui
   cloni: copia in `hooks/` i file che il kit
   tiene nella sua cartella `hooks/` **tranne `pre-commit`, `prepare-commit-msg` e `pre-merge-commit`** (che sono gli slot: sotto) e
   committali, è così che arrivano a chi clona.
   Sono cinque controlli con rimedi diversi: il **privacy guard** sul contenuto staged, il
   **rifiuto dei commit mentre un review gate tiene il repo su HEAD staccato**, nel working
   tree che il gate sta rivedendo e non negli altri worktree dello stesso clone (in quella
   finestra un commit atterra dove nessun branch lo seguirà, e il push del branch riesce
   senza portarlo), il **rifiuto di un commit che mette in git `.claude/settings.local.json`**, le
   impostazioni di una persona sola, il **rifiuto di un binario aggiunto a un repo che ha `.kit-archives`**, e il **rifiuto di un file dichiarato cifrato il cui blob staged è in
   chiaro**, che è ciò che rende sicuro il primo stadio del passo 4 sui cloni dove gira. Lo stesso
   controllo rifiuta un nome che dice un livello e che nessun pattern cifra, un file in chiaro in un'area
   `kit-sensitive`, un `.secret.` finito sotto la chiave `confidential`, e, dove il clone ha la chiave per accorgersene, un file cifrato con quella di un altro
   livello. E, da un clone sbloccato, rifiuta un file riservato a cui è stato tolto il livello, salvo che il commit lo dichiari: è una
   difesa dalla distrazione, e che cosa non vede lo dice `docs/encryption.md`, «Togliere il livello a un file».

   **Prima di attivarli, guarda cosa c'è già in `.git/hooks/`** su quel clone:

   ```sh
   ls -1 .git/hooks/ | grep -v '\.sample$'    # vuoto = nessuna delle due collisioni
   ```

   Quello che trovi lì non è "un hook da unire": è roba che sta per essere accecata, e
   la strada di attivazione dipende da questo.

   **Le collisioni sono due, e le cautele di una non coprono l'altra.**

   La prima è fra **due file nello stesso slot**: git tiene un solo hook per evento,
   quindi lo slot `pre-commit` non è del kit. Si risolve unendo, e il kit è fatto apposta
   per permetterlo: i controlli stanno in `hooks/kit-precommit.sh`, e `hooks/pre-commit` non
   fa altro che invocarli.

   La seconda è fra **due directory di hook**, e la si vede solo se la si cerca:
   `core.hooksPath` **sostituisce** la directory, non la aggiunge, quindi da quel momento
   git smette di guardare in `.git/hooks/` **per intero**. Quello che c'era lì resta al
   suo posto, eseguibile, e semplicemente non lo chiama più nessuno: nessun file
   sovrascritto, nessun rifiuto, nessun segnale. Se `ls` sopra ha risposto qualcosa, è
   questa la collisione che hai davanti, e unire non c'entra: non c'è niente da unire,
   c'è qualcosa che smette di girare.

   **Due strade, e la seconda è la sola che non ha la collisione di directory.**

   *Se `.git/hooks/` è vuoto*: `git config core.hooksPath hooks`, e se il repo non ha un
   `pre-commit` suo copia anche `hooks/pre-commit` del kit, che non fa altro che invocare i
   controlli. Lo stesso per `hooks/prepare-commit-msg`, che lancia il `pre-commit` nel commit di
   `git rebase --continue`, dove git non lo lancia, e per `hooks/pre-merge-commit`, che lo lancia in un `git merge` senza
   conflitti: se il repo ne ha uno suo, le righe sono qui sotto.

   *Se `.git/hooks/` contiene qualcosa*: **non impostare `hooksPath`**. Se lo slot
   `pre-commit` lì dentro è libero, copiaci `hooks/pre-commit` del kit; se è occupato,
   aggiungi al `pre-commit` che c'è già le righe

   ```sh
   [ -f hooks/kit-precommit.sh ] && [ -s hooks/kit-precommit.sh ] || {
     echo "commit rifiutato: hooks/kit-precommit.sh manca, e' vuoto o non e' un file" >&2; exit 1
   }
   rc=0
   bash hooks/kit-precommit.sh || rc=$?
   [ "$rc" -le 1 ] || echo "commit rifiutato: i controlli del kit sono usciti $rc, fuori dal loro contratto (0 si, 1 no): prova 'bash -n hooks/kit-precommit.sh'" >&2
   [ "$rc" -eq 0 ] || exit 1
   ```

   E nello slot `prepare-commit-msg` di quella cartella, copiaci `hooks/prepare-commit-msg` del kit; se è occupato, aggiungi
   al file che c'è, prima del resto, le righe

   ```sh
   case "${GIT_REFLOG_ACTION:-}" in *"(continue)")
     kit_pre="$(git rev-parse --git-path hooks/pre-commit)"; kit_prima="$(git write-tree)"
     [ ! -x "$kit_pre" ] || "$kit_pre" || exit 1
     [ "$(git write-tree)" = "$kit_prima" ] || { echo "Il pre-commit ha cambiato lo staging: rilancia il rebase --continue" >&2; exit 1; } ;;
   esac
   ```

   Lo stesso per lo slot `pre-merge-commit`: copiaci `hooks/pre-merge-commit` del kit; se è occupato, le righe da aggiungere
   prima del resto le riporta l'intestazione di quel file.

   Sono righe di shell: se quel file è in un altro linguaggio, dagli un altro nome nella stessa cartella e al suo
   posto metti uno script di shell con le righe e poi `exec "$(dirname "$0")/<il tuo file>" "$@"`.

   Così i controlli del kit girano e quelli che c'erano continuano a girare, e gli altri
   strumenti che scrivono in `.git/hooks/` continuano a funzionare.

   **Non è prudenza, e sono due cose distinte.** La guardia: `bash` su un file **vuoto** esce
   0, quindi con una copia vuota di `kit-precommit.sh` il `|| exit 1` non scatterebbe e non
   girerebbe nessun controllo, in silenzio - ed è la forma più comune di copia fallita.
   `[ -s ]` da solo non basta perché è vero su una **directory**, dove `[ -f ]` è falso.
   La lettura del codice: il contratto di quel file è «0 si può committare, 1 no», e un
   codice diverso (2 = errore di sintassi di `bash`, cioè una copia troncata) non vuol dire
   «ha rifiutato lui».

   `rc=0` prima e `|| rc=$?` dopo non sono un vezzo: se il tuo hook gira sotto `set -e`, un
   comando che esce non-zero fa uscire la shell **prima** della riga dopo, quindi la diagnosi
   non si vedrebbe mai e resterebbe a schermo la sola riga di `bash`. La forma con `||` regge
   in tutti e due gli ambienti.

   Sono le stesse due cose che `hooks/pre-commit` del kit fa da questo giro. Se non le porti
   qui, valgono per una sola delle due strade di attivazione, cioè non per la tua - e
   **nessuno strumento te lo segnala**: `template-check` verifica che i controlli del kit
   vengano invocati da qualche slot, non che tu abbia la guardia. Verificarla è aperto
   (`#281`), quindi finché non lo è questa parte si controlla a mano.

   Il nome è **relativo alla root** apposta: git esegue gli hook da lì, e quelle righe devono
   valere sia da `hooks/pre-commit` sia da `.git/hooks/pre-commit`.

   `template-check` verifica che l'entry point venga **invocato**, non che il file sia identico
   al kit: un `pre-commit` che tiene insieme i controlli tuoi e quelli del kit è la forma
   prevista, non una divergenza. Quello che NON verifica è la guardia qui sopra: prescriverla
   e controllarla sono due cose, e la seconda è la `#281`.

   **Se imposti `hooksPath`, avvisane chi usa altri strumenti su quel clone.** Gli installer
   che non risolvono `git rev-parse --git-path hooks` scrivono in `.git/hooks/` perché è
   lì che si scrive per default: dopo il passo 5 il rerun di uno di quelli riscrive il
   proprio hook in una directory che git non guarda più e stampa la propria riga di
   conferma. Protezione ricreata, protezione morta, nessun segnale. Il kit lo ha corretto
   per sé (`install-main-guard` risolve la directory effettiva); sugli strumenti altrui
   può solo avvisare.

   `install-main-guard` funziona identico nelle due strade, perché la directory effettiva
   la risolve da solo. Se scegli `hooksPath`, l'ordine giusto è impostarlo **prima** di
   installare il guard: così l'installer trova lo slot libero e risponde `installed:`.
   Se lo imposti dopo, rilancia lo script, e **rimuovi il `pre-push` rimasto in
   `.git/hooks/`**, altrimenti fra sei mesi si legge come un guard installato. In entrambi
   i casi la verifica del guard, nel passo che lo installa dentro `onboarding.md` del rigoroso, è
   l'unico modo di saperlo davvero. (Il riferimento non porta un numero apposta: quella lista ne ha
   già guadagnato uno in mezzo, e un numero scritto qui invecchia in silenzio.)

   Con `hooksPath` impostato il guard finisce in `hooks/pre-push`, cioè **dentro il
   working tree**: è un file generato, non del template, e il `.gitignore` lo esclude.
   Senza quella riga resta untracked, il working tree risulta sporco e il review gate si
   rifiuta di partire. Vale identico per `hooks/privacy-patterns.local`, la denylist
   per-clone dei cloni non ancora migrati al path canonico `.local/privacy-denylist.txt`,
   e anche quella riga sta nel `.gitignore` del template. C'è arrivata dopo perché il
   path canonico non sporca (`.local/` è già escluso) e il fallback era rimasto fuori.

   **Il regime sotto cui gira il guard, e cosa questo repo contiene per costruzione, si
   dichiarano in un file solo e committato**: `.kit-tier`, alla radice di ogni repo
   dell'istanza. Due chiavi, e nessuna delle due è per-clone: ciò che si dichiara qui è
   una proprietà del repo, quindi vale su ogni clone di ogni persona invece di essere
   rifatto da ciascuna.

   ```sh
   printf 'tier: private\n' > .kit-tier && git add .kit-tier && \
     git commit -m 'privacy: dichiara il tier del repo' -- .kit-tier
   ```

   Il `commit` non è pignoleria: finché la dichiarazione resta **solo in staging** non
   governa nessun commit — vale il regime pubblico, e il guard te lo dice invece di
   lasciartelo dedurre. Committala prima di committare altro.

   - `tier: private` per un repo il cui contenuto **è** materiale di lavoro su persone:
     al commit i detector di dati personali (`email`, `ipv4`) non girano più. Restano
     `private-key` e la denylist per-clone, che non li sposta nessun tier. `private-key` cerca
     l'intestazione `BEGIN … PRIVATE KEY` e nient'altro: una password, un token o una chiave API
     passano, con qualunque tier (un token o una chiave con una forma nota li trova dopo il controllo sul forge). `tier: public`,
     o nessun file, è il comportamento di sempre.
   - `allow: <valore>` per un repo che resta pubblico ma contiene per costruzione qualcosa
     che i detector segnalano — il caso del passo qui sotto: la tabella dei key holder
     porta indirizzi del dominio dell'org, e il layer generico rifiuta ogni indirizzo fuori
     dai domini di esempio. Una riga per valore, **letterale**, scritto come compare nel
     file (niente `\.`, niente regex: l'escape e l'ancoraggio li mette lo strumento).

   ```sh
   printf 'tier: public\nallow: @<dominio-di-posta-dell-org>\n' > .kit-tier && git add .kit-tier && \
     git commit -m 'privacy: dichiara il tier del repo' -- .kit-tier
   ```

   Vale anche qui, e qui morde di più: un `allow:` che sta solo in staging **non esenta**,
   quindi il valore che hai appena dichiarato torna come `leak: email` e il rimedio generico
   stampato sotto ti manda a dichiarare ciò che hai già dichiarato.

   La regola in una frase: un valore dichiarato esenta un indirizzo o un IP che **finisce**
   con quel valore, e davanti al valore ci può stare solo la parte locale di un indirizzo.
   «Finisce» è dell'indirizzo e non della riga: un indirizzo e un IP terminano sempre con una
   lettera o una cifra, quindi il punto che chiude la frase non ne fa parte.
   **Estende** l'allow dei detector che ne hanno già uno (`email`, `ipv4`), non lo
   sostituisce: gli indirizzi di ogni altro dominio restano bloccati, e così i domini più
   lunghi che cominciano con quello dichiarato e un secondo indirizzo attaccato al primo.
   `private-key` non ne ha uno e non diventa esentabile, perché in chiaro non esiste una chiave
   privata che sia contenuto. Dentro un file che git-crypt cifra può starci, e lì non guarda.

   La dichiarazione sta lì e non dentro `hooks/privacy-precheck.sh` perché quel file il
   kit lo confronta **byte per byte**: un allow scritto là dentro sarebbe un `DIVERGE`
   permanente. Senza dichiarare niente le uscite sono tre e sono tutte sbagliate, e conviene
   saperlo prima di prenderne una: `--no-verify` a ogni commit che tocca quelle righe, cioè
   un guard installato che non protegge più; la divergenza permanente; oppure non compilare
   la tabella dei key holder che il passo qui sotto chiede.

   **Se il commit che porta il `README.md` dell'umbrella viene rifiutato nominando il
   licenziante del kit, non è un errore tuo.** Il blocco di licenza di quel file lo nomina,
   come i documenti di licenza devono per essere veri, e un controllo di riservatezza sul
   tuo nodo può tenerlo fra i propri termini: due cose corrette che si incontrano, e il
   costo cade su chi istanzia, al primo commit, quando non sa ancora se ha sbagliato a
   copiare. Il rimedio è dichiarare quel termine nell'allowlist del tuo controllo; non
   spegnere il controllo, e non togliere il nome dal testo. Vale per ogni istanza, perché il
   nome sta nel testo spedito.
6. Compila `access-matrix.md` PRIMA di collocare credenziali condivise: i ruoli (che dicono il
   clone e la sola chiave di default), le chiavi, i servizi, owner e break-glass, **e la tabella
   dei key holder**: git-crypt registra fingerprint, non persone, e senza quella tabella un
   offboarding non sa quale chiave rimuovere. Dove va una credenziale lo decide l'invariante del
   blocco «Dove va una credenziale», che il file porta: chi la usa ha la chiave (la regola
   access-lattice, come condizione di copertura) e chi ha la chiave ha titolo al potere che dà (il
   contenimento, ADR 0002, addendum 2026-11-30). Si decide quindi su una **chiave**, non su un
   repo, e una named key (`git-crypt init -k <nome>`, `git-crypt add-gpg-user -k <nome>`) è una
   chiave come le altre. Un host che ha un clone sbloccato, come il nodo di un lavoro programmato,
   conta fra i key holder.

   **Per ogni servizio, in quest'ordine, si chiede**, e ogni domanda ha la sua risposta
   raccomandata:

   1. *Chi ci opera, e la piattaforma ha ruoli?* Se sì, ogni persona col proprio account e il ruolo
      che le serve: per le persone non si custodisce niente, e la riga registra il ruolo. Esempio:
      gli amministratori di una pagina aziendale su un social sono membri con un ruolo sulla pagina,
      non persone che condividono una password. Se sulla stessa piattaforma lavora anche un tool, la
      sua credenziale prosegue alle domande 3-5.
   2. *Più persone usano un solo account?* È un login condiviso, e si scioglie: utenti per persona
      coi ruoli che la piattaforma offre. Il token dell'account resta dell'org (l'account
      sopravvive all'uscita di chiunque). Se l'account è di livello owner va sotto una chiave dei
      soli owner, o ridotto dove la piattaforma lo permette; se no, prosegue alle domande 3-5, come
      ogni altra credenziale. I token per persona che ne restano, se un lavoro
      li usa, sono delegati. Se i ruoli della piattaforma non si restringono per sede o per progetto, ogni utente
      li vede tutti: è un limite della piattaforma, e la riga lo dice. Esempio: il private token
      dell'unico account dell'org su una piattaforma di eventi, usato da chi opera, che legge e
      scrive tutte le sedi. Quel token non è di livello owner: dà potere sulla piattaforma con cui
      opera una funzione, non un potere che hanno titolo a esercitare i soli owner, quindi prosegue
      alle domande 3-5. Per il livello owner conta il potere che il token dà, non il fatto che l'account sia dell'org.
   3. *A qualcuno basta il risultato?* Se sì, lo produce un lavoro che gira dove la credenziale c'è
      già, e consegna il contenuto. Esempio: lo stile della voce in un repo di brand si nutre
      dell'export dei post pubblicati, prodotto dal lavoro di marketing, e il repo di brand resta
      senza credenziali.
   4. *Qual è la credenziale più stretta che il servizio offre, ed è dell'org o di una persona?*
      Si preferisce quella dell'org (un system user, un'app sul forge, un service account, un'API key
      con permessi ristretti dove il servizio la offre, un ruolo cloud assunto da un'identità di
      servizio). Se il servizio offre solo credenziali di una persona (OAuth a tre parti, token
      personale), la credenziale è **delegata**, la riga nomina il delegante e la chiave la hanno lui,
      gli owner o una parte di loro, più l'host che la usa; se il token dà potere anche fuori
      dall'org (sui suoi account personali, su altre organizzazioni), gli altri owner non hanno
      titolo a quella parte, e la chiave la hanno solo lui e l'host.
   5. *Chi ha titolo al potere che dà, e che cosa serve insieme a lei?* La chiave si sceglie fra
      quelle i cui key holder sono tutti fra queste persone e comprendono chi la usa; prima quella del
      repo del tool, poi quella con meno key holder. Le credenziali che un lavoro usa insieme stanno
      dove gira il lavoro. Esempio: su LinkedIn il client secret dell'app, verificata da un super
      admin, è l'identità di un'app dell'org, quindi di livello owner, e sta sotto la chiave degli
      owner; il rinnovo del token di pubblicazione lo chiede a ogni richiesta, quindi il rinnovo gira
      su un host che ha la chiave degli owner e di cui rispondono gli owner. Il token, autorizzato da
      un membro designato, è delegato, e con il solo scope `w_organization_social` agisce sulla
      pagina dell'org: sta sotto una named key che hanno lui, gli owner e quell'host, coi valori
      rotanti nello store del nodo. Il membro non riceve la chiave degli owner.
   6. *È di livello owner?* Il login che una persona usa a mano non entra nella kb: password manager
      degli owner, e la riga di «Owner e break-glass» dice chi e dove. I segreti di quel livello usati
      da un tool nel repo admin sotto una chiave dei soli owner, named key `owner` dal primo key holder
      non owner della chiave di default.
   7. *C'è un esterno?* Di default non ha chiavi; un fornitore che opera ha un'identità sua presso il
      servizio e una named key sua per ciò che deve leggere. Esempio: un professionista esterno che
      deve leggere documenti cifrati del repo admin riceve una named key sui soli documenti che gli
      servono, e la chiave di default, che cifra i segreti del DNS e della posta, resta ai soli owner.
   8. *Che cosa si ruota quando esce chi ha la chiave?* Va nella colonna «All'uscita si ruota» della
      chiave, ed è la lista che l'offboarding legge.

   **Una credenziale che una persona senza titolo ha potuto leggere si ruota**, anche se la si
   sposta prima di darle la chiave: la storia la conserva sotto la chiave di prima (misurato su
   git-crypt 0.7.0). Il primo key holder senza titolo è lo scatto da un'organizzazione snella a una
   più strutturata: finché tutti i key holder di una chiave hanno titolo a ciò che cifra, la chiave
   del function repo va bene. Le mappature sui casi reali da cui vengono gli esempi non stanno nel
   kit.
7. MCP: oggi la config si scrive a mano (`.mcp.json` cifrato nel repo per gli agenti
   CLI, quindi solo dal secondo stadio del passo 4 in poi: prima non si versiona, e il
   pre-commit lo rifiuta; config per-istanza sul gateway per gli agenti gateway). Il generatore da fonte
   unica `harness.json` è previsto dal design (ADR 0002 D5.2) ma NON è ancora nel kit.
8. Onboarding delle persone, due documenti per due audience: `docs/onboarding-owner.md`
   nel kit (cosa fai tu: verifica della chiave, concessione, registro key holder) e
   `onboarding.md` nell'handbook dell'istanza (cosa fa la persona sul suo nodo), nel profilo
   rigoroso; nel semplice il lato della persona sono i tre passi della sezione «Onboarding» del
   `README.md` dell'umbrella, con le tre parti che la seguono: come riceve materiale cifrato chi
   deve riceverlo, a che cosa servono le quattro label di stato, e che cosa fa chi ha la chiave di un repo
   quando cambia. Quando il kit aggiorna il template, nel rigoroso ricopia il secondo: porta in fondo la data della
   versione da cui deriva, e il `CHANGELOG.md` del kit dice cosa è cambiato in mezzo. Audit periodico dell'overlay: `scripts/ingest-audit`;
   riferimenti non risolvibili: `scripts/refs-audit`.

   **Nel semplice, la chat di claude.ai**, se la si usa: la sezione «La chat di claude.ai» qui sotto, di cui
   `setup-instance` stampa in coda una sintesi.

## La chat di claude.ai

Nel profilo semplice la chat di claude.ai può scrivere sui repo della kb. Chi la configura dipende dall'account:
l'**Owner dell'org claude.ai** (Team o Enterprise), per tutta l'org, oppure **chi usa l'account** se è individuale
(Pro o Max). Ciò che sul forge spetta a un owner dell'org GitHub resta suo in tutti e due i casi. `setup-instance` ne stampa in coda una sintesi, e questa sezione è la sede **per esteso** di che cosa fare se qualcosa non va: la sintesi in coda può riportarne un rimedio, e se divergono vale questa.

**Due rami, perché l'interfaccia è un'altra.** Dove il testo dice **org Team o Enterprise** parla delle impostazioni dell'organizzazione, che vede
l'Owner: le sezioni si chiamano «Plugins», «Connectors» e «Marketplaces», e le voci sono quelle di quella interfaccia. Dove dice **account
individuale** parla di Customize > Plugins. Chi segue il ramo sbagliato non trova le voci che cerca. Le voci stanno fra virgolette **come
l'interfaccia le mostra, in inglese**: il kit non le traduce e non ne inventa.

**1. Il plugin `kb`.** Porta la skill `kb:contribute`, che in chat è la sola strada da cui le regole del kit
arrivano, e con lei le altre skill del kit. In tutti e due i rami prima si aggiunge un marketplace, poi da lì il plugin; cambia
quale marketplace.

- **Org Team o Enterprise** (Owner, impostazioni dell'organizzazione). «Sync from GitHub» accetta solo un repository **privato o
  interno**, e `meridianoai/kb-kit` è pubblico: non si punta direttamente a lui. Lo ammette invece come **sorgente** di un plugin,
  letta senza credenziali (documentazione di Anthropic, <https://claude.com/docs/plugins/org-sync>). Quindi serve un repository privato
  dell'org che faccia da catalogo, e che non contiene copie: solo il rimando. **Prima di cominciare**, due interruttori dell'org
  devono essere accesi, o in chat le skill di un plugin non ci sono: «Plugins and skills» e «Cloud code execution and file
  creation» (documentazione di Anthropic, `support.claude.com`, articolo «Manage plugins for your organization»).
  1. **Il catalogo**: un repository privato nell'org GitHub dell'istanza, per esempio `<github-org>/claude-plugins`, con un file,
     `marketplace.json`, dentro la cartella `.claude-plugin` (`name` è a scelta, in minuscolo e senza spazi):

     ```json
     {
       "name": "<org>-plugins",
       "owner": { "name": "<org>" },
       "plugins": [
         {
           "name": "kb",
           "description": "Il plugin del kit con cui è costruita la kb.",
           "source": { "source": "github", "repo": "meridianoai/kb-kit", "ref": "main" }
         }
       ]
     }
     ```

     Se l'org ha già un catalogo privato, si aggiunge lì la voce `kb`. È anche la casa delle skill che l'org scriverà di suo.
     **Sul catalogo scrive solo chi mantiene l'istanza**: chi ci scrive decide che cosa Claude carica per tutta l'org, e la app
     `claude` del passo 2 agisce coi permessi della persona, quindi un membro che può scriverci può farlo anche dalla chat. Il
     confine è il permesso di scrittura su quel repository, che si dà ai soli maintainer: la guida non vi prescrive altri controlli.
  2. **La GitHub App `claude`** (punto 3) deve vedere quel repository: un owner dell'org GitHub lo aggiunge ai repo selezionati.
     Finché non lo vede, il repository non compare nell'elenco del passo dopo. La app del connettore lì non serve.
  3. **«Plugins» > «Add plugins» > «Sync from GitHub»**, e si sceglie il catalogo. **«Sync automatically»** resta acceso: per
     accenderlo, l'account GitHub di chi lo fa deve amministrare il repository.
  4. **«Default access»** su **«Required»** (con l'interfaccia in italiano il menu dice «obbligatorio»), poi **«Create»**.
     **Se il catalogo era già collegato**, dipende da che cosa contiene. Se ha altri plugin che non vanno resi obbligatori per tutti, in
     «Plugins» si cambia «Default access» dal menu della **sola** riga che porta `contribute`. Altrimenti si apre il catalogo da
     «Marketplaces» e si cambia lì: vale per ogni plugin che non ha un'impostazione propria, compresi quelli aggiunti dopo
     (documentazione di Anthropic, <https://claude.com/docs/plugins/admin>).
  5. **Verifica**: in «Marketplaces» il catalogo ha finito il primo sync, e dentro c'è `kb`. Poi, in una chat nuova di un membro, si
     chiede quali skill del plugin `kb` vede: ci dev'essere almeno `contribute`. Che nell'org compaiano tutte non è misurato;
     se manca, vedi «Se qualcosa non va».

  I motivi, e che cosa resta da fare dopo:
  - **Perché «Required»** e non «Available to install» o «Installed by default»: il connettore del punto 2 scrive anche senza il
    plugin. Un membro che non lo installa, o che lo spegne, scrive nella kb senza le regole e senza saperlo; con «Required» nessuno
    lo toglie. Il prezzo: lo riceve anche chi non lavora sulla kb, e compare nel Claude Code di chi entra con l'account dell'org.
    Chi lì ha già `kb` dal marketplace del kit ne tiene uno solo; come i due convivano non è misurato.
  - **Perché il plugin intero** e non la sola `contribute`: lo stesso plugin arriva anche in Claude Code, dove servono tutte. In chat
    si usano `contribute`, che porta da sé triage e cura, e `query`, che risponde a una domanda; le altre, dove compaiono, lì non girano.
  - **Perché senza `sha`**: così ogni sync prende l'ultimo rilascio del kit. Chi vuole leggere un rilascio prima di darlo a tutti
    aggiunge `sha` alla sorgente, e lo alza con una PR.
  - **A ogni rilascio del kit** l'Owner apre il catalogo in «Marketplaces» e preme **«Re-sync»** (o «Check for updates»). Da solo non
    arriva: la sincronizzazione automatica parte da un push sul catalogo, non da uno sulla sorgente.
  - **Come si vede che un aggiornamento è arrivato**: dal contenuto, **non dalla data** che la voce mostra in «Plugins». In una chat
    nuova si chiede alla skill di copiare un passo che sta solo nella versione nuova. Misurato su un'org Team, con voci di una skill
    sola: dopo un «Re-sync» la chat serviva il testo nuovo, e la data era ancora quella di prima del cambio.
- **Account individuale**: si apre Customize > Plugins > Add > Add marketplace > Add from a repository, con `meridianoai/kb-kit`
  direttamente, perché qui un marketplace pubblico va bene, e si installa `kb`. Nessuno lo rende obbligatorio: lo installa chi usa
  l'account. L'avviso di «Add marketplace» offre «Grant access», cioè installare la GitHub App di Claude sul repository della
  marketplace per l'aggiornamento automatico. Senza, si aggiorna a mano: Customize > Plugins > Add > Manage marketplaces, nel menu di
  `kb-kit` «Check for updates», e poi si guarda dal contenuto, come qui sopra, che la versione nuova sia arrivata. Se non arriva, si
  toglie il marketplace, lo si rimette e si reinstalla `kb`. Che basti il solo «Check for updates» non è provato. Costano cose diverse: la
  App chiede un'installazione sul repository, il controllo a mano chiede di ricordarsene a ogni rilascio del kit. Il
  kit non misura quale delle due convenga a un account individuale, e non ne prescrive una.

**2. Il connettore di GitHub.** Il connettore GitHub esce dal plugin `github` del catalogo ufficiale `anthropics/claude-plugins-official`
(in un'org lo mostra «Anthropic Directory»), e **per GitHub non si usa «Add a custom connector»**. I passi dipendono dal ramo.

- **Org Team o Enterprise** (Owner, impostazioni dell'organizzazione). Misurato da un Owner, passo per passo:
  1. Se c'è un connettore GitHub aggiunto a mano mesi fa, con l'intestazione `X-MCP-Readonly` (nella pagina del connettore:
     «Request headers», «Required», «Stored»), si toglie con «Remove»: vedi «Se qualcosa non va». Un connettore in sola lettura non ha `issue_write`.
  2. **«Plugins»**: nella ricerca dei plugin, sotto **«Marketplace»**, si sceglie **«Anthropic Directory»**. Senza questo filtro `github` non
     compare. Se «Anthropic Directory» non è fra i cataloghi: «Plugins» > «Add plugins» > «Browse Anthropic sources» lo elenca, e se è già
     aggiunto risulta «Added»; da lì non si installa niente, serve solo a renderlo disponibile all'org.
  3. Si apre il plugin **`github`**. La pagina ha **«Everyone»**: **«Not available»**, e sotto **«github»** con **«Not available to
     org members»** e il pulsante **«Set up connector»**. **Il passo che conta è «Set up connector»**, e **«Everyone» si lascia su «Not
     available»: non si cambia.** Misurato: dopo «Set up connector» la pagina del plugin mostra ancora «Everyone» su «Not available» (il
     pulsante è diventato «Open connector»), e la chat ha creato una issue attraverso il connettore lo stesso. Che cosa aggiungerebbe a
     un membro «Available to install» (per un catalogo di Anthropic la documentazione ammette solo questo e «Not available») non è
     misurato. Rendere disponibile il plugin, comunque, **non aggiunge il suo connettore**: lo aggiunge un Owner, con «Set up
     connector».
  4. «Set up connector» apre un dialogo con **«Make available to org members»**. «Server URL» è già `https://api.githubcopilot.com/mcp/`:
     si preme **«Continue»**. Poi il nome (default `github`; si può cambiare, per esempio «GitHub MCP», per distinguerlo dall'integrazione
     nativa), il **sign-in method** (si lascia il proposto: ciascuno col proprio account), l'**OAuth client** (il default, **DCR**, funziona).
     **«Add extra header» non si clicca**: nessuna intestazione. Si preme **«Add»**. Il dialogo mostra il connettore «Added» con
     **«Open connector»**, «Skip» e «Done»: si segue «Open connector».
  5. **Pagina del connettore**: in «Tool permissions» c'è **«Connect»**, che porta su GitHub per **«Authorize»**; dopo l'autorizzazione
     compare l'elenco degli strumenti. I permessi sono il punto 4.
  6. **«Auto-connect» non si imposta.** La pagina ha «Auto-connect» con «Set up». Farebbe collegare un membro al primo uso senza la
     schermata di accesso, perché Claude manda al servizio un'asserzione firmata che verifica solo l'appartenenza all'org, non SSO,
     MFA o le regole di accesso del servizio. Funziona solo se l'admin del servizio collegato registra l'emittente di Claude come
     «trusted issuer», ed è in beta. Per GitHub si lascia spento: gli account GitHub dei membri sono personali, non gestiti dall'org, e il
     risparmio è un solo «Connect» a testa, mentre il costo è scavalcare l'accesso di GitHub e la sua verifica in due passaggi. Che su
     github.com non ci sia un posto dove registrare quell'emittente non è misurato.
  7. In **«Connectors»** la voce «GitHub» che c'è di partenza è l'integrazione nativa, e **resta**: non scrive nei repository. «Connectors» >
     «Add connector» (con «Browse the directory» e «Add a custom connector») non si usa per questo connettore. L'elenco del
     «Connectors» mostra quindi due voci GitHub, la nativa e quella di «Set up connector»: nessuna delle due si toglie.
- **Account individuale**: Customize > Plugins, catalogo `anthropics/claude-plugins-official` (marcato «verified»),
  plugin `github`. Il dialogo aggiunge il connettore e «Connect» manda a GitHub per l'autorizzazione. Client OAuth: il default del dialogo,
  «Automatic registration (DCR)», funziona. **Prima di cominciare, sappi che l'elenco mostrerà tre voci «github» e va bene così**:
  l'integrazione nativa (non scrive nei repository), il plugin, e «custom connector • api.githubcopilot.com», che è il connettore **del
  plugin** e non un doppione. Nessuna delle tre si toglie: la terza è il connettore del plugin.

**3. Due GitHub App, ciascuna installata sull'org da un owner dell'org GitHub, ciascuna con la propria selezione di
repo.**

- `claude-github-mcp-connector`, di `anthropics`, serve gli strumenti del connettore. Senza di lei sul repo, il
  connettore risponde 404 sui repo privati anche con l'identità giusta. «Connect» **autorizza e non installa**,
  anche per chi è già owner dell'org: l'installazione è un passo a sé, da
  `https://github.com/apps/claude-github-mcp-connector/installations/new`, sui repo della kb dove la chat
  scrive **e sull'umbrella**, dove non scrive ma legge: le istruzioni del punto 7 le fanno cercare la mappa dei repo nel suo
  `README.md`. A non farla scrivere lì è la regola della skill, non la app: con la app installata, il connettore vi agisce coi
  permessi dell'account collegato. Alla fine il ritorno su claude.ai può mostrare «Error Starting Authentication … nothing was connected»:
  è innocuo, l'installazione è riuscita. L'ordine che regge: Connect da claude.ai, installazione dal link, poi una
  lettura dalla chat su un repo, fatta con i soli strumenti del connettore, per verificarla: una lettura che
  passa dalla sandbox non prova niente sul connettore.
- `claude` (si installa dalle impostazioni dell'org GitHub: GitHub Apps > Claude > Configure > Repository access)
  serve l'ambiente di esecuzione del codice della chat (la sandbox), che scrive con git e REST
  (`performed_via_github_app: claude`). **Il kit dichiara tutte e due le app sui repo della kb**, installate da un
  owner dell'org GitHub, e dice a che cosa serve ciascuna. Il connettore è la strada del **contributo immediato**:
  le impostazioni per strumento valgono per lui: la scheda Tools su un account individuale, i limiti dell'Owner e le scelte dei membri in un'org (punto 4). **Dove questo punto dice «scheda Tools» parla dell'account individuale: in un'org la sola protezione che l'Owner impone sono i tre override (punto 4): su Create branch, Create or update file e Push files non c'è nessun limite dell'Owner, e sul resto decide ogni membro.** La sandbox è la strada di ciò che il connettore
  non sa fare: far girare da un clone i controlli deterministici del kit (`template-check`, `refs-audit`,
  `crypt-audit`) prima della spinta, leggere molti file per decidere. **Il criterio fra le due strade è se il lavoro
  chiede un clone, non quanti file tocca**: una modifica su più file, spinta con un `push_files` solo, resta del
  connettore. **I controlli che chiedono
  credenziali di reviewer, come il gate a due modelli dove l'istanza lo ha, non girano nella sandbox**: nella chat
  non entrano, e restano di Claude Code.
- **Sulla strada della sandbox la scheda Tools non vale, e non ci sono impostazioni per strumento**: c'è solo
  l'interruttore dell'esecuzione del codice, acceso o spento. I confini che lì reggono sono la selezione dei repo
  della app, il ruolo dell'utente GitHub collegato nell'org (un semplice membro), le regole del forge e la skill.
  **Un rischio, misurato con `gh api apps/claude`**: i permessi della app comprendono in scrittura `contents`,
  `pull_requests`, `issues`, `actions`, `checks`, **`workflows`**, `repository_creation` e `repository_hooks`, e
  `administration` solo in lettura (quindi non cancella un repo). Con `workflows` in scrittura può modificare i
  workflow che eseguono i controlli del kit. La contromisura è la classe protetta e il `CODEOWNERS` su `.github/`:
  dove la review dei code owner è imposta, una modifica di `.github/` non si unisce senza un maintainer. **Contro chi
  vale**: con un code owner solo, una PR aperta da lui, o dal suo agente nella chat, che agisce col suo account, si
  unisce senza review; su un repo consultivo (piano gratuito, privato) la classe protetta è solo una regola scritta.
- **Chi cambia la selezione dei repo**: un owner dell'org GitHub, dal proprio login. È il default. Rendere owner
  dell'org l'account GitHub collegato alla chat fa il passo senza di lui, ma da allora la chat agisce **da owner
  dell'org**, su ogni repo e sulle impostazioni dell'org, per chiunque usi quell'account; su un account condiviso è
  il raggio più largo possibile, e contro materiale non fidato letto in chat la scheda Tools regge solo sulla
  strada del connettore, non su quella della sandbox.

**4. I permessi del connettore.** Dipendono dal ramo, e le due pagine **non sono la stessa**.

- **Org Team o Enterprise**: la pagina del connettore, per l'Owner, **mette solo limiti**. Ha tre icone, i cui nomi stanno nei tooltip:
  **«No restriction»**, **«Restrict to always ask»** e **«Restrict to blocked»**. **«Always allow» e «Needs approval» non sono scelte
  dell'Owner**: le sceglie ogni membro per sé, dentro questi limiti (punto 5). Che cosa si imposta:
  - **«Default restriction for unconfigured tools»**: lasciato su **«No restriction»**. Vale per ogni strumento senza un override, compresi
    quelli che il server aggiungerà in futuro, e cambiarlo cambia tutte le righe senza override.
  - Le sezioni dell'elenco («Read-only tools», «Write/delete tools», …) **non hanno un'impostazione per tutta la sezione**: l'override
    si fa riga per riga. Non c'è la sezione «Interactive tools» che si vede su un account individuale.
  - **Tre override**: **Merge pull request** su **«Restrict to always ask»**; **Create repository** e **Fork repository** su
    **«Restrict to blocked»**. Il resto senza override, compreso Delete file.
  - **Perché questi**. *«No restriction» come default*: il flusso di contributo crea branch, scrive file e apre PR, e un limite
    generale lo fermerebbe a ogni passo; il prezzo è che uno strumento aggiunto domani dal server arriva senza limiti. *Merge pull
    request*: è il gesto che porta una modifica su `main`, e su un repo consultivo nessun ruleset lo ferma, quindi lo conferma
    sempre una persona, anche in modalità Auto. *Create repository* e *Fork repository*: il contributo non li usa mai; un repository
    nato dalla chat non avrebbe i controlli del kit, e un fork porterebbe una copia della kb fuori dai repo che l'istanza governa.
  - **«Skills from this connector»** (la pagina dice «Applies only when Skills over MCP is on for your organization»): **spento**.
    Porterebbe nella chat istruzioni che l'istanza non ha scelto, in concorrenza con le sue skill.
- **Account individuale**: la scheda Tools, per sezione, coi nomi che l'interfaccia mostra:
  - «Interactive tools»: «Always allow».
  - «Read-only tools»: «Always allow».
  - «Write/delete tools»: l'intestazione resta «Needs approval», e per riga: «Always allow» Create branch, Create or
    update file, Push files to repository, Update pull request branch; «Always ask» Merge pull request; «Needs
    approval» Delete file; «Blocked» Create repository, Fork repository.
  - «App-only tools»: niente da impostare.

«Needs approval» chiede solo in modalità Manual; in modalità Auto decide un controllo automatico del rischio, e «Always ask» chiede in tutte e due. La variante in sola lettura
(header `X-MCP-Readonly`) non si prescrive: la chat serve a scrivere, e le impostazioni per strumento
restringono. Su un account individuale chi lo usa le imposta da sé; in un'org l'Owner mette i limiti e nient'altro, quindi **la scelta fra
«Always allow» e «Needs approval» resta di ogni membro**, e non è un'impostazione che l'Owner possa imporre a tutti.

**5. Il passo di ogni membro (org Team o Enterprise).** L'Owner aggiunge il connettore per l'organizzazione, e **ogni membro lo collega
col proprio account GitHub, una volta** (la documentazione di Anthropic: «an Owner adds the connector for the organization, and members
then connect with their own account»). Senza quel passo la chat di quel membro non ha gli strumenti del connettore. **Il passo si ripete
per tutti ogni volta che l'Owner ricrea il connettore**, per esempio con «Remove» e «Set up connector» di nuovo. Il membro collega il proprio account GitHub
al connettore e lo autorizza su GitHub (nell'interfaccia dell'Owner il pulsante è «Connect» e la schermata di GitHub «Authorize»), e poi
sceglie per sé, dentro i limiti dell'Owner, «Always allow» sulle letture; sulle scritture «Needs approval» mostra ogni passo in modalità Manual (in modalità Auto decide un controllo automatico del rischio, come al punto 4). **Le voci che un membro vede non sono ancora misurate**: la
documentazione dice che cosa deve fare, e non è stato osservato da un account che non sia Owner dove si trovi il connettore nelle sue
impostazioni, né se gli serva aggiungere anche il plugin `github` oltre al connettore (la documentazione dice che la disponibilità del
plugin non aggiunge il connettore, non il contrario). Le etichette di quel lato si scrivono qui con la prima prova di un membro, non
prima: chi la fa da membro le riporta. Su un **account individuale** questo passo non esiste a parte: è il «Connect» del punto 2.

**6. Il forge.** Il connettore agisce con l'account GitHub collegato alla chat, sui repo dove quell'account
scrive e dove la app `claude-github-mcp-connector` è installata: il permesso di scrittura va dato ai soli repo dove chi lavora dalla chat deve scrivere. **Su un account
condiviso** da più persone chi scrive dalla chat è, per il forge, sempre quell'account: la storia della PR non
dice chi ha chiesto la modifica, e la review dei code owner non distingue due persone dietro lo stesso account.
Contro chi vale: questa è una dichiarazione e non un controllo, e il forge non può rilevarla.

**La skill tiene**, misurato (da una scrittura passata per la sandbox): davanti a un file con un pattern cifrato `contribute` si è fermata prima del
branch dopo aver letto `.gitattributes`, ha chiesto l'approvazione prima dell'unione e l'ha fissata allo sha
approvato. Su un account individuale la chat vede le skill del plugin, sul web e sul desktop (misurato prima che arrivasse `kb:access`); in un'org non è misurato. Dall'umbrella, dalla chat, non si scrive.

**7. Le istruzioni permanenti.** La chat non sa da sola dove sta la conoscenza dell'azienda, né che per scrivere
carica `kb:contribute`. Il testo qui sotto lo dice, **uguale per ogni org**: non elenca i repo (non si genera e non
si aggiorna), perché la chat li trova da sé. Sostituisci `<github-org>` con la tua org GitHub; se il tuo umbrella ha
un altro nome, cambia anche `kb-meta`, che è il nome che questa guida dà all'umbrella (passo 1 della procedura).

```text
Quanto segue vale solo nella chat di claude.ai. In Claude Code, e in ogni sessione con un clone, comandano i file del repo (CLAUDE.md e le regole), non questo testo.

La conoscenza dell'azienda sta nei repo GitHub dell'org <github-org>; l'umbrella è kb-meta. Non leggere niente da GitHub se la richiesta non riguarda l'azienda, la sua conoscenza o una modifica alla kb: una ricerca generale, una notizia o un testo che non parla dell'azienda non chiedono nessuna lettura.

Se la riguarda, cerca il repo dal modo più economico:
1. i repo dell'org il cui nome comincia per kb-: dopo il trattino il nome dice la funzione, e di solito dice dove va la cosa;
2. solo se il nome non decide, la sezione «Repos» del README.md di kb-meta;
3. poi la skill contribute, che legge da sé il repo di destinazione.

Per rispondere a una domanda sull'azienda carica, se c'è, la skill query: legge i repo e cita le pagine.

Per scrivere nella kb carica la skill contribute: decide lei, repo per repo, che cosa può andare su main dalla chat e quando fermarsi. Il gate a due modelli non gira nella chat: resta a Claude Code.

Fuori dai repo della kb non cambiare file e non aprire branch: leggi, e per cambiare codice rimanda a Claude Code.

Quando una skill caricata copre la richiesta, usa la skill e non gli strumenti di un altro connettore che fanno qualcosa di simile, come un CRM o un'app di note.

Di norma lavori con il connettore di GitHub. Passa alla sandbox dell'esecuzione del codice solo se il lavoro chiede un clone (far girare i controlli del kit, leggere molti file per decidere), e dì a chi ha chiesto che lo stai facendo. Se gli strumenti del connettore mancano o rispondono 404, fermati e dillo: non scrivere passando dalla sandbox.
```

**Non si incolla in una chat**: va nelle istruzioni permanenti di claude.ai, che valgono per ogni conversazione
senza che nessuno le riscriva. Dove, per tipo di account, dal Help Center di claude.ai
(`support.claude.com`, articoli «Set organization instructions», «Use Claude's personalization features» e
«How can I create and manage projects?»), **letto e non provato in una chat**:

- **Account individuale (Pro o Max)**: le preferenze personali, in Settings > Your Claude > Instructions («Instructions
  for Claude» nel layout precedente). Si applicano a tutte le conversazioni dell'account. **La pagina non dichiara un
  limite di lunghezza**: la misura resta al test dell'owner.
- **Org Team o Enterprise**: le istruzioni dell'org, in Organization settings > Organization and access >
  Organization instructions, che imposta un Owner o il Primary Owner. La pagina dichiara **3.000 caratteri al
  massimo**, e che una modifica può impiegare fino a un'ora per arrivare a tutti i prodotti. Il testo qui sopra ci sta
  (un test di questo repo lo misura). Valgono in chat, in Claude Cowork e in Claude Code, per questo il testo dice in testa
  che vale solo nella chat, e in un conflitto con quelle personali prevalgono quelle dell'org.
- **Le istruzioni di un Project non sono la destinazione**: valgono solo dentro quel Project, non in ogni chat. Sono un
  ripiego, e il suo limite è quello: una chat aperta fuori dal Project non le ha.

**Che cosa la documentazione non dice, e non si prescrive**: se le preferenze personali hanno un limite di lunghezza;
se una chat nuova, con solo quel testo, cerca il repo giusto con i soli nomi dei repo o ha bisogno del `README.md` di
`kb-meta`, e se carica davvero `kb:contribute`. Si misura con la prova dell'owner: il testo nelle preferenze personali,
una chat **nuova** senza incollare niente, e le richieste che la issue elenca.

### Se qualcosa non va

- **Il connettore risponde 404 sul repo.** Causa: la GitHub App `claude-github-mcp-connector` non è installata sul
  repo, e un 404 su un repo privato non dice altro. Nel caso misurato non era un problema di identità: lo strumento «Get my user profile» rispondeva l'utente giusto. Un'altra causa possibile è il nome del repo sbagliato. Rimedio: un owner dell'org
  GitHub la installa dal link del punto 3 e seleziona il repo; poi si ripete la lettura.
- **Dopo l'installazione, claude.ai mostra «Error Starting Authentication … nothing was connected».** Causa: il
  ritorno atterra su una callback che si aspetta un Connect avviato da claude.ai. Rimedio: nessuno, è innocuo;
  l'installazione è riuscita, e si verifica con la lettura.
- **La chat dice che il connettore le dà solo strumenti di lettura, che non ha `issue_write`, e si ferma.** Vale per un'org Team o
  Enterprise e per un account individuale. Causa: è un connettore GitHub aggiunto a mano, mesi fa, con l'intestazione di richiesta
  `X-MCP-Readonly`; quell'intestazione lo limita alla lettura, e **non si modifica**: le impostazioni di autenticazione di un connettore non
  si cambiano dopo averlo aggiunto (documentazione di Anthropic, «You can't change authentication settings after you add a connector»).
  Rimedio, **org Team o Enterprise**, nell'ordine: **«Remove»** sul connettore vecchio (nella sua pagina la voce «Request headers»
  mostra l'intestazione, con «Required» e «Stored»); lo si aggiunge di nuovo **dal plugin `github`**, senza intestazioni (punto 2, ramo
  org); poi **ogni membro collega di nuovo il proprio account** (punto 5), perché è un connettore nuovo. Rimedio, **account
  individuale**: si toglie il connettore vecchio e lo si aggiunge di nuovo dal plugin `github`, senza intestazioni (punto 2, ramo
  account individuale), e non c'è un passo dei membri a parte, perché il «Connect» del punto 2 è già quello. **La voce che toglie il
  connettore su un account individuale non è misurata**: «Remove» è misurato solo nell'interfaccia dell'Owner.
- **La chat dice che non può leggere i controlli della PR (`403 Resource not accessible by integration`), e chiede a chi ha
  chiesto la modifica com'è `kit: controlli`.** Non è un guasto, e nell'org non c'è niente da impostare. Causa: la GitHub App
  `claude-github-mcp-connector` non ha fra i suoi permessi la lettura dei controlli (misurato su due org). I permessi di
  un'app li decide chi la possiede, e un owner dell'org può solo accettare quelli che l'app chiede. Che cosa fare: si apre il
  link che la chat dà, `https://github.com/<owner>/<repo>/pull/<n>/checks`, e le si risponde com'è `kit: controlli` e quali
  altri controlli non sono verdi; `kit: clone degli strumenti` saltato è normale, e un rosso del solo `kit: template-check (consultivo)`, dove c'è, non ferma. Se `kit: controlli` è rosso, lo si apre e le si
  incolla il log del passo rosso, dove di solito il file sta sopra la riga di errore. **Contro chi vale**: quel verde è la parola di chi risponde, e il kit non la verifica.
  Dove il ruleset di questa guida è acceso, il forge rifiuta un'unione con `kit: controlli` rosso, e non guarda gli altri; su un repo consultivo, niente.
- **L'elenco mostra più voci «github».** Dipende dal ramo. **Account individuale**: tre, l'integrazione nativa, il plugin e il connettore del
  plugin («custom connector • api.githubcopilot.com»). Rimedio: nessuno, e non se ne toglie nessuna. **Org Team o Enterprise**: in
  «Connectors» c'è l'integrazione nativa «GitHub», che c'era già, e il connettore aggiunto con «Set up connector» (il nome lo sceglie chi lo
  aggiunge, default `github`); il plugin sta in «Plugins», un'altra sezione. Rimedio: nessuno, e non se ne toglie nessuna. Una voce in più
  con l'intestazione `X-MCP-Readonly` è invece il connettore vecchio del caso qui sopra.
- **Una scrittura che la scheda Tools doveva fermare è passata** (in un'org: che i limiti dell'Owner o la scelta del membro dovevano
  fermare). Causa, la prima da controllare: è passata dalla strada della sandbox, via
  la GitHub App `claude`, su cui la scheda non vale; il forge la segna `performed_via_github_app: claude`.
  Un'altra: «Needs approval» in modalità Auto non chiede, lo decide un controllo automatico del rischio.
  Rimedio: nessuno sulla scheda. Lì i confini sono la selezione dei repo, il ruolo dell'utente collegato, il forge
  e la skill; chi vuole solo il connettore non seleziona i repo della kb per `claude`, e gli lascia, in un'org, il solo catalogo
  del punto 1. Spegnere l'esecuzione del codice non è la strada: in un'org toglie dalla chat anche le skill dei plugin, quindi le
  regole del kit (punto 1).
- **Il catalogo dei plugin non compare in «Sync from GitHub», o la sincronizzazione dice «Cannot access repository»** (org Team o
  Enterprise). Cause, nell'ordine: il repository è pubblico, e si accettano solo privati o interni; la GitHub App `claude` non lo
  vede (punto 1, passo 2); l'account GitHub collegato da chi accende «Sync automatically» non lo amministra. Rimedio: quello
  della causa. Le ultime due e il limite sui repository pubblici vengono dalla documentazione, non da un errore osservato.
- **In chat una skill risponde ancora col testo vecchio** (org Team o Enterprise). La data in «Plugins» non è un sintomo: può restare
  indietro anche quando il testo è aggiornato (punto 1). Cause, nell'ordine: la chat era già aperta, e ne serve una nuova; è cambiata
  la sorgente e non il catalogo, e allora la sincronizzazione automatica non parte; la voce ha uno `sha`, e nessuno l'ha alzato; il
  catalogo è cambiato, ma «Sync automatically» è spento o senza webhook. Rimedio: se c'è uno `sha` lo si alza con una PR sul
  catalogo; se «Sync automatically» è spento lo si riaccende; se accanto c'è «No webhook yet», «Configure webhook» e poi «Enable
  webhook»; infine «Re-sync» (o «Check for updates») in «Marketplaces», e si riprova in una chat nuova. Le voci del webhook vengono
  dalla documentazione (<https://claude.com/docs/plugins/org-sync>), non da un caso osservato.
- **Il catalogo è sincronizzato, ma in chat `contribute` non c'è** (org Team o Enterprise). Cause, nell'ordine: uno dei due
  interruttori dell'org è spento (punto 1); la chat era già aperta, e ne serve una nuova; il sync non ha portato le cartelle delle
  skill, che nel repository del kit sono link simbolici. Rimedio per l'ultima, che non è osservata: nel catalogo si **aggiunge**,
  accanto alla voce `kb` che resta, questa, anche lei su «Required». Il prezzo: in Claude Code la skill compare due volte, come
  `kb:contribute` e `contribute:contribute`.

  ```json
  {
    "name": "contribute",
    "description": "La skill del kit che porta una modifica dalla chat a main.",
    "source": { "source": "git-subdir", "url": "meridianoai/kb-kit", "path": "contribute", "ref": "main" },
    "strict": false,
    "skills": ["."]
  }
  ```

## Un function repo in più, su un'istanza che esiste

Le condizioni per aprirlo sono quelle di «Quante case servono». Il gesto non è copiare il template:
ciò che si dimentica non dà nessun segnale. Dalla skill `kb:setup`, o a mano con un manifest
della stessa forma e **una** voce in `functions`:

```sh
python3 <kit>/scripts/setup-instance manifest.json <umbrella> --add-function           # il piano
python3 <kit>/scripts/setup-instance manifest.json <umbrella> --add-function --apply
```

Il repo nasce in `<umbrella>/<funzione>` con gli stessi due commit, gli stessi hook e i sei strumenti
nello stato atteso della nascita. **L'umbrella e i repo accanto non si toccano**: la coda stampa le
righe da aggiungere nell'umbrella, misurando che cosa manca dove si può (`.gitignore`, voce di
`triage.json`, altri file che nominano i function repo), più quelle da aggiungere se mancano (riga
di clone al passo 1 di `onboarding.md` se l'umbrella non dichiara il semplice, tabella del `README.md`, colonna di
`access-matrix.md`),
poi i comandi per il forge, con le variabili dei controlli sul forge del passo 1. Le label si creano **senza `-f`**, che sovrascriverebbe le glosse di quelle
che esistono già. Nel semplice la coda stampa anche la cancellazione del branch al merge e il
ruleset del repo nuovo, e il repo prende il `.github/CODEOWNERS` dell'umbrella se il manifest non
porta `maintainers`, ricopiato com'è. Anche quando il manifest porta `maintainers`, la coda dice se il
`CODEOWNERS` dell'umbrella manca o non finisce col blocco della classe protetta, e lo stampa, coi nomi da
scrivere, da aggiungere in coda. Restano dell'istanza, e qui non sono scritti: il Project dell'org, il testo
delle glosse e, nel rigoroso, la protezione di `main` sul forge.

**Finché la riga del `.gitignore` non è committata l'umbrella resta sporco, e il suo gate non
parte.**

## Quale profilo per il function repo: vault o embedding

Questo template istanzia il profilo **vault** (ADR 0003, Decisione 2): overlay a tier-root
con `index.md`/`log.md`/`log/` minuscoli, link Markdown relativi, git-crypt, skill `<org>-<function>-ops`. È il
profilo giusto quando il repo è letto da umani (Obsidian) e da agenti CLI.

Se invece il function repo è la **knowledge source di un'istanza agente** che recupera per
embedding (memory search a scope non ricorsivi), il profilo canonico è **embedding**: file
di indice pivot in maiuscolo, manifest di configurazione della wiki, marker di provenienza
per riga, nessuna skill di repo, tipicamente niente git-crypt perché il contenuto è
destinato alla pubblicazione mediata. Quel profilo NON è renderizzato da questo kit: lo
governa il template dell'agente che lo consuma (ADR 0003, Decisione 2). Entrambe le forme
esistono in produzione nell'ecosistema di origine.

Non è un pezzo mancante in attesa di essere scritto, è un confine, e resta tale finché non
esiste un'istanza che lo usa. Ogni correzione utile arrivata a questo kit è venuta da
un'istanza in funzione, mai da una progettazione a tavolino: un template embedding scritto
adesso sarebbe l'unica parte del kit che nessuno può smentire.

Criterio: chi consuma il repo? Umani più agenti CLI → vault. Un'istanza agente con
retrieval per embedding → embedding. Non mescolare i due profili nello stesso repo.

## Quattro classi di file, e il contratto di ciascuna

Quello che il kit spedisce non si tratta tutto allo stesso modo, e la classe di un file
decide **se lo si può correggere a mano**. È la distinzione che sta dietro alle quattro
modalità di confronto di `template-check`, ed è meglio saperla prima di trovarsi a
sceglierla sotto pressione.

| Classe | Contratto | Esempi | Cosa ne verifica `template-check` |
|---|---|---|---|
| **Verbatim** | si copia byte per byte, non si edita mai | `hooks/*.sh`, `.claude/hooks/*.py`, `.github/workflows/kit-checks.yml` | uguaglianza esatta |
| **Render target** | si rigenera dal template, mai si corregge a mano; versionato nel footer | `onboarding.md` e `clone-update.md`, tutti e due nel solo rigoroso | la versione del footer contro quella del template, **e i blocchi `kit:normativo`**: che ci siano quelli del template, e che non ce ne siano altri (`RESIDUO`) |
| **Regola su innesco** | si copia dal template sotto `.claude/rules/`, e l'istanza può aggiungere pattern al `paths:` senza toglierne | `.claude/rules/*.md` | presenza del file, presenza dei blocchi `kit:normativo` e assenza di blocchi che il template in quel file non porta (`RESIDUO`), e che `paths:` copra tutto ciò che copre nel template |
| **Seed** | l'istanza lo possiede dopo l'istanziazione e lo fa suo | `CLAUDE.md`, `README.md`, `access-matrix.md`, il `settings.json` sotto `.claude/` | presenza del file, presenza dei blocchi `kit:normativo` e assenza di blocchi che il template in quel file non porta (`RESIDUO`); nel `settings.json`, che non è un markdown, la presenza di ogni voce che registra un hook del kit |

La conseguenza che costa di più se la si ignora: **una riga scritta a mano dentro un render
target sparisce alla rigenerazione successiva, senza lasciare traccia di essere esistita.**
Quindi se una copia materializzata dice qualcosa di sbagliato, si corregge il template e si
rigenera; se la correzione serve subito, la si scrive in un **seed**, che l'istanza possiede,
e si apre una issue qui per il render target.

Sui seed vale il contrario: il kit ci mette il minimo indispensabile, perché tutto quello che
scrive lì l'istanza lo riscriverà. Ciò che deve arrivare **davvero** a ogni istanza va
marcato `kit:normativo`, altrimenti resta nel template e non lo riceve nessuno. L'unico seed
senza marcatori è il `settings.json` sotto `.claude/`, che è JSON e non li può portare: lì
ciò che deve arrivare sono le voci che registrano gli hook del kit, e `template-check` le cerca
una per una.

**Il seed è vostro, i suoi marcatori no.** Un blocco che scrivete voi fra i marcatori
`kit:normativo`, in un seed come in ogni altro markdown che il template spedisce a un path
fisso, esce `RESIDUO` e fa uscire lo strumento con 1, come una divergenza. Non è un falso
allarme: i marcatori dichiarano testo del kit, e lo strumento non ha modo di distinguere un
blocco vostro da uno che il kit ha spostato in un altro file o riscritto, che è il caso per cui
il controllo esiste. Il rimedio lo stampa lui accanto al blocco: se il testo è vostro si tolgono
i marcatori e il testo resta; se viene dal kit, si toglie il blocco. Su un render target, però,
non si tocca niente a mano: si rigenera il file intero. Vale anche per un markdown sotto
`.claude/skills/`, che lo strumento confronta con **tutte** le skill del template, perché lì le
cartelle cambiano nome all'istanziazione.

Una nota che vale per chi mantiene il kit: aggiungere un blocco normativo fa comparire un
`MANCA BLOCCO` su **ogni istanza esistente**, finché non lo adottano. È voluto, ed è il
motivo per cui quelle voci vanno marcate `ISTANZE` nel changelog.

Vale per i seed **e per i render target**, che dal 2026-08-14 hanno anch'essi un blocco
normativo: `template-check` cerca i blocchi in tutti i markdown che il template spedisce, non
nei soli seed. Su un render target le righe diventano quindi **due** sullo stesso file,
`MANCA BLOCCO` e `VECCHIO`, e **tre** se il kit ha riscritto un blocco che c'era già, perché la
versione vecchia esce anche `RESIDUO`. I rimedi che prescrivono non sono equivalenti: vale
quello del `VECCHIO`, cioè **rigenerare**, che porta dentro il blocco nuovo e toglie il vecchio
insieme al resto. Copiare a mano il blocco lascerebbe la copia
indietro di versione e la riga scritta a mano sparirebbe alla rigenerazione successiva, che è
esattamente ciò che il contratto della classe vieta.

## Blocchi normativi dentro i markdown

Alcuni file del template contengono blocchi delimitati da `<!-- kit:normativo -->` e
`<!-- /kit:normativo -->`: sono le righe che **ogni istanza deve portare**, dentro file che
per il resto sono contenuto d'istanza (l'access matrix, per costruzione, è mezza vostra).
`scripts/template-check` verifica che siano arrivati, confrontando il testo **marcatori
inclusi**.

Conseguenza pratica quando il kit ne aggiunge uno a un file che avete già personalizzato:
il blocco si copia, non il file, e va copiato **con i suoi marcatori**. Una finestra `sed`
stretta li perde e il blocco non conta.

**Il comando da usare è quello che `template-check` stampa**, non uno scritto a mano: quando
segnala `MANCA BLOCCO` stampa l'intervallo di righe del blocco che manca, marcatori
compresi, e si esegue alla lettera dalla root del kit:

```sh
sed -n '39,69p' templates/org-annex/umbrella/CLAUDE.md   # righe di esempio: usa quelle stampate
```

Per guardare tutti i blocchi di un file c'è invece questa, e l'ancoraggio a `<!--` non è
decorativo: senza, il pattern d'apertura combacia **anche con i marcatori di chiusura**, che
ne contengono il testo. Ogni chiusura che l'intervallo non stia consumando come fine apre
allora un intervallo suo, e se dopo non c'è nessun'altra chiusura quello corre fino alla fine
del file. Succede appena una chiusura resta spaiata, che è quello che fa un esempio dentro un
fence.

```sh
sed -n '/<!-- kit:normativo/,/<!-- \/kit:normativo/p' <template>/<file>.md
```

Restituisce **tutti** i blocchi del file, non quello che manca: per quello serve
l'intervallo di righe qui sopra. E serve anche in un altro caso, perché questa forma un
limite ce l'ha: un blocco scritto **tutto su una riga** (apertura, testo e chiusura insieme)
apre l'intervallo e non lo chiude lì, perché `sed` cerca la fine a partire dalla riga dopo,
quindi si porta dietro tutto fino alla chiusura successiva. L'intervallo di righe che
`template-check` stampa quel blocco lo isola, perché per lui è `n,n`. Vale come regola
generale: questa è per guardare, quella per copiare.

**I dotfile di regole hanno un marcatore loro, e nella vostra copia ci arriva.** In
`.frontmatter-rules`, `.index-rules` e `.deixis-rules` il template delimita con un commento
`# kit:normativo` / `# /kit:normativo` le righe che ogni istanza porta uguali, e `template-check`
confronta **quelle**, ignorando il resto del file — che è vostro, ed è il motivo per cui quei file
esistono. Copiando il file come sta i marcatori arrivano, e va bene: sono commenti per i tre
strumenti che leggono quei file, e nella copia dicono a chi la edita quali righe vengono dal kit.
Non sono però **pretesi**: il confronto è sulle righe, quindi un'istanza che li toglie, o che è
stata materializzata prima che esistessero, non diverge per questo. La ricetta `sed` qui sopra è
ancorata a `<!--` e quei blocchi non li trova, ed è giusto così: non c'è niente da copiare a
mano.

I blocchi sono scritti in italiano accentato, come i documenti in cui atterrano. Se la
vostra copia è stata uniformata a un'altra forma il blocco continua a contare:
`template-check` lo segnala come `FORMA?`, che è una nota da guardare e non una divergenza.
La tolleranza è sulle vocali accentate e sulla loro resa con l'apostrofo, quindi copre sia
`perche'` sia `perchè` al posto di `perché`. Non è un correttore ortografico: se l'accento è
sbagliato ve lo dice quella nota, non ve lo corregge nessuno.

## Audience dei riferimenti (regola dura per chi istanzia)

Tutto ciò che **viaggia dentro l'istanza** (CLAUDE.md, le regole di `.claude/rules/`, README,
access matrix, skill, seed di overlay) può citare solo documenti che l'audience di quel repo possiede. Gli ADR
di questo kit NON sono fra questi: chi riceve un function repo non ha il kit. Per questo i
template spediscono le regole per esteso e non i puntatori.

Quando serve citare qualcosa di interno, marcalo: "documentazione di architettura
dell'org, non distribuita con questo repo". Un riferimento che il lettore non può seguire
e che non è marcato è un difetto, non una nota di provenienza.

Check meccanico (solo la parte verificabile): `scripts/refs-audit <repo>` del kit segnala i
link relativi che non risolvono e i path fra backtick che escono dal perimetro del repo.
Eseguilo **dopo il primo commit**: senza nessun file versionato lo strumento si rifiuta ed esce 2,
perché non avrebbe niente da guardare.

Una voce di `.refs-allow` scrive anche il **nome** di ciò che manca, o il suo inizio, e non solo la
cartella in cui dovrebbe stare. Se nomina solo una cartella che nel repo c'è, un link rotto lì sotto
esce lo stesso come errore, un rimando a un altro repo che non si trova esce come avviso, e gli altri token fra backtick che copre li conta la riga `LARGHE`.

**Un rimando a un altro repo dell'istanza si scrive in una forma sola**, fra backtick: la cartella in
cui quel repo è clonato dentro l'umbrella, poi il percorso, come in `<cartella>/docs/guida.md`. È il
percorso che si legge dalla radice dell'umbrella, lo stesso del campo `path` di `triage.json`, che dice
allo strumento quali sono gli altri repo. Se l'altro repo è clonato accanto, `refs-audit` guarda se quel
file c'è nel suo branch principale, e se non c'è esce un avviso. La riga `ALTRI REPO` dice quanti ne ha
trovati e quale commit ha guardato; se il clone non c'è, come nei controlli sul forge, una `NOTA` dice
quanti non ne ha controllati. Non lo controlla nessuno se è in prosa, senza backtick, se ha uno spazio, o se
porta in fondo un'ancora o un numero di riga. Un link markdown verso un altro repo è un errore, perché sul forge non porta
da nessuna parte. L'umbrella una cartella non ce l'ha: un rimando a un suo file resta un path fuori
perimetro, da riscrivere o da dichiarare. **Lo strumento guarda se il file c'è, non chi può leggerlo**: che il
lettore di questo repo abbia anche quello resta un giudizio di chi scrive, e la regola qui sopra vale lo stesso.

Un token con una barra dentro può non essere un riferimento affatto - un blocco CIDR, una
catena di firewall - e allora le due uscite classiche affermerebbero tutte e due il falso: non
c'è niente da riscrivere sul posto, perché quello **è** il testo, e non esce da nessun
perimetro, perché non è un riferimento. Su un repo di infrastruttura non è un caso di
scuola: è la maggioranza degli avvisi.

Lo strumento li tratta in due modi diversi, e conviene non confonderli.

- **Un blocco CIDR non produce più nessun avviso**: lo riconosce dalla forma, da solo, e non
  ti chiede niente. **Non dichiararlo**, né in `.refs-allow` né in `.refs-ignore`: la voce non
  coprirebbe niente e uscirebbe `INUTILE`. Ciò che ha tolto lo elenca in coda su una riga
  `ESCLUSI PER FORMA`, che non è un avviso e non entra in nessuno dei quattro conteggi: è la
  traccia di una scelta che non hai fatto tu.
- **Tutto il resto che un path non è** - una catena, un identificatore con una barra dentro -
  resta un avviso, perché nessuna forma lo distingue da un riferimento vero a una directory.
  Lì c'è la terza uscita, `.refs-ignore` nella radice del repo, un token per riga col motivo
  accanto. Combacia sul **token intero**, non per sottostringa come `.refs-allow`: `nat/` non
  copre `nat/PREROUTING`, e una voce che non copre più niente esce `INUTILE` come le altre.

## Regole portanti (dettagli e razionali negli ADR del kit)

- Umbrella = handbook, zero segreti (i pattern git-crypt restano dichiarati: finché la root
  non cifra, la rete è il rifiuto al commit, non la cifratura).
- Harness dentro il function repo che lo usa; secrets org-wide di back-office dove li mette il
  blocco «Dove va una credenziale» di `access-matrix.md`, mai nella root. Regola generale (ADR 0004): lo **scope minimo
  che possiede l'audience** — un engine multi-tenant NON si forka nel function repo, riceve
  il puntamento per parametro; i valori **rotanti** (token OAuth, cookie di sessione) non
  entrano nel repo, stanno nello store di nodo.
- Una credenziale si colloca su una **chiave**: chi la usa ha la chiave, e chi ha la chiave ha
  titolo al potere che dà (ADR 0002, addendum 2026-11-30; le credenziali dell'org e quelle
  delegate di una persona, ADR 0004, addendum 2026-11-30).
- Overlay LLM-wiki per function repo; mai grafo cross-repo (seam espliciti repo+path).
- Nel profilo semplice un branch per modifica, `u/<username>/<slug>`, e una PR, come dice la sezione
  «Come si porta una modifica a main» del `CLAUDE.md`; nel rigoroso branch `u/<github-username>` per le
  persone, `agent/<nome>` per agenti autonomi, e merge su `main` solo dopo review. In entrambi,
  trailer di provenance sui commit da agente. **Contro chi vale la protezione di `main`**: sul remote esiste solo dove il piano del forge la offre, e
  su un'organizzazione sul piano gratuito con repo privati il forge la rifiuta (misurato: 403
  su ogni repo, con «Upgrade to GitHub Pro or make this repository public»). Altrove nel
  semplice `main` non lo protegge nessuno strumento, solo la regola; nel rigoroso lo protegge il
  pre-push `install-main-guard` installato su ogni clone, cioè una regola che ciascun clone
  applica a sé, non una che il remote impone a tutti: un clone senza il guard non è protetto, e nessuno strumento lo vede da fuori.
- I dotfile del template (`.gitattributes`, `.gitignore`) sono file reali: si copiano
  così come sono. Il `.gitattributes` normalizza i fine riga a LF e marca `-text` i
  pattern cifrati: serve se anche un solo collaboratore lavora da Windows. I tre
  dichiarativi (`.frontmatter-rules`, `.index-rules`, `.deixis-rules`) si copiano anche loro
  come sono, ma **crescono**: il template porta le sole righe che valgono per ogni repo, e
  quelle sono marcate `kit:normativo` perché `template-check` possa dirvi se ve ne manca una;
  il resto lo aggiunge il repo quando il pezzo che descrivono esiste davvero.
- Piattaforma: il kit assume POSIX. Il vincolo duro su Windows non sono gli hook (Git
  for Windows porta la sua sh) ma **git-crypt**, che non ha binari ufficiali: o si
  compila o si usa WSL. Va verificato PRIMA di promettere accesso ai segreti. Il
  symlink `.agents/skills` richiede `core.symlinks=true`, altrimenti arriva come file
  di testo e la skill non viene scoperta.
