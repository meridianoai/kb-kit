---
paths:
  - "**/_raw/**"
  - "log.md"
  - "log/*.md"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica un
file sotto una cartella `_raw/`, `log.md` o una voce di `log/`, e **dopo** la prima scrittura, non
prima: per questo il `CLAUDE.md` chiede di leggere questo file prima di depositare, invece di
affidarsi al caricamento. Vale anche per le sue regole che non riguardano `_raw/`, come la verifica
della chiave sotto un pattern cifrato.
<!-- /kit:normativo -->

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

- uno **snapshot datato**, quando è l'evidenza di una decisione che questo repo tiene: conservato
  come ogni altro originale, e non «tanto per averlo»;
- il **derivato** che afferma qualcosa su quel materiale — un caso, una lezione, una metrica — e
  che lo **cita** invece di copiarlo.

Mai il registro. La seconda è quella che vale: perché quel contratto si è vinto, quale obiezione è
tornata sei volte, quale prezzo ha tenuto. Sono cose che il sistema di record non conserva, e che
una copia delle sue righe non contiene.

Un materiale che non entra lascia comunque traccia: la voce di journal di quel giro lo porta fra i
file considerati e non entrati, con il motivo, nella forma che questa sezione descrive più sotto.

**Lo staging è uno solo, e non sta qui**: da Claude Code sta nella root dell'umbrella, in
`_triage/`, dove è gitignored; dalla chat è il materiale che la persona ha dato nella
conversazione, e le tre decisioni del triage (se entra, per quale audience, con quale
sensibilità) le conferma lei prima del deposito. È fuori da qui apposta, perché chi riceve un
documento spesso non sa ancora a quale audience appartiene, e quella è esattamente la decisione
che il triage prende. Uno staging per function repo la chiederebbe prima, cioè annullerebbe il
triage.

**In git entra testo, e il resto sta in un archivio.** Un sì a una di queste tre domande tiene fuori
un file:

1. è un **binario**, cioè un documento, un foglio di calcolo, un'immagine, una registrazione, un
   database, un file compresso?
2. è un **originale**, cioè materiale così com'è arrivato da fuori? I dati di testo che uno strumento di
   questo repo raccoglie, come il JSON di un'API, non lo sono;
3. è un'**esportazione**, cioè si rigenera da ciò che questo repo contiene già? Il `.csv` che uno script ricava da
   quei dati non lo è.

Altrimenti entra, in qualunque formato di testo: una pagina, un `.csv`, un `.json`, uno script, una
configurazione e la sua piccola istantanea, che serve a confrontare il prima e il dopo. Gli archivi di
questo repo li dichiara `.kit-archives`, uno o più, con che cosa va in ciascuno. Finché
quel file manca, l'originale lo tiene chi ce l'ha, e si chiede a chi possiede il repo. Tre casi che si
sbagliano:

- **una credenziale non va mai in un archivio**: resta qui, cifrata, anche se il file è un binario
  (`certificato.secret.p12`). Se sta in un PDF, in un'immagine, in un archivio compresso o in un database, i suoi valori si scrivono in un `.secret.md`;
- **delle immagini resta solo l'identità**: un logo o una foto di profilo, fino a 1 MB, nella cartella
  che `.kit-archives` dichiara con `images:`. Ogni altra, `.svg` compreso, sta in un archivio, e la
  pagina dice a parole che cosa mostra;
- **un originale convertito per intero in testo resta un originale**: pesa quanto lui, e una ricerca
  che ci trova un termine lo carica tutto. Qui entra un estratto di ciò che serve, che dice da quale
  originale viene.

**Di ogni originale il repo tiene una riga**, in un `originals.md` per cartella, sotto `_raw/`:

| nome | che cosa contiene | quando serve aprirlo | archivio | posto | sha256 |
|---|---|---|---|---|---|

L'archivio è uno dei nomi di `.kit-archives`. Il posto è quello che ritrova chi ha già accesso, mai un
link che apre il file a chiunque. Di un originale riservato la riga sta in `originals.confidential.md` o
`originals.secret.md`, cifrata; dove la cifratura non è accesa sta in `originals.md`, e dice solo la
categoria, nella colonna del nome, l'archivio, a chi chiederlo, in quella del posto, e `riservato` in quella dello sha256. L'ordine conta: si copia il file nell'archivio, si apre la copia
scaricata da lì, si confronta il suo sha256 con quello del file in mano, si scrive la riga, e solo allora
l'altra copia si può cancellare. Un servizio può riscrivere un documento d'ufficio mentre lo riceve: se la
copia è giusta e lo sha256 no, nella riga va quello della copia. Chi quell'archivio non lo apre si ferma e lo chiede a chi possiede il repo: non deposita
il file qui «intanto».

