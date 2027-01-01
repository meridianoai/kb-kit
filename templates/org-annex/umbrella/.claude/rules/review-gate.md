---
paths:
  - "**/log.md"
  - "**/log/*.md"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica un
`log.md` o una voce di `log/`, cioè il journal di un repo, e **dopo** la prima scrittura, non
prima: ma criterio e tetto si dichiarano **prima** del primo giro, e il lancio del gate non apre
nessun file: per questo il `CLAUDE.md` chiede di leggere questo file prima di lanciarlo, invece
di affidarsi al caricamento.
<!-- /kit:normativo -->

## Come si legge il verdetto del review gate

<!-- kit:normativo -->
Un `PASS` che porta dei `[WARN]` è un verdetto positivo, e i warning sono osservazioni, non
blocchi: il verdetto dice se il lavoro passa, i rilievi si leggono e si smistano. Vale anche
sotto un `FAIL`: a bloccare sono i soli `[FAIL]`, e correggere quelli non chiede di correggere
i `[WARN]`. Uno per uno, con una domanda sola — *cambia qualcosa per chi userà questo, o è una preferenza?*
Errore di fatto: si corregge adesso, ed è quasi sempre una correzione che **toglie**.
Decisione di merito: diventa una voce di backlog o una issue, non una correzione al volo.
Forma: si lascia stare.

**Il gate non si rilancia per applicare dei warning.** Ogni giro rivede anche le correzioni
del giro prima, quindi una correzione che *aggiunge* prosa crea superficie nuova e produce
il rilievo successivo; quelle che *tolgono* no, e la differenza si vede in anticipo
guardando se il rimedio accorcia o allunga.

**Un `[UPSTREAM]` non è un rilievo su codice tuo, ed è l'unico che non chiede niente al
branch.** Il kit spedisce `hooks/`, gli hook di Claude Code sotto `.claude/hooks/` e il workflow
dei controlli sul forge sotto `.github/workflows/` byte per byte, quindi ogni volta che ne adotti un giro quei file entrano nel diff della tua PR con il
contenuto che ha il kit: un difetto che il reviewer ci
trova è un difetto del kit, e per i file che il kit confronta byte per byte correggerlo qui ti
farebbe per giunta uscire una divergenza dal template. Il gate li riconosce chiedendo a git
il contenuto dalle due parti, e sotto `hooks/` anche il modo, e i rilievi che li riguardano non entrano nel verdetto.
L'azione è **aprire una issue sul tracker del kit**, non correggere e non rilanciare.

**Un hook che hai toccato tu non è in quella classe, e sotto `hooks/` «toccato» include il
modo**: stesso contenuto con il bit di esecuzione tolto è una modifica tua, ed è quella che pesa,
perché git salta in silenzio un hook non eseguibile. Sotto `.claude/hooks/` quel bit non conta:
Claude Code invoca quegli script con `python3`. Un link al posto dello script invece conta, lì e
sotto `.github/workflows/`: è un file tuo, anche se porta gli stessi byte.

**La stessa classe copre anche le righe dentro un blocco normativo**, che non sono un caso
raro: i marcatori delimitano testo che il kit ti spedisce e che tu porti
verbatim, quindi correggerlo qui non lo corregge per nessun'altra istanza e ti fa per giunta
uscire `MANCA BLOCCO` al confronto col template. Il gate ricava quegli intervalli dai marcatori
del file e li dichiara come `<file>:<prima>-<ultima>`; l'azione è la stessa, aprire una issue
sul tracker del kit. **La classificazione è per appartenenza al blocco, non per confronto col
testo del kit**, ed è voluto: altrimenti un'istanza che non ha ancora assorbito un giro
verrebbe bloccata su testo che resta comunque non suo. Il rovescio è che, se qualcuno ha
editato *dentro* i marcatori, quel difetto è tuo e questa classe non se ne accorge: a
segnalarlo è lo strumento di confronto col template, che quella divergenza la vede ed è anche
l'unico a dare il rimedio giusto, rimettere il testo del kit.

**E copre le righe di `onboarding.md` e `clone-update.md` che porti uguali al template**, anche
fuori dai blocchi: sono documenti che si rigenerano dal kit, non si correggono. Il gate confronta la
tua copia con la revisione che dichiara in fondo (`Versione **<data>**`), quindi essere indietro non
ti penalizza, e dà gli intervalli nella stessa forma. Fuori dai blocchi, le righe che hai
riempito, aggiunto o cambiato restano tue, e così i punti dove hai tolto qualcosa: un `[FAIL]` lì si
corregge. Nel dubbio una riga conta come tua, anche se il template ce l'ha uguale: se la causa non è
né una tua riga né un tuo taglio, si segnala al kit lo stesso. Se nel kit la revisione è più nuova,
prima di aprire una issue guarda se lì quella riga è già cambiata: allora basta rigenerare il
documento. Quando il confronto non si può fare, il gate scrive
`NON confrontati` e perché, e i rilievi fuori dai blocchi restano `[FAIL]`.

