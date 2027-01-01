# Il review gate — come si usa

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

**Qui la stessa scelta copre altre due specie**, che quella riga non enumera. Gli **strumenti con
cui il kit si sviluppa** e la **suite di test** restano nel repository di sviluppo: `scripts/dev/`
e ogni `tests/` non sono qui, e un comando di questa pagina che li nomina è scritto per chi lavora
da quel clone. E i numeri nella forma `#NNN` sono **segnalazioni sul registro** di quel
repository: servono a dire che una decisione ha una casa e che un punto è aperto, non a mandare a
leggerli. Se una di queste righe ti serve e non puoi eseguirla, è una segnalazione da aprire, non
un rimando rotto.

`scripts/review-gate` è la parte più complessa del kit e l'unica che chiama un modello.
Questa pagina è per chi lo esegue da un clone di questo kit — chi lo esegue da un'istanza
non ce l'ha, ed è il motivo per cui il contratto dei `[WARN]` qui sotto non vive solo qui.
Il prompt del reviewer sta in `prompts/review-gate.md`,
il razionale in ADR 0002 Decisione 4. Chi **cambia** quel prompt, o il testo che lo script gli mette
in coda, ha un banco per misurarne l'effetto, `scripts/dev/bench-gate`: la suite del kit gira senza rete e senza modello, quindi sul
prompt può asserire il testo e mai l'effetto, ed è il banco a chiudere quel buco. Costa una
chiamata al modello per giro, quindi si lancia a mano e non sta nella suite; il suo contratto
è nella propria intestazione.

## Cosa fa

Due stadi. Il primo è **deterministico**: legge il diff fra `main` (il tuo, o `origin/main`: la riga `-- base del confronto` dice quale) e il branch, classifica
ogni file toccato in tier **auto** (i domini di scrittura degli agenti: `_raw/` e l'overlay, tranne i file che comandano) o
tier **human** (tutto il resto — harness, meta, credenziali, file cifrati, strato curato — più
le cancellazioni, che sono human anche dentro i domini), con accanto la ragione, per esempio `(cifrato)`, `(nome da segreto)` o
`(harness/meta)`: l'ultima è configurazione o regole in chiaro, e si legge come ogni altro file. Poi assegna al diff un **livello** secondo
la politica che l'istanza dichiara in `triage.json` (vedi «Quanto costa un diff»), esegue
`scripts/refs-audit` sul branch, estrae dalle righe aggiunte quelle in cui compare uno dei
numerali di una lista chiusa, confronta le cifre scritte accanto a uno dei quattro termini della riga
di riepilogo di refs-audit col valore appena misurato, esegue `scripts/frontmatter-audit`
contro le regole che il repo in review dichiara nel proprio `.frontmatter-rules`, e riconosce i
file del diff che sono copie **byte-identiche** di quelle che il kit spedisce verbatim, in `hooks/` e sotto
`.claude/hooks/` o `.github/workflows/` di un template. Il
secondo è la **review LLM**: riceve la restrizione effettiva di quel giro, la classificazione con la
base del confronto, i cloni annidati e gli eventuali submodule, la misura di refs-audit, l'elenco dei
numerali, il confronto sulle cifre, la misura di frontmatter-audit, l'elenco delle copie verbatim del
kit, gli intervalli dei blocchi `kit:normativo` e il diff — che sopra una soglia arriva come path di un file più un manifesto, vedi «Il diff oltre
la soglia si consegna» — e risponde con un verdetto. Quale CLI
e quale modello lo producano si dichiarano e si stampano, e la restrizione dipende da quelli:
vedi «Chi produce il verdetto».

**I rimandi a un altro repo dell'istanza** `refs-audit` li controlla solo se dal clone in cui gira il gate si arriva
all'umbrella e a quel repo. Da un clone fatto apposta altrove, per esempio quello bloccato, non li vede: lo dice una
`NOTA` nella misura, e il verdetto non ne dipende. Quando li vede, un rimando che non si trova è un avviso come gli altri, col
commit guardato accanto; di una pagina riservata la riga si toglie, come le altre, e resta quanti sono.

**Né l'elenco dei numerali né il confronto sulle cifre sono un rilievo, e nessuno dei due
blocca**: sono un punto di partenza per il reviewer. Il primo presidia una classe misurata su
un blocco di riorganizzazione di un'istanza — quattro giri, sei `FAIL`, tutti e sei un numero
in prosa vero quando scritto e falsificato più tardi dallo stesso diff.
È meccanica, e il gate la prendeva comunque, ma a un giro ciascuna: i giri sono contati, e
quel blocco è arrivato al tetto senza verdetto sul merito.

**La lista dei termini cercati viaggia dentro la sezione**, non è ricopiata qui: chi legge un
elenco vuoto vede anche cosa è stato cercato, e non esiste una seconda copia da allineare.
Fuori dai NUMERALI restano per scelta le cifre — in questo materiale sono quasi sempre date,
numeri di issue e di riga — l'articolo `uno` e i composti come `ventidue`, che non si
enumerano.

**Il confronto sulle CIFRE copre un solo buco fra quelli appena elencati**, e per scelta:
quando una riga aggiunta porta una cifra **subito prima** di uno dei quattro termini che refs-audit
stampa nella propria riga di riepilogo (errori, avvisi, dichiarati, voci inutili: «3 avvisi»), o
subito dopo coi due punti («avvisi: 3»), il gate ha già il valore vero — lo ha
appena misurato eseguendo refs-audit — e confronta OGNI cifra di quella riga col valore vero,
passando il risultato (un candidato MISMATCH, o la conferma che combacia) invece di lasciare
che il reviewer lo rifaccia aprendo file o facendo il conto a mente. Il confronto è per riga,
non per la singola cifra accanto al termine: una riga il cui conteggio è sbagliato ma che porta
anche un altro numero — una data, un numero di issue o di riga — uguale al valore vero esce
comunque «combacia», quindi **anche una conferma resta un candidato**, non solo un MISMATCH. Un
conteggio dichiarato come storico resta corretto anche se il valore di adesso è un altro, quindi
un MISMATCH è un candidato da verificare, non un verdetto: fuori da questi quattro termini le
cifre restano il buco dichiarato sopra, senza
nessuna misura con cui confrontarle.

Sono parole comuni, quindi la forma stretta serve: misurato il 2026-12-30 su 2.398 diff uniti di
questo repo e di altri 29, con cifra e termine dovunque sulla stessa riga uscivano 1.048 righe, e
circa 125 parlavano di refs-audit; con la forma di adesso escono 200, e delle righe che nominano
refs-audit con una cifra ne restano 80 su 98. Il prezzo è quello: «zero avvisi», o una cifra più
lontana dal termine, non si elenca, e la sezione lo dice. Il tetto è di 30 righe **per termine**, e
quando taglia dice quante erano. Se refs-audit non ha letto tutti i file la sezione lo dice, perché
una cifra presa da dove si leggono può essere diversa e giusta; se non ha dato una misura, dice che
nessuna riga è stata cercata.

**Anche la misura di refs-audit dice se c'è.** La riga in fondo alla sezione porta l'uscita, con gli
stessi valori di quella di frontmatter-audit qui sotto meno il `3`: `0` nessun errore, `1` almeno un
errore, `2` non ha potuto concludere, `-` non è stato eseguito, `!` si è fermato con un errore: prima
della riga di riepilogo, o dopo, con un'uscita che non è una delle sue. Con `2`, `-` e `!` la sezione
dice che nessuno ha controllato i riferimenti e quali file del diff lo spiegherebbero, e un `-- WARN`
lo dice a chi lancia, con la causa e il rimedio, su una riga sola. Il grado lo decide quell'elenco, con
la stessa regola del prompt che vale per frontmatter-audit, qui sotto. **Il taglio è per
specie**: al più 100 righe `ERRORE`, 20 `AVVISO` e 20 `INUTILE`, con scritto quante sono in tutto;
di errori e avvisi passano prima quelli di una pagina del diff, poi quelli il cui bersaglio ha il nome di un file del diff, poi gli ultimi dell'elenco. Il file si riconosce dal testo della riga, e un nome con due spazi o una tabulazione sfugge. La `NOTA` dei file non letti e il riepilogo ci sono sempre. Fino al 2026-12-30 passavano
le ultime venti righe e basta, senza dirlo, e gli `ERRORE` stanno in testa: quattordici voci inutili
in `.refs-allow` bastavano a togliere l'unico link rotto del branch.

**`index-audit` il gate non lo esegue, ed è una scelta misurata.** Il controllo c'è già, in
`kit-checks.yml`, che lo lancia a ogni PR verso `main` e a ogni push su `main` (non a quelli fatti col `GITHUB_TOKEN` di un workflow: `docs/hosting.md`): se unisce il gate con
`--merge`, senza una PR, arriva subito dopo l'unione. E al reviewer non serve per non sbagliare,
come invece l'allowlist di refs-audit, che leggendo i file non si deduce. Misurato il 2026-12-30: su 1.313 diff uniti in 25
repo che dichiarano `.index-rules` non è mai uscito `1`, né sul branch né sulla base; sui 356 commit
intermedi che toccavano indice, pagine o regole è uscito `1` una volta, corretta prima dell'unione.
Una sezione in più nel prompt, a ogni giro, non avrebbe trovato niente. Dove il forge non esegue
`kit-checks.yml` si lancia a mano: `scripts/index-audit <repo>`.

**La misura di frontmatter-audit è un rilievo, e i numerali e le cifre no.**
La differenza è la fonte delle regole: i numerali e le cifre sono
un punto di partenza perché il gate non sa se il contesto sia quello di adesso, mentre qui il
confronto è fatto contro il `.frontmatter-rules` che il repo in review ha scritto per sé. Il
criterio 3 del prompt legge quella sezione invece di riderivare a occhio quello che lo strumento
ha già misurato, ed è la stessa forma della classificazione del criterio 4.

**Gli esiti di quello strumento sono quattro, e due di essi non sono una misura**: `0` zero
rilievi, `1` almeno un rilievo, `2` non ha potuto concludere, `3` NON HO GUARDATO — il repo non
dichiara nessuna regola. A questi se ne aggiungono **due che non vengono dallo strumento ma dal
gate**: `-`, quando su quell'host non è stato eseguito affatto (manca `python3` o lo script del
kit), e `!`, quando è stato eseguito e si è fermato con un errore — lo si riconosce dall'assenza
della riga di riepilogo, che lo strumento stampa sempre quando conclude e mai se muore prima, o da
un'uscita che non è una delle sue. Il
codice grezzo di quel caso resta nel testo ma non si pubblica come esito, perché `1` nel contratto
vuol dire «misura conclusa con almeno un rilievo» e non può valere anche il suo contrario. La riga di esito c'è **in tutti i rami**, e il prompt dice che una misura c'è solo con `0` e `1`: ogni altro valore, anche uno nuovo, è una misura
che manca. Un ramo che non
portasse quella riga cadrebbe fuori dalla regola, cioè una review senza nessuna misura passerebbe
e niente lo direbbe. **E `0` non vuol dire «pulito»**: il codice dipende dai soli rilievi,
mentre le regole `INUTILE`, i file in perimetro non letti, i link rotti e quelli esclusi non lo cambiano: a
contarli è la riga di riepilogo, che infatti porta più cifre, ed è la stessa lettura che il
`CLAUDE.md` di questo repo prescrive per la propria lista di chiusura. Il gate stampa il codice accanto all'output, e il prompt dice al reviewer che
`3` e `2` non sono «nessun rilievo»: senza quella riga un controllo assente si legge come un
pass, che è esattamente il modo in cui una misura mancante diventa un verde. Con `2`, `-` e `!` un `-- WARN` lo
dice anche a chi lancia; col `3` solo se il branch tocca il `.frontmatter-rules`, perché non dichiarare regole è uno stato normale.

Su ogni esito che non porta una misura — `2`, `3`, `-` e `!` — il prompt chiede **un `[WARN]` e
non un `[FAIL]`**, e a distinguere il caso in cui invece blocca non è un'enumerazione di cause ma una riga
che il gate compone: **quali file, fra quelli che spiegherebbero l'assenza, il diff tocca**. Se non
ne tocca nessuno la misura manca per qualcosa che quel branch non ha fatto, e non c'è niente che
chi riceve il verdetto possa correggere lì; se ne tocca, quel branch ha spento il controllo e il
rilievo è un `[FAIL]`. L'elenco vive nel gate — aggiungerne uno non richiede di
riscrivere il criterio — e **dipende dalla causa che il gate ha osservato**: `2` e `3` li produce
il `.frontmatter-rules` del repo, mentre un `-` lo producono due condizioni diverse — `python3`
che manca, che è dell'host e non è mai attribuibile, e lo strumento non usabile, che lo è **solo
quando il repo in review è il kit**, perché altrove
il gate esegue la copia che sta nel proprio clone. Tenere l'elenco fisso attribuiva ogni volta a
qualcuno che non c'entrava, in tutti e tre i versi. La ragione del
`[WARN]` è una misura:
al 2026-08-27 nessuno dei repo d'istanza raggiungibili aveva ancora materializzato il proprio
`.frontmatter-rules`, quindi lì `3` è lo stato normale finché la prescrizione non viene adottata.
Un finding a ogni giro su qualcosa che non è lavoro di quel branch è il rumore che fa spegnere un
controllo appena prescritto; un `[WARN]` dice la stessa cosa a chi legge il verdetto senza
bloccare né far rilanciare il gate.

**La promessa vale però solo contro un branch che quel file non lo tocca**, e la sezione porta
in coda la riga che lo dice: se il diff tocca uno di quei file e una misura non c'è, quello
stato l'ha prodotto quel branch — cancellare o rompere le proprie regole spegne la misura — e lì
il prompt chiede un `[FAIL]`. Senza quella qualificazione un branch otterrebbe `PASS` proprio
disattivando il controllo.

**Il tetto tiene la testa, non la coda**, e la riga di riepilogo si forza dentro comunque. Lo
strumento stampa i `RILIEVO` per primi e poi le righe `ESCLUSI`, le regole `INUTILE` e la `NOTA` dei
file non letti:
un tetto sulla coda, con abbastanza righe non bloccanti, non ne lascia passare nemmeno uno — e il
criterio 3 promuove a `[FAIL]` solo le righe riportate, quindi il rilievo vero sparisce mentre il
riepilogo continua a dichiararlo. Misurato: un rilievo e ventidue regole inutili davano zero
`RILIEVO` nella coda.

**E quando il file di regole è esso stesso cifrato, il dettaglio non si filtra: si sopprime.** Le
righe `INUTILE` ed `ESCLUSI` ne stampano il glob e i rilievi `enum` l'elenco dei valori leciti, quindi il suo
contenuto ricompare dentro righe che nominano un'altra pagina, dove un filtro per path non lo
vede. In quel caso restano l'intestazione e la riga di riepilogo (se lo strumento ne stampa una: regole cifrate, da un clone bloccato, non si leggono), che portano conteggi e non
contenuto, più la dichiarazione di quante righe sono state tolte.

Il gate non è un linter di forma. Sul campo ha intercettato una promessa scritta a un
collaboratore che la configurazione non manteneva, un conteggio sbagliato dentro un
journal append-only, e riferimenti che il destinatario del repo non poteva risolvere.

## Da quale versione di sé sta girando

Il gate stampa in apertura `strumento: <sha> (<branch>)`, così un verdetto è attribuibile a un
commit. Serve perché gli strumenti girano dal clone del kit, che è anche il repo su cui il kit
**si sviluppa**: ha branch e sessioni che lo modificano mentre gira.

Quando il repo in review **non** è il kit, il gate rifiuta di concludere (uscita 2) in tre
casi: i file che esegue o legge per decidere — `scripts/review-gate`, `scripts/refs-audit`,
`scripts/frontmatter-audit`, `scripts/template-check` (da cui legge le classi verbatim), `prompts/review-gate.md` — hanno modifiche non committate; oppure differiscono da `main`;
oppure `main` non si risolve nel clone del kit, e allora il confronto non è stato fatto e il
gate lo dichiara invece di uscirne pulito. Fail closed verso il non-verdetto: uno strumento
che rifiuta si nota, un verdetto da codice in volo no.

Quando il repo in review **è** il kit, non rifiuta: lì lo strumento fa parte del diff che si
sta rivedendo, quindi la sua versione la vede chi legge il verdetto, ed è la stessa garanzia
che il controllo esiste per dare. Rifiutare renderebbe il gate incapace di rivedere una
modifica a sé stesso.

Quella frase vale per il **committato**. Un file che un'altra sessione sta scrivendo in quel
momento non sta in nessun diff, e a prenderlo è l'altro controllo: il gate rifiuta comunque un
working tree sporco, comprese le modifiche non committate allo script. I due si leggono
insieme — sul kit il presidio non manca, cambia solo quale dei due lo fa.

E vale a una condizione, che il gate verifica: **il branch in review dev'essere quello su cui
sta `HEAD`**, o almeno non differire nei file dello strumento. Se differiscono, il verdetto lo
produce la versione di `HEAD` mentre il diff in review ne contiene un'altra, cioè la frase qui
sopra lì è falsa e si ricade nel caso della provenienza dentro il kit. Il gate esce 2 e stampa
il comando che lo rilancia dal branch in review, `git switch --no-overwrite-ignore <branch> && scripts/review-gate
--branch <branch>` col nome quotato; se il branch lo tiene un altro worktree, dove `git switch`
lo rifiuterebbe, dice di lanciare `scripts/review-gate --branch <branch>` dalla radice di quel
worktree, con la sua copia dello strumento. Se la cartella di quel worktree non c'è più, il comando
torna quello dalla radice del kit con davanti `git worktree prune`, con l'avviso che il prune toglie
ogni worktree senza cartella (e se il worktree è bloccato dice di sbloccarlo prima). Riguarda solo il kit: su un altro repo lo switch avviene nel
repo in review, e i file del kit non li tocca nessuno.

**Quello che non succede, e vale la pena saperlo perché è controintuitivo**: lo switch non
corrompe lo script in corsa. `git checkout` scollega e ricrea il file, quindi quello nuovo
prende un inode nuovo e bash continua a leggere dal descrittore aperto su quello vecchio, fino
in fondo. Misurato eseguendo — un confronto fra *numeri* di inode aveva detto il contrario,
perché il filesystem riusa il numero appena liberato e il proxy sembra una prova.

Bypass consapevole del controllo di **provenienza**: `REVIEW_GATE_TOOL_OK=1`, e vale solo `1`: fino al
2026-12-29 lo accendeva qualunque valore, anche `0`. Il guard
`HEAD` contro branch in review **non ha bypass**, ed è voluto: il primo presidia una scelta
sullo stato del clone, e una scelta si può dichiarare consapevole; il secondo presidia un
fatto meccanico, dove «lo so, va bene così» non vuol dire niente e il rimedio costa un
`git switch`.

**Quello che il rifiuto NON copre, e va saputo**: un clone **vecchio**. Un kit fermo a `main`
di tre settimane fa non ha niente di non committato e non differisce dal proprio `main`,
quindi passa — e produce un verdetto da uno strumento superato. È lo stesso difetto che
sconsigliava un secondo clone dedicato all'esecuzione, in forma più lenta. A renderlo visibile
è la riga `strumento: <sha>`, che si confronta col kit: il controllo presidia il codice **in
volo**, la riga presidia il codice **fermo indietro**, e la seconda è una lettura, non un
blocco.

Per la stessa ragione non copre le modifiche allo strumento **committate direttamente sul
`main` locale** del clone del kit: lì non c'è niente di non committato e niente che differisca
da `main`, perché `main` è dove stanno. Il rifiuto presidia il codice che non è ancora arrivato
su `main`, non la qualità di ciò che ci arriva: quello lo presidia il gate stesso, sul branch,
prima del merge.

## Chi produce il verdetto

La riga `strumento:` copre metà del verdetto. L'altra metà non viene dallo script: viene dal
reviewer che il secondo stadio interroga, e fino a questo blocco non era né dichiarata né
osservabile. L'invocazione girava senza `--model`, quindi il reviewer era il default della CLI
in quel momento: due giri sullo stesso commit dello strumento e sullo stesso diff potevano
essere revisionati da modelli diversi — su nodi diversi, dopo un aggiornamento della CLI, o
perché chi lancia aveva cambiato il proprio default — restando indistinguibili.

Adesso il gate stampa **due** righe, e la distinzione fra le due è il punto:

```
reviewer: claude (modello: default della CLI, effort: default della CLI)
...
reviewer (misurato): claude-opus-5[1m] · effort non esposto da questa CLI · 6 turni · $2.41 equivalente API
```

La prima è ciò che si è **chiesto** e si stampa **prima** della review, così un giro che muore
nell'invocazione lascia comunque scritto con che cosa ci stava provando. La seconda è ciò che
la CLI dichiara di aver **usato**, e si può leggere solo dopo. Se i due
modelli non coincidono un avviso lo dice, tranne in tre casi: vedi «I tre campi, e come si dichiarano».

**Il costo è l'equivalente API dichiarato dalla CLI, non ciò che viene fatturato a chi esegue**:
su un abbonamento le due cifre non coincidono. È lì perché il costo del gate è reale e finora
invisibile: misurato su dieci giorni, lo stadio B è il **26%** della spesa di una sessione,
$2,36 a giro, e quel numero è esistito una volta sola perché qualcuno ha scritto a mano uno
strumento per leggere i transcript.

**Quello che la riga toglie e quello che non toglie.** Toglie il bisogno di leggere un transcript
per sapere quanto è costato **un giro**, e solo sul provider che il costo lo espone. Non lo
toglie per la **quota**: il 26% ha come denominatore la spesa dell'intera sessione, che il gate
non conosce e non stampa in nessuno dei due rami. E sul provider che il costo non lo espone
affatto resta solo un conteggio di token, quindi lì i transcript sono ancora l'unica strada. Un
confronto di spesa **fra** i due provider, che è la ragione per cui si sostituirebbe il reviewer,
da questa riga non si ricava.

