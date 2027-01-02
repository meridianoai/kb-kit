# Glossario

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi incontra una parola del kit e non trova nessun posto in cui sia definita.

**Che cosa entra qui**: un termine che il kit spedito usa in **più di un componente** e che non
definisce da nessuna parte. Che cosa **non** entra: come si fa una cosa. Ogni voce dice che cos'è
un termine e dove vive nel kit; le regole stanno nel documento che le possiede, e una regola
scritta anche qui sarebbe una seconda casa che diverge dalla prima.

Ordine alfabetico.

**access matrix** — in un'org, le tabelle che incrociano ruoli e function repo, chiavi e chi le ha,
servizi con la credenziale custodita (o nessuna), owner e break-glass, insieme al registro delle
chiavi concesse; in una kb personale con più tier, la mappa dei tier: chi legge
ciascuno, che cosa ci va, da quali segni si riconosce un materiale che gli appartiene, e chi ha la
chiave di un tier che ha altri lettori. In tutte e due vincola la scelta dell'audience nel triage,
se chi lo esegue la apre: la skill di triage non dice ancora di aprirla.
*Dove vive nel kit*: `templates/org-annex/umbrella/access-matrix.md` e
`templates/personal-umbrella/access-matrix.md`.

**access-lattice** — il criterio di **copertura** di una credenziale usata da più funzioni: va
sotto una chiave che hanno tutte. Da sola non sceglie: fra le chiavi che coprono decide il
**contenimento**. *Dove vive nel kit*: `templates/org-annex/umbrella/access-matrix.md`.

**area sensibile** (`kit-sensitive`) — una cartella in cui i documenti sono quasi sempre riservati, e che
il repo dichiara tale con quell'attributo nel `.gitattributes`. L'attributo non cifra: fa rifiutare al
pre-commit, sui cloni con gli hook attivi, un file che lì entrerebbe in chiaro, e lo fa segnalare al controllo sul forge, quando è
già entrato, e a `crypt-audit --index`. *Dove vive nel kit*:
`docs/encryption.md`.

**`kit-declassified`** — l'attributo del `.gitattributes` con cui chi risponde di un documento dichiara che non è più riservato:
`/<path> kit-declassified=<id del testo>`. Vale per quel file con quel testo. Senza, sui cloni sbloccati con gli hook attivi, il commit che
toglie il livello a un file riservato di norma si ferma: è una difesa dalla distrazione, coi suoi limiti. *Dove vive nel
kit*: `docs/encryption.md`, «Togliere il livello a un file».

**audience** — l'insieme di persone che può vedere un materiale. È l'unica delle tre condizioni che
**obbliga** ad aprire un repo a parte, un function repo in un'org o un tier in una kb personale,
perché git concede il clone per repo (per i soli segreti basta una named key). *Dove vive nel kit*: `templates/org-annex/README.md`,
`docs/organization.md` e `templates/personal-tier/CLAUDE.md`.

**blocco normativo** (`kit:normativo`) — le righe che ogni istanza porta uguali dentro un file che
per il resto è suo. Uno strumento del kit verifica che siano arrivate, marcatori compresi. *Dove
vive nel kit*: `templates/org-annex/README.md`.

**contenimento** — la seconda condizione con cui si colloca una credenziale, accanto alla
copertura: **chi ha la chiave sotto cui sta ha titolo al potere che dà**, cioè può fare sul servizio
ciò che la credenziale permette per il proprio ruolo. Serve perché una credenziale cifrata è di
chiunque abbia la chiave, storia compresa, e si toglie solo ruotandola presso il servizio. È il
principio del need-to-know applicato alle chiavi. *Dove vive nel kit*:
`templates/org-annex/umbrella/access-matrix.md`, blocco «Dove va una credenziale».

