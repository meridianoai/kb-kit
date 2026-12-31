---
paths:
  - ".frontmatter-rules"
  - ".index-rules"
  - ".deixis-rules"
  - "concepts/**"
  - "people/**"
  - "orgs/**"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica uno
dei tre file di regole o una pagina di `concepts/`, `people/`, `orgs/`, e **dopo** la prima
scrittura, non prima: per dichiarare qualcosa su questo repo si apre prima il file che lo dichiara.
<!-- /kit:normativo -->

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
rumore. **Nemmeno cifrare, decifrare o ricifrare un file è rivederlo**, committato o no: la data non si
aggiorna, e lo strumento non segnala niente se il clone ha le chiavi per aprire le due versioni. Se non le
ha il rilievo esce, e dice che cosa fare.

**Il kit la spedisce COMMENTATA, e va tolto il cancelletto.** Questa è l'unica riga del kit che
nessuno strumento ti ricorda, e la ragione è che sta dietro un `#`: una riga commentata non è una
riga che ogni istanza porta uguale, quindi resta fuori dal blocco confrontato. La riga
`/index.md    fresh     updated` sta in `.frontmatter-rules` dietro un `#`, perché nel template
l'`updated` dell'`index.md` è ancora un segnaposto e non una data: con la riga attiva, un repo
appena istanziato uscirebbe 1. Toglilo dopo aver messo in `index.md` una data vera, cioè quella
del commit con cui lo togli. Sui tuoi documenti curati la riga la scrivi tu, ed è la stessa
forma.

**Le quattro condizioni dell'overlay danno quattro esiti diversi, e vanno riconosciuti prima di
leggere un verdetto.** Un overlay **popolato** produce il controllo vero, cioè zero o le pagine orfane e
le voci morte che ci sono. Un overlay **inizializzato e vuoto** — `index.md` e `log.md` ci sono,
nessuna pagina è ancora nata — produce `VUOTO` e uscita 0: è uno stato legittimo, e la riga
esiste perché «nessun rilievo» non si legga come «ho guardato e va bene». Un repo **senza
overlay** non ha `.index-rules` affatto, e l'uscita 3 lì è la risposta giusta, non un guasto da
sistemare. Un overlay **ritirato** — le pagine sono state tolte, `index.md` resta il catalogo del
curato — dichiara `index.md  catalog  concepts/` al posto della riga del kit: esce `CATALOGO` e
uscita 0, `RITIRATA` con uscita 1 se una pagina rientra sotto quel prefisso e `VOCE MORTA` se
l'indice ne nomina una che non c'è. `template-check` la accetta al posto della riga `pages`, con
una riga `catalog` per prefisso.

**Una cartella di pagine si dichiara quando nasce, non prima.** `concepts/`, `people/` e
`orgs/` si creano col primo ingest, e dichiararle prima costa una riga di rumore a ogni giro:
in `.frontmatter-rules` un glob che non combacia con nessun file versionato esce `INUTILE`; in
`.index-rules` esce `INUTILE` un prefisso vuoto **accanto a uno che pagine ne ha**, mentre se a
non selezionare niente è la regola intera l'esito è `VUOTO`, che è lo stato e non un rilievo. Un
controllo appena prescritto che comincia stampando rumore è un controllo che qualcuno spegnerà.
Vale nei due versi: il prefisso di una cartella che si è svuotata si toglie, e se era l'ultima
l'overlay è ritirato, e il prefisso passa alla riga `catalog`.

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
