# Il manifest per-istanza (`triage.json`)

L'engine non conosce nessuna istanza. Tutto ciò che è specifico lo inietta questo file, che
**scrive l'host** e che il kit non spedisce compilato: come `ingestion/` fa con la sua
configurazione, e per lo stesso motivo — il kit spedisce il motore che legge, non il file letto.
Il template dell'umbrella personale ne porta solo lo scheletro, coi segnaposto, perché in una kb
personale l'elenco dei tier lo legge anche l'hook che instrada le sessioni della radice.

Dove sta lo decide l'istanza. La convenzione è la root dell'umbrella, accanto allo staging.

## Forma

```json
{
  "repos": [
    {
      "name": "product",
      "path": "product",
      "curated": ["strategy/", "releases/", "delivery/"],
      "archetypes": {
        "releases/": "una cartella per versione, congelata quando la release chiude",
        "strategy/": "documenti evergreen, si aggiornano invece di congelarsi"
      },
      "agent_writable": ["_raw/", "index.md", "log/", "log.md", "people/", "orgs/", "concepts/"],
      "audio": {
        "egress": false,
        "harness": "<nome dell'harness che trascrive>",
        "account": "<account con cui gira>",
        "keyterms": "_raw/"
      },
      "branch": "u/",
      "journal": "log/",
      "gate": { "curato": 2 }
    }
  ]
}
```

| chiave | cosa dice | perché non è derivabile |
|---|---|---|
| `repos[].name` | come chiamare il repo parlando con una persona | — |
| `repos[].path` | dove è clonato dentro l'umbrella; `scripts/refs-audit` ci cerca i file a cui gli altri repo rimandano | il clone annidato è gitignored nell'umbrella, quindi git non lo elenca |
| `repos[].curated` | i path dello strato curato: ci scrive la cura, e il triage **non** ci deposita, salvo nelle cartelle `_raw/` che hanno dentro | nessuno strumento sa quali cartelle sono curate e quali no |
| `repos[].archetypes` | come si nomina e si struttura ciò che sta in ciascun path curato: serve a proporre la **cura**, non il deposito | è la conoscenza di dominio dell'istanza |
| `repos[].agent_writable` | i path che un agente può scrivere senza che una persona rilegga prima | è una decisione di governance, scritta in prosa nel `CLAUDE.md` del repo |
| `repos[].audio` | cosa serve sapere quando il triage si ferma davanti a un audio non trascritto | nessuna delle quattro chiavi è derivabile: la prima è una decisione di audience, le altre tre sono fatti dell'harness dell'istanza |
| `repos[].branch` | il prefisso del branch di lavoro, che finisce con `/`; facoltativo, e nel profilo semplice non si legge | nessun file del repo lo dice a uno strumento, e in una kb personale lo sceglie chi la possiede |
| `repos[].journal` | dove va la voce `seed`: `log/`, una voce per file (il layout che il kit spedisce al function repo), oppure un file append-only (`log.md`, il layout di prima e di un tier personale). Un'altra cartella o un altro file non si dichiarano: il review gate e `ingest-audit` leggono solo `log/` e `log.md`, e `curate-page` li rifiuta | convenzione dell'istanza |
| `repos[].gate` | quanto costa al review gate un diff di questo repo, per classe di file: facoltativa, e senza vale il default del kit | è una taratura dell'istanza, non un fatto del repo |

## Chi vince fra `curated` e `agent_writable`

Le due liste possono contenere lo stesso file: succede ogni volta che gli originali stanno accanto a
ciò che descrivono, in `<area>/_raw/` dentro un'area curata. La regola è una:

> **Parti dal file e risali una cartella alla volta: decide la prima voce che incontri, in una lista
> o nell'altra, e se la stessa voce sta in tutte e due vince `curated`.**

**La voce `_raw/` vale per ogni cartella con quel nome, a qualunque profondità**; tutte le altre
partono dalla radice del repo. E una cartella `_raw/` non è **mai** curata: ci stanno gli originali, e
una pagina curata è un file nuovo fuori da lì. Una voce di `curated` che nomina una cartella `_raw/`, o
qualcosa che le sta dentro, non conta.

