# Ospitare un'istanza su un server, perché i giri partano da soli

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha un'istanza che funziona e non vuole che qualcuno debba ricordarsi di
lanciare i giri a mano. Si legge per decidere un'impiantazione, e i suoi passi si eseguono una
volta sola.

## Due profili d'uso, e che cosa vale in ciascuno

Un'istanza dichiara il proprio **profilo d'uso** in un file, `.kit-profile`, alla radice di ogni
suo repo: `profile: simple` o `profile: strict`. Il **semplice** è il default per un'istanza
nuova: chi contribuisce chiede a Claude e la modifica arriva a `main` da una PR, e la verifica sono
i controlli che girano sul forge. Il **rigoroso** è per chi vuole più limiti: hook attivati su ogni
clone, guard su `main`, gate con un modello prima del merge. Il valore è lo stesso in tutti i repo
dell'istanza. Un repo che non ha il file lo segnala `template-check` (`MANCA .kit-profile`), e il
file lo si scrive col valore che l'istanza ha scelto: ricopiare quello del template sceglie il
semplice.

Questa pagina vale per tutti e due, e dove cambia lo dice. Il riepilogo, riga per riga; le sezioni
sotto dicono il resto:

| che cosa | profilo rigoroso | profilo semplice |
|---|---|---|
| da dove si scrive | dai cloni con i controlli attivi; il sito, l'API e una chat servono a leggere, e una scrittura da lì non incontra i controlli del clone | anche dalla chat e dall'API, dove l'org abilita la scrittura, e dal sito: la modifica arriva a `main` da una PR, e i controlli sono quelli del forge |
| che cosa guarda la modifica prima di `main` | gli hook del clone, il guard su `main` e il gate, dove sono attivi; poi il workflow sul forge, come nel semplice | il workflow sul forge, su ogni PR e dopo ogni push su `main` (su un repository pubblico, sulle PR solo con la policy degli eventi di Actions, sezione «Che cosa fa il workflow sul forge»); gli hook restano nel repo, e li ha chi li attiva |
| chiave privata in un commit | **impedita** sui cloni con gli hook attivi, fuori da `hooks/`, che il guard salta; su un altro clone, o da una scrittura che non passa da un clone, non è fermata | **rilevata**, non fermata prima (salvo su un clone che ha gli hook attivi, dove vale la riga rigorosa): dal workflow, quando c'è una PR verso `main` o un push su `main`, e solo fuori da `hooks/`, che il guard salta; un push su un altro branch senza PR non lo guarda nessuno |
| file in chiaro sotto un pattern cifrato | **impedito** sui cloni con gli hook attivi; una scrittura che non passa da un clone (l'API, il sito) lo porta in chiaro, e il workflow lo **rileva** dopo, come nel semplice | **rilevato**, non fermato prima: «dalla chat mai» è una regola del `CLAUDE.md` del profilo semplice che il kit spedisce e della skill di contributo del plugin, `kb:contribute`, e vale solo se il modello le legge: in chat la skill si carica quando il modello giudica che il compito la richiede, e il `CLAUDE.md` lo legge perché la skill glielo fa leggere; una scrittura dall'API lo porta in chiaro, e il workflow esce rosso sulla PR verso `main` e sul push su `main` che lo portano, ma il blob è già nella storia del branch, e un segreto entrato così va ruotato; un push su un altro branch senza PR non lo guarda nessuno |
| chi unisce in `main` | una persona, dopo il gate, per ciò a cui la politica del gate assegna livello 2 o 3 e per ogni file tier human | chi ha chiesto la modifica, quando i controlli sono verdi; una persona per la classe protetta (`.gitattributes`, `.git-crypt/`, `.github/`, `hooks/`, `.claude/`, `.agents/`, `tools/`, `credentials/`, `.mcp.json`, `.kit-tier`, `.kit-profile`, i tre file di regole, i `.refs-*`, i `CLAUDE.md`, i blocchi normativi); il content owner per le righe cambiate o tolte in un documento curato che non è suo; e non da sola un file sotto un pattern cifrato |
| branch del job di ingestion | lo unisce una persona, dal gate | lo unisce una persona; **il job** solo dove l'istanza ha aggiunto il passo che unisce (il kit non lo spedisce), e solo se il diff sta nei domini di scrittura degli agenti, i controlli sul forge sono verdi e il repo non cifra |

**Contro chi vale ciascuna riga, per gradi**, perché una garanzia che si riafferma senza dire contro
chi vale copre proprio i casi che ha appena regalato:

- **I controlli del forge fermano il merge solo con GitHub Team** (o un piano superiore, o su un
  repository pubblico con la policy degli eventi di Actions) e un ruleset su `main` che li richiede, e solo se anche `.github/` è protetta dalla review di chi
  mantiene l'istanza (`CODEOWNERS` e la regola che chiede la review dei code owner): senza,
  una PR può aggiungere un workflow suo che registra un check con lo stesso nome, e quello della PR
  è verde accanto a quello di `main` rosso. Il ruleset che l'istanziazione stampa è **provato su un
  repository pubblico**: il forge accetta il corpo, una PR fuori dalla classe protetta si unisce col
  solo controllo verde, una PR sulla classe aperta da chi non è code owner resta ferma anche per un
  admin. Su GitHub Team con repository privati non è provato. **Su un repository privato di un'organizzazione sul piano gratuito sono solo
  rilevabili**, perché lì branch protection e ruleset non ci sono: girano e
  segnalano, e una persona che unisce dal sito una PR rossa, o scrive direttamente su `main`, non
  incontra nessun rifiuto.
- **La classe protetta la unisce una persona** come regola del `CLAUDE.md` del profilo semplice che il kit
  spedisce e della skill di contributo del plugin, `kb:contribute`, se il modello le legge; con GitHub Team o su un repository
  pubblico, col ruleset, la impone `CODEOWNERS`, se l'istanza lo ha scritto (l'istanziazione lo scrive se il manifest porta
  `maintainers`), e **contro chi non è fra i maintainer**: misurato con un code owner solo, una PR aperta da lui si è unita senza
  review, e con più nomi non è provato se la PR di un maintainer chieda la review di un altro;
  su un repository privato del piano gratuito è **solo dichiarata**.
