# Il ritmo: che cosa si rifà, e ogni quanto

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha una kb che funziona e non sa quando rileggerla, e a chi si accorge che
l'indice è indietro e non sa se sia un problema. I comandi di questa pagina sono già scritti
altrove: qui c'è **quando** si eseguono, e come si legge una risposta che non chiede niente.

## Due mestieri con lo stesso nome, e questo documento li separa

Si chiamano entrambi manutenzione e non sono la stessa cosa.

**Manutenere la kb**: che cosa è stantio, che cosa è rimasto nello strato 0 senza che nessuno lo
abbia curato, se l'indice è indietro rispetto alle pagine, se i riferimenti risolvono ancora. È il
mestiere di cui parla questa pagina.

**Aggiornare l'istanza quando il kit cambia**: `docs/updating.md`, il giro in sei passi che
comincia dall'aggiornamento del kit, col gesto del canale da cui l'hai, e dal changelog, più
`clone-update.md` dell'umbrella per un clone che esisteva già, nel profilo rigoroso (nel semplice
sui cloni non c'è niente da eseguire: i controlli girano sul forge). È un'altra cosa, e questa pagina
ci rimanda invece di ripeterla.

**La riga che tiene separate le due**: la prima dipende da quanto scrivi, la seconda da quanto si
muove il kit. Un'istanza ferma può essere indietro sulla seconda e a posto sulla prima — è
misurato, su due repo con zero commit il cui verdetto è cambiato lo stesso, perché a muoversi era
il lato kit.

## Un ritmo concreto

| quando | che cosa | dove sta scritto |
|---|---|---|
| a ogni commit in un repo dell'istanza | i sei controlli della skill di blocco dell'org (nel profilo rigoroso; nel semplice girano sul forge, su ogni PR, ma non su quelle aperte col `GITHUB_TOKEN` di un workflow: `docs/hosting.md`) | la skill di blocco che l'umbrella rigoroso materializza, § «Prima di committare» |
| dopo ogni giro di triage | `ingest-audit` sul repo che ha ricevuto, per sapere che cosa è entrato e nessuno ha indicizzato | `docs/curation.md`, passo 6 |
| ogni settimana | `ingest-audit` su ogni repo che dichiara i suoi archivi o ha un overlay, e uno sguardo al watermark | `docs/curation.md`, passo 6 |
| ogni settimana | nel profilo rigoroso, una persona mergia in `main` il branch del job di ingestion, passando dal gate; nel semplice una persona, salvo dove l'istanza ha aggiunto un passo che lo unisce da solo (il kit non lo spedisce) e valgono tre condizioni | `docs/hosting.md`, § «Dove scrive il job»; `docs/gate.md` |
| ogni settimana, dove gira la rilettura dopo il merge | chi deve correggere riceve la issue appena si apre; chi mantiene l'istanza guarda quelle «Rilettura di main» rimaste aperte, e nel log del job l'ultima riga `ESITO:` con la data sotto (se è vecchia il job non parte più; se dopo c'è un `inizio:` senza il suo `ESITO:`, quel giro è stato fermato o è ancora in corso), gli avvisi `[WARN]` e i difetti del kit `[UPSTREAM]` | `docs/hosting.md`, § «La rilettura dopo il merge, per intero» |
| ogni mese | l'indice riletto **voce per voce**, e un giro dei sei controlli **sui soli repo in cui nessuno ha committato nel frattempo** | la skill di blocco per i sei, nel rigoroso (nel semplice, l'intestazione di ciascuno strumento); `docs/curation.md`, passo 7, per i cinque che leggono il repo; `docs/updating.md`, passo 2, per `template-check` |
| dopo un aggiornamento del kit | il giro di `docs/updating.md`, per intero | `docs/updating.md` |

**I sei controlli e come si legge la loro riga di riepilogo non si ridicono qui**: cinque li
tiene `docs/curation.md`, passo 7, `template-check` lo tiene `docs/updating.md`, e la skill di
blocco li porta tutti e sei dentro l'istanza, dove chi committa se
li trova senza doverli cercare.

