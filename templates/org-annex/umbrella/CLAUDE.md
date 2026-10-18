# CLAUDE.md (<org>/kb-meta)

Umbrella del company kb dell'org **<org>**. Organizzato per audience/funzione: ogni
funzione è un repo (`kb-<function>`) clonato come sottocartella di questo umbrella.
Vedi README.md per la mappa repo.

## Node ownership
- Primary: <primary-node> (`<path-umbrella>`)
- Secondaries: <nodi mirror> — pull only; le scritture passano dal primary o da branch
  `u/*`/`agent/*` pushati al remote

## Conventions

- **Firma dei commit**: <richiesta / non richiesta>. Se richiesta, l'onboarding dice come
  configurarla; la parte che non si dimentica di scrivere e' che l'indirizzo email dell'org
  deve stare fra le email verificate dell'account del forge, altrimenti la firma e' valida
  ma i commit restano non attribuiti.
- Nuovo function repo: `<github-org>/kb-<function>`, clonato in `<path-umbrella>/<function>/`.
- Materiale sensibile: git-crypt nel repo pertinente (pattern `.gitattributes`:
  `*.secret.*`, `secrets.md`, cartelle di dominio). Il suffisso `.secret.` conserva
  l'estensione vera, quindi il rimedio per-file vale anche su un binario. La cifratura si
  accende repo per repo, in un secondo stadio: finché un repo non l'ha accesa, un file che un
  pattern prende viene **rifiutato** al commit sui cloni che hanno attivato gli hook del kit
  (un clone senza hook non esegue nessun controllo), perché entrerebbe in chiaro. Quindi il
  suffisso si usa solo nei repo che cifrano. Un repo cifra se `git ls-files .git-crypt`
  risponde qualcosa; un repo cifrato con la sola chiave simmetrica quella cartella non ce
  l'ha, e lo dice chi lo ha impostato. Che il tuo ruolo riceva la chiave lo dice
  `access-matrix.md`, non il repo.
- Harness (tools, credentials, skills, MCP config) vive **dentro il function repo**
  che lo usa. Secrets org-wide di back-office: nel repo admin (o equivalente).
  **Root = handbook condiviso con tutti gli onboardati, zero segreti** (i pattern
  git-crypt restano dichiarati: finché la root non cifra, la rete è il rifiuto al commit,
  non la cifratura); tiene convenzioni, repo map, profilo org e `access-matrix.md`.
- Branch per persona: `u/<github-username>` (lo username GitHub dell'autore, NON
  quello unix; un agente lo ricava con `gh api user -q .login` e crea il branch al
  primo lavoro), identico su tutti i function repo dell'org; merge su `main` solo dopo
  review. La protezione di `main` sul remote: <attiva / assente, perché il piano del forge
  non la offre su repo privati>; dove è assente, `main` lo protegge il pre-push
  `install-main-guard` di ogni clone, cioè una regola che il clone applica a sé, e un clone
  senza il guard non è protetto. Agenti autonomi non riconducibili a una persona: `agent/<nome>`.
  **Questa regola PREVALE su qualunque default commit-immediate**: mai commit diretti
  su `main`. I commit proposti da un agente portano SEMPRE il trailer di provenance
  (`Co-Authored-By: <modello>` o `Agent: <nome>`).
- LLM-wiki overlay: **per function repo** (`index.md` + `log.md` + entity page nel
  repo che li possiede); mai un grafo cross-repo (i riferimenti tra repo sono seam
  espliciti `repo + path`).

## Da dove si lavora

<!-- kit:normativo -->
Le direttive con cui una sessione parte sono quelle della cartella da cui parte e quelle delle
cartelle che la contengono. Quelle dei repo clonati più in basso non sono fra queste: entrano
solo quando la sessione legge, scrive o modifica un file di quella cartella, e fino a quel
momento una sessione aperta qui ha le regole di questo repo, non quelle dei repo su cui potrebbe
finire a lavorare nel corso del turno. Non è un dettaglio di configurazione: quello che la
sessione ha caricato è l'unico insieme di regole che conosce, e dall'interno non ha modo di
accorgersi di quelle che le mancano. Le regole che si vanno a leggere a mano sono quelle che si
sa già di dover cercare; le altre, per quella sessione, non esistono.

Da cui una regola sola: **il lavoro su un repo si fa da una sessione aperta in quel repo**. Se
durante un turno il lavoro si sposta altrove, ci si sposta là con `/cd`, che carica le regole di
quella cartella, o si chiude la sessione e se ne apre una nuova là, invece di proseguire da
qui. Vale dentro l'istanza — un function repo porta regole sue, che non sono fra quelle con cui
parte una sessione aperta nella root dell'umbrella — e vale verso fuori.

