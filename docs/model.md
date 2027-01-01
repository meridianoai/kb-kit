# Il modello: tre strati, i muri del grafo, e che cosa vede una sessione

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi deve decidere dove mettere qualcosa, e a chi vuole capire perché un agente non
trova un file che nel repo c'è. È la tappa 1 del percorso di `docs/guide.md`, e si legge prima di
istanziare.

## Tre strati, e chi scrive in ciascuno

Il modello ha **tre** strati e non due. Il pattern da cui deriva ne ha due — originali, poi wiki —
perché assume che l'umano curi solo le fonti e che il modello faccia tutta la sintesi. Qui in mezzo
c'è uno strato che quel pattern non ha: la cura umana di qualità, che è l'input del grafo invece di
esserne il prodotto.

| strato | che cos'è | chi lo scrive | rispetto al grafo |
|---|---|---|---|
| 0 — originali | i documenti, gli export, le immagini così come sono arrivati: stanno in un archivio, e in `_raw/` c'è il loro elenco | nessuno: è immutabile | escluso |
| 1 — contenuto curato | i documenti che **affermano** qualcosa per conto del repo | l'umano, o un agente che passa da review | è l'input |
| 2 — overlay | `index.md`, il journal (`log/`, `log.md`) e le pagine di entità e concetto | anche gli agenti, ed è l'unico strato dove lo fanno da soli | è il grafo |

Accanto ai tre c'è una quarta cosa che non è conoscenza e sta **fuori** dal grafo: l'**harness**
operativo di un function repo — gli script in `tools/`, le credenziali, le skill di repo, la
configurazione. È lo strumento con cui si lavora il contenuto, non contenuto esso stesso.

I **domini di scrittura** ne discendono, e sono la regola che un'istanza applica ogni giorno: gli
agenti scrivono soltanto lo strato 0 e l'overlay; lo strato curato lo scrive l'umano, o ci arriva
passando da una review.

## In git entra testo, e gli originali stanno in un archivio

Un file resta fuori da git se è un binario, se è materiale così com'è arrivato da fuori, o se si rigenera da
ciò che la kb contiene già. Sta in uno degli archivi che il repo dichiara in `.kit-archives`, e in
`_raw/originals.md` una riga dice che cosa contiene, quando serve aprirlo, in quale archivio e dove, e lo
sha256. Un originale in git lo scarica ogni clone, git non ne mostra le differenze, e toglierlo non lo toglie
dalla storia.

La regola per esteso, con i casi particolari, è in `templates/org-annex/function-repo/.claude/rules/intake.md` e
nel `CLAUDE.md` di `templates/personal-tier/`; come si sceglie un archivio, in
[organization.md](organization.md), «Gli archivi». Il pre-commit del kit, dove gli hook sono attivi, rifiuta un
binario aggiunto a un repo che ha quel file. Un repo che ne versiona già si usa come prima.

## Perché lo strato 0 è immutabile

Il proprietario dello strato 0 è **nessuno**: gli originali si depositano e non si toccano più. All'elenco
si aggiungono righe, e portare un originale in un archivio, a copia verificata, ne cambia il posto e non il contenuto.
Immutabile vuol dire anche che non si rinomina un file, salvo il livello di cifratura che il nome
porta ([encryption.md](encryption.md)), e che non se ne normalizzano nemmeno i
fine riga — una normalizzazione è una modifica come un'altra, e su un materiale conservato come
prova di uno stato precedente cancella proprio la cosa che lo rendeva una prova. L'altra deroga
riguarda l'**intestazione** di un derivato che il repo stesso ha fabbricato, mai il corpo e mai il
nome.

**Lo strato 0 è definito dal proprio regime, non dal proprio percorso.** Un file ci appartiene
quando riproduce e non afferma, conserva la forma e il nome con cui è arrivato, è evidenza e non
conoscenza navigabile, sta fuori dal grafo e dall'indicizzazione, ed è dominio di scrittura degli
agenti. Ne segue la conseguenza per cui questa definizione esiste: due file con lo stesso regime
sono lo stesso strato anche se stanno in posti diversi. E il corollario che chiude un dubbio
ricorrente: un file depositato fra gli originali che **afferma** invece di riprodurre — un
documento che dice cosa fare, non cosa è arrivato — non è strato 0 per il fatto di stare lì. Sta
nel posto sbagliato, e non ha cambiato natura.

