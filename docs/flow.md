# Il flusso: come un file entra e diventa conoscenza

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha un file in mano e non sa qual è il gesto successivo, e a chi ha già del
materiale dentro un repo e non sa che cosa manchi perché diventi conoscenza. È la tappa 4 del
percorso di `docs/guide.md`.

## Le quattro fasi

Il confine fra due fasi non è dove cambia lo strumento: è dove cambia **che tipo di affermazione**
è il materiale, e quindi chi ne risponde.

| fase | da → a | di che cosa risponde | quale gate la chiude |
|---|---|---|---|
| **acquisizione** | fuori → staging | portare dentro fedelmente, con la provenienza | nessuno: lo staging è ignorato da git |
| **triage** | staging → strato 0 del repo giusto | se il materiale entra, per quale **audience**, con quale **sensibilità** | una persona, un branch, una PR, il review gate nel profilo rigoroso o i controlli sul forge nel semplice, e una voce `seed` nel journal |
| **cura** | strato 0 → documento curato | derivare il documento, che dichiara da dove viene | nel rigoroso il review gate; nel semplice i controlli sul forge e chi ha chiesto la pagina, che ne approva il diff |
| **ingest** | curato e strato 0 → overlay | i **link tipizzati** del grafo | un rilevatore di novità davanti, un verificatore dietro, e il watermark `coverage:` |

**La prima riga è quella che il kit non possiede**, e questa pagina dice fin dove la possiede.

**Tre cose che sembrano fasi e non lo sono**, e chiamarle così fa sbagliare chi le colloca. La
**derivazione** — la trascrizione di un materiale il cui contenuto non si legge — sta fra
acquisizione e triage e non è una fase a sé. Il **rilevamento della deriva** è un **predicato** sul
record che l'acquisizione ha lasciato, non un passo del flusso. E il **confine di export**, cioè
che cosa può uscire dal perimetro, sta su un asse del tutto diverso.

## Fase 1 — acquisizione: è fuori dal kit, per scelta

Chi la esegue: l'istanza. Strumento spedito dal kit: **nessuno**. Che cosa lascia: file nella
cartella di staging. Gate: nessuno, perché lo staging è ignorato da git.

Il confine è dichiarato, e passa dentro l'acquisizione invece che attorno: **dentro** il perimetro
del kit stanno il contratto di deposito e il macchinario che ci lavora — l'indice di ciò che è già
entrato e il rilevamento della deriva — che sono gli stessi per ogni sorgente; **fuori** sta il
client di ciascuna sorgente, con la sua autenticazione, la sua paginazione e il suo modo di
rendere il contenuto. I client sono molti e divergono, il contratto è uno.

**Il contratto di deposito** sono i campi che un file portato da un sistema dichiara nel proprio
frontmatter, e che `.claude/rules/intake.md` di ogni function repo elenca per esteso. Le due famiglie sono
due specie diverse, e la distinzione vale più dell'elenco.

- **`source_*` è macchinario condiviso, e il set è chiuso**: otto nomi, e nessuno di loro può
  parlare di una sorgente sola, perché ci lavorano strumenti che servono tutte le sorgenti.
- **`retrieved_*` è il verbale di una lettura, e il set è aperto**: può portare il vocabolario
  della sorgente, a condizione che nessuno strumento condiviso ci dipenda.

**Il campo che non viene in mente e che serve di più è `source_instance`.** Un identificatore è
unico **dentro** un'istanza della sorgente: un indice chiavato sul solo identificatore collide in
silenzio il giorno in cui arriva la seconda istanza dello stesso sistema, e non sbaglia
rumorosamente — restituisce l'oggetto sbagliato. Un workspace aziendale accanto a uno personale è
il caso normale.

**Perché questa sezione esiste**: chi riceve il kit deve sapere che quel pezzo manca **per scelta**.
Senza questa riga se lo costruisce credendo di aver sbagliato a cercare, e lo costruisce senza il
contratto, che è la sola parte che il kit gli avrebbe dato.

## Fase 2 — triage: dallo staging allo strato 0

Chi la esegue: una persona, con una skill che propone. Strumento: la skill `kb:triage`,
descritta in `triage/README.md`. Che cosa lascia: file nello strato 0 del function repo giusto,
più una voce `seed` nel journal di quel repo. Gate: una persona che conferma, un branch, una PR, e
poi la strada del repo fino a `main`, qui sotto.

I passi della skill sono sette, e hanno questi nomi: Discover, Deve entrare?, Classify, Propose,
Leggi la destinazione, Apply, Log e commit. La skill è **propose-first**: le due decisioni che non
prende da sola sono l'ingresso e l'audience — le propone e le fa confermare.