Con queste due liste:

```json
"curated":        ["strategy/", "people/"],
"agent_writable": ["_raw/", "index.md", "people/", "strategy/bozze/"]
```

```text
file                          decide                        quindi
strategy/prezzi.md            strategy/, in curated         è curato: ci scrive la cura
strategy/_raw/listino.pdf     _raw/, prima di strategy/     è un originale: lo deposita un agente, e la cura non ci mette pagine
strategy/bozze/idea.md        strategy/bozze/, prima        lo scrive un agente, e la cura non ci mette pagine
                              di strategy/
people/anna.md                people/, in tutte e due       è curato
tools/invia.py                nessuna voce                  un agente non lo scrive senza che una persona rilegga, e la cura
                                                            non ci mette pagine
```

Se nessuna voce di `agent_writable` prende una cartella `_raw/`, un agente ci deposita solo dopo che una
persona glielo conferma, come fa il triage. La regola la applicano le skill; `curate-page` la applica
alla pagina che sta per scrivere, e la rifiuta se a decidere non è `curated`.

## Come si scrive un percorso, e dove valgono i caratteri jolly

`curated` e `agent_writable` sono elenchi: anche una voce sola sta fra parentesi quadre. Una voce è il
percorso di una cartella o di un file, dalla radice del repo e senza una barra davanti. Una cartella
vale per tutto ciò che ha dentro, a ogni profondità, con o senza la barra finale. Un file vale per sé
solo. Una voce che comincia con `/`, che risale con `..`, vuota, o `.` per dire tutto il repo, non
prende niente.

**I caratteri jolly (`*`, `?`, `[...]`) non valgono in nessuna delle chiavi descritte qui**: chi legge
un valore lo legge alla lettera.

| chiave | che cosa succede con un jolly | che cosa si scrive |
|---|---|---|
| `curated` | la voce prende solo una cartella che si chiama davvero così, di solito nessuna, quindi quell'area non è curata per nessuno; `curate-page` lo dice in una `NOTA` | la cartella |
| `agent_writable` | lo stesso: di solito la voce non concede niente; `curate-page` lo dice in una `NOTA` | per gli originali di molte aree basta `_raw/`; per un gruppo di file, come `brief-*.md`, una cartella loro |
| `archetypes` | le sue chiavi sono voci di `curated`: un jolly non corrisponde a nessuna, e nessuno strumento lo segnala | la voce, uguale a come sta in `curated` |
| `path` | il repo non lo trova nessuno: `curate-page` si ferma, il gate usa il default, `refs-audit` non riconosce il repo | la cartella |
| `journal` | `curate-page` lo rifiuta | `log/` o `log.md` |
| `branch` | non è un prefisso | `u/`, non `u/**` |
| `audio.keyterms` | è un percorso che non esiste, e nessuno strumento lo segnala | la cartella o il file |

## `agent_writable` e il review gate

La lista è una scelta dell'istanza, non una copia di ciò che il gate sa già. Le somiglia perché nel
function repo del kit le cartelle degli agenti sono quelle, ma un'istanza può volerne altre. **Il gate
non la legge**: riconosce dal percorso ogni cartella `_raw/` e, alla radice, `index.md`, `log.md`, le
voci di `log/`, `people/`, `orgs/` e `concepts/`. Dove il gate c'è, le conseguenze sono due:

- **un percorso dichiarato qui che il gate non conosce** (un `BACKLOG.md`): l'agente lo scrive, ma il
  gate chiede il merge di una persona;
- **un percorso che il gate conosce e che qui non c'è, o che sta in `curated`** (`people/`): il gate
  può unirlo da solo lo stesso, con le eccezioni che dice la sezione sulla chiave `gate`. Toglierlo da
  qui ferma l'agente che legge questo file, non il merge. Per volere una persona si alza `dominio` a 2
  nella chiave `gate`, che vale per tutti i domini insieme.

Quindi allungare questa lista non allarga mai ciò che entra in `main` senza una persona. Dove il gate
non c'è, nel profilo semplice e di norma in una kb personale, chi porta la modifica in `main` lo dice
il `CLAUDE.md` del repo, e questa lista non lo cambia.

