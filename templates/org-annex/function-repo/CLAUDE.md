# CLAUDE.md (<org>/kb-<function>)

Function repo <function> dell'org **<org>**: <descrizione dei domini dati>, più
l'harness operativo (`tools/`, `credentials/`, skill `<org>-<function>-ops`,
eventuale `.mcp.json`).

## Node ownership
- Primary: <primary-node> (`<path-umbrella>/<function>`)
- Secondaries: <nodi mirror> — lettura (con chiave git-crypt esportata se serve);
  le scritture passano dal primary o da branch `u/*`/`agent/*` pushati al remote

<!-- kit:normativo -->
## Content ownership

Il node ownership dice **da quale macchina si scrive**. Questa sezione dice **chi decide che cosa
è vero** in questo repo: chi riconcilia le incoerenze e giudica se il contenuto è corretto. Sono
due domande, e le risposte possono essere due persone diverse.

La dichiarazione è la riga subito sotto questo blocco, **fuori dal blocco** perché è di questo
repo, e porta **un nome di persona, non un ruolo**. Se la riga manca il repo non ha dichiarato
nessuno, e va scritta: il blocco da solo non dichiara niente. Quando quella persona lascia il
ruolo la riga si riscrive, e con lei cambia la risposta per ogni documento che non ne dichiara una
propria. **Nessuno strumento verifica il nome**: uno giusto e uno sbagliato hanno la stessa forma.
<!-- /kit:normativo -->

- **Content owner**: <content-owner>

<!-- Due righe facoltative, da aggiungere qui sopra solo se servono: vengono dall'esperienza di
una sola istanza e non sono una regola.
Seconda linea: quale parte del contenuto decide un'altra persona, e il suo nome. I curati di
quella parte dichiarano quel nome in `owner:`.
Delega: a chi è delegato l'esercizio del ruolo, da quando, e che si revoca con una riga scritta
qui. Una decisione presa sotto delega porta una riga cercabile che lo dice; la riga del content
owner e gli `owner:` non cambiano, perché nominano chi possiede il ruolo, non chi lo esercita.
Il prezzo va nominato: chi propone e chi decide diventano la stessa persona. -->

## LLM-wiki overlay (strato 2)

Questo repo porta un overlay LLM-wiki **per function repo**. Le regole operative
complete sono QUI sotto: questo file è self-contained, per lavorare in questo repo non
serve altro. (I razionali di design vivono nella documentazione di architettura
dell'org, **non distribuita con questo repo**: chiedila all'owner se ti serve il
perché, non il come.)

- Layout tier-root: `index.md` (catalogo; **index-first**: leggilo prima di ogni
  query/ingest), `log.md` (append-only, prefisso `## [YYYY-MM-DD] <op> | <titolo>`;
  vocabolario degli `<op>` sotto),
  entity/concept page in `people/`, `orgs/`, `concepts/` (create on demand).
- **Domini di scrittura**: gli agenti scrivono SOLO `_raw/` (originali da ingerire,
  creata on demand) e l'overlay (`index.md`, `log.md`, `people/`, `orgs/`,
  `concepts/`). Lo strato curato (domini dati, README, tools) lo scrive l'umano o
  passa da review.
