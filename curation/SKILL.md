---
name: curate
description: >-
  Da un originale dello strato 0 alla pagina curata che qualcuno mantiene, dentro un function
  repo di un'istanza LLM-wiki: ammissione che può rifiutare, nome, frontmatter, voce di indice,
  voce di journal, e le righe di regole senza le quali la pagina nuova non è presidiata da
  nessun controllo. Engine multi-tenant installato per-utente, che non conosce nessuna istanza:
  lo strato curato, gli archetipi e il journal li legge dal manifest `triage.json`
  che scrive l'host. Propose-first: un umano conferma il piano prima di ogni scrittura, e lo
  strumento scrive solo con il gesto esplicito.
when_to_use: Quando c'è un originale, in `_raw/` o in un archivio con la sua riga in `originals.md`, e serve il documento curato che lo cita; quando `ingest-audit` ha elencato delle pendenze e se ne vuole promuovere una; quando una pagina curata esiste e nessun controllo la guarda perché il repo non ha dichiarato la sua area. NON per far entrare materiale da fuori (quella è la skill di triage) né per costruire relazioni tipizzate da materiale già entrato (quella è la pipeline di ingestion).
---

# kb:curate

Una pagina curata è l'unica cosa, nei tre strati di un function repo, che **afferma** qualcosa
per conto del repo. Derivarla da un originale è un gesto in otto passi, di cui il primo può dire
di no; questa skill li propone tutti e non ne esegue nessuno prima che un umano abbia letto il
piano intero.

Le regole di merito — che cosa può entrare nel curato, con che nome, con quale registro — stanno
per esteso nel function repo in cui stai per scrivere, nel suo `.claude/rules/curated-layer.md` e
nel suo `CLAUDE.md`, perché il repo è self-contained (un repo che non ha assorbito quel giro del kit
le tiene ancora tutte nel `CLAUDE.md`). **Quella è la copia che comanda.** Quello che segue le
ripete perché un motore che si limitasse a rimandare sarebbe inutile a chi lo esegue, ma dove le due
divergono hanno ragione quei file. È il motivo per cui il passo 0 non è facoltativo.

## Da dove gira

**Dalla radice del function repo**, come qualunque altra sessione su quel repo. La skill di
triage gira invece dalla radice dell'umbrella, e lo dichiara come eccezione meritata da una
proprietà: sa quali repo tocca prima di toccarne il primo, perché sceglierli è ciò che fa. La
cura quella proprietà non ce l'ha — l'originale è già dentro un repo, e il repo non si sceglie —
quindi ricade nella regola generale, che è proprio il caso che l'eccezione del triage dichiara
di non coprire.

### Come trova il manifest

Tre passi, in quest'ordine, e non c'è un quarto posto in cui cercare:

1. il path detto in conversazione, o passato allo strumento con `--manifest <path>`;
2. il manifest della cartella che contiene il function repo, cioè

   ```
   ../triage.json
   ```

   che è la convenzione: i function repo sono cloni annidati dentro la cartella
   dell'umbrella, e il manifest sta nella radice dell'umbrella;
3. **niente.** Se non c'è, fermati e chiedi. Senza manifest non sai quale sia lo strato curato
   di questo repo, e su ogni function repo misurato il manifest è l'unico posto in cui quel
   fatto è dichiarato: non lo dice nessun file del repo, e dedurlo dai nomi delle cartelle è
   indovinare.

Trovato il manifest, identifica **la propria voce** confrontando `repos[].path` con il nome
della cartella in cui ti trovi. Se nessuna voce combacia, fermati: un repo che il manifest non
conosce non ha uno strato curato dichiarato. **In un worktree, o in un clone in una cartella con un
altro nome, la voce c'è e non combacia**: proponi un secondo file fuori dal repo, con la voce intera e
`path` uguale al nome della cartella, da passare con `--manifest` (`docs/adoption.md`, passo 7, che ne
dice il prezzo); per un clone nell'umbrella, se quel nome è libero, basta rinominare la cartella. `path`
in `triage.json` non si tocca: lo usa il triage.