## `branch`: come si compone il nome

Il valore è un prefisso: finisce con `/` e non ha caratteri jolly. Il resto del nome lo mette chi apre il branch:

| dove | nome del branch, con `"branch": "u/"` |
|---|---|
| repo nel profilo semplice (`profile: simple` nel `.kit-profile` di `main`) | la chiave non si legge: è sempre `u/<username>/<slug>`, un branch nuovo da `main` a ogni modifica |
| ogni altro repo di un'organizzazione, e una kb personale che usa il review gate | prefisso e username, `u/<username>`: il branch che quella persona usa sempre |
| tier di una kb personale senza gate | prefisso e un nome scelto per il lavoro, `u/<slug>` |

`<username>` è quello del forge, per esempio GitHub, non quello del computer. Se nel secondo caso il
`CLAUDE.md` del repo vuole un branch per lavoro, si aggiunge lo slug, `u/<username>/<slug>`; le due
forme non stanno insieme, perché git non apre la seconda finché esiste la prima.

**Che cosa sceglie davvero l'istanza.** Dove c'è il gate, quasi niente: senza `--branch` lui cerca solo
i branch che cominciano per `u/`, delle persone, e per `agent/`, degli agenti autonomi che nessuna
persona guida. Con un altro prefisso il branch non lo trova, e va nominato con `--branch` ogni volta;
quindi lì si scrive `u/`. In una kb personale senza gate il prefisso è libero.

**Quando manca, o non è un prefisso così** (`u`, `u/**/`), non c'è un default: triage e cura propongono un nome e lo
chiedono, prima di scrivere il primo file. Nel profilo semplice non c'è niente da chiedere.

## Le quattro chiavi di `repos[].audio`

La soglia di sensibilità si decide contro il contenuto, e il contenuto di un audio non si legge: la trascrizione sta a monte, e il flusso davanti a un
audio non trascritto si ferma. (La classe non è un'estensione: è il materiale il cui contenuto è
parlato e non si legge, quindi ci ricade anche una registrazione di schermo narrata.) Una fermata che dicesse soltanto «non si può» costringerebbe chi la
incontra a ricostruire tre decisioni che l'istanza ha già preso, e le chiavi che le portano sono
quattro perché la seconda decisione ne vuole due:

- **`egress`**: se il materiale audio di questo repo può uscire verso un servizio esterno, cioè
  fuori dal perimetro di chi lo possiede — che sia un'org o una persona sola. È la chiave che **deve poter dire di no**, ed è per repo e non per istanza
  perché un repo con registrazioni di clienti e uno di documentazione di prodotto non hanno la
  stessa risposta. Senza, quella decisione la prende chi lancia il comando, ogni volta, senza
  traccia;
- **`harness`** e **`account`**: quale harness trascrive e con quale account. Nomina l'account,
  non le credenziali, che restano dove le mette la loro specie;
- **`keyterms`**: dove vive l'elenco dei termini di dominio di questo repo. Il valore è un path e
  può essere una cartella: un repo che tiene un elenco per lotto punta la cartella dei lotti, uno
  che ne tiene uno stabile punta il file. Dice **dove andare a cercare**; *quale* elenco un
  derivato abbia usato lo dichiara il derivato stesso, e sono le regole del repo di
  destinazione a pretenderlo. Quando i due non dicono la stessa cosa **non è un conflitto**:
  questa chiave dice dove cercare per il **prossimo** lotto, il derivato registra cosa è stato
  usato per il **suo**, che è un fatto già avvenuto. Un derivato che nomina un elenco diverso
  non è da correggere: sarebbe riscrivere un fatto, per giunta dentro lo strato 0.

Un avviso sul nome, perché qui i referenti diventano due: in questo file «manifest» senza
qualificazione è sempre `triage.json`. Il **manifest del lotto** di cui parlano le regole del
repo di destinazione è un'altra cosa — il file che nello strato 0 descrive un gruppo di originali
con la somma di controllo e la casa canonica di ciascuno, e che prende il posto dell'originale
quando l'originale non è versionabile. Si distinguono solo per il qualificatore, quindi il
qualificatore non si omette.