**Un'eccezione, e non è un mestiere: è una condizione.** Vale per **un lavoro le cui
destinazioni sono note prima di cominciare**, cioè che sa quali repo tocca prima di toccarne il
primo.

Il triage del materiale in ingresso è il caso che l'ha fatta scrivere, ed è quello che la mostra
meglio: quel flusso attraversa il confine fra repo **per costruzione**. Lo staging è unico e sta
nella root, perché chi riceve un documento spesso non sa ancora a quale audience appartiene, e
quella è esattamente la decisione che il triage prende; la destinazione è un function repo; e un
giro può atterrare in **due** function repo. Le tre insieme non lasciano nessuna sessione che
soddisfi la regola e faccia un triage vero: una aperta nella root ha il materiale e non ha le
direttive della destinazione, una aperta nella destinazione presuppone la decisione che il
triage doveva prendere, e con due destinazioni non esiste nessuna cartella da cui aprirla.

**Ma quella proprietà il triage non ce l'ha in esclusiva**, ed è il motivo per cui l'eccezione è
scritta sulla proprietà e non sul mestiere. Un lavoro di allineamento che porta la stessa riga
su tre repo nominati la ha per costruzione — la lista dei repo la decide il blocco, non la
scoperta strada facendo — e spezzarlo in tre sessioni renderebbe **possibile che i tre
divergessero**, che è esattamente ciò che quel lavoro esiste per impedire.

Quindi una sessione così gira dalla root e può scrivere nei repo che ha nominato, **a
condizione** che di ciascuno legga il `CLAUDE.md` e la sua skill operativa **prima** di
scrivere, e che la voce di journal in quel repo dica di averlo fatto — per il triage è la voce
`seed` nel `log.md`. Quella voce è una **dichiarazione, non una misura**: la scrive la stessa
sessione che doveva leggere, quindi non si legge come un controllo. Vale perché lascia una
traccia dove non ce n'era nessuna, e chi rilegge il journal vede almeno se il passo è stato
dichiarato: è più di quanto la regola generale ottenga, che è solo che nessuno si sposti.

**La condizione vale per chi scrive, non per chi coordina.** Un subagente parte con le
direttive con cui è partita la sessione che l'ha spawnato, e non con il `CLAUDE.md` di un
function repo che quella sessione ha caricato dopo: quello lo carica da sé, alla propria prima
lettura in quella cartella, e nel verso opposto vale lo stesso. Se a scrivere è un subagente, la
lettura del `CLAUDE.md` e della skill operativa della destinazione sta quindi **nel suo brief,
come passo bloccante, e la dichiarazione nel suo report**. Una sessione che legge al posto suo
soddisfa la condizione in apparenza e non nei fatti, e il controllo qui sotto non gliela
riconosce.

**La lettura prima di scrivere ha un controllo che scatta, con un perimetro preciso.** Questo
repo registra in `.claude/settings.json` un hook di Claude Code,
`.claude/hooks/read-before-write.py`, che nega una scrittura fatta con gli strumenti Write, Edit
o NotebookEdit dentro un repo annidato, cioè una cartella che porta un file di istruzioni proprio
(`CLAUDE.md`, un `CLAUDE.md` dentro `.claude/`, o `CLAUDE.local.md`) ed è la radice di un repo
git, finché quel file non è entrato in contesto per chi scrive: o perché ha letto un altro file
di quella cartella, che è il modo in cui Claude Code carica un `CLAUDE.md` annidato, o perché ha
letto per intero quel file con lo strumento Read. Una copia di un repo depositata fra gli
originali porta il suo `CLAUDE.md` senza essere la radice di un repo, e il controllo non la
conta. Il rifiuto dice quale file leggere, e conta per agente: un subagente negato legge da sé.
Dopo una compattazione del contesto i file annidati escono e si ricaricano a richiesta, e il
controllo ricomincia da capo.
Se lo script non parte, la scrittura è negata lo stesso: un controllo che non riesce a guardare
non lascia passare. Sei cose che il controllo non vede, e lì la condizione vale senza nessun
controllo: una scrittura fatta da Bash (`sed -i`, un heredoc, una redirezione), che passa senza
che nessuno l'abbia guardata; un `AGENTS.md` letto attraverso l'impostazione delle istruzioni di
progetto, che non produce l'evento su cui il controllo si appoggia, mentre un `CLAUDE.md` che è
un symlink a un `AGENTS.md` sì; la skill operativa del repo, che la condizione chiede di leggere
e che il controllo non guarda; i file di istruzioni accanto a quello letto con Read (un
`CLAUDE.local.md` vicino a un `CLAUDE.md`), che entrano solo leggendo un altro file della
cartella; una lettura e una scrittura composte nello stesso turno, dove il contenuto da scrivere
è nato prima che le regole entrassero; e una cartella di cui chi apre la sessione non ha
accettato la fiducia, perché Claude Code non esegue gli hook di un repo finché non la accorda.