Il gesto con cui da un originale nasce un documento curato non è descritto qui: è
`docs/curation.md`.

## L'overlay linka e non duplica

È il principio cardine, e la trappola che evita ha un nome: il wiki parallelo che diverge dalla
verità curata. Le pagine dell'overlay **puntano** allo strato 0 e allo strato 1 con un link Markdown
relativo al file, e non ne copiano mai il contenuto. Come si scrive un link, e dove va nella pagina,
lo dice `ontology/ontology.md`, sezione «Link fra pagine». C'è un vault solo, e quindi non c'è
nessun problema di convergenza fra due sistemi.

Da lì discende anche la **granularità**: si fanno pagine per concetti, per serie e formati
ricorrenti, e per entità durevoli, con i loro aggregati. Mai una pagina per singolo record: i
record restano dove sono, e la pagina li linka.

## I repo sono i muri del grafo

L'overlay è **per function repo**, e i riferimenti fra un repo e l'altro non sono link del grafo:
sono **seam espliciti**, nella forma `repo + percorso`. Non esistono link fra pagine che
attraversino due repo.

Un **seam** è il punto in cui un riferimento esce dal repo e nessuno strumento lo segue, quindi
lo segue una persona. Che il file ci sia lo controlla `scripts/refs-audit`, se il rimando è fra backtick
nella forma `<cartella del repo>/<percorso>`, se `triage.json` elenca l'altro repo e se è clonato accanto. Non è un link rotto: è un confine dichiarato, e il fatto che vada seguito a
mano è la sua definizione, non un suo difetto. Nel vocabolario del kit la stessa parola compare
anche in altri due sensi, che non c'entrano: `docs/glossary.md` li elenca alla voce «seam (fra
repo)», e vale la pena guardarci prima di applicare questa definizione a una riga che parla del
motore di ingestion o di un banco di test.

**La conseguenza sul numero di repo.** Ogni repo è un muro nel grafo: un punto dove
l'indicizzazione si ferma. Un repo di troppo è un muro in più, uno di meno è un perimetro che
mente; quante case aprire, e con quale criterio si decide, lo dice `docs/organization.md`.

## Che cosa vede una sessione

Questa sezione descrive il profilo **vault**, che è quello che i template di questo kit
istanziano: overlay alla radice del repo, `index.md` e `log.md` minuscoli, link Markdown
relativi, cifratura per-repo, una skill di repo. È il profilo giusto quando il repo è letto da
persone e da agenti a riga di comando. Il profilo alternativo, **embedding**, ha convenzioni diverse e lo governa il
template dell'agente che lo consuma: non è renderizzato da questo kit, e i due non si mescolano
nello stesso repo.

**Index-first.** `index.md` è il catalogo dell'overlay: una riga per pagina, link più sintesi, e si
legge **prima** di ogni interrogazione e di ogni ingest. Non è decorazione ed è la ragione per cui
un overlay senza indice non è un overlay.

**Il journal** registra una voce per operazione, con un prefisso parseabile nella forma
`## [YYYY-MM-DD] <op> | <titolo>`. In un function repo le voci stanno in `log/`, **una per file**,
`log/YYYY-MM-DD-<username>--<slug>.md`, perché due PR aperte insieme non scrivano mai lo stesso
file per la voce di journal (`index.md` resta un file solo); `log.md` tiene le voci di prima e non ne riceve altre. Un tier personale lo tiene in `log.md`,
append-only. Si legge in ordine: `log.md`, poi le voci di `log/` nell'ordine in cui sono arrivate su
`main`; il nome dice il giorno, non l'ordine fra due voci dello stesso giorno, e fra due dello stesso giorno
arrivate con lo stesso commit (una PR che ne porta due) il comando non dice quale viene dopo. Le ultime voci, da `main`,
dalla radice del repo, in quell'ordine e file per file (`:(glob)` tiene fuori le sottocartelle; il pattern
prende anche un file di dati col prefisso di data: voce è solo un file col nome intero, come la testa di
`log.md` dice):