**Un documento cita un originale dalla sua riga**: `sources: ["_raw/originals.md"]` nel frontmatter (o
l'elenco cifrato, se la riga è lì), e
nella frase il nome del file e il punto (la pagina, il foglio). Uno rimasto in git da prima si cita col suo
percorso, `sources: ["_raw/<file>"]`, finché non passa in un archivio. Che l'archivio abbia ancora quel file, e
che sia lui, lo verifica ogni tanto chi possiede il repo, dallo sha256.

Due testi entrano in `_raw/` per intero, ciascuno sotto il proprio contratto, scritto più sotto: la
trascrizione di una registrazione, e il materiale preso da un sistema.

**Il materiale che viene da fuori non entra mai direttamente nello strato curato.** La cura (estratto,
sintesi, scheda) è un file **nuovo** che cita l'originale: il confronto con lo strato 0 è il criterio
principale di ogni review di fedeltà, e senza quella riga non c'è contro cosa verificare.

**Di un audio entra la trascrizione.** La soglia di sensibilità si decide contro il contenuto, e il
contenuto di un audio non si legge: la classificazione, che è un passo obbligatorio, non si può
fare. La trascrizione viene quindi **prima** dell'ingresso, e un audio non ancora trascritto non
si deposita «intanto»: resta nello staging e si produce una richiesta a chi possiede il repo,
come per un file la cui destinazione è un repo che non si ha in clone, o, dalla chat, in cui non
si può scrivere.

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

**Di una registrazione la riga di `originals.md` dice, in «che cosa contiene», anche durata e dimensione**, sotto un
**identificatore che seleziona un originale solo**, perché il nome con cui il derivato dichiara ciò che
rende deve pescare una riga e non due. La trascrizione sta accanto a quel file. Un manifest di lotto
scritto prima, con gli stessi dati, vale ancora.

Non compra tutto, e vale saperlo: quella riga non è l'audio. Una review fatta contro di lei verifica che
il derivato dichiari da dove viene e che l'originale sia ritrovabile e riconoscibile; **non** verifica il
testo contro il parlato. Quella la fa solo chi riascolta, ed è la ragione per cui il punto 4 dice che
l'autorevole resta l'audio.

**Cosa si può correggere di un derivato già depositato.** Il corpo no, mai: è il punto 2.
**La sua intestazione sì**, a una condizione: la correzione deve rendere vera una
dichiarazione su una derivazione **già avvenuta**. Aggiungere la somma del vocabolario con
cui quel file è nato è questo, e non è un'edizione della trascrizione, perché l'intestazione
afferma sulla derivazione e non sul dominio di cui il testo parla. Cambiarla per descrivere
una derivazione **diversa** non è una correzione: quella si rifà, e il file si sostituisce.
Una passata del genere chiude con una voce di journal `fix`, che cambia la cosa, non
`correction`, che corregge il record.

Le deroghe a «lo strato 0 è immutabile» sono questa e il livello di cifratura nel nome (il
capoverso qui sotto), e vale la pena dire **contro cosa**, o le si allarga al primo caso comodo. Un
originale depositato non si tocca mai, nemmeno per rinominarlo, se non per cambiargli livello. Il
**corpo** di un derivato non si tocca mai, perché è la riproduzione. Solo la sua
**intestazione** si corregge, e solo perché un derivato non è arrivato da fuori: lo ha
fabbricato questo repo, e l'intestazione è l'etichetta che ci ha messo sopra. Portare un originale
in un archivio, a copia verificata, non lo tocca: cambia dove sta. Per il
resto il nome del file sta fuori dalla deroga in tutti e tre i casi, perché è come il file si ritrova.

**Un file che la soglia del `CLAUDE.md` vuole cifrato porta il livello nel nome**, e il nome si decide
**prima** di depositarlo: `accessi.md` entra come `accessi.secret.md`, e non gli si aggiunge
altro. Se il nome d'arrivo dice già ciò che si cifra (una diagnosi, un importo), entra con uno che
dice la categoria, perché il nome di un file cifrato si legge in chiaro; quello d'arrivo, se serve, si
annota in un file cifrato allo stesso livello. Dopo il deposito il nome cambia solo se cambia il
livello. **In una cartella cifrata per intero il livello nel nome non si mette**: il file è già
cifrato, e il nome può spostarlo sotto un'altra chiave. Fanno eccezione i file di
`credentials/`: gli script li cercano per nome, `.secret.` compreso, e il livello resta anche se la
cartella è cifrata per intero. Se quella cartella ha una chiave sua, diversa da
`confidential` (e da `confidential-2` e così via, dopo una revoca), nel `.gitattributes` la sua riga va
sotto quelle dei livelli: messa sopra, un `.secret.` lì dentro prende la chiave di default. Con la
chiave di default o con `confidential` va sopra: in quel file vince l'ultima riga che combacia.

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
- **l'indice di ciò che è già entrato da un sistema si deriva dai file depositati, non si mantiene.** Un elenco
  a parte diverge dal primo deposito che nessuno gli riporta;
- **il lotto è piatto.** Rispecchiare in cartelle la gerarchia della sorgente sarebbe una copia
  *parziale* di ciò che `source_ancestors` dice per intero, e una copia parziale si legge come
  completa; in più renderebbe impossibile importare prima una foglia e poi il suo genitore senza
  **spostare** file, che sullo strato 0 è vietato.

Quello che questo repo pretende è il contratto, non lo strumento: come il materiale arrivi fin qui
non è un suo mestiere, e un file che porta questi campi si può confrontare con la propria sorgente
chiunque ce l'abbia portato.

**La classificazione di sensibilità è un passo obbligatorio**, e si decide contro la
soglia che il `CLAUDE.md` di questo repo dichiara sotto «Dato personale: la soglia di questa org». Due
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
f=$(git check-attr filter -- "$dest" | sed 's/.*: //'); k=${f#git-crypt}; k=${k#-}
case "$f" in
  unspecified|unset) ;;
  git-crypt|git-crypt-*) [ -f "$(git rev-parse --git-dir)/git-crypt/keys/${k:-default}" ] &&
    git config --get "filter.$f.clean" | grep -q . ;;
  *) git config --get "filter.$f.clean" | grep -q . ;;