### Come trova il kit, cioè lo strumento

Lo strumento si risolve dal path **reale** della directory di questa skill:

```
<realpath della directory di questa skill>/../scripts/curate-page
```

Vale per tutti e due i canali di installazione, perché in tutti e due la directory della skill è
raggiunta attraverso un symlink che punta dentro l'albero del kit:

```
<copia installata come plugin>/skills/curate  ->  ../curation
~/.claude/skills/kb-curate                    ->  <clone del kit>/curation
```

Risolto il link, la cartella degli strumenti è la stessa in tutti e due i casi, e ci stanno
dentro anche i cinque audit del passo 7.

Se quel file non esiste, **fermati e chiedi** il percorso di un clone del kit: senza lo
strumento questa skill non ha nessun percorso di scrittura.

## Che cosa legge, e che cosa fa quando manca

Dal manifest, sette chiavi. Il contratto completo di `triage.json` è la reference della skill di
triage (`triage/references/manifest.md`), e non si duplica qui: qui c'è solo che cosa **questa**
skill fa quando una di quelle sette manca.

| chiave | a che cosa serve qui | se manca |
|---|---|---|
| `repos[].name` | come chiamare il repo parlando con una persona | procedi, e usa il nome della cartella |
| `repos[].path` | è così che riconosci la tua voce nel manifest | **fermati**: un repo che il manifest non conosce non ha uno strato curato dichiarato |
| `repos[].curated` | i path in cui una pagina curata può atterrare; mai in una cartella `_raw/` che sta lì dentro | **fermati e chiedi**: è l'unico posto in cui quel fatto è dichiarato |
| `repos[].archetypes` | come si nomina e si struttura ciò che sta in ciascun path curato | procedi, **e dillo**: la proposta di nome e struttura non ha nessun vincolo dell'istanza dietro |
| `repos[].agent_writable` | i path degli agenti: dove la sua voce è più vicina al file di quella di `curated`, una pagina curata non ci va | procedi: decide `curated` da solo |
| `repos[].branch` | il prefisso del branch di persona, che serve dove il repo non è nel profilo semplice (passo 0) | proponi un nome e chiedilo, prima di scrivere il primo file; lo stesso se il valore non finisce con `/` o ha un carattere jolly |
| `repos[].journal` | dove va la voce: la cartella `log/`, una voce per file, o il file append-only `log.md`; un'altra cartella o un altro file `curate-page` li rifiuta | assumi `log/` se il repo versiona `log/.gitkeep` o una voce di `log/`, che è il layout che il kit spedisce, altrimenti `log.md`, **e dillo** |

Dal repo, otto file. `.kit-profile`, che dice per quale strada il giro arriva a `main` e che può mancare (passo 0). Il `CLAUDE.md` e `.claude/rules/curated-layer.md`: senza il primo fermati,
e fermati anche se il primo nomina il secondo e il secondo manca, perché lì stanno le regole di
merito (un repo che non ha assorbito quel giro del kit il secondo non lo nomina, e le ha nel primo); i tre
dotfile di regole `.frontmatter-rules`, `.index-rules`, `.deixis-rules`; `index.md` e il journal,
`log.md` o `log/` (se mancano, il repo non è onboardato all'overlay, `ingest-audit` esce 2, e la cura non ha dove
atterrare).

**Che i tre dotfile non dichiarino l'area curata è previsto dal template stesso**, e non è un
difetto dell'istanza: le chiavi e il perimetro dello strato curato sono di quel repo, e nessun
kit può scriverli al posto suo. È la ragione per cui le righe che li dichiarano sono una voce
separata del piano, e non un consiglio.

**E qui sta il fatto che regge tutto il resto.** Un giro di cura eseguito alla lettera — pagina,
voce di indice, voce di journal — e nient'altro lascia i cinque controlli del passo 7 in questo
stato, misurato su un function repo costruito dal template:

| controllo | prima | dopo la pagina, regole non dichiarate | dopo, con le righe di regole |
|---|---|---|---|
| `frontmatter-audit` | `(2 file in perimetro)`, 0 | **identico** | `(3 file in perimetro)`, 0 |
| `index-audit` | `VUOTO index.md` + `0 pagine in perimetro`, 0 | **identico byte per byte** | `0 pagine non in indice, 0 voci morte, 0 prefissi inutili (1 pagine in perimetro, 2 indici dichiarati, 1 vuoti)`, 0 |
| `deixis-audit` | `NON HO GUARDATO`, **3** | **identico, 3** | `0 rilievi, 0 voci inutili (1 file in perimetro)`, 0 |
| `rules-audit` | `0 rilievi (0 curati, 0 pagine, 2 con regole di frontmatter)`, 0 | **identico** | `0 rilievi (1 curati, 1 pagine, 3 con regole di frontmatter)`, 0 |
| `refs-audit` | `(6 file)`, 0 | `(8 file)`, 0 | `(8 file)`, 0 |

**Quattro controlli su cinque non hanno guardato la pagina nuova, e nessuna cifra della loro riga
di riepilogo lo dice.** L'unico che se ne accorge è `refs-audit`, che un perimetro dichiarato
non ce l'ha e guarda ogni markdown; e il 3 di `deixis-audit` c'era già prima, quindi nemmeno lui
distingue i due stati. Questa tabella è la giustificazione della voce 4 del piano, e va mostrata
a chi la conferma.

## L'input, che è di due specie

- **un originale nominato**: un path dentro lo strato 0 del repo, o una riga del suo `originals.md`. In quel
  caso il file sta in un archivio: te lo dà chi lo apre, lo leggi da fuori del repo, e la pagina cita la riga;
- **l'elenco che `ingest-audit` stampa**, da cui se ne sceglie **una**.

Sulla seconda va detta una cosa, e ripetuta: quell'elenco **non è una lista di compiti
arretrati**. La maggior parte dello strato 0 sta legittimamente dov'è senza che nessuna pagina
curata la riassuma, e su un function repo reale quell'elenco è di centinaia di righe. E quello
strumento misura la **cura**, non il grafo: i suoi quattro esiti non stanno sulla stessa scala,
e in particolare il codice 2 vuol dire «non c'è niente da misurare» mentre il codice 3 vuol dire
«la misura non si può fare», che non è lo stesso.

## I passi

### 0. Prima di cominciare, leggi la destinazione

**Per primo `.kit-profile`, quello di `main`**, perché decide il branch adesso e il passo 8 alla
fine. Se la sua dichiarazione, cioè la sola riga che non è vuota né un commento `#`, è
`profile: simple` (gli spazi non contano), il repo è nel **profilo semplice**: la strada è la
sezione «Come si porta una modifica a main» del suo `CLAUDE.md`, e comincia qui, con un branch nuovo
da `main` di adesso, `u/<username>/<slug>`, aperto **prima** di leggere gli altri file. In ogni altro
caso, file assente compreso, il repo non è nel semplice: si lavora sul branch di persona, il cui nome
comincia col prefisso che `repos[].branch` del manifest dichiara. Come si compone, e che cosa cambia in
una kb personale, lo dice la sezione «`branch`: come si compone il nome» di
`triage/references/manifest.md`; se la chiave manca, o il valore non finisce con `/` o
ha un carattere jolly, proponi un nome e chiedilo adesso.

Poi il manifest, il `CLAUDE.md` del repo, il suo `.claude/rules/curated-layer.md` se c'è, i tre dotfile di regole, `index.md` e il journal. Una
sessione che scrive in un repo senza averne caricato le direttive applica solo quelle che si
ricorda di andare a cercare, e dall'interno non ha modo di accorgersi di quali le mancano.