**Fuori dagli intervalli non cambia niente, anche nello stesso file**: un `CLAUDE.md` che porta
un blocco normativo è per il resto testo tuo, e un rilievo su una riga fuori dal blocco è un
`[FAIL]` come ogni altro.

**Dentro `_raw/**` il reviewer non giudica quello che il file dice**, e non è la stessa classe
degli `[UPSTREAM]` qui sopra: là il rilievo nasce e cambia marcatore, qui non deve nascere. Lo strato 0
riproduce e non afferma, quindi un originale che si contraddice da solo — un totale che non torna
con la propria lista, una nota che smentisce la serie che accompagna — è un fatto sull'originale
e non un difetto del tuo branch, e non esiste una correzione che lo chiuda, perché un originale
non si tocca. Restano tuoi il **deposito** e ciò che non doveva entrare affatto: dove il file è
finito, che cosa ne dice la voce di journal, una credenziale, un dato sopra la soglia che il tuo
`CLAUDE.md` dichiara. Se un giro te lo emette lo stesso sul contenuto di un originale, **non
aggiungere una glossa al manifest del lotto per farlo tacere**: quella regola sta nel prompt del
reviewer, quindi il rilievo è un difetto del kit e l'azione è aprire una issue, come per un
`[UPSTREAM]`.

Il verdetto va letto per quello che dice: sotto ogni esito il gate dichiara **quanti** file ha
trattato così. Un `PASS` non afferma che quei file sono puliti, afferma che non li ha giudicati
come codice tuo. E se un giro riemette un `[FAIL]` su uno di quei file — il declassamento è una
regola scritta nel prompt del reviewer, non un confronto meccanico come la classificazione —
quella riga è ciò che si cita nel messaggio di merge.
<!-- /kit:normativo -->

Che il gate stampi la stessa cosa sotto il verdetto è voluto: quella riga arriva nel momento
in cui si sta per sbagliare, questa sezione è l'unica delle due che una sessione può aver già
letto prima di lanciarlo.

## Quando il gate ha finito

<!-- kit:normativo -->
Il gate dice se un lavoro passa, non quante volte va interrogato. Quella condizione si
dichiara **prima del primo giro**, non si trova per strada, ed è un **filtro**: un giro nuovo
non si apre **mai** per un rilievo che non riguardi il comportamento di ciò che si spedisce, o
un'affermazione falsa che il lavoro stesso ha scritto. Dice cosa non basta, non cosa obbliga —
sotto un `PASS` a decidere resta la sezione qui sopra, e i warning non fanno rilanciare il
gate.

Insieme al criterio si dichiara un **tetto ai giri**, che vale sul blocco e non sulla
sessione. Non serve a fermare, perché a fermare è il criterio: serve a rendere lo sforamento
un fatto invece che una deriva, ed è l'unico numero della procedura che possa risultare
sbagliato. Si stima sul **tipo di affermazione** che il diff contiene e sulla sua ampiezza,
non sul tipo di file: un diff di sola prosa che porta delle misure costa quanto uno di codice,
perché ogni cifra è un'asserzione che qualcuno dovrà verificare.

**La stima però non è ancora il tetto**, perché il tetto conta *tutti* i giri, compresi quelli
che il paragrafo «Un `PASS` di un reviewer solo» qui sotto rende dovuti. Se stimi `n` giri di
**merito** — quelli che troveranno qualcosa da correggere — il conto non è `n`: ciascuno può
costare **due** invocazioni, perché il rilievo può uscire solo al secondo provider dopo che il
primo era passato, e dopo l'ultima correzione ne servono **due pulite**, una per provider. Il
tetto onesto è quindi `2n + 2` nel ramo peggiore e `n + 2` in quello in cui i rilievi escono
tutti al primo provider. **Si dichiara il primo**, non il secondo: un tetto stimato sul ramo
fortunato lo sfora il ramo sfortunato, che quello stesso paragrafo descrive, e allora smette di
misurare proprio quando servirebbe. Con `n = 2` si dichiara **sei**. Se il gate stampa **livello
1 o 2**, quel paragrafo non rende dovuto nessun giro, e il tetto onesto è `n + 1`: i giri di
merito più quello pulito. Il livello si sa prima del primo giro, perché dipende dalle classi dei
file toccati, dai blocchi normativi che portano e dalla politica in `triage.json` che il gate
trova, che da un worktree può non essere quella dell'istanza (vedi «La politica il gate la trova
per nome» qui sotto); nel dubbio, o se una correzione può toccare un blocco, si dichiara il tetto
del livello 3.
E se invece a essere
sbagliata è la stima di `n`, lo sforamento è un multiplo del tetto e dice quello che deve dire:
il blocco era troppo grande.