- **«Un segreto non entra in chiaro»** vale come prevenzione solo contro un clone con gli hook
  attivi. Contro la chat e l'API il kit **non lo impedisce**: lo dichiara, come regola del `CLAUDE.md` del
  profilo semplice e della skill `kb:contribute` che vale se il modello le legge, e il workflow sul forge lo **rileva** dopo, sulla PR e sul
  push su `main` che lo portano. Un file entrato così resta nella storia del branch, e git-crypt non sa
  revocare: il segreto si ruota.
- **Nel profilo semplice la scrittura dalla chat ha un raggio**: materiale non fidato letto nella
  stessa chat può far scrivere al modello, su ogni repository su cui la persona ha il permesso di
  scrittura, e su ogni PR aperta che l'account può unire. Un danno dentro la kb si disfa con un
  revert, salvo un segreto entrato in chiaro, che resta nella storia; una fuga di contenuto verso un
  repository leggibile da altri non si disfa.

## Che cosa cambia mettendo un'istanza su un server

Il kit non chiede un server per funzionare: chiede un posto dove qualcosa possa girare senza che
una persona lo lanci. Il motore di ingestion lo dichiara di sé — cadenza, mutua esclusione e
ripetizione sono cablaggio dell'host — e questa pagina è quel cablaggio scritto per un server
Linux qualunque.

Non tutto quello che il kit spedisce è candidato a girare da solo, e la colonna che decide non è
la prima:

| lavoro | da solo? | dove scrive | perché |
|---|---|---|---|
| il `run` della pipeline di ingestion | sì, ma è un giro di modello | il registry, nel percorso che `store` dichiara — e dove sia lo decide la tua istanza, perché quella chiave non ha un default | `run` non parte senza `linker_cmd`, e `linker_cmd` **è** il turno di modello. Quello che lo rende automatizzabile non è che sia gratuito, perché non lo è: è che non chiede nessuna decisione a una persona. Il costo si governa con la cadenza, e lo predice quante unità la novelty lascia passare |
| gli audit di manutenzione, `ingest-audit` compreso | sì | niente: stampano e basta | producono un elenco che una persona legge dopo, e il ritmo lo decide `docs/maintenance.md` |
| i sei controlli della skill di blocco, al commit | no | niente | sono una lista che una persona lancia: **nessun hook li esegue al commit**, quindi un commit fatto senza lanciarli non li ha visti girare |
| il triage | no | lo strato 0 e il journal | è propose-first, e le due decisioni che non prende da sola sono se il materiale debba entrare affatto e per quale audience |
| la cura | no | lo strato curato, l'indice, il journal | è propose-first come il triage: l'ammissione e il nome li conferma una persona, e lo strumento che scrive non committa; `docs/curation.md` |
| il review gate | a richiesta, ed è del profilo rigoroso: nel semplice restano gli audit sul forge | niente, salvo quando lo si invoca per mergiare | il merge di un file **tier human**, o di un diff a cui la politica del gate assegna livello 2 o 3, resta di una persona, ed è la ragione vera; `docs/gate.md` |
| i controlli al commit: il privacy guard, il rifiuto di un file dichiarato cifrato che entrerebbe in chiaro, il rifiuto di un commit durante una review | sì, a ogni commit, **ma solo sul clone che li ha attivati** con `git config core.hooksPath hooks` | niente: rifiutano il commit | sono hook di git, e la configurazione che li attiva non viaggia col clone: un clone fresco ha la cartella `hooks/` e non ne esegue nessuno. Vedi la sezione «Che cosa salta i controlli» qui sotto |
| il guard su `main` al push (profilo rigoroso) | sì, a ogni push, **sul solo clone dove è girato `scripts/install-main-guard`** | niente: rifiuta il push su `main` | il file che lo implementa lo genera lo strumento sul clone, ed è ignorato da git: non arriva col clone, e attivare gli hook del commit non lo installa |
| i controlli sul forge: privacy guard sull'albero, cinque audit, il file in chiaro sotto un pattern cifrato, `template-check` | sì, su ogni PR verso `main` e dopo ogni push su `main`, in tutti e due i profili; su un repository pubblico, sulle PR solo con la policy degli eventi di Actions | niente: segnalano, e fermano il merge solo dove un ruleset li rende obbligatori (sezione «Che cosa fa il workflow sul forge») | è un workflow di GitHub Actions, `.github/workflows/kit-checks.yml`, che l'istanza riceve col template; gira sul forge e non su un clone, quindi vede anche una scrittura dal sito o dall'API, ma **dopo** che il file è sul branch |
| il controllo «leggi prima di scrivere» | sì, in ogni sessione di Claude Code che sulla tua macchina sta nella **radice** di un repo dell'istanza, aperta lì o arrivata lì con `/cd`, dopo che ne hai accettato la fiducia; una sessione che sta in una sua sottocartella che non sia a sua volta la radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, non lo ha, e scrive senza; per una sessione cloud, la sezione qui sotto | niente: nega la scrittura | è un hook di Claude Code registrato nel `.claude/settings.json` del repo, e Claude Code legge quel file dalla cartella in cui la sessione sta, non da quelle sopra (misurato con la CLI 2.1.322: aperta in una sottocartella dell'umbrella, una sessione ha scritto in un function repo senza averne letto niente, e dalla radice la stessa scrittura è stata negata; aperta nella radice e spostata con `/cd` in una sottocartella, la scrittura è passata); guarda le sole scritture fatte con gli strumenti Write, Edit e NotebookEdit: una scrittura da shell non la guarda |
| l'aggiornamento del plugin `kb@kb-kit` | no, finché non lo accendi | la copia installata del plugin | per una marketplace aggiunta da un repository, come questa, Claude Code lo tiene spento di default; senza, si aggiorna con `claude plugin update kb@kb-kit` |

