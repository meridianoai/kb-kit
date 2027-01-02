# La pipeline: che cosa fa, come si configura, e che cosa lascia

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha una kb che si riempie e vuole che le relazioni fra le note si costruiscano
da sole. È la tappa 7 del percorso di `docs/guide.md`.

**Che cosa questa pagina è, e che cosa non è.** `docs/flow.md` dice **dove** questa fase sta fra
le quattro e quali sono i tre innesti che l'host deve fornire. `ingestion/README.md` è il quick
start del motore, in inglese, e questa pagina **non lo traduce**: lo spiega, e porta la
configurazione per una kb costruita col template `org-annex`, che lì non c'è perché il motore non
sa niente di quel template.

I comandi di questa pagina scrivono `<kit>`, che è la convenzione dichiarata in `docs/guide.md`:
il percorso di un clone di kb-kit. Il quick start inglese usa una variabile d'ambiente, e quella
forma qui non si porta dentro, perché copiata da chi legge questa guida non partirebbe.

## Che cosa costruisce, in tre righe

Un **registry append-only di archi tipizzati** fra le note, ciascuno con la propria provenienza.
Non è un indice di ricerca e non è una proiezione: come un arco promosso diventa cercabile è
dell'host, e il kit lo dichiara di sé.

E non è ciò che risponde a una domanda: quella è la skill `kb:query`, che legge le pagine e non
questo registry (`docs/model.md`, ultima sezione).

## Le tre tappe, e il runner che non è una quarta

Il motore è **un modello fra due guard deterministici**: un rilevatore di novità davanti, il
linker in mezzo, un verificatore dietro.

- **Novelty** confronta l'impronta sha256 di ogni unità con lo snapshot del giro precedente e
  lascia passare solo ciò che è nuovo o cambiato. Al primo giro tutto è nuovo, ed è il punto:
  serve a popolare.
- **Il linker è un turno di modello, non uno script.** Non scrive mai nel registry: **propone**
  archi tipizzati e portatori di provenienza attraverso una CLI validata, in un'area di
  **staging**.
- **Il verifier** ricontrolla ogni proposta contro quattro gate prima che qualcosa arrivi al
  registry, e i gate **falliscono chiusi**: un hook che va in timeout, che crasha o che risponde
  qualcosa di illeggibile fa cadere l'arco. Un gate rotto non è mai un gate aperto.

Il **runner** — `wiki-pipeline.py` — esegue le tre in ordine leggendo una configurazione che
appartiene all'host, e **non è una quarta tappa**: non tiene nessuna regola propria, chiama le
stesse funzioni che chiamano i tre script, e si può scavalcare invocandoli direttamente.

I sottocomandi sono `novelty`, `directive`, `promote` e `run`, e si leggono dal `--help`:

```sh
python3 <kit>/ingestion/scripts/wiki-pipeline.py --config wiki-pipeline.json --help
```

## I due file di configurazione, per una kb costruita col template

Sono due, stanno nell'albero della kb, e il quick start del motore ne mostra una versione per un
albero che non è quello di un function repo.

**Il manifest `wiki-ingest.json` dichiara il vocabolario**: qual è il tipo del soggetto, quali
tipi può avere l'oggetto, quali tipi di arco esistono. Ogni campo è opzionale e ha un default, e i
campi **sconosciuti sono rifiutati**, così la deriva fra la configurazione e il motore resta
visibile invece di essere ignorata in silenzio.

**La configurazione del giro `wiki-pipeline.json` dichiara che cosa è un'unità** (`globs`), **dove
sta la verità** (`store`), **dove sta lo scratch** (`state_dir`) e i tre comandi dell'host.

**Percorsi e comandi si risolvono rispetto alla directory del file di configurazione**, non alla
directory da cui si lancia il comando: la configurazione viaggia con l'istanza, e lo stesso file
funziona da qualunque posto.

