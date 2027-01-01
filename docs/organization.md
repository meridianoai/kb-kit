# Un'organizzazione: umbrella, repo per funzione, quanti e quando

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi sta per aprire i repo di un'organizzazione e non sa quanti, e a chi due anni
dopo deve decidere se una funzione nuova merita un repo suo invece di una cartella dentro un repo
che esiste già. È la tappa 2 del percorso di `docs/guide.md`, e la tappa 1 — `docs/model.md` — si
legge prima, perché il criterio di questa pagina dipende da quel modello.

## La forma: un handbook più un repo per funzione

Un'organizzazione istanziata con questo kit è **un umbrella più N function repo**.

L'**umbrella** è l'handbook dell'org: struttura, convenzioni, mappa dei repo, profilo
dell'organizzazione, access matrix. Lo clona chiunque sia onboardato, e per questo non tiene
**nessun segreto** e non ha overlay: è handbook e basta.

Ogni **function repo** è **self-contained**: il contenuto della funzione, l'harness con cui lo si
lavora — gli script in `tools/`, le credenziali, la skill di ops — stanno tutti lì dentro. Chi
lavora su una funzione sola clona quel repo e ha tutto, senza vedere le altre. È la proprietà che
rende il repo l'unità di consegna: un function repo si può dare a qualcuno da solo.

Dentro ciascuno stanno i **tre strati** — gli originali, il contenuto curato, l'overlay che linka
i primi due — e chi li vuole per esteso li trova in `docs/model.md`, con chi scrive in ciascuno.
Qui basta sapere che l'overlay è **per function repo**: i riferimenti che escono da un repo sono
**seam espliciti**, nella forma `repo + percorso`, e non esistono link fra pagine che
attraversino due repo. Il perché sta in `docs/model.md`, sezione «I repo sono i muri del grafo».

## Perché i function repo sono cloni annidati e non submodule

Si clona **prima l'umbrella**, poi ogni function repo **dentro** quella cartella, e il
`.gitignore` dell'umbrella porta una riga per ciascuno. La riga esclude il nome della funzione, non
quello del repo: il clone si fa con la cartella come ultimo argomento,
`git clone <url di kb-dev> dev`, perché senza git crea `kb-dev/`, che resta fuori dall'esclusione.
La ragione che il kit dichiara è una riga sola, nel commento di quel `.gitignore`: ognuno gestisce
il proprio stato.

La conseguenza che la rende necessaria si può affermare perché è meccanica. Il confine
dell'accesso è il repo: una persona clona l'umbrella più i soli function repo a cui ha diritto. Un
legame versionato dall'umbrella verso ogni function repo nominerebbe, **dentro il repo che tutti
clonano**, anche i repo che quella persona non può leggere.

**Il kit non porta una motivazione di progettazione contro i submodule; porta le tre conseguenze
operative, e sono quelle che servono** quando si apre per la prima volta un albero di cloni
annidati:

- un `git pull` nell'umbrella **non tocca** i function repo: ognuno si aggiorna per conto suo
  (nel profilo rigoroso lo dice `templates/org-annex/umbrella/clone-update.md`, § 1);
- vedere una cartella ignorata dentro un repo, qui, **è normale** e non è un clone sbagliato;
- `git submodule update` **non serve e non fa niente**.

Nel profilo rigoroso le ultime due stanno nel passo 1 dell'`onboarding.md` che l'istanza
materializza, cioè nel file che legge chi arriva. Il semplice quel file non lo riceve, e il
`README.md` dell'umbrella, che chi arriva legge, non le porta: chi apre per la prima volta l'albero
dei cloni le trova qui.

La motivazione *di progettazione* — perché questa forma invece dei submodule — nel kit non c'è, e
questa pagina non la inventa: è un confine dichiarato. Che cosa fa il review gate quando un branch
porta un submodule lo dice `docs/gate.md`.

## Quante case servono: tre condizioni, e una sola obbliga

Questa è la domanda che costa se la si risponde male, perché si risponde una volta e poi ci si
convive. Il testo che comanda sta in `templates/org-annex/README.md`, sezione «Quante case
servono, e come si decide»; qui c'è che cosa dice e come lo si applica.