### I tre campi, e come si dichiarano

| Variabile | Default | Cosa fa |
|---|---|---|
| `REVIEW_GATE_PROVIDER` | `claude` | quale CLI interroga il secondo stadio |
| `REVIEW_GATE_MODEL` | vuoto = default della CLI | passato come `--model` / `-m` |
| `REVIEW_GATE_EFFORT` | dipende dal provider, vedi sotto | passato come `--effort` / `-c model_reasoning_effort=` |

**Le due variabili sono indipendenti, e si cambiano insieme.** Il modello si passa alla CLI del
provider dichiarato, chiunque l'abbia scelto: se l'ambiente le esporta entrambe per un provider e
se ne cambia **una sola** — il gesto del rigiro con l'altro provider, dovuto alla chiusura di
ogni blocco di livello 3 — il modello dell'uno arriva alla CLI dell'altro e il giro muore
con uscita 2, senza verdetto. I due gesti sono speculari: si cambia il provider e resta il
modello dell'altro, oppure si pinna il modello e resta il provider dell'altro.

**Quanto costa quel giro, misurato.** In denaro **zero**: la CLI rifiuta prima di consumare
token (`total_cost_usd: 0`, `usage.input_tokens: 0`, `modelUsage` vuoto sul primo provider; un
400 prima di qualunque token sul secondo). Quello che si perde è il **turno**: il diff è già
stato classificato, il prompt composto, la CLI invocata, e chi lancia deve ricominciare.

Dal 2026-08-20 (`#387`) tutti e quattro i rami che escono 2 **dopo** aver invocato la CLI
stampano, in coda all'errore del reviewer e non prima, la configurazione del giro: provider,
modello, e **da dove viene ciascuno dei due**. Il modello viene per forza dall'ambiente, perché
`REVIEW_GATE_MODEL` non ha default e nessun flag lo alimenta; il provider ce l'ha, quindi la riga
distingue «dichiarato in `REVIEW_GATE_PROVIDER`» da «default del gate» invece di affermare una
provenienza che nessuno ha controllato. Sono quattro: reviewer che esce con codice diverso
da zero, output non interpretabile o che dichiara un errore, reviewer che non dà un
verdetto valido, e il ramo di estrazione mancante per un provider (oggi irraggiungibile, perché il
provider è validato in testa). Due limiti dichiarati, perché la riga vale quanto il suo enunciato
più debole:

- **non dice quale modello appartenga a quale provider**, perché il gate non lo sa e una tabella
  del genere invecchierebbe a ogni modello nuovo;
- **non sa se il fallimento sia del modello.** La condizione che l'accende è «un modello è stato
  dichiarato», non «il modello è la causa», quindi su un fallimento d'altro tipo — un limite
  d'uso, la rete, l'autenticazione — la riga compare lo stesso. Per questo la prima riga è un
  fatto e la seconda manda a fare un **controllo**, invece di enunciare una deduzione: «se
  l'errore parla del modello allora i due non combaciano» sarebbe falso, perché anche una coppia
  corretta può dare un errore sul modello — uno ritirato, un account senza accesso a quello
  chiesto. Attribuire senza aver verificato è il difetto che questa riga toglie, e riprodurlo al
  contrario sarebbe lo stesso difetto.

**Chi ha dato il verdetto lo dice anche la riga d'esito**, in coda:

```
== ESITO: PASS (usa --merge per mergiare) · reviewer codex (da REVIEW_GATE_PROVIDER), modello gpt-6.1-terra (default della CLI) ==
```

Accanto al provider c'è `da REVIEW_GATE_PROVIDER` o `default del gate`; accanto al modello, che è quello che la CLI dichiara di aver usato e non quello
chiesto (`codex` lo scrive prima di rispondere), `da REVIEW_GATE_MODEL`, `default della CLI`, oppure `chiesto <modello> con REVIEW_GATE_MODEL` quando i due non coincidono o la CLI
non dice quale ha usato. Serve a chi chiude il blocco: con una variabile dimenticata nell'ambiente gira un provider e se ne scrive un
altro, e due giri dello stesso revisore passano per due revisori. L'inizio della riga non cambia: chi cerca `== ESITO: PASS` lo trova
come prima, chi confronta la riga intera no.

**Se la CLI cambia il modello chiesto con un altro**, senza rifiutarlo, il giro finisce normale: il verdetto e il prezzo sono dell'altro.
Una riga `review-gate: ATTENZIONE, hai chiesto il modello …` lo dice, e il gate va avanti, perché il verdetto c'è. Non esce per un
alias come `sonnet` risolto in un modello di quella famiglia, la data o `-latest` in coda al nome, il suffisso `[1m]`, il nome con davanti chi lo serve
(`us.anthropic.…`, `openai/…`). Tace anche in
tre casi in cui un cambio può esserci: con `default`, `best` e `opusplan`, che non dicono quale modello; con un alias a cui risponde un
nome che non è di Claude, per esempio quello di un gateway; e quando fra più modelli misurati c'è anche quello chiesto, perché la CLI ne
usa uno piccolo per conto suo. La riga `reviewer (misurato):` li nomina tutti.

Il kit **dichiara senza fissare**: non conosce i vincoli di costo di chi lo esegue, quindi non
sceglie un modello al posto suo. Il binario resta sovrascrivibile con `CLAUDE_BIN` o `CODEX_BIN`
a seconda del provider.

**L'unica eccezione è l'effort di `codex`, e il motivo è un presidio.** Quella CLI parte a
`reasoning effort: none` — sta scritto nel suo banner — e un revisore che non ragiona non si
limita a non trovare i rilievi duri: li **conferma**, e produce un `PASS` con l'aria di averlo
guadagnato. Ereditare quel default vorrebbe dire spedire come presidio un controllo che non può
fallire, quindi lì il default è `high` ed è del kit.

### I due provider misurati, e cosa espone ciascuno

Sono due perché sono quelli per cui il kit ha **provato**, con l'output accanto. Un terzo valore
esce 2 invece di comporre flag a indovinare: una CLI dichiarata compatibile senza essere stata
misurata è il modo in cui il gate smette di essere un controllo restando installato.

| | `claude` | `codex` |
|---|---|---|
| da dove si legge il verdetto | campo `.result` di `--output-format json` | file passato a `-o` (solo messaggio finale) |
| modello effettivo | sì, da un campo | sì, ma dal banner: vedi sotto |
| effort effettivo | — | sì, ma dal banner: vedi sotto |
| costo in denaro | sì, `total_cost_usd` | **no, non esposto in nessuna superficie** |
| turni | sì, `num_turns` | no: una invocazione, un turno |
| esecuzione di comandi | negata: lo strumento non c'è (`--tools "Read,Grep,Glob"`, e `Bash` in `--disallowedTools`) | permessa; confinamento **chiesto** (`-s read-only`) e non verificato: vedi sotto |
| come si legge un file | strumenti dedicati (`Read,Grep,Glob`), separati dall'esecuzione | **eseguendo un comando**: non c'è altra superficie di lettura. Perciò il divieto del prompt è sugli **effetti**, non sui comandi: vedi «Sul ramo `codex` leggere è eseguire» |
| impostazioni del repo in review | **non caricate** (`--setting-sources user --strict-mcp-config`): vedi «Il reviewer parte con le impostazioni di chi lancia» | **non caricate** (`-c projects={…untrusted}`), anche dove il repo è dichiarato fidato |
| strumenti nativi del reviewer oltre alla lettura | **tolti**: scrittura, ricerca web, delega, skill e gli altri non esistono (`--tools "Read,Grep,Glob"`) | ricerca web, delega, connettori dell'account e generazione di immagini **tolti**; restano quelli elencati in «Che cosa può fare il reviewer oltre a leggere» |
| memorie e regole personali di chi lancia | **non caricate** (`--safe-mode`): memorie del progetto, `CLAUDE.md` utente, hook, skill, plugin | memorie **non caricate** (`features.memories=false`); l'`AGENTS.md` di `CODEX_HOME` e l'elenco delle skill sì |

Dove un campo manca, la riga lo **nomina** invece di ometterlo: un campo assente si legge come
«non c'è stato», che è la stessa ragione per cui il confronto col clone del kit dichiara
`CONFRONTO NON FATTO` invece di tacere.

**I due «sì» della colonna `codex` non sono forti quanto quelli dell'altra**, e la differenza va
detta perché non si vede dalla tabella. Su `claude` quei valori stanno in campi di un oggetto,
quindi nessun testo estraneo può prenderne il posto. Su `codex` stanno in un **banner testuale**,
sullo stesso stderr in cui finisce anche l'eco del prompt: che la riga letta sia quella del
banner e non un frammento del diff riecheggiato dipende dall'**ordine** in cui la CLI scrive —
il banner prima di leggere stdin, il conteggio dei token per ultimo. L'ordine regge (misurato), e
se un giorno cambiasse il campo mentirebbe **in silenzio**: nessun codice d'uscita si muove,
solo la riga «misurato» dice il falso. È il residuo che questa strada si porta dietro, ed è
scritto qui invece che scoperto dopo.

Due note che pesano più di quanto sembri. Il ramo `claude` richiede **python3**, che il gate già
usa per `refs-audit` ma lì in modo facoltativo: qui non può esserlo, perché senza parser il
verdetto non si estrae, e senza python3 esce 2 dicendolo. Lo chiede anche la politica del gate,
su qualunque provider, quando c'è un manifest da leggere («Quanto costa un diff»). Il ramo `codex` su Linux con la
restrizione AppArmor sugli user namespace non privilegiati — il default di Ubuntu 24.04 e
successive — richiede un profilo per-binario che conceda `userns` a `bwrap`, altrimenti la
sandbox che dovrebbe **imporre** `-s read-only` non si costruisce. È un prerequisito dell'host,
non qualcosa che il kit possa spedire, e va nella stessa lista di `git-crypt`.

**E cosa succeda quando quella sandbox non si costruisce non è misurato**: se la CLI rifiuti di
eseguire i comandi o li esegua senza confinamento è la domanda che decide, e non ha risposta.
Il gate non verifica il prerequisito, quindi la riga `RESTRIZIONE` che inietta nel prompt dice
ciò che ha **chiesto**, non ciò che è stato imposto, e lo dice così. I divieti
del prompt restano, e non dipendono da quel prerequisito.

**E il confinamento è sui comandi, non sul reviewer.** `-s` seleziona, lo dice il proprio help,
«the sandbox policy to use when executing model-generated **shell commands**»: gli strumenti che
la CLI dà al modello per conto suo gli passano accanto. Misurato il 2026-08-24 su `codex-cli
0.149.0` con `-s read-only`, un giro solo, tre esiti nello stesso giro: `touch` respinto con
`Read-only file system`, `curl` respinto con `Could not resolve host`, e la **ricerca web nativa
disponibile e riuscita** su un risultato live, con `web search:` nello stderr. Il confinamento
regge dove è dichiarato e non copre quello che non nomina. La `permission_profile` che la CLI
dichiara al modello lo dice per conto suo, e si legge **senza spendere un giro**:

```sh
codex debug prompt-input -c sandbox_mode=read-only "x" | grep -o '<permission_profile.*</permission_profile>'
```

porta un solo elemento, `file_system`, e nessun elemento sulla rete — in questa versione `-s` è
una politica di filesystem. Quindi quegli strumenti il gate li spegne uno per uno, e la riga
`RESTRIZIONE` nomina i **comandi**, che cosa ha chiesto di spegnere e che cosa no: vedi «Che cosa può
fare il reviewer oltre a leggere». Il divieto del prompt resta accanto, per ciò che non si spegne.

**Il reviewer parte con le impostazioni di chi lancia, non con quelle del repo in review.** Dal
2026-12-26 il gate lancia `claude` con `--setting-sources user --strict-mcp-config`: hook, skill e agenti
dichiarati sotto `.claude/` del repo, e i server di `.mcp.json`, non entrano nel giro, e non entrano
nemmeno i server MCP di chi lancia. Restano le impostazioni utente, che possono portare
l'autenticazione. Misurato sulla CLI 2.1.355 con le due opzioni insieme. Due conseguenze per chi ha
un'istanza. Niente di ciò che il `.claude/settings.json` del repo, o un `settings.local.json` accanto, dichiara vale più per il reviewer: un
modello o un effort si dichiarano con `REVIEW_GATE_MODEL` e `REVIEW_GATE_EFFORT`, una variabile di `env` nello
shell di chi lancia, una regola `permissions.deny` nelle impostazioni utente di chi lancia. E dei `CLAUDE.md`
la CLI non ne mette nel contesto nessuno, dal 2026-12-30 nemmeno quello utente di chi lancia (`--safe-mode`): quello del repo e le regole di `.claude/rules/` il reviewer li apre con
`Read`, che è ciò che il prompt gli chiede per prima cosa, mentre quello di una cartella sopra il repo
(l'umbrella) e i file che questi importano con `@` non arrivano da soli. Una regola che il reviewer deve applicare
sta quindi nel `CLAUDE.md` o nelle regole del repo in review, come già valeva per `codex`. `codex` parte con il repo dichiarato non fidato per
quel solo giro, qualunque cosa dica la configurazione di chi lancia, e il suo `.codex/config.toml` non
si carica; `approval_policy="never"` va insieme, perché da non fidato la CLI chiederebbe un'approvazione
anche per leggere un file (misurato su `codex-cli 0.180.0`).

### Che cosa può fare il reviewer oltre a leggere

Un reviewer che può scrivere cambia il repo che sta rileggendo, e uno che può uscire in rete può portarci un pezzo di ciò che legge. Su
un repo `tier: private` il diff è contenuto privato (i file cifrati no: sono esclusi, e il gate non parte da un clone che li decifra), e
una query verso un terzo è un confine diverso da «lo vede il modello». Fino al 2026-12-30 gran parte di questo era vietato solo a
parole. Provato allora con una chiamata vera, con le impostazioni di chi aveva concesso quegli strumenti: con `claude` il reviewer
ha scritto un file nella cartella in review, cercato sul web, fatto rispondere un altro agente e letto le memorie del progetto.

Misurato il 2026-12-30 su `claude` 2.1.355 e `codex-cli` 0.180.0, leggendo gli strumenti nella richiesta che la CLI manda al modello,
dal clone di un repo e non da una cartella vuota, con e senza ciascuna opzione:

| | `claude` | `codex` |
|---|---|---|
| leggere file, anche fuori dal repo | sì | sì, con un comando |
| eseguire comandi | no | sì; confinamento chiesto (`-s read-only`), non verificato |
| scrivere file | no | lo strumento c'è, e lo rifiuta `-s read-only`, dove il confinamento si costruisce |
| ricerca web | no | no |
| delegare ad altri agenti | no | no |
| connettori dell'account (`codex_apps`: automazioni, siti e altri) | no | no |
| generare immagini | no | no |
| server MCP di chi lancia | no | **sì**: vedi sotto |
| memorie di chi lancia nel contesto | no | no |
| `CLAUDE.md` o `AGENTS.md` personale di chi lancia, ed elenco delle sue skill | no | **sì** |

**Che cosa resta aperto con `codex`, e che cosa può fare chi lancia.** I server MCP della sua configurazione girano fuori dalla sandbox, e il
gate non li spegne, perché servirebbe il nome di ciascuno. Con `approval_policy="never"` la CLI rifiuta la chiamata, salvo due casi:
uno strumento che si dichiara in sola lettura, e uno che chi lancia ha già approvato nella configurazione. Chi ne ha uno che esce in rete e
rivede un repo privato lo spegne nel proprio `config.toml` con `enabled = false`. L'`AGENTS.md` personale arriva al reviewer, quindi
non ci si scrive niente che riguardi un branch in review. Restano anche strumenti che non escono dal giro: obiettivi, attese, domande
all'utente (a cui nessuno risponde), apertura di un'immagine.

**Con quali versioni.** `claude` dalla 2.1.169, che è la prima con `--safe-mode`; `codex` dalla 0.149.0, la più vecchia provata. Un `claude`
più vecchio si ferma su `--safe-mode`, e il gate esce `2` dicendo di aggiornarlo. **Un `codex` più vecchio di solito parte lo stesso**, perché
accetta in silenzio una chiave che non conosce, e il gate non guarda la versione: quanto le chiavi facciano lì non è misurato. Con `codex` 0.180.0 le
chiavi `web_search` e `agents.enabled` stampano un avviso di deprecazione: i flag che le sostituiscono prima di quella versione non ci sono.

**Contro chi vale.** Dove la tabella dice «no», contro un reviewer che usa uno strumento perché ce l'ha, e contro un branch che gli chiede
di usarlo: lo strumento non c'è. Dove dice «sì» resta il divieto nel prompt. Non contro una CLI che ne aggiunge uno nuovo su `codex`, dove l'elenco è di cose spente e non di cose concesse;
su `claude` sì, perché l'elenco è di ciò che si concede. E non contro chi sostituisce la CLI nel `PATH`.

### Il contratto per una CLI che non è nessuna delle due

Aggiungerne una è una modifica a questo script, non una variabile. Sei vincoli, e il quarto è
l'unico non negoziabile:

1. **prompt da stdin**;
2. **una passata non interattiva**, che esce quando ha finito;
3. **una superficie da cui estrarre il testo finale del reviewer** in cui l'eco del prompt non
   possa entrare — un campo di un oggetto, o un file dedicato. Non stdout grezzo: vedi sotto;
4. **la restrizione degli strumenti la impone la CLI**: lettura sì, esecuzione negata o
   confinata a sola lettura senza rete. Una CLI che non sa negare o confinare l'esecuzione non
   è sostituibile, qualunque sia il suo costo. **E «strumenti» vuol dire tutti**: il flag che
   confina l'esecuzione non copre per forza gli strumenti che la CLI dà al modello per conto
   suo, quindi chi la adotta ne fa l'inventario e dichiara quali restano aperti, invece di
   dedurlo da come si chiama il flag. La superficie che è costata questa riga è la ricerca web
   (`#358`);
5. **uscita diversa da zero in caso di fallimento**, e un modo di distinguere un errore
   dichiarato in un output uscito 0;
6. **almeno il modello effettivo**, altrimenti il verdetto torna a non dichiarare metà di sé.

Due di questi sei sono cambiati rispetto a come erano stati derivati leggendo il codice, e vale
la pena dire quali perché la revisione viene da una misura. Il terzo diceva «testo semplice su
stdout, non JSON né streaming»: è **rovesciato**, adesso stdout grezzo è proprio la superficie
che non va bene. Il sesto diceva «l'output deve contenere `VERDICT: PASS|FAIL` a inizio riga»:
quel requisito non è sparito, è **cambiato di destinatario** — resta un vincolo sul testo che il
reviewer produce, cioè sul modello che segue il prompt, e ha smesso di essere un vincolo sulla
CLI nel momento in cui il testo si estrae da una superficie dedicata. Il posto liberato lo prende
la dichiarazione del modello, che prima nessuno chiedeva perché nessuno la stampava.

Il terzo vincolo non è teorico ed è il motivo per cui l'estrazione non è più un `grep` su
stdout. `codex exec` **rieccheggia il prompt** nel proprio banner conservando gli inizi riga, e
`prompts/review-gate.md` contiene due righe che cominciano per `VERDICT:` — gli esempi di
istruzione. Con la vecchia estrazione, una passata uscita 0 che non emetteva il sentinella
ricadeva sull'eco, e il gate stampava un verdetto che nessun reviewer aveva emesso. Era
fail-closed **per caso e non per costruzione**: nel prompt il `PASS` sta prima del `FAIL`,
quindi si prendeva `FAIL`, e scambiare quelle due righe di esempio avrebbe fabbricato un `PASS`.
L'ordine di due righe di un file di prompt era portante e nessuno lo sapeva.

**E il contratto meccanico non basta.** I sei vincoli dicono se una CLI si incastra nello
script, non se il gate resta un controllo. Il criterio di accettazione di un reviewer
alternativo è che sappia ancora **dire di no** sui casi su cui l'attuale ha detto di no —
non che costi meno.

## Uso

```sh
review-gate [--merge] [--branch <nome>] [<repo>]
review-gate --range <base>..<testa> [<repo>]
```

La seconda forma rilegge commit che stanno già su `main`, e non unisce niente: ha la sua sezione, «Rileggere un intervallo già su `main`», con
le sue uscite. Il resto di questa pagina parla di un branch.

Senza `--branch` cerca l'unico branch `u/**` o `agent/**` avanti rispetto a `main`, cioè con commit che non stanno
né nel tuo `main` né in `origin/main`; se ce ne sono più d'uno chiede di specificarlo. Senza `<repo>` lavora sulla directory corrente.

**Si lancia dal suo file nel clone del kit, o da un link a quel file.** Un link messo altrove, per esempio in una cartella del `PATH`, va
bene: il gate lo segue fino al proprio file, e il prompt e gli altri strumenti li prende da lì. Fino al 2026-12-30 li cercava accanto al
link: di solito si fermava, ma se lì c'era un altro albero con la stessa forma usava il prompt di quello. Una pipe non va bene, e
una **copia** nemmeno: accanto non ha il prompt, e il gate esce `2` e lo dice. Una copia messa dentro un altro kit, invece, prende il prompt di quello, perché non
può sapere da dove viene.

**Gli serve una cartella temporanea in cui scrivere**: `TMPDIR`, o `/tmp` se non è impostata. Se non ci riesce esce `2` prima della review e
dice che cosa correggere.

**Un branch scritto da qualcuno di cui non ti fidi si legge prima come differenza.** Il gate porta i
file del branch nel working tree e li dà a leggere a un modello, sulla macchina e con i permessi di chi
lo lancia. Quindi prima di lanciarlo si guarda che cosa il branch tocca, senza aprirlo:
`git diff --stat refs/heads/main...<branch>`, e poi il diff dei file che comandano (per esempio hook, script, `.claude/`,
`.codex/`, `.mcp.json`). I comandi git del gate girano senza gli hook del repo, tranne il
push di `--merge`, che passa dal guard pre-push di `main`: un hook tuo che si aspettava di partire
durante la review, un `post-checkout` per esempio, non parte più.

**Contro che cosa lo confronta.** Lo dice la riga `-- base del confronto: <sha> (…)`. Di norma è il tuo `main`. Se il tuo
`main` è indietro e il branch contiene già lavoro unito su `origin/main`, e nessun commit che ha solo il tuo, il gate confronta con `origin/main`: contro il tuo il diff porterebbe
anche quel lavoro, e un rilievo su righe già unite fermerebbe un branch che non le ha scritte. Vale l'ultimo fetch, e basta: un branch non
contiene commit che questo clone non ha preso. **Con `--merge` il confronto resta col tuo `main`**, perché è lì che il gate unisce; se
il diff porta lavoro già unito un `WARN` lo dice, con il comando che aggiorna `main` quando si può fare senza perdere niente. Nel verso opposto,
un branch partito da commit del tuo `main` mai spinti, quei commit **non sono nel diff e il verdetto non li copre**: un `WARN` dice quanti sono e come leggerli.
Se `MAIN_BRANCH` non è un branch locale (un commit, un tag, un ref intero) vale quello, senza confronti.

**Quale commit rivede.** Il branch locale col nome del branch, se c'è, altrimenti `origin/<branch>`;
lo sha lo stampa la riga sotto l'intestazione, `-- commit rivisto: <sha> (…)`, insieme al ref da
cui l'ha letto e, per il locale, a come sta rispetto al branch spinto. Il branch spinto il gate lo
chiede al remote dopo aver scelto il branch (`git ls-remote`, e se l'oggetto qui manca un fetch di
quel solo branch, che non crea ref fuori dal refspec del clone e aggiorna soltanto quello che il
refspec già prevede), anche quando il fetch di tutto il remote non è riuscito, perché il ref di
tracciamento da solo può mentire: un clone `--single-branch` o `--depth` non lo aggiorna, un branch
cancellato sul remote lo lascia dov'era, e un fetch fallito per una ragione di questo clone (un ref
rimasto che va in conflitto con un nome nuovo, `u/<nome>` contro `u/<nome>/<slug>`) non crea il ref
del nome nuovo, anche se aggiorna gli altri. Se il remote ha una punta che qui non arriva nemmeno col fetch di quel branch, il gate si
ferma con uscita 2, prima della review, e stampa il fetch da rilanciare per leggere l'errore di git.
Quando il remote non risponde affatto, il confronto è con il ref dell'ultimo fetch, con il limite
detto più sotto. **Si rivede una versione che contiene il branch spinto.** Un branch locale avanti (lavoro
committato e non ancora spinto) la contiene, e si rivede: è il caso normale. **Un branch locale
indietro o divergente (anche per una riscrittura propria non ancora spinta) fa fermare il gate con
uscita 2, prima della review**, perché chi mergiasse il branch spinto prenderebbe codice che il `PASS` non copre. Così
anche senza branch locale, quando il remote risponde e `origin/<branch>` in questo clone, dopo i fetch
del gate, non è la sua punta o non c'è mentre il remote il branch ce l'ha, o è un ref rimasto di un
branch che sul remote non c'è più, che il gate altrimenti rivedrebbe e con `--merge` mergerebbe. Se
l'oggetto qui mancava, il fetch di quel solo branch porta anche `origin/<branch>` alla punta quando il
refspec del clone prende il branch e git riesce a scrivere quel ref (non ci riesce, per esempio, per
un conflitto di nomi fra ref o con un refspec senza `+` su un branch riscritto), e allora il gate la
rivede invece di fermarsi. Il
messaggio stampa il rimedio, da eseguire dentro il repo in review; nei rimedi la punta spinta si
chiama `refs/remotes/origin/<branch>` se quel ref la porta, altrimenti col suo sha, e il branch
`refs/heads/<branch>`: ogni revisione per intero, perché con un tag dello stesso nome la forma
corta fa fallire il push e fa prendere il tag a `log`, `fetch`, `rebase` e `reset`:

