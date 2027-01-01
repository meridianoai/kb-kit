# CLAUDE.md (<org>/kb-<function>)

Function repo <function> dell'org **<org>**: <descrizione dei domini dati>, più
l'harness operativo (`tools/`, `credentials/`, skill `<org>-<function>-ops`,
eventuale `.mcp.json`).

<!-- kit:normativo -->
## Come si porta una modifica a main

Chi lavora chiede a Claude, da Claude Code o dalla chat (nell'umbrella solo da Claude Code), e
Claude porta la modifica fino a `main`: non si ferma alla PR.

1. Branch nuovo da `main` di adesso, `u/<username>/<slug>`; mai un commit su `main`.
2. Da quel branch legge il `CLAUDE.md` e i file da modificare; la voce di journal, se c'è, è un file nuovo.
3. Tutte le modifiche in un commit solo, con la voce di journal per ultima.
4. PR; merge quando il controllo del kit è verde, il diff tocca solo ciò che è stato chiesto e,
   sullo strato curato, chi ha chiesto ha approvato quel diff.
5. PR in conflitto: branch nuovo da `main`, file riletti da lì, stesse modifiche, PR nuova.
6. Un rosso di `template-check` è una issue per il maintainer, e non ferma il merge. Un altro rosso
   su ciò che la modifica non ha toccato (il file che segnala non sta nel diff, o `main` è rosso
   allo stesso modo) si corregge **prima**, in una PR a parte, se quel file è nell'overlay,
   nell'indice o nel journal; unita quella, la PR della modifica si rifà come al punto 5. Fuori da
   quei file, o se non sai correggerlo, ti fermi: una PR con un controllo rosso diverso da
   `template-check` non si unisce mai.

La PR resta aperta, assegnata a chi decide, se: il file sta sotto un pattern cifrato (dalla chat mai); tocca `.git-crypt/`,
`.github/`, `hooks/`, `tools/`, `credentials/`, `.kit-tier`, `.kit-profile`, `.kit-archives`, i file di regole, `.refs-allow`,
`.refs-ignore`, `.refs-external`, un blocco del kit o, in ogni cartella, `.gitattributes`, `.claude/`, `.agents/`,
`.codex/`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `AGENTS.override.md` (la unisce un maintainer); cambia
o toglie righe di un curato di cui chi chiede non è content owner, o le chiede dalla chat (la unisce il content owner); un
altro controllo resta rosso e non si sa correggerlo. I commit di Claude portano il trailer `Co-Authored-By`. Un difetto del
kit non si corregge qui: va nelle issue del suo repository, per meccanica e senza nominare l'istanza.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Content ownership

Questa sezione dice **chi decide che cosa è vero** in questo repo: chi riconcilia le incoerenze,
giudica se il contenuto è corretto e unisce le modifiche che cambiano o tolgono righe dello strato
curato di cui chi le chiede non è content owner. Chi preme il bottone di una modifica e chi decide
che cosa è vero possono essere due persone diverse.

La dichiarazione è la riga subito sotto questo blocco, **fuori dal blocco** perché è di questo
repo, e porta **un nome di persona, non un ruolo**. Se la riga manca il repo non ha dichiarato
nessuno, e va scritta: il blocco da solo non dichiara niente. Quando quella persona lascia il
ruolo la riga si riscrive, e con lei cambia la risposta per ogni documento che non ne dichiara una
propria. **Nessuno strumento verifica il nome**: uno giusto e uno sbagliato hanno la stessa forma.
<!-- /kit:normativo -->

- **Content owner**: <content-owner>

<!-- Due righe facoltative, qui sopra, solo se servono (esperienza di una sola istanza, non regola).
Seconda linea: quale parte del contenuto decide un'altra persona, e il suo nome, che i curati di
quella parte dichiarano in `owner:`. Delega: a chi, da quando, e che si revoca con una riga qui; una
decisione sotto delega porta una riga cercabile, e nominano sempre chi possiede il ruolo la riga del
content owner e gli `owner:`. Il prezzo: chi propone e chi decide diventano la stessa persona. -->

## LLM-wiki overlay (strato 2)

Questo repo porta un overlay LLM-wiki **per function repo**. Le regole complete stanno qui e in `.claude/rules/`,
che Claude Code carica solo dopo la prima scrittura: `intake.md` **si legge prima** di portare dentro materiale
da fuori o di scrivere sotto un pattern cifrato, e `curated-layer.md` prima di scrivere un documento curato. (I
razionali di design sono nella documentazione dell'org, **non distribuita qui**: chiedila all'owner.)

- Layout tier-root: `index.md` (catalogo; **index-first**: leggilo prima di ogni query/ingest), entity/concept
  page in `people/`, `orgs/`, `concepts/` (create on demand) e il journal, una voce per file in `log/`: nome e
  ordine di lettura li dice la testa di `log.md`, che tiene le voci di prima (vocabolario degli `<op>` sotto).
- **Domini di scrittura**: gli agenti scrivono liberamente `_raw/` (creata on demand: l'elenco degli
  originali, che stanno negli archivi di `.kit-archives` e non in git, e i testi che `intake.md` fa entrare interi) e l'overlay
  (`index.md`, le voci di `log/`, `people/`, `orgs/`, `concepts/`). Nello strato curato (domini dati, README, tools) scrivono per chi lo chiede, e chi non ne è content owner **aggiunge**, un documento nuovo o
  righe nuove; ciò che cambia o toglie righe che c'erano lo unisce il content owner.
- **Vocabolario degli `<op>` del journal** (elenco **estendibile**: chi conia un valore
  nuovo lo aggiunge qui, cosi' il prossimo lo trova invece di reinventarlo; un campo che
  ognuno riempie a intuito e' un campo libero travestito da strutturato):

  | `op` | quando |
  |---|---|
  | `init` | l'overlay o un'area nascono |
  | `seed` | materiale nuovo entra nel repo |
  | `ingest` | fonti esaminate e indicizzate |
  | `finding` | si scopre qualcosa che non si sapeva |
  | `verify` | si conferma sul campo qualcosa che si supponeva |
  | `correction` | una voce precedente diceva il falso: corregge il **record** |
  | `fix` | si e' cambiato qualcosa nel repo o nella configurazione: cambia la **cosa** |
  | `decision` | si e' deciso, e la decisione vincola il seguito |
  | `comms` | comunicazione verso l'esterno del repo |

- **L'overlay LINKA, non duplica**: le pagine puntano allo strato 0/1 con un link Markdown relativo, scritto
  come dice «I link fra pagine» in `.claude/rules/curated-layer.md`; mai copiarne il contenuto.
- **Confine del grafo = questo repo.** Mai un link a una pagina di un altro repo; i riferimenti ad
  altri function repo sono seam espliciti (`repo + path`), non link del grafo. Si scrivono fra backtick,
  senza spazi: la cartella del repo nell'umbrella, una barra, il percorso. È la forma che `refs-audit` controlla.
- **Privacy dell'overlay**: l'overlay è in chiaro; nei domini dati si cifra il singolo file, dal livello nel nome,
  dal secondo stadio in poi. Cosa può comparire in una pagina overlay lo dice la regola dura sotto «Dato personale».
- **Granularità**: pagine per concetti, serie/formati ricorrenti ed entità durevoli,
  con aggregati; MAI una pagina per singolo record: i record restano strato 0/1 e le
  pagine li linkano.

## Strati 0/1 in questo repo

- `<domain>/` — data lake di dominio: input del grafo.
- `tools/`, `credentials/`, `.mcp.json`, `.claude/skills/` — harness operativo, non
  conoscenza: fuori dal grafo.

<!-- kit:normativo -->
## Perimetro

Che cosa di questa org sta qui dentro, e che cosa no. Viene prima di ogni altra regola di questo
repo: le altre dicono **come** entra una cosa e sotto quale regime, questa dice **se** è di
questo repo.

**Il perimetro si dichiara qui, e non solo nell'handbook dell'org**, e la ragione è meccanica: chi
porta una modifica a `main` legge **questo file** e non l'handbook (punto 2 della sezione «Come si
porta una modifica a main»), quindi è l'unico posto in cui una riga di perimetro diventa citabile.
Senza, un diff che porta materiale fuori perimetro è contestabile solo con un'impressione.

Una dichiarazione di perimetro porta due elenchi e nient'altro: **che cosa questo repo copre** e
**che cosa non copre**, dove il secondo nomina il repo che tiene ciascuna cosa esclusa. Il
secondo è quello che serve davvero: dire cosa un repo copre lo sa fare chiunque, dire dove va a
finire ciò che non copre è quello che impedisce di depositare qui per comodità.

**Il test per i casi al confine**, quando due funzioni restano candidate:

> **Quale funzione smette di funzionare se questo materiale sparisce?**

Se la risposta è «nessuna, ma sarebbe un peccato», quel materiale è **contesto** e non materiale
di questa funzione: la sua casa è l'handbook dell'org, o nessuna.

**Quando nessuna funzione risponde, ci si ferma**, ed è la parte che costa se la si salta. Non si
deposita «intanto» nel repo più vicino: un file entrato nel repo sbagliato resta nella history di
quel repo, e l'unica uscita è ricrearlo altrove lasciando l'originale dov'era. Si apre invece una
decisione a chi possiede l'istanza — stesso protocollo del file la cui destinazione è un repo che
non si ha in clone o, dalla chat, in cui non si scrive (`intake.md`), e per la stessa ragione.

**Aprire un repo nuovo non è una risposta a questa domanda**, ed è l'errore che sembra prudente:
ogni repo è un muro nel grafo, perché il confine del grafo è il repo e i riferimenti fra repo sono
seam che si seguono a mano. Un materiale che non ha casa qui va nel repo che ce l'ha, o in
una cartella di questo; se davvero ne chiede uno nuovo, quella è una decisione dell'istanza e non
del triage.
<!-- /kit:normativo -->

**Il perimetro di questo repo.** Sta qui fuori dal blocco, perché è dell'istanza: il blocco sopra
si copia verbatim, questi due elenchi si riscrivono. Il secondo non si lascia vuoto: finché non
nomina niente, questa sezione dice solo cosa il repo copre, che è la metà che non decide.

- **Copre**: <i domini di materiale di questa funzione>.
- **Non copre**: <ciò che appartiene a un'altra funzione, e per ciascuna cosa il repo che la
  tiene>.

<!-- kit:normativo -->
## Dato personale: la soglia di questa org

**La regola dura**: nelle pagine overlay solo aggregati e riferimenti, MAI valori di
credenziali, e MAI dati personali oltre la soglia che **questa org** dichiara qui sotto.
Se un digest richiede dati fuori da quella soglia, non è un digest: resta in un file
cifrato.

La regola vale contro quella soglia e non contro una soglia universale. Il kit non la può
fissare: quale dato personale sia contenuto di lavoro e quale sia materiale che non
dovrebbe stare qui dipende dall'audience del repo, e l'audience la conosce chi la dichiara
nell'access matrix, non chi scrive lo strumento.

La soglia sta **in questo file** e non in un documento della root, perché questo repo è
self-contained: un function repo si può consegnare da solo, a chi la root non ce l'ha, e
una regola dura la cui eccezione è dichiarata altrove è una regola dura senza la sua
eccezione.

**Quello che il kit fissa è la direzione in cui la soglia non va spostata.** Su un repo
privato la cifratura protegge da un accesso al **remote** e da chi non ha la chiave, non da
chi nel team ce l'ha: cifrare materiale che il team deve leggere paga un prezzo certo —
senza chiave non si legge, e chi non legge non può nemmeno triaggiare — contro un rischio
che non è quello. Il presidio contro la diffusione va dove avviene la diffusione: alla
**pubblicazione** (un sito, un'app, un allegato, un dataset consegnato a un servizio
esterno), non all'ingresso e non a ogni commit.
<!-- /kit:normativo -->

**La soglia di questa org.** Quella qui sotto è il default del kit: adattala quando
istanzi, e se la cambi cambia questa lista, non il blocco qui sopra.

- si cifra **sempre**, come `.secret.`: credenziali, chiavi, token. **In una nota in chiaro il commit non
  li ferma**, salvo una chiave privata, e il controllo sul forge li trova tardi e non tutti: la regola la applica chi scrive;
- si cifra **caso per caso**, col livello di chi deve leggerlo: un documento davvero sensibile — NDA,
  M&A, lettera di licenziamento — che tenderà a vivere in un repo suo, scelto per audience;
- si cifra **per cartella intera**: nessuna; è un'eccezione, e si scrive qui col motivo;
- **non** si cifra: nomi di clienti, referenti e materiale di lavoro, in un repo privato
  la cui audience è dichiarata nell'access matrix ed è composta da chi quel materiale lo
  tratta per mestiere.

**Il default consigliato è cifrare il singolo file**, dal livello nel nome, e lasciare in chiaro il
resto: chi lavora qui senza la chiave, persona o agente, vede il contesto e sa che cosa chiedere.
`.secret.` lo apre chi ha la chiave di default; `.confidential.` chi riceve la chiave separata `confidential`, che
da quando esiste va data anche a chi ha la default, e finché non esiste vale la default. **Un nome cifra solo se il
`.gitattributes` ha la sua riga**: se `git check-attr filter -- x.confidential.pdf` risponde `unspecified`, il file
entra in chiaro. L'estensione resta in fondo (`contratto.secret.md` è coperto, `contratto.secret` no). Dove la
cifratura non è accesa (di norma `git ls-files .git-crypt` è vuoto) il pre-commit rifiuta un file così, sui
cloni con gli hook attivi. Il prezzo di questa scelta, e la scheda in chiaro che accompagna un file
cifrato, stanno in fondo a `.claude/rules/intake.md`.