**Mostra**: quale voce del manifest hai riconosciuto, dove hai trovato lo strumento, il profilo e il
branch, e quali dei tre dotfile dichiarano qualcosa e quali no. **Fermati** se manca il manifest, una delle regole di merito o
lo strumento.

### 1. Ammissione, il passo che può dire di no

Tre domande **in quest'ordine**, e le prime due possono rifiutare.

1. **Cambia?** Se no, il materiale è una fonte e resta dov'è: rifiuta. Va per prima perché
   smista la classe più numerosa — un verbale, una trascrizione, il recap di una riunione, un
   contratto firmato, un report consegnato non si aggiornano per definizione, e cercare loro un
   manutentore è la domanda sbagliata.
2. **Chi lo aggiorna quando cambia?** La sola risposta ammessa è **un nome di persona**. Un
   ruolo non è una risposta. Se quel nome non c'è, il documento non entra. Se chi lo aggiorna è
   il content owner dichiarato nel `CLAUDE.md` del repo, il nome non va ripetuto nel documento;
   se è un'altra persona, il frontmatter porta `owner:`. Proponi la risposta, e a confermarla è
   chi decide, non chi propone. Se il repo non dichiara nessun content owner, il default non c'è:
   il nome sta in `owner:`, o il documento non entra.
3. **Tre domande di giudizio, e vanno poste come tali**: serve all'audience **di questo repo** e
   non «a tutti»; servirà ancora fra qualche tempo; è in scope con ciò che questo repo ospita.

**Il rifiuto è parte del piano, non un silenzio**: un originale valutato e non promosso si
scrive fra i considerati e non entrati, con il motivo.

**Perché le poni e non le decidi.** I criteri di ammissione si dividono in due classi: quelli
decidibili da un diff, e quelli che nel diff non stanno e non ci staranno mai. «Chi lo aggiorna»
e «serve a questa audience» sono della seconda, e restano domande di review per una persona. Le
poni, mostri la risposta che proponi, e la fai confermare.

**Il caso intermedio è il più frequente e va nominato**: un materiale grezzo che ha comunque
prodotto qualcosa che vincola il seguito. L'artefatto resta dov'è, e ciò che vincola gradua: una
voce di journal, oppure una pagina curata che linka l'originale. Una cartella propria dentro il
curato non è la via d'uscita.

### 2. Il nome

**Mostra** un nome che parla del **soggetto** della pagina, mai dell'artefatto da cui deriva, e
mettigli accanto il nome dell'originale: vederli uno sopra l'altro è ciò che rende visibile che
sono due cose diverse.

**Chiedi** una cosa in più, e solo la prima volta che tocchi un repo: quale delle due strade di
adozione quel repo ha scelto — la passata sull'esistente, che chiude con una voce di journal
`fix`, oppure la dichiarazione che la convenzione vale dai file nati dopo una certa data,
scritta nel `CLAUDE.md` **fuori** da un blocco normativo. Se il `CLAUDE.md` non dice né l'una né
l'altra, dillo per quello che è: il repo si comporta come la seconda e si racconta la prima, che
è il caso peggiore dei tre. **Non scegliere al posto dell'umano**, e non scrivere tu quella
dichiarazione: è norma di quel repo.

**E dichiara contro chi vale la promessa, perché qui vale poco.** Sul nome il presidio è la
conferma del piano, non il review gate. Il criterio del gate sul nome di un file curato si
applica solo **quando il diff porta anche l'originale** in `_raw/`, perché è con quello che il
confronto si fa; il commit di un giro di cura porta la pagina, `index.md` e la voce di journal, e
l'originale è entrato prima, con il `seed` del triage. Su questi commit quel criterio è inerte.

### 3. Il frontmatter

**Mostra** il frontmatter intero: il `type` fra i sette dell'ontologia, `sources:` come
**lista** — perché una pagina può derivare da più di un originale — e le chiavi che
`.frontmatter-rules` pretende **per quel path**. Quest'ultima parte è deterministica e la
calcola lo strumento: il glob ha la sintassi di `.gitignore` e a mano si sbaglia proprio lì. Se
il passo 1 ha nominato una persona diversa dal content owner del repo, il frontmatter porta
`owner:` con quel nome: senza, la pagina risulta di chi non la aggiorna, e niente lo dice.