**Arrivare al tetto con un giro ancora dovuto non chiude il blocco.** Il giro si
fa e lo sforamento si dichiara. Un merge senza verdetto non è una chiusura più rapida: è un
blocco chiuso senza il controllo che lo chiude, e una verifica fatta a mano al suo posto non
lascia niente da rileggere a chi arriva dopo. Se invece lo sforamento è largo — non un giro in
più, ma un multiplo del tetto — non dice che il gate è severo: dice che il blocco era troppo
grande. Quello che resta si scompone e torna nel backlog come blocco a sé, invece di essere
corretto più in fretta.

**Un `PASS` di un reviewer solo non dice se il blocco è pulito**, perché non distingue «non
c'è niente» da «quel reviewer non l'ha visto», e a posteriori quella distinzione non si
ricostruisce. Chi produce il verdetto è un parametro del gate — provider, modello ed effort si
dichiarano con `REVIEW_GATE_PROVIDER`, `REVIEW_GATE_MODEL` e `REVIEW_GATE_EFFORT` — e le CLI
per cui il kit ha misurato sono due: quali siano lo dice il gate stesso, che rifiuta un terzo
valore nominando quelle che conosce.

**Vale per i diff di livello 3.** Il livello lo stampa il gate, dalla politica che questa istanza
dichiara nella chiave `gate` di `triage.json`, quando la trova (vedi «La politica il gate la trova per nome»): a livello 1 e 2 l'istanza ha deciso che quella
classe di file vale un revisore solo, e un `PASS` chiude. Senza politica dichiarata ogni diff che
esce dai domini di scrittura degli agenti, o che dentro i domini cancella un file, è di livello 3.

**La politica il gate la trova per nome.** Cerca `triage.json` nella cartella sopra la radice del
repo in review, e se lì non c'è più in alto; ne prende la voce il cui `path` porta a quel repo, che per
un repo clonato accanto a `triage.json` è il **nome della cartella**. Da un
worktree, compresi quelli che Claude Code apre in `.claude/worktrees/<nome>`, o da un clone fuori
dall'umbrella o con un altro nome, e senza un manifest passato con la variabile qui sotto, non
trova il file o la voce, e usa il default del kit senza fermarsi: `dominio` torna a 1, e con
`--merge` il gate prova a mergiare da sé un diff che l'istanza voleva far guardare a una persona.
Lo dice soltanto la riga della politica, che in quel caso è
`-- politica del gate: default del kit: …`, e il livello che quel giro stampa non è quello
dell'istanza. Quindi da un worktree, se questa istanza una politica l'ha dichiarata, il gate si
lancia fin dal primo giro sul clone che sta nell'umbrella, che vede lo stesso branch perché i
worktree condividono i branch del clone:

```sh
<kit>/scripts/review-gate --branch <branch> <clone nell'umbrella>
```

Il clone nell'umbrella dev'essere pulito, e un worktree aperto dentro di lui lo sporca finché il
suo `.gitignore` non porta la riga `.claude/worktrees/`: senza, il gate si rifiuta di partire.

L'altra strada è `REVIEW_GATE_MANIFEST` col path di un secondo file fuori dal repo, nello stesso
formato di `triage.json`, con la voce di quel repo e `path` uguale al nome della cartella del
worktree: va riscritto per ogni worktree che ha un nome nuovo. Da un clone separato, fuori
dall'umbrella o con un altro nome, vale solo questa seconda strada: il clone nell'umbrella i
branch di un altro clone non li condivide, e se ne ha uno locale con lo stesso nome il gate
rivede quello quando è uguale o avanti rispetto al branch spinto, che chiede al remote `origin`
all'URL da cui il clone legge, mentre se è indietro, divergente o una riscrittura non ancora spinta
si ferma con uscita 2 prima della review e stampa il rimedio del caso, da eseguire dentro quel
clone. Se il remote non risponde, il confronto è con il ref dell'ultimo fetch, e il gate si ferma
solo per ciò che quel ref porta: un locale indietro rispetto al remote ma non rispetto a quel ref,
o quando quel ref manca, si rivede senza fermarsi, e lo dice la riga `-- non so che cosa ha origin`
prima dell'intestazione. Il commit rivisto lo dice la riga `-- commit rivisto:` sotto
l'intestazione del gate.

