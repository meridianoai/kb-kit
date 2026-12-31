# Il piano di un giro di cura

Il piano è il file che un umano legge e conferma, ed è l'unico input di scrittura di
`scripts/curate-page`. Il contratto è uno solo, e regge tutto il resto: **ciò che sta fra i
recinti è, byte per byte, ciò che viene scritto**. Non c'è nessun passaggio in cui la skill
«recepisce» una correzione a voce e riscrive, cioè nessun punto in cui ciò che è stato
confermato e ciò che finisce nei file possono divergere.

Vive **fuori dal repo di destinazione**, in una cartella temporanea: è un artefatto di sessione,
e un piano committato finisce nella history di un repo curato. Lo strumento rifiuta un piano che
sia un file versionato del repo su cui sta per scrivere.

Non si chiama «staging»: quella parola nel vocabolario del kit è già presa due volte, dal triage
e dalla pipeline di ingestion, e una terza le renderebbe illeggibili tutte e tre.

## La forma

Quattro voci. Ognuna è un titolo `##` seguito da un recinto, e il separatore fra il nome della
voce e il resto del titolo è un trattino lungo.

    ## pagina — policies/requisiti-onboarding-fornitori.md
    ```text
    ---
    type: source
    title: "Requisiti di onboarding dei fornitori"
    sources: ["_raw/2026-03-04-verbale-di-collaudo.pdf"]
    summary: "I quattro requisiti che un fornitore soddisfa prima del primo ordine"
    updated: 2026-09-12
    ---
    # Requisiti di onboarding dei fornitori

    Un fornitore entra in elenco quando soddisfa quattro requisiti, e il quarto ferma la
    maggior parte delle pratiche: la copertura assicurativa vale per l'intero anno solare.
    ```

    ## indice — index.md  in coda alla sezione "Pagine"
    ```text
    - [Requisiti di onboarding dei fornitori](policies/requisiti-onboarding-fornitori.md) - i quattro requisiti, e il quarto che ferma le pratiche
    ```

    ## journal — log/2026-09-12-<username>--onboarding-fornitori.md  nuovo
    ```text
    ## [2026-09-12] finding | La copertura assicurativa annuale ferma la maggior parte delle pratiche
    Derivato dal verbale di collaudo in _raw/. La pagina la mantiene <nome di persona>.
    ```

    ## regole — .index-rules, .frontmatter-rules, .deixis-rules
    ```text
    .index-rules       index.md  pages  policies/
    .frontmatter-rules /policies/*.md  required  type title sources updated
    .deixis-rules      (rinviata: passata sull'esistente su 6 file)
    ```

Le prime tre voci sono obbligatorie. La quarta c'è quando c'è qualcosa da dichiarare, e con
`--apply` deve esserci ogni volta che l'area di destinazione non è già presidiata.

**I recinti sono `text` e non il linguaggio del contenuto.** Dentro il recinto della pagina c'è
markdown, e un recinto markdown dentro markdown va bilanciato con recinti più lunghi: `text`
rende il piano un file che si apre e si legge, non una cosa da contare.

## L'ancoraggio della voce di indice, che è un campo e non un commento

`in coda alla sezione "<titolo>"` fa parte del contratto, e lo strumento ci scrive contro.

L'`index.md` che il template spedisce ha **due** sezioni — quella delle pagine e quella dello
strato 0/1 — più un segnaposto letterale che dichiara l'overlay vuoto. Una riga appesa in coda
al file finisce sotto la sezione dello strato 0, accanto ai domini marcati «non ancora
indicizzato»; la sezione delle pagine continua a dichiararsi vuota; e `index-audit` esce **0**
con `0 pagine non in indice`. Nessuna cifra della riga di riepilogo lo dice. Senza l'ancoraggio
il piano non ha nessun campo in cui esprimere la differenza, e questa è la forma in cui la
esprime.

**Il link della voce parte dalla cartella dell'indice**, come in ogni markdown. L'esempio qui sopra ha
l'indice alla radice; se l'ancoraggio nomina `<area>/index.md`, la destinazione della pagina
`<area>/x.md` è `x.md`, e quella di una pagina di un'altra area `../<altra-area>/x.md`. La forma dalla
radice lì è un link rotto, e il piano non regge: il messaggio scrive quella giusta.