**Il triage non è un permesso di scrittura**: produce commit su un branch e una PR, e a
`main` si arriva per la strada che il repo ha già. **Nel profilo rigoroso**, e in
un'organizzazione nata prima dei profili, è il review gate (`docs/gate.md`). **Nel semplice** il gate non c'è: è la sezione «Come si porta una modifica a main»
del `CLAUDE.md` del repo, coi controlli del kit sul forge. In una kb personale, dove scrive una persona
sola, di norma PR e gate non ci sono: il branch lo porta su `main` lei.

**Il triage non è obbligatorio per lavorare.** Le regole di merito viaggiano per esteso in
ogni function repo (`CLAUDE.md` e `.claude/rules/`), che per la regola di audience è autosufficiente: chi non ha
installato la skill non è bloccato. La skill rende il lavoro comodo e uniforme, non possibile.

**Un prerequisito che il kit non spedisce compilato**: il manifest `triage.json`, che dice alla
skill quali repo esistono e che cosa ciascuno accetta (il template dell'umbrella personale ne porta
lo scheletro). Lo scrive l'host, e senza quel file la skill si ferma e
chiede, invece di indovinare. Il contratto è in `triage/references/manifest.md`. **Lo stesso file
serve anche alla cura**: la skill di cura lo legge per sapere quale sia lo strato curato del repo in
cui lavora, e senza si ferma e chiede anche lei (`curation/SKILL.md`, «Come trova il manifest»).
Come lo scrive l'owner, e dove lo mette, lo dice la guida di istanziazione,
`templates/org-annex/README.md`, al passo 3.

La verifica che lo staging sia davvero ignorato da git si esegue dalla radice dell'umbrella. Nel
profilo rigoroso è il passo 12 dell'`onboarding.md` che l'istanza materializza: il comando sta lì,
insieme alla ragione per cui va eseguito **in quel clone** e non nel template da cui il clone
deriva. Nel semplice quel file non c'è, e il comando è `git check-ignore -q _triage/prova.md`, che
esce 0, eseguito da chi fa il triage da Claude Code, sul proprio clone.

## Perché si passa dal triage e non si scrive direttamente nello strato 0

Lo staging è **uno solo**, e sta nella radice dell'umbrella. Chi riceve un documento spesso non sa
ancora a quale audience appartiene, e quella è esattamente la decisione che il triage prende: uno
staging per function repo la chiederebbe **prima**, cioè annullerebbe il triage.

**La distinzione che regge il perché**, e che è la parte da non saltare: il triage prende decisioni
di specie diversa. L'**audience** dipende da che cosa il materiale parla, e la provenienza la
vincola — da uno spazio di prodotto viene materiale di prodotto. La **sensibilità** dipende dal
**contenuto**, e la provenienza non la vincola affatto: in uno spazio di prodotto ci sta il
contratto di un cliente. Ne segue che una dichiarazione di provenienza può pre-rispondere alla
prima e **mai** alla seconda, e quindi che un'acquisizione automatica deposita sempre nello staging
anche quando sa già dove il materiale andrà a finire.

**Il costo del salto**, se qualcuno lo fa lo stesso: un file entrato nel repo sbagliato resta nella
history di quel repo, e toglierlo non è una cancellazione.

## Le tre decisioni, in ordine

Le regole di merito stanno per esteso nella sezione «Ingresso di materiale» di
`templates/org-annex/function-repo/.claude/rules/intake.md`; nell'istanza lo stesso testo vive nello stesso path di
ciascun function repo, ed è quella la copia che comanda. Qui c'è a che cosa servono e in che ordine
si pongono.

**La prima domanda non è dove va: è se deve entrare.** Viene prima delle altre perché un materiale
di audience ovvia e non riservato passa sia l'audience sia la sensibilità senza che niente lo
fermi, anche quando non dovrebbe entrare affatto. Il test che decide è uno: **congelato, vale
ancora?** Un documento congelato continua a dire una cosa vera e resta verificabile per anni: entra.
Un **registro** il cui valore è essere corrente — chi è stato contattato, a che stadio sta una
trattativa — congelato non vale niente, e il sistema che lo tiene ne è il proprietario; una copia
qui dentro sarebbe stantia il giorno dopo, e sarebbero due fonti che divergono in silenzio.

**Il test che viene in mente da solo non funziona**, e va saputo prima di riscoprirlo: *qualcuno lo
aggiorna là, e la sua modifica non passa da una PR*. È vero di **ogni** sorgente, quindi come
criterio escluderebbe tutto.