## Che cosa salta i controlli: ogni scrittura che non passa da un clone configurato

I controlli della tabella qui sopra, salvo quelli del forge, girano **sul clone**: gli hook di git su
quello che li ha attivati, il controllo «leggi prima di scrivere» nella sessione di Claude Code che sta
nella sua radice, aperta lì o arrivata lì con `/cd`. Una scrittura che arriva al repository da un'altra
parte non incontra **quelli**, e chi la fa non riceve nessun avviso. Nel profilo rigoroso è un buco da
evitare; nel semplice è il caso d'uso, e a guardare la scrittura c'è il workflow del forge, dopo:

- una modifica dal sito del forge, o dalla sua app per il telefono;
- una scrittura via API, compresa quella di un server MCP a cui hai dato il permesso di scrivere,
  che la fa per conto di un modello;
- un commit da un clone su cui nessuno ha attivato gli hook: un clone appena fatto, quello di un
  collega che non ha finito l'onboarding, quello di un job su un server configurato a metà.

È misurato su un'istanza di prova costruita con `scripts/setup-instance`, con un repository nudo
al posto del forge. Dal clone che lo strumento configura, un commit che porta una chiave privata
esce **1**, e un push su `main` esce **1**. Da un clone fresco dello stesso repository lo stesso
commit esce **0**, il push su `main` esce **0**, e la chiave è sul `main` del remote. Lo stesso
clone fresco, dopo `git config core.hooksPath hooks`, rifiuta la chiave, e accetta ancora il push
su `main` finché sul clone non gira `scripts/install-main-guard`.

**Dove il forge non protegge `main`, una scrittura così atterra su `main`**, cioè senza review e
senza gate. Su GitHub è il caso di un repository privato di un'organizzazione sul piano gratuito,
dove chiedere la protezione del branch risponde `403`: lì `main` lo protegge solo il guard di ogni
clone che lo ha installato, e il sito e l'API non passano da nessun clone.

**Una sessione cloud di Claude Code sta a metà**, e non è misurata su questo kit. Secondo la
documentazione di Claude Code, in un ambiente ospitato da Anthropic parte da un clone fresco e ne riceve il `CLAUDE.md`; gli hook del
`.claude/settings.json` li riceve **solo in una sessione con un repository solo**, e non in una che
ne monta più d'uno né nei thread di un progetto, quindi il controllo «leggi prima di scrivere» ci
gira solo nel primo caso. Non riceve la configurazione di git del clone, quindi gli hook di git
non girano, a meno che la sessione non esegua il passo che li attiva; e il proxy con cui spinge
non limita su quale branch.

**Nel profilo rigoroso la regola è questa, e vale per ogni superficie: le scritture passano dai
cloni con i controlli attivi.** Il sito, l'API e una chat servono a leggere. Una scrittura fatta da
lì è una scrittura senza i controlli del clone, e il modo di ricontrollarla dopo esiste per una parte
sola del privacy guard: dalla radice di un clone aggiornato a quel `main`,

```sh
bash hooks/privacy-precheck.sh tree
```

rilegge i file versionati, salvo `hooks/`, invece del solo contenuto in staging; sotto `.github/`
cerca soltanto la chiave privata. Un
file che git tratta da binario lo legge per intero se è testo: un file che un attributo dichiara
binario, un testo in una codifica a due byte come UTF-16, un testo coi campi separati da byte NUL.
Degli altri binari legge le sole sequenze di caratteri stampabili, e lì cerca soltanto la chiave
privata. Un link simbolico non lo segue né ne legge il bersaglio, e un file che non riesce ad aprire
lo salta senza dirlo. Esce **1** su ciò che
bloccherebbe anche un commit, nominando file e riga (di un binario il solo file, fra parentesi quadre
dopo `binary:`): una chiave privata sempre, i dati personali
(indirizzi email, indirizzi IPv4) solo su un repo dichiarato `tier: public`, o senza nessuna
dichiarazione, che vale come `public`. Su un repo
`tier: private`, che è il default con cui `setup-instance` dichiara i repo che costruisce se il
manifest non chiede `public`, i dati personali li
stampa sotto una riga `report:` per rilevatore, fino a venti righe trovate ciascuno, ed **esce 0**: si leggono le righe, non
l'uscita. **3** vuol dire che
non ha guardato, perché ha rifiutato la propria configurazione o non è riuscito a leggere ciò che
doveva guardare: è un controllo che non è avvenuto. Ristampa ciò che
trova, quindi l'output eredita la sensibilità del repo. **Non rilegge la denylist per-clone**, il
file `.local/privacy-denylist.txt` che al commit fa girare `hooks/kit-precommit.sh`, cioè l'elenco
dei termini che chi ha il clone ha dichiarato da non far uscire: per quelli serve una ricerca a
parte con quella lista. Gli altri controlli del clone guardano un commit o un push mentre succedono, e
non hanno una forma che si rilanci dopo.