- **Vocabolario degli `<op>` del journal** (elenco **estendibile**: chi conia un valore
  nuovo lo aggiunge qui, cosi' il prossimo lo trova invece di reinventarlo; un campo che
  ognuno riempie a intuito e' un campo libero travestito da strutturato):

  | `op` | quando |
  |---|---|
  | `init` | l'overlay o un'area nascono |
  | `seed` | materiale nuovo entra nel repo |
  | `ingest` | fonti esaminate e indicizzate (porta la riga `coverage:`) |
  | `finding` | si scopre qualcosa che non si sapeva |
  | `verify` | si conferma sul campo qualcosa che si supponeva |
  | `correction` | una voce precedente diceva il falso: corregge il **record** |
  | `fix` | si e' cambiato qualcosa nel repo o nella configurazione: cambia la **cosa** |
  | `decision` | si e' deciso, e la decisione vincola il seguito |
  | `comms` | comunicazione verso l'esterno del repo |

- **L'overlay LINKA, non duplica**: le pagine puntano allo strato 0/1 via
  wikilink/path; mai copiarne il contenuto.
- **Confine del grafo = questo repo.** Mai wikilink cross-repo; i riferimenti ad
  altri function repo sono seam espliciti (`repo + path`), non link del grafo.
- **Privacy dell'overlay**: l'overlay è in chiaro; i domini dati (`<domain>/**`)
  sono dichiarati git-crypt, e si cifrano dal secondo stadio in poi. Cosa può comparire in una pagina overlay lo dice la regola dura,
  che sta sotto «Dato personale: la soglia di questa org», in questo stesso file.
- **Granularità**: pagine per concetti, serie/formati ricorrenti ed entità durevoli,
  con aggregati; MAI una pagina per singolo record: i record restano strato 0/1 e le
  pagine li linkano.
- **Coverage watermark**: ogni voce `ingest` in `log.md` termina con una riga
  `coverage: <sha>` = HEAD del repo al momento dell'esame delle fonti. Controllo
  incrementale, eseguibile qui senza altri strumenti:
  `git diff --name-only <ultimo coverage>..HEAD` sui path di strato 0/1 (esclusi overlay
  e harness); i domini mai ingeriti sono i marker "(non ancora indicizzato)" in
  `index.md`. Lo script che automatizza il controllo è `ingest-audit`, e viaggia col kit,
  non con questo repo: si esegue dal clone del kit sulla radice di questo.
- `log.md` ha `merge=union` (`.gitattributes`): journal append-only multi-writer.
  Non combinare union con file cifrati: un overlay cifrato (es. repo admin/finance)
  rinuncia allo union.

## Strati 0/1 in questo repo

- `<domain>/` — data lake di dominio (git-crypt): input del grafo.
- `tools/`, `credentials/`, `.mcp.json`, `.claude/skills/` — harness operativo, non
  conoscenza: fuori dal grafo.

<!-- kit:normativo -->
## Che cosa questo repo dichiara di sé

Tre controlli del kit non sanno niente di questo repo e glielo chiedono: le regole non stanno
dentro di loro, stanno qui, in tre file per-repo nella radice. Rispondono a domande diverse e si
scrivono nello stesso momento, perché il lettore è uno solo. **E che lo siano stati lo verifica
un quarto controllo, `rules-audit`**, che non legge il repo ma i tre file fra loro: una pagina
dichiarata su un asse solo esce pulita da tutti e tre, perché due non la stanno guardando, e il
suo rilievo nomina il file e l'asse che gli manca.

    .frontmatter-rules    quali chiavi le note devono portare
    .index-rules          dove sta l'indice e quali file sono pagine dell'overlay
    .deixis-rules         quali file sono strato curato, cioè testo che non porta la propria data

**Senza dichiarazione lo strumento esce 3 e stampa NON HO GUARDATO**, non 0. È la differenza
che regge tutto il resto: un controllo che evapora in silenzio si legge come un pass, quindi
l'assenza dei tre file non è uno stato pulito, è uno stato non misurato. Il commento in testa a
ciascuno dice la sintassi; qui c'è che cosa dichiarare e quando cambiarlo.

**I quattro controlli si eseguono prima di committare**, accanto a quelli che già si eseguono
sui riferimenti e sul confronto col template. Il kit li mette nella lista di comandi della skill
del ciclo di lavorazione di un blocco; **una skill riscritta da questa org non li eredita**,
perché quella lista non è testo normativo e nessuno strumento la confronta: se la vostra è
riscritta, i quattro comandi si aggiungono a mano, una volta.

Si leggono come gli altri, su più di una cifra: zero rilievi non basta se accanto c'è una regola
`INUTILE`, e nessuno dei due conteggi vale niente se il perimetro è zero.

**E come gli altri si eseguono dopo il primo commit**, perché anche loro chiedono a git quali
file esistono: su un repo appena creato `git ls-files` è vuoto, e allora le regole che
presidiano benissimo escono `INUTILE` e l'indice dichiarato risulta «non un file versionato del
repo». Non c'è niente da correggere in quello stato: è troppo presto, ed è uno dei due casi in
cui un rosso di questi strumenti non chiede nulla.

**L'altro caso è il 3 di `.deixis-rules` su un repo che una pagina curata non ce l'ha
ancora**, ed è lo stato normale di un function repo appena nato: le cartelle di pagine nascono
col primo ingest, e le cartelle di dominio col primo materiale. Diventa 0 quando dichiari la
prima area, e un'area
si dichiara **dopo** la passata sull'esistente e non prima: uno standard non blocca su un corpus
che lo precede, e un elenco di rilievi su testo che nessuno ha ancora riletto è il modo in cui un
controllo appena prescritto si smette di eseguire.

**L'ontologia e l'harness li dichiara il kit, il resto lo dichiari tu.** Le righe che ogni repo
costruito su questo template porta uguali e **attive** sono tre, e sono quelle che il kit può
scrivere perché riguardano ciò che spedisce lui: il frontmatter dell'`index.md` (`type`, `title`,
`updated`), quello di ogni `SKILL.md` (`name`, `description`), e l'`index.md` come indice
dell'overlay. Le chiavi dello **strato curato** no, e nemmeno il suo perimetro: sono di questo
repo, e nessuno che non conosca il tuo dominio può scriverli al posto tuo. È la ragione per cui
`.deixis-rules` arriva senza nessuna area dichiarata.

**Quelle righe adesso te le confronta `template-check`**, e nel template stanno dentro un blocco
`kit:normativo` scritto con la sintassi di commento del file. Confronta **solo** quelle: ciò che
scrivi tu fuori dal blocco non è mai una divergenza, ed è il motivo per cui questi file esistono.
Copiando il file come sta i marcatori arrivano anche nella tua copia, e ci stanno bene: sono
commenti per gli strumenti che lo leggono, e dicono a chi lo edita quali righe vengono dal kit.
Non sono però **pretesi** — il confronto è sulle righe — quindi un repo che li toglie, o che è
stato materializzato prima che esistessero, non diverge per questo. Prima nessuno le guardava —
lo strumento del frontmatter esce 0 perché la regola che avrebbe prodotto il rilievo non è
dichiarata, e `template-check` usciva 0 perché quel file non lo apriva: due verdi accanto a un
controllo che non c'è.

**`fresh` dice che una data di revisione non può essere più vecchia del proprio file.** Un
documento che entra in un commit portando ancora `updated:` o `last_reviewed:` di prima afferma
il falso su se stesso, e il valore di riferimento lo chiede a git: **oggi** se il file ha
modifiche non committate — che è lo stato in cui il controllo gira, prima del commit — e la data
dell'ultimo commit che lo ha toccato **esclusi i rename puri** se il file è pulito: uno
spostamento di cartelle non ti chiede di dichiarare riviste le pagine che ha mosso. «Rename puro»
è quello che git classifica come tale, e due spostamenti che non lo sono — uno **scambio** di due
nomi, un `chmod +x` — muovono ancora la data. Sono i bordi della promessa, e sbagliano verso il
rumore.