esac
```

Il primo dice **quale** filtro dichiara quel path, che è l'unica cosa che `check-attr` sa
dire; il secondo dice se questo clone cifra con quella chiave, e chiede **tutte e due** le cose: il
file della chiave e il filtro configurato. Il filtro da solo non basta, perché un clone senza chiave può averne uno
che ferma il testo in chiaro (`install-crypt-clean` del kit); la chiave da sola nemmeno, perché un
`git-crypt lock -a` lanciato da un altro worktree toglie il filtro a tutti. Uscita diversa da 0: non si scrive. Lo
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
  soglia del `CLAUDE.md` sono quasi tutti. Un allarme che urla su ciò che è corretto smette di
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
commit sul proprio branch e una PR, che arriva a `main` come ogni altra modifica: lo dice la
sezione «Come si porta una modifica a main» del `CLAUDE.md`.

**Una voce di journal per ogni ingresso, e nessun registro parallelo.** Si scrive un file nuovo
in `log/`, col nome che la testa di `log.md` dice, con `op` `seed`, **una voce per sessione di triage e
per repo di destinazione**, con l'elenco dei file. Non una per file: il dettaglio per file sta
nel diff del commit, e git è la fonte della provenienza, che non si duplica. Se un giro di
triage atterra in due function repo, sono due voci, una per repo. `seed` e `ingest` restano due momenti diversi:
il triage chiude con `seed`, l'indicizzazione che porta il materiale nell'overlay chiude
con `ingest`. Un triage che scrivesse `ingest` direbbe indicizzato un materiale che
nell'overlay non è ancora arrivato.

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

**Se la destinazione giusta è un function repo che non hai in clone, o, dalla chat, in cui
non puoi scrivere, ci si ferma.** Si produce una richiesta all'owner, invece di depositare «intanto» nel repo sbagliato: un
file entrato nel repo sbagliato resta nella history di quel repo. La richiesta **nomina la
destinazione e mai il contenuto**: la root è l'handbook clonato da ogni onboardato, cioè
l'audience più larga, e descriverci del materiale ristretto ne consegna una parte a tutti.

**Una cosa che questo flusso incontra non è decisa**: cosa succede rilanciando lo stesso file due
volte, cioè su cosa si riconosce «lo stesso materiale» (lo sha256 riconosce il file identico, non la sua
revisione) e cosa farne quando lo si riconosce. Chi ci incappa scrive cosa ha fatto nella sua voce di
journal e non inventa una regola sul momento: la domanda è aperta nella documentazione di architettura
dell'org, non distribuita con questo repo.
<!-- /kit:normativo -->

## Un file cifrato si dichiara in chiaro

È il consiglio del kit per la soglia che il `CLAUDE.md` di questo repo dichiara, fuori dai blocchi perché
l'org può scegliere altro.

Una cosa che dura (una persona, una pratica, un contratto) ha una scheda in chiaro che dice quale file
riservato esiste, a che livello (`.secret.` o `.confidential.`), che cosa contiene per categoria e quando
serve, mai il contenuto. Anche il nome di un file cifrato si legge in chiaro: dice la categoria, mai il
fatto. Chi ha bisogno di un dato riservato che non può aprire lo chiede, non lo stima. **Se la soglia del
`CLAUDE.md` vieta quel nome nelle pagine in chiaro, vale la soglia**: la scheda dice la categoria, e il
nome resta nel file cifrato.

**Il prezzo di cifrare il singolo file**: ciò che è in chiaro lo legge chiunque arrivi al repo, compresi
chi ospita il remote e il fornitore del modello, e un file sensibile senza il livello nel nome entra in
chiaro. Dove il `.gitattributes` dichiara l'area sensibile (`contracts/** kit-sensitive`) il pre-commit lo
rifiuta, sui cloni con gli hook attivi, tranne i tipi di file che la dichiarazione lascia fuori, di solito le
pagine `.md`. Dalla chat e dal sito nessuno lo ferma. Il livello
si decide quindi prima di scrivere il file, non dopo.