**Per spostarsi davvero in un repo si usa `/cd`**, che carica `CLAUDE.md`, settings, hook e
skill della nuova cartella. `--add-dir` dà accesso ai file e porta skill e comandi, ma **non**
carica il `CLAUDE.md` di quella cartella se non con la variabile
`CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`; per un function repo dentro l'albero
dell'umbrella non serve, è già una sottocartella. La skill operativa di un function repo, invece,
a una sessione aperta nella radice non si carica nemmeno dopo una lettura là dentro, e invocarla
risponde che non esiste: il suo file si può leggere come ogni altro, ma la skill arriva con
`/cd`, o con `--add-dir` di quella cartella. Vale per un function repo, che è un clone annidato:
la skill di una sottocartella dello stesso repo si carica dopo una lettura là dentro.

**Non si estende a quello che si incontra per strada**: se in un repo c'è dell'altro da fare,
quello è lavoro suo e ricade nella regola. È qui che la proprietà porta il peso — un lavoro che
scopre a metà di dover toccare un altro repo non sapeva quali repo toccava, quindi non era
nell'eccezione — ed è ciò che rende il buco chiudibile in modo esplicito invece che sperato.

Che questa regola stia nella root e non sia ripetuta in ogni function repo è voluto: le
cartelle che contengono si caricano, e i function repo sono clonati dentro l'umbrella, quindi
una sessione aperta là dentro la riceve comunque da qui. Ricopiarla repo per repo le darebbe
due case, e una regola con due case è sbagliata dal primo giorno in cui l'originale cambia.

Il caso di fuori che è già costato: questi repo sono materializzati da un kit di template e
strumenti, e di quel kit **una parte viaggia e una no**. Viaggia ciò che si installa: i modelli,
gli strumenti che li confrontano, i due motori. Non viaggia il resto - le decisioni di
progettazione, il registro completo delle modifiche, il quaderno di lavorazione - e da qui non
c'è modo di dedurne l'esistenza.

**Chi ne ha il clone intero e lo modifica da qui lavora senza le regole di quel repo**, e ne
applica solo quelle che si ricorda di andare a cercare: è la regola di sopra, applicata al caso
che costa di più. **E chi ha solo la parte che viaggia non ha nemmeno quelle regole da andare a
cercare**, perché la copia installata non porta né le direttive di quel repo né le sue procedure.
Sono due modi diversi di restare senza, e portano alla stessa conclusione.

**Ciò che si ha in copia non si corregge nella copia**: una modifica alla copia installata
sparisce al primo aggiornamento, e lo stesso vale per la copia di un documento che il kit
rigenera dentro questi repo - quella correzione sparirebbe alla rigenerazione successiva, senza
lasciare traccia di essere esistita. **Ciò che si è trovato si segnala dove il kit lo riceve**: il
registro delle segnalazioni del repository da cui il kit è stato installato. Chi non ha nemmeno
quello lo dice a chi l'ha onboardato, che è la strada di prima e resta valida.

Una segnalazione che riguarda il kit e non questa istanza **non nomina questa istanza**: si
descrive per meccanica - quale comando hai eseguito, che cosa è uscito, che cosa ti aspettavi, e
quale versione del kit hai - perché quel registro è un canale verso fuori, e nessuno strumento lo
controlla al posto tuo.

Nessuno strumento sa da dove sta lavorando una sessione: la regola di sopra, aprire la sessione
nel repo su cui si lavora, si applica e non scatta, e va chiamata così. Quello che scatta è il
controllo sulla lettura prima di scrivere, nel perimetro detto, e niente di più.
<!-- /kit:normativo -->

## Scoping delle sessioni

<!-- kit:normativo -->
Una sessione di lavoro prende **un solo blocco** di voci del backlog, lo chiude, e poi
propone di aprirne una nuova per il blocco successivo invece di proseguire. Se un blocco ne
tira dentro un altro, la sessione si ferma e lo dice, non lo assorbe.