**Il kit la spedisce COMMENTATA, e va tolto il cancelletto.** Questa è l'unica riga del kit che
nessuno strumento ti ricorda, e la ragione è che sta dietro un `#`: una riga commentata non è una
riga che ogni istanza porta uguale, quindi resta fuori dal blocco confrontato. La riga
`/index.md    fresh     updated` sta in `.frontmatter-rules` dietro un `#`, perché nel template
l'`updated` dell'`index.md` è ancora un segnaposto e non una data: con la riga attiva, un repo
appena istanziato uscirebbe 1. Toglilo dopo aver messo in `index.md` una data vera, cioè quella
del commit con cui lo togli. Sui tuoi documenti curati la riga la scrivi tu, ed è la stessa
forma.

**Le tre condizioni dell'overlay danno tre esiti diversi, e vanno riconosciuti prima di leggere
un verdetto.** Un overlay **popolato** produce il controllo vero, cioè zero o le pagine orfane e
le voci morte che ci sono. Un overlay **inizializzato e vuoto** — `index.md` e `log.md` ci sono,
nessuna pagina è ancora nata — produce `VUOTO` e uscita 0: è uno stato legittimo, e la riga
esiste perché «nessun rilievo» non si legga come «ho guardato e va bene». Un repo **senza
overlay** non ha `.index-rules` affatto, e l'uscita 3 lì è la risposta giusta, non un guasto da
sistemare.

**Una cartella di pagine si dichiara quando nasce, non prima.** `concepts/`, `people/` e
`orgs/` si creano col primo ingest, e dichiararle prima costa una riga di rumore a ogni giro:
in `.frontmatter-rules` un glob che non combacia con nessun file versionato esce `INUTILE`; in
`.index-rules` esce `INUTILE` un prefisso vuoto **accanto a uno che pagine ne ha**, mentre se a
non selezionare niente è la regola intera l'esito è `VUOTO`, che è lo stato e non un rilievo. Un
controllo appena prescritto che comincia stampando rumore è un controllo che qualcuno spegnerà.
Vale nei due versi: il prefisso di una cartella che si è svuotata si toglie.

**Nel `.frontmatter-rules` la barra iniziale non è un vezzo.** Il glob ha la sintassi di
`.gitignore`, dove un pattern senza barra combacia col **nome** del file a qualunque
profondità: `index.md` nudo prende anche ogni `_raw/<lotto>/index.md`, che di frontmatter non
ne ha per costruzione, perché lo strato 0 riproduce e non afferma. Fa **un rilievo per lotto**,
su documenti che non hanno niente che non va, e il conto cresce a ogni deposito.

**Che cosa i tre file non sono.** Non sono documenti curati e non sono contenuto: sono
dichiarazioni di configurazione, e le scrive chi possiede il repo insieme a chi decide
l'ontologia, mai un agente per conto suo. E non si copiano da un altro repo: due repo della
stessa org hanno strati curati diversi, e una copia è sbagliata dal primo documento che il
secondo repo scrive e il primo no.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Perimetro

Che cosa di questa org sta qui dentro, e che cosa no. Viene prima di ogni altra regola di questo
file: le sezioni sotto dicono **come** entra una cosa e sotto quale regime, questa dice **se** è
di questo repo.

**Il perimetro si dichiara qui, e non solo nell'handbook dell'org**, e la ragione è meccanica: il
reviewer del review gate ha davanti **questo file** e non l'handbook, quindi è l'unico posto in
cui una riga di perimetro diventa citabile. Senza, un diff che porta materiale fuori perimetro è
contestabile solo con un'impressione, e un'impressione non regge contro un verdetto.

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
non si ha in clone, e per la stessa ragione.

**Aprire un repo nuovo non è una risposta a questa domanda**, ed è l'errore che sembra prudente:
ogni repo è un muro nel grafo, perché il confine del grafo è il repo e i riferimenti fra repo sono
seam che nessuno strumento risolve. Un materiale che non ha casa qui va nel repo che ce l'ha, o in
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
Se un digest richiede dati fuori da quella soglia, non è un digest: resta nel dominio
cifrato.

La regola vale contro quella soglia e non contro una soglia universale. Il kit non la può
fissare: quale dato personale sia contenuto di lavoro e quale sia materiale che non
dovrebbe stare qui dipende dall'audience del repo, e l'audience la conosce chi la dichiara
nell'access matrix, non chi scrive lo strumento.

La soglia sta **in questo file** e non in un documento della root, perché questo file è
self-contained: un function repo si può consegnare da solo, a chi la root non ce l'ha, e
una regola dura la cui eccezione è dichiarata altrove è una regola dura senza la sua
eccezione.

**Quello che il kit fissa è la direzione in cui la soglia non va spostata.** Su un repo
privato la cifratura protegge da un accesso al **remote**, non dal team, che la chiave ce
l'ha per definizione: cifrare materiale che il team deve leggere paga un prezzo certo —
senza chiave non si legge, e chi non legge non può nemmeno triaggiare — contro un rischio
che non è quello. Il presidio contro la diffusione va dove avviene la diffusione: alla
**pubblicazione** (un sito, un'app, un allegato, un dataset consegnato a un servizio
esterno), non all'ingresso e non a ogni commit.
<!-- /kit:normativo -->

**La soglia di questa org.** Quella qui sotto è il default del kit: adattala quando
istanzi, e se la cambi cambia questa lista, non il blocco qui sopra.