## La chiave `repos[].gate`: tre livelli per classe di file

Il triage non la legge: la legge il review gate, che il manifest lo cerca nello stesso posto in cui
lo cerca lo strumento di cura, cioè `triage.json` nella cartella sopra la radice del repo in
review, e se lì non c'è nella prima cartella più in alto che ne ha uno; o al path in
`REVIEW_GATE_MANIFEST`. Sta qui perché è l'unica parte del gate che cambia da
un'istanza all'altra: su un'istanza piccola un diff di due righe di prosa curata non deve costare
quanto un cambio alle regole.

Il gate mette ogni file del diff in una di quattro **classi**, che sono le ragioni che stampa già:
`dominio` (i domini di scrittura degli agenti: `_raw/` e l'overlay, tranne i file che comandano, come un
`CLAUDE.md`), `curato` (tutto il resto
fuori dai domini), `harness` (harness, configurazione, file cifrati) e `cancellazione`. `dominio` il
gate lo riconosce dal path, non da `repos[].agent_writable`, e `curato` non segue
`repos[].curated`: oltre allo strato curato prende ogni file fuori dai domini che non sia harness,
quindi anche una pipeline di CI o uno script fuori da `tools/`, e un livello abbassato per la
prosa curata vale anche per loro.
A ogni classe la chiave assegna un **livello**:

| livello | che cosa costa |
|---|---|
| `1` | un revisore, e il gate può mergiare da sé |
| `2` | un revisore, poi il merge di una persona |
| `3` | due revisori, cioè un secondo giro con l'altro provider sullo stesso commit, dentro il tetto, poi il merge di una persona |

Il diff prende il livello più alto fra i suoi file, e il gate stampa quali file lo decidono. Un
file dello strato curato che porta un blocco normativo del kit, o lo portava prima del diff, o ha
marcatori che il gate non sa appaiare, costa quanto `harness` se `harness` costa di più; e lo
stesso un file cancellato che li portava, che era harness o configurazione, o che git non rende com'era
prima del diff, e ogni file che prima del diff era cifrato, o che lo è sul branch anche se nessun `.gitattributes` lo dichiara, e un submodule, in qualunque strato. Quindi un livello basso per `cancellazione` vale per la prosa, non per le regole.

- **Senza la chiave vale il default**: `dominio` 1, tutto il resto 3, con cui il gate decide il
  merge come prima che la chiave esistesse. Ma se un manifest c'è, il gate lo legge anche quando la
  voce non dichiara `gate`: gli serve `python3`, su qualunque provider, e un manifest che il gate
  rifiuta lo fa uscire con `2`. Una classe che la chiave non nomina resta al default. Il gate
  dice sempre da dove viene la politica che sta usando, e per ogni classe se il livello è
  dichiarato o di default.
- **Il livello 1 si ammette solo per `dominio`**: è l'unica classe che il gate mergia senza una
  persona. Fuori dai domini la persona la tiene il tier, e un livello 1 dichiarato lì direbbe una
  cosa che il gate poi non fa.