Il motivo non è estetico: una sessione che attraversa tutti i fronti si gonfia fino a
saturare il contesto, e la qualità cala proprio quando il lavoro accumulato varrebbe di più.
Il sintomo che si vede prima del limite: la sessione rifà verifiche già fatte e dichiara
stati che erano veri qualche ora prima.

Il prompt con cui si riprende **nomina il blocco e non riassume lo stato**. Lo stato si
legge dai file che lo tengono (backlog, journal del repo, tracker delle issue): riassumerlo
nel prompt significa ripartire con il contesto già pieno, che è il problema che questa
regola evita. Effetto secondario voluto: il backlog diventa il posto da cui si aprono le
sessioni, quindi resta aggiornato perché serve a qualcosa.
<!-- /kit:normativo -->

Vale per chiunque lavori sull'istanza, non solo per chi l'ha impostata: chi apre la sua
prima sessione non ha modo di sapere come sono organizzati i turni di chi lo ha onboardato.

## Come si legge il verdetto del review gate

<!-- kit:normativo -->
Un `PASS` che porta dei `[WARN]` è un verdetto positivo, e i warning sono osservazioni, non
blocchi: il verdetto dice se il lavoro passa, i rilievi si leggono e si smistano. Uno per
uno, con una domanda sola — *cambia qualcosa per chi userà questo, o è una preferenza?*
Errore di fatto: si corregge adesso, ed è quasi sempre una correzione che **toglie**.
Decisione di merito: diventa una voce di backlog o una issue, non una correzione al volo.
Forma: si lascia stare.

**Il gate non si rilancia per applicare dei warning.** Ogni giro rivede anche le correzioni
del giro prima, quindi una correzione che *aggiunge* prosa crea superficie nuova e produce
il rilievo successivo; quelle che *tolgono* no, e la differenza si vede in anticipo
guardando se il rimedio accorcia o allunga.

**Un `[UPSTREAM]` non è un rilievo su codice tuo, ed è l'unico che non chiede niente al
branch.** Il kit spedisce `hooks/` byte per byte, quindi ogni volta che ne adotti un giro quei
file entrano nel diff della tua PR con il contenuto che ha il kit: un difetto che il reviewer ci
trova è un difetto del kit, e per i file che il kit confronta byte per byte correggerlo qui ti
farebbe per giunta uscire una divergenza dal template. Il gate li riconosce chiedendo a git
contenuto e modo dalle due parti, e i rilievi che li riguardano non entrano nel verdetto.
L'azione è **aprire una issue sul tracker del kit**, non correggere e non rilanciare.

**Un hook che hai toccato tu non è in quella classe, e «toccato» include il modo**: stesso
contenuto con il bit di esecuzione tolto è una modifica tua, ed è quella che pesa, perché git
salta in silenzio un hook non eseguibile.

**La stessa classe copre anche le righe dentro un blocco normativo**, che sono la seconda metà
e non un caso raro: i marcatori delimitano testo che il kit ti spedisce e che tu porti
verbatim, quindi correggerlo qui non lo corregge per nessun'altra istanza e ti fa per giunta
uscire `MANCA BLOCCO` al confronto col template. Il gate ricava quegli intervalli dai marcatori
del file e li dichiara come `<file>:<prima>-<ultima>`; l'azione è la stessa, aprire una issue
sul tracker del kit. **La classificazione è per appartenenza al blocco, non per confronto col
testo del kit**, ed è voluto: altrimenti un'istanza che non ha ancora assorbito un giro
verrebbe bloccata su testo che resta comunque non suo. Il rovescio è che, se qualcuno ha
editato *dentro* i marcatori, quel difetto è tuo e questa classe non se ne accorge: a
segnalarlo è lo strumento di confronto col template, che quella divergenza la vede ed è anche
l'unico a dare il rimedio giusto, rimettere il testo del kit.

**Fuori dagli intervalli non cambia niente, anche nello stesso file**: un `CLAUDE.md` che porta
un blocco normativo è per il resto testo tuo, e un rilievo su una riga fuori dal blocco è un
`[FAIL]` come ogni altro.

**Dentro `_raw/**` il reviewer non giudica quello che il file dice**, e non è la stessa classe
dei due `[UPSTREAM]` qui sopra: là il rilievo nasce e cambia marcatore, qui non deve nascere. Lo strato 0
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
in cui si sta per sbagliare, questa sezione è l'unica delle due che una sessione ha già letto
prima di lanciarlo.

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
misurare proprio quando servirebbe. Con `n = 2` si dichiara **sei**. E se invece a essere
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