- si cifra **sempre**: credenziali, chiavi, token;
- si cifra **caso per caso**: un documento davvero sensibile — lettera di licenziamento,
  NDA, M&A, due diligence — che comunque tenderà a vivere in un repo suo, scelto per
  audience prima ancora che per cifratura;
- **non** si cifra: nomi di clienti, referenti e materiale di lavoro, in un repo privato
  la cui audience è dichiarata nell'access matrix ed è composta da chi quel materiale lo
  tratta per mestiere.

Il rimedio per-file è il suffisso `.secret.`, e `.gitattributes` lo porta come
`*.secret.*`: vale quindi anche sui binari, che finché il pattern era markdown-only non
avevano nessun rimedio per-file. Vale nei repo che hanno acceso la cifratura: prima, sui
cloni con gli hook attivi, un file così chiamato viene rifiutato al commit, perché
entrerebbe in chiaro. È la ragione per cui cifrare una cartella intera non è
mai la sola uscita disponibile. Il punto finale è parte del suffisso: `contratto.secret.pdf`
è coperto, `contratto.secret` no.

<!-- kit:normativo -->
## Ingresso di materiale

Come entra qui dentro un file che viene da fuori. I passi sono deterministici: nessuno
chiede un giudizio, e dove una decisione va presa il passo dice a chi tocca invece di
lasciarla al momento.

**La prima domanda non è dove va: è se deve entrare.** Le decisioni sono tre e non due, e questa
viene prima delle altre: un materiale di audience ovvia e non riservato passa sia l'audience sia
la sensibilità senza che niente lo fermi, anche quando non dovrebbe entrare affatto. La domanda è
una sola:

> **Congelato, vale ancora?**

Un **documento** congelato continua a dire una cosa vera, e resta leggibile e verificabile per
anni: entra, ed è materiale come ogni altro; le sue revisioni le governa il rilevamento della
deriva. Un **registro** il cui valore è **essere corrente** — chi è stato contattato, a che stadio
sta una trattativa, quale richiesta è aperta — congelato non vale niente: il sistema che lo tiene
ne è il proprietario. Una sua copia qui dentro sarebbe stantia il giorno dopo, e sarebbero due
fonti che divergono in silenzio.

**Il test che viene in mente da solo non funziona**, e va saputo prima di riscoprirlo: *qualcuno
lo aggiorna là, e la sua modifica non passa da una PR*. È vero di **ogni** sorgente, compresa
quella da cui questa org importa per decisione esplicita: come criterio escluderebbe tutto, e
contraddirebbe la regola che dice di acquisire.

**Un secondo segnale, quando il primo lascia dubbi**: il materiale ha una **macchina a stati** che
un altro strumento possiede — fasi di una pipeline, stato di un ticket, avanzamento di una
pratica? Allora quello strumento ne è il proprietario.

**Non è lo strumento a decidere, è la specie del materiale**: nello stesso strumento convivono le
due specie, ed è il caso normale. **E l'esclusione è del registro, non del contenitore**: sotto il
ramo che tiene un registro ci stanno documenti, e quelli entrano come qualunque altro. Chi applica
la regola al ramo intero li perde, e non se ne accorge, perché non li ha mai elencati.

**Cosa entra al posto di un registro**, e sono due cose diverse:

- uno **snapshot datato**, quando è l'evidenza di una decisione che questo repo tiene: congelato
  in `_raw/` come ogni altro originale, e non «tanto per averlo»;
- il **derivato** che afferma qualcosa su quel materiale — un caso, una lezione, una metrica — e
  che lo **cita** invece di copiarlo.

Mai il registro. La seconda è quella che vale: perché quel contratto si è vinto, quale obiezione è
tornata sei volte, quale prezzo ha tenuto. Sono cose che il sistema di record non conserva, e che
una copia delle sue righe non contiene.

Un materiale che non entra lascia comunque traccia: la voce di journal di quel giro lo porta fra i
file considerati e non entrati, con il motivo, nella forma che questa sezione descrive più sotto.

**Lo staging è uno solo, e non sta qui**: sta nella root dell'umbrella, in `_triage/`,
dove è gitignored. È lì apposta, perché chi riceve un documento spesso non sa ancora a
quale audience appartiene, e quella è esattamente la decisione che il triage prende. Uno
staging per function repo la chiederebbe prima, cioè annullerebbe il triage.

**Il materiale che viene da fuori atterra in `_raw/`, sempre**, mai direttamente nello
strato curato. La cura — estratto, sintesi, scheda — è un file **nuovo** che linka
l'originale. Non è pedanteria d'archivio: il confronto con lo strato 0 è il criterio
principale di ogni review di fedeltà, e se l'originale non entra non c'è contro cosa
verificare.

**Un audio non entra come audio.** La soglia di sensibilità si decide contro il contenuto, e il
contenuto di un audio non si legge: la classificazione, che è un passo obbligatorio, non si può
fare. La trascrizione viene quindi **prima** dell'ingresso, e un audio non ancora trascritto non
si deposita «intanto»: resta nello staging e si produce una richiesta a chi possiede il repo,
come per un file la cui destinazione è un repo che non si ha in clone.

**La classe non è un'estensione**: è il materiale il cui contenuto è **parlato e non si legge**.
Una registrazione di schermo narrata ci ricade come ci ricade un file audio puro; un video muto
no. Detta per estensione, la regola lascerebbe fuori proprio la forma in cui questo materiale
arriva più spesso.

Trascrivere non è un mestiere di questo repo, e qui non c'è nessuno script che lo faccia.
Quello che questo repo pretende è il **contratto**: cosa deve essere vero del testo perché
possa entrare in `_raw/`. Quattro cose sul file, una sullo strumento che lo produce.