Due conseguenze dell'ancoraggio, ed entrambe sono rifiuti:

- se la sezione nominata **non esiste** in quel file, il piano non regge;
- se la riga **finirebbe fuori** da quella sezione, il piano non regge. È la post-condizione:
  lo strumento rilegge il file che ha costruito e verifica dove la riga è finita, invece di
  fidarsi del proprio calcolo — una riga che apre a sua volta una sezione chiuderebbe quella
  nominata e cambierebbe padrone a tutto ciò che segue.

**Il segnaposto si toglie quando è l'unica riga della sezione**, ed è una scrittura
deterministica che sta nel piano insieme alla riga: lasciarlo accanto alla prima pagina fa dire
all'indice che non ha pagine proprio mentre ne elenca una.

## La voce delle regole, e perché è una voce a sé

Le righe di `.index-rules`, `.frontmatter-rules` e `.deixis-rules` sono ciò che rende la pagina
nuova **presidiata**. Senza di loro, un giro di cura eseguito alla lettera lascia quattro controlli
su cinque a non guardarla, e nessuna cifra della loro riga di riepilogo lo dice: l'unico che se
ne accorge è `refs-audit`, che un perimetro dichiarato non ce l'ha.

È una voce **separata e confermabile a sé** perché quei tre file non li scrive un agente per
conto suo: li scrive chi possiede il repo insieme a chi decide l'ontologia. La conferma su di
loro è una seconda conferma, e chi la dà sta rispondendo a una domanda diversa.

Una riga per file, il nome del file e poi la riga da aggiungere:

```text
.index-rules       <indice>  pages  <prefisso>/
.frontmatter-rules <glob>  required  <chiave>...
.deixis-rules      <prefisso>/
```

**Lo strumento appende sempre la riga in coda al file, e non tocca mai una riga esistente.** Il
template spedisce l'unica riga utile di `.index-rules` **dentro** `kit:normativo`, e l'istruzione
che sta in quel file manda a estenderla quando nasce una cartella di pagine: estesa,
`template-check` esce **1** con `DIVERGE` su ogni giro successivo, perché il blocco si confronta
riga per riga contro il template. Appesa in coda, `template-check` esce 0 e `index-audit` vede la
cartella nuova. L'unico caso in cui la coda del file non è fuori dal blocco è un
`# kit:normativo` mai chiuso, e lì lo strumento **rifiuta**.

**Una riga che c'è già non si riscrive.** Il confronto normalizza gli spazi, perché i tre dotfile
allineano le colonne a occhio, e guarda anche dentro il blocco normativo: una riga che il kit
spedisce è presente a tutti gli effetti. Il riepilogo la dichiara come dichiara i rinvii, invece
di tacerla.

**E ogni riga proposta passa dal parser dello strumento che governa quel file** — `index-audit`,
`deixis-audit`, `frontmatter-audit` — **prima** di essere scritta. Se quel parser la rifiuta, il
piano non regge. Non è pedanteria: un prefisso di `.index-rules` senza la barra finale, una
direttiva sconosciuta, un glob con una classe di caratteri fanno uscire quello strumento **2**
sul repo intero, e il 2 di un audit è il codice che il kit legge come errore di chi chiama, non
come rilievo. Scrivere quella riga non lascia dietro «una pagina fuori perimetro»: lascia un repo
in cui quel controllo non gira più affatto.

### Le due forme ammesse per `.deixis-rules`

Un'area si dichiara **dopo** la passata sull'esistente, non prima: dichiararla prima produce un
elenco di rilievi su testo che nessuno ha ancora riletto, cioè un controllo che si smette di
eseguire. Quindi la riga di `.deixis-rules` ha due forme, e la skill sceglie chiedendo.

