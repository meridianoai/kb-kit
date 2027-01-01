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
- **In git entra testo**: documenti, immagini, registrazioni ed esportazioni stanno negli archivi che
  `.kit-archives` dichiara, e la regola intera è in `intake.md`, fra le regole di ogni function repo.
- Materiale sensibile: git-crypt nel repo pertinente (pattern `.gitattributes`:
  `*.secret.*` e `secrets.md` per chi ha la chiave di default del repo, `*.confidential.*` per chi
  riceve la chiave `confidential`, dove il repo l'ha creata). Il suffisso conserva l'estensione vera; cifrare una
  cartella intera è un'eccezione, che il function repo dichiara nella propria soglia. La cifratura si
  accende repo per repo, in un secondo stadio: finché un repo non l'ha accesa, un file che un
  pattern prende viene **rifiutato** al commit sui cloni che hanno attivato gli hook del kit
  (un clone senza hook non esegue nessun controllo), perché entrerebbe in chiaro. Quindi i due
  suffissi si usano solo nei repo che cifrano, e che nel `.gitattributes` portano quel pattern: uno
  nato prima può non averlo (`git check-attr filter -- x.confidential.pdf` risponde `unspecified`).
  Un repo cifra se `git ls-files .git-crypt`
  risponde qualcosa; un repo cifrato con la sola chiave simmetrica quella cartella non ce
  l'ha, e lo dice chi lo ha impostato. Che il tuo ruolo riceva la chiave lo dice
  `access-matrix.md`, non il repo.
- Harness (tools, credentials, skills, MCP config) vive **dentro il function repo**
  che lo usa. Secrets di back-office: dove li mette il blocco «Dove va una credenziale» di `access-matrix.md`.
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
- LLM-wiki overlay: **per function repo** (`index.md` + il journal in `log/` + entity page nel
  repo che li possiede); mai un grafo cross-repo (i riferimenti tra repo sono seam
  espliciti `repo + path`: fra backtick, la cartella del repo, una barra, il percorso, che è la forma
  che `refs-audit` controlla).

## Da dove si lavora

<!-- kit:normativo -->
Le direttive con cui una sessione parte sono quelle della cartella da cui parte e quelle delle
cartelle che la contengono, **comprese quelle sopra la radice di questo repo, che non sono
dell'org**: come si escludono lo dice il passo 8 di `onboarding.md`. Quelle dei repo clonati più
in basso non sono fra queste: entrano
solo quando la sessione legge, scrive o modifica un file di quella cartella, e fino a quel
momento una sessione aperta qui ha le regole di questo repo, non quelle dei repo su cui potrebbe
finire a lavorare nel corso del turno. Non è un dettaglio di configurazione: quello che la
sessione ha caricato è l'unico insieme di regole che conosce, e dall'interno non ha modo di
accorgersi di quelle che le mancano. Le regole che si vanno a leggere a mano sono quelle che si
sa già di dover cercare; le altre, per quella sessione, non esistono.

Da cui una regola sola: **il lavoro su un repo si fa da una sessione aperta in quel repo**. Se
durante un turno il lavoro si sposta altrove, non si prosegue da qui, e la strada dipende da dove sta
il repo. **Dalla radice dell'umbrella a un repo clonato sotto** la sessione si sposta con `/cd`, che
carica le regole di quella cartella, se non ha letto le regole di un altro repo; o se ne apre una nuova
là. **Da un function repo a un altro, o verso un repo fuori dalla cartella in cui la sessione sta, se ne
apre sempre una nuova**: dopo `/cd` le regole già in contesto ci restano insieme a quelle del nuovo,
senza nessun avviso, e dove divergono (audience, soglia di sensibilità, domini di scrittura) la sessione
può seguire quelle sbagliate. `/cd` lo dà la persona, non l'agente, e vuole Claude Code 2.1.348 o successivo: con una
versione precedente si apre una sessione nuova anche dalla radice.

La regola vale dentro l'istanza — un function repo porta regole sue, che non sono fra quelle con cui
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
scrivere, più le regole di `.claude/rules/` che quel `CLAUDE.md` chiede di leggere prima, e che la voce di journal in quel repo dica di averlo fatto — per il triage è la voce
`seed` in `log/`. Quella voce è una **dichiarazione, non una misura**: la scrive la stessa
sessione che doveva leggere, quindi non si legge come un controllo. Vale perché lascia una
traccia dove non ce n'era nessuna, e chi rilegge il journal vede almeno se il passo è stato
dichiarato: è più di quanto la regola generale ottenga, che è solo che nessuno si sposti.

**La condizione vale per chi scrive, non per chi coordina.** Un subagente parte con le
direttive con cui è partita la sessione che l'ha spawnato, e non con il `CLAUDE.md` di un
function repo che quella sessione ha caricato dopo: quello lo carica da sé, alla propria prima
lettura in quella cartella, e nel verso opposto vale lo stesso. Se a scrivere è un subagente, la
lettura del `CLAUDE.md`, delle regole che chiede e della skill operativa della destinazione sta quindi **nel suo brief,
come passo bloccante, e la dichiarazione nel suo report**. Una sessione che legge al posto suo
soddisfa la condizione in apparenza e non nei fatti, e il controllo sulla lettura non gliela
riconosce: come scatta e che cosa non vede lo dice `.claude/rules/nested-repo-writes.md`.

**Per spostarsi davvero dalla radice in un function repo si usa `/cd`**, alle condizioni dette sopra: carica
`CLAUDE.md`, settings, hook e skill della nuova cartella. `--add-dir` dà accesso ai file e porta skill e comandi, ma **non**
carica il `CLAUDE.md` di quella cartella se non con la variabile
`CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`; per un function repo dentro l'albero
dell'umbrella non serve, è già una sottocartella. La skill operativa di un function repo, invece,
a una sessione aperta nella radice non si carica nemmeno dopo una lettura là dentro, e invocarla
risponde che non esiste: il suo file si può leggere come ogni altro, ma la skill arriva con
`/cd`, o con `--add-dir` di quella cartella. Vale per un function repo, che è un clone annidato:
la skill di una sottocartella dello stesso repo si carica dopo una lettura là dentro. Nell'altro
verso è uguale: la skill di blocco di questo repo non arriva a una sessione in un function repo, e il
`CLAUDE.md` di quel repo manda a leggerne il file.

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
controllo sulla lettura prima di scrivere, e solo su Write, Edit e NotebookEdit: **una scrittura da
Bash (`cp`, `sed -i`, un heredoc) non la guarda nessuno**, né le regole di destinazione arrivano.
E scatta solo in una sessione che sta nella radice di un repo dell'istanza: **in una sua
sottocartella che non sia la radice di un function repo, aperta lì o raggiunta con `/cd`, il
controllo non è registrato e la sessione scrive senza**.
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

## Le regole che si caricano su innesco

<!-- kit:normativo -->
Queste regole del kit stanno in `.claude/rules/` di questo repo e **non sono caricate a ogni
sessione**: entrano quando si legge o si modifica un file che matcha il loro `paths:`, anche da una
sessione aperta in un function repo. La prima scrittura le fa arrivare **dopo**, non prima, e una
scrittura da Bash non le fa arrivare affatto.

| file | che cosa dice | si carica su |
|---|---|---|
| `review-gate.md` | come si legge il verdetto del gate, e quando il gate ha finito | `log.md`, `log/` |
| `claims.md` | come si afferma qualcosa in questi repo | ogni markdown |
| `kit-drift.md` | la deriva dal kit non si annota, si rimisura | `clone-update.md`, `onboarding.md`, hook, file di regole |
| `nested-repo-writes.md` | il controllo sulla lettura prima di scrivere | istruzioni e `.claude/` di un repo annidato |

**Prima di lanciare il review gate si legge `.claude/rules/review-gate.md`** (da un function repo,
lo stesso path nella cartella sopra): criterio e tetto si dichiarano prima del primo giro. **Nessuno di questi repo tiene un documento della propria deriva**:
il record è l'output dello strumento di confronto col kit, e si rifà.
<!-- /kit:normativo -->