1. **Meccanica.** È l'output del servizio riflusso in paragrafi, non una riscrittura né un
   riassunto. Disfluenze, eventi audio e rese incerte restano dove il servizio le ha messe:
   toglierle è una lavorazione, e un file lavorato non rappresenta più la risposta.
2. **Mai editata.** Correggere a mano un nome proprio reso male è il momento in cui il file
   smette di rappresentare la risposta, e lo fa senza lasciare traccia. Chi trova una resa
   sbagliata **rifà l'estrazione** con l'elenco dei termini corretto.
3. **Dichiara nel proprio corpo la derivazione**: **quale originale rende**, motore, modello,
   lingua, la somma di controllo della risposta archiviata, e **l'identità del vocabolario di
   dominio passato**. Nel corpo del file, non in un documento accanto che si perde e non nella
   testa di chi ha lanciato il comando. La prima voce è quella che si dimentica: un lotto ha
   più originali, e un derivato che non dice quale rende non si può confrontare con nessuno. **Ogni somma si scrive col nome dell'algoritmo accanto al valore**:
   quale algoritmo lo decide chi trascrive, ma due somme di cui non si sa come sono state
   prodotte non si possono confrontare, ed è tutto ciò per cui esistono.
4. **L'autorevole resta l'audio.** Il testo è la sua resa, non la fonte: chi trova una
   discordanza rifà l'estrazione invece di emendare il testo.

E la proprietà che si chiede allo strumento, qualunque sia: **deve rifiutarsi di scrivere se
non ha riprodotto la risposta del servizio.** È l'unica cosa che distingue una trascrizione
da una parafrasi plausibile, e si verifica senza sapere quale motore ci sia dietro.

**L'identità del vocabolario, non l'elenco.** Il punto 3 chiede la somma di controllo del
file che contiene i termini passati e dove quel file vive; non i termini. Due trascrizioni
dello stesso audio fatte con vocabolari diversi non sono distinguibili — la risposta del
servizio non riporta i parametri della richiesta — e due somme diverse le distinguono.
Incollare l'elenco lo replicherebbe invece in ogni file, e **un elenco di termini è un
magnete**: sono i nomi che si è avuto paura che il motore sbagliasse, non il soggetto del
testo, quindi molti non compaiono nel testo affatto e chi li cerca trova file che di quel
termine non parlano.

Tre cose rendono il punto applicabile, e senza una qualsiasi delle tre non lo è:

- **la somma si calcola sul file intero che è l'input del comando**, non su una sua copia e non
  su una parte scelta. Un elenco di termini ha quasi sempre dei commenti, e il comando che lo
  passa al servizio può scartarli: la somma resta quella del file, perché il file è ciò che si
  ritrova e la selezione è ciò che cambia quando cambia il comando. Due copie della stessa
  lista, poi, divergono al primo termine aggiunto, e a divergere è quella che nessuno esegue;
- **l'elenco è un file versionato.** La somma dice se due derivati sono nati con lo stesso
  vocabolario; a dire *quali* termini erano è la storia di quel file, e senza versione non
  c'è storia;
- un identificatore diverso dalla somma va bene se lo **produce un comando** a partire
  dall'elenco. Una versione che qualcuno incrementa a mano no: cambia quando ci si ricorda,
  e il caso da cui questa regola nasce è quello in cui nessuno ha motivo di ricordarsene.

**Quando l'originale non è versionabile, il suo manifest ne prende il posto.** L'audio è
grande per natura, e decidere di non versionarlo è il caso normale, non quello limite.
Allora in `_raw/` entra il **manifest del lotto**: un file che per ciascun originale porta la
somma di controllo, la casa canonica dove l'originale vive, e quanto basta a riconoscere che
il file trovato là è quello — durata e dimensione — sotto un **identificatore che seleziona un
originale solo**, perché il nome con cui il derivato dichiara ciò che rende deve pescare una
riga e non due. La trascrizione sta accanto a quello, e la
review di fedeltà torna ad avere un oggetto, che è la ragione della regola qui sopra e non la
sua lettera.

Non compra tutto, e vale saperlo: il manifest non è l'audio. Una review fatta contro il
manifest verifica che il derivato dichiari da dove viene e che l'originale sia ritrovabile e
riconoscibile; **non** verifica il testo contro il parlato. Quella la fa solo chi riascolta,
ed è la ragione per cui il punto 4 dice che l'autorevole resta l'audio.

**Cosa si può correggere di un derivato già depositato.** Il corpo no, mai: è il punto 2.
**La sua intestazione sì**, a una condizione: la correzione deve rendere vera una
dichiarazione su una derivazione **già avvenuta**. Aggiungere la somma del vocabolario con
cui quel file è nato è questo, e non è un'edizione della trascrizione, perché l'intestazione
afferma sulla derivazione e non sul dominio di cui il testo parla. Cambiarla per descrivere
una derivazione **diversa** non è una correzione: quella si rifà, e il file si sostituisce.
Una passata del genere chiude con una voce di journal `fix`, che cambia la cosa, non
`correction`, che corregge il record.

Questa è l'unica deroga a «lo strato 0 è immutabile», e vale la pena dire **contro cosa**, o
la si allarga al primo caso comodo. Un originale non si tocca mai, nemmeno per rinominarlo. Il
**corpo** di un derivato non si tocca mai, perché è la riproduzione. Solo la sua
**intestazione** si corregge, e solo perché un derivato non è arrivato da fuori: lo ha
fabbricato questo repo, e l'intestazione è l'etichetta che ci ha messo sopra. Il nome del file
resta fuori dalla deroga in tutti e tre i casi, perché il nome è come il file si ritrova.