**Da un worktree `--branch` si dà sempre**, anche quando il branch di lavoro è uno solo: senza, il
gate cerca i soli branch `u/**` e `agent/**`, e se il worktree ha commit che quella ricerca lascia
fuori (il branch `worktree-<nome>` di Claude Code, un nome qualunque, un HEAD staccato) si ferma
con uscita 2 invece di rivederne un altro; e passare il clone come argomento senza `--branch` fa
guardare l'HEAD del clone, non il worktree. **E `--merge` da un worktree si ferma prima della
review**, con uscita 2, quando `main` è aperto nel clone, cioè quasi sempre, e il diff è uno che il
gate mergerebbe da sé (con un file tier human, o a livello 2 o 3, la review si fa, e con un `PASS`
esce 3): il merge il gate lo fa nel working tree da cui parte. Il gate lanciato sul clone
nell'umbrella, la prima delle due strade, serve anche a questo; con `REVIEW_GATE_MANIFEST`
`--merge` da un worktree resta fermo per la stessa ragione. **Mentre gira sul clone, sul branch
dal worktree non si committa**: il blocco dei commit durante la review vale solo nel working tree
in review, quindi lì il commit passa. Con `--merge` e un diff che il gate mergerebbe da sé il gate
se ne accorge e non mergia (uscita 2, `MERGE NON FATTO`, il branch si è mosso); con un'uscita 3
stampa la riga `review-gate: ATTENZIONE, <branch> si e' mosso durante la review`, e chi mergia a
mano mergia lo sha che quella riga nomina, oppure rilancia il gate, che rivede il branch com'è
adesso. Con l'uscita 2 il giro va rifatto.

**L'umbrella stesso è un caso a parte**, e il rilancio lì non serve: il gate cerca dalla cartella
sopra l'umbrella in su, dove il suo `triage.json` non sta, e quello che l'umbrella tiene dentro di sé
lo rifiuta anche passato con la variabile, perché lo scriverebbe il branch in review. La politica
dell'umbrella sta in un file fuori dall'umbrella, passato con `REVIEW_GATE_MANIFEST` o messo in una
cartella più in alto, con una voce il cui `path` porta all'umbrella; con la variabile basta il nome
della sua cartella.

**Quanto la regola ti obbliga dipende da quante di quelle CLI hai sul nodo**, e le due frasi
non sono la stessa:

- **con tutte e due installate, un giro solo non chiude un blocco di livello 3.** Si rilancia sullo
  **stesso commit** con l'altra, e quel giro sta **dentro** il tetto e non accanto; se il
  rigiro esce `FAIL`, dopo la correzione ne servono **due**, uno per provider, perché il
  `PASS` di prima è stato dato su un commit che non esiste più. Le due variabili si cambiano
  **insieme**, perché cambiare il solo provider lascia in ambiente il modello dell'altro e il
  giro muore senza verdetto. È un secondo giro a pagamento per ogni blocco di livello 3, ed è il prezzo
  dichiarato di quella distinzione;
- **con una sola, il rigiro non si può fare, e allora la distinzione si dichiara invece di
  comprarla**: il commento di chiusura dice che quel `PASS` non è confermato. Un `PASS`
  confermato e uno non confermato non sono lo stesso esito, e chi legge dopo non ha nessun
  modo di ricavare quale dei due ha davanti se non gliel'ha detto chi ha chiuso.

Quello che la regola non è, in nessuno dei due casi: un divieto di chiudere. Su un nodo con una
CLI sola i blocchi chiudono, e chiudono dichiarando cosa non si è potuto misurare.

Criterio, tetto e giri effettivi si scrivono **dove il blocco si chiude**, cioè nel commento
che chiude la issue, non negli appunti della sessione che li ha prodotti; nel messaggio del
merge basta la forma minima `(gate PASS <provider>, <n> giri su tetto <m>)`, dove `<provider>` è chi
ha dato i `PASS` che chiudono (`codex+claude` se sono due) e **si copia dalla riga `== ESITO` di quei
giri**, mai da ciò che si credeva di aver lanciato: con una variabile rimasta nell'ambiente gira un
revisore e se ne dichiara un altro. Un tetto dichiarato in
apertura e mai riportato alla fine non può risultare sbagliato, quindi non misura niente, e
un criterio che nessuno rilegge non può risultare applicato male.
<!-- /kit:normativo -->

Il gate questa regola non la stampa, e non è una dimenticanza: quando il suo output arriva, il
criterio andava già dichiarato. Le due cose che una sessione legge nei due momenti in cui
servono sono diverse, ed è il motivo per cui questa sta qui e non sotto un verdetto.