- indietro: `git switch --no-overwrite-ignore <branch> && git merge --ff-only --no-overwrite-ignore refs/remotes/origin/<branch>`;
- divergente, compresa la riscrittura propria non ancora spinta (un amend, un rebase su `main`):
  il gate la causa non la può sapere, quindi stampa il comando che mostra che cosa il remote ha in
  più (`git log --oneline refs/heads/<branch>..refs/remotes/origin/<branch>`) e tre rimedi, ciascuno con la
  sua condizione: versioni tue che il locale ha sostituito (`git push
  --force-with-lease=refs/heads/<branch>:<sha> origin refs/heads/<branch>:refs/heads/<branch>`,
  che sovrascrive solo se il remote ha ancora quello sha; per primo, perché l'amend è il caso
  frequente), commit nuovi sul remote sopra i tuoi (`git switch --no-overwrite-ignore <branch> && git rebase
  refs/remotes/origin/<branch>`), branch spinto riscritto da altri di cui vuoi la versione (`git switch --no-overwrite-ignore <branch>
  && [ "$(git rev-parse HEAD)" = <sha> ] && git reset --keep refs/remotes/origin/<branch>`, che toglie dal branch i commit solo locali,
  e non lo sposta se intanto ne ha presi altri). Il push
  forzato non è mai il solo rimedio stampato: dopo un pull annullato o un merge altrui riscritto
  cancellerebbe dal remote il commit di un altro;
- su un clone shallow, dove la storia troncata non trova una base comune fra le due punte:
  `git fetch --unshallow origin`;
- senza branch locale, con `origin/<branch>` che dopo i fetch del gate resta vecchio o assente (il
  refspec del clone non lo prende, o un fetch non riuscito non l'ha aggiornato; con il fetch di tutto
  il remote fallito il messaggio nomina le due cause, che da lì non si distinguono): `git branch
  <branch> <sha>`, che crea il branch locale sulla punta spinta; quello sha il gate l'ha già portato
  qui, mentre un fetch da rilanciare può fallire dove è fallito quello del gate. Se un branch locale ha un nome in conflitto (`u/<nome>` per `u/<nome>/<slug>`, o
  `u/<nome>/<slug>/<altro>`),
  git non lo crea, e il gate li elenca e stampa prima come rinominarli, con un nome nuovo scelto da
  chi lancia che non stia sotto quello del branch;
- senza branch locale, con `origin/<branch>` rimasto di un branch cancellato sul remote:
  `git update-ref --no-deref -d refs/remotes/origin/<branch>`, che toglie il ref rimasto anche dove `git remote
  prune origin` non arriva (un refspec che non prende quel branch), o, per rivedere proprio quel commit,
  `git branch <nome> <sha> && review-gate --branch <nome>`.

Prima il gate rivedeva il commit vecchio senza dirlo, e usciva come un caso pulito: si poteva
leggere un `PASS` e mergiare la correzione spinta dopo, che nessuno aveva rivisto. Per rivedere
apposta un commit più vecchio lo si mette su un branch suo, `git branch <nome> <sha>`, e si passa
quello con `--branch`.
Il confronto è col remote `origin`, all'URL da cui il clone legge, e con un branch dello stesso
nome: un upstream con un altro nome o su un altro remote non lo guarda, e nemmeno un `pushurl` di
`origin` diverso dall'URL di fetch (un flusso a fork, che spinge su un altro repository): lì il
confronto è con il repository da cui si legge, e l'intestazione dice che cosa ha trovato lì. Vale
all'avvio: un push sul branch mentre la review gira non lo vede. Un fetch non riuscito lo dice la
riga `-- fetch da origin non riuscito: …`, prima dell'intestazione: la ricerca dei branch senza
`--branch` usa allora i ref di tracciamento come il fetch li ha lasciati, che possono essere vecchi o
aggiornati solo in parte (un fetch aggiorna alcuni ref e fallisce su un altro), mentre la punta del branch in review il gate la
chiede lo stesso al remote. **Se il remote non risponde nemmeno a quella domanda, il confronto è
con il ref dell'ultimo fetch, e il gate si ferma solo per ciò che quel ref porta**: un branch
locale indietro rispetto al remote ma non rispetto a quel ref, o quando quel ref manca, si rivede senza
fermarsi, perché non ha niente di più recente con cui confrontarlo; e senza branch locale
rivede quel ref, anche se è di un branch che sul remote è stato cancellato, perché non può saperlo. Lo dicono la riga `-- non
so che cosa ha origin per <branch> …`, stampata anche quando il gate poi si ferma, e l'intestazione,
che porta `dell'ultimo fetch` o `non c'e'`. Senza `--branch` la ricerca guarda anche
la punta di `origin/<branch>`: un branch locale fermo su `main`, con il lavoro tutto sul remote, è
un candidato, e il gate si ferma sul confronto invece di rispondere «nessun branch avanti». Quella
ricerca legge i ref di tracciamento come li trova, senza chiedere al remote: in un clone il cui
refspec non crea `origin/<branch>` quel lavoro non lo vede, e il branch si nomina con `--branch`;
un `origin/<branch>` rimasto da un branch cancellato sul remote conta ancora come candidato: con un
altro candidato fa chiedere `--branch`, da solo e senza branch locale fa fermare il gate come
qui sopra, se il remote risponde; `git fetch --prune origin` lo toglie se il refspec del clone
prende quel branch, e altrimenti lo toglie `git update-ref --no-deref -d refs/remotes/origin/<branch>`.

**Senza `--branch` si ferma, con uscita 2, se il working tree su cui lavora (la cartella corrente,
o il `<repo>` dato) ha commit che quella ricerca lascerebbe fuori**, cioè commit che non stanno né in `main` (locale o di `origin`) né nei
branch che ha trovato:
il branch `worktree-<nome>` di un worktree di Claude Code, un branch dal nome qualunque, un HEAD
staccato con commit suoi. Lì il branch si nomina con `--branch`. Un caso ha un messaggio suo: HEAD
dentro la punta spinta di un candidato che il branch locale dello stesso nome non contiene (`git
checkout origin/<branch>` per guardare il lavoro di un collega, col proprio `<branch>` fermo su
`main`), confermata dal remote. Lì il rimedio è `review-gate --branch <branch>`, e non un branch
nuovo che duplicherebbe quei commit; se HEAD sta dentro la punta spinta di più candidati, confermata
dal remote per ciascuno, il messaggio li nomina tutti, con un `--branch` ciascuno. Quel giro, se il remote risponde, si ferma sul confronto quando
c'è il branch locale (indietro, o divergente se il locale ha anche commit suoi) e stampa i rimedi del
caso; senza branch locale, che il messaggio dice quando il candidato è uno solo, rivede `origin/<branch>` se in questo clone è la
punta del remote, come dopo il fetch delle punte mancanti descritto qui sotto quando il refspec del
clone prende quel branch, e altrimenti si ferma e stampa come creare il branch locale sulla punta
spinta. Se il remote non risponde vale il limite detto più sopra. Da un branch con un nome stampa anche `--branch` su quello, che rivede i soli commit
del branch su cui si è. Se la punta che il remote dà in questo clone non c'è (un fetch fallito, e il branch
avanzato o riscritto da un altro clone), il gate la porta con un fetch dei soli branch le cui punte mancano, uno per tutti; se
quello fallisce e il remote risponde, le riprova una alla volta, perché una punta che non arriva non faccia perdere le altre. E verifica HEAD su
quella, anche quando `origin/<branch>` in questo clone è rimasto indietro e HEAD non ci sta dentro;
se non arriva nemmeno così e HEAD sta dentro `origin/<branch>` dell'ultimo fetch, la conferma è
parziale: il messaggio lo dice e propone lo stesso `--branch`, che lì si ferma finché la punta non
arriva; un altro candidato confermato in pieno vince su questo. I candidati la cui punta non è arrivata il messaggio li nomina: di
quelli il gate non sa dire se HEAD ci sta dentro. Se il remote non risponde, non ha più
il branch, ha una punta, arrivata nel clone, che non contiene HEAD, o una punta che non arriva con
HEAD fuori da `origin/<branch>`, la conferma non c'è, e resta il messaggio generico. Prima il gate rivedeva un altro
branch, e i worktree condividono i branch del clone: da un worktree di Claude Code rivedeva quello
di un altro worktree e usciva 0, mentre il lavoro del worktree da cui era partito non lo guardava
nessuno; e se nessun `u/**` era avanti rispondeva «nessun branch avanti», l'uscita 4 di un repo
senza lavoro. Un working tree senza commit suoi, su `main` o appena aperto, non cambia niente,
salvo i casi in cui il gate esce 2 dove prima rispondeva 4: il lock di un altro gate, che si
legge prima della scelta del branch e si nomina; un `main` che non risolve, per cui il gate dice
di non poter concludere e chiede di dichiarare il branch principale con `MAIN_BRANCH`; e un branch che git non riesce a leggere, più sotto.
Guarda il working tree in review, non la cartella da cui lanci: da un worktree, `review-gate
<clone>` senza `--branch` guarda l'HEAD del clone, e il lavoro del worktree resta fuori. Da un
worktree il branch si nomina sempre.

**La doppia stella non è un dettaglio**: il glob di `for-each-ref` non attraversa la barra,
quindi con `u/*` un branch `u/<username>/<slug>` è invisibile e il gate risponde «nessun branch
avanti a `main`», cioè la stessa frase di un repo senza lavoro da rivedere. Le due forme del
nome sono descritte sotto. Quella frase, e l'uscita 4, escono solo se git ha contato i commit di ogni
candidato: se di uno non ci riesce, perché il ref è rovinato o manca un oggetto, e nessun altro è avanti, il gate esce 2
e lo nomina; se un altro è avanti rivede quello, e un `WARN` nomina quello che non ha contato. Un branch locale che c'è e non si legge ferma
il gate anche con `--branch`: non lo sostituisce con `origin/<branch>`, che non ha ciò che sta solo in locale. Contro chi vale: contro un ref o un
oggetto rovinato, che git segnala; non contro una cartella dei ref che chi lancia non può leggere, che git salta senza dirlo.

## Come si chiama il branch

Il prefisso `u/` sta per **user** (ADR 0002 D4): dopo di lui viene lo **username della
piattaforma**, non un nome di lavorazione. Un agente lo ricava con `gh api user -q .login`
invece di inventarlo. Due forme, e si sceglie per repo:

- **`u/<username>`**, di lunga durata, una per persona. È la forma dei repo di contenuto, dove
  una persona lavora a più cose nel tempo;
- **`u/<username>/<slug>`**, una per blocco di lavoro. È la forma dei repo dove si lavora a un
  blocco per volta e il branch muore col merge. Il tipo di cambiamento (`fix-`, `doc-`) sta nello
  slug: non serve un prefisso suo, e uno nuovo sarebbe invisibile a questo comando.

**Le due non convivono nello stesso repo per la stessa persona**, ed è un vincolo di git, non
una convenzione: un ref è un file, quindi `refs/heads/u/<username>` e `refs/heads/u/<username>/<slug>` non
possono esistere insieme. Chi ci prova ottiene
`cannot lock ref ...: 'refs/heads/u/<username>' exists`. Misurato nelle due direzioni.

`agent/<nome>` è un'altra cosa e non si sceglie per comodità: è per gli **agenti autonomi non
riconducibili a una persona** (ADR 0002 D4). Una sessione CLI che qualcuno apre, indirizza e
approva è riconducibile a quella persona, quindi va sotto `u/<username>`; che l'abbia scritta un
modello lo dice il **trailer di provenance**, che è obbligatorio e sta nei commit. Il branch dice
chi risponde del lavoro, il trailer chi l'ha digitato.

Variabili d'ambiente: `REVIEW_GATE_PROVIDER`, `REVIEW_GATE_MODEL` e `REVIEW_GATE_EFFORT`
(chi produce il verdetto, vedi la sezione omonima), `CLAUDE_BIN` e `CODEX_BIN` (percorso della
CLI del provider corrispondente, se non è nel PATH),
`MAIN_BRANCH` (default `main`, il branch principale del repo **in review**),
`KIT_MAIN_BRANCH` (default `main`, quello del clone del **kit**, usato dal controllo di
provenienza), `REVIEW_GATE_OK=1` (bypass consapevole del pre-push guard su `main`, vedi
`scripts/install-main-guard`), `REVIEW_GATE_TOOL_OK=1` (bypass consapevole del controllo di
provenienza), `REVIEW_GATE_MANIFEST` (il `triage.json` da cui leggere la politica del gate, se
non sta in una cartella sopra il repo. Indicare il file non basta: il gate ci cerca la voce il cui
`path` indica il repo in review, e senza quella voce usa il default; vedi
«Quanto costa un diff»).

## Codici di uscita