**Il materiale che arriva da un sistema, e non da una persona, dichiara la propria provenienza nel
proprio corpo.** Vale quando l'originale vive in un sistema che ha un'identità e una revisione — un
workspace di documenti, un drive, un tracker — e non per un file ricevuto per posta o consegnato a
mano, che né l'una né l'altra ce le ha. Il front-matter porta due famiglie di campi, e la
distinzione fra le due vale più dell'elenco.

**`source_*` è macchinario condiviso, e il set è chiuso.** Ci lavorano l'indice di ciò che è già
entrato e il rilevamento della deriva, che sono gli stessi per tutte le sorgenti: quei nomi non
possono quindi parlare di una sorgente sola. Sono `source_kind`, `source_instance`, `source_id`,
`source_revision`, `source_url`, `source_title`, `source_ancestors`, `source_children`.

**`retrieved_*` è il verbale di una lettura, e il set è aperto.** Può portare il vocabolario della
sorgente, **a condizione che nessuno strumento condiviso ci dipenda**: `retrieved_at`,
`retrieved_by`, `retrieved_endpoint`, `retrieved_api_version`, `retrieved_truncated`, più ciò che
quella sorgente richiede.

**`source_instance` è il campo che non viene in mente e che serve di più.** Un identificatore è
unico **dentro** un'istanza della sorgente, quindi un indice chiavato sul solo id **collide in
silenzio** il giorno in cui arriva la seconda istanza dello stesso sistema: non sbaglia
rumorosamente, restituisce l'oggetto sbagliato. Un workspace aziendale accanto a uno personale è
il caso normale, non quello esotico.

Tre vincoli sull'ordine e sulla forma, e nessuno dei tre è cosmetico:

- **il marcatore di revisione si legge prima del contenuto.** Se l'oggetto cambia fra le due
  letture, il marcatore in mano è più vecchio del contenuto e la deriva **sovra**-segnala, che è
  innocuo; nell'ordine opposto il marcatore copre una modifica che il contenuto non ha, e quella
  modifica non sarà segnalata mai più. Senza questa riga chi implementa ha una probabilità su due
  di scegliere la direzione che perde;
- **l'indice di ciò che è già entrato si deriva dai file depositati, non si mantiene.** Un elenco
  a parte diverge dal primo deposito che nessuno gli riporta;
- **il lotto è piatto.** Rispecchiare in cartelle la gerarchia della sorgente sarebbe una copia
  *parziale* di ciò che `source_ancestors` dice per intero, e una copia parziale si legge come
  completa; in più renderebbe impossibile importare prima una foglia e poi il suo genitore senza
  **spostare** file, che sullo strato 0 è vietato.

Quello che questo repo pretende è il contratto, non lo strumento: come il materiale arrivi fin qui
non è un suo mestiere, e un file che porta questi campi si può confrontare con la propria sorgente
chiunque ce l'abbia portato.

**La classificazione di sensibilità è un passo obbligatorio**, e si decide contro la
soglia che questo repo dichiara sotto «Dato personale: la soglia di questa org». Due
precisazioni senza cui la regola spinge dalla parte sbagliata, ed è successo:

- il dubbio che fa fermare è quello che **resta dopo aver guardato il file**. «Non l'ho
  classificato» non è un dubbio: è il passo saltato, e cifrare per non farlo è la
  negazione del triage;
- quando il dubbio resta non si indovina e non si cifra per prudenza: **si chiede a chi
  possiede il repo**. Un file che sembra chiedere cifratura e non rientra nella soglia è
  una domanda, non una decisione del triage.

**Prima di scrivere sotto un pattern cifrato si verifica di avere la chiave di quel
pattern**, non «di questo repo»: la chiave è per pattern, e un clone sbloccato con la sola
chiave root deposita in chiaro sotto il pattern di una chiave con nome. Due passi sul path
di destinazione, da eseguire **prima** di scrivere; funzionano su un path che non esiste
ancora, ed è la proprietà che ne fa una porta invece che un rilevatore a cose fatte:

```sh
f=$(git check-attr filter -- "$dest" | sed 's/.*: //')
[ "$f" = unspecified ] || git config --get "filter.$f.clean" >/dev/null
```

Il primo dice **quale** filtro dichiara quel path, che è l'unica cosa che `check-attr` sa
dire; il secondo dice se quella chiave c'è, leggendo la configurazione del clone. Lo
`status` di git-crypt non sostituisce nessuno dei due: su un clone non sbloccato e pulito
esce 0 e stampa il file come cifrato, che è vero del blob committato e muto sullo stato
del clone, e diventa 1 solo **dopo** `git add`, quando il testo in chiaro è già
nell'indice.

**Dopo aver depositato sotto un pattern cifrato, la verifica che conclude**, sul blob
nell'indice e non sul file. Vuole `bash`:

```bash
while IFS= read -r -d '' f; do
  git check-attr --cached filter -- "$f" | grep -q 'filter: git-crypt' || continue
  [ "$(git cat-file -p ":0:$f" | head -c 10 | od -An -tx1 | tr -d ' \n')" = 00474954435259505400 ] || echo "IN CHIARO: $f"
done < <(git diff --cached --name-only --diff-filter=d -z)
```

Cinque accorgimenti, e nessuno è cosmetico: ognuno è un modo in cui questo comando
smette di misurare quello che sembra misurare.