```sh
{ echo log.md; git log --first-parent --reverse --diff-filter=A --name-only --format= -- ':(glob)log/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md'; } | while IFS= read -r f; do [ -f "$f" ] && grep -h '^## \[' "$f"; done | tail
```

**Quali file un repo dichiara essere pagine lo dice il repo**, nel proprio `.index-rules`, e il
prefisso dichiarato **non è ricorsivo**, di proposito: con la ricorsione ogni originale depositato
sotto una cartella di pagine diventerebbe una pagina orfana a ogni giro. Per una sottocartella che
sia davvero fatta di pagine si dichiara il suo prefisso.

**Che cosa è escluso, e con che forza.** Lo strato 0 è fuori dal grafo e fuori
dall'indicizzazione, ma l'esclusione va letta **per gradi**, o produce una decisione sbagliata.
Nel vault si realizza per configurazione, con i file esclusi dall'indice; ovunque altro è una
**convenzione**, cioè una regola che si applica e non un controllo che scatta: nel perimetro che
questo kit spedisce non c'è nessuno strumento che impedisca a una sessione a riga di comando di
leggere gli originali come qualunque altra cartella. Chi deposita materiale sensibile fra gli
originali credendolo invisibile a un agente sta contando su una garanzia che questo kit non dà: la
protezione di quel materiale è la cifratura del percorso in cui sta, dove è accesa (un pattern
dichiarato senza chiave non cifra niente, e il commit di un file preso viene rifiutato), e la
soglia che il repo dichiara.

**Che cosa carica una sessione dipende da dove è stata aperta, non da dove sta il file.** Il
punto di partenza decide: una sessione parte con le regole della cartella in cui è stata aperta e
di quelle sopra di lei, e quelle di un repo annidato sotto entrano solo quando legge, scrive o
modifica un file di quella cartella. Poiché i function repo sono clonati dentro l'umbrella, una
sessione aperta nell'umbrella può scrivere in un function repo prima di averne caricato le regole,
e da dentro non se ne accorge. Il segnale lo dà il hook di Claude Code che l'umbrella registra in
`.claude/settings.json`: nega la scrittura in un repo annidato finché il suo file di istruzioni
non è entrato in contesto per chi scrive, e dice quale file leggere; non vede una scrittura fatta
da Bash, né la skill operativa di quel repo, e non gira affatto in una sessione che sta in una
sottocartella dell'umbrella che non sia la radice di un function repo, aperta lì o portata lì da
`/cd`, perché Claude Code legge `.claude/settings.json` dalla cartella in cui la sessione sta.
Chi deve lavorare su un function repo apre la sessione lì, o, se la sessione sta nella radice
dell'umbrella e non ha letto le regole di un altro repo, la sposta con `/cd` (Claude Code 2.1.348 o
successivo). Da un function repo a un altro si apre sempre una sessione nuova: dopo `/cd` le regole del
primo restano in contesto insieme a quelle del secondo. La regola, con la sua unica eccezione, sta
nella sezione «Da dove si lavora» di `templates/org-annex/umbrella/CLAUDE-strict.md`, il testo del profilo rigoroso, e i limiti del
controllo in
`templates/org-annex/umbrella/.claude/rules/nested-repo-writes.md`; nell'istanza lo stesso testo vive
agli stessi path dell'umbrella materializzato.

**Conseguenza pratica per chi chiede qualcosa a una sessione**: un altro function repo non è
visibile, e un seam si segue a mano. Una domanda che presuppone materiale di due repo riceve una
risposta costruita su uno solo, e nessuno strumento segnala la metà mancante.

**Un overlay inizializzato e vuoto è lo stato normale del primo giorno, non un difetto.**
L'`index.md` che il template spedisce porta una sezione «Pagine» vuota, con scritto che
l'overlay attende il primo ingest, e i domini che nessuno ha indicizzato ci compaiono col
marcatore letterale `(non ancora indicizzato)`. Diventa un problema quando lo strato 0 si riempie
e l'indice resta fermo, ed è la domanda a cui risponde `docs/curation.md`.

