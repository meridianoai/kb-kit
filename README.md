# kb-kit

Motore e template per istanziare una **LLM-wiki** (pattern Karpathy) e un **company brain**,
riusabili su contesti diversi: kb personale, brain di community, company brain aziendale. Non è
contenuto: è un toolkit, distribuito sotto BUSL 1.1 (vedi «Licenza»).

Questo repository è **generato**: contiene solo la parte del kit che serve a chi lo installa. Le
decisioni di progettazione, il registro completo delle modifiche e il quaderno di lavorazione non
viaggiano fin qui, e da questo repository non c'è modo di dedurne l'esistenza.

## Cosa contiene

- `CHANGELOG.md` — cosa è cambiato in questo repository e cosa devi rifare sulla tua istanza. Da
  leggere dopo ogni aggiornamento: `scripts/template-check` dice **che** sei indietro, questo file
  dice **di quanto** e **perché**. Parte dal primo rilascio di kb-kit: vedi la testa del file.
- **docs/guide.md** — la guida d'uso: da dove si comincia, il percorso in ordine, e quale
  strumento si prende in mano in quale situazione. Se non sai da quale file partire, è questo.
- **docs/updating.md** — il giro completo per aggiornare un'istanza quando kb-kit cambia.
- **docs/troubleshooting.md** — i problemi comuni: dal messaggio che uno strumento stampa alla
  causa, a un rimedio e a che cosa si vede quando ha funzionato.
- `docs/model.md`, `docs/flow.md`, `docs/curation.md`, `docs/glossary.md` — usare la kb: il
  modello a tre strati, come un file entra e diventa conoscenza, come si deriva una pagina
  curata, e il glossario dei termini che il kit usa.
- `docs/organization.md`, `docs/encryption.md`, `docs/ingestion.md`, `docs/hosting.md`,
  `docs/maintenance.md` — impiantarla e tenerla viva: come si organizzano i repo di
  un'organizzazione, la cifratura dai due lati, la pipeline che costruisce il grafo, come si
  ospita un'istanza su un server, e con che ritmo si rifà la manutenzione.
- `docs/adoption.md`, `docs/gate.md`, `docs/onboarding-owner.md` — come adottare il kit su un
  albero che esisteva prima, come funziona il review gate, come si fa onboarding lato owner.
- `ontology/ontology.md` — tipi di nota, link fra pagine, relazioni tipizzate, allineamento
  schema.org/SKOS/FOAF, file riservati.
- `templates/org-annex/` — scheletro del company-brain per org: umbrella-handbook + function-repo
  (overlay, harness, skill, git-crypt). Guida di istanziazione nel suo README.
- `templates/personal-tier/` — scheletro dell'harness di un tier mono-audience. Guida nel suo
  README.
- `templates/personal-umbrella/` — la radice di una kb personale con più tier: instradamento delle
  sessioni, access matrix dei tier, scheletro di `triage.json`. Guida nel suo README.
- `scripts/` — gli strumenti che confrontano un'istanza col template, verificano i riferimenti, il
  frontmatter, i deittici, l'indice, e il review gate. Ogni strumento ha l'uso nella propria
  intestazione.
- `ingestion/` (skill `kb:ingest`) — il motore di ingestion: novelty deterministica →
  linker LLM confinato allo staging via CLI tipizzata → verifier che promuove nel registry
  append-only.
- `triage/` (skill `kb:triage`) — la porta d'ingresso del materiale: staging unico → tre
  decisioni in ordine (se entra, per quale audience, con quale sensibilità) → deposito → PR.
- `curation/` (skill `kb:curate`) — dallo strato 0 al documento curato: ammissione che può
  rifiutare, nome, frontmatter, voce di indice, voce di journal, le righe di regole che presidiano
  l'area nuova. Propose-first, e lo strumento che scrive non committa.