**Che cosa è un'unità in un function repo.** I `globs` nominano le cartelle dei **domini dati**,
cioè lo strato curato: è quello l'input del grafo. `_raw/` è strato 0 e resta fuori, perché
riproduce invece di affermare, e ciò che c'era dentro è già stato estratto nel curato. L'indice
che il template spedisce intitola «Strato 0/1» la sezione che elenca ciò che `ingest-audit`
misura, ed è **un'altra domanda**: quella è la copertura della cura, questa è il grafo. Chi mette
`_raw/**` nei `globs` consegna al linker i binari estratti.

**La configurazione minima che ha girato davvero** è di sei chiavi, e sta nella radice del
function repo:

```json
{
 "globs": ["contratti/*.md"],
 "store": "audits/links.jsonl",
 "state_dir": ".ingest-state",
 "allow_no_policy": true,
 "allow_no_scrub": true,
 "linker_cmd": "<il comando che legge la direttiva su stdin e mette in staging gli archi>"
}
```

con accanto il manifest:

```json
{"subject_kind": "nota",
 "object_kinds": ["concetto", "organizzazione"],
 "edge_types": ["riguarda", "cita"]}
```

**Dove vive la verità e dove lo scratch**, ed è una scelta e non un dettaglio: il registry è la
fonte di verità degli archi e deve sopravvivere a una ricostruzione, quindi sta in una cartella
committata, dove stanno i backup. Lo staging e lo snapshot della novelty sono scratch per
contratto, e stanno dove i backup non ci sono.

**La cartella di stato va aggiunta al `.gitignore` del repo**, e la ragione è concreta: dopo il
primo giro il working tree porta `?? .ingest-state/`, e il review gate si rifiuta di partire su un
working tree sporco — esce **2** con `review-gate: working tree sporco, annullo`. Il `.gitignore`
che il template spedisce non contiene quella riga, quindi la si aggiunge a mano, con il nome che
la configurazione dichiara in `state_dir`.

## I tre innesti dell'host, e le due uscite di comodo

Li descrive `docs/flow.md`, fase 4, e qui basta che cosa succede **quando mancano**.

Senza `linker_cmd`, il sottocomando `run` esce **2** e dice di usare la sequenza `novelty`,
`directive`, `promote`. Senza `policy_cmd` o senza `scrub_cmd` il motore **rifiuta di partire**
finché la configurazione non dichiara `allow_no_policy` o `allow_no_scrub`: girare senza un gate è
permesso, e va detto ad alta voce nella configurazione invece di succedere in silenzio.

**Il controllo avviene all'apertura della configurazione e non al momento di promuovere**, e la
ragione è la stessa che rende importante il paragrafo qui sotto: il giro di novità fa avanzare lo
stato, quindi una configurazione che non potrebbe mai promuovere consumerebbe un giro prima che
qualcuno se ne accorga.

## Che cosa stampa un giro, e come si legge

Un giro si invoca da dove stanno i due file di configurazione, cioè dalla radice del function
repo:

```sh
python3 <kit>/ingestion/scripts/wiki-pipeline.py --config wiki-pipeline.json run
```

e stampa una riga per tappa, più la riga finale:

```
novelty   units=1 novel=1 filtered=0
linker    exit=0
staged    records=1 edges=1
verify    staged=1 promoted=1 dropped-grammar=0 dropped-provenance=0 dropped-policy=0 dropped-label=0 dropped-hook-error=0
store     audits/links.jsonl (1 live edges)
WIKI-PIPELINE-OK stage=run promoted=1 linker=ok
```

**Il numero che vale è quanti archi ciascun gate ha scartato**: su materiale vero è quello che
dice se i gate stanno guardando qualcosa. Un giro in cui ogni `dropped-` resta a zero su un corpus
grande è un giro da guardare meglio, non un giro pulito.

I codici di uscita sono tre: **0** il giro è andato, **1** il comando del linker è fallito — lo
staging resta lì per essere ispezionato e niente è stato promosso — **2** un errore d'uso o di
configurazione.