## Quando un overlay ripaga, e quando si ritira

Il criterio è l'esperienza di un'istanza sola, e va letto così: non è una regola.

**Un overlay ripaga quando le fonti da attraversare sono tante e il curato è distribuito su molti
documenti**: lì la sintesi per concetto delle prove sparse fra lotti diversi non la fa nessun altro.
**Non ripaga quando il curato è un nucleo unico**, con identificativi stabili e la fonte dichiarata
per riga: una pagina per concetto, il legame fra affermazione e fonte e un catalogo da cui partire
ci sono già. Con un prodotto che cambia ogni settimana un overlay accanto a quel nucleo ne duplica
la funzione e invecchia allo stesso ritmo.

**Un overlay non mantenuto è peggio di nessun overlay.** Chi parte dall'indice legge al presente
uno stato superato: nell'istanza misurata, sospeso l'ingest per costo, le pagine sono diventate la
fonte di ambiguità più grossa del repo. Ciò che si perde togliendole è la sintesi per concetto, che
serve soprattutto sulle entità, clienti e persone: lì una pagina per entità nel curato fa lo stesso
lavoro.

**Ritirarlo è uno stato dichiarato, e i gesti sono quattro.** Si tolgono le pagine. In `.index-rules`
la riga `index.md  pages  concepts/` diventa `index.md  catalog  concepts/`, con una riga `catalog`
per ogni altra cartella ritirata. In `.frontmatter-rules` si tolgono le righe di quelle cartelle, che
altrimenti escono `INUTILE`. Nel `CLAUDE.md` del repo, e nella testa di `index.md`, si dice che
l'indice è un catalogo e che lì non si scrivono più pagine: quel testo manda ancora gli agenti a
crearle, e ogni pagina nuova sarebbe un rilievo.

`index-audit` esce `CATALOGO` con codice 0; `RITIRATA` con codice 1 se una pagina rientra direttamente
sotto un prefisso ritirato; `VOCE MORTA` se l'indice ne nomina una che non c'è. Legge una
dichiarazione, e non può sapere se il ritiro sia stato fatto davvero. `template-check` accetta quelle
righe al posto della riga del kit. `ingest-audit` del ritiro non sa niente: le pendenze che elenca lì
non sono lavoro da fare.

## L'interrogazione con provenienza non è costruita

Questo kit **non porta** un motore che risponda a una domanda citando le note da cui la risposta
viene. È una dichiarazione, non una descrizione: non c'è un indice di ricerca, non c'è una
proiezione, non c'è un livello di recupero.

Il motore di ingestion lo dice già di sé, ed è la parte del kit in cui qualcuno lo cercherebbe per
prima: «Not a search index or a projection engine: how promoted edges become discoverable is your
adapter» (`ingestion/README.md`), e il contratto ripete che l'adattatore di scoperta è dell'host
(`ingestion/references/pipeline-contract.md`). Quelle due righe parlano della sola pipeline; questa
dichiarazione è più larga e copre la capacità intera.

**Che cosa si fa al posto suo.** Si interroga **leggendo**, e il punto di partenza è `index.md`: è
per questo che l'indice si legge per primo e che tenerlo allineato alle pagine non è un lavoro
accessorio. Un overlay il cui indice è indietro è un archivio in cui la ricerca comincia dal posto
sbagliato.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0001-architettura-llm-wiki.md` (i tre strati,
lo strato 0, un overlay per tier), `adr/0002-multi-person-distribution.md` (i repo come confini di
audience, e quanti aprirne), `adr/0003-ingestion-engine-e-profili.md` (i due profili),
`adr/0008-curated-layer-standard.md` (che cosa può stare nello strato curato) e
`adr/0009-layer-zero-placement.md` (il regime dello strato 0).

Un documento del perché viaggia invece con questo repository e si legge: `ontology/ontology.md`,
che porta i tipi di nota, i link fra pagine, le relazioni e i file riservati.