**Quanto la regola ti obbliga dipende da quante di quelle CLI hai sul nodo**, e le due frasi
non sono la stessa:

- **con tutte e due installate, un giro solo non chiude il blocco.** Si rilancia sullo
  **stesso commit** con l'altra, e quel giro sta **dentro** il tetto e non accanto; se il
  rigiro esce `FAIL`, dopo la correzione ne servono **due**, uno per provider, perché il
  `PASS` di prima è stato dato su un commit che non esiste più. Le due variabili si cambiano
  **insieme**, perché cambiare il solo provider lascia in ambiente il modello dell'altro e il
  giro muore senza verdetto. È un secondo giro a pagamento per ogni blocco, ed è il prezzo
  dichiarato di quella distinzione;
- **con una sola, il rigiro non si può fare, e allora la distinzione si dichiara invece di
  comprarla**: il commento di chiusura dice che quel `PASS` non è confermato. Un `PASS`
  confermato e uno non confermato non sono lo stesso esito, e chi legge dopo non ha nessun
  modo di ricavare quale dei due ha davanti se non gliel'ha detto chi ha chiuso.

Quello che la regola non è, in nessuno dei due casi: un divieto di chiudere. Su un nodo con una
CLI sola i blocchi chiudono, e chiudono dichiarando cosa non si è potuto misurare.

Criterio, tetto e giri effettivi si scrivono **dove il blocco si chiude**, cioè nel commento
che chiude la issue, non negli appunti della sessione che li ha prodotti; nel messaggio del
merge basta la forma minima `(gate PASS, <n> giri su tetto <m>)`. Un tetto dichiarato in
apertura e mai riportato alla fine non può risultare sbagliato, quindi non misura niente, e
un criterio che nessuno rilegge non può risultare applicato male.
<!-- /kit:normativo -->

Il gate questa regola non la stampa, e non è una dimenticanza: quando il suo output arriva, il
criterio andava già dichiarato. Le due cose che una sessione legge nei due momenti in cui
servono sono diverse, ed è il motivo per cui questa sta qui e non sotto un verdetto.

## Come si afferma qualcosa in questi repo

<!-- kit:normativo -->
Queste regole valgono per chiunque scriva qui dentro, persona o agente. Non sono di stile:
ognuna nasce da un difetto vero, costa poco a chi la applica e molto a chi la eredita.

- **Si misura con lo strumento che misura lo stato reale**, non con quello che legge la
  dichiarazione. Un file valido può non essere caricato, un test può passare perché non ha
  testato niente, un comando può uscire 0 senza aver fatto nulla. Se il controllo non può
  fallire, non è un controllo.
- **Ogni misura porta una controprova che deve poter fallire.** Vale soprattutto per i
  controlli automatici: uno che lascia passare stampa lo stesso «tutto a posto» di uno che ha
  guardato davvero, quindi leggerne l'output conferma qualunque ipotesi. La controprova è il
  caso in cui lo strumento **deve** dire di no: se non c'è, non si è misurato niente.
- **I conteggi non si annotano, tranne quello che conclude.** Un numero preso da un repo che
  cresce è sbagliato alla riga dopo, e capita che a invalidarlo sia la stessa modifica che lo
  scrive. Si annota il valore che decide, con accanto il comando per rifarlo; i denominatori
  si rilanciano invece di scriverli.
- **Una procedura scritta e mai eseguita non è una misura.** Vale per ciò che si scrive perché
  qualcun altro lo esegua — un comando, una ricetta, un banco — compreso il «comando per
  rifarlo» che la riga sopra prescrive. Va eseguita **da chi non l'ha scritta, o da un driver
  ricostruito sul suo solo testo**: rieseguirla riusando lo script con cui è nata conferma
  qualunque cosa, ed è la controprova che non può fallire in un'altra forma. E del suo output
  si **conta** ciò che la frase afferma, invece di guardarlo: il difetto sta spesso nel
  **filtro**, cioè nella parte che scarta e non in quella che cerca, e un filtro che non filtra
  è invisibile a chi legge l'output aspettandosi che filtri.
- **Lo scope dichiarato e quello misurato devono coincidere.** «In questo repo» e «in questo
  file» non sono la stessa affermazione, e la seconda scritta sotto la prima è il modo più
  comune di sbagliare senza accorgersene.