**Nel profilo semplice la regola è un'altra**: scrivono anche la chat e l'API, dove l'org abilita la
scrittura, e il sito, e i controlli sono quelli del forge. L'`onboarding.md`, che il kit spedisce al solo rigoroso, prescrive a tutti gli hook e il guard su `main`; il
semplice non lo riceve, e i suoi tre passi stanno nella sezione «Onboarding» del `README.md` dell'umbrella, senza hook. Chi attiva gli hook li ha, e per
chi no il workflow gira sul forge. Quello che non fa è **fermare prima**: il file è già sul branch
quando il workflow lo guarda.

## Che cosa fa il workflow sul forge

Il template porta `.github/workflows/kit-checks.yml`, uguale in ogni repo dell'istanza e in tutti e
due i profili, che `template-check` confronta byte per byte. Letto dal file:

- **Quando gira**: su ogni PR verso `main` con `pull_request_target` (eventi `opened`,
  `synchronize`, `reopened`, `edited`), cioè con la versione del workflow che sta su `main`, e dopo
  ogni push su `main`, con la base dell'intervallo che il push ha portato per decidere se un 3 è un
  avviso. Su un push a un altro branch **non gira**. **Su un repository pubblico sulle PR non gira
  affatto senza una policy degli eventi di Actions**: dal 2 dicembre 2026 GitHub blocca per default
  `pull_request_target` nei repository pubblici, e il run finisce in `startup_failure` senza nessun
  job. La policy che l'istanziazione stampa nomina il solo `kit-checks.yml` (che con la policy attiva un altro
  workflow resti bloccato non è provato: uno minimo, che non nominava, è partito) e consente tutti e due i
  suoi eventi, perché per i workflow che nomina l'elenco è chiuso: col solo `pull_request_target`
  il workflow sul push di `main` finiva a sua volta in `startup_failure`. Una PR che riscrive il workflow non
  cambia il controllo che parte da `main` su di lei, ma può aggiungerne uno suo con lo stesso
  nome (vedi sopra).
- **Che cosa esegue**, senza modello e senza chiave: `privacy-precheck.sh tree`, i cinque audit
  (`refs-audit`, `frontmatter-audit`, `index-audit`, `deixis-audit`, `rules-audit`) e `crypt-audit`,
  che guarda ogni commit dell'intervallo e rende rosso un file in chiaro sotto un pattern cifrato, in un
  job che si chiama «kit: controlli»; e `template-check`, in un job a parte, «kit: template-check
  (consultivo)», che dice se il repo è indietro rispetto al kit e il cui rosso nessuno step apre da
  solo come issue: lo apre chi mantiene l'istanza.
- **Che cosa non esegue**: niente che stia nella PR. Gli strumenti vengono da un clone del kit, i
  file della PR sono un checkout che si legge come dato, e Python gira con `-I`.
- **Un audit che esce 3** («non ho guardato niente») è un avviso, salvo che lo stesso audit, sulla
  base dell'intervallo, guardasse: lì il 3 lo produce la PR (un file di regole tolto, svuotato o
  commentato), ed è rosso. Per `privacy-precheck.sh` anche il 3 è rosso.
- **Se il job che clona il kit fallisce**, i controlli escono rossi invece di risultare saltati:
  per GitHub un check richiesto saltato vale come superato.
- **Da dove prende il kit**: di default dal repository di distribuzione, che è pubblico, senza
  nessuna credenziale. Chi tiene un kit altrove lo dichiara con le variabili del repository
  `KB_KIT_REPO` e `KB_KIT_REF`, e con il segreto `KB_KIT_TOKEN` se quel repository è privato.

**Che cosa non fa, e contro chi non vale**:

- **Non impedisce un file in chiaro sotto un pattern cifrato: lo rileva.** Chi scrive dal sito,
  dall'API o dalla chat non passa dagli hook del clone, e un file scritto dall'API sotto un pattern
  cifrato resta il testo in chiaro (misurato). Il workflow lo vede dopo, su ogni PR verso `main` e
  dopo ogni push su `main`, e il controllo esce rosso sulla PR e sul push che lo portano. È
  rilevazione, non prevenzione: il blob è già nella storia del branch quando il controllo lo vede, e
  un segreto entrato così va ruotato. Un file che la base della PR porta già in chiaro è un avviso
  che dice come riparare `main`, non un rosso; e il controllo guarda i file, non le regole: un
  `.gitattributes` indebolito lo unisce una persona.
- **Non guarda `hooks/`** per il privacy guard, che la salta, e sotto `.github/` cerca soltanto la
  chiave privata: una PR può scrivere in `hooks/` senza che il guard la veda, e in `.github/` un
  indirizzo o un IP. Sono nella classe protetta, che unisce una persona: come regola dove la
  impone solo il `CLAUDE.md`, e con GitHub Team o su un repository pubblico solo se `CODEOWNERS` la assegna a chi mantiene
  l'istanza, e contro chi non ne è maintainer.
- **Non legge la denylist per-clone**, che sul forge non c'è.
- **Non ferma niente su un repository privato del piano gratuito**, perché lì branch protection e
  ruleset non ci sono.
- **Una run che fallisce per l'infrastruttura** del forge si rilancia a mano, e nessuno strumento lo
  ricorda: finché non si rilancia, quell'intervallo non l'ha guardato nessuno.

## Che cosa consigliamo

La forma consigliata è un **VPS Linux del cliente**, proprio o affittato, con cinque cose. La
prima è quella senza cui nessun comando di questa pagina né di `docs/maintenance.md` ha qualcosa
da invocare.