| quando | che cosa va nel piano | che cosa fa lo strumento |
|---|---|---|
| l'area è vuota, o contiene solo la pagina del piano | `.deixis-rules      <prefisso>/` | la scrive |
| l'area contiene altri file, non ancora riletti | `.deixis-rules      (rinviata: passata sull'esistente su N file)` | la **riconosce e non la scrive** |

**La forma del rinvio è una sola, alla lettera, e N non è decorativo.** Qualunque altra riga che
cominci per `(rinviat` è un rinvio malfatto e fa uscire 1 mostrando la forma attesa: con una
grammatica larga — «una parentesi con dentro qualcosa» — il rinvio smetteva di dichiarare e si
limitava a togliere il rifiuto, cioè escludeva dal giro l'unico dei tre controlli che quella
pagina non presidia.

**N si verifica.** Lo strumento conta i `.md` versionati sotto la directory di destinazione della
pagina, esclusa la pagina stessa, e rifiuta con 1 se N è diverso, dicendo il numero vero: un
rinvio è la promessa di una passata su N file, e un numero inventato è una passata che nessuno
farà. Il messaggio nomina il prefisso su cui ha contato, così una divergenza si diagnostica
invece di restare misteriosa.

**Su un'area senza nessun `.md` il rinvio non è ammesso**, e fa uscire 1: lì la passata
sull'esistente *è* la pagina che il piano sta per scrivere, l'umano l'ha appena letta nel piano,
e la forma giusta è la dichiarazione. È il caso di un function repo appena istanziato.

Il rinvio conta come «l'umano ha visto lo stato»: senza di lui la cura sarebbe bloccata in ogni
area curata già popolata e mai dichiarata, che è lo stato normale di un function repo che ha già
del materiale, e una prescrizione del kit diventerebbe un blocco della skill.

**Dopo `--apply` con un rinvio, `deixis-audit` continua a uscire 3**, se il repo non dichiara altre aree. È un 3 atteso e dichiarato,
non un giro pulito, e va detto nel riepilogo insieme al numero di file della passata che manca. E
`rules-audit` esce **1** con `SENZA DEIXIS-RULES` su ogni pagina dell'area, perché l'indice le dichiara e
`.deixis-rules` non ancora: lo strumento lo stampa `(1, atteso: pagine non ancora in .deixis-rules)` e non lo
conta, purché ogni suo rilievo sia di quella specie, e di quell'area o già lì prima del giro: così un'area
rinviata non ferma la cura nelle altre. I controlli sul forge invece lo danno rosso finché l'area non è
dichiarata.

Per `.index-rules` e `.frontmatter-rules` non esiste nessuna forma di rinvio: quei due non hanno
nessuna precondizione di passata, e con `--apply` il rifiuto è pieno.

## Ogni file che il piano nomina si confronta con la dichiarazione che lo governa

Sono quattro domande diverse, e il piano non decide nessuna delle quattro: le decide l'istanza,
e il piano deve essere d'accordo con lei.

| il piano nomina | la dichiarazione che lo governa | se divergono |
|---|---|---|
| la **pagina** | `repos[].curated` del manifest, salvo dove sta in una cartella `_raw/` o decide una voce più vicina di `repos[].agent_writable`, **e** l'estensione `.md` | uscita 1 |
| l'**indice** (nell'ancoraggio) | il path che `.index-rules` dichiara; `index.md` se quel file manca | uscita 1 |
| il **journal** | `repos[].journal` del manifest; se la chiave manca, `log/` dove il repo versiona `log/.gitkeep` o una voce di `log/`, altrimenti `log.md`; una cartella diversa da `log/`, o un file diverso da `log.md`, si rifiuta con uscita 2. Con `log/` la voce è un file **nuovo**, `nuovo` al posto di `in coda`, che non esiste ancora e il cui nome comincia con la data del suo prefisso; e il repo un journal deve averlo già, cioè versionare `log/.gitkeep`, una voce di `log/` o `log.md` | uscita 1 |
| i **tre dotfile di regole** | una lista chiusa di tre nomi | la riga non si legge, uscita 1 |

Non sono formalità. Un ancoraggio su un markdown qualunque mette la voce in un file che
`index-audit` non legge, e la pagina resta **orfana** senza che nessuna cifra lo dica; un journal
qualunque lascia quello dichiarato senza la riga del giro; e una pagina che non finisce in `.md`
resta fuori dal perimetro di `index-audit` **e** di `deixis-audit`, che sotto un prefisso e sotto
una voce selezionano i soli `.md` — misurato, `index-audit` diceva `0 pagine in perimetro` e
`VUOTO` sulla cartella appena riempita.

**Un quinto file non c'è**, ed è una verifica e non un'omissione: i soli path che il piano
scrive sono questi sei, e i tre dotfile erano già una lista chiusa.

## L'`op` della voce di journal è una lista chiusa di tre

`finding`, `decision`, `fix`, e nient'altro. Non è una lista di valori *vietati* con due nomi
dentro: il vocabolario degli `op` del journal è estendibile e lo estende il repo, ma quel
vocabolario riguarda il journal in generale, mentre questo strumento applica un piano di **cura**
— e quali operazioni usa la cura lo dice il passo 5 di `docs/curation.md`. Con una lista di
vietati qualunque altro valore passava: `verify`, `init`, `comms`, un refuso, e la voce finiva nel
journal senza che nessuno dei controlli lo dicesse.

`seed` e `ingest` restano i due casi che vale la pena nominare quando si rifiuta, perché sono
quelli che si sceglierebbero per sbaglio: il primo è del deposito, il secondo
dell'indicizzazione, e porta il watermark.

## La quinta voce, che non è un recinto

**Gli originali considerati e non entrati**, con il motivo, si scrivono in prosa nel piano. Non
sono un recinto perché non sono byte da scrivere da nessuna parte: sono la parte del piano che
l'umano è più in grado di smentire, perché sa cose sul materiale che la skill non sa. Se restano
fuori dal piano, non le vede finché non compaiono nel journal, cioè dopo.

## I quattro codici di uscita

```
0  il piano regge, e con --apply è stato scritto E lo stato scritto passa i cinque controlli
1  il piano non regge, oppure lo stato scritto non passa i cinque controlli
2  uso, ambiente, o albero sporco
3  il repo non dichiara niente su cui misurare (NON HO GUARDATO)
```

**Lo 0 di `--apply` è una promessa sui cinque controlli, non solo sulle scritture.** Se dopo le
scritture uno dei cinque esce **1** — un `RILIEVO`: un `enum`, un `resolve` o un `fresh` che la
pagina del piano viola — o **2**, il verdetto è 1. Il 3 no: con un rinvio di `.deixis-rules` è lo
stato atteso e dichiarato, e per la stessa ragione l'1 di `rules-audit` che viene tutto da pagine rinviate, o già non dichiarate prima del giro. I file restano scritti e in staging: lo strumento non disfa niente, e
a decidere è chi legge.

**Il 3 senza `--apply` è il terzo caso in cui un 3 è lo stato giusto**, accanto ai due che il
passo 7 di `docs/curation.md` elenca: l'anteprima è riuscita, il piano si legge, e ciò che manca
sono le dichiarazioni che la voce 4 propone. Serve saperlo soprattutto a chi invoca lo strumento
da uno script, perché dentro `set -euo pipefail` un 3 su un'anteprima legittima ferma la catena.

**Il 2 dell'albero sporco** è lo stesso codice e la stessa ragione del guard di
`scripts/review-gate`: `--apply` scrive più file insieme, e su un working tree già sporco non si
distingue più che cosa ha scritto lui. Il 4 non si usa apposta, perché il 4 di `review-gate` è
lo stato benigno — «niente da riesaminare» — e i due strumenti si eseguono a pochi minuti l'uno
dall'altro, nello stesso passo della stessa pagina.

**Le cause di uscita 1**, in un elenco: destinazione fuori dai path di `repos[].curated`, in una
cartella `_raw/`, o dove decide `repos[].agent_writable`; pagina
che esiste già; sezione dell'ancoraggio inesistente; riga che finirebbe fuori da quella sezione;
voce di indice il cui link, letto dalla cartella dell'indice, non porta alla pagina; prefisso di journal che non
combacia con la grammatica `## [YYYY-MM-DD] <op> | <titolo>`; un `op` **fuori dai tre della
cura**; una **pagina che non finisce in `.md`**; un **indice diverso da quello che
`.index-rules` dichiara**; un **journal diverso da `repos[].journal`**; frontmatter della pagina che non porta una chiave che le regole pretendono per il suo
path — **quelle vigenti nel repo e quelle proposte nella voce 4 dello stesso piano**, perché lo
strumento ha davanti tutti e due i pezzi; una riga di regole che il parser del suo strumento
rifiuta; **una destinazione che è un link, o che passa da un link**; una destinazione che git
ignora, o il cui `realpath` esce dal repo; un dotfile di regole che è un link che non risolve;
con `--apply`, un'area che **non risulta presidiata nemmeno dopo aver fuso le righe proposte con
quelle vigenti** e per cui non c'è nemmeno un rinvio; un recinto che manca.

**Sui link la regola è una sola: lo strumento non scrive mai attraverso un link.** Ogni
destinazione — la pagina, `index.md`, la voce di journal (in `log.md` o in `log/`), i tre dotfile — e ogni directory del suo path
dentro il repo si controllano con `os.path.islink` prima di scrivere. Una scrittura che segue un
link finisce dietro il link, e `git add` mette in staging il link, che non è cambiato: il file
scritto resta fuori dall'insieme che lo strumento dichiara, e la garanzia sull'albero sporco
smette di valere. Un link **pendente** non fa eccezione, ed è il caso che inganna: chiedere «esiste?»
risponde «no», il file passa per assente, e la scrittura crea il bersaglio dietro il link. Per le
**letture** — il manifest, il `CLAUDE.md` del repo — seguire un link va bene e non cambia niente.

**E due cause di uscita 1 che arrivano a scritture già fatte**, entrambe con l'elenco dei file
scritti accanto: `git add` che fallisce lo stesso, e uno dei cinque audit che esce **2** sul
repo appena scritto. Sono 1 e non 2 apposta: in ogni altro ramo un 2 significa «non ho toccato
niente», e chi lo legge da uno script riprova — trovando al giro dopo il guard sull'albero
sporco.

Nel secondo caso la riga dice **anche di chi è il guasto**, perché i codici dei cinque audit si
misurano pure prima di scrivere: «e prima no» manda a rimettere a posto i file appena scritti,
«usciva già così prima» dice che disfarli potrebbe non togliere niente. Il verdetto resta 1 in
tutti e due i casi: su uno stato che i cinque controlli non passano, un giro di cura non si
consegna.

**L'anteprima esegue gli stessi controlli di scrivibilità del gesto con `--apply`**, e rifiuta
allo stesso modo. Sono di sola lettura, e i due gesti devono dire la stessa cosa sullo stesso
piano: un'anteprima che annuncia sei file dove `--apply` ne rifiuta zero è proprio il documento
su cui la conferma viene data.

## Le tre semantiche di profondità

«La pagina è in un'area presidiata» sono **tre** domande, e le tre risposte non coincidono. Un
confronto a prefisso unico risponderebbe «presidiata» per una pagina che due controlli su tre non
guardano, cioè ricostruirebbe un livello più sotto il difetto che la voce 4 esiste per chiudere.

| file | semantica | una pagina in `<area>/<sub>/x.md` |
|---|---|---|
| `.index-rules` | il prefisso **non è ricorsivo** | **fuori** perimetro con `<area>/` dichiarato |
| `.deixis-rules` | la voce è ricorsiva, a qualunque profondità | **dentro** |
| `.frontmatter-rules` | il glob ha la sintassi di `.gitignore` | **fuori** con `/<area>/*.md` |

In `.frontmatter-rules` una riga `!<glob>` toglie i file che combaciano da ogni regola, ovunque stia:
una pagina esclusa così non è presidiata, qualunque altra riga la prenda. Il piano può proporne una,
ma non una che toglie la sua pagina: in quel caso la sola uscita è togliere o restringere l'esclusione,
e lo strumento la nomina.

Misurato su un function repo con l'area dichiarata in tutti e tre i file e una pagina aggiunta un
livello più sotto: `index-audit` resta a `1 pagine in perimetro`, `deixis-audit` passa da `1` a
`2 file in perimetro`, `frontmatter-audit` resta a `3 file in perimetro`. Tre cifre, tre
comportamenti diversi, e tutti e tre escono 0.

Per una sottocartella che sia davvero fatta di pagine si dichiara il suo prefisso, ed è quello
che la voce 4 propone quando lo strumento esce 3 su un path più profondo del prefisso dichiarato.
