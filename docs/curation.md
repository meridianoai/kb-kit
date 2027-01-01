# Curare: da un originale a una pagina che qualcuno mantiene

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha del materiale nello strato 0 di un function repo e deve produrne il
documento curato. È la tappa 6 del percorso di `docs/guide.md`. Il gesto si può eseguire a
mano, passo per passo, come questa pagina lo descrive; oppure farselo proporre dalla skill di
cura, che lo esegue senza scrivere niente prima che tu abbia confermato il piano.

**La convenzione sui comandi.** Dove le righe qui sotto scrivono `<kit>`, quello è il percorso di
un **clone git di questo repository**: quello del canale 2 dell'installazione, descritto nel
README di questo repository, oppure quello che il plugin del canale 1 tiene già sul disco,
`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, che di solito è alla
versione del plugin installato (non sempre: un `git pull` o
`claude plugin marketplace update kb-kit` portano avanti il clone e lasciano il plugin dov'era, e
come si verifica lo dice `docs/updating.md`, passo 1). Quel clone si aggiorna con
`claude plugin update kb@kb-kit`. Dalla copia che una
sessione carica dal plugin gli strumenti di audit funzionano lo stesso, lanciati **contro un tuo
repository**, che è la loro destinazione d'uso vera.

## Che cos'è la cura, e dove comincia

La cura è un file **nuovo**, che cita l'originale: non è mai una modifica dell'originale. Non è
pedanteria d'archivio — il confronto con lo strato 0 è il criterio principale di ogni review di
fedeltà, e senza sapere dove sta l'originale non c'è contro cosa verificare: lo dice la sua riga
in `originals.md`, o il percorso in `_raw/` se è rimasto in git.

Lo strato curato è **l'unico dei tre in cui un documento afferma qualcosa per conto del repo**: lo
strato 0 riproduce, l'overlay linka. Da lì la conseguenza che rende questo gesto costoso quando si
sbaglia: un documento curato sbagliato non è un file di troppo, è una fonte di affermazioni false
che sembra autorevole.

**La cura è un momento separato dal deposito.** La maggior parte dello strato 0 sta legittimamente
dov'è senza che nessun documento curato la riassuma, e va bene così: depositare è una cosa,
affermare è un'altra. È la riga da tenere in mente quando al passo 6 uno strumento elencherà delle
pendenze, perché quell'elenco non è una lista di compiti arretrati.

**Su quale branch si lavora lo dice il profilo del repo**, la riga `profile:` del suo `.kit-profile` in `main`.
Con `profile: simple` il giro comincia aprendo un branch nuovo da `main` aggiornato,
`u/<username>/<slug>`, prima di leggere ciò che si modifica: è l'inizio della sezione «Come si porta
una modifica a main» del `CLAUDE.md` del repo. Altrimenti si lavora sul proprio branch di persona. Il
passo 8 dice come si arriva a `main` nei due casi.

## Passo 1 — il criterio di ammissione

Le regole di merito stanno per esteso nella sezione «Cosa può stare nello strato curato, e come si
scrive» di `templates/org-annex/function-repo/.claude/rules/curated-layer.md`; nell'istanza lo stesso testo vive nello
stesso path di ciascun function repo, ed è quella la copia che comanda. Qui c'è a che cosa serve
ciascun criterio, e in che ordine si applica.

**Una domanda decide, e può rifiutare: chi lo aggiorna quando cambia?** La risposta ammessa è un
nome di persona, non un ruolo. Se quel nome non c'è, il documento nello strato curato non entra: un
curato senza manutentore invecchia senza che nessuno se ne accorga, e continua a sembrare vero.

**Il nome non ha bisogno di stare in ogni documento.** Il `CLAUDE.md` del function repo porta la
sezione «Content ownership», con il nome di chi decide che cosa è vero in quel repo. Un documento
aggiornato da quella persona non deve ripeterlo; uno aggiornato da un'altra persona lo dichiara
nella chiave `owner:` del frontmatter, e vale il suo. Se il repo non dichiara nessun content owner
il default non c'è: il documento dichiara un nome suo, o non entra. La domanda resta da porre per
ogni documento: il default risponde solo se la risposta è davvero quella. Come un'istanza ha
vissuto quel ruolo lo racconta la sezione «Quando il content owner non basta», più sotto.

**Ne contiene una prima, e va posta per prima perché smista la classe più numerosa: cambia?** Un
documento che non cambia mai non è un curato rimasto senza manutentore: è una **fonte**, e le fonti
restano nello strato 0. Un verbale, una trascrizione, il recap di una riunione, un contratto
firmato, un report consegnato: nessuno di questi si aggiorna, per definizione, e cercare loro un
manutentore è la domanda sbagliata.

**Quando un materiale grezzo ha comunque prodotto qualcosa che vincola il seguito**, l'artefatto
resta dov'è e ciò che vincola gradua: diventa una voce di journal, oppure un documento curato che
cita l'originale. Dare a questa classe una cartella propria dentro lo strato curato non è la via
d'uscita — sarebbe un quarto strato senza audience dichiarata.

**Restano tre domande di giudizio**, dichiarate come tali perché nessuno strumento può rispondere
al posto di chi decide: serve all'audience **di questo repo** e non «a tutti», perché qui la kb è
partizionata per audience e «utile a tutti» spinge il materiale verso il minimo comune denominatore;
servirà ancora fra qualche tempo; è in scope con ciò che questo repo ospita.

## Passo 2 — il nome

**Il nome di un file curato dice di che cosa quel file parla**, e non ripete il nome
dell'artefatto da cui è stato derivato. L'artefatto quel nome ce l'ha perché è arrivato con
quello; il curato è un file nuovo, e il suo nome è la prima cosa che qualcuno legge per decidere
se aprirlo.

Il nome dell'originale non si perde: resta nell'archivio e nella sua riga di `originals.md`, e il legame
lo porta `sources`, che dal curato rimanda a quell'elenco.

**Adottare la convenzione richiede una scelta esplicita, e non sceglierla non è ammesso.** Una
convenzione senza passata governa solo il futuro e lascia sbagliata la parte già sbagliata, con
l'aggravante che a quel punto sembra conforme. Le due strade legittime sono una **passata
sull'esistente**, che si chiude con una voce di journal `fix`, oppure una **dichiarazione** che la
convenzione vale dai file nati dopo una certa data, scritta nel `CLAUDE.md` del repo e **fuori** da
un blocco normativo, perché un blocco normativo si copia verbatim dal kit e questa è una decisione
del repo. Chi non sceglie ottiene il terzo caso, che è il peggiore: il repo si comporta come la
seconda e si racconta la prima.

## Passo 3 — il frontmatter, e da dove viene il documento

I tipi di nota e le chiavi per tipo stanno in `ontology/ontology.md`, che viaggia con questo
repository: sono sette tipi; quattro di essi (`person`, `project`, `source`, `concept`) portano un esempio di
frontmatter, e per gli altri tre la tabella dei tipi dà l'allineamento a schema.org da cui le chiavi
discendono.

**La chiave che dichiara l'originale di provenienza è `sources:`**, ed è una **lista**, perché un
curato può derivare da più di un originale. Compare nell'esempio del tipo `source` di
`ontology/ontology.md`. Altrove — nella tabella delle fasi di `docs/flow.md`, e nel parlato — la
stessa cosa si chiama «il `source:` del documento»: è lo stesso concetto, ma la chiave che si
scrive nel file è al plurale.

**La chiave `owner:` è facoltativa**, e serve al documento aggiornato da una persona diversa dal
content owner del repo (passo 1).

**Quali chiavi siano obbligatorie lo dichiara il repo, non lo strumento.** Stanno nel
`.frontmatter-rules` alla radice del repo audito, e il template ne spedisce uno con le regole del
kit già dentro. **La riga per la tua area curata la scrivi tu**, e il file lo dice esplicitamente:
le chiavi dello strato curato sono di quel repo, e nessun kit può sceglierle al posto suo. La
sintassi è una riga per regola:

```
<glob>  required  <chiave>...
```

Il `<glob>` ha la sintassi di un file di esclusione di git, e **la barra iniziale serve**: senza,
il glob combacia con il **nome** del file a qualunque profondità, quindi un `index.md` nudo prende
anche ogni indice depositato dentro un lotto dello strato 0, che di frontmatter non ne ha per
costruzione. Ne esce un rilievo per lotto, su documenti che non hanno niente che non va.

**Una riga `!<glob>` toglie dei file da ogni regola.** Serve dove una regola su una cartella prende
anche file che un frontmatter non ce l'hanno: accanto a una scheda, le sue parti cifrate.

```
/people/*.md  required  type name
!/people/*.secret.md
!/people/*.confidential.md
```

Una scheda senza frontmatter fallisce ancora. L'ordine delle righe non conta, a differenza di un file
di esclusione di git: un file escluso lo è per ogni regola, anche per una scritta sotto. **Toglie un
controllo, quindi si guarda quanto ne toglie**: `frontmatter-audit` stampa una riga `ESCLUSI` per
ciascuna, e il totale nel riepilogo; e se le esclusioni tolgono a una regola tutti i suoi file, è un
rilievo. Se fra gli esclusi c'è una pagina o un documento curato che apre con un frontmatter, lo
nomina `rules-audit`, da un clone che quel file lo legge: o l'esclusione è troppo larga, o quel
frontmatter va controllato.

**Un'avvertenza che il kit spedisce già e che vale la pena ripetere qui**: non dichiarare il
vincolo `resolve` sulla chiave di provenienza dello strato curato senza aver prima guardato i
valori. Un documento curato dichiara da dove viene, e ciò da cui viene spesso **non** è un percorso
versionato: una decisione presa in conversazione, il thread di una segnalazione, un repo esterno a
un certo commit. Se quel vincolo lo vuoi, prima separa la chiave che porta percorsi da quella che
porta la provenienza in prosa: sono due chiavi, non due usi della stessa.

**Il thread di una segnalazione continua a cambiare, e la decisione non sempre sta dentro di
lui.** Il corpo si corregge anche dopo che la domanda è stata posta, e la risposta può arrivare
per un altro canale, una conversazione con chi decide. Se il curato afferma una decisione presa
così, nello strato 0 entrano due cose: la domanda com'era quando ha avuto risposta, e la
risposta. Si congelano appena la risposta arriva, non quando si cura, perché più tardi la domanda
può non essere più quella; e se è già cambiata, il deposito lo dice, invece di presentare la
versione di dopo come quella a cui si è risposto. È la pratica di un'istanza, e applica al caso
del thread una regola che il template porta già: la sezione «Ingresso di materiale» di
`templates/org-annex/function-repo/.claude/rules/intake.md` chiama questo materiale l'evidenza di una decisione
che il repo tiene, e dice quali campi porta il verbale della lettura. Non è un gesto della cura,
che lo strato 0 non lo tocca: entra dal triage, come ogni altro originale. Un thread su cui il
curato non poggia si cita col suo numero.

**Se due degli originali da cui il curato deriva si contraddicono**, la sezione «Quando due
originali dicono cose diverse», più sotto, racconta come un'istanza ha risolto il caso.

**I link della pagina**, e le relazioni tipizzate del frontmatter, si scrivono come dice la
sezione «I link fra pagine» del repo, nel suo `curated-layer.md` o nel suo `CLAUDE.md`; dove non c'è vale
`ontology/ontology.md`, sezione «Link fra pagine». In breve: link Markdown relativo al file, nella frase che nomina l'altra pagina; ciò che il testo non
nomina va nella sezione finale che quella regola nomina, mai in un campo `related`.

## Passo 4 — la voce di indice

Che cosa sia l'indice, e perché si legga per primo, sta in `docs/model.md`. Qui c'è la riga da
scrivere e i due modi in cui può risultare sbagliata.

La voce è **una riga sola**: un trattino, il titolo reso come link alla pagina (di una pagina cifrata,
il nome del file, se l'indice è in chiaro), e la sintesi dopo un trattino.

```
- [titolo della pagina](percorso/della/pagina.md) - la sintesi
```

Il percorso parte dalla cartella dell'indice, come in ogni link markdown: in `<area>/index.md` la
pagina `<area>/x.md` si scrive `x.md`, e una di un'altra area `../<altra-area>/x.md`. Un link scritto
dalla radice, lì, è rotto e non copre la pagina: la riga `NON IN INDICE` dice come si scrive.

La sintesi non è un riassunto del documento: è ciò che permette a chi legge l'indice di decidere
se aprirlo.

`scripts/index-audit` segnala i **due versi dello stesso arco**, e sono difetti diversi:

- **`NON IN INDICE`** — un file che il repo dichiara pagina dell'overlay e che l'indice non nomina.
  È la pagina orfana: esiste e nessuno la troverà.
- **`VOCE MORTA`** — una voce dell'indice che nomina una pagina che non è un file versionato del
  repo. È il rimando a una pagina che non esiste.

Perché `index-audit` veda la pagina nuova, il suo prefisso va dichiarato in `.index-rules` — e il
prefisso **non è ricorsivo**: una pagina dentro una sottocartella resta fuori dal perimetro, non
«pulita». Si scrive `<area>/`: con `./` davanti o con una barra doppia non selezionerebbe niente, e lo
strumento esce 2 dicendo come correggerlo.

C'è un terzo esito che **non** è un difetto: **`VUOTO`** su un indice è un overlay inizializzato e
mai popolato, esce con codice 0, ed è uno stato legittimo. Resta scritto perché «nessun rilievo»
non si legga come «ho guardato e va bene». **`CATALOGO`** è un overlay ritirato e dichiarato tale
(`docs/model.md`, «Quando un overlay ripaga, e quando si ritira»), e **`RITIRATA`** è il suo
rilievo: una pagina rientrata sotto un prefisso ritirato.

## Passo 5 — la voce di journal

Il journal di un function repo è la cartella `log/`, **una voce per file**,
`log/YYYY-MM-DD-<username>--<slug>.md`, con la data della voce, lo username di chi scrive e lo slug
del branch, e uno slug nuovo se quel path c'è già: così due PR aperte insieme non scrivono mai lo
stesso file per la voce di journal (`index.md` resta un file solo, e due giri che lo toccano vanno ancora in
conflitto). `log.md` tiene le voci di prima e non ne riceve altre; in un tier personale il journal
resta `log.md`, append-only. Ogni voce apre con un prefisso parseabile che porta la data, e si legge
in ordine: `log.md`, poi le voci di `log/` nell'ordine in cui sono arrivate su `main`.
Il vocabolario delle operazioni è **estendibile**: chi conia un valore nuovo lo aggiunge
all'elenco del `CLAUDE.md` del repo, così il prossimo lo trova invece di reinventarlo.

**Quale operazione usa la cura**: `finding` quando si è scoperto qualcosa che non si sapeva,
`decision` quando ciò che si è scritto vincola il seguito, `fix` quando si è cambiata una cosa nel
repo. **Non** `seed`, che è del deposito, e **non** `ingest`, che è dell'indicizzazione e porta il
watermark.

**Una cosa che il journal registra e git non può registrare**, e vale la pena saperla perché
riguarda il giro dopo: la voce `seed` con cui si chiude un triage porta anche i file **considerati
e non entrati**, con il motivo, e quelli entrati nello strato 0 e **deliberatamente** non promossi a
curato, col motivo più il percorso. Git registra ciò che è entrato e non può registrare ciò che non
è entrato, quindi il journal è l'unico posto in cui un file scartato può esistere. La domanda a cui
serve è una sola, e se la pone chi cura dopo: *questo file è già stato valutato?*

## Un esempio svolto

I quattro artefatti di un giro di cura, uno accanto all'altro. **Il dominio è inventato di sana
pianta** — una cooperativa di trasporto che non esiste, con nomi di fantasia — e serve solo a
mostrare la forma: nomi, percorsi e contenuti non vengono da nessuna istanza reale.

```
1. la riga dell'originale, che sta nell'archivio col nome con cui è arrivato: _raw/originals.md
   | verbale-collaudo-pensiline.pdf | esito del collaudo, sei pensiline | se si contesta una misura | documenti | Collaudi/2026 | 9f2c... |

2. la pagina derivata: pensiline/collaudo-delle-pensiline.md
   ---
   type: source
   title: "Collaudo delle pensiline della linea nord"
   sources: ["_raw/originals.md"]
   summary: "Esito del collaudo: sei pensiline conformi, due da rifare per il drenaggio"
   updated: 2026-03-05
   owner: Anna Ferri
   tags: [collaudo, pensiline]
   ---
   # Collaudo delle pensiline della linea nord
   Le sei pensiline della linea nord reggono il carico di neve del capitolato.
   Due di esse, alle fermate 3 e 7, hanno il drenaggio sottodimensionato e vanno
   rifatte prima della stagione fredda; le altre quattro non richiedono interventi
   (verbale-collaudo-pensiline.pdf, p. 4).

3. la voce di indice, una riga in index.md
   - [Collaudo delle pensiline della linea nord](pensiline/collaudo-delle-pensiline.md) - stato delle sei pensiline, e le due da rifare

4. la voce di journal, un file nuovo: log/2026-03-05-<username>--collaudo-pensiline.md
   ## [2026-03-05] finding | Due pensiline su sei hanno il drenaggio sottodimensionato
   Derivato dal verbale di collaudo elencato in _raw/originals.md. La pagina la mantiene Anna Ferri, che tiene la
   linea nord.
```

Tre cose da notare, e sono quelle che l'esempio esiste per mostrare. Il nome del file curato parla
delle **pensiline**, non del verbale. Il corpo **afferma** — dice che cosa è vero delle pensiline —
invece di riprodurre il verbale. E la voce di journal nomina un **manutentore**, che è la risposta
alla domanda del passo 1: qui non è il content owner del repo, quindi la pagina porta anche `owner:`.

## Passo 6 — il watermark, e come si sa che cosa resta

Ogni voce `ingest` del journal termina con una riga `coverage: <sha>`, che è HEAD del repo nel
momento in cui le fonti sono state esaminate. Il controllo incrementale si può fare a mano, dalla
radice del function repo:

```sh
{ echo log.md; git log --first-parent --reverse --diff-filter=A --name-only --format= -- ':(glob)log/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md'; } | while IFS= read -r f; do [ -f "$f" ] && grep -h '^coverage: ' "$f"; done | tail -1
git diff --name-only <ultimo-coverage>..HEAD
```

Il primo comando legge le voci nell'ordine di arrivo su `main`, da `main`; il pattern prende anche un file di dati
col prefisso di data e senza username e slug, e legge la copia di lavoro: è il controllo a mano. Quello che conta
è `ingest-audit`, qui sotto, che legge da `HEAD` le sole voci, cioè i file col nome intero.

**Più voci `ingest` arrivate con lo stesso commit**, per esempio con una PR sola, il comando a mano le dà in ordine
di nome: fra due dello stesso giorno può prendere il `coverage:` più vecchio dei due, e una voce rinominata può non
darla. `ingest-audit` fra due dello stesso giorno prende il `coverage:` il cui commit contiene l'altro; se nessuno dei
due contiene l'altro, quale sia l'ultima non si sa: lo dice, ed elenca i file cambiati dopo l'uno o dopo l'altro.

I domini che nessuno ha indicizzato si riconoscono invece dal marcatore letterale
`(non ancora indicizzato)` accanto alla loro riga in `index.md`.

**`scripts/ingest-audit` fa le due cose in un colpo solo**, dice anche quali originali sono fuori posto (più sotto), e legge dall'ultimo commit (`HEAD`): l'indice, il journal e
il confronto vengono tutti da lì, e un file modificato e non ancora committato non conta. Si esegue dalla radice del function
repo, e i suoi esiti si leggono così — **non** sono tutti sulla stessa scala:

```sh
<kit>/scripts/ingest-audit .
```

- **codice 2** — il repo non ha, nell'ultimo commit, `index.md` e un journal (`log.md` o `log/`): non è un repo con overlay, o non ci è
  stato onboardato. Di indice e pendenze non c'è niente da misurare; se il repo dichiara i suoi archivi, come un'umbrella, l'elenco
  degli originali fuori posto esce lo stesso.
- **codice 0, e dice che non trova nessun watermark** — il primo ingest non è avvenuto. Va
  considerato pendente tutto lo strato 0 e 1 elencato in `index.md`.
- **codice 0, con un watermark** — elenca i file di strato 0 e 1 cambiati dopo quel punto, oppure
  dice che l'overlay è allineato.
- **codice 3** — il watermark c'è ma il suo commit **non è nel clone**: un rebase, uno squash, un clone
  superficiale; oppure il journal **non si legge**: una voce cifrata su un clone senza la chiave, o
  un filtro che fallisce, e lo strumento nomina il file. Vale anche se il commit che manca è di una sola fra più
  voci `ingest` dello stesso giorno arrivate insieme, e in un clone superficiale quando la storia che c'è non basta a
  dire quale sia l'ultima: lì `git fetch --unshallow`, e si rilancia. Non vuol dire «niente da fare»: vuol dire che la
  misura non si può fare, e che finché resta così quello strumento non risponde alla domanda.

**Prima di tutto questo elenca gli originali fuori posto**, in un repo che dichiara i suoi archivi in `.kit-archives`. Il codice di
uscita non cambia, e una kb in ordine legge «niente da segnalare».

- `IGNORATO`: un documento, un'immagine o una registrazione (lo dice l'estensione, con l'elenco del pre-commit) che git ignora, e che quindi sta su quel disco solo. È la sola parte che
  guarda il disco e non l'ultimo commit, quindi la risposta cambia da un clone all'altro. Non guarda `_triage/`, `credentials/`, le cartelle che
  cominciano con un punto, come `.local/`, e quelle che uno strumento rigenera, come `node_modules/` e `dist/`, né un altro repo clonato lì dentro. Un file con lo stesso nome di una riga di `originals.md` lo conta e
  non lo elenca: lo dà per quello già archiviato, e se è un altro documento non lo sa.
- `RIGA`: una riga di `originals.md` senza nome, posto o sha256, o che nomina un archivio non dichiarato. Una riservata porta
  `riservato` al posto dello sha256, la categoria nella colonna del nome e a chi chiederlo in quella del posto.
- `PAGINA`: una pagina che ha `originals.md` fra i suoi `sources`, e nessuno dei documenti che nomina ha una riga lì, nell'elenco citato, o sta nel repo. Se uno ce l'ha e un
  altro no, tace: una pagina nomina anche documenti che non sono suoi originali. Tace anche se l'elenco citato non si trova in questo repo.
- `ORIGINALE`: un'email, una pagina web salvata o un disegno esportato, sotto `_raw/`, che per git sono testo e il commit lascia passare. Quelli che
  c'erano prima del commit che ha dichiarato gli archivi li conta in una riga e non li elenca, e i `.txt` di prima non li guarda. Di un file che dichiara in `source_kind` da quale sistema viene non dice niente. Un PDF o un'immagine in `_raw/` qui non escono: li ferma il
  commit, e il controllo sul forge.

Di un elenco cifrato che il clone non apre dice che non l'ha guardato, e di una riga dice il posto, mai il testo.

**E un elenco di pendenze non è un elenco di compiti**: vale quanto dice la prima sezione di questa
pagina sul rapporto fra deposito e cura.

## Passo 7 — i tre file di regole che il repo scrive di sé

Tre strumenti del kit non portano dentro nessuna conoscenza di dominio: la chiedono al repo, in tre
file che stanno nella sua radice. Sono `.frontmatter-rules` (quali chiavi il frontmatter deve
portare), `.index-rules` (dove sta l'indice e quali file sono sue pagine) e `.deixis-rules` (quali
cartelle sono strato curato). Il template ne spedisce una versione iniziale per ciascuno.

**A differenza del prefisso di `.index-rules` (passo 4), l'area che `.deixis-rules` dichiara è
ricorsiva**: una sottocartella di un'area dichiarata ne fa parte. Il `<glob>` di
`.frontmatter-rules` ha la stessa sintassi vista al passo 3, quella di un file di esclusione di
git. Su nessuno dei function repo reali una di queste due dichiarazioni esisteva ancora prima che
la skill di cura le proponesse.

**Un codice 3 non è un pass**: vuol dire che il file di regole manca, o che c'è e non dichiara
nessuna regola, cioè che non è stato guardato niente. Un controllo che evapora in silenzio si legge
come un giro pulito, ed è la ragione per cui l'assenza di dichiarazione esce 3 e non 0.

**Due codici 3 che invece sono lo stato giusto**, e non vanno corretti. `index-audit` esce 3 su un
repo **senza overlay**, come l'umbrella: lì non c'è nessun indice da confrontare con nessuna pagina.
E `deixis-audit` esce 3 su un function repo appena istanziato, perché una pagina curata quel
repo non ce l'ha ancora: le cartelle di pagine nascono col primo ingest, e le cartelle di dominio
col primo materiale. Diventa 0 quando dichiari la prima area.

**La dichiarazione dei deittici è positiva, e si fa un'area alla volta, dopo la passata
sull'esistente.** Uno standard non blocca su un corpus che lo precede: dichiarare un'area prima di
averla riletta produce un elenco di rilievi su testo che nessuno ha riletto, cioè un
controllo che si smette di eseguire. E il rovescio: un'area curata che nessuna voce dichiara non
viene guardata, e nessuna cifra della riga di riepilogo lo dice.

**Che cosa presidia `deixis-audit`**, ed è il vincolo di scrittura che riguarda ogni documento
curato. La sezione «Registro» di `templates/org-annex/function-repo/.claude/rules/curated-layer.md` fissa il registro dello
strato curato, e nell'istanza lo stesso testo vive nello stesso path di ciascun function repo. Il
senso dei suoi vincoli è uno: una pagina curata va scritta come se nessuno la stesse leggendo in un
momento preciso, perché la leggerà chi non era presente, e la leggeranno agenti che del contesto
hanno solo il file. Quindi niente lettore sottinteso a cui rivolgersi, niente autore che dice «io»,
e niente parola che per essere capita richieda di sapere quando il testo è nato: «adesso», «ieri»,
«come dicevo sopra» sono le forme che `deixis-audit` intercetta, e il registro spiega perché.

**Il confine, e senza il journal si romperebbe.** I tre vincoli valgono dove l'affermazione **non
porta con sé la propria data**. Dove la porta sono corretti e spesso necessari, e le classi sono
tre: una voce di journal, che il proprio prefisso data per costruzione; il materiale dello strato 0,
che è congelato; e un documento che porta la data nel proprio nome — un audit, un verbale, uno
snapshot — perché chi lo apre la data ce l'ha prima di leggere.

I cinque controlli si eseguono così, dalla radice del function repo:

```sh
python3 <kit>/scripts/frontmatter-audit .
python3 <kit>/scripts/index-audit .
python3 <kit>/scripts/deixis-audit .
python3 <kit>/scripts/rules-audit .
python3 <kit>/scripts/refs-audit .
```

**`rules-audit` non legge il repo: legge i tre file di regole fra loro**, ed è qui che serve,
perché è in un giro di cura che una pagina nuova viene dichiarata su un asse solo. Ognuno dei
tre strumenti sopra risponde bene sul proprio perimetro, e una pagina dichiarata in
`.deixis-rules` e non in `.frontmatter-rules` esce pulita da tutti e tre, perché due non la
stanno guardando; il rilievo di `rules-audit` nomina il file e l'asse che gli manca, e cade con
la riga di regole del passo. La skill di cura e `curate-page` eseguono da sé tutti e cinque. **Se
un'area è stata rinviata** (`.deixis-rules` dopo la passata sull'esistente), `rules-audit` esce 1 con
`SENZA DEIXIS-RULES` sulle sue pagine finché non la dichiari: `curate-page` lo dà per atteso, in
quel giro e nei successivi, i controlli sul forge no.

**La riga di riepilogo ha più di una cifra, e servono tutte.** Zero rilievi con accanto una regola o
un prefisso dichiarati `INUTILE` è una dichiarazione da correggere, non un giro pulito; e un
perimetro a zero — nessun file preso da nessuna regola — è un giro che non ha guardato niente, e il
codice di uscita non lo distingue da un repo a posto. Lo stesso vale per i file **non leggibili** e
per i **link rotti**, che stanno in una `NOTA`: sono pagine che nessuno ha controllato. Un file non
leggibile può leggersi su un altro clone (manca la chiave, o i permessi); un link rotto no, è uguale
su tutti, e si rimette e si versiona il file a cui porta, o si toglie il link. Una pagina che è un link
a un file di un sottomodulo non si legge su nessun clone: si controlla nel repo del sottomodulo. E la
`NOTA` sui **blocchi di codice che nessuna riga chiude** dice da quale riga in poi la pagina non è stata
guardata: si chiude con una riga che porta solo gli stessi segni, nella stessa colonna di quelli che
lo aprono, e con lo stesso `>` davanti se c'è.

## Passo 8 — fino a `main`, per la strada del repo

**Nel profilo semplice il review gate non c'è.** La strada è la sezione «Come si porta una modifica a
main» del `CLAUDE.md` del repo, che dice della PR, di chi approva il diff, di chi unisce e di quando la
PR resta aperta: si segue da lì. Il primo giro in un'area nuova ha una particolarità: **porta
anche le righe del passo 7, cioè tocca i file di regole**, e quella PR la unisce un maintainer.

**Nel profilo rigoroso, e in un'organizzazione nata prima dei profili, si passa dal review gate** prima di mergiare, e il documento è `docs/gate.md`.
Il comando, dalla radice del clone del kit, con il branch di persona e il percorso del function repo:

```sh
<kit>/scripts/review-gate --branch <branch di persona> <percorso-del-function-repo>
```

Se il branch non ha commit avanti a `main` risponde che non c'è niente da riesaminare, con uscita
4, senza chiamare nessun modello.

Quello che serve sapere qui è una riga sola: un documento curato nuovo è classificato **tier
human**, quindi il gate può dare `PASS` e il merge resta di chi possiede il repo. Non è un
ostacolo: è la conseguenza del fatto che questo strato è l'unico in cui un file afferma qualcosa
per conto del repo.

**Un tier di una kb personale** un profilo non lo dichiara, e di norma il gate non lo usa, perché
scrive una persona sola: lì il branch lo porta su `main` lei, com'è sua abitudine.

## Farselo proporre dalla skill di cura

Gli otto passi qui sopra restano la specifica: la skill `kb:curate` li esegue, non li
sostituisce. È una skill engine, installata per-utente come quella di triage, ed è
**propose-first**: mostra il piano — la pagina, la voce di indice con la sezione dell'`index.md`
in cui va a finire, la voce di journal, e le righe di regole che presidiano l'area nuova — come un
file, e non scrive niente finché tu non lo confermi. Confermare con correzioni vuol dire editare
quel file.

Solo dopo la conferma lo strumento che la skill invoca, `scripts/curate-page`, scrive i byte del
piano con il gesto esplicito `--apply`: senza, si ferma all'anteprima. **Non committa**: il commit
sul tuo branch resta un gesto tuo, come nel triage.

I suoi esiti sono quattro: **0** il piano regge, scritto se hai passato `--apply`; **1** il piano
non regge (una destinazione fuori dallo strato curato dichiarato, una pagina che esiste già, una
voce di indice che finirebbe fuori dalla sua sezione, un'area senza le righe che la presidiano e
senza un rinvio esplicito, fra gli altri), oppure, con `--apply`, lo stato appena scritto non passa
i cinque controlli, e allora i file restano scritti e in staging; **2** un problema d'uso, d'ambiente, o un albero di
lavoro sporco; **3** NON HO GUARDATO, quando il repo non dichiara niente su cui misurare.

**Il 3 di `curate-page` senza `--apply` è il terzo caso in cui un 3 è lo stato giusto**, accanto ai
due che il passo 7 elenca (`index-audit` su un repo senza overlay, `deixis-audit` su un repo appena
istanziato): l'anteprima è riuscita, il piano si legge, e ciò che manca sono le dichiarazioni che
la voce di regole del piano propone.

## Quando due originali dicono cose diverse: l'esperienza di un'istanza

Un curato può derivare da più originali, ed è la ragione per cui `sources:` è una lista. Prima o
poi due di quegli originali si contraddicono: arrivati con due depositi diversi, raccontano lo
stesso oggetto in due modi. **Questa sezione non è una regola del kit**: nessuno degli otto passi
la richiede, e la skill di cura non la esegue. È il modo in cui un'istanza ha conciliato più
depositi discordi in un function repo, e sta qui come esperienza da cui partire. Se la tua
istanza incontra il caso, com'è andata va segnalato al kit: è così che la pratica di un'istanza
diventa regola, o cade.

**Il primo gesto è decidere chi ha autorità, prima di leggere gli originali insieme, e
registrarlo.** Senza quella decisione vince l'originale che dice di più: ha una risposta dove
l'altro tace, quindi gli si dà ragione quasi sempre, e nessuno strumento lo segnala, perché i
documenti restano coerenti fra loro e i riferimenti risolvono. Nel vocabolario del kit la
decisione è una voce `decision` del journal (passo 5).

**L'autorità si decide per tipo di affermazione, non per originale intero né per data.** Sullo
stesso oggetto un originale può valere per ciò che si vuole ottenere e un altro per le decisioni
di dettaglio già prese. La data non dice quale dei due venga dopo nel merito, perché un deposito
può sovrapporsi a un altro nel tempo invece di seguirlo. E un originale che arriva dopo si pesa
quando arriva: non eredita l'autorità di quelli che c'erano.

**L'autorità decide che cosa è vero, e non decide il dettaglio.** Dove l'originale autorevole
parla, vince. Dove tace, il dettaglio dell'altro entra se è compatibile con ciò che dice; non
basta che non lo contraddica. Cade anche se nessuno lo smentisce, quando presuppone un modo di
lavorare che l'originale autorevole ha cambiato. E dove l'autorevole aggiunge qualcosa con meno
dettaglio dell'altro, il dettaglio che manca si chiede al manutentore della pagina, invece di
tenere quello dell'originale che ha perso.

**Quando il materiale nuovo è un atto e non un racconto**, cioè cambia l'oggetto invece di
descriverlo, come una versione rilasciata: una riga del curato cade quando presuppone ciò che
l'atto ha cambiato, anche se l'atto non la nomina. Quelle cadute le conosce chi ha compiuto
l'atto, e nell'istanza le ha elencate lui, riga per riga, insieme all'atto, invece di lasciarle
dedurre a chi cura.

**Non è meccanico.** Nell'istanza l'originale autorevole ha perso una volta su cinque
contraddizioni dirette: la contraddizione poggiava su una sola espressione di una trascrizione
automatica, che nessuno aveva inteso dire, e su una questione che il repo aveva già deciso.
Una trascrizione, nel kit, non è l'originale: l'originale è l'audio, e davanti a una discordanza
la sezione «Ingresso di materiale» del template chiede di rifare l'estrazione invece di emendare
il testo. Una contraddizione che poggia su una sola occorrenza si verifica quindi sull'originale
vero, e si porta al manutentore della pagina, la persona nominata al passo 1, prima di
applicarla. E dove l'autorità non basta a decidere, il curato non sceglie: elenca la divergenza
con le due fonti, invece di risolverla in silenzio.

## Quando il content owner non basta: l'esperienza di un'istanza

Il template chiede una cosa sola: una riga che dichiara chi possiede il contenuto di un function
repo (passo 1). **Tutto il resto di questa sezione non è una regola del kit**: nessuno strumento
lo guarda e la skill di cura non lo esegue. È come un'istanza ha vissuto quel ruolo per due mesi,
e sta qui come esperienza da cui partire. Il template ne porta due righe facoltative, in un
commento sotto la dichiarazione. Se la tua istanza le prova, com'è andata va segnalato al kit.

**La seconda linea: «che cosa è vero» può non essere tutto suo.** Nella prima settimana una domanda
su dove vivesse un pezzo del prodotto è stata assegnata al content owner ed è rimasta ferma quattro
giorni, finché una misura le ha risposto: era una domanda di direzione tecnica, e il journal l'ha
registrata come instradata male. Un'altra segnalazione, scritta per fargli confermare una scelta
tecnica, è stata chiusa come posta male. La causa era la frase che definiva il ruolo: non
distingueva il contenuto da come il prodotto si costruisce. L'istanza ha scritto il confine in
quella sezione, e i curati dall'altra parte portano in `owner:` l'altro nome. Non cambia
nient'altro: stessi branch, stessa review.

**Il patto: le domande arrivano già misurate.** Il fatto, le letture possibili, il costo di
ciascuna, una raccomandazione, così che rispondere costi una riga. Su più giri ha retto, e in uno
le raccomandazioni sono state approvate in blocco con un messaggio solo. La segnalazione ferma
quattro giorni si può leggere anche così: non portava né una misura né una raccomandazione.

**La delega: il ruolo può essere esercitato da un altro.** Dopo tre settimane il content owner ha
delegato le decisioni di contenuto a chi supporta tecnicamente, a voce e a tempo indeterminato.
L'istanza non ha scritto perché. Registrandola ha contato venti segnalazioni assegnate a lui,
quindici con la label d'attesa: diciassette sono passate a chi lavora il repo, tre sono tornate a
lui. Tre regole:

- si revoca con una riga scritta, nello stesso posto in cui è dichiarata: senza, una delega a
  tempo indeterminato non si distingue da una dimenticata;
- ogni decisione presa sotto delega porta una riga cercabile che lo dice;
- `owner:` continua a nominare chi **possiede** il ruolo, non chi lo esercita, così dove il nome
  è scritto su ogni file revocare non obbliga a ripassarli. Sotto delega quella chiave non risponde
  più alla lettera a «chi lo aggiorna»: è il compromesso. La skill di cura non lo sa, quindi può
  proporre il nome del delegato: sotto delega quella proposta si corregge.

La delega ha trasferito le decisioni e non la conoscenza: una domanda su ciò che una persona sa
aspetta ancora quella persona. Il content owner ha continuato a decidere di persona in almeno
cinque occasioni, quindi il ruolo non è sparito. **Il prezzo più alto è un altro**: chi propone e
chi decide sono diventati la stessa persona, e il presidio che contava su quella distinzione è
caduto, cosa che l'istanza ha registrato da sé. Un prezzo minore è stato nelle label: le
segnalazioni riassegnate hanno continuato a dire che aspettavano qualcuno, e chi cercava da dove
cominciare non le vedeva.

**Una cosa che l'istanza non ha provato è proprio il default del passo 1**: la sua regola chiede
`owner:` su ogni curato, quindi il nome non è mai stato ereditato. Il default del kit serve a non
ripetere lo stesso nome su ogni documento, e il rischio è un documento che risulta di una persona
che non l'ha mai guardato. Un repo che preferisce il nome su ogni curato lo chiede con `required`
sulla chiave `owner`, nel proprio `.frontmatter-rules`.

## Prima di cambiare la struttura delle cartelle

Aprire una cartella costa poco e disfarla molto, perché i link la nominano. Le due liste qui sotto le
può passare chiunque, persona o agente, **prima** di proporre la modifica a chi decide.

**Una cartella di primo livello nuova**, in un function repo o in un tier, si apre se valgono tutte:

- il tema **dura**: non è un progetto che finisce né un esperimento;
- **non entra in un dominio che c'è già**, nemmeno come pagina con il suo tipo e i suoi link;
- ha **un volume che esiste già**, oppure **un regime diverso** da quello delle vicine (chi la
  mantiene, come ci si lavora). Dover cifrare qualche file non basta: il livello lo porta il nome
  del file, in qualunque cartella;
- il **nome** regge contro il vocabolario già in uso nel repo: non è sinonimo di una cartella che c'è,
  né omonimo di un tipo di pagina.

Sotto il primo livello si comincia con una pagina, e la cartella nasce quando le pagine sullo stesso
tema sono abbastanza da non trovarsi più a colpo d'occhio. Una cartella non si crea vuota.

**Prima di proporre una modifica di struttura**, cinque domande. Una risposta che manca si scrive
nella proposta come domanda aperta:

1. **Ammissione**: è vero, e chi lo dice? Cambia, o è un originale da conservare com'è? Si ricava già
   da qualcos'altro, e allora basta un link?
2. **Collocazione**: quali cartelle esistenti sono state guardate, e perché nessuna va bene?
3. **Stato**: ciò che è accertato, ciò che è supposto e ciò che è deciso restano distinguibili dopo lo
   spostamento?
4. **Coerenza**: quali pagine e quali decisioni già prese dicono qualcosa di diverso, e quali link
   vanno aggiornati?
5. **Tenuta**: se il materiale cresce molto, la struttura regge o va rifatta?

## Che cosa questa versione del kit non porta

**Che cosa la skill di cura non fa, ed è il confine vero rimasto.** Non lancia il gate, non
scrive il watermark, non tocca lo strato 0, non committa.

**Il ritmo con cui si rifanno questi controlli** — dopo ogni giro di triage, a cadenza fissa, dopo
un aggiornamento del kit — non è di questa pagina: sta in `docs/maintenance.md`, e la frequenza
la decide chi mantiene l'istanza su ciò che quella pagina dice.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del kit,
che non viaggiano con questo repository: `adr/0008-curated-layer-standard.md` (ammissione, nome,
registro dello strato curato), `adr/0005-intake-triage.md` (perché la cura è un file nuovo che cita
l'originale) e `adr/0012-deposit-provenance-contract.md` (perché la cura è una fase a sé).