**`ingest-audit` sta fuori da quei sei e non è un controllo pre-commit**: non si esegue prima di
committare, e le pendenze che elenca non sono un compito. Gli originali fuori posto, che elenca per primi dove il repo dichiara i suoi archivi, sì. I suoi quattro esiti li spiega `docs/curation.md`,
passo 6, e qui si rimanda invece di ricopiarli.

**`ingest-audit` misura la cura, non il grafo**, ed è la riga senza cui un'istanza automatizzata
va a cercare un guasto che non c'è: legge il watermark `coverage:` del journal, e quel watermark
lo scrive **chi indicizza a mano**. Un giro automatico della pipeline di ingestion non lo fa
avanzare — il motore il journal non lo tocca affatto — quindi con il cron acceso le pendenze
restano quelle che erano, e non è un segno che il job sia fermo. Che il job stia girando lo dice
il `git log` del registry, e `docs/hosting.md` dice dove guardare.

**La cadenza settimanale non è arbitraria, e conviene sapere su che cosa si decide** invece di
prendere il numero: è la frequenza con cui la risposta di `ingest-audit` **cambia**, cioè quella
con cui entra materiale. In un'istanza in cui entra materiale ogni giorno si esegue ogni giorno; in
una in cui entra due volte l'anno, quel giro settimanale risponde sempre la stessa cosa e smette di
essere letto.

**Sui repo attivi i sei sono già passati a ogni commit, e ripeterli non aggiunge niente**: sono
gli stessi sei, con lo stesso nome, della prima riga della tabella. Quello che il giro mensile
aggiunge sono i repo **dove nessuno ha committato**, e dove quindi la skill di blocco non è mai
partita; più la rilettura dell'indice, che è umana e che nessuno strumento fa.

**Perché il mensile è mensile**: fra i sei c'è `template-check`, che risponde a una domanda che
dipende dal kit e non da te, e il kit si muove a giri, non a giorni. I passi 2 e 4 del giro di
aggiornamento sono deterministici e gratuiti, e si fanno anche quando si pensa di non aver toccato
niente: è così che ci si accorge di aver toccato qualcosa.

## Che cosa vuol dire «stantio», e perché nessuno strumento lo dice

**Un documento curato è stantio quando ciò che afferma non è più vero, e non quando è vecchio.**
La distinzione è operativa e discende dagli strati: una fonte dello strato 0 non invecchia mai,
perché riproduce; un curato sì, perché **afferma** qualcosa per conto del repo.

**Chi lo sa è il manutentore**, ed è la ragione per cui il criterio di ammissione di un curato
chiede un nome di persona e non un ruolo: un curato senza manutentore invecchia senza che nessuno
se ne accorga, e continua a sembrare vero.

**Nessuno strumento del kit dice che una pagina è stantia.** Gli eseguibili che il kit spedisce
guardano i riferimenti, il frontmatter, l'indice, i deittici, l'allineamento col template
e la copertura della cura; nessuno di loro guarda se ciò che una pagina afferma è ancora vero, e
non c'è modo che lo faccia, perché quella domanda si risponde conoscendo il dominio.

**Che cosa si fa al posto suo**: si rilegge l'indice. L'indice è **una riga per pagina**, quindi
rileggerlo costa quanto il numero di pagine e non quanto la kb, ed è la stessa ragione per cui si
legge per primo.

**Una forma di staleness uno strumento la vede**, e va detta perché è l'unica: una data di
revisione dichiarata nel frontmatter più vecchia dell'ultima modifica del file che la porta. La
regola che la presidia la scrive il repo, nel proprio `.frontmatter-rules`, con il vincolo `fresh`
su una chiave di data; il template la spedisce **commentata**, perché su un repo appena istanziato
il segnaposto della data non è una data, e toglierle il cancelletto prima di aver messo una data
vera fa uscire lo strumento diverso da zero su un repo corretto.