**La cosa che si scopre tardi, e conviene sapere prima.** Lo snapshot avanza nella **tappa 1**,
quindi un giro che fallisce dopo la novelty ha già consumato la novità di quel giro: su un corpus
che non cambia, quel materiale è perso e non viene ri-offerto. Misurato, con un linker che
fallisce: il giro stampa `WIKI-PIPELINE-FAIL` ed esce **1**; il giro successivo, sullo stesso
corpus, stampa `novelty units=1 novel=0` e `linker skipped (nothing novel)` ed esce **0**.

**Il rimedio è su disco e non ha bisogno di nessun flag**: il bundle è ancora lì, quindi
`directive` ri-renderizza la direttiva e `promote` finisce il giro. Cancellare lo snapshot
ri-offre tutto.

## Il grafo: interrogarlo e ritirarne un arco

Gli archi vivi del registry si elencano così, dall'albero della kb:

```sh
python3 <kit>/ingestion/scripts/wiki-links.py --manifest wiki-ingest.json --store <store> list
```

Con `--json` la stessa riga porta anche `created`, `last_seen` e `retired`. Un arco si ritira così:

```sh
python3 <kit>/ingestion/scripts/wiki-links.py --manifest wiki-ingest.json --store <store> \
    retire --from <soggetto> --to <oggetto> --type <tipo>
```

**Il fold è la regola con cui si legge il registry**: per ogni arco vince l'ultima operazione, il
primo inserimento fissa `created` e l'ultimo `last_seen`; un `retire` nasconde l'arco, e un
inserimento successivo lo fa rivivere **con il suo `created` originale**.

**Ritirare non cancella**, ed è la proprietà che rende il registry un registro e non uno stato:
dopo un `retire` la lista risponde `(no links)` mentre il file conserva **entrambe** le righe.

**La grammatica del manifest rifiuta**, e lo fa con uscita **2**: un tipo di arco fuori
dall'elenco, un tipo di oggetto fuori dall'elenco, una chiave di soggetto che non rispetta il
pattern. Il messaggio nomina il valore e l'insieme ammesso.

## Quando gira, e chi lo fa girare

**Cadenza, mutua esclusione e ripetizione non sono nel kit**: sono cablaggio dell'host, e il
motore lo dichiara di sé. `wiki-pipeline.py` esegue **un** giro quando qualcosa lo invoca; che
cosa lo invochi, ogni quanto, e che cosa impedisca a due giri di sovrapporsi è di chi ospita
l'istanza. Chi vuole farlo girare da solo su un server: `docs/hosting.md`.

**Il clone su cui gira deve essere sbloccato**, e non è un consiglio di igiene. I file col livello
nel nome (`.secret.`, `.confidential.`), e le cartelle che il repo cifra per intero, dove la cifratura è
accesa sono cifrati: su un clone non sbloccato il primo di loro che il giro legge è un blob
binario, e il giro muore con un `UnicodeDecodeError` e un traceback, uscita 1. Sullo stesso clone,
dopo `git-crypt unlock`, lo stesso comando risponde `WIKI-PIPELINE-OK` ed esce 0.

## Che cosa questa versione del kit non porta

**Un adattatore di scoperta.** Come un arco promosso diventa cercabile — una pagina proiettata, un
database, un indice di ricerca — è dell'host.

**Una politica di decadimento o di peso.** I pesi si conservano nel registry; l'interpretazione è
di chi legge.

**Un sistema di consenso.** Il gate di policy è un hook precisamente perché quella logica deve
rileggere la **tua** fonte di verità, e riceve il record intero per poterlo fare.

**Il motore è spedito e non è in produzione continua.** Nel sistema da cui è stato estratto ogni
fase è stata validata con giri end-to-end su un'istanza viva, e lì viaggia spento di default. Il
kit non afferma altro.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0003-ingestion-engine-e-profili.md` (il motore
e i due profili), `adr/0012-deposit-provenance-contract.md` (dove sta questa fase fra le quattro)
e `adr/0001-architettura-llm-wiki.md` (quale strato è l'input del grafo).

Un documento del perché viaggia invece con questo repository e si legge:
`ingestion/references/pipeline-contract.md`, il contratto normativo delle tre tappe.