**Il numero giusto è il minimo che soddisfa tre condizioni**, e non uno per categoria di
framework. Le tre sono le sole per cui valga la pena **esaminare** un repo nuovo: un
**proprietario** diverso, un'**audience** diversa, un **regime** diverso (un'altra soglia di
sensibilità, una consegna separata). Se non ne cambia nessuna la domanda non si pone: la casa è
una **cartella** dentro un repo che esiste già, costa zero e non spezza il grafo.

**Le tre non sono simmetriche, ed è la riga che decide.** Proprietario e regime li regge anche una
cartella: chi mantiene una sottocartella lo si dichiara, e un pattern di `.gitattributes` dichiara
cifrato un percorso e non un repo (e lo cifra quando la chiave c'è). L'audience no, perché git concede il clone **per repo**: due materiali in
chiaro che devono essere visti da due insiemi di persone diversi non possono stare nello stesso
repo, qualunque cosa dica la loro collocazione dentro di esso; per i soli segreti basta una named
key, che si dà ad alcune persone dentro lo stesso repo. Quindi l'audience è l'unica delle tre che
**obbliga** ad aprire un repo; le altre due sono ragioni per valutarlo, non per farlo.

**Il costo dei due errori non è lo stesso, e nessuno strumento segnala nessuno dei due.** Un repo
di troppo è un muro nel grafo — il meccanismo lo spiega `docs/model.md` — e uno di meno è un
perimetro che mente.

**Il volume non è fra le tre**, ed è la trappola in cui cade per prima l'analisi che si mette a
contare i file. Un materiale voluminoso può essere lo specchio di un sistema che ha già il proprio
record altrove, e allora non giustifica niente, perché non deve nemmeno entrare: se qualcosa debba
entrare affatto è una domanda che viene prima di questa, e la porta il blocco «Ingresso di
materiale» di `.claude/rules/intake.md` del function repo.

**Un framework di processo serve come vocabolario, non come unità di partizione.** Ancorare i nomi
a uno standard ha due vantaggi reali — un confine contestato si discute contro un riferimento
invece che contro un'opinione, e chi arriva riconosce le categorie senza che gliele spieghino — e
quello che non fa è dire quante case aprire. Chi partiziona con quello e basta **sovra-partiziona
per costruzione**: tredici categorie applicate a un'azienda di tre persone producono confini che
esistono nel framework e non nell'azienda.

**Quando due funzioni restano candidate le domande sono due, e l'ordine conta.**

1. *Quale funzione smette di funzionare se questo materiale sparisce?* Se la risposta è «nessuna,
   ma sarebbe un peccato», è **contesto** e non materiale di quella funzione.
2. *Nessuna risponde?* Ci si ferma e si apre una decisione, invece di depositare «intanto» nel
   repo più vicino. Un file entrato nel repo sbagliato resta nella history di quel repo, e l'unica
   uscita è ricrearlo altrove lasciando l'originale dov'era.

## Il nome di una funzione si prova contro due vocabolari

Il primo vocabolario è quello del **mestiere**, e dà i candidati; il secondo è quello del
**dominio dell'istanza**, e ha diritto di veto: un nome perfetto nel primo può essere già occupato
nel secondo. È l'avvertenza che un elenco di nomi spedito senza contesto non può portare, e chi ne
ha più bisogno è proprio l'istanza il cui dominio collide, perché se ne accorgerà quando il repo
ha già una history.

Il caso che il kit riporta sta sulla categoria commerciale, e quello che vale non è il nome
scelto: è **come** i due candidati migliori sono caduti.

- Il primo è caduto per una **collisione esterna**. Aveva la provenienza migliore sulla carta, e
  nell'ambito in cui una SaaS vende quella parola indica un **segmento di mercato**: un repo così
  chiamato si sarebbe letto come «il team che vende alle piccole imprese».
- Il secondo è caduto per una **collisione interna**, ed è il caso più istruttivo perché la
  provenienza ce l'aveva anche migliore: è inutilizzabile in un'istanza il cui prodotto è la
  gestione di interventi sul campo, dove quella parola è già vocabolario di dominio.

**Una provenienza si scrive con la fonte e la data, o non è una provenienza**: «l'handbook di una
nota azienda» non è verificabile, quindi è un'opinione con un testimone. Le due provenienze per
esteso stanno nella sezione citata sopra.

**Il set di default ha una voce sola, ed è voluto.** Le altre non le ha misurate nessuna istanza,
e un elenco scritto a tavolino sarebbe l'unica parte di questo kit che nessuno può smentire: una
voce entra lì quando un'istanza chiude la scelta di un nome con le sue alternative scartate e la
loro provenienza.

## Aprirne uno due anni dopo

La domanda si pone allo stesso modo del primo giorno — le tre condizioni, e solo l'audience
obbliga — ma c'è una cosa in più da rileggere.

**Quante funzioni servano dipende dallo stadio dell'org, non dalla sua dimensione.** Con un
prodotto solo la strategia di prodotto è la strategia dell'azienda, e un repo a parte per la
strategia non ha oggetto. **Con due oggetti da far crescere quella conclusione cade**, e il repo
che prima non aveva oggetto ce l'ha. È la condizione da rileggere quando l'org cambia stadio:
senza, la domanda torna ogni sei mesi e ogni volta si risponde da capo.

**Se la risposta è sì, il repo non si copia a mano**: quello che si dimentica non dà nessun segnale.
Un repo senza label non regge la convenzione delle issue, uno che manca da `triage.json` il triage
e la cura non lo vedono, e un clone che l'umbrella non ignora gli sporca l'albero e il suo gate non parte.
`scripts/setup-instance` con `--add-function` costruisce quel solo repo dentro l'umbrella esistente
con le stesse garanzie della nascita, si ferma prima del forge e stampa ciò che resta, misurando che
cosa manca nell'umbrella, che non tocca. La procedura sta in `templates/org-annex/README.md`,
sezione «Un function repo in più, su un'istanza che esiste».

## Il perimetro si dichiara nel repo, non solo nell'handbook

Ogni function repo dichiara il proprio perimetro nel proprio `CLAUDE.md`, e la dichiarazione porta
**due elenchi**: che cosa il repo copre, e che cosa non copre. **Il secondo è quello che serve**,
perché nomina il repo che tiene ciascuna cosa esclusa: dire che cosa un repo copre lo sa fare
chiunque, dire dove va a finire ciò che non copre è quello che impedisce di depositare lì per
comodità.

**Perché sta in quel file e non nell'handbook**, ed è una ragione meccanica: il reviewer del
review gate ha davanti il `CLAUDE.md` del repo in review e non l'handbook dell'org, quindi è
l'unico posto in cui una riga di perimetro diventa **citabile**. Senza, un diff che porta
materiale fuori perimetro si contesta solo con un'impressione, e un'impressione non regge contro
un verdetto.

Il testo che comanda sta in `templates/org-annex/function-repo/CLAUDE.md`, sezione «Perimetro»;
nell'istanza lo stesso testo vive nel `CLAUDE.md` di ciascun function repo, e i due elenchi si
riscrivono lì.

## Passare materiale da una funzione all'altra: l'esperienza di un'istanza

Questa sezione è l'esperienza di un'istanza sola, non una regola: nessuno strumento del kit la
verifica e nessun template la prescrive. Il perimetro dice dove una cosa vive, e un seam
`repo + percorso` dice come la si cita. Nessuno dei due dice come la si **consegna**, cioè come chi
riceve sappia che è stata emessa, a quale stato si riferisce e se la prossima mossa è sua.

**Ciò che ha retto è l'unità: un pacchetto datato con il suo manifest del lotto**, emesso quando si
vuole che l'altra funzione faccia qualcosa. Nell'istanza si chiama *transmittal*, il termine del
document control dell'ingegneria e delle costruzioni per l'invio formale di un insieme di documenti.
È una cartella che chi manda tiene da sé, con un `index.md` che dice da quale funzione a quale, dove
atterra, perché è stato emesso (per un'azione, per informazione, in risposta a una domanda) e quale
pacchetto sostituisce. Poi le sezioni: che cosa ha fatto scattare l'emissione, che cosa contiene con
la somma di ogni file, che cosa non contiene apposta, **che cosa il destinatario deve farne**, a chi
si manda una domanda. Chi riceve non ne riscrive il corpo. Dove riceve lo dichiara lui: in un function
repo passa dallo staging come ogni altro materiale, e il manifest può pre-rispondere all'audience,
mai alla sensibilità, che resta da decidere guardando il contenuto.

**Com'è andata, misurato il 2026-10-31 su una sessantina di pacchetti in meno di due mesi.** Le somme
hanno combaciato sempre, e il corpo è rimasto intatto in tutti i depositi confrontati salvo uno, con un
a capo dichiarato. Il deposito ha una mediana di poche ore e una coda: 8 su 40 oltre quattro giorni.
Delle 31 azioni chieste nei 32 pacchetti classificati, 22 risultano fatte con una traccia, 3 in corso e
6 no.

**Il limite da leggere prima di adottarla:** mittente e depositante sono stati persone diverse in 3
depositi su 40. Il resto è la stessa persona, su due sessioni di agenti, con tutti i cloni in mano. La
forma è provata come disciplina fra sessioni, molto più che come canale fra persone.

**Che cosa non ha retto**, ed è la parte da non copiare.

- **Un pacchetto emesso può non arrivare, e nessuno lo vede.** 13 su 54 non sono mai stati depositati:
  4 sostituiti prima, gli altri fermi o lasciati cadere, 2 ancora recenti. Tre sono rimasti quattro o
  cinque giorni fermi mentre il curato di chi li aveva emessi andava avanti, e lo ha scoperto solo una
  misura fatta apposta. Fra quelli mai depositati c'è il pacchetto che doveva portare il contratto
  stesso.
- **Consegnare non vuol dire leggere.** Una specifica ha citato come vive righe già ritirate, con la
  consegna che lo diceva già depositata, e una consegna depositata non è stata presa in carico.
- **L'immutabilità vale per le somme, non per tutto.** Prima del deposito un pacchetto è arrivato a
  dodici commit nella cartella di chi l'ha emesso, e dopo il deposito due manifest su diciassette sono
  stati ritoccati e ricopiati.
- **Una data scritta per convenzione rischia di leggersi come una scadenza.** L'istanza ha dovuto
  stabilire che la finestra che i manifest riportavano non lo era.

**Che cosa non è stato provato, e quindi non sale.** La regola dell'istanza è in una riga: *si legge un
fatto, si chiede una scelta, si consegna un'azione*. Regge il terzo gesto. Il secondo è stato aggirato:
una sola richiesta formale, ritirata in meno di un'ora e mezza, e sei pacchetti presi da chi riceveva
senza un'emissione dell'altra parte, sotto un permesso dato caso per caso da chi possiede l'istanza. Il
primo è rimasto scritto da una parte sola: il repo che doveva adottarlo tiene ancora il divieto. E
leggere nell'altra funzione presuppone un clone: con un `-` nell'access matrix non si può, e la regola
lì non ha ancora niente da dire. Lo aprirebbe una richiesta vera fra due persone diverse. Quanto al tenere
un contratto in due copie identiche, ha funzionato una volta e fallito una volta, ed è un'altra copia da
presidiare.

## Gli archivi: dove stanno gli originali, e come si scelgono

In git entra testo. Documenti, fogli, immagini, registrazioni ed esportazioni stanno in un **archivio**, e
ogni repo dichiara i suoi: ne serve almeno uno, e lo sceglie chi possiede l'istanza. Di solito va bene il
servizio di file che l'organizzazione usa già. Quattro domande, prima di dichiararlo:

1. **Chi lo deve aprire?** Chi consulta un repo deve poter aprire gli originali che quel repo cita. Due repo
   con audience diverse vogliono due spazi con accessi diversi, quindi due archivi.
2. **Chi lo amministra?** Serve una persona, con un nome, che dia e tolga gli accessi.
3. **Che cosa succede quando qualcuno se ne va?** I file devono appartenere all'organizzazione e non
   all'account di una persona, o se ne vanno con quell'account.
4. **Un file ha un indirizzo che resta valido se lo si sposta o lo si rinomina?** Se sì, quello è il posto
   da scrivere nella riga di `originals.md`. Se no si scrive il percorso, e chi sposta un file corregge la riga.

Due esempi, con ciò che dice la documentazione ufficiale letta il 2027-01-01:

- **SharePoint**: si usa la raccolta di un sito, non la OneDrive di una persona. Quando si elimina un account,
  i suoi file in SharePoint restano accessibili ([Microsoft](https://learn.microsoft.com/en-us/microsoft-365/identity/delete-a-user)),
  mentre la sua OneDrive si conserva per 30 giorni, se nessuno ha cambiato quel termine, e poi va nel cestino
  ([Microsoft](https://learn.microsoft.com/en-us/sharepoint/retention-and-deletion)). Un indirizzo che di norma segue il file
  quando si sposta è il Document ID: un amministratore lo deve attivare, anche nel sito dove il file arriva
  ([Microsoft](https://support.microsoft.com/en-us/sharepoint/admin/enable-and-configure-unique-document-ids)).
- **Google Drive**: si usa un Drive condiviso, non il My Drive di una persona. I file di un Drive condiviso
  sono dell'organizzazione e restano anche se chi li ha aggiunti se ne va
  ([Google](https://support.google.com/a/users/answer/7212025)). L'identificatore di un file, quello che sta nel suo
  link, resta lo stesso anche se il file cambia nome ([Google](https://developers.google.com/workspace/drive/api/guides/about-files)).

Per una kb personale valgono le stesse domande, e la terza diventa: che cosa succede se si rompe il disco? Un
disco solo non è un archivio.

**Come si dichiara.** In `.kit-archives`, alla radice del repo, una riga per archivio: il nome, il servizio e il
posto, e che cosa ci va. Con uno solo:

```
archive: documents | SharePoint, sito Archivio, raccolta Documenti
```

Con più di uno, di ciascuno si dice che cosa ci va, e un archivio riservato è un archivio a sé:

```
archive: contracts | SharePoint, sito Amministrazione | contratti e offerte
archive: projects | Google Drive, Drive condiviso Progetti | disegni, foto, consegne
archive: restricted | SharePoint, sito Direzione | documenti del personale: lo apre solo la direzione
```

Un originale riservato può stare nell'archivio in chiaro o cifrato, e il kit non lo impone: in chiaro lo legge
chiunque abbia accesso a quello spazio, e chi lo ospita; cifrato, chi perde la chiave lo perde. Il nome dell'archivio
è quello che le righe di `originals.md` ripetono, quindi non si cambia dopo.

## L'access matrix: che cos'è, e che cosa decide

È la tabella dell'umbrella che incrocia **ruoli, function repo e servizi**, e si compila **prima**
di collocare qualunque credenziale condivisa. Compilarla dopo vuol dire aver già deciso senza il
criterio.

La legenda della tabella dei ruoli ha tre caselle: `rw` è clone più la chiave di default del repo,
`r` è clone senza la chiave di default, `-` è nessun clone. Una **named key** non sta in quella
tabella: un ruolo che ne ha una resta `r` o `rw`, e la named key la dice la tabella delle chiavi, una riga per chiave, con ciò che si ruota quando esce chi
la ha. Accanto stanno la tabella dei servizi (chi opera col proprio account e con quale ruolo, e la
credenziale custodita, se ce n'è una, con scope, specie, se è dell'org o delegata e sotto quale
chiave) e quella di owner e break-glass.

**Dove va una credenziale lo decidono due condizioni, e si decide su una chiave, non su un repo.**
La prima è la **copertura**, cioè la regola access-lattice: chi la usa ha la chiave, quindi una
credenziale usata da più funzioni va sotto una chiave che hanno tutte. La
seconda è il **contenimento**: chi ha la chiave ha titolo al potere che la credenziale dà, perché
cifrarla sotto una chiave equivale a darla a ciascuno di chi la ha, storia compresa. Prima di tutte e
due si chiede se vada custodita affatto: su una piattaforma con ruoli ognuno usa il proprio account,
e a chi basta il risultato arriva il contenuto, non la credenziale. Le domande per servizio, in
ordine e con gli esempi, stanno al passo 6 della guida di istanziazione; l'invariante viaggia in un
blocco normativo dell'access matrix.

**Il registro dei key holder è una sezione obbligatoria**, e la ragione è che lo strumento di
cifratura registra **fingerprint, non persone**: in `.git-crypt/keys/` ci sono file nominati con
il fingerprint, e l'associazione con la persona esiste solo nella keyring di chi ha eseguito il
comando che l'ha concessa. Senza quella tabella, a un offboarding non sai quale chiave togliere.
Si aggiorna nello stesso momento in cui una chiave si aggiunge o si toglie, non dopo.

**Lo UID della chiave è solo un'etichetta**: git-crypt identifica per fingerprint, quindi una
chiave generata con un indirizzo personale va bene. L'email che conta è quella del **committer**,
che finisce nella history e si configura per-clone.

**Le credenziali** hanno la loro riga nella tabella dei servizi: una credenziale di servizio sta
in `credentials/` del repo che la usa, sotto la chiave che soddisfa le due condizioni; i segreti di
livello owner usati da un tool stanno nel repo admin sotto una chiave dei soli owner, che diventa
una named key quando la chiave di default riceve il primo key holder che non è owner; il login che
una persona usa a mano su un servizio di livello owner non entra nella kb; un esterno di default non
ha chiavi; un host con un clone sbloccato conta fra i key holder; e l'umbrella non tiene nessun
segreto, nemmeno sotto una chiave dei soli owner.

**Il gesto di concedere e togliere una chiave non è qui**: è `docs/encryption.md`, che porta anche
i due casi della chiave e che cosa vuol dire davvero revocare.

## Il come: la guida di istanziazione, per nome e numero

I passi dell'istanziazione, da 0 a 8, stanno in `templates/org-annex/README.md`, sezione «Passi di
istanziazione», e questa pagina non li ricopia. **Il passo 0 è invocare la skill
`kb:setup`** (coi link per-utente del clone diretto, su Claude Code, si invoca col nome del link, `/kb-setup`), che fa le domande di questa pagina, scrive un manifest che leggi e confermi,
e passa la parte meccanica a `scripts/setup-instance`: costruisce tutto in locale, esegue i
sei strumenti e si ferma prima del forge. I passi restano la specifica di ciò che la skill
fa, e il modo di farlo a mano. Vale la pena nominare per numero quelli che questa pagina ha
appena motivato:

- **passo 1** — interrogare il forge prima di scegliere lo slug, poi i repo remoti e le
  **quattro label di stato** su ognuno: le label non si propagano fra repo, e un repo nuovo
  nasce senza. Il percorso che la skill esegue è locale-prima: si costruisce tutto in locale e
  il remoto si crea alla fine da ogni repo;
- **passo 2** — i cloni annidati, nell'ordine detto sopra (nel percorso locale-prima nascono
  già così);
- **passo 3** — copiare i template e sostituire i placeholder, con la distinzione fra i
  placeholder che sostituisci tu e quelli che **devono restare** perché li riempie chi legge;
- **passo 6** — compilare l'access matrix, inclusa la tabella dei key holder;
- **passo 8** — l'onboarding delle persone, due documenti per due audience.

La condizione che dice quando il giro è finito è una sola, e si esegue dalla radice di ogni repo
dell'istanza:

```sh
python3 <kit>/scripts/template-check .
```

Fino a `0 divergenze` e `0 controlli non eseguiti`. La riga di riepilogo porta anche quanti **placeholder** restano da
verificare: su un'istanza fatta a mano possono non essere zero, e sono i segnaposto che il
template lascia apposta a chi legge. Un'istanza costruita dalla skill esce a zero da `template-check`,
`refs-audit` e `frontmatter-audit` su ogni repo al primo giro, e lo strumento lo misura da sé
prima di dire di aver finito.

**La prova a secco toglie la paura del primo giro**, e vale la pena nominarla: non serve creare
niente di reale, un repository nudo per repo in una directory temporanea fa da remote, e il resto
della guida vale identico, salvo i comandi `gh` che parlano col forge, come quelli delle label. La
forma sta al passo 1 della guida di istanziazione, e due sue parti servono: `-b main`, senza cui,
su un git che non ha `init.defaultBranch` configurato, chi clona riceve un clone senza file, e una
cartella col nome dell'org sul forge nel percorso, senza cui l'aggiunta di un function repo esce 2.

## Che cosa questa versione del kit non porta

**Nessuno strumento decide la partizione, né misura se quella che hai è sbagliata.** La skill
di istanziazione la **propone** e la chiede, con risposte candidate; gli eseguibili che il kit
spedisce guardano altro — i riferimenti, il frontmatter, l'indice, i deittici, l'allineamento col
template, il gate — e nessuno di loro guarda quanti repo hai aperto. La decisione è di chi
possiede l'istanza, e quello che il kit spedisce è il criterio.

**Un set di funzioni di default non esiste**, e la tabella che lo porterebbe ha una voce sola per
decisione dichiarata, non per lavoro lasciato a metà.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0002-multi-person-distribution.md`
(l'organizzazione multi-persona, il function repo self-contained, il doppio gate per repo),
`adr/0001-architettura-llm-wiki.md` (i tre strati e la topologia) e
`adr/0004-harness-taxonomy.md` (dove vive l'harness, e le tre specie di credenziali).