**content owner** — chi decide che cosa è vero nel contenuto di un function repo: un nome di
persona, dichiarato nella sezione «Content ownership». Non è il node ownership, che dice da quale
macchina si scrive, e non è l'owner dell'istanza, che concede gli accessi: possono essere la
stessa persona, e non devono. *Dove vive nel kit*: `templates/org-annex/function-repo/CLAUDE.md`,
e `docs/curation.md`.

**contratto di deposito** — l'insieme dei campi di frontmatter che un file portato da un sistema
dichiara nel proprio corpo: `source_*`, che è macchinario condiviso e ha un elenco chiuso, e
`retrieved_*`, che è il verbale di una lettura e ha un elenco aperto. *Dove vive nel kit*:
`templates/org-annex/function-repo/.claude/rules/intake.md`, e `docs/flow.md` per la fase in cui si usa.

**coverage** (watermark) — la riga `coverage: <sha>` in coda a una voce `ingest` del journal: dice
fin dove le fonti sono state esaminate. *Dove vive nel kit*:
`templates/org-annex/function-repo/CLAUDE-strict.md` (il testo del profilo rigoroso: il semplice non
lo prescrive), e `docs/curation.md`.

**credenziale delegata** — una credenziale che agisce a nome di una persona e con i suoi permessi
(un token OAuth a tre parti, un token personale), contro una **dell'org**, che agisce come
un'identità di servizio dell'org e sopravvive all'uscita di chiunque. Una delegata si dichiara tale
nell'access matrix, col nome di chi l'ha data. *Dove vive nel kit*:
`templates/org-annex/umbrella/access-matrix.md`, tabella «Servizi e credenziali».

**cura** (la fase) — il passaggio dallo strato 0 al documento curato, cioè il punto in cui il
materiale smette di riprodurre e comincia ad affermare. *Dove vive nel kit*: `docs/curation.md`.

**edge** (e il **registry**) — un arco tipizzato del grafo, con la sua provenienza e il suo peso; il
registry è il file append-only in cui gli archi promossi vivono, ed è la fonte di verità del grafo.
*Dove vive nel kit*: `ingestion/references/pipeline-contract.md`.

**engine skill** — una skill multi-tenant, che opera su più istanze e vive fuori dai repo su cui
lavora, ed esegue comandi e strumenti su un clone. Le sei del kit sono quella di istanziazione,
quella di aggiornamento, quella di triage, quella di cura, quella di ingest e quella degli accessi. Il plugin ne porta
altre due che vivono fuori dai repo come loro ma non sono engine, e sono le due che servono in
chat: quella di contributo (`kb:contribute`), che ci porta le regole con cui una modifica arriva a
`main`, e quella di lettura (`kb:query`), che risponde a una domanda citando le pagine. *Dove vive nel kit*: `setup/README.md`,
`update/README.md`, `triage/README.md`, `curation/README.md`, `ingestion/README.md`, `access/README.md`, e per le
altre due `contribute/README.md` e `query/README.md`.

**fold** — la lettura del registry che riduce la storia di un arco al suo stato corrente: per ogni
arco vince l'ultima operazione, il primo inserimento fissa la data di creazione e l'ultimo fissa la
data dell'ultimo avvistamento. *Dove vive nel kit*: `ingestion/references/pipeline-contract.md`.

**function repo** — un repo per funzione dell'org, autosufficiente: contenuto, harness, credenziali
e skill della funzione stanno lì dentro. *Dove vive nel kit*:
`templates/org-annex/function-repo/`, e `templates/org-annex/README.md`.

**harness** — gli strumenti con cui si lavora il contenuto di un repo: script, credenziali,
configurazione, skill. Non è conoscenza, e sta fuori dal grafo. *Dove vive nel kit*:
`templates/org-annex/umbrella/README.md`, e `docs/model.md`.

**index-first** — la proprietà per cui `index.md` è il primo file che si legge, prima di ogni
interrogazione e di ogni ingest, perché è il catalogo dell'overlay. *Dove vive nel kit*:
`ontology/ontology.md`, e `docs/model.md`.