**L'esclusione è del registro, non del contenitore.** Sotto il ramo che tiene un registro ci stanno
documenti, e quelli entrano come qualunque altro. Chi applica la regola al ramo intero li perde, e
non se ne accorge, perché non li ha mai elencati.

**La seconda decisione è l'audience**, e risponde a: in quale function repo. **La terza è la
sensibilità**, e risponde a: in chiaro o sotto un pattern cifrato, contro la soglia che quel repo
dichiara nel proprio `CLAUDE.md`. La sensibilità **fallisce chiusa**, e la regola porta con sé due
precisazioni senza cui spinge dalla parte sbagliata: il dubbio che fa fermare è quello che resta
**dopo aver guardato il file** — «non l'ho classificato» non è un dubbio, è il passo saltato — e
quando il dubbio resta non si cifra per prudenza: si chiede a chi possiede il repo.

**Un audio non entra come audio.** La sensibilità si decide contro il contenuto, e il contenuto di
un audio non si legge: la classificazione, che è un passo obbligatorio, non si può fare. La
trascrizione viene quindi **prima** dell'ingresso. E la classe non è un'estensione: è il materiale
il cui contenuto è **parlato e non si legge**, quindi una registrazione di schermo narrata ci
ricade e un video muto no.

## Fase 3 — cura: dallo strato 0 al documento curato

Chi la esegue: una persona, con una skill che propone. Strumento spedito dal kit: la skill
`kb:curate`, con lo strumento `scripts/curate-page`. Che cosa lascia: un documento curato
che dichiara da dove viene. Gate: la strada del repo fino a `main`, la stessa della fase 2.

È una fase a sé, separata dal triage, e la ragione è la sola che conta: **è lì che il materiale
smette di riprodurre e comincia ad affermare**. Il gesto, passo per passo, è `docs/curation.md`.

## Fase 4 — ingest: il grafo

Chi la esegue: il motore, con un turno di modello in mezzo. Strumento:
`ingestion/scripts/wiki-pipeline.py`. Che cosa lascia: link tipizzati in un registry append-only,
più un watermark `coverage:` nel journal. Gate: un rilevatore di novità davanti al modello e un
verificatore dietro.

Le fasi del motore sono **tre** — novità, linker, verifica — e il runner **non** è una quarta: non
tiene nessuna regola propria, chiama le stesse funzioni dei tre script, e si può scavalcare
invocandoli direttamente. I sottocomandi sono `novelty`, `directive`, `promote` e `run`.

**Il linker è un turno di modello, non uno script.** Il modello non scrive mai nel registry:
propone archi tipizzati e portatori di provenienza attraverso una CLI validata, in un'area di
staging, e un verificatore senza modello ricontrolla ogni proposta prima che qualcosa arrivi al
registry, che è la fonte di verità.

**I tre innesti che l'host deve fornire**, e che sono la ragione per cui il quick start non è
eseguibile così com'è:

- **`linker_cmd`** — il comando che legge la direttiva e propone gli archi. Senza, il sottocomando
  `run` si ferma e dice di usare la sequenza `novelty`, `directive`, `promote`.
- **`policy_cmd`** — il gate che rilegge la **tua** fonte di verità per ogni record. Senza, il
  motore rifiuta di partire, a meno che la configurazione dichiari `"allow_no_policy": true`.
- **`scrub_cmd`** — il ripulitore delle etichette. Stessa forma: senza, serve
  `"allow_no_scrub": true`.

Le due uscite di comodo esistono apposta, e sono **esplicite**: girare senza gate è permesso,
ma va detto ad alta voce nella configurazione, invece di succedere in silenzio. Il controllo
avviene all'apertura della configurazione e non al momento di promuovere: il giro di novità fa
avanzare lo stato, quindi una configurazione che non potrebbe mai promuovere consumerebbe un giro
prima che qualcuno se ne accorga.

Il giro completo si lancia dall'albero della kb, che è dove stanno la configurazione e il
materiale. `<kit>` nella riga qui sotto è il percorso di un **clone git di kb-kit**, e va
sostituito prima di eseguirla: copiata così, la shell legge `<` come una redirezione e la riga
non parte. È la convenzione che `docs/guide.md` dichiara per tutta la guida.

```sh
python3 <kit>/ingestion/scripts/wiki-pipeline.py --config wiki-pipeline.json run
```

Il runner stampa che cosa ha fatto ogni fase, e quanti archi ciascun gate ha scartato: su un
giro su materiale vero quel numero è quello che vale la pena leggere, perché dice se i gate
stanno guardando qualcosa.