- `setup/` (skill `kb:setup`) — l'istanziazione di un'organizzazione: le domande sulla
  partizione, un manifest che una persona legge e conferma, poi `scripts/setup-instance`
  costruisce umbrella e function repo in locale, committa nell'ordine giusto, esegue i sei
  strumenti e si ferma prima del forge, che si tocca un comando alla volta. È la prima delle
  otto in ordine d'uso: le altre sette presuppongono un'istanza che esiste. Con `--add-function`
  lo stesso strumento aggiunge un function repo a un'istanza che esiste.
- `update/` (skill `kb:update`) — l'aggiornamento di un'istanza che esiste, di org o tier
  personale, al kit che hai installato adesso: riconosce da quale versione viene, verifica che il
  kit sia aggiornato, legge le voci del changelog da lì in poi, fonde i file del template tenendo
  ciò che l'istanza ha scritto di suo, e porta ogni repo a zero divergenze con `template-check`,
  salvo la riga attesa di un function repo che cifra il journal.
  Si invoca dopo `claude plugin update kb@kb-kit`, dicendo «aggiorna questa kb al kit nuovo».
- `access/` (skill `kb:access`) — dare, provare e togliere a una persona o a un agente l'accesso ai soli
  file `.confidential.`, con `scripts/crypt-access`: i comandi che mostrano una chiave li lancia una
  persona nel suo terminale: è la regola della skill, non un impedimento.
- `contribute/` (skill `kb:contribute`) — la scrittura dalla chat di claude.ai su un'istanza nel
  profilo semplice: il flusso col connettore di GitHub che porta una modifica fino a `main`,
  strumento per strumento, i casi in cui ci si ferma e ciò che dalla chat non si fa. Non esegue
  niente: porta in chat le regole che lì il `CLAUDE.md` del repository non porta da solo, e lo fa
  leggere.
- `query/` (skill `kb:query`) — la lettura: risponde a una domanda su ciò che la kb contiene, da un
  clone o dalla chat, citando la pagina e la frase da cui viene la risposta e dicendo se è deciso,
  proposto, superato o senza uno stato dichiarato. Se la kb non lo dice, lo scrive. Non modifica niente.
- `.kb-kit-source` — da quale commit del kit di sviluppo e con quale versione questo repository è
  stato generato, quali file spedisce in `hooks/`, e per ogni versione passata quali specie di repo hanno da allora file
  cambiati (le righe `outdated-release:`, che legge l'avviso d'avvio).

## Che cosa questo repository non porta

Le decisioni di progettazione, il registro completo delle modifiche, il quaderno di lavorazione,
la suite di test e gli strumenti con cui il kit si sviluppa restano nel repository di sviluppo. Un
documento spedito che rimanda a uno di quelli lo dice in una riga in testa: non è un rimando rotto,
è una scelta di perimetro.

La selezione non è una lista scritta a mano, è una regola, ed è questa — la stessa che il
generatore applica, letta sull'albero del repository di sviluppo:

```sh
git ls-files -- ':!adr/*' ':!.claude/*' ':!packaging/*' ':!scripts/dev/*' ':!*/tests/*' \
  ':!docs/rules-evidence.md' ':!CLAUDE.md' ':!ROADMAP.md' ':!README.md' ':!LICENSE' \
  ':!CLA.md' ':!CONTRIBUTING.md' ':!AUTHORS.md' ':!CHANGELOG.md' ':!.refs-allow' ':!.refs-ignore'
```

Serve a rispondere a una domanda sola: se un file che ti aspettavi qui non c'è, questa riga dice
perché. La forma dell'esclusione dei test è la parte che inganna: `':!*/tests/*'` esclude,
`':!**/tests/'` non esclude niente.

**Una seconda specie di assenza, e non è di perimetro.** Un **motore di ricerca** — un servizio che
tiene le pagine indicizzate e risponde a un programma — questo kit non lo costruisce: non c'è in
nessun repository, non sta altrove. A una domanda risponde la skill `kb:query`, che legge i repository e
cita le pagine. Il motore di ingestion lo dice già di sé per la propria parte, «Not a search index
or a projection engine».