**ingest** (e **ingestion**) — la costruzione **automatica** del grafo di relazioni tipizzate a
partire da materiale già entrato. Non è il triage, che è la porta d'ingresso, e non è
`ingest-audit`, che è uno strumento di misura: i due nomi si somigliano e i due oggetti non si
conoscono. *Dove vive nel kit*: `ingestion/README.md`, e `docs/flow.md`.

**`ingest-audit`** — uno strumento che guarda `index.md` e il journal di un repo e dice quali fonti
nessuno ha indicizzato; e, dove il repo dichiara i suoi archivi, quali originali sono fuori posto. **Non ha niente a che vedere con il motore di ingestion**, e nessuno dei due
sa dell'altro: i nomi si somigliano e le cose no. *Dove vive nel kit*: `scripts/ingest-audit`, e
`docs/curation.md` per i suoi esiti.

**journal** (`log/`, `log.md`) — il registro di un repo, una voce per operazione, con un prefisso
datato e parseabile: in un function repo un file per voce in `log/`, dopo le voci di prima in
`log.md`; in un tier personale `log.md`, append-only. *Dove vive nel kit*: `ontology/ontology.md`.

**key holder** — chi detiene una chiave con cui si decifrano i file di un repo. La distinzione che
rende necessaria una tabella: lo strumento di cifratura registra **fingerprint, non persone**, e
l'associazione con la persona non esiste da nessun'altra parte. *Dove vive nel kit*:
`templates/org-annex/umbrella/access-matrix.md`.

**linker** — il turno di modello che sta in mezzo alla pipeline di ingest: legge il materiale nuovo
e **propone** archi tipizzati attraverso una CLI validata, senza mai scrivere nel registry. *Dove
vive nel kit*: `ingestion/README.md`, `ingestion/references/pipeline-contract.md`.