| Codice | Significato | Cosa fare |
|---|---|---|
| 0 | PASS, e con `--merge` il branch è stato mergiato | niente, salvo gli eventuali `[UPSTREAM]` |
| 1 | FAIL: la review ha trovato qualcosa di sostanziale. Senza una riga `== ESITO: FAIL` è un errore: vedi sotto | leggi i `[FAIL]`, **cerca la classe di ciascuno su tutto il diff**, correggi sul branch, rilancia. Gli `[UPSTREAM]` non sono fra quelli |
| 2 | Problema d'uso o d'ambiente, o un errore del gate stesso (politica del gate malformata in `triage.json`, prompt del kit assente, script lanciato da una pipe o copiato fuori dal kit, file temporaneo che non si può creare, branch assente, `--branch` ripetuta, senza il nome o con una flag al suo posto, `HEAD` passato come nome del branch, branch che git non sa elencare o contare, branch locale indietro o divergente rispetto a `origin/<branch>` (anche per una riscrittura propria non ancora spinta), clone shallow che non dice quale dei due, `git merge-base` che non risponde e non fa dire se il branch locale è indietro, punta spinta che questo clone non riesce a portare, `origin/<branch>` vecchio, assente o rimasto di un branch cancellato sul remote senza branch locale, HEAD dentro la punta spinta di un branch che il suo locale non contiene (o, se quella punta qui non arriva, dentro `origin/<branch>` dell'ultimo fetch), senza `--branch`, branch principale che non risolve (o che con `--merge` non è un branch locale), branch senza un commit in comune con `main`, working tree sporco, HEAD staccato con commit che nessun branch, remote o tag contiene con `--merge`, `main` con commit che il remote non ha, o indietro rispetto al remote, con `--merge`, stacco sul commit da rivedere non riuscito, CLI non trovata, lock presente o che non si riesce a creare, chiavi git-crypt o file decifrati alla portata del reviewer (o che non si riesce a cercare), clone del kit non allineato, file dello strumento diversi fra `HEAD` e il branch in review, provider non fra i due misurati, python3 assente sul ramo `claude` o davanti a un `triage.json` da leggere, reviewer che esce con codice diverso da zero, output del reviewer non interpretabile o che dichiara un errore, reviewer che non emette la riga di verdetto, o ne emette una che non si capisce, o scrive altro dopo, o scrive `VERDICT: PASS` accanto a un rilievo `[FAIL]`, commit del working tree che la ricerca senza `--branch` lascerebbe fuori, `--merge` con `main` aperto in un altro worktree, branch, HEAD del working tree in review o (cambiando il diff) `main` che si sono mossi durante la review, merge dello stadio C non riuscito o push uscito con errore dopo un `PASS`, con la riga `== ESITO: MERGE NON FATTO` o `MERGE INCERTO`) | il messaggio dice quale |
| 3 | PASS, ma il diff tocca file **tier human**, o la politica del gate gli assegna livello 2 o 3, o `codex` non ha potuto leggere un file di testo che non è UTF-8: il merge è dell'owner | rivedi tu e mergia a mano, e smista gli eventuali `[UPSTREAM]`; a livello 3 prima il rigiro con l'altro provider |
| 4 | Niente da riesaminare (nessun branch avanti, o diff vuoto) | niente, salvo che sotto ci sia `review-gate: ATTENZIONE`: `main` ha commit che il remote non ha, forse il merge di un giro interrotto |

**Un errore del gate esce `2`, e non vale né approvato né bocciato.** Fa eccezione `--merge` a merge già fatto: lì vale la riga `== ESITO`. Se lo script si ferma per un difetto suo, dopo che ha cominciato a
preparare la review, l'ultima riga comincia con `review-gate: mi sono fermato prima della fine, per un errore mio`. La stessa riga esce
quando la causa è del computer, per esempio il disco pieno, che di solito è scritta sopra, e quando lo ferma un segnale che non intercetta, come quello di un limite di tempo messo da fuori: il codice allora è quello del segnale. Fino al 2026-12-30 con la bash 3.2 di
macOS quel caso usciva `0`, cioè approvato, e con una bash più recente `1`, cioè bocciato. Un difetto prima di quel punto esce `1` senza una
riga `== ESITO`: **un `1` senza `== ESITO: FAIL` non è una bocciatura**. Anche un file del gate rimasto a metà, per un
aggiornamento interrotto, esce `2` e lo dice, salvo che sia vuoto o tagliato nei commenti con cui comincia: lì non gira niente, l'uscita è `0`
e non si stampa nulla. **Un'approvazione ha sempre una riga `== ESITO: PASS`.**

**Il verdetto è l'ultima riga del testo, `VERDICT: PASS` o `VERDICT: FAIL`.** Righe vuote e spazi in fondo non contano, e nemmeno questo
markdown: grassetto, corsivo, backtick, un titolo (`**VERDICT: PASS**`, `## VERDICT: FAIL`), ma intorno alla riga intera: con i due punti fuori dal
grassetto (`**VERDICT**: PASS`) esce `2`. Se dopo c'è altro testo il gate esce `2`
e dice da dove comincia: può essere un esempio del formato, o un giudizio cambiato la riga dopo. Un `VERDICT: PASS` accanto a una riga che
comincia per `[FAIL]` o `FAIL`, anche in un elenco, in una tabella o in grassetto, si contraddice, ed esce `2` anche quello; nominare `[FAIL]`
dopo un'altra parola («nessun `[FAIL]`», `a.md: [FAIL]`) non conta. Un `VERDICT: FAIL` senza rilievi resta un `FAIL`. Fino al 2026-12-30 bastava che la riga ci fosse, ovunque, e il grassetto
costava il giro.

Se una riga che comincia per `VERDICT`, seguito dai due punti o con `PASS` o `FAIL` più avanti, dice altro
o niente (`VERDICT: FAILED`, `VERDICT:`, `VERDICT (finale): FAIL`), in minuscolo,
dentro un elenco o una citazione, o se due righe si contraddicono, il gate esce `2`, stampa le righe che ha letto e
non dà nessun esito: non sa se il reviewer ha bocciato, quindi non risponde `1`, e non unisce. Fino al
2026-12-29 tutto ciò che non era la parola `FAIL` valeva `PASS`. Il rimedio è leggere i rilievi,
correggere i `[FAIL]` e rilanciare. **Il limite**: una riga in cui `VERDICT` viene dopo un'altra parola o
dopo un numero di riga (`155 - VERDICT: FAIL`) è una citazione e non conta, e non contano altre parole (`VERDETTO: FAIL`,
`VERDICT — bocciato`), quindi un reviewer che scrivesse solo lì la bocciatura, prima di un `VERDICT: PASS` e senza una riga che comincia per `[FAIL]`, passerebbe.

Il verdetto `PASS` con dei `[WARN]` è normale: i warning sono osservazioni, non blocchi.
Vanno letti, non necessariamente applicati; se un warning è una decisione di merito,
diventa una voce di backlog, non una correzione al volo. **E il gate non si rilancia per
applicarli**: ogni giro rivede anche le correzioni del giro prima, quindi una correzione che
*aggiunge* prosa crea superficie nuova e produce il rilievo successivo.

Lo stesso contratto lo stampa il gate, sotto ogni verdetto che porta dei `[WARN]`, `FAIL` compreso, e lo porta
il blocco `kit:normativo` di `.claude/rules/review-gate.md` dell'umbrella. Le tre case sono volute e vanno cambiate
insieme: questa pagina sta in `docs/`, che per la regola di audience non viaggia con
un'istanza, quindi finché la regola stava solo qui era leggibile da chi il gate lo **scrive**
e non da chi lo **esegue**. Misurato prima di replicarla: 53 esecuzioni in una sessione, 45
con verdetto `PASS`, e la prima su ciascun repo era già `PASS`.

**Chi sceglie fra i due marcatori è il reviewer, e da quale soglia lo dice il prompt.** Fino al
2026-09-05 non lo diceva nessuno: i criteri erano dichiarati «bloccanti se violati» e `[WARN]`
compariva solo nel formato di output, quindi la parola su cui il verdetto si calcola era una
convenzione mai scritta (`#150`). Adesso la regola di lettura «I due gradi» la scrive: `[FAIL]`
solo per un rilievo che cambia il comportamento di ciò che si spedisce, o per un'affermazione
falsa in un modo che cambia una decisione. Il test è la **conseguenza**, e si cerca nel diff
invece di giudicarla — è ciò che rende la soglia applicabile senza conoscere il dominio del repo
in review. Alcune classi restano `[FAIL]` a prescindere, e il prompt le nomina: credenziali e dato
oltre soglia, file che sconfina in tier auto, ogni riga `RILIEVO` che una misura riporta, una misura
che il branch ha spento, un ingest senza la sua voce di journal o senza `coverage:` dove il
`CLAUDE.md` del repo lo chiede, e un vincolo del repo violato quando la regola nomina la propria
conseguenza (criterio 10). Il reviewer
legge il `CLAUDE.md` e tutti i file di `.claude/rules/` del repo in review, non quelli di un repo che
lo contiene.

Quel contratto dice cosa fare di un rilievo, non a che condizione si smette di rilanciare il
gate. Quella è il **criterio d'uscita**, e non sta qui: per chi lavora da questo clone sta
nella voce 3 della lista di chiusura della skill `dev-block`, per chi esegue il gate da
un'istanza nel blocco `kit:normativo` «Quando il gate ha finito» di `.claude/rules/review-gate.md` dell'umbrella. È
lì che sono definiti il tetto e i giri che il messaggio di merge qui sotto chiede di riportare.

## Rileggere un intervallo già su `main`

```sh
review-gate --range <base>..<testa> [<repo>]
```

Serve dove una modifica arriva su `main` senza che un modello l'abbia letta, per esempio nel profilo semplice, o quando a un merge è
mancato un giro. Il reviewer è lo stesso, con gli stessi criteri e lo stesso formato di verdetto; il prompt gli dice che l'intervallo è
già su `main` e che il lavoro è trovare che cosa va corretto. `<base>` è l'ultimo commit già riletto, e resta fuori; `<testa>`
è l'ultimo da rileggere. Un merge solo si rilegge con `'<merge>^1..<merge>'`, fra apici perché in zsh il `^` può essere un carattere speciale.

**Non scrive e non unisce.** `--range` con `--merge`, o con `--branch`, si rifiuta prima di guardare il repo. Il gate non fa `git fetch`, quindi
`origin/main` resta dov'era e gli estremi vanno portati nel clone prima. Durante la review il working tree sta sulla testa, su HEAD staccato e col
lock, come per un branch; alla fine, o se lo si interrompe con un segnale, torna dov'era. Fa eccezione un file cambiato da qualcuno in quel clone mentre la review gira: git può rifiutare il ritorno, e allora il clone resta su HEAD staccato, l'uscita non cambia e una riga `!!` lo dice. Resta solo qualche riga nel reflog di `HEAD`. Un `kill -9` invece lascia
HEAD staccato e il lock: `git switch --no-overwrite-ignore <il tuo branch>`, poi si toglie il lock col comando che il giro dopo stampa. Se la testa è vecchia e portava un file che oggi è ignorato e sta solo sul tuo disco, il gate si ferma invece di riscriverlo, come per un branch. L'unico ref che può creare è un
`gate-rescue-*`, se qualcuno committa in quel clone mentre la review gira.

### Le uscite

Le legge anche un lavoro automatico. **L'intervallo è stato guardato, e il giro dopo può partire dalla sua testa, dopo `0`, `3` e `4`, e dopo un `1`
che porta la riga `== ESITO: FAIL`. Dopo un `1` senza quella riga, e dopo ogni altro codice, no**: si riparte dalla stessa base. Un lavoro a orario che lo fa già sta in
`docs/hosting.md`, «La rilettura dopo il merge, per intero».

| Codice | Significato | Cosa fare |
|---|---|---|
| 0 | PASS, e il reviewer ha avuto tutto il diff | niente |
| 1 | FAIL, con la riga `== ESITO: FAIL`: c'è da correggere. Senza quella riga è un errore, e vale come `2` | una correzione è un commit nuovo, con la sua PR. L'esito dice su quali file va a una persona e su quali può farla un agente |
| 2 | nessun verdetto: uso sbagliato, intervallo che non si può rileggere, reviewer che non risponde, errore del gate | il messaggio dice quale; poi si rilancia lo stesso intervallo |
| 3 | PASS su ciò che il reviewer ha letto, ma una parte non l'ha letta, e l'esito la elenca | la guarda una persona |
| 4 | fra i due estremi non cambia niente, e nessuno ha letto niente | niente. Se in mezzo ci sono dei commit l'esito lo dice, perché ciò che uno ha aggiunto e un altro ha tolto resta nella storia |

Un `FAIL` con una parte non letta esce `1`, ed elenca anche quella. **Un file che chiede una persona non fa salire l'uscita a `3`**, come fa su un branch:
qui non c'è un merge da decidere, e la differenza conta solo per chi corregge.

### Che cosa riceve il reviewer

La differenza fra i due estremi, non un commit alla volta: **ciò che un commit aggiunge e un altro toglie non lo vede nessuno**, e resta nella storia. Un
segreto entrato e uscito così si cerca con uno scanner.

| Intervallo | Che cosa succede |
|---|---|
| vuoto, o con commit che si annullano | uscita `4`, il reviewer non si chiama |
| un commit solo, o con merge dentro | la differenza, coi due lati di ogni merge |
| con dentro un force-push, cioè una base che non è più un antenato della testa | uscita `2`: `git merge-base <base> <testa>` dà un punto in comune da cui ripartire. Se non stampa niente non ce n'è: si riparte dal primo commit della storia di adesso |
| dal primo commit del repo | la base è quel commit, e il suo contenuto resta fuori: prima non c'è niente con cui confrontarlo |
| con una testa che non sta su `main`, né qui né su `origin/main` dell'ultimo fetch | uscita `2`: un branch si rivede con `--branch` |
| con file cifrati, o col nome riservato ai segreti (`*.secret.*`, `*.confidential.*`, `secrets.md`, `.mcp.json`) | esclusi dal diff, uscita `3` |
| con una testa più vecchia della cifratura di un file, che lì è ancora in chiaro | uscita `2`, anche se il file non è nel diff: alla testa starebbe in chiaro sul disco, e il reviewer potrebbe aprirlo. Il messaggio nomina i file; si rilegge fino a una testa in cui sono già cifrati. Vale per i file che `main` di adesso dichiara cifrati **con lo stesso nome**: se uno intanto è stato rinominato, il gate non può saperlo, e il testo di allora arriva al reviewer |
| con un submodule aggiunto o spostato, un binario, o un file in Git LFS aggiunto, cambiato o tolto | il reviewer sa che è cambiato e non vede come, uscita `3` |
| con righe di testo che non sono UTF-8 | con `codex` come sopra, uscita `3`; `claude` quelle righe le riceve, salvo in un file che git dà per binario |
| più grande della porzione che entra nel prompt | il resto arriva per path (vedi «Il diff oltre la soglia si consegna, non si tronca»). Se il reviewer non dichiara di aver aperto tutti i file, o ne nomina uno non aperto, uscita `3` |
| in un clone shallow a cui manca la base | uscita `2`, con `git fetch --unshallow origin` |

**Con quali regole giudica: quelle della testa.** `CLAUDE.md`, `.claude/rules/` e le liste degli audit si leggono dal working tree, che sta sulla testa, come per
un branch. Con le regole della base, una modifica che cambia una regola e ci adegua i file uscirebbe tutta sbagliata; con quelle di `main` di adesso, un intervallo
vecchio risponderebbe a regole che allora non c'erano. **Il limite è lo stesso di un branch**: un intervallo che allenta una regola si giudica con la regola
allentata. La modifica alla regola però è nel diff, e il reviewer la legge. La politica del gate (`triage.json`) si legge invece fuori dal repo, come sempre; i cifrati sono quelli che dichiarano la base, la testa o `main` di adesso; e gli hook si confrontano
con quelli del kit **di adesso**: un hook copiato dal kit di allora può risultare diverso, e un rilievo lì vale come un rilievo sul tuo codice. Prima di correggerlo si guarda se la copia va solo aggiornata.

**Un rilievo può essere già stato corretto** da un commit dopo la testa: la riga `-- al commit` dice quanti ce ne sono. Prima di correggere si guarda `main` di adesso.

**Sul clone del kit** il gate si ferma, uscita `2`, se i suoi stessi file sono cambiati fra la testa e il commit aperto: si lancia da un worktree di quel clone fatto apposta, coi tre comandi che il messaggio stampa. Non da un altro clone: lì il gate non
riconosce che il repo in review è il kit, e un difetto in un hook esce `[UPSTREAM]`, che non decide il verdetto.

### Contro chi vale

Vale contro gli **errori di contenuto** che i controlli senza modello non vedono: una pagina che contraddice una decisione, un dato cambiato senza fonte, un
riferimento che si apre e sbaglia nel merito. Restano su `main` finché il giro non passa e qualcuno non unisce la correzione. Non vale contro un **segreto incollato in chiaro**, che
al merge è già sul forge e che una correzione non ritira; né contro **ciò che il reviewer non legge**; né contro **ciò che entra fra un giro e
l'altro**. È quindi un presidio che trova, non uno che impedisce, e non sostituisce né gli hook né i controlli sul forge.

### Quanto costa un giro

Misurato il 2026-12-31 su tre merge veri della storia di questo kit, un giro per provider:

| Diff | File | `codex`, `gpt-6.1-terra` | `claude`, `claude-sonnet-5-6` |
|---|---|---|---|
| 14 KB | 6 | 59.000 token, 38 secondi | $0,71 equivalenti API, 114 secondi |
| 50 KB | 13 | 66.000 token, 51 secondi | $0,81, 132 secondi |
| 97 KB | 21 | 94.000 token, 68 secondi | $1,15, 183 secondi |

Il costo cresce molto meno del diff, perché una parte è fissa: il prompt, le regole del repo, i file che il reviewer apre per controllare. Quindi **un giro su un intervallo lungo costa meno di
tanti giri su intervalli corti**. In quella misura il difetto vero stava nel più grande, e lo ha trovato un provider solo. Si rimisura con un merge del repo che interessa, e
il costo è nella riga che comincia per `reviewer (misurato):`:

```sh
review-gate --range '<merge>^1..<merge>' <repo> | grep '^reviewer (misurato):'
```

## `[UPSTREAM]`: i rilievi su ciò che il repo in review non possiede

Tre popolazioni, con la stessa classe e la stessa azione: i **file** che il kit spedisce byte
per byte, gli **intervalli di righe** dentro un blocco `kit:normativo`, e le **righe di un
documento derivato** uguali al template. A cambiare è come il gate le riconosce — un confronto di
byte con l'albero del kit la prima, i marcatori del file la seconda, un confronto riga per riga con
la storia del template la terza — e un diff può portarne una senza le altre.

### I file: le copie verbatim del kit

Il passo 5 di `templates/org-annex/README.md` fa copiare `hooks/` dentro i repo di un'istanza
e **committarli**, quindi a ogni giro del kit quei file entrano nel diff di una PR, identici
all'originale perché è così che il kit li vuole. La stessa condizione vale per la seconda classe
che il kit spedisce verbatim, gli hook di Claude Code sotto `.claude/hooks/` di un template
(`read-before-write.py`), che `template-check` confronta byte per byte come `hooks/`. Un `[FAIL]` lì non è azionabile da chi lo
riceve: la correzione produrrebbe `DIVERGE` al giro dopo, e «i controlli si copiano identici»
è ciò che il kit prescrive. Prima della `#270` non c'era un ramo per quel caso, e le due
uscite disponibili erano entrambe cattive — tenere la PR aperta finché il kit non corregge,
o mergiare dichiarando un `FAIL` che nessuno poteva risolvere.

Lo stadio A classifica quei file chiedendo a git il **contenuto** e il **tipo** (un link che ha per testo gli stessi byte di uno script non è la sua copia), e sotto `hooks/` anche il bit di esecuzione, dalle due parti — l'albero
del branch in review da un lato, il commit `HEAD` del clone del kit dall'altro — e il reviewer
scrive `[UPSTREAM]` invece di `[FAIL]` per i rilievi che li riguardano. Un `[UPSTREAM]` **non
entra nel verdetto** e prescrive l'unica azione possibile: aprire una issue sul tracker del kit,
non correggere sul branch e non rilanciare.

**Quali cartelle sono verbatim non lo decide il gate**: lo chiede a `template-check
--classi-verbatim`, che stampa le stesse classi che le sue sezioni 6, 7 e 10 confrontano byte per
byte (dal 2026-12-16 anche `.github/workflows/`, il workflow dei controlli sul forge), con le cartelle
del kit dove sta l'originale — la radice per `hooks/`, la cartella di ogni template per
`.claude/hooks/` e per `.github/workflows/`. Una regola sola per chi confronta e per chi giudica: con un elenco
suo il gate aveva lasciato fuori `.claude/hooks/` dal giorno in cui il kit ha cominciato a
spedirla, e un'istanza aggiornata usciva `FAIL` su un file che non poteva correggere (`#588`,
`#969`). Per `.claude/hooks/` gli originali sono uno per template, e una copia vale se è identica
a uno di loro; nel kit un test tiene identiche le copie dello stesso path nei template che lo
spediscono. **Il limite, e va saputo**: il gate non sa di quale template sia l'istanza, quindi un
file che un altro template spedisce, portato identico in un'istanza il cui template non lo spedisce,
esce `[UPSTREAM]` anche se lì `template-check` non lo confronta e l'istanza potrebbe cambiarlo. Succede
per esempio a un tier personale che porta `read-before-write.py` come gli dice il suo README: il
template del tier non lo spedisce, quindi una correzione locale lì non uscirebbe `DIVERGE`, mentre il
gate la tratta come una copia del kit.

**La regola in una riga**: in una cartella verbatim e identico alla copia che il kit ha committato → a
monte; **diverso** → è codice che il repo ha toccato (o una copia rimasta indietro), l'azione è
sua e resta `[FAIL]`. Il verso in cui la regola sbaglia deve essere quello sicuro, e reggerlo ha
chiesto tre scelte, ognuna nata da un caso in cui la prima stesura sbagliava nel verso cattivo:

- **sotto `hooks/` il modo conta quanto il contenuto.** Un branch che fa `chmod -x hooks/pre-commit` lascia il
  blob identico e **spegne tutti i controlli del kit**, perché git salta in silenzio un hook non
  eseguibile. Un confronto sui soli byte lo dichiarava «non codice di questo repo». Sotto
  `.claude/hooks/` invece il bit di esecuzione non fa parte della copia, e il gate confronta i byte e il tipo, file o link:
  `settings.json` registra quegli script come `python3 <path>`, la sezione 7 di `template-check`
  non guarda il bit, e `setup-instance` li scrive senza. Quale delle due regole valga per una
  classe lo dichiara `template-check`, nella stessa riga che la definisce;
- **si chiede all'albero, mai al disco.** Sul disco un symlink viene *dereferenziato*: due
  symlink identici uscivano «diversi», e un file regolare col contenuto dereferenziato usciva
  «identico» a un symlink del kit. E il metro sarebbe stato il *working tree* del clone del kit,
  dove una modifica mai committata faceva declassare contenuto che il kit non ha mai rilasciato
  — cosa che il controllo di provenienza non vede, perché misura solo i file dello strumento;
- **l'appartenenza si chiede per path**, non a un elenco: `git ls-files` cita i path non-ASCII
  mentre il diff li ha in chiaro, e le due grafie non combaciavano mai.

`hooks/pre-commit` rientra nella classe come gli altri — se il contenuto è quello del kit, il
difetto è del kit — ma per lui la **ragione** è più corta di una riga: `template-check` gli dà
un'eccezione apposta (è uno **slot**, il repo può averci unito un controllo suo), quindi lì
«correggerlo produrrebbe `DIVERGE`» non vale. Vale il resto: il testo viene dal kit, e una
correzione locale non lo corregge per nessun'altra istanza.

**Il gate lo dice sotto ogni verdetto**, quando la classe non è vuota, e non è un dettaglio di
presentazione: senza quella riga un `PASS` **sposta** il problema invece di risolverlo. Un
`PASS` su un file spedito dal kit non ha mai significato che quel file fosse pulito — significa
che il gate non lo ha giudicato come codice di quel repo. Chi lo legge come «rivisto e a posto»
legge più di quello che c'è, e prima quella distinzione non era scritta da nessuna parte.

**Due metà, e non si equivalgono.** Deterministica è la **classificazione**, ed è coperta da
test. Il **declassamento** lo fa il reviewer, perché di quale file parli un rilievo lo sa solo
chi lo scrive: è una regola del prompt, e vale quanto il reviewer la rispetta. Un reviewer che
la ignora riemette `[FAIL]`, e l'unica differenza è che il verdetto porta comunque la riga con i
file che non erano suoi.

**Quando il confronto non si può fare, il gate lo dichiara** invece di rispondere «nessuna
copia», e i casi sono sei: le classi non si leggono (python3 assente, o `template-check` che
non risponde), e allora lo dice a ogni giro, perché non sa quali file del diff siano copie; il
clone del kit non è un repo git; `template-check` conosce le classi ma non gli originali (esce
3); il suo `HEAD` non porta nulla nelle cartelle verbatim; il repo in review **è il kit
stesso**, dove gli originali delle copie verbatim sono il codice in review; e — per singolo file — un path che il kit
spedisce ma su cui l'interrogazione non ha concluso, per esempio perché i due repo usano
algoritmi di hash diversi. Si distinguono invece di collassare in un messaggio solo, perché
mandano a cercare cause diverse.

La carve-out sul kit non è teorica: lì il gate si lancia dal branch in review, quindi `HEAD` del
clone del kit **è** il branch e ogni file uscirebbe identico a se stesso, declassando i rilievi
sul lavoro in corso. Ed è agganciata all'identità del **repository**, non a quella della
directory: da un worktree collegato del kit i due path differiscono mentre il repo è lo stesso, e
lì la carve-out non scattava.

Il razionale sta in ADR 0002, addendum del 2026-08-15.

### Gli intervalli: le righe dentro un blocco `kit:normativo`

L'addendum del 2026-08-15 aveva **differito questo caso per nome**: i file di `templates/`
l'istanza li istanzia, quindi non stanno nella classe dei byte identici, ma il testo dentro un
blocco normativo «è nella stessa condizione, perché non può cambiarlo senza uscire dal
template», e «se qualcuno lo incontra va nominato come caso, non dedotto da qui». Lo ha
incontrato un'istanza che stava adottando un giro: due `[FAIL]` veri sul testo del kit, senza
nessuna uscita a valle (`#445`). Le due strade erano entrambe sbagliate — correggere, e uscire
`MANCA BLOCCO` al giro dopo; o non correggere, e rivedere lo stesso `[FAIL]` a ogni giro senza
poter chiudere il blocco.

Lo stadio A legge i marcatori nell'**albero del branch** e passa al reviewer gli intervalli
`<file>:<prima>-<ultima>`, marcatori compresi; un rilievo che ci cade dentro si scrive
`[UPSTREAM]`, con la stessa azione e lo stesso peso sul verdetto dei file.

**La classificazione è per appartenenza al blocco, non per identità col testo del kit**, ed è
la scelta di disegno che la `#445` lasciava aperta. Tre ragioni, in ordine di peso:

- **l'identità byte a byte punirebbe il ritardo di adozione**, che è un ritardo che il kit
  produce per costruzione: un'istanza che non ha ancora assorbito un giro porta il testo del
  kit a una revisione precedente, quindi diverso da `HEAD` del clone, e i rilievi su un testo
  che resta comunque non suo tornerebbero `[FAIL]`. È la direzione peggiore — bloccare chi non
  può agire — cioè esattamente ciò che la classe esiste per non fare;
- **il marcatore è la dichiarazione**: non è un'inferenza del gate, è il file dell'istanza che
  dice «questo testo non è mio», ed è la stessa dichiarazione che `template-check` legge per
  pretenderlo verbatim;
- **non serve il clone del kit**, quindi il riconoscimento dai marcatori non eredita nessuno degli stati in cui il
  confronto delle copie verbatim «non si può fare», né la mappatura file-istanza → file-template.

**Contro chi vale la promessa**, perché non è piena contro tutti. Piena contro il caso per cui
esiste: l'istanza porta il testo del kit e non può correggerlo. Solo **rilevabile** contro
un'istanza che abbia editato *dentro* i marcatori: lì il difetto è suo, e questa
classificazione lo declasserebbe. Non è un buco scoperto, è un buco presidiato altrove —
un testo editato dentro i marcatori è ciò che `template-check` segnala come divergenza, salvo
una modifica dei soli spazi, che non confronta, o della sola grafia di accenti e apostrofi, che
esce `FORMA?` e non conta. La divergenza è uscita 1 e due righe: `MANCA BLOCCO`, il blocco del
template che non si ritrova più, e `RESIDUO`, il blocco editato nel file dell'istanza, accanto al
quale lo strumento stampa il rimedio (toglierlo se viene dal kit, togliere i marcatori se il
testo è dell'istanza). Lette insieme dicono di rimettere il blocco del kit, che è il rimedio che
un `[UPSTREAM]` non avrebbe dato. Spostare qui quel controllo lo duplicherebbe nel posto sbagliato.

**Quando il gate non può ricavare gli intervalli lo dichiara**, invece di rispondere «nessuno»,
e i casi sono quattro: il repo in review **è il kit stesso**, dove i blocchi di `templates/` sono
l'originale (stessa carve-out di `hooks/`, e senza di essa un blocco del kit che corregge un
testo normativo vedrebbe declassati i rilievi sul proprio lavoro); un file da cui non si ricava nessuna
coppia di marcatori — sbilanciati, oppure soltanto **nominati** in prosa o dentro una stringa —
e da cui quindi qui non si indovina nessun intervallo (nei file che `template-check` confronta
quelle forme le rifiuta lui con uscita 2, ma in questo secchio finisce soprattutto chi i
marcatori li cita, e su quelli quello strumento non si pronuncia); un file **cifrato**, dichiarato o riconosciuto dai byte di
git-crypt, in cui un marcatore non si potrebbe vedere; e un path che il diff porta ma che **l'albero non rende**, che non è un file
senza blocchi ma una lettura che non ha concluso. Un submodule ha un avviso suo.

**Il marcatore citato è il limite dichiarato di questo riconoscimento.** Il parser legge i marcatori così
come sono, con la stessa lettura che ne fa `template-check`: un marcatore **citato** come esempio
— dentro un blocco di codice, in una guida che spiega la convenzione — è indistinguibile da uno
vero, quindi le righe fra due marcatori citati compaiono fra gli intervalli. Nei file che
`template-check` confronta la citazione è già vietata da una regola e presidiata da un test; fuori
di lì resta possibile, e il rimedio è nel prompt, che dice al reviewer di non declassare un
rilievo che cada dentro un esempio. Insegnare i fence a un parser solo dei due sarebbe peggio del
limite: due letture diverse degli stessi marcatori, e nessuno strumento che lo segnali. Se e
quando i due debbano impararli insieme è la `#448`.

**Le due metà non si equivalgono**, come per i file: deterministica è la classificazione, ed è
coperta da test — fra cui uno che confronta il parser del gate con quello di `template-check`
su **cosa selezionano** nei template veri, perché due letture diverse degli stessi marcatori
non le segnalerebbe nessuno. Il declassamento resta una regola del prompt.

Il razionale sta in ADR 0002, addendum «Il testo dentro un blocco `kit:normativo` è a monte» del
2026-08-25 — quella data ne porta due, e il nome è ciò che li distingue.

### I documenti derivati: le righe uguali al template

Il kit consegna interi alcuni markdown che l'istanza rigenera invece di correggere, `onboarding.md` e
`clone-update.md` nell'umbrella del profilo rigoroso. Fuori dai blocchi marcati una riga identica al
template usciva `[FAIL]`, e l'istanza non aveva nessuna correzione da fare. Un marcatore attorno
all'intero documento non si può mettere: dentro ci sono righe che l'istanza riempie.

**L'appartenenza la dice il confronto.** `template-check --documenti-derivati` dice quali siano quei
documenti: i markdown di un template che in fondo portano `Versione **<data>**`, gli stessi di cui
confronta la versione. `template-check --righe-del-template <documento>` dice quali righe della copia
vengono dal template. Il gate passa al reviewer quegli intervalli, che valgono come quelli dei blocchi,
e accanto l'elenco delle altre righe, quelle dell'istanza: con i soli intervalli un reviewer ogni tanto
dava per fuori una riga che c'era dentro.

- **Il metro è la revisione che la copia dichiara in fondo**, cercata nella storia del clone del kit,
  e non il testo di oggi: un'istanza indietro porta comunque testo del kit. Nemmeno una revisione
  qualunque va bene: una riga che il kit ha già corretto, e che una fusione ha lasciato vecchia sotto
  una versione nuova, è un difetto dell'istanza, che ha qualcosa da fare.
- **Nel dubbio una riga è dell'istanza.** Un tratto vale se ha almeno tre righe di testo che nei due
  file compaiono una volta sola, e comincia e finisce su una di quelle: una riga vuota o un comando
  ripetuto si allineano anche in mezzo a testo altrui. Una riga con un segnaposto da riempire, come
  `<org>`, resta dell'istanza anche se è identica al template. Dove l'istanza ha tolto righe, o le ha
  sostituite con testo suo, restano sue anche quella prima e quella dopo. Riempire un segnaposto non è
  sostituire, se attorno il testo del kit c'è ancora tutto: allora le righe accanto restano del kit.
- **I blocchi marcati seguono la regola di sopra**, anche in questi documenti: una riga cambiata dentro i
  marcatori esce `[UPSTREAM]`, e a segnalarla è `template-check`.

**Contro chi vale.** Di chi è una riga lo dice il confronto, e sono gli intervalli che il gate stampa;
il marcatore lo scrive il reviewer, che come per i blocchi può sbagliarlo. Se la causa è altrove nel
documento non c'è nessun confronto che lo verifichi: una riga aggiunta che ne contraddice una del kit è
un difetto dell'istanza, e che resti `[FAIL]` è una regola del prompt. **Nessuna** garanzia contro chi
cambia la versione in fondo al documento per far combaciare un testo vecchio: il gate crede a quella
riga, e sono le righe di un documento che il kit ha davvero spedito.

**Restano `[FAIL]`** anche alcune righe il cui difetto è del kit: quelle in cui l'istanziazione ha
riempito un segnaposto, col paragrafo che ha mandato a capo di nuovo; le righe accanto a una riga tolta
o sostituita; le poche righe del kit rimaste isolate fra quelle dell'istanza, che non fanno un tratto;
e un documento rinominato, che per nome non si trova più.

**Quando il confronto non si può fare il gate lo dichiara con la causa**, e i rilievi fuori dai blocchi
restano `[FAIL]`:

- la copia non ha la riga della versione come la scrive il template, o ne dichiara una che la storia del
  kit non ha, o ne nomina più di una: due, e non si sa quale sia quella del template;
- il clone del kit è **troncato**, com'è quello che Claude Code tiene per un plugin, e allora manca solo a
  un'istanza indietro: `git fetch --unshallow` nel clone del kit lo completa;
- la copia del kit non è un clone git, o git si rifiuta di leggerlo perché è di un altro utente;
- il documento è cifrato, o nell'albero non è un file regolare, o i suoi fine riga sono CRLF;
- `python3` manca, o `template-check` non risponde.

Nel kit stesso la classe non si applica, come per le altre due.

Il razionale sta in ADR 0002, addendum del 2027-01-01.

## Quanto costa un diff: la politica a tre livelli

Il **livello** dice quanto costa a un diff arrivare al merge, ed è l'unica parte del gate che cambia
da un'istanza all'altra. Il merge resta di una persona se un file è tier human, come prima, e
anche se il livello è 2 o 3. Lo stadio A mette ogni file in una classe — `dominio`,
`curato`, `harness`, `cancellazione`, che sono le ragioni stampate accanto al tier — e la politica
assegna un livello a ogni classe:

- **1**: un revisore, e con `--merge` il gate mergia da sé;
- **2**: un revisore, poi il merge di una persona;
- **3**: due revisori — il rigiro con l'altro provider sullo stesso commit, che sta dentro il
  tetto — poi il merge di una persona.

Un file dello strato curato che porta un blocco `kit:normativo` costa quanto l'harness, se
l'harness costa di più, e lo stesso vale per un file cancellato che lo portava: il blocco si cerca
sul branch e sulla base del diff, quindi toglierlo, romperlo o cancellare il file non costa meno
che modificarlo. Costa quanto l'harness anche **cancellare** un file di harness, di configurazione o
cifrato, perché togliere una regola non deve costare meno che cambiarla, e ogni file che alla base del
diff era cifrato, anche dentro i domini di scrittura e anche se il branch ne ha tolto la dichiarazione. E un
`.gitattributes` in qualunque cartella è harness, non solo quello di radice: decide che cosa si cifra lì sotto, anche per i file
che arriveranno dopo, quindi costa così anche quando il diff ne tocca i soli fine riga. Sono harness in qualunque cartella anche i
file che Claude Code e Codex caricano da lì: `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `AGENTS.override.md`, `.claude/`, `.agents/`, `.codex/`
e `.mcp.json`, con maiuscole o minuscole. Un `_raw/CLAUDE.md` arriva a chi legge un originale di `_raw/`, quindi lo unisce una persona; il
prezzo è che la chiede anche un originale depositato che si chiama davvero così. Il gate guarda il nome del file: non
conosce i nomi di altri agenti, e un file dei domini che uno già su `main` importa con `@`, o raggiunge con un link, resta un file dei domini. Se
git non rende il file com'era alla base, il gate non lo legge come «nessun blocco»: vale il livello
dell'harness, anche nei domini, e la riga `deciso da` dice `non letto alla base`. **Un submodule**, cioè il puntatore a un commit di un altro
repository, vale come l'harness in ogni strato, domini compresi, quando il branch lo aggiunge, lo sposta, lo toglie o lo scambia con un file: la ragione è `submodule`. Il
diff ne porta il solo identificativo del commit, quindi il reviewer non ne vede un file, e, se il branch lo porta, un `WARN` lo nomina. Le altre ragioni che quella riga scrive accanto alla classe
sono `blocco normativo` (il file ne porta uno), `blocco normativo alla base` (lo portava prima del branch, anche con un altro nome), `marcatori sbilanciati`
e `marcatori sbilanciati alla base`, `non letto sul branch` e `cifrato`; per un file cancellato anche il motivo per cui conta come harness (`nome da segreto`, o harness e meta). Due marcatori citati sulla stessa riga contano come un
blocco, e un file con marcatori sbilanciati o solo nominati vale come se ne portasse uno: lo
scarto va verso la severità. In un file cifrato il gate non cerca blocchi, e lo dice in una riga; se sul branch i byte sono di
git-crypt ma nessun `.gitattributes` lo dichiara, costa quanto l'harness in ogni strato, anche nei domini: del contenuto nessuno ha visto niente. Le altre classi per un blocco non salgono: un file dei domini di
scrittura che cita i marcatori resta mergiabile dal gate.

Il diff prende il livello più alto fra i suoi file. Il gate stampa la politica che sta usando,
con la fonte e, per ogni classe, se il livello è dichiarato o di default; poi il livello del diff
e i file che lo decidono; e sotto l'esito di un `PASS` che chiede una persona, che cosa resta da
fare a quel livello. Il livello si sa **prima** del primo giro: dipende dalle classi dei file
toccati, dai blocchi normativi che portano e dalla politica, quindi chi dichiara il tetto lo
ricava da lì, e nel dubbio, o se una correzione può toccare un blocco, dichiara quello del
livello 3.

**La politica si legge da `triage.json`**, la chiave `gate` della voce `repos[]` il cui `path` indica
il repo in review. Il file si cerca nella cartella sopra la radice del repo, e se lì non c'è nella
prima cartella più in alto che ne ha uno; oppure al path in `REVIEW_GATE_MANIFEST`, che se è
relativo si legge dalla cartella da cui lanci il gate. La voce si riconosce così, in quest'ordine:

1. il `path`, letto a partire dalla cartella del manifest, porta alla cartella del repo: `kb`, `kb/`,
   `./kb` e, per un tier a due livelli, `area/kb`;
2. solo col manifest passato con la variabile, perché il clone può stare altrove: il `path` è il nome
   della cartella del repo, o finisce con quel nome. Vale anche se la voce è di un altro repo con lo stesso
   nome: il gate non ha modo di distinguerli.

Se la regola trova più voci e una dichiara `gate` (`kb` e `area/kb` da un clone altrove), il gate esce `2`:
quale politica valga non si decide. Lì serve un manifest a parte, con la sola voce di quel repo.

Se nessuna voce giusta dichiara `gate`, una che lo dichiara e il cui `path` indicherebbe il repo solo cambiando maiuscole, spazi alle
estremità o la forma di un accento, fa uscire `2`: il gate non indovina, e col default un `dominio` alzato
a 3 tornerebbe a 1. Non conta se quel `path` è la cartella di un altro repo che esiste; con la variabile, solo quando un'altra voce indica questo. Un
`triage.json` che sta in un altro working tree dello stesso repo si salta: da un worktree aperto dentro il
clone è quello del clone, che può stare sul branch in review. La ricerca sale fino alla radice del
filesystem: se una cartella più in alto la scrive anche altra gente, un `triage.json` messo lì sceglie il
livello, mai sotto la persona fuori da `dominio`. Uno accanto al repo, o la variabile, la ferma prima. La forma e
i rifiuti stanno in `triage/references/manifest.md`, che è il documento da cui un'istanza impara
le chiavi del manifest. Senza manifest vale il **default del kit**: `dominio` 1, tutto il resto
3, con cui il gate esce come prima che la politica esistesse. Senza manifest il gate non chiede
nemmeno `python3`; con un manifest da leggere sì, e se manca lo dice ed esce `2`.

Due cose che la politica non può fare: assegnare il livello 1 a una classe diversa da `dominio`,
perché il livello 1 dice che il gate mergia da sé, e fuori dai domini non lo fa: lì la persona la
tiene il tier; e ricadere sul default quando è scritta male: una
politica o un manifest che il gate rifiuta fanno uscire `2` prima della review, col motivo.

**Contro chi vale.** Un manifest **dentro** il repo in review, o in un altro suo worktree, si rifiuta, anche passato con la
variabile o raggiunto da un link, perché lo scriverebbe il branch che si sta rivedendo, e chi legge il manifest gira da una
cartella neutra, non dalla radice del repo in review. Il manifest si legge dal disco, non da un commit: vale la
copia che sta lì in quel momento, rivista o no. Per un
branch scritto da qualcuno di cui non ti fidi la regola viene prima della politica: si legge come differenza
(«Uso»). Non è piena contro **chi lancia il gate**: senza la variabile, la politica si trova solo dal
clone che sta nell'umbrella al posto che la voce dichiara. Da un clone altrove o da un worktree, se
nessuna voce ne dichiara il posto, il gate usa il default, e la variabile non sempre basta: lì la voce si riconosce dal nome della
cartella del repo in review, quindi `REVIEW_GATE_MANIFEST` col `triage.json` dell'umbrella basta
solo se quella cartella ha lo stesso nome del clone nell'umbrella. Per un worktree o un clone in
una cartella con un altro nome serve un secondo file nello stesso formato, fuori dal repo in
review, con la voce di quel repo e `path` uguale al nome della cartella: è la forma del passo 7 di
`docs/adoption.md`, che ne dice il prezzo: la voce vive in due file che nessuno strumento confronta, e una
chiave `gate` cambiata in uno solo resta vecchia nell'altro, mentre la riga della politica continua a dire
che viene dal manifest. Per un clone nell'umbrella con un altro nome, se quello della voce è libero, è più
semplice rinominare la cartella. Da un worktree c'è una strada che non chiede nessun file: lanciare il gate sul
clone che sta nell'umbrella, che vede lo stesso branch, passandolo come argomento:
`scripts/review-gate --branch <branch> <clone nell'umbrella>`. L'umbrella stesso ha un limite in più: il gate cerca dalla cartella sopra di
lui in su, dove il suo `triage.json` non sta, e passato con la variabile lo rifiuterebbe perché sta
dentro il repo in review, quindi la sua politica può venire solo da un manifest esterno, passato con
la variabile o messo più in alto, con una voce il cui `path` porta all'umbrella: `.` non combacia. Quando il gate ricade
sul default lo stampa nella riga della politica, `-- politica del gate: default del kit: …`, che
dice anche perché, e che un `dominio` alzato nella politica dell'istanza lì non vale. Quella riga è il solo segnale, e va letta. Quando invece rifiuta il manifest,
come col `triage.json` dell'umbrella passato con la variabile, la riga non esce: il gate esce `2`
prima della review, con ``review-gate: politica del gate non valida: …`` su stderr. Sul clone del kit, che di `triage.json` non ne
ha, il livello è il default finché in una cartella sopra non ce n'è uno con una voce il cui `path`
indica il clone e che dichiara `gate`, o finché `REVIEW_GATE_MANIFEST` non indica
un manifest fuori dal clone con quella voce.

## Merge quando il gate non mergia da sé

```sh
git switch --no-overwrite-ignore main
git merge --no-ff <branch> -m "merge <branch>: <cosa> (gate PASS <provider>, <n> giri su tetto <m>)"
REVIEW_GATE_OK=1 git push
```

`<provider>` è chi ha dato i `PASS` che chiudono, col `+` se sono due (`codex+claude`), e si copia dalla riga `== ESITO` di quei giri: ciò
che si credeva di aver lanciato può non essere ciò che è girato.

Se git rifiuta di aprire `main` e nomina un file che `git status` non mostra, sta solo sul tuo disco: spostalo fuori dal repo. Il `git merge`
invece non si ferma: un file ignorato che sta dove il branch ne porta uno, o dove git sposta un file nuovo perché l'altro lato ne ha rinominato la
cartella, si perde senza un avviso. Prima copialo fuori dal repo.

Dove gli hook del kit sono attivi, quel `git merge` passa dai controlli del commit, a differenza di quello che il gate fa da
sé. Se si ferma, `main` è rimasto com'era e il `git push` non porta niente: vale la voce «L'unione si e' fermata qui» di
`docs/troubleshooting.md`.

Se l'esito del gate porta la riga `review-gate: ATTENZIONE, <branch> si e' mosso durante la
review`, al posto di `<branch>` si mergia lo sha che quella riga nomina, o si rilancia il gate: la
punta di adesso contiene commit che nessuno ha rivisto.

`--merge` mergia da solo **solo** se tutto il diff è tier auto, il verdetto è PASS e il livello
del diff è 1. Ogni diff
che esce dai domini di scrittura degli agenti resta all'owner — harness, credenziali, file
cifrati e lo **strato curato**: è la regola, non una limitazione dello script. E resta
all'owner anche una **cancellazione dentro** i domini, che non ne esce ma è tier human lo
stesso: `_raw/` è append-only per natura, quindi lì una cancellazione è un'anomalia. E resta all'owner un
submodule, ovunque stia: del suo contenuto il reviewer non ha visto niente.

**Il merge si fa nel working tree da cui il gate parte**, aprendoci `main`, e git rifiuta di aprire
un branch che un altro worktree tiene aperto. Lanciato con `--merge` da un worktree collegato
mentre `main` è aperto nel clone, cioè quasi sempre, il gate si ferma **prima della review** con
uscita 2, ma solo quando il merge ci sarebbe davvero (diff tier auto, livello 1): un diff che
finisce in uscita 3 si rivede come prima. Il merge non lo fa nell'altro worktree al posto suo,
perché il gate non scrive in un working tree su cui non è stato lanciato: lanciato lì, ne controlla
anche che sia pulito, e chi lo lancia sa se ci sta lavorando qualcuno. Si lancia sul worktree che
ha `main` aperto, quello che dice `git worktree list` (se lo segna «prunable» la sua cartella non c'è
più, e `git worktree prune` lo toglie):

```sh
review-gate --branch <branch> --merge <worktree con main aperto>
```

Il controllo non vede un worktree fermo a metà di un rebase o di un bisect su `main`, che
`git worktree list` mostra staccato: lì la review si fa, e il rifiuto arriva allo stadio C.

**Il merge porta in `main` il commit che il reviewer ha visto, o non si fa.** Il gate fissa lo sha
della punta del branch e quello di `main` prima di classificare il diff: su quegli sha calcola il
diff e fa la review, e mergia lo sha rivisto del branch nel `main` di adesso, alle condizioni qui
sotto. Con
`--merge` il merge non si fa, uscita 2 con una riga `review-gate: verdetto PASS, ma …` e la riga
d'esito `== ESITO: MERGE NON FATTO (review PASS): …`, in cinque casi:

- il branch si è mosso o è stato riscritto durante la review (un commit da un worktree collegato,
  un amend, un fetch che aggiorna un branch solo remoto): `<branch> si e' mosso durante la review`;
- sono comparsi commit sull'HEAD staccato della review, che il gate salva su `gate-rescue-*`:
  `commit nuovi sull'HEAD staccato durante la review`;
- l'HEAD del working tree in review si è mosso senza lasciare commit nuovi sull'HEAD finale (uno
  switch, un checkout, commit fatti e poi lasciati anche tornando sullo sha rivisto, che il gate
  legge nelle voci del reflog di HEAD nate dopo lo stacco, contate e riconosciute dal loro timestamp): `l'HEAD
  del working tree in review si e' mosso durante la review`. Se
  il reflog di HEAD di quel working tree è spento, il gate lo dice con una riga `-- reflog di HEAD
  spento …` e vede solo l'HEAD finale: un commit fatto e poi lasciato lì non lo salva. Chi cancella apposta
  quelle voci durante la review (`git reflog expire`) ottiene lo stesso, senza la riga;
- `main` si è mosso **e** il punto da cui il branch se ne stacca è cambiato (`main` ha preso commit
  del branch, o è stato riscritto): `main si e' mosso durante la review e il diff non e' piu' quello
  rivisto`. Il reviewer vede `main...<branch>`, il diff da quel punto: se `main` va avanti con
  commit che il remote ha già (un fetch) il diff che entra è lo stesso, e il merge si fa, come per
  un `main` andato avanti prima del giro. Rifiutare anche lì farebbe rivedere lo stesso diff
  identico, e su un'istanza dove `main` si muove spesso il merge potrebbe non arrivare mai;
- `main` ha commit che il remote non ha, cioè che la destinazione del suo push (`main@{push}`) non contiene: `main ha commit che il remote non ha`. Il push
  del gate porta `REVIEW_GATE_OK=1`, cioè scavalca il guard pre-push di `main`, e li spingerebbe
  sul remote sotto questo `PASS` senza che nessuno li abbia rivisti, anche un commit su `main`
  fatto da un hook, o un branch non rivisto già spinto con un altro nome e portato in `main` in
  locale. Il confronto è col ref di tracciamento di `main@{push}`, che aggiorna il fetch: con un
  `pushurl` che punta a un repository diverso da quello del fetch, il gate non sa che cosa il
  repository di push abbia davvero, e lì il controllo non vale. Lo stesso controllo il gate lo fa
  prima della review, e lì si ferma anche se
  `main@{push}` non risolve (niente upstream, o il suo ref remoto sparito): non sa che cosa il push
  porterebbe. Il merge del gate gira senza hook (un `post-merge` dell'istanza non parte: poteva
  committare sopra il merge, o cambiarne il contenuto con un amend), mentre il push li tiene, per il
  guard pre-push. Dopo il merge, prima del push, il gate controlla anche che `main` sia il merge che
  ha fatto, con per genitori `main` di prima e lo sha rivisto: se qualcosa lo ha mosso da fuori esce
  `MERGE NON FATTO (review PASS): main e' cambiato dopo il merge, niente e' stato spinto`. Vede un
  `main` con altri genitori, non un commit sostituito con gli stessi genitori e un altro contenuto:
  contro un processo che riscrive `main` fra il merge e il push il gate non è un presidio, perché
  il push spinge il ref e non uno sha. Né lo è contro chi durante la review riscrive la configurazione di
  git (`remote.origin.push`, `pushurl`): dove arriva il push lo decide lei. Le sostituzioni di `git replace`
  invece il gate non le segue, né nel diff né nel merge.

Se il branch si muove dopo i controlli e il merge riesce, in `main` entra lo sha rivisto e l'esito
lo dice con una riga `review-gate: ATTENZIONE, <branch> si e' mosso dopo i controlli del gate`.
Il gate rimette il working tree dov'era e si rilancia con gli stessi argomenti, salvo il quinto caso:
lì prima i commit di `main` vanno su un branch da rivedere e `main` torna dove sta sul remote, o il
rilancio si ferma di nuovo prima della review. Fra mergiare lo
sha rivisto ignorando il branch mosso e rifiutare, rifiuta perché dopo un amend e un force push
quello sha è la versione che chi lavora sul branch ha ritirato, e il giro in più è la review che ai
commit nuovi manca. **Lo vede solo se il movimento arriva nel ref che il gate legge**: il branch
locale se c'è (anche se lo ha creato un worktree durante la review), altrimenti quello di `origin`
com'era all'ultimo fetch. Un push sul remote
che nessun fetch ha portato qui non ferma il merge, che porta lo sha rivisto; il gate lo dice sotto
l'esito, con la nota qui sotto. Prima il merge
prendeva il branch com'era **dopo** la review, e quello che vi era stato spinto nel frattempo
entrava in `main` sotto un `PASS` che non l'aveva visto.

Con `--merge`, e un diff che il gate mergerebbe da sé (tier auto, livello 1), si ferma **prima
della review** anche in quattro casi in cui il merge non potrebbe chiudersi bene: `main` con commit che
il remote non ha (qui sopra), `MAIN_BRANCH` che non è un branch locale (un'espressione come `<merge>^1`
va bene per un giro di sola review, ma lo stadio C deve aprire `main`), e un working tree su HEAD
staccato con commit che nessun branch, remote o tag contiene, che dopo il merge resterebbero nel solo reflog.
Il quarto: `main` locale **indietro** rispetto al remote, se ciò che gli manca non lo porta già il branch.
Il push verrebbe respinto a review pagata; il gate stampa il comando che aggiorna `main`. Se il push va a un
indirizzo diverso da quello del fetch il gate non lo sa, e prosegue.

**Quando il merge non lo fa il gate** (uscita 3, un `PASS` senza `--merge`, e anche un `FAIL`) e il
branch si è mosso durante la review, l'esito porta la riga `review-gate: ATTENZIONE, <branch> si e' mosso durante la
review. Il verdetto vale per <sha>, …`: chi mergia mergia quello sha, o rilancia il gate.

**E se si è mosso il branch spinto**, il gate lo chiede al remote una volta sola, a review finita, e lo
scrive sotto l'esito, con ogni verdetto: `review-gate: ATTENZIONE, origin/<branch> adesso e' <sha>, con
commit che questo giro non ha rivisto …`, o che il branch sul remote non c'è più. È una nota: il codice
di uscita non cambia, quindi **chi in una catena legge solo il codice non la vede**, e prima di unire la
PR dal forge confronta la punta del branch con lo sha della riga `-- commit rivisto`. Se a fine giro il
remote non risponde la nota dice che il gate non lo sa; se non rispondeva già all'avvio il gate non lo
richiede, e lo dice la riga `-- commit rivisto`. Un branch spinto rimasto indietro, o uguale, non
dà nessuna nota, perché ciò che è stato rivisto lo contiene. Un push che arriva dopo quella domanda non
lo vede nessuno.

Se uno dei tre passi del merge fallisce dopo un `PASS`, il gate esce 2 con una riga che comincia
per `review-gate: verdetto PASS`:

- **switch** (`main` aperto altrove nel frattempo, o fermo in un rebase o un bisect) o **merge in
  conflitto**: la riga d'esito è `== ESITO: MERGE NON FATTO (review PASS): …`. Il merge non c'è:
  il gate lo annulla e rimette il working tree sul branch di partenza; se una delle due cose non
  riesce lo dice (merge ancora a metà, working tree rimasto altrove). Se a non riuscire è stato lo
  switch, i commit comparsi durante la review li salva prima su `gate-rescue-*`;
- **push uscito con errore**: la riga d'esito è `== ESITO: MERGE INCERTO (review PASS): …`. Il merge
  c'è in locale e il working tree resta su `main`, come dopo un merge riuscito. Il gate non dice se
  sul remote sia arrivato, perché un push può uscire con errore dopo che il server l'ha accettato e
  la sua destinazione la decide la configurazione di git: si guarda dove si spinge. Se non è
  arrivato, **prima di rilanciare** si riporta `main` dov'era, col comando che il gate stampa
  (`git reset --keep <sha>`, con davanti la condizione di stare su `main` e che l'HEAD sia il merge del gate): un merge lasciato su `main` farebbe calcolare al giro dopo il diff
  contro un `main` che contiene già il branch. Se `main` sul remote è andato avanti, poi si aggiorna
  anche `main`: col solo reset il push verrebbe respinto di nuovo.

Tolta la causa, il gate si rilancia. `main` aggiornato va portato **nel branch** solo se il merge va in
conflitto, perché come si risolve nessuno l'ha rivisto; se `main` è soltanto andato avanti il diff da
rivedere resta lo stesso, come per un `main` mosso durante la review. Il push del gate porta già `REVIEW_GATE_OK=1`,
quindi la causa di un push respinto non è il guard su `main`. Prima usciva con il codice di git:
128, senza riga d'esito e col worktree su HEAD staccato, oppure 1, cioè l'uscita di un `FAIL`.

**Chi smette di leggere l'output non ferma il gate.** Con `review-gate --merge … | grep -m1 '^VERDICT'` chi legge esce al verdetto,
e il gate va avanti: unisce, se glielo si era chiesto, e il codice di uscita è quello vero (in bash, `${PIPESTATUS[0]}`). Se stderr è
ancora letto, ci scrive che l'output non lo leggeva più nessuno, e la riga d'esito. Con `2>&1` prima della pipe non resta dove scriverlo:
valgono il codice di uscita e lo stato del repo. Chi vuole fermarlo lo interrompe, come qui sotto. Un output che non si può più
scrivere per un'altra ragione (disco pieno) invece lo ferma con uscita 2, salvo che l'esito sia già deciso: allora il codice resta quello
dell'esito. Le due cose si distinguono dal segnale che la pipe manda: dove chi lancia il gate lo ha già spento (`SIGPIPE` ignorato, come
fa di default un servizio systemd), un errore su una pipe vale sempre come chi ha smesso di leggere.

L'output del push e del suo hook `pre-push` esce su stderr, e se stderr non è un terminale esce tutto insieme a push finito.

**Se il gate viene interrotto** (un `kill`, la chiusura del terminale) ferma il reviewer e il push prima di
uscire, di norma col codice del segnale (143 per un `SIGTERM`), mai con 1, che è un `FAIL`; rimette il working tree dov'era e toglie il lock, e se restano file modificati, per un cambio di branch fermato a metà, lo dice; se il merge in
`main` c'è già, resta su `main`. Un segnale al solo gate aspetta che finisca il comando in corso, git o un audit; durante il `git merge` aspetta il merge, poi stampa l'esito.
Se con `--merge` era già passato al merge, stampa anche la riga d'esito: `MERGE NON FATTO (review PASS): interrotto …`,
o `MERGE INCERTO (review PASS): … push interrotto` (o `push non partito`) se il merge in `main` c'è già, e lì vale il rimedio
qui sopra, salvo che intanto qualcuno abbia mosso `main`: allora il gate dice di guardare chi, e non dà il comando. Un `kill -9` non gli lascia dire niente: durante la review restano il lock e forse il reviewer, dopo il merge
resta il merge, solo qui, e forse il push ancora in corso. In quel caso il rilancio con `--branch <branch>` risponde `diff vuoto`, uscita 4, con sotto `review-gate: ATTENZIONE,
<branch> e' gia' in main, ma solo qui` e il comando che riporta `main` dov'era, se la punta di `main` è un merge
fatto dal gate;
senza `--branch`, e se nessun altro branch è avanti, dice quanti commit di `main` il remote non ha.
Se la destinazione del push di `main` non si risolve più, quell'avviso non esce: guarda sul remote.

**Il tier non guarda se il file è nuovo, guarda dove sta.** Fino al 2026-08-10 un file
*aggiunto* che non fosse harness, meta, cifrato o una cancellazione finiva in tier auto come
«nuovo, strato curato»: veniva da ADR 0002 D4, ed è emendato lì con un addendum datato. Una
credenziale nuova era già tier human, e lo era anche prima: a passare era ciò che restava fuori
da quelle liste. Ci passavano un eseguibile nuovo, un ADR
nuovo, l'entrypoint di una skill, un documento curato nuovo — e ogni volta il merge umano è
scattato lo stesso, ma perché nel diff viaggiava anche un file tier-human, non per la
classificazione. Lo stesso file **da solo** usciva 0. La direzione dell'errore era quella
cattiva: una modifica di due righe a un documento curato chiedeva l'umano, un documento nuovo
intero no.

`_raw/` è riconosciuto come **segmento di path**, non solo alla radice: ADR 0001 D3 colloca
gli originali area-bound in `<area>/_raw/`, quindi un ingest per-area resta tier auto com'era.
Il riconoscimento è più largo del caso che lo motiva, e conviene saperlo: vale a **qualunque
profondità e sotto qualunque genitore**, non solo sotto un nome di area, quindi una directory
chiamata `_raw` apre il tier auto ovunque la si metta. Non combacia però per sottostringa —
`foo_raw/` e un file chiamato `_raw` restano fuori. L'overlay non si generalizza allo stesso
modo e sta a tier-root, perché ADR 0001 D2 vuole una entity page per tier e non una per area.

**Un rename si giudica sui due estremi, e vince il peggiore.** `git diff --name-status` scrive
uno spostamento su tre campi (`R100 <sorgente> <destinazione>`), e il gate leggeva solo la
sorgente: un `git mv _raw/estratto.md adr/0009-scelta.md` risultava tier auto — «viene da un
dominio di scrittura» — e con `--merge` finiva su `main` senza che nessuno lo leggesse, mentre
la destinazione non compariva in nessuno dei due elenchi. Adesso è tier auto solo se **entrambi**
gli estremi stanno nei domini di scrittura, e la riga stampata li porta tutti e due
(`R100  <sorgente> -> <destinazione>`). La ragione è che un rename cambia due posti: per il posto
in cui il file arriva è indistinguibile da una scrittura nuova là dentro. Uno spostamento
**interno** ai domini resta auto, ed è la riorganizzazione che un agente fa di mestiere. Se due righe sono uno
spostamento non lo decidono `diff.renames` e `diff.renameLimit` di chi lancia: spenti o bassi, lo stesso
spostamento usciva come una cancellazione più un file nuovo. Il limite è fisso a 1000, il default di git. Un
submodule compare sempre, anche con `ignore = all`. Se git non riconosce lo spostamento perché il file è
stato anche riscritto, le due righe restano due, e la cancellazione si giudica come tale.

Dentro i domini di scrittura il gate non guarda cosa contiene il file, quindi un eseguibile
depositato in `_raw/` resta tier auto. È voluto: `_raw/` riceve materiale esterno per
mestiere, ingerire un sorgente è un caso legittimo, e un criterio sul bit di esecuzione
costerebbe lì una classe di falsi positivi. Resta il reviewer, che quel file lo legge se è testo; di un binario sa solo che c'è.

## Il diff che arriva al reviewer è quello del commit

La configurazione di git di chi lancia può cambiare che cosa stampa `git diff`: `diff.external`, un driver con `command` o `textconv` in un
attributo, `color.ui = always`, le opzioni sul contesto, sull'algoritmo, sui prefissi, sugli spostamenti, e le variabili `GIT_EXTERNAL_DIFF` e
`GIT_DIFF_OPTS`. Il gate non le segue: chiede il diff con i valori di default di git, uguale su ogni macchina. Le quattro variabili che cambiano il
senso dei path le toglie: con una, `GIT_LITERAL_PATHSPECS`, i file cifrati non restavano fuori dal diff. Di chi lancia
restano gli attributi: un driver può cambiare la parola che git mette dopo `@@`, e quali file git tratta come binari lo dice il paragrafo qui sotto.

**Un file di testo che un attributo fa passare per binario arriva lo stesso.** Con `-diff`, con `binary` o con un driver `binary = true`, git scrive
«Binary files differ» e nessuna riga. Il gate guarda i byte: se non c'è un byte nullo fra i primi 8000 ed è UTF-8, le sue righe vanno in coda al diff, e
una riga dell'output lo nomina. Quindi un lockfile tenuto fuori dai diff con `-diff` il reviewer lo legge. Se non è UTF-8 non parte, e
un `WARN` lo nomina: lo legge una persona, anche se il gate l'ha già unito. Di un file con un byte nullo, prima o dopo la modifica, cioè un'immagine ma anche una nota
salvata in UTF-16, il reviewer sa solo che è cambiato: una riga dell'output lo nomina. Dentro i domini di scrittura quel file **lo unisce il gate**, senza che
nessuno ne abbia visto il contenuto: è voluto, perché un binario nuovo lo ferma il pre-commit, nei repo che hanno `.kit-archives` e sui cloni con gli hook attivi, e non il gate. Un file cifrato resta escluso, qualunque attributo abbia. Se git non finisce di dare il diff il gate esce 2, prima della review.

**Un file di testo che non è in UTF-8 dipende da chi rivede.** `codex` rifiuta un prompt con un solo byte fuori posto, e fino al 2026-12-30 il gate usciva 2 a
ogni rilancio senza dire quale file. Adesso, con `codex`, un file che ha righe così nel diff ne resta fuori con «Binary files differ» al loro posto, e un `WARN` lo
nomina, e un `PASS` esce `3`: il gate non unisce righe che ha tolto lui. Le legge una persona, o un giro con `REVIEW_GATE_PROVIDER=claude`, che quelle righe le riceve, con un segno al posto dei caratteri che non
si leggono. Contano le righe del diff che entrano nel prompt: se il byte sta lontano dalla modifica, il file parte; e se il diff
supera i 60.000 byte e la parte incollata nel prompt è pulita, parte tutto, perché il resto `codex` lo legge dal file. Un nome di file che non è UTF-8 arriva a `codex` coi byte scritti
in ottale (`\340`), e una riga dell'output lo dice. Con `claude` non cambia niente. Un file che ha anche l'attributo
`-diff` resta fuori con tutti e due, come dice il paragrafo qui sopra.

**Se il reviewer chiede il diff per conto suo** ha due casi. Su `claude` non può: ha solo la lettura dei file. Su `codex` ha una shell, e un suo `git diff`
segue la configurazione di chi lancia, tolte le variabili qui sopra: può vedere altro da ciò che il gate gli ha dato, e fa fede quello del gate. Nel prompt trova lo sha della base,
quindi il confronto che fa è almeno con lo stesso commit.

## Il diff oltre la soglia si consegna, non si tronca

Sotto i **60.000 byte** il diff è incollato nel prompt intero, e non compare niente di nuovo:
nessun file, nessun manifesto, nessuna riga in più sull'output. Un avviso che compare sempre si
smette di leggere. L'unica differenza è l'intestazione della sezione, che adesso dice quanti byte
sono e che sono tutti — `DIFF (intero, <N> byte)` — dove prima c'era una condizionale, «troncato
a 60KB se più lungo», da cui chi leggeva non ricavava se il *proprio* input fosse stato tagliato.

Sopra quella soglia il prompt porta tre cose invece di una: le righe intere che stanno nei primi
60.000 byte, incollate, il **path di un file** che contiene il diff **intero**, e un **manifesto**
che elenca ogni file del diff con i byte del suo blocco e le righe aggiunte e tolte. E il gate
stampa una riga a chi lo esegue, con i due numeri di quel giro — simmetrica a quella dei file
cifrati, che è l'esclusione gemella nello stesso punto del codice.

Il taglio cade a **fine riga**, non sul byte 60.000, e il numero che il prompt dichiara è quello
dei byte incollati davvero. Tagliare a un byte spezzava una lettera accentata quando quel byte
era il primo dei suoi due: il prompt non era più UTF-8 valido, la CLI di `codex` lo rifiutava, e
il gate usciva 2 senza verdetto, sempre sullo stesso commit perché il taglio cade sempre lì. La
riga che si perde dalla porzione incollata è quella che il taglio avrebbe mutilato, e sta
comunque nel file.

Il taglio esisteva perché un prompt non si pagina. Ma sul ramo `claude` il reviewer gli
strumenti per leggere ce li ha già — `Read`, `Grep`, `Glob` — e quello che non aveva era il
**delta**: leggendo l'albero del branch si ottiene lo stato finale, non che cosa è cambiato,
quindi oltre il taglio non c'era nessun rimedio dalla sua parte. E a scegliere *quali* 60.000
byte era il gate, per ordine di path: la finestra copriva la testa dell'alfabeto e tagliava la
coda, dove stanno `log.md` e i `README.md`, cioè i file che *affermano* qualcosa.

**Il manifesto vale quanto il file**, perché dà il denominatore: senza, «quel file non l'ho
aperto» e «lì non c'era niente da guardare» si leggono uguali. È dichiarato lista chiusa, e lo
è per verifica e non per fiducia: il gate confronta i path che ha estratto dai byte consegnati
con `git diff --name-only`, che è una fonte indipendente, e quando le due liste non combaciano
lo dice — nel prompt e sull'output — invece di continuare a chiamarla chiusa.

**Il limite non sparisce, cambia di specie.** Prima era uno solo e lo sceglieva il gate; adesso
è per chiamata e lo governa il reviewer, che `Read` lo tronca a 2000 righe ma accetta
`offset`/`limit`. La copertura diventa quindi **iterativa, e non è garantita**. Misurato su un
banco con cinque difetti veri piantati a profondità crescenti in un diff di **539.486 byte**
(uno dentro i primi 60.000, quattro oltre), con `claude-sonnet-5` invocato con `--effort
high` (che quella CLI non riespone, quindi è cosa è stato chiesto, non cosa è stato applicato):

| forma | difetti presi | di cui oltre il taglio | turni | costo |
|---|---|---|---|---|
| diff troncato, come prima | 1, 1 | **0 su 4**, in tutti e due i giri | 1, 11 | $0,69, $0,77 |
| diff consegnato per path | 3, 3, 2 | 2, 2, 1 su 4 | 26, 25, 31 | $1,57, $1,71, $1,98 |

Quindi la consegna toglie l'**impossibilità**, non l'**incompletezza**: oltre il taglio il
reviewer adesso può arrivare, e non è detto che ci arrivi. Nessuno di **quei tre giri** ha
preso tutti e quattro i difetti profondi, e uno dei cinque non l'aveva trovato nessuno — la
riga di copertura, più sotto, ha cambiato tutti e due i fatti in un giro su due.

**Costa circa due volte e mezzo, e solo a chi supera la soglia**: $0,73 di media contro $1,75.
Sotto soglia il prompt cresce di una riga di intestazione e il conto non cambia.

**E adesso quanto ne ha letto lo dice.** Sopra soglia il prompt chiede, subito prima del
`VERDICT`, una riga sola:

```
COPERTURA: aperti <n>/<N> file del manifesto — non aperti: <path>, <path>, ...
```

Il manifesto dava il denominatore e nessuno chiedeva il numeratore (`#474`): senza quella riga
un `PASS` sopra soglia non distingue «in quel file non c'era niente» da «quel file non l'ho
aperto», che è esattamente la distinzione per cui il manifesto era stato messo lì.

**Quanto ha cambiato la copertura, misurato sullo stesso banco.** Due giri con
`claude-sonnet-5` e `--effort high` sul corpus pinnato di sopra, contro i tre della riga
«diff consegnato per path» della tabella:

| | difetti presi | di cui oltre il taglio | turni | costo | copertura dichiarata |
|---|---|---|---|---|---|
| consegna per path, senza la riga | 3, 3, 2 | 2, 2, 1 su 4 | 26, 25, 31 | $1,57 $1,71 $1,98 | — |
| con la riga di copertura | **5**, 3 | **4**, 2 su 4 | 63, 36 | $3,91, $2,72 | 32/32 e 29/32 |

**Due giri contro tre non fanno una tendenza, e questa riga non ne dichiara una.** Quello che
si può dire è che un giro ha preso **tutti e cinque** i difetti, cosa che nessuno dei tre di
riferimento aveva fatto — nessuno era andato oltre tre — e che nello stesso giro sono usciti
tutti e quattro quelli oltre il taglio, che prima erano al massimo due. L'altro giro è dentro
l'intervallo di prima.

**E costa**, il che è la metà da tenere in mano prima di leggere la riga sopra come una buona
notizia: **$3,32 di media contro $1,75**, e i turni passano da 25–31 a 36–63. La riga chiede
di aprire, e aprire si paga. Sotto soglia non cambia niente, perché lì la riga non si scrive.

La riga del giro a 29 su 32 è l'esempio di che cosa compra: ha nominato i tre file che non
aveva aperto (`scripts/frontmatter-audit`, `scripts/index-audit`,
`scripts/tests/test_scripts.py`), quindi chi riceve quel `FAIL` sa su che cosa **non** è stato
giudicato. Senza la riga, quel verdetto e quello a 32 su 32 si leggono identici.

**Quanto vale quella riga dipende da chi la scrive, e va detto perché non si vede.** È una
**autodichiarazione**, e le autodichiarazioni di questo reviewer sono già state misurate
sbagliate: la clausola «altrove nel diff» che il prompt chiede a ogni `[FAIL]` è uscita
sbagliata in **cinque giri su sei** (misura della `#474`, con il dettaglio per giro nel suo
corpo). Quindi vale per gradi:

- **contro l'omissione**: piena, e il presidio è meccanico. Quando il gate ha consegnato il
  diff per path e la riga non c'è, lo **stampa**; se c'è ma il denominatore non è quello del
  manifesto consegnato, stampa i due numeri; se c'è in una forma che non sa rileggere, dice
  anche quello invece di confonderlo con l'assenza. Conta come dichiarazione la forma intera,
  `aperti <n>/<N> file del manifesto`, con spazi, `*`, `_`, `>`, `-` o un backtick davanti: un rilievo sulla
  copertura scritto come voce di elenco comincia anch'esso per `COPERTURA:` (`#481`). Una
  critica messa dopo la forma intera, dietro un segno che non sia una virgola o un punto e virgola, passa ancora; dopo quei due si accetta solo `non aperti`. Nessuno dei tre muove il verdetto: la
  forma di una riga del reviewer non è un difetto del branch.

  **Questa riga ha già dovuto essere ristretta una volta, e come è successo vale più della
  riga stessa.** Il riconoscimento cercava `COPERTURA:` come **sottostringa**: un `[FAIL]` che
  cita la sintassi — cioè quello che il reviewer scrive proprio quando il rilievo è *sulla*
  copertura — valeva come dichiarazione, e il gate taceva su un giro che la riga non ce
  l'aveva. È la specie della `#230` girata di lato: un controllo soddisfatto dall'**eco della
  propria richiesta**. Adesso si pretende il **prefisso di riga** (spazi e decorazione
  markdown ammessi). Trovato il 2026-08-27 dal rigiro con l'altro provider, e non dai sei giri
  del primo: in quel giro il testo del reviewer portava **due** righe con `COPERTURA:`, il
  rilievo e la dichiarazione vera, e a salvare il conto è stato solo l'ordine in cui erano
  scritte;
- **contro un numeratore gonfiato**: **non presidiata, e su un provider è almeno
  verificabile a mano**. Su `codex` la lettura è un comando, quindi lo stderr del giro porta
  una riga `exec` per ogni file aperto — ma il gate di quello stderr stampa solo le **ultime
  20 righe**, e in mezzo ci sta l'eco del prompt: per confrontare la riga con le letture vere
  bisogna catturare lo stderr per intero, cosa che il gate oggi non offre (`#478`). Su
  `claude` l'uscita JSON porta i turni e non i path letti, quindi lì non c'è niente con cui
  confrontarla se non il transcript: è la strada 2 della `#474`, scartata perché più cara e su
  un provider solo;
- **contro un reviewer che dichiara il falso di proposito**: **zero**, come per ogni altra riga
  che produce. Non è il presidio che questa riga costruisce.

**E adesso un rilievo dice da dove ha letto il valore che afferma (`#453`).** Un rilievo può
affermare il valore corrente di qualcosa che nel diff non c'è — una costante, un campo di
frontmatter, una riga non modificata di un file che il diff tocca — e fino a oggi non doveva
dire da dove l'ha preso. Un valore **dedotto** da ciò che il diff rimuove ha la stessa forma di
uno letto: è la stessa invenzione che la sezione «Sul ramo `codex` leggere è eseguire» descrive
qui sotto, con la differenza che lì il reviewer non **poteva** leggere e qui può. Da oggi quel
rilievo cita `<file>:<riga>`, e senza la citazione non si emette. Dove la fonte righe non ne ha
— una base dati, un file binario — cita il file e **come** l'hai interrogato: il criterio 1
quelle fonti le ammette per nome, quindi una forma che le escludesse farebbe omettere un rilievo
vero invece di reggerlo.

Non sostituisce il divieto di dichiarare letture che non ci sono state, che sta nell'elenco dei
quattro divieti per effetto: quello governa le **dichiarazioni**, e un rilievo che inventa un
valore senza mai dire di averlo letto non lo viola. Questo governa che cosa un **rilievo** deve
portare per esistere.

**Quanto vale**, con la stessa scala della riga di copertura:

- **contro la deduzione presa per lettura**: misurata. Su una cella di `bench-gate` in cui il
  rilievo vero non può che affermare un valore fuori dal diff, la citazione passa da **0 giri su
  3** a **3 su 3** (`codex` / `gpt-5.6-sol`, effort high, 2026-08-27). Il verdetto è `FAIL` in
  tutti e sei: a cambiare è che cosa il rilievo porta con sé, non se il difetto venga trovato;
- **contro una citazione fabbricata**: **zero, ed è dichiarato**. Una citazione inventata ha la
  forma di una letta, e nessun controllo meccanico le distingue — a coprirla resta il divieto
  sulle dichiarazioni, che è una regola e non un meccanismo.

### Sul ramo `codex` leggere è eseguire

Su quella CLI **leggere un file è eseguire un comando**: misurato lanciandola su un file in
`/tmp` con un token a 100.001 byte dall'inizio, l'ha trovato girando
`/usr/bin/zsh -lc "rg -o ... /tmp/..."`; la controprova su un path inesistente risponde «non
letto», quindi il banco sa dire di no. E nel prompt che quella CLI passa al modello —
`codex debug prompt-input -c sandbox_mode=read-only` — non compare nessuno strumento di lettura
nativo, il che rende `exec` l'unica strada per cui la misura passi.

Il prompt del gate diceva **«non eseguire comandi»**, senza qualificare. Le due frasi insieme
facevano una cosa sola: su quel ramo il reviewer non poteva aprire nessun file senza
disobbedire, e non ne apriva. Misurato sullo stesso banco, in **due** giri — uno attraverso il
gate, uno rilanciando a mano lo stesso prompt — **nessuna** chiamata a strumenti: né al file del
diff, né al `CLAUDE.md` che quel prompt gli dice di leggere per primo. Un difetto su cinque,
cioè il punteggio della forma vecchia. Non era un limite della consegna: era, e da prima,
metà del lavoro tolta ai criteri che chiedono di aprire un file (1, 3, 5, 6, 9 e mezza dell'8).

E in un giro del banco di `bench-gate` costruito per riprodurlo, quel reviewer l'ha detto per
esteso, rifiutandosi di concludere:

> Non posso emettere un verdetto attendibile: questa sessione non dispone di uno strumento
> nativo per leggere file di testo; l'unico accesso locale disponibile richiederebbe comandi,
> vietati dal prompt.

Uscita `2`, nessun `VERDICT:`. È il caso **fortunato**, ed è la ragione per cui la cosa
poteva restare invisibile: negli altri giri un verdetto usciva, e in due su tre
portava un `[FAIL]` sul **contenuto di una pagina che il reviewer non aveva aperto** —
ricostruito dal solo manifesto, cioè dal nome del file e dal conteggio delle righe. Un
reviewer che non legge non si limita a non trovare: **inventa**, e l'invenzione ha la stessa
forma di un rilievo vero.

**Cosa è cambiato (`#473`).** Il divieto non è più sui **comandi**, è su ciò che un comando
**fa**, e in quella forma vale identico su ogni CLI: non modificare niente, non uscire in rete,
non far stampare un file cifrato, non dichiarare letture che non ci sono state. Fuori da quei
quattro, un comando che serve a leggere **è** lettura, e la riga `RESTRIZIONE` che il gate
inietta dice, su quel ramo, che lì è anche l'unica che c'è.

**Contro chi regge il confine delle credenziali, adesso**, che è la parte che non si vede e la
sola ragione per cui questa non era una correzione ma una decisione:

- **contro un reviewer che obbedisce**: **piena, e non è cambiata**. Il divieto sui file cifrati
  era già scritto per i comandi — «non aprirli, **con nessuno strumento** — né leggendoli, né
  facendoli stampare da un comando» — ed era stato riscritto così proprio quando il secondo
  provider è entrato (ADR 0002, addendum 2026-08-13). Non si appoggiava al divieto generale;
- **contro un reviewer che sbaglia**: dalla `#1009`, per i file dichiarati cifrati, e che git conserva cifrati, nel clone
  in review, **piena**, perché il gate non parte se uno di quelli è in chiaro (vedi «I file cifrati
  non entrano nel diff»). **Ridotta** per ciò che è in chiaro comunque, per esempio un file
  dichiarato cifrato ma committato in chiaro: un comando scritto largo, una ricerca ricorsiva dalla
  radice, può stamparne righe che nessuno ha chiesto, e zero comandi rendeva l'incidente
  impossibile. Il rimedio è nel prompt e vale quanto un divieto scritto: si apre
  **per path** e non si cerca **contenuto** dalla radice — elencare i path resta lecito,
  altrimenti il criterio 5 non avrebbe modo di sapere quali pagine esistono — e ciò che
  finisce sotto gli occhi lo stesso non diventa un rilievo;
- **contro un reviewer che disobbedisce di proposito**: la stessa, per gli stessi file
  nel clone in review, finché li legge e non li decifra da sé; **zero** per tutto il resto, ed era già zero. Su quella
  CLI i comandi la CLI li permette; il divieto generale non era un meccanismo, era una frase.
  Ciò che confina i comandi è `-s read-only`, che il gate **chiede** e non verifica.

Il vincolo di D4 che la review giri **su un nodo con la chiave** resta invariato, e non chiede che
il clone in review sia sbloccato mentre il gate gira.

## Tre cose che il gate fa e che conviene sapere

**Lavora in place, su HEAD staccato.** Non usa worktree linkati: su un clone sbloccato
git-crypt non trova la chiave in un GIT_DIR separato, lo smudge fallisce e `git worktree add`
esce 128; e un worktree bloccato non sarebbe comunque un confine (lo dice «I file cifrati non
entrano nel diff», qui sotto). Conseguenza: per tutta la durata il repo è su HEAD staccato e **non si deve
committare in quella finestra**, perché quel commit non sarebbe raggiungibile da nessun
branch e il push del branch riuscirebbe senza portarlo. Tre cose reggono la regola:

- Un lock in `review-gate.lock`, nel GIT_DIR del working tree in review (`.git/` per il clone,
  `.git/worktrees/<nome>/` per un worktree collegato), impedisce due esecuzioni sullo stesso working
  tree, anche lanciate nello stesso istante; due worktree dello stesso clone possono avere un gate ciascuno. Vale
  fino alla fine della review: con `--merge` il lock si toglie prima di aprire `main`, e un gate lanciato in quei
  secondi parte e può vedere i file dell'altro branch. Contiene
  `<pid> <host> <data ora>`, così chi lo legge può stabilire se quel gate è ancora vivo
  invece di dedurlo da quanto tempo il file è lì. Se una esecuzione è stata uccisa con `kill -9` il lock
  resta e va rimosso a mano; il gate lo dice, dice anche se il processo è sparito, e dà il
  comando per rimuoverlo, da eseguire da dentro il repo.
- Il pre-commit del kit (cartella `hooks/`, attiva con `core.hooksPath hooks`) **rifiuta il
  commit nel working tree in review** finché il lock risulta vivo: è il blocco a monte, il commit
  non avviene. Il lock sta nel GIT_DIR di quel working tree, quindi un commit da un altro worktree
  collegato dello stesso clone non lo incontra e passa, anche sul branch in review: lì a fermarlo è
  il merge, che con `--merge` rifiuta un branch che si è mosso durante la review quando il diff è
  uno che il gate mergerebbe da sé; altrimenti la riga `review-gate: ATTENZIONE` dice a chi mergia
  a mano quale sha mergiare. Se il
  lock è abbandonato e sei su un branch, il commit passa con un avviso; se sei su HEAD
  staccato no, perché lì il commit è esattamente l'incidente. Se invece il lock non è
  attribuibile a nessun processo di questo nodo (l'ha scritto un altro host, il pid non si
  legge) il commit è rifiutato lo stesso, ma il messaggio non dice di aspettare: lì non c'è
  niente che finisca, quindi dà il comando per rimuoverlo dopo aver controllato.
- Se il commit avviene lo stesso, il gate se ne accorge e salva quei commit su un branch
  `gate-rescue-<timestamp>` prima di ripristinare, anche con `--merge`, che in quel caso non
  mergia. Salva i commit che nessun branch, remote o tag contiene: uno switch o un checkout fatto
  nella finestra non crea niente da salvare, e un commit fatto e poi lasciato (uno switch dopo il
  commit) lo trova nel reflog di HEAD e lo salva a parte, dicendo come guardarlo; con il reflog
  spento non lo trova, e lo dice. Se il nome è già
  preso (due gate finiti nello stesso secondo) prova un suffisso, e se nessun nome regge stampa lo
  sha da salvare a mano. A ripristino fatto stampa il comando che li porta nel branch, dice da quale
  working tree lanciarlo (quello su cui il gate ha girato, un altro worktree che tiene il branch, o
  uno qualunque se nessuno lo tiene; se il worktree che lo tiene ha perso la cartella, prima lo
  toglie), e lo sceglie da dove il branch è aperto: `git merge --ff-only --no-overwrite-ignore gate-rescue-…` stando sul
  branch, o `git fetch . refs/heads/gate-rescue-…:refs/heads/<branch>` se non lo apre nessuno, quando sono avanti; `git
  reset --keep gate-rescue-…` con davanti la punta che il branch deve avere (o, se non lo apre nessuno, `git push .
  --force-with-lease=refs/heads/<branch>:<sha> …`) quando sostituiscono il commit rivisto, come un
  amend fatto sull'HEAD staccato; `git cherry-pick <sha>..gate-rescue-…` quando il branch nel
  frattempo si è mosso (o `git merge --no-edit gate-rescue-…`, se fra i commit salvati c'è un merge). I comandi da lanciare stando sul branch portano davanti la propria
  condizione, `[ "$(git branch --show-current)" = <branch> ] &&`: incollati in un altro working
  tree non fanno niente. Se sostituiscono il commit rivisto **e** il branch si è mosso, nessun
  comando li porta nel branch senza scegliere fra le due versioni, e il gate stampa solo il `git
  log` che mostra le differenze. Se fra la stampa e il comando sul branch è arrivato un altro commit, nessuno di questi lo toglie: il
  branch non si sposta, e il gate si rilancia. A branch chiuso il controllo e lo spostamento sono un passo solo. A branch aperto,
  con `git reset --keep`, sono due di fila: un commit fatto in quello stesso working tree proprio in mezzo uscirebbe dal branch, e resterebbe
  nel reflog. Dove git rifiuta il push locale anche a branch fermo (`receive.denyNonFastForwards`, che un repo creato con `git init --shared`
  ha acceso, o un hook), vale il secondo comando stampato, che apre il branch e lo sposta con lo stesso controllo.

**Un file ignorato che sta solo sul disco ferma il gate, se il branch ne porta uno in quel posto.** Se il branch porta un file, o una cartella, in un posto dove
qui c'è qualcosa che git ignora (un `.env`, una lista locale), passare al branch lo riscriverebbe e il ritorno lo
cancellerebbe, e `git status` non lo mostra. Il gate si ferma con uscita 2 prima della review, anche se il contenuto è lo
stesso: git nomina il file, e per andare avanti lo si sposta fuori dal repo. Non lo mette da parte lui, perché un giro
ucciso a metà non lo rimetterebbe. Un file ignorato che il branch non porta non ferma la review. Dopo la review è lo stesso:
se nel frattempo ne è nato uno dove il branch di partenza ne ha uno suo, il gate non lo riscrive, il working tree resta su
HEAD staccato, e le righe `!!` dicono come si torna; con `--merge`, se uno sta dove `main` ne ha uno suo, `main` non si
apre e il merge non si fa (uscita 2).

**I comandi che il gate stampa hanno la stessa cura, dove git la permette.** `git switch` e `git merge --ff-only` portano `--no-overwrite-ignore`:
se un file ignorato è di mezzo git si ferma e lo nomina, lo si sposta fuori dal repo e si rilancia il comando. Un `git rebase`, un `git cherry-pick`, un `git
reset --keep` e un `git merge` che crea un commit lo riscrivono e basta, anche quando quell'opzione la accettano: lì il gate lo dice
prima del comando, e il file va copiato fuori dal repo prima di lanciarli.

**Con `--merge`, un file nuovo resta dove chi l'ha aggiunto l'ha messo.** Se `main` ha rinominato la cartella in cui il branch aggiunge un
file, o il branch ha rinominato quella in cui lo ha aggiunto `main`, di suo git lo metterebbe nella cartella nuova, o si fermerebbe: in un posto che nessuno ha rivisto, e riscrivendo un file ignorato che
stesse lì. Il gate unisce con `merge.directoryRenames=false`, qualunque valore abbia la tua configurazione: il file resta nella cartella col nome vecchio, che in `main`
c'è ancora, o ricompare; con git 2.38 o successivo il gate nomina sotto l'esito i file che git di suo avrebbe spostato, e tace sugli altri (per esempio un file in una sottocartella nuova, o una rinomina che git non riconosce): se non c'è la riga, non vuol dire che non ne sia rimasto nessuno. Se un file va spostato lo si fa con un commit suo. Una modifica a un file che l'altro lato ha spostato lo segue come prima.
Resta un caso raro in cui il merge del gate riscrive un file ignorato: un lato ha un file, o un link simbolico, dove l'altro ha una cartella con lo stesso nome. Git
sposta quel file accanto, e gli aggiunge `~HEAD` se è di `main`, `~` e il suo sha se è del branch: un file ignorato che si chiama già così si perde.

Fuori dall'elenco, perché non regge la regola ma dice quando il gate la lascia scoperta: se il
ritorno non riesce a riaprire il branch di partenza (un altro worktree lo ha aperto nel frattempo, o
riscriverebbe un file cambiato durante la review) il working tree resta su HEAD staccato, o su `main` se `--merge` lo aveva già aperto, e il gate lo dice con una riga `!! Questo working tree NON e' tornato su …`: lì
non si committa finché non si apre un branch.

Il blocco a monte non sostituisce il rescue e il rescue non rende superfluo il blocco. Gli
hook vivono nel working tree, quindi durante la review vale la copia presente **nel branch
in review**: un branch aperto prima che l'istanza adottasse l'hook non ce l'ha. E chi
committa da uno strumento che gli hook di git non attraversa non li incontra affatto.

**Due sessioni sullo stesso repository con file cifrati.** Con zero file sotto git-crypt si usa un worktree. Con file cifrati, da un clone sbloccato, un `git worktree add` semplice fallisce, e le strade sono due: lavorare a turno nel clone, su un branch proprio, solo se è pulito, nessun altro ci scrive e non ci gira il review gate; oppure un secondo clone **senza chiave**, dove i file cifrati restano illeggibili. **Un clone appena fatto non rifiuta niente**: senza un filtro configurato git committa in chiaro anche sotto un path cifrato. **Prima di scriverci si fanno due cose, e servono tutte e due.** Si attivano gli hook del kit, che rifiutano quel commit: se il clone non esegue hook suoi, con `git config core.hooksPath hooks`; se ne esegue già, quel comando li sostituirebbe, e i controlli del kit si chiamano dal `pre-commit` che c'è, come dice l'intestazione di `hooks/pre-commit`. Gli hook non vedono ciò che salta il pre-commit, come `git commit --no-verify` o `git am`; il commit di `git rebase --continue` lo vedono solo se c'è anche `hooks/prepare-commit-msg`, nella stessa cartella in cui git cerca il `pre-commit`, e quello di un `git merge` senza conflitti solo se lì c'è anche `hooks/pre-merge-commit`, con git 2.24 o successivo. E si lancia, una volta:

```sh
<kit>/scripts/install-crypt-clean <clone>
```

Per ogni filtro git-crypt che un `.gitattributes` del repository dichiara, configura un `clean` che accetta solo un contenuto che la storia ha già: un testo nuovo, anche aggiunto in coda a un file cifrato, si ferma già a `git add`. Un link simbolico e ciò che scrivono `git am` e `git apply --index` no, perché git lì i filtri non li applica: il link e `git apply --index` li rifiuta il `pre-commit`, al commit; `git am` crea il commit senza lanciarlo, quindi **non lo ferma niente**, e da quel clone non si usa su un file cifrato. Il programma resta nella cartella git del clone, quindi un aggiornamento del plugin non lo toglie; se manca, git si ferma invece di lasciar passare. Si rilancia quando il `.gitattributes` nomina una chiave nuova, e dopo un `git-crypt lock`, che toglie i filtri. Da quel clone sotto un path cifrato non si scrive, e le regole del kit lo sanno: chiedono anche se c'è la chiave, non solo se un filtro risponde. Se è successo, `rm` su quel file e, se git lo conosceva, `git checkout -- <file>`; finché il file resta lì, anche `git status`, `git rm --cached` e `git merge --abort` possono fermarsi con lo stesso errore. Un worktree collegato alla chiave del clone rende leggibili quei file alla sessione: lo decide chi possiede il repository, non chi lancia la sessione. Per aprire una seconda sessione la chiave non si copia.

**I file cifrati non entrano nel diff, e il gate non parte da un clone che li decifra.** Il gate
non usa il driver `diff=git-crypt`, che su un clone sbloccato li mostrerebbe in chiaro, e non manda nemmeno i
byte cifrati: sono esclusi e sostituiti dal loro elenco, e il reviewer sa che sono
cambiati, non cosa contengono. **Cifrato è un file che lo è per almeno uno fra il tuo `main`, quello con cui si confronta, la base del diff e il branch**, qualunque
sia il branch aperto quando lanci il gate: se dicono cose diverse il gate lo esclude, perché un file di troppo nell'elenco lo apre
una persona, e uno di troppo nel prompt non torna indietro. Di uno spostamento si escludono i due nomi, se uno è cifrato, e
contano uno; ma un testo copiato in un file che nessuno dichiara cifrato, o spostato e riscritto per più di metà, per git è un file
nuovo, e il gate lo manda. Lo stesso per uno spostamento ritoccato, in un branch che ne porta più di mille. Le righe di
`refs-audit` e di `frontmatter-audit` che riportano un pezzo di un file così si tolgono, e il prompt dice quante; dei blocchi CIDR
che `refs-audit` esclude arriva solo il numero, perché quella riga non dice da quale file vengono. Se al posto di un cifrato arriva una cartella con lo stesso nome, o viceversa, restano fuori anche i file in chiaro che ci
stanno dentro, e il gate li elenca a parte. Ma il reviewer legge anche i file del working tree con i propri
strumenti, e su `codex` con una shell: fino alla `#1009` un clone sbloccato gli lasciava sul
disco il testo in chiaro, e a trattenerlo c'era solo il divieto del prompt, cioè una richiesta.
È successo: su un clone sbloccato con una named key il reviewer ha stampato un `index.md`
cifrato dopo averne letto l'attributo.

Adesso il gate, prima della review, **si ferma con uscita 2** se trova, prima o dopo lo stacco del
working tree:

- una **chiave git-crypt** (un file in `<GIT_DIR>/git-crypt/keys/`) nella directory git del clone, compresi i
  suoi worktree e i suoi submodule, o in un clone annidato dentro la cartella in review o dentro un altro
  worktree del clone: un function repo sotto l'umbrella, un tier sotto la radice di una kb personale;
- un **file dichiarato cifrato, che git conserva cifrato e che sul disco è in chiaro**, nel clone o in
  un suo worktree. Che cosa misura: il path sta nell'indice o in HEAD di quel worktree e lo dichiara
  il `.gitattributes` com'è sul suo disco; il blob comincia con l'intestazione che git-crypt scrive
  (`\0GITCRYPT\0`), e la copia sul disco no.

Si ferma anche quando non può guardare: git che non risponde, anche in un worktree del clone che il
suo `.git` ce l'ha, una ricerca che fallisce, o una directory git separata (`--separate-git-dir`)
quando il gate è lanciato da un worktree collegato e git non dice dov'è il working tree principale
(una che si chiama `.git` fa eccezione: «Non copre», qui sotto). E quando sono i permessi a nascondere
qualcosa che il reviewer può aprire lo stesso: una cartella che si attraversa ma non si elenca (`x` senza `r`, per esempio modo `0311`) non mostra i suoi file a una
ricerca, ma un path noto, come quello di una chiave, lì dentro si apre. Dentro una directory git lo ferma qualunque cartella che non si apre, anche dietro
un link (a parte l'`objects` del clone o del repo annidato), perché un repo può avere i file in chiaro sul disco, o un
worktree che git allora non elenca, anche dove la chiave non si legge. Lo fermano anche, se non si
leggono, il `.git` o il `commondir` di un repo annidato, e del clone il `gitdir` di un worktree
e il file degli attributi per clone. In questi casi il gate nomina il path: se è tuo, `chmod u+rX <path>`
e si rilancia; se è di un altro, deve dare a te lettura e accesso. Non si ferma per una cartella fuori dalle directory
git in cui chi lancia il gate non può entrare (niente `x`), né per un file dichiarato cifrato che non
può leggere: il reviewer gira con gli stessi permessi. Nomina le chiavi, o i file (i primi
dieci). Quando non si ferma e il repo dichiara file cifrati, lo dice in una riga,
`-- confine dei cifrati: ... --`.

**Il rimedio è un clone fatto apposta, che la chiave non l'ha mai avuta.** Il tuo resta sbloccato e
com'è, e nessuna chiave si tocca. Il branch si spinge prima. `<cartella>` è una cartella nuova, fuori dal repo in review, e dentro il clone
tiene **lo stesso nome** di quello di partenza: da quel nome il gate riconosce il repo nella politica
(«Quanto costa un diff»), e il `triage.json`, dove l'istanza ne ha uno, glielo dice la variabile. Senza,
varrebbe il default, e con `--merge` il gate unirebbe da sé un diff che l'istanza riserva a una persona:
la riga `-- politica del gate: ... --` dice quale ha usato.

```sh
cd <repo>          # la radice del clone sbloccato, col branch aperto: da qui un remote relativo vale
# prima i due controlli: senza chiave le pagine cifrate non si misurano
python3 <kit>/scripts/refs-audit .
python3 <kit>/scripts/frontmatter-audit .

git clone --branch <branch> "$(git remote get-url origin)" <cartella>/<nome>
git -C <cartella>/<nome> branch main refs/remotes/origin/main
# <nome> è quello con cui finisce il `path` della voce, o la politica non si trova
# se nessun triage.json sopra il repo dichiara una voce per lui, la riga sotto comincia da <kit>
REVIEW_GATE_MANIFEST=<umbrella>/triage.json <kit>/scripts/review-gate --branch <branch> <cartella>/<nome>
```

Un repo senza un remote si clona dal suo path, qui e nella prova più sotto. Con `--merge` a unire e a spingere è quel clone, con l'identità git che ha lì, e nel tuo `main` arriva con
un pull. Dopo una correzione, spinta anche lei, si aggiornano tutti e due i branch, `git -C
<cartella>/<nome> pull` e `git -C <cartella>/<nome> branch -f main refs/remotes/origin/main`; a review finita la cartella si butta. **Il prezzo**: il tuo clone
sbloccato resta sullo stesso nodo, e il reviewer gira con i tuoi permessi (più sotto, «Contro chi
regge»). Dove non basta, si blocca anche quello, con la verifica che segue. E nel clone apposta di un
umbrella non ci sono i function repo clonati dentro il tuo: il reviewer lì non li trova.

**L'altra strada è bloccare il clone, e può far perdere una chiave per sempre.** `git-crypt lock -a`
cancella dal clone tutte le chiavi, quella di default e quelle con un nome, e `unlock` riprende solo quelle
che si possono riavere, uscendo 0 anche se una manca. In un repo nato con `git-crypt init` e mai
condiviso la chiave nel clone è l'unica copia: dopo `lock -a` i file che cifra non si aprono più da
nessuna parte. Quindi prima si prova a riaverle, **per ciascun repo, worktree o submodule che si blocca**, dalla sua
radice: un clone nuovo si sblocca come si sbloccherebbe questo, e si confrontano le chiavi.

```sh
git clone "$(git remote get-url origin)" <prova>
(cd <prova> && git-crypt unlock)          # con chiavi esportate: git-crypt unlock <file> ...
diff -r "$(git rev-parse --absolute-git-dir)/git-crypt/keys" <prova>/.git/git-crypt/keys && echo uguali
```

**Si blocca solo se risponde `uguali`**, o se le sole righe sono `Only in <prova>/...`, cioè chiavi che
questo clone non ha. Qualunque altra riga è una chiave che `unlock` non ti ridarebbe, o che con lo stesso
nome ti ridarebbe diversa: non si blocca, e vale il clone apposta. `<prova>` ha le chiavi, e si butta
subito, prima del gate. Poi:

```sh
git-crypt lock -a         # dalla cartella di lavoro di ciascun repo, worktree o submodule nominato
<kit>/scripts/review-gate --branch <branch> <repo>
git-crypt unlock          # con GPG; con chiavi esportate: git-crypt unlock <file> ...
```

**Perché i due controlli prima, dal clone sbloccato.** Il gate li esegue sull'albero in review e ne passa
l'esito al reviewer, ma da un clone bloccato una pagina cifrata è un blob: la contano fra i file che
non hanno letto (salvo una di pochi byte, che cifrata può per caso passare per testo), e un link rotto o un campo fuori regola lì dentro non risulta. `refs-audit`
lo dice in una `NOTA` e in coda alla riga di riepilogo (`di cui N non letti`), e tutte e due arrivano al
reviewer. Dà anche `INUTILE` una voce di `.refs-allow` o di
`.refs-ignore` che serve solo a una pagina cifrata, e lo dice: si toglie solo se esce `INUTILE` anche dal
clone sbloccato. Il confronto delle
CIFRE usa gli stessi numeri, quindi un conteggio preso sul clone sbloccato può uscirne `MISMATCH`, e la
sezione lo avverte. E
se a essere cifrati sono i file di regole dei due controlli, da bloccato la misura non c'è: il gate lo dice con un `-- WARN`, e i due comandi qui sopra sono il solo modo di averla.

Un nome che comincia per `(altro worktree)` sta in un altro worktree del clone: quali siano lo dice
`git worktree list`. `lock -a` toglie le chiavi del working tree da cui è lanciato, non quelle degli altri working tree
dello stesso repo. Se una cartella annidata è un worktree di un **altro** repo, il gate nomina
`<cartella>/.git/worktrees/<nome>/git-crypt/keys/...` la chiave di quel worktree, e
`<cartella>/.git/git-crypt/keys/...` quella del working tree principale dell'altro repo: si lancia
da lì, perché dalla cartella annidata `lock -a` non la toglie (misurato). Dove stia lo dice di solito `git -C
<cartella> worktree list`, alla prima riga.

`lock -a` vuole il working tree pulito, come il gate. **Con più working tree dello stesso repo
sbloccati**, i filtri stanno nella config comune: il primo `lock -a` li toglie a tutti e il primo
`unlock` li rimette a tutti, e in un altro, se git deve rileggere un file cifrato appena riscritto,
il comando fallisce. Quindi `git status` in ciascuno prima del primo `lock -a`, e di nuovo in ciascuno
prima del primo `unlock`. Se un `lock -a` dice comunque «not clean» per un file cifrato che non hai
toccato, `git checkout -- <file>` e poi di nuovo `git-crypt lock -a`; **mai** il `git stash` o il
commit che git-crypt suggerisce: a filtri tolti mettono il testo in chiaro in un oggetto git, che il
gate non guarda. Se a fallire è il secondo `unlock`: `lock -a` in quello già sbloccato, `git status`
nell'altro, e poi i due `unlock`.

Se la chiave è stata tolta senza `lock`, i file restano in chiaro: `git-crypt unlock` e poi
`git-crypt lock -a` li riportano cifrati. Se `unlock` esce 1 perché un filtro fallisce, si rimette una **copia** della
chiave al suo posto, perché `lock -a` la cancella, e poi `lock -a`; se dice «not clean» per un file cifrato che non hai toccato,
`git checkout -- <file>`; oppure si rifà il clone (misurato su git-crypt 0.7.0).

**Contro chi regge.** Contro un reviewer che legge i file della cartella in review e degli altri
worktree del clone che git elenca, con qualunque strumento: **pieno per i file dichiarati cifrati che git conserva cifrati**, perché nel clone non
ce n'è uno in chiaro né una chiave. **Non copre** un reviewer che
decifra da sé: la chiave avvolta in `.git-crypt/` la apre la GPG del nodo, se gli risponde (sotto la
sandbox in sola lettura di codex non gli ha risposto, misurato, ma il gate non verifica che quella
sandbox ci sia), o che con `chmod` rende leggibile ciò che i permessi gli chiudono (la stessa sandbox
gliel'ha negato, misurato). Non copre ciò che il clone porta in chiaro comunque (un file
dichiarato cifrato ma committato in chiaro; il chiaro che sta già in un oggetto git, come la storia di
prima della cifratura o uno stash fatto senza filtri; una copia in chiaro o una chiave esportata, non
tracciate); chi sblocca il clone mentre la review gira; una
cartella che git elenca fra i worktree ma che non lo è più, perché ha perso il suo `.git` o è stata
sostituita da altro, e un worktree spostato a mano, che git elenca dov'era prima; da un worktree collegato, il working
tree principale di una directory git separata che si chiama `.git`, al cui posto git elenca la
cartella che la contiene; una directory git
dentro la cartella in review a cui nessun `.git` raggiungibile porta; ciò che un link simbolico
raggiunge fuori, salvo le chiavi di un repo la cui cartella di lavoro, col suo `.git`, è la destinazione di un link,
anche nascosto, in cima alla cartella in review o a un altro worktree (resta fuori un link più in basso che non sia un `.git`, e uno in cima che porta a una
sottocartella di un repo, alla sua directory git, a un repo senza cartella di lavoro, a una cartella di
lavoro senza `.git` che ha dentro la sua directory git, o a una cartella che contiene dei repo, di cui non si
cercano le chiavi: misurato, il gate parte e la chiave si legge); un file che il `.gitattributes` com'è sul disco non dichiara, per esempio perché in
un altro worktree è stato cambiato; i **file** di un repo annidato o di un submodule, di cui si guardano le sole chiavi;
e tutto ciò che sta **fuori**: il reviewer gira con i permessi di chi lancia il gate, e un altro
clone sbloccato sullo stesso nodo lo legge (misurato sotto la sandbox in sola lettura di codex, dove
il `cat` di un altro clone è riuscito). Il gate risponde di quella cartella, non del nodo.

**La strada scartata, e perché: la review in un worktree bloccato.** Misurata, sposta il testo
in chiaro di una cartella invece di toglierlo. Con i filtri spenti per il solo comando il worktree
nasce cifrato, ma `git status` lanciato lì dentro fallisce sul filtro `clean`, e una shell partita da
lì legge il working tree del clone (`git rev-parse --git-common-dir` ne dà il path) e le chiavi
nella directory comune.

**Il divieto nel prompt resta, per ciò che è in chiaro comunque, e copre un canale più largo di
`Read`, da quando il reviewer è un parametro.** Col provider di
default lo strumento è l'unico modo: l'esecuzione di comandi è negata, quindi il divieto del
prompt copre l'unico canale che esiste. Col provider che i comandi li **permette** (confinati in
sola lettura), qualunque comando che stampi un file è un secondo canale, e un divieto scritto
come «non aprirli con Read» non lo coprirebbe. Per questo il vincolo nel prompt dice **«non
aprirli, con nessuno strumento»** e non nomina più `Read`: è il solo dei tre che deve reggere
senza appoggiarsi a cosa la CLI impedisce. Chi sostituisce il reviewer cambia quali canali il divieto deve coprire, e
il quarto vincolo del contratto qui sopra è dove sta scritto.

**Dalla `#473` quel canale copre anche l'incidente, non solo la scelta.** Finché il prompt
vietava i comandi in blocco, un file cifrato non poteva finire nel giro *per sbaglio*: nessun
comando girava. Adesso che il divieto è sugli effetti, una ricerca di contenuto ricorsiva
dalla radice — scritta in buona fede, per un motivo che col cifrato non c'entra — può stampare
righe che il confine non voleva mostrare: fino alla `#1009` di un blob decifrato, adesso di ciò
che resta in chiaro comunque e che «Non copre», qui sopra, elenca. Il prompt chiede quindi di aprire **per path** invece di cercare
contenuto dalla radice, e di non basare un rilievo su ciò che è finito sotto gli occhi lo
stesso. Elencare i path resta lecito: non stampa contenuto, ed è come si sa quali pagine
esistono. È un divieto scritto,
non un meccanismo: la gradazione di che cosa regge contro chi sta in «Sul ramo `codex` leggere
è eseguire».

Fino al 2026-08-11 il riconoscimento ricostruiva a mano i pattern del `.gitattributes`, e
teneva solo quelli che finiscono in `/**`: un pattern scritto come nome di file nudo (è
così che l'overlay cifrato del kit dichiara `index.md` e `log.md`) veniva scartato, e il suo
contenuto finiva nel diff in chiaro. Adesso chiede a `git check-attr`, che tiene conto di
precedenza fra righe, negazioni, pattern annidati e `.gitattributes` in sottocartelle. Se
l'interrogazione stessa fallisce, il gate si ferma con uscita 2 invece di procedere come se
tutto fosse in chiaro: un errore nel riconoscere i cifrati vuol dire mandare plaintext a un
modello esterno, il caso in cui continuare è lo sbagliato.

**Chi ha un'istanza con l'overlay cifrato non deve ricopiare niente, ma qualcosa cambia di
esito**, e la seconda metà è quella che conta per lui. Il riconoscimento legge gli stessi
`.gitattributes` di prima, solo con più fedeltà — nessuna configurazione da toccare. Però
`index.md` e `log.md`, che quel `.gitattributes` dichiara cifrati, adesso vengono riconosciuti
come tali: `is_encrypted` è valutata prima di `is_overlay`, quindi passano da tier auto a tier
**human**. Un branch limitato a quei due file usciva `0` e adesso esce `3`, cioè chiede il merge
umano, e un flusso che lo auto-mergiava si ferma lì. È voluto: erano cifrati e finivano in chiaro
nel prompt. Il resto dell'overlay non cambia — `people/**`, `orgs/**`, `concepts/**` e `_raw/**`
erano già riconosciuti dal parser vecchio.

**La convenzione di nome dei segreti resta una rete, con un ruolo diverso.** `git
check-attr` è la fonte di verità sul cifrato, ma un file che rispetta il nome che il kit
riserva ai segreti (`*.secret.*`, `*.confidential.*`, e in ogni cartella `secrets.md` e `.mcp.json`, con maiuscole o minuscole) e che il `.gitattributes` del
repo **non** dichiara come git-crypt è un repo la cui convenzione di nome e il cui
`.gitattributes` divergono — non solo un file in chiaro come un altro. Il gate lo esclude
comunque dal diff (fail closed sul nome), e cosa stampa dipende da **come** il repo usa
git-crypt, non da quale template ha adottato. Le due varianti del template **function-repo**
dichiarano già quei pattern (`.gitattributes` e
`.gitattributes-encrypted-overlay`), e così `templates/org-annex/umbrella`,
quindi su quelle tre la rete scatta, per esempio, per un file dentro una cartella col nome riservato (`x.secret.d/`) e per
un nome scritto con altre maiuscole (`Secrets.md`), che i pattern di `.gitattributes` distinguono (salvo con `core.ignoreCase`, che git accende su macOS) e la rete no. **Il template `personal-tier` fa eccezione**:
dichiara gli altri ma non `.mcp.json`, e usa git-crypt, quindi un'istanza
personal-tier che versiona un `.mcp.json` cade nel ramo con il rimedio — proprio quello che
per `.mcp.json` non si applica. È una lacuna del template, non di questo controllo, ed è la
`#218`.

**La rete scatta** su un repo il cui `.gitattributes` non
combacia con la convenzione — assente (il kit stesso, per dire), o scritto a mano senza
questi pattern. Lì, se il repo usa git-crypt per qualcos'altro (almeno un
`filter=git-crypt` altrove nel suo `.gitattributes`), è una misconfigurazione e l'avviso
nomina il path e il rimedio (`aggiungi il pattern, o rinomina il file`); se il repo non usa
git-crypt affatto, non c'è niente da riconciliare — e per `.mcp.json`, il cui nome è fissato
dalla convenzione MCP, "rinomina" non sarebbe nemmeno applicabile — quindi il gate lo dice
una volta sola («il .gitattributes di root non porta nessuna riga filter=git-crypt: esclusi
dal diff lo stesso, non c'è niente da riconciliare») senza prescrivere un rimedio
inapplicabile. La frase nomina il file misurato e non «questo repo», perché il controllo
guarda il solo `.gitattributes` di root.

**Costo e durata.** Una chiamata al modello per esecuzione, più le letture che il reviewer
fa da solo. Misurato su una decina di esecuzioni su un'org reale: 3-5 minuti a run,
dominati dalla review. Su una quarantina di rilievi, tre falsi positivi verificati.

## Se serve solo il controllo dei riferimenti

`scripts/refs-audit <repo>` gira da solo, senza modello e senza rete. Il gate lo esegue
da sé e ne passa il risultato al reviewer, perché la copertura dell'allowlist non è
deducibile leggendo i file: dedurla a occhio ha prodotto rilievi falsi in tre agenti
indipendenti.