- **`check-attr --cached` in testa** restringe ai path che dichiarano un filtro git-crypt,
  letto dal `.gitattributes` nell'index, cioè quello che il commit scrive: senza `--cached`
  una modifica non staged a quel file farebbe saltare un blob staged dichiarato. Senza,
  il comando stampa una riga per **ogni** file legittimamente in chiaro — e con la
  soglia qui sopra sono quasi tutti. Un allarme che urla su ciò che è corretto smette di
  essere letto. Il confronto è per sottostringa apposta, così prende anche
  `filter: git-crypt-ops`, cioè le chiavi con nome.
- **`--diff-filter=d`** toglie le cancellazioni: su un path rimosso dall'indice
  `git cat-file` non ha nessun blob, esce `fatal:` e il file finisce fra quelli in chiaro.
- **`-z`**: senza, git **cita** i path con caratteri non-ASCII, quindi il loop non li
  vede e il controllo esce «zero file in chiaro» avendone esaminati zero. Un verde vuoto,
  che è il guasto peggiore perché si legge come un successo.
- **`:0:` davanti al path**: è l'entry dell'index allo stadio 0; con il solo `:` un path che
  comincia con una cifra e due punti (`2:z.md`) viene letto come lo stadio 2 del file `z.md`,
  e `cat-file` fallisce segnalando in chiaro un file che non lo è.
- **`od -An -tx1` sui dieci byte esatti**: il magic di git-crypt è `\0GITCRYPT\0`, e una
  sostituzione di comando non sa tenere i byte nulli né gli a capo in coda. Confrontare il
  testo che resta dopo averli tolti accettava un file in chiaro che comincia con `GITCRYPT`
  seguito da un a capo, cioè un falso negativo; i dieci byte in esadecimale no. È la stessa
  misura che il pre-commit del kit fa su ogni file dichiarato.

Il primo passo riduce il rumore e non garantisce niente: `check-attr` risponde
`git-crypt` anche su un clone che la chiave non ce l'ha. A decidere è il secondo.

**Cosa è cifrato in questo repo si misura, non si deduce**: lo dicono i due comandi qui
sopra sui path che stai per depositare. Se lo strato 0 è in chiaro — ed è il caso finché
la soglia di questo repo non dice altro — il controllo di ingresso risponde `unspecified`
su quei path, ed è l'esito atteso, non una falla.

**Il triage non è un permesso di scrittura: è un modo di preparare una PR.** Produce
commit sul proprio branch e una PR; `main` resta raggiungibile solo dal gate, che continua
a fare tutto quello che già fa.

**Una voce di journal per ogni ingresso, e nessun registro parallelo.** Si usa `log.md`
con `op` `seed`, **una voce per sessione di triage e per repo di destinazione**, con
l'elenco dei file. Non una per file: il dettaglio per file sta nel diff del commit, e git
è la fonte della provenienza, che non si duplica. Se un giro di triage atterra in due
function repo, sono due voci, una per repo. `seed` e `ingest` restano due momenti diversi:
il triage chiude con `seed`, l'indicizzazione che porta il materiale nell'overlay chiude
con `ingest` e il suo watermark. Un triage che scrivesse `ingest` mentirebbe al conteggio
di copertura.

**La stessa voce porta i file considerati e non entrati**, uno per riga, con il motivo. Non
è una duplicazione del diff, è il suo complemento: git registra ciò che è entrato e non può
registrare ciò che non è entrato, quindi il journal è l'unico posto in cui un file scartato
può esistere. Le due forme si distinguono perché rispondono a domande diverse: **non entrato
affatto** — il motivo deve bastare da solo, non c'è nessun file da andare a leggere; **entrato
in `_raw/` e deliberatamente non promosso a curato** — il motivo più il path in `_raw/`, che
permette di rivedere la decisione invece di riprenderla da capo. «Deliberatamente» porta tutto
il peso: si registra una decisione presa, non l'assenza di una decisione, perché la cura è un
momento separato dal deposito e la maggior parte dello strato 0 sta legittimamente lì senza un
curato che la riassuma. La domanda a cui serve è una sola, ed è quella che si pone il triage
successivo: *questo file è già stato valutato?* Un'esclusione narrata in prosa non le risponde.

**Se la destinazione giusta è un function repo che non hai in clone, ci si ferma.** Si
produce una richiesta all'owner, invece di depositare «intanto» nel repo sbagliato: un
file entrato nel repo sbagliato resta nella history di quel repo. La richiesta **nomina la
destinazione e mai il contenuto**: la root è l'handbook clonato da ogni onboardato, cioè
l'audience più larga, e descriverci del materiale ristretto ne consegna una parte a tutti.

**Due cose che questo flusso incontra e che non sono decise.** Chi ci incappa scrive cosa
ha fatto nella sua voce di journal e non inventa una regola sul momento: una risposta
improvvisata qui ne diventerebbe una seconda casa, e le due sono aperte nella
documentazione di architettura dell'org, non distribuita con questo repo.

1. **Cosa succede rilanciando lo stesso file due volte**: su cosa si riconosce «lo stesso
   materiale», e cosa farne quando lo si riconosce.
2. **Quando lo strato 0 tiene anche una trascrizione diffabile di un binario d'ufficio** —
   un docx, un pdf, un foglio. Il caso che la sezione sull'ammissione decide è quello del
   documento che **congela una decisione**: non cambia più, quindi è una fonte e resta in
   `_raw/`. Quello che non è fissato è se valga la pena affiancargli lì dentro una
   trascrizione che si possa diffare e revisionare, e con quale fedeltà — finché non lo è,
   un documento che vincola il seguito può stare in un formato che nessuna review legge.
   **Per l'audio la domanda non è aperta**, ed è una classe diversa: lì il derivato non è un
   di più da valutare, è la condizione d'ingresso, e i suoi vincoli stanno sopra. (L'altro
   caso, il foglio che si continua a editare nel suo strumento, cambia eccome: lì la domanda
   è chi lo aggiorna, e la risposta è che lo fa qualcuno fuori di qui.)
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Cosa può stare nello strato curato, e come si scrive