**manifest** (`triage.json`) — il file che l'istanza scrive per sé e che il kit non spedisce
compilato (il template dell'umbrella personale ne porta lo scheletro): dice
alla skill di triage quali repo esistono e che cosa ciascuno accetta, e alla skill di cura quale sia
lo strato curato di ogni repo. Lo leggono anche il review gate e `scripts/refs-audit`. *Dove vive nel kit*:
`triage/references/manifest.md`.

**named key** — una chiave di cifratura **con un nome**, distinta da quella di default, che copre
un sottoinsieme dei file cifrati di un repo: serve quando un repo con segreti ha key holder che non
devono vederli tutti. Quella di nome `confidential` è il secondo livello di cifratura, per i file
`*.confidential.*`. *Dove vive nel kit*: `templates/org-annex/umbrella/access-matrix.md`, e
`docs/encryption.md`.

**novelty** — la fase deterministica che sta **davanti** al linker: confronta l'impronta di ogni
unità di materiale con quella del giro precedente e passa al modello solo ciò che è nuovo o
cambiato. *Dove vive nel kit*: `ingestion/references/pipeline-contract.md`.

**overlay** — lo strato 2 di un repo: `index.md`, il journal e le pagine di entità e concetto. È
l'unico strato in cui gli agenti scrivono da soli, e **linka invece di duplicare**. Un overlay si
può **ritirare**: restano `index.md` come catalogo del curato e il journal, e le pagine no. *Dove vive
nel kit*: `templates/org-annex/umbrella/README.md`, e `docs/model.md`.

**profilo** (vault / embedding) — la convenzione con cui un repo tiene il proprio overlay. **Vault**
è quello che i template di questo kit istanziano, per repo letti da persone e da agenti a riga di
comando; **embedding** è quello dei repo che fanno da fonte a un'istanza agente con recupero per
embedding, e lo governa il template dell'agente che lo consuma. *Dove vive nel kit*:
`templates/org-annex/README.md`, e `docs/model.md`.

**promote** — il passaggio di un arco dall'area di staging al registry, dopo che il verificatore lo
ha ricontrollato. È anche il nome del sottocomando che lo esegue. *Dove vive nel kit*:
`ingestion/references/pipeline-contract.md`.

**archivio** — il posto fuori da git in cui stanno documenti, immagini, registrazioni ed esportazioni, che
il repo dichiara in `.kit-archives`. *Dove vive nel kit*: `docs/organization.md`, «Gli archivi».

**`_raw/`** — la cartella dello strato 0 nel layout che il kit spedisce: l'elenco degli originali
(`originals.md`) e i testi che entrano per intero, esclusi dal grafo e dall'indice per convenzione e per la configurazione del vault, non da uno
strumento. *Dove vive nel kit*: `ontology/ontology.md`, sezione «Regola `_raw/`», e `docs/model.md`.

**render target** (o **documento derivato**) — una classe di file: si rigenera dal template e non si
corregge a mano, e porta nel proprio piè di pagina la versione da cui deriva. I due nomi sono la
stessa classe: il primo è del template, il secondo è quello che usa lo strumento di confronto. *Dove
vive nel kit*: `templates/org-annex/README.md`.

**retire** — l'operazione che nasconde un arco senza cancellarne la storia: un inserimento
successivo lo fa riapparire con la sua data di creazione originale. *Dove vive nel kit*:
`ingestion/references/pipeline-contract.md`.

**review gate** — il controllo che nel profilo rigoroso sta fra un branch e `main` (nel semplice ci
stanno i controlli del kit sul forge): uno stadio deterministico che
classifica i file toccati dal diff, e una review fatta da un modello. *Dove vive nel kit*:
`docs/gate.md`.

**seam** (fra repo) — il punto in cui un riferimento esce dal repo, nella forma `repo + percorso`, e
nessuno strumento lo segue: lo segue una persona. Se è scritto fra backtick, cartella del repo e
percorso, `scripts/refs-audit` controlla che il file ci sia, dove l'altro repo è clonato e `triage.json` lo elenca. Non è un link rotto, è un confine dichiarato.
**La stessa parola ha altri due usi nel kit, che non sono questo**: nel motore di ingestion il
«extraction seam» è il punto in cui un host inietta il proprio vocabolario, e negli strumenti di
audit il «seam» di un banco è il punto in cui un test sostituisce una dipendenza. *Dove vive nel
kit*: `templates/org-annex/function-repo/CLAUDE.md` per il primo,
`ingestion/references/pipeline-contract.md` per il secondo.

**seed** (classe di file) — un file che l'istanza possiede dopo l'istanziazione e fa suo; il kit ci
mette il minimo indispensabile, perché tutto ciò che ci scrive l'istanza lo riscriverà. *Dove vive
nel kit*: `templates/org-annex/README.md`.

**seed** (voce di journal) — la voce che chiude un giro di triage: una per sessione e per repo di
destinazione, con i file entrati e quelli considerati e non entrati. *Dove vive nel kit*:
`templates/org-annex/function-repo/.claude/rules/intake.md`, e `docs/curation.md`.

**skill di template** — una skill legata all'harness di un repo, che viaggia col clone e che
quel repo possiede. È l'altra specie rispetto alla engine skill. *Dove vive nel kit*:
`templates/org-annex/README.md`.

**soglia** (di sensibilità) — il confine, dichiarato da ciascun function repo o tier nel proprio
`CLAUDE.md`, fra ciò che quel repo tiene in chiaro e ciò che tiene sotto un pattern cifrato, e a quale
dei due livelli (`.secret.`, `.confidential.`). Non è
universale: dipende dall'audience di quel repo. *Dove vive nel kit*:
`templates/org-annex/function-repo/CLAUDE.md` e `templates/personal-tier/CLAUDE.md`.

**staging** (del triage) — la cartella unica nella radice dell'umbrella, ignorata da git, in cui il
materiale si lascia cadere prima che sia decisa la sua destinazione. *Dove vive nel kit*:
`templates/org-annex/function-repo/.claude/rules/intake.md`, e `docs/flow.md`.

**staging** (della pipeline) — tutt'altra cosa: l'area di scratch in cui il linker deposita gli
archi che **propone**, e da cui il verifier li ripesca; il registry non la vede finché il verifier
non promuove. I due staging non si incontrano mai. *Dove vive nel kit*:
`ingestion/references/pipeline-contract.md`, e `docs/ingestion.md`.

**strato 0 / 1 / 2** — gli originali immutabili, il contenuto curato, l'overlay. *Dove vive nel
kit*: `docs/model.md`.

**strato curato** — lo strato 1: i documenti che **affermano** qualcosa per conto del repo. È
l'unico dei tre in cui un documento afferma. *Dove vive nel kit*: `docs/curation.md`.

**tier** (della kb) — una partizione per audience di una kb personale, con un solo scrittore, un
proprio vault e, se lo ha, un proprio overlay. I confini di tier non si attraversano mai con un grafo. *Dove
vive nel kit*: `templates/personal-tier/README.md` e `templates/personal-tier/CLAUDE.md`.

**tier** (del review gate) — tutt'altra cosa: la classe di rischio di un file toccato da un diff,
**auto** o **human**, che decide se il merge può essere automatico, insieme al **livello**.
*Dove vive nel kit*: `docs/gate.md`.

**livello** (del review gate) — quanto costa a un diff arrivare al merge: 1, un revisore e merge
del gate; 2, un revisore e merge di una persona; 3, due revisori dentro il tetto e merge di una
persona. Lo decide la politica che l'istanza dichiara nella chiave `gate` di `triage.json`, una
mappa da quattro **classi** di file (`dominio`, `curato`, `harness`, `cancellazione`, che
raffinano i due tier) a un livello. *Dove vive nel kit*: `docs/gate.md`, «Quanto costa un diff».

**triage** — la porta d'ingresso **umana** del materiale: tre decisioni in ordine, deposito nello
strato 0, voce di journal, PR. È propose-first. *Dove vive nel kit*: `triage/README.md`, e
`docs/flow.md`.

**umbrella** — il repo handbook che contiene gli altri repo come cloni annidati. In un'org:
struttura, convenzioni, mappa dei repo, profilo, access matrix. In una kb personale: la radice
della kb, con l'instradamento delle sessioni, l'access matrix dei tier, il manifest del triage e lo
staging, e senza regole di contenuto, che stanno nei tier. Zero segreti, e nessun overlay. *Dove
vive nel kit*: `templates/org-annex/umbrella/README.md` e `templates/personal-umbrella/README.md`.

**`[UPSTREAM]`** — la marcatura con cui il review gate classifica un rilievo che riguarda materiale
che il repo in review non possiede, cioè che viene dal kit. Non entra nel verdetto, e l'azione che
prescrive è una segnalazione al kit invece di una correzione sul branch. *Dove vive nel kit*:
`docs/gate.md`.

**verbatim** (classe di file) — una classe di file: si copia byte per byte e non si edita mai.
*Dove vive nel kit*: `templates/org-annex/README.md`.

**verifier** — la fase deterministica che sta **dietro** il linker: ricontrolla ogni arco proposto
contro le regole che il modello doveva seguire e che non gli si è mai creduto di aver seguito.
*Dove vive nel kit*: `ingestion/references/pipeline-contract.md`.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del kit,
che non viaggiano con questo repository: `adr/0001-architettura-llm-wiki.md`,
`adr/0002-multi-person-distribution.md`, `adr/0005-intake-triage.md`,
`adr/0008-curated-layer-standard.md` e `adr/0012-deposit-provenance-contract.md`.

Un documento del perché viaggia invece con questo repository e si legge: `ontology/ontology.md`.