- **La cronaca si marca, la norma si riscrive.** Un journal registra cosa è successo e
  invecchia sul posto: quando una sua riga non è più vera si appende un marcatore datato, non
  si riscrive la riga, anche perché un file append-only condiviso non sopporta le riscritture.
  Un documento che prescrive dice invece cosa vale adesso, e lì la riga superata si riscrive:
  nessuno lo rilegge, lo si consulta.
- **Quando cambia una conclusione, si rilegge l'argomento che la sosteneva.** Il difetto più
  frequente non è l'errore: è la prova rimasta indietro, tesi nuova sotto prova vecchia. Non
  la trovano i test, che sono verdi perché presidiano il caso corretto, e non la trova chi
  rilegge il proprio testo sapendo già come va a finire.
<!-- /kit:normativo -->

Il posto dove si applicano per primo è il backlog e il journal di ogni function repo, che
sono i file dove si scrive che qualcosa è stato verificato.

## La deriva dal kit non si annota: si rimisura

<!-- kit:normativo -->
Questi repo derivano da un template, e il template si muove. **Nessuno di questi repo tiene un
documento della propria deriva**: né un file dedicato, né una tabella dentro un altro documento,
né una voce di backlog che elenchi cosa è allineato e cosa no. Il record è l'output dello
strumento di confronto che il kit spedisce, e si **rifà** quando serve invece di essere
aggiornato.

**Non è una cosa che manca, è una decisione, e la ragione è misurata.** Un foglio del genere
decade **anche su un repo che nessuno tocca**, perché a muoversi è l'altro lato. Misurato fra il
2026-09-03 e il 2026-09-08 su due di questi repo, **entrambi a zero commit** in quella finestra:
il loro conteggio di file mancanti è cambiato lo stesso, da 4 a 5 e da 2 a 3, perché il 2026-09-05
il kit ha cominciato a spedire un file di regole che prima non spediva. Chi avesse scritto il
numero il 3 avrebbe avuto in mano un foglio falso il giorno 8 senza aver fatto niente. E non si
muove solo il testo confrontato: nella stessa finestra un terzo dei commit del kit ha toccato
**anche lo strumento che lo confronta**. Cambia ciò che ti viene chiesto e cambia il metro che te
lo dice.

**Quello che si annota invece è il comando**, con la data in cui è stato eseguito l'ultima volta
se serve, e chiunque abbia il clone del kit lo rilancia. Questa forma qui dentro è già nata da
sola, in un backlog che l'aveva scritta così: *«la fonte di questa voce non è un numero scritto
qui: è un comando che chiunque abbia il clone del kit può rieseguire, ed è l'unica forma di prova
che regge, perché il conteggio cambia a ogni modifica del template»*. Questa regola la generalizza,
non la impone dall'alto.

**Una divergenza che tieni apposta non si dichiara in prosa.** Scriverla non la toglie
dall'output dello strumento, quindi non porta a zero divergenze e in più diventa una seconda
affermazione da tenere allineata. Si segnala a monte come issue, dove può diventare uno stato che
lo strumento legge.

**Contro chi vale questa regola, per gradi**, perché una promessa non qualificata copre proprio i
casi che ha appena regalato:

- **piena** verso un repo che non ha editato a mano la propria copia dei file del kit: lì lo
  strumento calcola la deriva per intero, e nessun foglio scritto a mano batte un comando;
- **parziale** verso un repo che quella copia l'ha editata: su alcuni file lo strumento confronta
  la versione dichiarata nel footer e non il testo, quindi un testo cambiato a mano con il footer
  lasciato al valore giusto **non risulta**. È noto a monte, ed è aperto;
- **nulla** su due cose, e vanno sapute perché sono proprio quelle per cui verrebbe voglia di
  scrivere il foglio. La prima: le voci del changelog del kit marcate come azioni manuali, che lo
  strumento ristampa **tutte a ogni giro** perché non ha nessuno stato per-repo — l'unico
  appiglio è la versione nel footer dei documenti derivati, ed è un **pavimento**, non un
  marcatore. La seconda: tutto ciò che vive nel clone e non è versionato — la configurazione
  per-clone dei controlli, il guard sul ramo principale — dove lo strumento è verde qualunque
  cosa ci sia, perché non ha un secondo file con cui confrontare. Per quella seconda metà l'unica
  risposta è **rieseguire la procedura di aggiornamento del clone**, e nessuno strumento segnala
  che non l'hai eseguita.
<!-- /kit:normativo -->

La procedura che esegue tutto questo dopo un `git pull` è `clone-update.md`, passo 9.