**Di' la trappola** che il template dichiara e che non vale la pena far riscoprire: il vincolo
`resolve` sulla chiave di provenienza non si dichiara senza aver prima guardato i valori. Una
pagina curata dichiara da dove viene, e ciò da cui viene spesso non è un percorso versionato.

**I link della pagina**, e le relazioni tipizzate del frontmatter, si scrivono come dice la
sezione «I link fra pagine» del repo, nel suo `curated-layer.md` o nel suo `CLAUDE.md`; dove non c'è vale
`ontology/ontology.md`, sezione «Link fra pagine». In breve: link Markdown relativo al file, nella frase che nomina l'altra pagina; ciò che il testo non
nomina va nella sezione finale che quella regola nomina, mai in un campo `related`.

### 4. La voce di indice

**Mostra** la riga nella forma esatta — un trattino, il titolo come link alla pagina (di una pagina
cifrata, il nome del file, se l'indice è in chiaro), la sintesi
dopo un trattino — **e mostra dove finisce**. Il link parte dalla cartella dell'indice: in
`<area>/index.md` la destinazione di `<area>/x.md` è `x.md`, e lo strumento rifiuta la forma dalla
radice. L'`index.md` che il template spedisce ha due
sezioni, quella delle pagine e quella dello strato 0/1, più un segnaposto letterale che dichiara
l'overlay vuoto. Una riga appesa in coda al file finisce sotto la sezione dello strato 0, la
sezione delle pagine continua a dichiararsi vuota, e `index-audit` esce **0** con `0 pagine non
in indice`: nessuna cifra lo dice. Per questo l'ancoraggio è un campo del piano e non un
commento. E se il segnaposto è l'unica riga della sezione, si toglie: è una scrittura
deterministica, e sta nel piano insieme alla riga.

**Di'** che la sintesi non è un riassunto: serve a chi legge l'indice per decidere se aprire.
**Di'** i due versi dell'arco che `index-audit` presidia, la pagina che l'indice non nomina e la
voce che nomina una pagina che non c'è, e che un indice vuoto non è un difetto.

### 5. La voce di journal

**Mostra** la voce con il prefisso parseabile `## [YYYY-MM-DD] <op> | <titolo>`. Un carattere
fuori posto lì dentro rende la voce non parseabile senza che niente lo segnali. Col journal in
`log/` la voce è un file nuovo, `log/YYYY-MM-DD-<username>--<slug>.md`, con la data della voce, lo
username di chi scrive e lo slug del branch (senza, uno dal titolo); se quel path c'è già, cambia slug. La
regola per intero sta in testa a `log.md` del repo, e la leggi: un link dentro una voce parte da `log/`
(`../<path>`).

**L'`op` è uno fra `finding`, `decision` e `fix`**, e lo proponi: `finding` quando si è scoperto
qualcosa che non si sapeva, `decision` quando ciò che si è scritto vincola il seguito, `fix`
quando si è cambiata una cosa nel repo. Mai `seed`, che è del deposito; mai `ingest`, che è
dell'indicizzazione e porta il watermark. **Non coniare valori nuovi**: il vocabolario è
estendibile, ma coniare tocca un blocco normativo del template, cioè ogni istanza, per una
distinzione che git già porta.

**La voce nomina il manutentore con il nome con cui la risposta del passo 1 è stata data: un
nome di persona, mai un ruolo.**

### 6. Il piano, per intero, prima di scrivere

**Il piano è un file**, e il contratto è che ciò che l'umano legge è esattamente ciò che viene
scritto. La forma sta in `references/plan.md`. Contiene, in quest'ordine:

1. **la pagina** — path e byte, frontmatter compreso;
2. **la voce di indice** — il file, **la sezione in cui va**, la riga, e la rimozione del
   segnaposto quando è l'unica riga di quella sezione;
3. **la voce di journal** — il file e la voce: un file nuovo in `log/`, o in coda a `log.md`;
4. **le righe di regole**, come voce **separata e confermabile a sé**, con accanto le cifre
   della tabella qui sopra: è l'unico modo di far vedere che senza di loro quattro controlli su
   cinque non guardano la pagina;
5. **gli originali considerati e non entrati**, con il motivo. Sono la parte del piano che
   l'umano è più in grado di smentire, perché sa cose sul materiale che tu non sai; e se restano
   fuori dal piano non le vede finché non compaiono nel journal, cioè dopo.

**Un umano conferma. Niente scritture prima della conferma.** La conferma con correzioni si fa
**editando il piano** e rilanciando: è la ragione per cui il piano è un file e non un messaggio,
e non esiste nessun giro in cui tu «recepisci» a voce e riscrivi.

**La voce 4 ha due vincoli che non puoi violare.** Il primo: quei tre file non li scrive un
agente per conto suo, li scrive chi possiede il repo insieme a chi decide l'ontologia — ed è la
ragione per cui sono una voce separata, perché la conferma su di loro è una seconda conferma e
chi la dà sta rispondendo a un'altra domanda. Il secondo: l'area di `.deixis-rules` si dichiara
**dopo** la passata sull'esistente, non prima, perché dichiarare un'area prima di averla
riletta produce un elenco di rilievi su testo che nessuno ha ancora guardato, cioè un controllo
che si smette di eseguire.

**Quindi per `.deixis-rules` la voce 4 ha due forme, e va scelta chiedendo**: l'area contiene
solo la pagina che il piano sta per scrivere?

- **sì**, o l'area è vuota → la voce 4 porta la **riga di dichiarazione**: la passata è quella
  pagina, e l'umano l'ha appena letta nel piano;
- **no** → la voce 4 porta un **rinvio esplicito**, nella forma
  `.deixis-rules  (rinviata: passata sull'esistente su N file)`, che lo strumento riconosce,
  **non scrive**, e conta come «l'umano ha visto lo stato». La forma è quella alla lettera, e
  **N lo verifica lo strumento**: conta i `.md` versionati dell'area e rifiuta se il numero è
  un altro, perché un rinvio è la promessa di una passata su N file. Se l'area non ha nessun
  `.md`, il rinvio non è ammesso: quello è il caso «sì» qui sopra, e ci va la dichiarazione.

Senza la seconda forma la cura sarebbe bloccata in ogni area curata già popolata e mai
dichiarata, che è lo stato normale di un function repo che ha già del materiale. Per
`.index-rules` e `.frontmatter-rules` il rifiuto resta invece pieno: quei due non hanno nessuna
precondizione di passata.

### 7. Applica, e poi guarda

Dopo la conferma, in quest'ordine.

1. **Le scritture, insieme**, con il gesto esplicito:

   ```sh
   python3 <realpath della directory di questa skill>/../scripts/curate-page <piano> --apply <repo>
   ```

   Tre scritture separate lascerebbero uno stato intermedio in cui la pagina esiste e l'indice
   non la nomina, che è esattamente il difetto che il passo 4 presidia. **Lo strumento scrive i
   file, li mette in staging e si ferma**: non committa.

2. **I cinque controlli**, che lo strumento invoca da sé e di cui riporta riga di riepilogo e
   codice. Si leggono come il passo 7 di `docs/curation.md` prescrive: la riga di riepilogo ha
   più di una cifra e servono tutte, un perimetro a zero è un giro che non ha guardato niente, e
   una regola o un prefisso dichiarati `INUTILE` accanto a zero rilievi sono una dichiarazione
   da correggere. **Un codice 3 non è un pass**, con i due casi noti in cui invece è lo stato
   giusto; e se la voce 4 portava un rinvio, `deixis-audit` esce 3 anche adesso (se il repo non dichiara
   altre aree) e `rules-audit` esce 1 sulle pagine di quell'area, pure nei controlli sul forge — **dillo nel
   riepilogo insieme al numero di file della passata che manca** — che è quello del rinvio, e
   lo strumento lo ha già verificato contro l'area — perché è uno stato atteso e dichiarato, non un
   giro pulito.

3. **Il commit**, che lo fai **tu**, non lo strumento: nel profilo semplice sul branch aperto al
   passo 0, altrimenti sul branch di persona del passo 0.

### 8. Fino a `main`, per la strada del repo

**Nel profilo semplice il gate non c'è**, e la strada è la sezione «Come si porta una modifica a
main» del `CLAUDE.md` del repo: la PR, chi approva il diff, chi unisce, e quando la PR resta aperta. La
segui da lì e non da un riassunto. Una cosa è di questa skill e la dici aprendo la PR: **se il piano
portava delle righe di regole (la voce 4, quando non è un rinvio), il diff tocca i file di regole**, che quella sezione fa
unire a un maintainer, quindi la PR resta aperta e la chiude lui.

**In un'organizzazione che non è nel semplice c'è il gate, e qui ti fermi.** Mostra il comando e non
eseguirlo:

```sh
<kit>/scripts/review-gate --branch <branch del passo 0> <percorso-del-function-repo>
```

**Di' la riga che serve sapere**: una pagina curata nuova è **tier human**, quindi il gate può
dare `PASS` e il merge resta di chi possiede il repo. È cablato, non discrezionale: la funzione
che classifica l'overlay elenca `index.md`, il journal (`log.md`, `log/`) e le cartelle di entità, e una pagina
curata non ci sta dentro. **La conseguenza che vale la pena scrivere**: il commit di un giro di
cura tocca tre file di due tier diversi — la pagina è human, `index.md` e la voce di journal sono auto — e
un diff che contiene un file tier human è tier human.

**Un tier di una kb personale**, che il suo `CLAUDE.md` dichiara in apertura, non ha `.kit-profile` e di
norma nemmeno il gate, perché scrive una persona sola: se lì il gate non si usa, il branch lo porta su
`main` quella persona, com'è sua abitudine. Il file assente da solo non basta a dirlo: manca anche in un
repo d'organizzazione nato prima dei profili, e lì il gate c'è.

## Che cosa questa skill NON fa

- **Non lancia il gate.** Dove il gate c'è, stampa il comando e si ferma.
- **Non scrive il watermark.** `coverage:` è di una voce `ingest`, non di un giro di cura, e la
  misura lo conferma: le pendenze di `ingest-audit` escono identiche prima e dopo. Cambiano solo
  i numeri di riga dell'indice, perché la voce nuova sta sopra le righe dei domini pendenti.
- **Non tocca lo strato 0.** Una pagina curata è un file nuovo che linka l'originale, mai una
  modifica dell'originale.
- **Non deposita.** Far entrare materiale da fuori è la skill di triage, e le due si incontrano
  solo nella voce di journal che quella chiude con `seed` e questa non scrive mai.
- **Non è la casa dello standard editoriale.** Una skill non è il posto, perché uno standard
  editoriale è ciò che si deve sapere **prima** di sapere che serve; il presidio resta il blocco
  normativo di `.claude/rules/curated-layer.md` di ogni repo, più il review gate dove c'è e, nel profilo semplice, chi approva
  il diff della PR. Questa skill non ne sposta niente.
  **E la promessa del gate vale per gradi**: sui commit che la skill produce, il gate presidia il **registro** — il
  reviewer ha il testo della pagina, e il path gli dice da che lato del confine sta — e **non il
  nome**, il cui criterio è inerte senza l'originale nel diff.
- **Non enumera i tenant e non si annuncia da sola.** Come le altre skill engine del kit,
  arriva a chi si onboarda per una via che nessun documento dichiara, e i tenant su cui opera
  non sono enumerati da nessuna parte.