0. **Un clone di kb-kit sul server**, che è dove stanno gli strumenti (il repository di
   distribuzione è pubblico, e si clona senza nessuna credenziale): il job invoca
   `<kit>/ingestion/scripts/wiki-pipeline.py`, e gli audit invocano `<kit>/scripts/…`. **Un repo
   istanziato non li porta**: un'istanza costruita dal template ha zero file sotto `scripts/`,
   perché il kit spedisce i tre file di regole dentro i repo e non gli eseguibili. Si aggiorna
   come qualunque altro clone del kit, col giro di `docs/updating.md`, e **il job non lo aggiorna
   da sé**.
1. **Un clone dell'umbrella e dei function repo** che servono al job, nella stessa forma annidata
   che ha sul portatile di una persona.
2. **Una chiave git-crypt esportata** per il job, con il file leggibile solo dall'utente del job.
   La ragione è che un processo senza terminale non può usare una keyring GPG con passphrase. Il
   costo va scritto insieme alla scelta: quella chiave sblocca il repo a chiunque legga quel file,
   e **non si ritira**; la sola revoca è ruotare la chiave del repo, con la ricifratura dei file
   (`docs/encryption.md`, sezione «Revocare», passo 4) e il rientro del clone del job, sul suo
   branch `agent/<nome>`, con la sequenza del passo 7 di `templates/org-annex/umbrella/clone-update.md`
   (nel profilo rigoroso; un'istanza semplice quel file non lo riceve, ed è una segnalazione aperta del kit) e la chiave
   esportata nuova.
   È l'unica eccezione
   dichiarata alla regola del passo 6 di `docs/onboarding-owner.md`, e vale perché l'attore è un
   processo e non una persona — il resto sta in `docs/encryption.md`, sezione «I due casi della
   chiave».
3. **Un'identità git dedicata al job**, configurata **per-clone** e mai `--global`, così i commit
   automatici si distinguono da quelli delle persone nel `git log` del registry. Quella macchina
   può ospitare anche altro, e un `--global` glielo firmerebbe tutto con l'identità del job.
4. **Il cron di sistema**, cioè la crontab dell'utente del job, come scheduler.

**Il timer systemd è l'alternativa nominata**, per chi preferisce che la macchina dica quando un
giro è fallito invece di lasciarlo scritto in un file di log. **I suoi comandi non sono stati
eseguiti da chi ha scritto questa pagina**, e quindi non sono prescritti qui come misurati: lo
script del job e la sua riga di crontab sono la forma provata.

## Le altre forme, con i loro costi

Sono alternative, non consigli, e ognuna ha un costo che vale la pena leggere prima di sceglierla.

| forma | che cosa costa |
|---|---|
| giri a mano, dal portatile di qualcuno | funziona finché quella persona se ne ricorda, e il registry avanza solo quando quel portatile è acceso |
| uno scheduler di integrazione continua | la chiave di cifratura va consegnata al sistema di CI, cioè a un terzo host: è lo stesso vincolo che la sezione «Le chiavi e le identità sul server» pone per un tier personale, e il ragionamento vale identico per un repo d'org con materiale sensibile |
| un'istanza ospitata da terzi, con un agente residente | l'ambiente è globale all'istanza, quindi **l'istanza è il confine delle credenziali**, non l'agente: consegnarle una chiave dichiara quell'host parte del tier |

## Le chiavi e le identità sul server

**Dove il repo cifra, il clone del job va sbloccato**, ed è il secondo controllo che il job fa di sé (il primo è che il clone di kb-kit ci sia): su un clone
non sbloccato il giro si ferma sul primo file di un dominio cifrato, con un traceback e uscita 1.
Il perché sta in `docs/ingestion.md`.

**Il vincolo sul tier personale non cambia perché il server è tuo**: non si consegna la chiave di
cifratura di un tier personale a un'istanza ospitata, e gli accessi previsti sono tre, in ordine
di preferenza — una vista derivata e depurata prodotta dal nodo che detiene le chiavi, un tool
eseguito su quel nodo e invocato dall'istanza, e il clone completo con la chiave solo su un host
la cui superficie è consapevolmente accettata come parte del tier.

**Le credenziali del modello per il `linker_cmd`** seguono la regola delle tre specie: quelle
**statiche** stanno cifrate nel repo che le usa; quelle **rotanti** — un token che si rinnova da
solo — stanno nello store di nodo dell'utente del job, con permessi `600`, e nessuno script le
riscrive in un file versionato, perché versionare un valore che cambia da sé produce diff su blob
cifrati e conflitti fra nodi.

**L'identità del job** si configura per-clone, e il commit del job la porta: è così che nel `git
log` del registry si distingue un giro automatico da una modifica di una persona.

**Se il clone del server ha gli hook del kit** — `core.hooksPath hooks`, che nel profilo rigoroso l'`onboarding.md` dell'istanza prescrive a tutti — il commit del job passa dal **privacy guard** come quello di una persona:
su un repo `tier: public`, o senza `.kit-tier`, un indirizzo email dentro un arco promosso lo fa
uscire **1**, mentre su un repo `tier: private` passa. Dove serve, si dichiara una volta per repo
in `.kit-tier`, come dice il passo 7 di `docs/onboarding-owner.md`, e **non si mette `--no-verify` in
un job**: sarebbe un guard installato che non protegge più, su un canale che nessuno rilegge.

## Dove scrive il job: un branch suo, e chi lo unisce dipende dal profilo

Un clone su cui gira `scripts/install-main-guard` porta un pre-push che rifiuta `main`: l'`onboarding.md` lo prescrive su ogni clone, e il profilo
semplice non lo richiede. **Su un server dove c'è, quel
guard blocca un job che committi su `main`**: il commit atterra in locale e il push
esce **1** con `blocked: push senza review-gate su refs/heads/main.`

**La forma consigliata non è aggirare quel guard: è non incontrarlo.** Il job lavora su un branch
suo — `git checkout -b agent/ingest` la prima volta — e spinge quel branch, che **passa senza
nessun bypass** anche con il guard installato. Chi lo unisce in `main` dipende dal profilo:

- **Nel profilo rigoroso lo unisce una persona, dal gate**, a cadenza settimanale: è la riga che
  `docs/maintenance.md` porta nella tabella del ritmo.
- **Nel profilo semplice lo unisce il job**, dove l'istanza ha aggiunto il passo (vedi sotto), ma solo se sono vere **tutte e tre** le cose: il diff
  sta nei domini di scrittura degli agenti (`index.md`, `log.md`, le voci di `log/`, `people/`, `orgs/`, `concepts/`,
  `_raw/`), i controlli sul forge sono verdi, e il repo non cifra niente. **Se il repo cifra, cioè se
  il clone del job è sbloccato, lo unisce una persona**, anche con i controlli verdi. Lo script qui
  sotto pretende un clone sbloccato (esce 3 senza), quindi **com'è scritto non gira su un repo che non
  cifra**: per quel caso il suo primo controllo si adatta. Un clone sbloccato vede
  il testo decifrato, e un testo decifrato copiato in un file in chiaro finirebbe unito senza
  nessuno che lo guardi. Lo stesso vale se il diff esce dai domini: nel caso di default il registry
  **non** è in quell'elenco, quindi anche nel semplice il branch che porta solo il registry lo
  unisce una persona.

**Che cosa il kit spedisce di questo, e che cosa no.** Lo script qui sotto si ferma al push del
branch, in tutti e due i profili: **un passo che unisca il branch da solo il kit non lo spedisce, e
questa pagina non ne prescrive uno perché non è stato eseguito.** Dove l'istanza lo aggiunge, le tre
condizioni sono quelle sopra. E «i controlli sono verdi» è una regola del job, non un rifiuto del
forge, salvo che un ruleset di GitHub Team richieda quei controlli: su un repository privato del piano gratuito nessuno
impedisce al job di unire con un controllo rosso, e la sola difesa è che il suo passo li aspetti.

**La riparazione dopo un merge rosso**, per chi la vuole, può girare su questo stesso server: un
esecutore che, quando su `main` un controllo è rosso, corregge e apre una PR da un branch
`agent/<nome>`. Il kit non la spedisce. La forma raccomandata è che giri su un clone **senza** la
chiave git-crypt, perché reagisce a contenuto che può venire dalla chat di chiunque e unisce da sola
nell'overlay, che è in chiaro; quella che deve vedere i file cifrati la fa una persona.

**Nel profilo rigoroso, perché non il bypass, ed è una misura e non una preferenza.** L'unica definizione del tier auto
nel kit è la funzione del review gate che riconosce i **domini di scrittura degli agenti**, e il
registry non è in quell'elenco. La chiave `store` non ha un default proprio perché dove finisca il
registry lo decide l'istanza: nel caso di default quei commit sono **tier human**, e il bypass
salterebbe il gate proprio su di loro. E `docs/gate.md` ci aggiunge che le cancellazioni sono
human anche dentro i domini, quindi una rotazione del file del registry lo è comunque.

**Nel profilo rigoroso il bypass resta come alternativa condizionata** (nel semplice il gate non c'è, e non serve), e la condizione si scrive per esteso: vale
**solo se** il tuo `store` sta dentro uno dei domini di scrittura degli agenti, cioè `index.md`,
`log.md`, le voci di `log/` (i file col nome di una voce), `people/`, `orgs/`, `concepts/` o `_raw/`, **e** la politica del gate tiene `dominio` a
1, che è il default: un'istanza che l'ha alzata ha chiesto una persona anche lì, e il bypass la
salterebbe. In quel caso la forma è
`REVIEW_GATE_OK=1 git push`, ed è misurata: passa. Il precedente che la rende coerente è
`git-crypt add-gpg-user`, che crea da solo un commit su `main` e per cui il kit prescrive già lo
stesso bypass.

**E c'è una forma che quel guard non lo incontra affatto**, per il caso in cui su un clone così
serva concedere una chiave a qualcuno: `git-crypt add-gpg-user -n` non crea il commit, quindi si
committa sul proprio branch e si passa dal gate. Per il **job** vale l'altra strada, perché un
commit lo deve fare davvero.

**Nel profilo rigoroso il branch non lo cancella nessuno.** Il gate non tocca i branch, e l'unico
che crea è un branch di soccorso, che è un'altra cosa. Dopo che una persona ha mergiato con
`--no-ff`, il giro successivo del job riparte da lì: il `git merge origin/main` dentro il branch è un
fast-forward, e il branch riprende ad avanzare di un commit per giro. Nel semplice l'istanza accende
l'impostazione del forge che cancella il branch dopo il merge: che cosa faccia il job quando il
branch remoto sparisce dopo ogni merge **non è stato misurato**.

**Il caso di conflitto ha una sua uscita.** Se una persona ha toccato il file del registry su
`main` mentre il job ne aveva una riga nuova sul branch, il merge va in conflitto: il job fa
`git merge --abort`, esce **4**, e lascia il clone **pulito** (se il registry non è rimasto modificato da un commit rifiutato) — nessun merge a metà, ancora sul
proprio branch. Lo risolve una persona, e il registry è append-only, quindi le due metà si tengono
entrambe.

## Il job, per intero

Lo script fa **sei** cose, in quest'ordine, e ognuna ha la propria uscita: verifica che il clone
di kb-kit ci sia (**2** se manca); verifica che il clone sia sbloccato (**3**); porta a casa
`main` dentro il proprio branch (**4** sul conflitto); esegue il giro (**5** se la pipeline
fallisce); committa il solo registry (**6** se il commit è rifiutato); spinge il branch (**7** se
il push è rifiutato). E scrive tutto in un file di log, con l'ora di inizio e una riga `ESITO:` per
ognuna di queste uscite; l'ora di fine la scrive solo chi arriva in fondo (le due uscite a 0). Escono
fuori da questo elenco, senza riga `ESITO:`, un errore di `git fetch`, un `REPO` che non esiste e
un `git merge` che rifiuta per modifiche locali rimaste da un commit rifiutato: il log, in quei
casi, finisce senza dire dove il giro si è fermato.

**Perché il commit e il push hanno una loro uscita**, ed è la parte che si perde riscrivendo lo
script «semplificandolo»: sono i due punti in cui il job si ferma **senza che la pipeline lo
sappia**. Un job che guardasse solo `WIKI-PIPELINE-OK` scriverebbe nel log che è andato tutto
bene mentre il registry ha smesso di crescere.

**Perché non `git pull --ff-only`**: dopo il primo commit del job il branch è avanti a `main`,
quindi un fast-forward fallirebbe a ogni giro. La forma che regge è `git merge origin/main`
dentro il branch.

```sh
#!/bin/sh
# Un giro di ingestion su un clone di server, che lavora su un branch proprio.
# Invocato da cron. Uscite: 0 ok, 2 nessun clone di kb-kit, 3 clone non sbloccato,
# 4 conflitto sul registry, 5 la pipeline e' fallita, 6 il commit e' stato rifiutato,
# 7 il push e' stato rifiutato.
set -eu
KIT="${KIT:?}"          # il clone di kb-kit sul server: e' dove stanno gli strumenti
REPO="${REPO:?}"        # il clone del function repo sul server
BRANCH="${BRANCH:-agent/ingest}"
STORE="${STORE:?}"      # il percorso del registry dentro REPO
LOG="${LOG:?}"

exec >>"$LOG" 2>&1
echo "== $(date -Iseconds) inizio =="

# 0. gli strumenti
[ -x "$KIT/ingestion/scripts/wiki-pipeline.py" ] || [ -f "$KIT/ingestion/scripts/wiki-pipeline.py" ] || {
  echo "ESITO: nessun clone di kb-kit in $KIT: fermo qui"; exit 2; }

cd "$REPO"

# 1. la chiave: senza, la pipeline morirebbe sul primo file di un dominio cifrato
[ -d .git/git-crypt/keys ] || { echo "ESITO: clone non sbloccato: fermo qui"; exit 3; }

# 2. il branch del job, e i curati che le persone hanno scritto su main
git checkout -q "$BRANCH" 2>/dev/null || git checkout -q -b "$BRANCH"
git fetch -q origin
if ! git merge -q --no-edit origin/main; then
  git merge --abort
  echo "ESITO: conflitto fra origin/main e $BRANCH; merge annullato, clone intatto."
  echo "       Lo risolve una persona: il registry e' append-only, quindi le due meta' si tengono entrambe."
  exit 4
fi

# 3. il giro
if ! python3 "$KIT/ingestion/scripts/wiki-pipeline.py" --config wiki-pipeline.json run; then
  echo "ESITO: la pipeline e' uscita non zero; niente da committare"; exit 5
fi

# 4. quello che il giro ha scritto, con l'esito di OGNI passo
if [ -z "$(git status --porcelain -- "$STORE")" ]; then
  echo "ESITO: niente di nuovo nel registry"; echo "== $(date -Iseconds) fine =="; exit 0
fi
git add -- "$STORE"
if ! git commit -q -m "ingest: giro automatico del $(date -I)" </dev/null; then
  echo "ESITO: il commit e' stato rifiutato (hook del clone): il registry resta non committato"; exit 6
fi
if ! git push -q origin "$BRANCH"; then
  echo "ESITO: il push di $BRANCH e' stato rifiutato: il commit resta locale"; exit 7
fi
echo "ESITO: committato e spinto su $BRANCH; questo script non unisce in main"
echo "== $(date -Iseconds) fine =="
```

**La riga di crontab porta l'ambiente su di sé**, perché cron non ne eredita quasi nessuno, e
avvolge lo script in `flock`, perché due giri sullo stesso clone si sovrapporrebbero: con il lock
già preso il secondo esce **1** senza fare niente.

```
17 3 * * * PATH=/usr/local/bin:/usr/bin:/bin KIT=/srv/kb-kit REPO=/srv/kb-<funzione> STORE=audits/links.jsonl LOG=/srv/kb-ingest/kb-ingest.log flock -n /srv/kb-ingest/kb-ingest.lock /srv/kb-ingest/kb-ingest.sh
```

Una volta al giorno è una cadenza di partenza, non una prescrizione: quello che la decide è quanto
materiale entra, perché è quello che la novelty lascia passare ed è quello che il turno di modello
costa.

**Questa riga è stata installata in una crontab vera**, su un host usa e getta con la cadenza
portata a un minuto, e due giri fatti partire da cron hanno prodotto i due esiti che questa pagina
dichiara: il primo ha promosso, committato e spinto sul branch del job, il secondo ha risposto
`novel=0` e `ESITO: niente di nuovo nel registry`. Quello che non è stato eseguito da chi ha
scritto questa pagina è il timer systemd, e la sezione «Che cosa consigliamo» lo dice. **Dopo quella
prova lo script è cambiato in un solo punto**, il testo dell'ultima riga di `ESITO:`, che non
dichiara più chi unisce il branch; nessun comando è cambiato.

## Come si rivede che cosa il cron ha fatto

**Il file di log del job**, e che cosa cercarci: la riga `WIKI-PIPELINE-OK` con il numero di archi
promossi, oppure `WIKI-PIPELINE-FAIL`, più la riga `ESITO:` che dice dove il giro si è fermato.

**Il `git log` del registry**: una voce per giro, firmata dall'identità del job, che è la ragione
per cui quell'identità è dedicata. E il branch che avanza.

**Un caso che il log non rende ovvio**: un giro fallito dopo la novelty ha già consumato la novità
di quel giro, quindi il giro successivo dice `novel=0` senza che in quel momento sia andato storto
niente. Il rimedio sta in `docs/ingestion.md`; qui basta sapere che si legge il **log**, e non il
solo stato del registry.

**E la cosa che manda a cercare un guasto che non c'è**: un giro automatico della pipeline **non
fa avanzare il watermark `coverage:`** del journal, perché il motore quel file non lo tocca
affatto. Quindi `ingest-audit` continuerà a elencare le stesse pendenze anche con il cron acceso,
e non è un segno che il job sia fermo — che stia girando lo dicono il `git log` del registry e il
branch. `docs/maintenance.md` porta la metà simmetrica di questa riga.

**Il file di log eredita la sensibilità del repo, e va dove va il repo.** Quando il privacy guard
rifiuta il commit del job, **ristampa la riga che lo ha fermato** — fino a venti righe di contesto
— e quella riga finisce nel file di log. Non c'è nessuna variabile d'ambiente che lo sopprima,
quindi non c'è nessun flag da prescrivere: la prescrizione è sul **dove**. Quel file sta in una
directory dell'utente del job, leggibile da lui e basta, non in una directory di log condivisa e
non dentro un sistema di raccolta che lo spedisce altrove.

## L'esempio svolto: un host con un agente residente (OpenClaw)

Il kit funziona identico sotto qualunque scheduler, e le note di cablaggio che spedisce —
`ingestion/references/integration-openclaw.md` — lo dichiarano di sé. Restano **in inglese** ed è
un'eccezione dichiarata, la stessa che `docs/guide.md` dichiara per tutta la cartella del motore:
qui si rimanda per percorso e non si traduce.

**Che cosa cambia davvero su un host di quella specie**: non lo scheduler, ma il fatto che
l'agente residente **è** il `linker_cmd`.

**Il divieto che quel documento porta, ed è la riga che vale**: non si dà all'agente la sequenza
dei tre passi. Facendolo, l'agente si ritrova in mano la riga di comando del verifier, con i due
gate e i loro opt-out, e un modello che «aiuta» aggiustando un flag trasforma una decisione
dell'host in una decisione sua. Si dà al job `wiki-pipeline.py run` con l'agente legato come
`linker_cmd`: il turno di modello mette in staging e nient'altro.

**La cadenza del sistema di origine**, riportata come forma di riferimento e non come
prescrizione: due job di cron, uno frequente e senza modello per la proiezione — che non è di
questo kit — e uno giornaliero con il modello. **Registry e scratch** stanno separati anche lì,
il primo dove stanno i backup e il secondo dove non ci sono.

**Due regole di configurazione che quel documento dichiara costate da incidenti reali**, e che
chiunque cabli un agente su quell'host deve sapere: certe chiavi contano solo dentro la voce del
singolo agente e sono inerti fra i default, quindi un agente servito senza una voce propria gira
con il profilo intero; e un blocco di ricerca in memoria per-agente deve essere **completo**, o
quell'agente gira cieco a ogni giro automatico.

## Che cosa questa versione del kit non porta

**Nessuna unit di servizio, nessun playbook di installazione, nessuna immagine.** Il kit spedisce
comandi, non un impianto: nessun file pensato per essere letto da uno scheduler viaggia con il kit,
e fuori da questa pagina e da `docs/maintenance.md`, che ne parlano per mestiere, lo scheduling
compare solo nelle note di cablaggio del motore sotto `ingestion/` e nella riga della tabella
«Quale strumento, e quando» di `docs/guide.md` che manda qui.

**Nessun passo che unisca da solo il branch del job**, per il profilo semplice, e **nessuna
riparazione dopo il merge**: il kit spedisce la regola (le tre condizioni, il clone senza chiave) e
non il comando che le esegue.

**Nessuna prevenzione sul forge dei file in chiaro sotto un pattern cifrato**: il workflow li rileva
dopo, e non li ferma prima (lo dice la sezione sul workflow); vale in tutti e due i profili.

**Nessuno strumento verifica che il job sia impiantato bene.** Se il cron non gira, niente lo dice
tranne il registry che smette di crescere, ed è la ragione per cui il log e il `git log` si
guardano a un ritmo, che `docs/maintenance.md` dichiara.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0004-harness-taxonomy.md` (il confine di
fiducia dell'host e le tre specie di credenziali), `adr/0002-multi-person-distribution.md` (il
confine delle credenziali è l'istanza, e il guard su `main`) e
`adr/0003-ingestion-engine-e-profili.md` (il motore e che cosa resta all'host) e
`adr/0018-simple-and-strict-profiles.md` (i due profili d'uso, che cosa vale in ciascuno, e contro chi
vale ogni promessa).

Un documento del perché viaggia invece con questo repository e si legge:
`ingestion/references/integration-openclaw.md`, le note di cablaggio dentro un host con un agente
residente.