## Da dove si comincia

Se il kit è nuovo per te, prima di scegliere il tuo caso: `docs/guide.md`, che ordina i
documenti di questo repository e dice in che sequenza si leggono.

- Un **brain di org** (azienda, community, brand), con più persone che scrivono:
  `templates/org-annex/README.md` è la guida passo-passo.
- Un **tier personale** (una sola audience, nessuna governance multi-persona):
  `templates/personal-tier/README.md`; per la radice di una kb personale con più tier,
  `templates/personal-umbrella/README.md`.
- Solo la **pipeline di ingestion** su una kb che hai già: `ingestion/README.md`.
- Far **entrare materiale** in un'istanza già costruita: `triage/README.md`.
- Capire il modello prima di istanziare: `docs/model.md`; i tipi di nota e le relazioni fra
  loro: `ontology/ontology.md`.

## Installazione

### Canale 1 — marketplace di plugin di Claude Code

```sh
claude plugin marketplace add meridianoai/kb-kit
claude plugin install  kb@kb-kit
claude plugin update   kb@kb-kit
claude plugin details  kb@kb-kit
```

**Con che nome compaiono le skill.** Il plugin si chiama `kb`, e Claude Code ne prefissa le skill
col nome del plugin: le otto skill compaiono come `kb:setup`, `kb:update`,
`kb:triage`, `kb:curate`, `kb:ingest`, `kb:access`, `kb:contribute` e `kb:query`, e in una sessione si invocano con `/kb:triage`
e così via. Coi link del gesto per-utente del canale 2, sotto, su Claude Code
si invocano col nome del link, `/kb-setup` e così via. `claude plugin details kb@kb-kit` le elenca
senza prefisso, perché elenca il contenuto del plugin e non i nomi con cui una sessione le carica.

**Quando diventano visibili.** Un'installazione o un aggiornamento fatti da un terminale si
vedono nella **prossima sessione** che apri, oppure in una sessione già aperta dopo
`/reload-plugins`. Una sessione aperta prima e mai ricaricata continua a vedere quello che vedeva
all'avvio: la versione di prima, o nessuna skill del kit. La verifica è `claude plugin list`, che
deve mostrare `kb@kb-kit` con la versione attesa e lo stato `enabled`; dentro una sessione,
digitare `/` e cercare `/kb:setup`.

**Usa sempre la forma qualificata `kb@kb-kit`**: se hai già installato un altro plugin di nome
`kb` da un'altra marketplace, un secondo comando `install kb` senza la marketplace può scacciare
il primo in silenzio. La forma qualificata disambigua **i comandi**, non il caricatore: se i due
`kb` restano davvero distinti dopo l'installazione si verifica con `claude plugin list`.