**`seed` e `ingest` sono due momenti diversi**, e il journal li distingue: il triage chiude con
`seed`, l'indicizzazione che porta il materiale nell'overlay chiude con `ingest` e il suo
watermark. Un triage che scrivesse `ingest` mentirebbe al conteggio di copertura.

## Quali skill esistono, per quale fase, e quali no

| fase | skill spedita dal kit | dove vive |
|---|---|---|
| istanziazione, prima di tutte | `kb:setup` | skill engine, installata per-utente |
| aggiornamento, quando il kit cambia | `kb:update` | skill engine, installata per-utente |
| acquisizione | nessuna | — |
| triage | `kb:triage` | skill engine, installata per-utente |
| cura | `kb:curate` | skill engine, installata per-utente |
| ingest | `kb:ingest` | skill engine, installata per-utente |
| trasversale, dove un repo ha acceso il secondo livello di cifratura | `kb:access` | skill engine, installata per-utente |
| scrittura dalla chat di claude.ai, nel profilo semplice | `kb:contribute` | nel plugin, accanto alle skill engine; non è una skill engine: non esegue niente, porta in chat il flusso e le fermate, e fa leggere il `CLAUDE.md` del repo |
| lettura: una domanda sulla kb, da un clone o dalla chat | `kb:query` | nel plugin, accanto alle skill engine; non è una skill engine: legge e cita, e nella kb non scrive niente |
| trasversale, sull'umbrella | `<org>-block`, la skill di blocco dell'org | dentro l'umbrella dell'istanza; da una sessione in un function repo non si invoca, se ne legge il file |
| trasversale, su un function repo | `<org>-<function>-ops`, la skill di ops della funzione | dentro ogni function repo |
| trasversale, su un tier personale | `<tier>-ops`, la skill di ops del tier | dentro il tier |

**Due specie di skill, e si installano diversamente.** Una **skill engine** è multi-tenant: opera
su più istanze, quindi si installa per-utente e **non** si copia dentro un repo — un fork per org
sarebbero N copie dello stesso motore, che divergono al primo caso particolare. Una **skill di
template** è legata all'harness di un repo e viaggia col clone. Le sei skill engine arrivano
per una di due strade, e il README di kb-kit, il repository di distribuzione, le descrive tutte e
due nella sezione «Installazione»:

- **il plugin di Claude Code** (sezione «Canale 1»): due comandi, senza clonare niente a mano, e le skill
  compaiono col prefisso del plugin, `kb:setup`, `kb:update`,
  `kb:triage`, `kb:curate`, `kb:ingest` e `kb:access`, con accanto la skill di contributo, `kb:contribute`, e
  quella di lettura, `kb:query`. È la strada di chi usa la kb;
- **il clone diretto** (sezione «Canale 2»): un clone git di kb-kit e un link per-utente per
  ogni skill, che su Claude Code si invoca col nome del link, `/kb-setup` e così via. È la strada di chi usa Codex.

Gli strumenti che vogliono un clone git, e i comandi di questa guida che scrivono `<kit>`, non
chiedono il canale 2: chi ha il plugin un clone ce l'ha già sul disco, quello della marketplace,
`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, di solito alla versione
del plugin installato (non sempre: un `git pull` o `claude plugin marketplace update kb-kit`
portano avanti il clone e lasciano il plugin dov'era, e come si verifica lo dice
`docs/updating.md`, passo 1). Si aggiorna con `claude plugin update kb@kb-kit`.

Il nome che leggi in questa tabella è quello col prefisso, come compare dal plugin e su Codex anche
da un clone che porta il manifest del plugin; coi link per-utente del canale 2, su Claude Code, la stessa skill si invoca col nome del link,
`/kb-setup` e così via.

**Tre delle quattro fasi hanno una skill spedita dal kit**, e l'acquisizione resta l'unica senza;
le altre skill stanno fuori dalle fasi, ed è la tabella qui sopra a dirlo: quella di
istanziazione viene prima di tutte, quella di aggiornamento torna ogni volta che il kit cambia,
quella degli accessi serve quando una persona o un agente deve aprire i file riservati, o non deve più,
e quella di contributo è la strada da cui una modifica chiesta in chat arriva a `main`, qualunque
sia la fase.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0005-intake-triage.md` (il triage, le tre
decisioni, lo staging unico), `adr/0012-deposit-provenance-contract.md` (le quattro fasi e il
confine dell'acquisizione), `adr/0011-audio-derivative-contract.md` (perché un audio non entra
come audio) e `adr/0003-ingestion-engine-e-profili.md` (il motore e i due profili).

Il contratto del motore viaggia invece con questo repository e si legge:
`ingestion/references/pipeline-contract.md`.