Lo strato curato è l'unico dei tre in cui un documento **afferma** qualcosa per conto di
questo repo: lo strato 0 riproduce e non afferma, l'overlay linka e non duplica. Un
documento curato sbagliato non è un file di troppo, è una fonte di affermazioni false che
sembra autorevole.

### Ammissione

Una domanda decide, e può rifiutare:

> **Chi lo aggiorna quando cambia?** La risposta è un nome, non un ruolo. Se non c'è, il
> documento non entra nel curato.

**Il nome non ha bisogno di stare in ogni documento.** Un documento aggiornato dal content owner
dichiarato in questo file non deve ripeterne il nome. Un documento aggiornato da un'altra persona
dichiara quel nome nella chiave `owner:` del frontmatter, e vale il suo. Se questo file non
dichiara nessun content owner, il default non c'è: il documento dichiara un nome suo, o non entra.
**La domanda resta da porre per ogni documento**: il default risponde solo se la risposta è
davvero quella.

Ne contiene una prima, e va posta per prima perché smista la classe più numerosa: **cambia?**
Un documento che non cambia mai non è un curato senza manutentore, è una **fonte**, e le
fonti stanno in `_raw/`. Un verbale, una trascrizione, il recap di una riunione, un contratto
firmato, un report consegnato: nessuno di questi si aggiorna, per definizione.

**L'artefatto resta grezzo, la decisione che ha prodotto gradua.** L'artefatto sta in `_raw/`;
ciò che vincola il seguito diventa una voce di journal o un documento curato che linka
l'originale. Dare a questa classe una cartella dentro il curato non è la via d'uscita:
sarebbe un terzo strato senza audience dichiarata né ciclo di vita.

Restano tre domande, **di giudizio** e dichiarate come tali, che nessuno strumento può
verificare al posto di chi decide:

- **serve all'audience dichiarata di questo repo?** Non «a tutti»: qui la kb è partizionata
  per audience, e «utile a tutti» spinge il materiale verso il minimo comune denominatore,
  cioè contro l'asse su cui è costruita;
- **servirà ancora fra qualche tempo?**
- **è in scope con ciò che questo repo ospita?**

### Nome

**Un file curato porta il nome di ciò di cui parla, non quello dell'artefatto da cui è stato
derivato.** L'artefatto ha un nome perché è arrivato con quello; il file curato è nuovo, e il
suo nome è la prima cosa che qualcuno legge per decidere se aprirlo. Il nome dell'originale
non si perde: resta in `_raw/`, dove il materiale conserva il nome con cui è arrivato, e il
legame fra i due file lo porta il link che il curato dichiara verso l'originale.

**Adottare questa convenzione richiede una scelta esplicita fra due**, perché una convenzione
senza passata governa solo il futuro e lascia sbagliata la parte già sbagliata, con
l'aggravante che adesso sembra conforme:

1. **una passata sull'esistente**, che chiude con una voce di journal `fix`; oppure
2. **una dichiarazione** che la convenzione vale dai file nati dopo una certa data, scritta in
   questo file **fuori da un blocco normativo** — come la soglia di questa org, che per la
   stessa ragione sta fuori dal suo. Dentro no: un blocco si copia verbatim.

Le due case sono diverse apposta: la passata è un fatto e va nel journal, la dichiarazione
governa il seguito ed è norma, quindi va dove si consulta. La seconda è legittima. Quello che
non è ammesso è non scegliere: in quel caso il repo si comporta come la seconda e si racconta
la prima.

### Registro

Un documento curato è letto da chi non era presente quando è stato scritto, e da agenti che
non hanno nessun contesto oltre al file. Tre vincoli, e nient'altro:

1. **Nessun destinatario.** Non è indirizzato a qualcuno: niente saluti, niente «come
   concordato con te», niente seconda persona rivolta a una persona.
2. **Nessuna prima persona come autore.** Il documento non dice chi lo ha scritto nella
   propria voce: la provenienza la portano git e il journal, e non si duplica.
3. **Nessun deittico che abbia bisogno del momento in cui è stato scritto.** «Adesso»,
   «ieri», «il file allegato», «come dicevo sopra» riferito a fuori dal documento. Le date
   si scrivono come date.

**Il confine, e senza rompe il journal.** I tre vincoli valgono dove l'affermazione **non
porta con sé la propria data**. Dove la porta, «adesso», «da oggi» e la prima persona sono
corretti e spesso necessari: una cronaca senza il momento in cui è stata scritta non registra
niente. Le classi sono tre:

- una voce di `log.md`, che il suo prefisso data per costruzione;
- il materiale in `_raw/`, che è congelato;
- **un documento che porta la data nel proprio nome** — un audit, un verbale, uno snapshot: chi
  legge `2026-07-29-audit.md` la data ce l'ha prima di aprire il file, quindi «oggi» dentro quel
  testo si legge e vuol dire il 29 luglio. La clausola la implicava già e l'elenco non la
  nominava, e la differenza non è teorica: su un'istanza, sette deittici su nove stavano in un
  audit datato nel nome, e una passata alla lettera avrebbe peggiorato sette testi per
  sistemarne due.

I tre vincoli sono un elenco chiuso. Un registro che cresce diventa gusto, e una regola di
gusto si smette di applicare senza che nessuno lo dichiari.
<!-- /kit:normativo -->