**Aggiornamento**: per una marketplace aggiunta da un repository, come questa, l'aggiornamento
automatico è **spento** finché non lo accendi dal pannello `/plugin`, nella scheda delle
marketplace (lo dice la documentazione di Claude Code). Senza, si aggiorna con
`claude plugin update kb@kb-kit`, che quando non c'è niente di nuovo risponde `kb is already at
the latest version`.

**Il plugin lancia un programma all'avvio di ogni sessione nuova**, `scripts/update-notifier`: guarda se la cartella
aperta è la radice di una kb rimasta indietro rispetto alla copia installata, e in quel caso lo dice all'agente, al massimo
una volta al giorno per clone. Altrove finisce senza dire niente. Non va in rete, non scrive nella kb e non aggiorna niente; il segno
«già detto oggi» sta nella cartella dei dati del plugin. È l'unico hook del plugin. Quando parla, quando tace e come
si spegne: `docs/updating.md`, «Come si viene a sapere che c'è da aggiornare».

**Autenticazione**: la sorgente **meridianoai/kb-kit** è un repository **pubblico**, e si clona
senza nessuna credenziale: `git clone https://github.com/meridianoai/kb-kit.git`, con una `HOME` vuota
e senza terminale per rispondere, riesce. Non serve nessuna chiave SSH né nessun token per installare
il kit. Il resto di questo paragrafo vale solo per chi tiene il kit **altrove, in un repository
privato** (per esempio una copia dell'org): per quello Claude Code lo clona con le credenziali git che
la macchina ha già, senza mai chiederle. Prima di clonare fa
una prova `ssh -T` su `github.com`, e l'esito decide l'ordine dei due tentativi: senza una chiave
SSH che si autentichi clona in HTTPS e poi riprova in SSH, e se falliscono entrambi esce 1 con un
messaggio che li elenca tutti e due, HTTPS per primo; con una chiave che si autentica, secondo il
codice della CLI, l'ordine è l'inverso. Per SSH la chiave deve funzionare senza chiedere la
passphrase (per esempio perché è caricata in `ssh-agent`) e `github.com` deve stare già in
`known_hosts`; per HTTPS serve una credenziale che il credential helper di git ha già salvato, e
su GitHub la salva `gh auth login` seguito da `gh auth setup-git`. Un helper che dovrebbe
chiedertela fallisce. Lo stesso vale per il refresh automatico in background, se lo accendi:
quando non riesce ad autenticarsi fallisce in silenzio e lascia la copia che hai, e il gesto a
mano è `claude plugin update kb@kb-kit` da un terminale.
Il resto del paragrafo viene dalla documentazione di Claude Code. Misurati qui sono il caso SSH e
l'ordine dei tentativi senza una chiave che si autentichi (CLI 2.1.322); l'ordine con una chiave
è letto nel codice della stessa versione.

Non c'è un terzo rimedio scritto qui: incorporare un token in una regola `insteadOf` della
configurazione globale di git lo lascerebbe in chiaro sul disco, e non è un comando che questo
repository abbia eseguito.

**Che cosa cambia dalla copia installata da questo canale**, e non è un difetto degli strumenti: è
che la copia non è un clone git.

- `git pull` non è il gesto di aggiornamento: usa `claude plugin update kb@kb-kit`.
- I sei strumenti di audit (`refs-audit`, `frontmatter-audit`, `deixis-audit`, `index-audit`,
  `rules-audit`, `ingest-audit`) rifiutano di partire se il **bersaglio** è la copia installata. Funzionano
  normalmente lanciati **contro un tuo repository** (la loro destinazione d'uso vera), anche
  eseguiti dalla copia installata.
- `scripts/template-check` invece **funziona anche da qui**: quali file il kit spedisce in `hooks/`
  lo legge da `.kb-kit-source`. Su un'istanza con la cartella `hooks/`, se quell'elenco manca o la
  copia ha perso un hook, non dà un verdetto pulito: esce **3**, e la riga di riepilogo porta quanti
  controlli non sono stati eseguiti.
- `scripts/setup-instance` vuole un **clone git** del kit: chiede a git quali file il template
  spedisce, e la copia che una sessione carica dal plugin è una cache estratta, non un clone:
  lanciato da lì esce 3 dicendo `NON HO GUARDATO`. Un clone ce l'hai già sul disco, ed è quello
  della marketplace, `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`
  (di solito `~/.claude/plugins/marketplaces/kb-kit`): passato con `--kit`, lo strumento parte.
  La skill `kb:setup` si attiva dal plugin, e gli passa un clone con `--kit`.
- `scripts/curate-page` si comporta come i sei audit: gira contro un tuo repository, e il
  piano e il repo di destinazione sono suoi argomenti. Il percorso con cui la skill lo invoca lo
  risolve da sé, dalla propria directory.

### Canale 2 — clone diretto

```sh
git clone https://github.com/meridianoai/kb-kit.git
# Codex e gli host dello standard aperto: nessun gesto, se si lavora dentro il clone.
# Per averle disponibili ovunque, il gesto per-utente, con tutte e otto le skill:
KIT=~/percorso/del/clone-kb-kit
for r in ~/.claude/skills ~/.agents/skills; do
  mkdir -p "$r"
  ln -sfn "$KIT/skills/ingest" "$r/kb-ingest"
  ln -sfn "$KIT/skills/triage" "$r/kb-triage"
  ln -sfn "$KIT/skills/curate" "$r/kb-curate"
  ln -sfn "$KIT/skills/setup" "$r/kb-setup"
  ln -sfn "$KIT/skills/update" "$r/kb-update"
  ln -sfn "$KIT/skills/access" "$r/kb-access"
  ln -sfn "$KIT/skills/contribute" "$r/kb-contribute"
  ln -sfn "$KIT/skills/query" "$r/kb-query"
done
# La verifica: che l'agente la TROVI, non che il link ci sia.
for r in ~/.claude/skills ~/.agents/skills; do
  for s in kb-ingest kb-triage kb-curate kb-setup kb-update kb-access kb-contribute kb-query; do
    [ -r "$r/$s/SKILL.md" ] && echo "$r/$s: trovata" || echo "$r/$s: NON trovata"
  done
done
```

Su un clone con `core.symlinks=false` (tipicamente Windows senza il permesso per i symlink) tutti
i percorsi di scoperta di sopra si rompono: è un limite noto, non misurato oltre a questo.

Un effetto che vale la pena sapere: **.claude-plugin/plugin.json** non è inerte per Codex, che lo
legge e usa il suo `name` come spazio dei nomi — le otto skill compaiono come `kb:ingest`,
`kb:triage`, `kb:curate`, `kb:setup`, `kb:update`, `kb:access`, `kb:contribute` e `kb:query` da qualunque cwd, anche fuori dal clone, per il solo
fatto che il clone esista e il gesto sopra sia stato fatto. Su Claude Code, che le carica come
skill utente, si invocano col nome del link, `/kb-ingest` e così via; il menu che si apre digitando
`/` le elenca invece senza `kb-`.

### Cowork

In Cowork il kit arriva per la via del plugin. Le skill installate a mano nella tua home non
vengono lette. Che gli strumenti a riga di comando del kit (`template-check`, i sei audit, il
review gate, gli hook) girino dentro Cowork **non è misurato**: se ti servono, usali su una
postazione con Claude Code o Codex.

## Aggiornare la tua istanza quando kb-kit cambia

Il giro completo, passo per passo, è in **docs/updating.md**. In breve: aggiorna kb-kit col gesto
del tuo canale (`claude plugin update kb@kb-kit` per il plugin, `git pull` per un clone tuo;
all'avvio di una sessione nella radice della kb il plugin dice se la kb è indietro),
poi `CHANGELOG.md` dice cosa è cambiato, `scripts/template-check` su ogni repo dell'istanza fino a
`0 divergenze` e `0 controlli non eseguiti`, `scripts/refs-audit <istanza>` fino a `0 avvisi` e
`0 voci inutili`.

## Segnalare un difetto

Apri una issue su questo repository con **.github/ISSUE_TEMPLATE/defect.md**: quale comando hai
eseguito, che cosa è uscito, che cosa ti aspettavi, quale versione (`.kb-kit-source`). **Non
incollare contenuto del tuo repository nella segnalazione senza averlo riletto**: questo kit non
porta nessuno scrubber per il corpo di una issue, e nessuno strumento lo controlla al posto tuo.

## Contribuire

Nessuno dei file di contribuzione (`AUTHORS.md`, `CLA.md`, `CONTRIBUTING.md`) viaggia fin qui: i
difetti si segnalano su questo registro; per scrivere codice si chiede accesso al repository di
sviluppo e si accetta il CLA prima.

## Licenza

Business Source License 1.1 (`LICENSE`): uso libero per scopi non commerciali (ricerca,
sperimentazione, valutazione fino a 30 giorni, organizzazioni non profit), uso in produzione per
chi ha una membership corrente. kb-kit ha una propria serie di versioni: non è la stessa opera del
repository di sviluppo, che non viaggia fin qui.