## Che cosa guarda ciascun controllo, in una riga

Questa tabella è di rimando e non di regole: dice quale domanda ciascun strumento risponde, e dove
si legge come si legge il suo esito.

| domanda | strumento | dove si legge come |
|---|---|---|
| che cosa è entrato e nessuno ha indicizzato | `scripts/ingest-audit` | `docs/curation.md`, passo 6 |
| un documento è ignorato da git, una riga di `originals.md` o una pagina che la cita non tornano, un'email o una pagina salvata è rimasta in `_raw/` | `scripts/ingest-audit` | `docs/curation.md`, passo 6 |
| l'indice nomina tutte le pagine, e solo pagine che esistono | `scripts/index-audit` | `docs/curation.md`, passo 4 e passo 7 |
| il frontmatter porta le chiavi che il repo pretende | `scripts/frontmatter-audit` | `docs/curation.md`, passo 3 e passo 7 |
| i riferimenti risolvono, e le dichiarazioni servono ancora | `scripts/refs-audit` | `docs/curation.md`, passo 7 |
| il curato non porta deittici che hanno bisogno del momento in cui è stato scritto | `scripts/deixis-audit` | `docs/curation.md`, passo 7 |
| i tre file di regole dichiarano la stessa pagina su tutti gli assi che la riguardano | `scripts/rules-audit` | `docs/curation.md`, passo 7, e l'intestazione dello script |
| l'istanza è indietro rispetto al kit | `scripts/template-check` | `docs/updating.md`, passo 2 |

**La riga di riepilogo di questi strumenti ha più di una cifra, e servono tutte**: un perimetro a
zero è un giro che non ha guardato niente, e il codice di uscita non lo distingue da un repo a
posto. Come si leggono quelle cifre sta in `docs/curation.md`, passo 7.

## Quando un verdetto non è un compito

Questa sezione esiste perché la risposta più frequente di questi strumenti è un elenco, e un
elenco sembra lavoro arretrato anche quando non lo è.

**Le pendenze di `ingest-audit` non sono lavoro arretrato.** La maggior parte dello strato 0 sta
legittimamente dov'è senza che nessun documento curato la riassuma: depositare è una cosa,
affermare è un'altra, e `docs/curation.md` apre proprio da lì.

**Tre stati che sembrano difetti e sono giusti**: `VUOTO` su un indice appena nato, `CATALOGO` su
un overlay ritirato e dichiarato tale, e l'uscita 3
di `deixis-audit` su un function repo appena istanziato, dove uno strato curato in chiaro quel
repo non ce l'ha. `docs/curation.md`, passi 4 e 7, dice perché.

**Un `3` altrove è invece un no**, e non un pass: dice che il file di regole manca, o che c'è e
non dichiara nessuna regola, cioè che non è stato guardato niente.

## Farli girare da soli

Gli audit sono candidati a girare da soli, perché stampano e basta: producono un elenco che una
persona legge dopo. Il triage no, perché prende decisioni che non sono sue. Il gate, che è del
profilo rigoroso, a richiesta, perché il merge di un file tier human, o di un diff a cui la politica del gate assegna livello 2
o 3, resta di una persona. Come si impianta tutto questo su un
server sta in `docs/hosting.md`, insieme alla riga settimanale della tabella qui sopra, che è il
legame fra i due documenti.

## Che cosa questa versione del kit non porta

**Nessuno strumento ripara.** I sei controlli elencano, e la correzione è a mano.

**Nessuno strumento consolida due pagine sullo stesso soggetto, né rigenera un indice** a partire
dalle pagine che ci sono.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0008-curated-layer-standard.md` (che cosa può
stare nello strato curato, e il suo registro), `adr/0002-multi-person-distribution.md` (il
watermark di copertura) e `adr/0012-deposit-provenance-contract.md` (perché la cura è una fase a
sé, separata dal deposito).