- **Una chiave malformata non ricade sul default**: un livello che non sia l'intero 1, 2 o 3 (un
  booleano o una stringa non valgono), una classe che il gate non conosce, `gate` che non è un
  oggetto, una chiave scritta più di una volta dove decide la politica (`repos`, `gate` nella voce del repo, una classe dentro `gate`,
  `path` in una voce che dichiara `gate`: JSON terrebbe l'ultima senza dirlo), due voci il cui `path` indica lo stesso repo, o con `REVIEW_GATE_MANIFEST` finisce col nome della sua cartella, se una dichiara `gate`, una voce con `gate` e senza `path`, una voce con `gate`, quando quella giusta non lo dichiara o non c'è, il cui `path` indica il repo
  solo cambiando maiuscole, spazi alle estremità o la forma di un accento (salvo che sia la cartella di un altro repo; con `REVIEW_GATE_MANIFEST`, solo se un'altra voce indica questo), un manifest senza l'elenco `repos`, che non si legge, che
  è un link rotto o una cartella, o un `REVIEW_GATE_MANIFEST` che punta a un file che non esiste
  fanno uscire il gate con `2` e il motivo, prima della review.
- **Un manifest dentro il repo in review, o in un altro suo worktree, si rifiuta**, anche raggiunto da un link: lo scriverebbe il branch che si sta
  rivedendo. Per lo stesso motivo il `triage.json` dell'umbrella non vale per l'umbrella stesso,
  che lo tiene dentro di sé, né quello di una kb personale per il tier nella cui radice sta: lì il
  gate usa il default, a meno che `REVIEW_GATE_MANIFEST` non indichi un manifest esterno, o non ce ne sia uno in una
  cartella più in alto, con una voce per quel repo, cioè una voce il cui `path` porta al repo (con la variabile basta che
  finisca col nome della sua cartella): `.` non combacia.
- **Come il gate riconosce la voce.** `path` si legge a partire dalla cartella del manifest, come fa il
  triage: `kb`, `kb/`, `./kb` e `area/kb` valgono tutti, se portano alla cartella del repo in review. Lo
  strumento di cura è più stretto: vuole il solo nome della cartella, lettera per lettera, quindi per un repo accanto al
  manifest `kb` è la forma che va bene a tutti. Per uno più in basso serve il percorso: col solo nome, e
  senza `REVIEW_GATE_MANIFEST`, il gate usa il default.
- **Senza `REVIEW_GATE_MANIFEST` la politica si trova solo dal clone giusto**: quello che sta
  nell'umbrella, nel posto che la voce dichiara in `path`. Da un clone altrove o da un worktree, se
  nessuna voce ne dichiara il posto, il gate usa il default, e lo dice nella riga della politica, che è il solo segnale. Lì la variabile lo
  cambia solo se il manifest che indica ha una voce il cui `path` è, o finisce con, il nome della cartella del repo
  in review: quello dell'umbrella basta se la cartella ha lo stesso nome del clone nell'umbrella;
  per un clone nell'umbrella con un altro nome la strada più semplice è rinominare la cartella col nome che
  la voce dichiara, se è libero; per un worktree, o un clone che non si può rinominare, serve un secondo file, fuori dal
  repo, con la stessa voce e `path` uguale al nome di quella cartella. Il prezzo: la voce vive in due
  file che nessuno strumento confronta, e chi cambia `gate` o `curated` in uno la cambia nell'altro.
- **Un'istanza senza `triage.json` resta al default**, salvo che ce ne sia uno in una cartella più in
  alto, o che `REVIEW_GATE_MANIFEST` indichi un manifest tenuto altrove, fuori dal repo in review, con una
  voce per quel repo. Un'istanza che non fa triage può scriverlo
  lo stesso, per la cura, per il gate o per i rimandi fra repo che `refs-audit` controlla: la sua presenza non dice che il triage c'è. Nel profilo
  rigoroso il passo «Il materiale in ingresso» di `onboarding.md` lo fa chiedere a chi onboarda
  invece di dedurlo dal file; nel semplice quel passo non c'è, e lo dice chi possiede l'istanza.

## Cinque cose che il manifest NON porta, e non è una dimenticanza

L'elenco delle chiavi che ADR 0005 Decisione 2 immaginava — un ADR **del kit**, che non viaggia
con questa skill: il rimando dice da dove viene la regola, non è un file che tutti possono
aprire — ne conteneva sei. **Quattro di quelle sei non ci sono.** Per **tre** la ragione è la
stessa: **una copia di ciò che il sistema già sa è sbagliata dal primo cambiamento che nessuno le
riporta**, e sbaglia in silenzio, perché la copia continua a sembrare autorevole. **La prima
dell'elenco fa eccezione**: quella ragione non la copre, perché dove stia lo strato 0 il sistema
non lo sa. La sua assenza ha un motivo suo, ed è scritto nella voce.

**La quinta non veniva da quell'elenco**, ed è l'ultima qui sotto: è l'elenco dei termini di
dominio, che `repos[].audio.keyterms` sa **dove** vive e non ricopia. Anche lei ha ragioni sue,
e stanno nella sua voce.

- **Dove sta lo strato 0.** Il manifest non lo porta **ancora**, che è un'altra cosa dal non
  doverlo portare. Lo strato 0 è definito dal suo **regime**, non dal suo path: riproduce e non
  afferma, conserva il nome e la forma con cui il materiale è arrivato, è evidenza esclusa da
  graph e ricerca, ed è dominio di scrittura degli agenti. **Dove viva lo dichiara l'istanza**:
  `_raw/` alla radice del tier è il default che il kit spedisce, non l'unico valore ammesso, e
  un function repo che tiene gli originali accanto al dominio che descrivono non sta divergendo.
  Il campo va qui, accanto a `curated` e `agent_writable`, che dichiarano già fatti gemelli
  per-repo. Il campo non c'è ancora, e la ragione non è più che la strada non esista: la skill di
  cura, e lo strumento che invoca, risalgono a `triage.json` un livello sopra la radice del
  function repo.
  Finché il campo non c'è vale il default `_raw/`, e un'istanza che lo sposta lo dichiara nel
  proprio `CLAUDE.md` sapendo che gli strumenti continuano ad assumere `_raw/`: lo scarto è
  dichiarato, non subito.
  Che `_raw/` compaia dentro `agent_writable` non è quella dichiarazione: lì dice che un agente
  può scrivere in ogni cartella `_raw/`, non quali cartelle `_raw/` il repo abbia scelto di avere.
  (La regola viene dall'ADR 0009 del kit, che come l'ADR 0005 non viaggia con questa skill: è
  scritta per esteso qui sopra perché valga senza di lui.)

- **Quali pattern sono cifrati.** Sta in `.gitattributes` del repo di destinazione, e la
  domanda giusta non è nemmeno «quali pattern» ma «questo path specifico»: `git check-attr
  filter -- "$dest"`. La misura dell'ADR 0005 lo ha stabilito per una ragione più forte di
  questa — la chiave è per **pattern**, non per repo, quindi un elenco per repo darebbe la
  risposta sbagliata anche se fosse aggiornato.
- **Se il repo passa dal gate.** Lo dice la configurazione degli hook di quel clone, e un
  manifest che dicesse di sì su un clone che non li ha registrati mentirebbe. `repos[].gate` non è
  questa chiave: non dice **se** il gate gira, dice **quanto** costa quando gira.
- **Il vocabolario degli `op` del journal.** Il triage ne scrive **uno solo**, `seed`, e quella
  è una decisione dell'ADR, non un parametro. Ricopiare l'intera tabella per usarne una riga
  invita a usarne altre.
- **L'elenco dei termini di dominio.** `repos[].audio.keyterms` dice dove vive, non quali sono, e
  le ragioni sono due. La prima è di **granularità**: l'elenco è per lotto e il manifest è per
  repo, quindi qui la risposta uscirebbe con la precisione sbagliata. La seconda è di **specie**:
  l'elenco è l'input di un comando, non un fatto di configurazione, e una copia in prosa dentro un
  manifest diverge dalla copia che si esegue — a divergere sarebbe quella che nessuno lancia.
  Va detto anche cosa questa assenza **non** vuol dire: l'elenco non è derivabile dal glossario
  curato dell'istanza, e nessuno può proiettarcelo. Misurato su un'istanza: due dei termini che
  contano di più non stanno in **nessun** documento curato, perché sono nomi di sezione di
  un'applicazione ed esistono solo nel parlato, mentre il glossario formale è vocabolario di
  mestiere in inglese che nessuno pronuncia. Una proiezione automatica perderebbe proprio i
  termini per cui l'elenco esiste, e li perderebbe in silenzio. È un artefatto dell'istanza, che
  dichiara per ogni suo blocco da dove viene, e **eredita il tier del repo che lo ospita**: nomi
  di clienti non ci vanno se quel repo è letto più largo di loro.

## Se il manifest manca

Fermati e chiedi. Senza, non sai quali repo esistono né cosa ciascuno accetta, e indovinarlo è
esattamente la decisione costosa e irreversibile — un file entrato nel repo sbagliato resta
nella history di quel repo — che il triage esiste per non prendere a intuito.
