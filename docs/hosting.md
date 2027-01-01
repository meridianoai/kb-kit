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
| che cosa guarda la modifica prima di `main` | gli hook del clone, il guard su `main` e il gate, dove sono attivi; poi il workflow sul forge, come nel semplice | il workflow sul forge, su ogni PR e dopo ogni push su `main` (su un repository pubblico, sulle PR solo con la policy degli eventi di Actions; e non su ciò che un workflow fa col `GITHUB_TOKEN`: sezione «Che cosa fa il workflow sul forge»); gli hook restano nel repo, e li ha chi li attiva |
| chiave privata in un commit | **impedita** sui cloni con gli hook attivi, fuori da `hooks/`, che il guard salta, e salvo che il commit la scriva dentro un file cifrato con git-crypt; su un altro clone, o da una scrittura che non passa da un clone, non è fermata | **rilevata**, non fermata prima (salvo su un clone che ha gli hook attivi, dove vale la riga rigorosa, eccezione dei file cifrati compresa): dal workflow, che un file cifrato non lo legge, quando c'è una PR verso `main` o un push su `main`, e dentro `hooks/`, che il guard salta, solo se è intera; un push su un altro branch senza PR non lo guarda nessuno |
| una credenziale scritta in un file in chiaro | un token, una chiave API o una password dentro un indirizzo: non impediti al commit, **rilevati** dal workflow sul forge, quando sono già lì. Una password scritta in una frase o in una tabella: **né impedita né rilevata** (sotto, «Quali segreti riconosce»). Al commit è fermato solo un valore già scritto nella denylist di quel clone, e il review gate, che è un modello, può accorgersene dopo il commit | come nel rigoroso, senza il gate: il workflow **rileva** un token, una chiave o una password dentro un indirizzo; una password in una frase no; la denylist vale su un clone con gli hook attivi |
| file in chiaro sotto un pattern cifrato, o riservato dal nome o dall'area dichiarata | **impedito** sui cloni con gli hook attivi; una scrittura che non passa da un clone (l'API, il sito) lo porta in chiaro, e il workflow lo **rileva** dopo, come nel semplice | **rilevato**, non fermato prima: «dalla chat mai» è, per un file riservato dal nome o dall'area, una regola della sola skill di contributo, e per uno sotto un pattern cifrato una regola del `CLAUDE.md` del profilo semplice che il kit spedisce e della skill di contributo del plugin, `kb:contribute`, e vale solo se il modello le legge: in chat la skill si carica quando il modello giudica che il compito la richiede, e il `CLAUDE.md` lo legge perché la skill glielo fa leggere; una scrittura dall'API lo porta in chiaro, e il workflow esce rosso sulla PR verso `main` e sul push su `main` che lo portano, ma il blob è già nella storia del branch, e un segreto entrato così va ruotato; un push su un altro branch senza PR non lo guarda nessuno |
| chi unisce in `main` | una persona, dopo il gate, per ciò a cui la politica del gate assegna livello 2 o 3 e per ogni file tier human | chi ha chiesto la modifica, quando i controlli sono verdi; una persona per la classe protetta (`.git-crypt/`, `.github/`, `hooks/`, `tools/`, `credentials/`, `.kit-tier`, `.kit-profile`, `.kit-archives`, i tre file di regole, `.refs-allow`, `.refs-ignore`, `.refs-external`, i blocchi normativi e, in ogni cartella, `.gitattributes`, `.claude/`, `.agents/`, `.codex/`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `AGENTS.override.md`); il content owner per le righe cambiate o tolte in un documento curato che non è suo; e non da sola un file sotto un pattern cifrato |
| branch del job di ingestion | lo unisce una persona, dal gate | lo unisce una persona; **il job** solo dove l'istanza ha aggiunto il passo che unisce (il kit non lo spedisce), e solo se il diff sta nei domini di scrittura degli agenti e non tocca la classe protetta, i controlli sul forge sono verdi e il repo non cifra |

**Dove la tabella dice che il workflow rileva, non vale per ciò che un altro workflow fa col proprio `GITHUB_TOKEN`**: una PR aperta così, o un push su `main` fatto così, non li guarda nessuno.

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
- **«Un segreto non entra in chiaro»** vale solo per un file che il repo dichiara cifrato, riservato dal nome o in un'area
  dichiarata, e per una chiave privata con l'intestazione; una password dentro una nota qualunque passa. E vale come
  prevenzione solo contro un clone con gli hook attivi. Contro la chat e l'API il kit **non lo impedisce**: lo dichiara, come regola del `CLAUDE.md` del
  profilo semplice e della skill `kb:contribute` che vale se il modello le legge, e il workflow sul forge lo **rileva** dopo, sulla PR e sul
  push su `main` che lo portano. Un file entrato così resta nella storia del branch, e git-crypt non sa
  revocare: il segreto si ruota.
- **Quali segreti riconosce, in un file in chiaro**. Dipende da dove.
  - **Al commit**, su un clone con gli hook attivi: le chiavi private con l'intestazione `BEGIN … PRIVATE KEY`, cioè quelle in
    formato PEM, OpenSSH e PGP e quella nel JSON di un account di servizio. Nient'altro: su una password, un token, una chiave API o una
    chiave privata in un altro formato il controllo stampa `clean` ed esce 0, e `clean` vuol dire che non c'è ciò che sa cercare, non che
    non ci sono segreti. Sull'indirizzo di un database con la password dentro può fermarsi, in un repo che non è `tier: private`, ma sul nome o
    sull'IP del server, che scambia per un dato personale.
  - **Sul forge**, quando il segreto è già lì: anche i token e le chiavi API con una forma riconoscibile (GitHub, GitLab, Anthropic, OpenAI,
    AWS, Google, Slack, Stripe e gli altri che lo scanner conosce), i JWT, le chiavi age e PuTTY, la chiave esportata di git-crypt, utente e
    password dentro un indirizzo. Li cerca `secret-audit`, sezione «Che cosa fa il workflow sul forge». Una riga come `password: …` la
    segnala e non la ferma, perché spesso è una frase.
  - **Da nessuna parte**: una password in una frase o in una tabella, un PIN, un codice di recupero, un segreto in un'immagine, in un PDF,
    in un testo salvato in UTF-16, nel messaggio di un commit, nel testo di una PR o in un file cifrato.

  Un segreto trovato sul forge si cambia presso il servizio che l'ha dato: toglierlo dal file non basta, perché resta nella storia. In un'istanza di
  org dove si mettono lo dice «Dove va una credenziale» di `access-matrix.md`, in una kb personale la soglia del tier; se uno è entrato in chiaro ed è stato spinto, si cambia presso il servizio.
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
| i controlli al commit: il privacy guard, il rifiuto di un file dichiarato cifrato, o riservato dal nome o dall'area, che entrerebbe in chiaro o, dove il clone ha la chiave per accorgersene, sotto quella sbagliata, il rifiuto di un binario aggiunto a un repo che dichiara i suoi archivi, il rifiuto di un commit che mette in git le impostazioni personali di Claude Code, il rifiuto di un commit durante una review | sì, a ogni commit fatto con `git commit`, a ogni `git rebase --continue` e a ogni `git merge` che crea un commit con qualcosa che né `main` né il ramo remoto del proprio hanno ancora, **ma solo sul clone che li ha attivati** con `git config core.hooksPath hooks` | niente: rifiutano il commit | sono hook di git, e la configurazione che li attiva non viaggia col clone: un clone fresco ha la cartella `hooks/` e non ne esegue nessuno. Vedi la sezione «Che cosa salta i controlli» qui sotto |
| il guard su `main` al push (profilo rigoroso) | sì, a ogni push, **sul solo clone dove è girato `scripts/install-main-guard`** | niente: rifiuta il push su `main` | il file che lo implementa lo genera lo strumento sul clone, ed è ignorato da git: non arriva col clone, e attivare gli hook del commit non lo installa |
| i controlli sul forge: privacy guard sull'albero, cinque audit, i file riservati entrati in chiaro, i segreti in chiaro, le impostazioni personali di Claude Code entrate in git, i binari aggiunti a un repo che dichiara i suoi archivi, `template-check` | sì, su ogni PR verso `main` e dopo ogni push su `main`, in tutti e due i profili; su un repository pubblico, sulle PR solo con la policy degli eventi di Actions; non su una PR o un push fatti col `GITHUB_TOKEN` di un workflow | niente: segnalano, e fermano il merge solo dove un ruleset li rende obbligatori (sezione «Che cosa fa il workflow sul forge») | è un workflow di GitHub Actions, `.github/workflows/kit-checks.yml`, che l'istanza riceve col template; gira sul forge e non su un clone, quindi vede anche una scrittura dal sito o dall'API, ma **dopo** che il file è sul branch |
| la rilettura di `main` con un modello, dopo il merge | sì, se la prepari: è una ricetta da copiare, non un pezzo installato | niente nella kb: apre issue | sezione «La rilettura dopo il merge, per intero». Chiama il modello solo se su `main` c'è qualcosa di nuovo |
| il controllo «leggi prima di scrivere» | sì, in ogni sessione di Claude Code che sulla tua macchina sta nella **radice** di un repo dell'istanza, aperta lì o arrivata lì con `/cd`, dopo che ne hai accettato la fiducia; una sessione che sta in una sua sottocartella che non sia a sua volta la radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, non lo ha, e scrive senza; per una sessione cloud, la sezione qui sotto | niente: nega la scrittura | è un hook di Claude Code registrato nel `.claude/settings.json` del repo, e Claude Code legge quel file dalla cartella in cui la sessione sta, non da quelle sopra (misurato con la CLI 2.1.322: aperta in una sottocartella dell'umbrella, una sessione ha scritto in un function repo senza averne letto niente, e dalla radice la stessa scrittura è stata negata; aperta nella radice e spostata con `/cd` in una sottocartella, la scrittura è passata); guarda le sole scritture fatte con gli strumenti Write, Edit e NotebookEdit: una scrittura da shell non la guarda |
| l'avviso «questa kb è indietro» | sì, all'avvio di ogni sessione nuova e interattiva di Claude Code su una macchina che ha il plugin; nel cloud e in `claude -p` tace | un segno nella cartella dei dati del plugin, niente nella kb | è un hook del plugin, e propone soltanto: ad aggiornare è `kb:update`; `docs/updating.md`, «Come si viene a sapere che c'è da aggiornare» |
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

Anche su un clone che gli hook li ha attivi qualcosa passa senza controllo: `git commit --no-verify`, `git am` e `git rebase
--apply`, che non li lanciano; e un rebase, un cherry-pick o un revert senza conflitti, che riportano ciò che un commit ha già, senza
riguardarlo. Un `git merge` senza conflitti li lancia, con git 2.24 o successivo, se porta commit che non stanno ancora in `main`,
né nel ramo remoto del proprio, e guardano il risultato, non ogni commit del ramo; non li lanciano un fast-forward, che non crea nessun commit, `git merge --no-verify` e
un'unione fatta sul forge.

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
privata. Un link simbolico non lo segue: legge il testo del suo bersaglio, che è ciò che il repo versiona.
Se un file versionato è sul disco e non si apre, rifiuta (uscita 3) e lo nomina; quelli che sul disco non ci
sono, perché tolti o fuori da una sparse checkout, li conta nell'ultima riga. Esce **1** su ciò che
bloccherebbe anche un commit, nominando file e riga (di un binario e di un link il solo file, fra parentesi
quadre dopo `binary:` o `link:`) e mai il contenuto: una chiave privata sempre, tranne dentro un file che il repo
tiene cifrato con git-crypt, i dati personali
(indirizzi email, indirizzi IPv4) solo su un repo dichiarato `tier: public`, o senza nessuna
dichiarazione, che vale come `public`. Su un repo
`tier: private`, che è il default con cui `setup-instance` dichiara i repo che costruisce se il
manifest non chiede `public`, i dati personali li
elenca allo stesso modo sotto una riga `report:` per rilevatore, fino a venti posti ciascuno, ed **esce 0**: si leggono quelle righe, non
l'uscita. **3** vuol dire che
non ha guardato, perché ha rifiutato la propria configurazione o non è riuscito a leggere tutto ciò che
doveva guardare: è un controllo che non è avvenuto. L'output porta i nomi dei file, che
possono dire qualcosa anche loro. **Non rilegge la denylist per-clone**, il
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
  avviso. Su un push a un altro branch **non gira**. **E non gira su ciò che fa un workflow col proprio
  `GITHUB_TOKEN`**: da quegli eventi GitHub non avvia altri workflow, con poche eccezioni, e né `pull_request_target` né `push` sono fra quelle
  ([documentazione](https://docs.github.com/en/actions/concepts/security/github_token), letta il 2027-01-01, non provato qui). Una PR aperta o aggiornata così non riceve «kit: controlli»: dove un ruleset lo richiede resta ferma ad aspettarlo, altrove si
  unisce senza che nessun controllo l'abbia guardata, e se la unisce lo stesso token non gira nemmeno il push su `main`. Quindi la frase «su ogni PR» vale per una PR aperta da una
  persona, da un account a parte o da una GitHub App, non per una aperta da un workflow: quello deve usare un token di un'altra identità. A una PR già aperta così i controlli li fa partire una
  persona che la chiude e la riapre. **Su un repository pubblico sulle PR non gira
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
  che guarda ogni commit dell'intervallo e rende rosso un file in chiaro sotto un pattern cifrato, uno il
  cui nome dice un livello che niente cifra, uno in chiaro in un'area dichiarata `kit-sensitive`, e un
  `.secret.` sotto la chiave `confidential`; `secret-audit`, che cerca le credenziali scritte in chiaro
  (sotto); un passo che rende rosso un intervallo che mette in git un `.claude/settings.local.json`, cioè le
  impostazioni di Claude Code di una persona; un passo che rende rosso un binario che l'intervallo aggiunge a un repo con
  `.kit-archives`, con le regole del pre-commit; e `template-check`, che dice se il repo è indietro rispetto al kit ed esce come avviso, mai
  come rosso. Tutto in un job solo, che si chiama «kit: controlli», perché GitHub fattura ogni job
  arrotondato al minuto.
- **Che cosa non esegue**: niente che stia nella PR. Gli strumenti vengono da un clone del kit, i
  file della PR sono un checkout che si legge come dato, e Python gira con `-I`.
- **Un audit che esce 3** («non ho guardato niente») è un avviso, salvo che lo stesso audit, sulla
  base dell'intervallo, guardasse: lì il 3 lo produce la PR (un file di regole tolto, svuotato o
  commentato), ed è rosso. Per `privacy-precheck.sh` anche il 3 è rosso.
- **Come cerca le credenziali**: `secret-audit` legge i file che la PR, o il push, porta, compresi quelli
  che un suo commit dopo toglie, e li passa a [betterleaks](https://github.com/betterleaks/betterleaks), un
  programma esterno che il passo scarica a ogni giro in una versione fissata, e che esegue solo se
  l'impronta è quella scritta nel workflow. Stampa file, riga e regola, **mai il valore**, salvo una parola qualunque
  dopo `password:` che stia anche nel nome di un altro file segnalato. Un valore nuovo è rosso; uno che
  `main` aveva già quando la PR si è staccata è un avviso, e così una riga come `password: …`. Un file di regole, un commento
  sulla riga o un `.gitattributes` che stanno nella PR non lo spengono. Le credenziali che trova non
  le prova in rete.
- **Un falso allarme** si dichiara in `.github/secret-audit-allow`, su `main`, con una PR a parte che unisce un
  maintainer: vale per quel valore e per nessun altro (`docs/troubleshooting.md`, «`secret-audit: uscita 1`»).
- **Se il programma non si scarica, non ha l'impronta attesa o non parte**, il controllo **non** diventa rosso: esce un
  avviso che dice che in quel giro i segreti non li ha cercati nessuno. Dipende dalla rete e non dalla PR, e
  un rosso fermerebbe tutte le PR dell'org finché la rete non torna. Se invece parte e non arriva in fondo è rosso,
  perché quello lo può provocare un file, della PR o già su `main`.
- **Da dove prende il kit**: di default dal repository di distribuzione, che è pubblico, senza
  nessuna credenziale, nello stesso job. Chi tiene un kit altrove lo dichiara con le variabili del repository
  `KB_KIT_REPO` e `KB_KIT_REF`, e con il segreto `KB_KIT_TOKEN` se quel repository è privato. Allora i job
  sono due: il kit lo clona «kit: clone degli strumenti», il solo che ha il segreto e che i file della PR
  non li vede. Senza `KB_KIT_REPO` quel job compare come saltato, non costa niente, e il segreto, se c'è, non si usa.
- **Se il kit non si clona**, «kit: controlli» esce rosso invece di risultare saltato: per GitHub un check
  richiesto saltato vale come superato.

**Che cosa non fa, e contro chi non vale**:

- **Non impedisce a un file riservato di entrare in chiaro: lo rileva.** Chi scrive dal sito,
  dall'API o dalla chat non passa dagli hook del clone, e un file scritto dall'API sotto un pattern
  cifrato resta il testo in chiaro (misurato). Il workflow lo vede dopo, su ogni PR verso `main` e
  dopo ogni push su `main` (quando gira: qui sopra), e il controllo esce rosso sulla PR e sul push che lo portano. Vede anche del testo
  aggiunto in fondo a un file già cifrato, tranne nelle forme che senza chiave non si riconoscono, elencate in testa a
  `scripts/crypt-audit`. Il controllo è
  rilevazione, non prevenzione: il blob è già nella storia del branch quando il controllo lo vede, e
  un segreto entrato così va ruotato. Un file che la base della PR porta già in chiaro è un avviso
  che dice come riparare `main`, non un rosso; e il controllo guarda i file, non le regole: un
  `.gitattributes` indebolito lo unisce una persona. Che cosa fare davanti a un rosso:
  `docs/troubleshooting.md`, «`crypt-audit: uscita 1`».
- **Non riconosce un documento riservato fuori da un'area dichiarata e con un nome qualunque**, nemmeno se è un file che era
  cifrato e a cui è stato tolto il livello: quello di norma lo ferma il commit, su un clone sbloccato con gli hook attivi (`docs/encryption.md`, «Togliere il livello a un file», dice quando no). E senza chiave
  non sa dire con quale chiave è cifrato un file: lo prova `crypt-audit --index` da un clone sbloccato.
- **Non nasconde i nomi dei file che segnala.** Finiscono nel log del run, che legge chi legge il
  repository, cioè chi quei nomi li vede già nella PR e nella storia: per questo si stampano, e senza il
  nome il rosso non si saprebbe correggere. Il contenuto non si stampa mai. Se è il nome stesso a dire
  troppo, quando si ripulisce la storia si cancella anche il log del run.
- **Non guarda `hooks/`** per il privacy guard, che la salta, e sotto `.github/` cerca soltanto la
  chiave privata: una PR può scrivere in `hooks/` senza che il guard la veda, e in `.github/` un
  indirizzo o un IP. Sono nella classe protetta, che unisce una persona: come regola dove la
  impone solo il `CLAUDE.md`, e con GitHub Team o su un repository pubblico solo se `CODEOWNERS` la assegna a chi mantiene
  l'istanza, e contro chi non ne è maintainer.
- **Non impedisce a una credenziale di arrivare sul forge: la trova dopo**, e non le trova tutte (sopra, «Quali segreti
  riconosce»). Vale contro la distrazione, non contro chi la vuole nascondere: basta spezzarla in due righe. Un file cifrato con
  git-crypt non lo legge, perché sul forge sono byte cifrati: una credenziale lì dentro è al suo posto. Un file in Git LFS nemmeno.
  L'ultima riga di `secret-audit` conta gli uni e gli altri.
- **Non legge la denylist per-clone**, che sul forge non c'è.
- **Non ferma niente su un repository privato del piano gratuito**, perché lì branch protection e
  ruleset non ci sono.
- **Una run che fallisce per l'infrastruttura** del forge si rilancia a mano, e nessuno strumento lo
  ricorda: finché non si rilancia, quell'intervallo non l'ha guardato nessuno.

## Quanto costano i controlli sul forge

Su un repository **pubblico** niente: i runner standard di GitHub lì sono gratuiti. Su uno **privato** o interno
GitHub fattura ogni job arrotondato al minuto, e un minuto di Linux costa 0,006 dollari
([prezzi dei runner](https://docs.github.com/en/billing/reference/actions-runner-pricing), letti il 2026-12-31).

| che cosa | minuti | dollari |
|---|---|---|
| un giro dei controlli | 1 | 0,006 |
| una modifica: una PR, unita senza altre spinte (un giro sulla PR, uno dopo il merge) | 2 | 0,012 |
| ogni altra spinta sulla PR, ogni cambio di titolo o di descrizione, ogni rilancio | 1 | 0,006 |
| lo stesso giro quando `KB_KIT_REPO` nomina un altro repository, che ha due job | 2 | 0,012 |

I piani includono una quota mensile in dollari ([quote](https://docs.github.com/en/billing/concepts/product-billing/github-actions),
lette lo stesso giorno): 12 per un'organizzazione sul piano gratuito, cioè circa mille modifiche al mese se Actions non fa altro; 18 con GitHub Team.

**Un repo può passare il minuto**, e allora ogni giro ne costa due. Su un'istanza vera di 138 file, 3 MB, il solo `privacy-precheck.sh`
ha preso da 46 a 81 secondi, e quel repo stava già a cavallo del minuto. La ricerca delle credenziali aggiunge di solito due o tre
secondi, fra scaricare il programma e cercare: in un job che dura già 57 secondi sono quelli che fanno scattare il minuto in più.

I numeri della tabella vengono dai tempi dei singoli passi, misurati sui giri di sei repository veri quando i job erano tre e un giro costava
tre minuti; il job unico non è ancora stato misurato sul forge. **Sul tuo repo si misura così**, sugli ultimi venti giri: una riga
per giro, coi minuti arrotondati e i secondi di ogni job. Un job che non è mai partito, perché saltato o annullato prima, non conta.

```sh
R=<owner>/<repo>
gh api "repos/$R/actions/workflows/kit-checks.yml/runs?per_page=20" --jq '.workflow_runs[] | "\(.id) \(.event)"' |
while read -r id evento; do
  gh api "repos/$R/actions/runs/$id/jobs?filter=all" --jq '[.jobs[]
    | select((.steps | length) > 0 and .completed_at != null)
    | {n: .name, s: ((.completed_at | fromdate) - (.started_at | fromdate))}]
    | "\(map([(.s / 60 | ceil), 1] | max) | add // 0) min   '"$evento"'   \(map("\(.n) \(.s) s") | join(", "))"' < /dev/null
done
```

**Perché non costa ancora meno.** Un filtro sui percorsi farebbe saltare il workflow, e un controllo obbligatorio saltato così resta in attesa e
blocca il merge. Non girare dopo il merge toglierebbe il solo controllo su una spinta diretta. E un giro sul cambio di
titolo non si può saltare dentro il workflow: un job saltato vale come superato, e coprirebbe un rosso di prima.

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
2. **Una chiave git-crypt esportata** per il job, con il file leggibile solo dall'utente del job. Dove il
   repo ha acceso il secondo livello le chiavi sono due, quella di default e quella dei `.confidential.`
   (`docs/encryption.md`), e il clone si sblocca con tutte e due: `git-crypt unlock <file> <file>`.
   La ragione è che `git-crypt unlock` con una chiave GPG che ha una passphrase la chiede a un
   terminale, e un processo non ce l'ha. Il
   costo va scritto insieme alla scelta: quella chiave sblocca il repo a chiunque legga quel file,
   e **non si ritira**; la sola revoca è ruotare la chiave del repo, con la ricifratura dei file
   (`docs/encryption.md`, sezione «Revocare», passo 4) e il rientro del clone del job, con la chiave
   esportata nuova. Il job resta fermo dall'annuncio alla fine del rientro. **Nel profilo semplice** il
   clone si rifà, come dice il `README.md` dell'umbrella, «Se cambia la chiave di un repo che cifra»: il
   suo branch `agent/<nome>` si unisce prima della rotazione e si cancella dal remoto, e il clone nuovo si
   fa solo quando `git ls-remote --exit-code --heads origin refs/heads/agent/<nome>` esce 2, cioè il remoto
   risponde e il branch non c'è: ogni altra uscita non lo dice. Un clone fatto prima si ricorda di quel
   branch anche dopo che è stato cancellato, e il giro dopo lo riprende a metà, senza che lo script qui sotto
   lo dica: ciò che committa può togliere da `main` righe del registry. Nel clone nuovo si rimettono
   l'identità git del punto 3 qui sotto, le altre impostazioni del clone vecchio e la cartella
   `.ingest-state`, o il motore ripassa tutto il materiale. **Nel rigoroso** il clone rientra sul suo branch, con
   la sequenza del passo 7 di `templates/org-annex/umbrella/clone-update.md`.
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
| un'istanza ospitata da terzi, con un agente residente | l'ambiente è globale all'istanza, quindi **l'istanza è il confine delle credenziali**, non l'agente: consegnarle la chiave di default, o quella di una cartella cifrata per intero, dichiara quell'host parte del tier; la sola eccezione è la chiave `confidential`, qui sotto |

## Le chiavi e le identità sul server

**Dove il repo cifra, il clone del job va sbloccato**: su un clone non sbloccato, o a cui manca una delle due
chiavi, la pipeline si ferma sul primo file rimasto cifrato che deve leggere, con un traceback e uscita 1. Il
perché sta in `docs/ingestion.md`. Il job lo controlla prima di lanciarla, ed esce 3: pretende la chiave di
default, ogni chiave `confidential` sotto cui il `.gitattributes` mette un file del repo, e quella del registry, qualunque sia: con la sola
`confidential` questo script non gira. Per gli altri file una named key con un altro nome non la chiede: se il job non ce l'ha, tocca a chi lo configura tenere i
file che cifra fuori dai suoi `globs`. Lo guarda dopo aver unito `main`, perché la riga che chiede una chiave nuova, quando
si accende il secondo livello o dopo una revoca, arriva da lì.

**Il vincolo sul tier personale non cambia perché il server è tuo**: non si consegna la chiave di
default di un tier personale, né quella di una cartella cifrata per intero, a un'istanza ospitata. Chi possiede la kb può concederle la sola chiave
`confidential`, che apre i file `.confidential.` e nient'altro (`docs/encryption.md`, «Dare,
provare e togliere la chiave `confidential`»); la riceve l'istanza intera, non un suo agente. Per il resto gli accessi previsti sono tre, in ordine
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
  `_raw/`) e non tocca un file della classe protetta, che lì dentro resta tale (un `_raw/CLAUDE.md` lo carica chi legge un file accanto),
  i controlli sul forge sono verdi, e il repo non cifra niente. **Se il repo cifra, cioè se
  il clone del job è sbloccato, lo unisce una persona**, anche con i controlli verdi. Lo script qui
  sotto pretende un clone sbloccato (esce 3 senza), quindi **com'è scritto non gira su un repo che non
  cifra**: per quel caso il controllo delle chiavi si adatta. Un clone sbloccato vede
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

**Dopo il merge**, su questo stesso server può girare un altro lavoro, su un clone **senza** la chiave git-crypt: rilegge `main` con un modello,
e per ogni errore che trova apre una issue. È la sezione «La rilettura dopo il merge, per intero», qui sotto.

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
`--no-ff`, il giro successivo del job riparte da lì: il `git merge refs/remotes/origin/main` dentro il branch è un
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
di kb-kit ci sia (**2** se manca); porta a casa `main` dentro il proprio branch (**4** sul
conflitto); verifica che il clone abbia le chiavi che quel `main` chiede (**3**); esegue il giro (**5** se la pipeline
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
quindi un fast-forward fallirebbe a ogni giro. La forma che regge è `git merge refs/remotes/origin/main`
dentro il branch.

```sh
#!/bin/sh
# Un giro di ingestion su un clone di server, che lavora su un branch proprio.
# Invocato da cron. Uscite: 0 ok, 2 nessun clone di kb-kit, 3 clone senza una delle chiavi,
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

# 1. il branch del job, e i curati che le persone hanno scritto su main
git checkout -q "$BRANCH" 2>/dev/null || git checkout -q -b "$BRANCH"
git fetch -q origin
if ! git merge -q --no-edit refs/remotes/origin/main; then
  git merge --abort
  echo "ESITO: conflitto fra origin/main e $BRANCH; merge annullato, clone intatto."
  echo "       Lo risolve una persona: il registry e' append-only, quindi le due meta' si tengono entrambe."
  exit 4
fi

# 2. le chiavi: quella di default, ogni chiave `confidential` sotto cui sta un file del repo, e quella del registry. Senza
#    le prime la pipeline morirebbe sul primo file cifrato che deve leggere; senza l'ultima un registry nuovo entrerebbe
#    in chiaro. Dopo il merge, perche' e' main a portare una chiave nuova. La cartella delle chiavi non basta:
#    `git-crypt lock` la lascia, vuota
dei_file=$(git ls-files | git check-attr --stdin filter |
  sed -n -e 's/.*: filter: git-crypt-\(confidential\)$/\1/p' -e 's/.*: filter: git-crypt-\(confidential-[0-9]*\)$/\1/p' | sort -u)
del_registry=$(git check-attr filter -- "$STORE" | sed -n 's/.*: filter: git-crypt-//p')
for chiave in default $dei_file $del_registry; do
  [ -e ".git/git-crypt/keys/$chiave" ] || {
    echo "ESITO: clone non sbloccato, manca la chiave $chiave: fermo qui"; exit 3; }
done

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
prova lo script è cambiato in due punti**: il testo dell'ultima riga di `ESITO:`, che non
dichiara più chi unisce il branch, e il controllo delle chiavi, riscritto e spostato dopo il merge. Quel controllo è stato eseguito a mano, non da cron, dove il secondo livello è acceso, su cloni senza
chiavi, con una sola delle due, con tutte e due e dopo `git-crypt lock -a`: solo quello con tutte e due fa il giro.

## La rilettura dopo il merge, per intero

Rilegge con un modello ciò che è entrato su `main` dall'ultimo giro, e ogni rilievo `[FAIL]` diventa una issue per una persona. **Nella kb non scrive niente**: non corregge, non apre PR e non unisce. Serve soprattutto nel
profilo semplice, dove prima del merge nessun modello legge. È una ricetta: lo script si copia da qui, e il kit non lo installa. **È provata con repository locali e un forge finto, mai contro GitHub**: al primo rilievo guarda che la issue si sia aperta, e che sia assegnata.

**Che cosa fa un giro**, su un clone:

| che cosa trova | che cosa fa |
|---|---|
| niente di nuovo su `main` | finisce, e il modello non lo chiama |
| «kit: controlli» rosso sull'ultimo commit di `main` | apre una issue a chi mantiene l'istanza, e un'altra al giro dopo se la si chiude col controllo ancora rosso |
| commit nuovi | li rilegge con `review-gate --range` (`docs/gate.md`, «Rileggere un intervallo già su `main`»), una chiamata al modello per repo; nessuna, se si annullano fra loro |
| un rilievo su una regola, un workflow, un file cifrato o col nome riservato, se è fra i file cambiati e c'è ancora | una issue a chi mantiene l'istanza |
| un rilievo su tutto il resto, comprese le pagine che scrivono gli agenti, un hook di git e un file cancellato, o scritto in modo che lo script non riconosce | una issue al content owner |
| una parte che il reviewer non ha letto | una issue al content owner, con l'elenco |
| un avviso, cioè un rilievo `[WARN]`, o un difetto del kit (`[UPSTREAM]`) | resta nel log, e non apre niente: gli avvisi il reviewer li scrive quasi a ogni giro, spesso gli stessi, e un difetto del kit si segnala al kit. Li smista chi guarda il log (`grep -F -e '[WARN]' -e '[UPSTREAM]'`) |

**Una issue porta al massimo 20.000 caratteri di ciò che il reviewer ha scritto su un file**, o di un elenco: il forge ha un limite. Se sono di più si ferma lì e lo dice, e il resto, che può portare altri rilievi, è solo nel log.

Il forge avvisa chi riceve la issue. Chi la corregge lo fa come ogni altra modifica, con una PR, e poi chiude la issue: lo script non la chiude. Ogni settimana una persona guarda quelle rimaste aperte e il log (`docs/maintenance.md`).

**La base è l'ultimo commit riletto**, e sta nel clone, in `refs/post-merge-review/base`. Si sposta alla fine, quando le issue ci
sono. Quindi dopo un giro morto a metà quello dopo rilegge lo stesso intervallo, e non apre due volte la stessa issue. Il reviewer però è un modello, e la seconda volta può non ritrovare un rilievo la cui issue non si era aperta: resta nel log del primo giro. Ciò che
arriva su `main` durante la rilettura lo prende il giro dopo. Un rilievo su un file che ha già la sua issue aperta, per la stessa persona, ci aggiunge un commento.

| uscita | che cosa vuol dire | la base |
|---|---|---|
| 0 | giro finito, o niente di nuovo | avanza fino all'ultimo commit riletto |
| 1 | un altro giro è in corso su quel clone | ferma |
| 2 | nessun verdetto: crediti finiti, reviewer che non risponde, o un `1` del gate senza la sua riga `== ESITO: FAIL` | ferma |
| 3 | manca qualcosa di «Prepararlo», il clone ha una chiave git-crypt, file diversi dal suo commit, commit che sul forge non ci sono o righe di una persona in `.git/info/attributes`, oppure `main` è stato riscritto e la base non ne fa più parte. Il messaggio dice quale, e dove bastano dei comandi li dà | ferma |
| 4 | il forge o git non hanno risposto, o un altro errore: il messaggio dice quale | ferma |

**Con la base ferma il giro dopo riprova, e un guasto che non passa si vede solo nel log**: nessuno apre una issue per dire che il job non va. Per questo `docs/maintenance.md` chiede di guardarlo ogni
settimana. Se un giro è stato ucciso mentre git scriveva può restare un file `.lock` dentro `.git/`: il log lo nomina, e lo toglie una persona. Se dopo il giro esce **3** perché il clone ha file diversi dal suo commit, il messaggio dà i comandi che lo rimettono a posto: lo script non li lancia da solo, perché cancellano.

### Prepararlo

Serve Python 3.8 o successivo, `git`, `gh` e `claude`. Gli esempi usano `/srv/kb-review`, e i comandi li lancia l'utente del job.

1. **Un utente del server che fa solo questo**, senza altri file, chiavi o accessi. Il modello legge i file che può leggere quell'utente, non solo il clone.
   **Quindi un utente serve solo repo che hanno gli stessi lettori**: gli altri cloni e i log dei loro giri sono fra quei file, e un testo scritto in un repo potrebbe farne copiare uno in una sua issue. Repo con lettori diversi vogliono utenti diversi, ciascuno con la sua cartella, il suo token e il suo login.
   Sue sono due cartelle, `/srv/kb-review` e `/srv/kb-kit`: le crea chi amministra il server, e gliele assegna (`sudo install -d -m 700 -o <utente> /srv/kb-review /srv/kb-kit`). I permessi 700 tengono fuori gli altri utenti del server, che nei cloni e nei log leggerebbero la kb. Di un clone del kit che è di un altro utente git non legge la storia, e lo script esce **3**. Nella prima c'è lo script (in fondo a questa sezione) e `private/`, permessi 700. **Il clone è solo del job: nessuna persona ci lavora.** Nella seconda sta il kit, **clonato con git e non scaricato come archivio**, perché il gate legge la propria storia:
   `git clone https://github.com/meridianoai/kb-kit.git /srv/kb-kit`. Si aggiorna con `git pull`, quando nessun giro è in corso.
2. **Un account del forge per il job, e il suo token.** Un account GitHub a parte, membro dell'org e con il permesso di scrittura sui repo da rileggere: senza, GitHub apre la issue e non la assegna a nessuno, e non lo dice. Il token invece nella kb non scrive: a grana fine, limitato ai repo di quell'utente, con *Contents* e *Actions*
   in lettura e *Issues* in lettura e scrittura, e nient'altro. Sta in un file da solo nella sua cartella, leggibile
   dal solo utente del job (`/srv/kb-review/private/token`, permessi 600).
3. **Un clone per repo, senza chiave git-crypt**, con i due nomi a cui vanno le issue e la prima base. I due nomi sono account del forge che possono scrivere nel repo. La prima
   base la sceglie una persona: così com'è qui, ciò che c'è già su `main` non si rilegge.

   ```sh
   export GH_TOKEN="$(cat /srv/kb-review/private/token)"
   git -c credential.helper='!gh auth git-credential' clone --no-checkout https://github.com/<org>/kb-<funzione>.git /srv/kb-review/<funzione>
   unset GH_TOKEN
   cd /srv/kb-review/<funzione>
   git config post-merge-review.content-owner <account>
   git config post-merge-review.maintainer <account>
   git update-ref refs/post-merge-review/base origin/main
   ```

   Il clone nasce senza file (`--no-checkout`): li scrive lo script al primo giro, com'è nel commit ognuno, senza scaricare quelli in Git LFS e senza convertire gli a capo, la codifica o `$Id$`. Un altro filtro di git, se qualcuno lo configura per quell'utente o per tutto il server, invece gira, e può fermare il job con l'uscita **3**: lì non se ne configurano.

4. **Le cartelle e il file che il modello non deve leggere**, nelle impostazioni di Claude Code dell'utente del job (`~/.claude/settings.json`), col percorso vero dopo la doppia barra: quella
   del token, quella di Claude Code, che ha le sue credenziali, il file `~/.claude.json`, che le sta accanto e può tenere una chiave, e `/proc`, da cui si leggono le variabili d'ambiente. Se ne manca una, o manca il file, lo script esce **3**.

   ```json
   {"permissions": {"deny": ["Read(//srv/kb-review/private/**)", "Read(//home/<utente>/.claude/**)", "Read(//home/<utente>/.claude.json)", "Read(//proc/**)"]}}
   ```

5. **La credenziale del modello**, di quell'utente: un login di Claude Code, o `ANTHROPIC_API_KEY` nell'ambiente del job.
6. **La riga di crontab**, una per repo, nel crontab del suo utente. Nel `PATH` ci va anche la cartella in cui sta `claude`, che spesso è `/home/<utente>/.local/bin`. `timeout` ferma un giro rimasto appeso, che terrebbe fermi i successivi. Il log va trattato come quello del job di ingestion, e
   «Come si rivede che cosa il cron ha fatto» dice perché.

   ```
   23 */4 * * * PATH=/home/<utente>/.local/bin:/usr/local/bin:/usr/bin:/bin KIT=/srv/kb-kit GH_TOKEN_FILE=/srv/kb-review/private/token timeout 2h python3 /srv/kb-review/post-merge-review.py /srv/kb-review/<funzione> >>/srv/kb-review/<funzione>.log 2>&1
   ```

**Per spegnerlo**: si toglie la riga di crontab, si revoca il token sul forge, e si cancella il clone.

### Quanto costa

**Senza commit nuovi, niente**: qualche chiamata al forge e nessuna al modello. **Un giro che si ferma dopo la rilettura la fa ripagare**: la base non si è mossa, e ogni giro rilegge lo stesso intervallo finché la causa non passa. Succede se il token non può aprire issue, o se il verdetto
non si capisce: nel log è la stessa riga `ESITO:` a ogni giro, o un `inizio:` senza il suo `ESITO:` se il giro lo ha fermato `timeout`. Quindi nei primi giorni guardalo spesso. Con commit nuovi, una rilettura per repo.

| che cosa | quanto, con `claude-sonnet-5-6`, in equivalenti API | misurato il |
|---|---|---|
| un giro che rilegge una pagina cambiata, su un'istanza di prova di quattro pagine | da $0,13 a $0,17 | 2027-01-01 |
| la sola rilettura, su intervalli veri di 14, 50 e 97 KB | $0,71, $0,81, $1,15 | 2026-12-31 |

Un intervallo lungo costa meno di tanti corti, quindi si risparmia diradando la riga di crontab. Il costo di ogni giro sta nel log, nella riga `reviewer (misurato):`.

### Che cosa può fare al massimo, e contro chi vale

**Il testo che il modello legge lo ha scritto chiunque possa scrivere su `main`**, e può provare a dargli istruzioni. Il modello non può scrivere, eseguire comandi né usare la rete, e non ha il token del forge: lo script lo legge dal file e lo passa ai soli comandi che parlano col forge. Se il testo lo inganna, può succedere questo:

- **un verdetto sbagliato**, cioè un errore che nessuno segnala o una issue su un errore che non c'è; o uno che non si capisce, e allora la base resta ferma e ogni giro si ripaga, finché una persona guarda il log;
- **un file copiato in una issue di quel repo**, fra quelli che l'utente del job legge, **compresi gli altri cloni e i log di quell'utente**. Per questo l'utente è dedicato, serve solo repo con gli stessi lettori (punto 1), e le letture del punto 4 sono vietate. Lo script non controlla che sia così. Usa `claude` e non `codex`, che per leggere apre una shell.

Gli hook del repo lo script non li esegue, perché su un server sarebbe codice di chi scrive su `main`.

**Chi ha il token** legge i repo a cui arriva, file cifrati esclusi, e può scrivere e chiudere issue. Non scrive nella kb.

**Vale contro gli errori di contenuto** che i controlli senza modello non vedono, e dopo il merge, non prima: l'errore resta su `main` finché una persona non corregge. Non vale contro un segreto incollato in chiaro, che è già sul forge; contro ciò che il reviewer non
legge, per esempio i file cifrati; contro un errore che il reviewer nomina in un giro che poi promuove: il verdetto è quello del gate, e quel testo resta nel log; contro ciò che entra fra un giro e l'altro, finché il giro non passa; contro un controllo rosso su un commit che non è più l'ultimo.

### Lo script

Un file solo, `/srv/kb-review/post-merge-review.py`.

```python
#!/usr/bin/env python3
# Rilegge ciò che è entrato su main dall'ultimo giro, e ne fa delle issue: nella kb non scrive niente. Un clone per invocazione: post-merge-review.py <clone>
# Uscite: 0 giro finito, o niente di nuovo; 1 un altro giro è in corso su questo clone; 2 nessun verdetto; 3 manca qualcosa che
# l'impianto deve avere; 4 il forge o git non hanno risposto, o un altro errore. Con 1, 2, 3 e 4 la base resta dov'era, e il giro dopo riparte da lì.
import datetime, fcntl, hashlib, json, os, re, shutil, subprocess, sys

MODELLO = "sonnet"
BASE = "refs/post-merge-review/base"     # l'ultimo commit riletto
ATTRIBUTI = "* -text -ident !working-tree-encoding\n"

KIT, TOKEN = os.environ.get("KIT", ""), os.path.realpath(os.environ.get("GH_TOKEN_FILE", ""))
CLAUDE = os.environ.get("CLAUDE_BIN", "claude")
SENZA_TOKEN = {k: v for k, v in os.environ.items() if k not in ("GH_TOKEN", "GITHUB_TOKEN", "GH_TOKEN_FILE")}


def fine(codice, perche):
    print("ESITO: %s\n== %s fine ==" % (perche, datetime.datetime.now().isoformat(timespec="seconds")), flush=True)
    sys.exit(codice)


def col_token():
    with open(TOKEN, encoding="utf-8") as fh:
        return dict(SENZA_TOKEN, GH_TOKEN=fh.read().strip(), GIT_TERMINAL_PROMPT="0")


def git(*a, dove=None, rete=False, ok=(0,)):
    """Mai con gli hook del repo: li scrive chi scrive su main."""
    cmd = ["git", "-C", dove or CLONE, "-c", "core.hooksPath=/dev/null"]
    if rete:
        cmd += ["-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential"]
    r = subprocess.run(cmd + list(a), env=col_token() if rete else SENZA_TOKEN, stdout=subprocess.PIPE, text=True, errors="replace")
    if r.returncode not in ok:
        raise RuntimeError("git %s è uscito %d" % (a[0], r.returncode))
    return r.stdout.strip()


def api(path, metodo="GET", **campi):
    cmd = ["gh", "api", "-X", metodo, "repos/%s/%s" % (REPO, path)] + (["--input", "-"] if campi else [])
    r = subprocess.run(cmd, env=col_token(), input=json.dumps(campi), stdout=subprocess.PIPE, text=True)
    if r.returncode:
        raise RuntimeError("gh api %s %s è uscito %d" % (metodo, path.split("?")[0], r.returncode))
    return json.loads(r.stdout or "{}")


def tutte(path, chiave=None):
    voci, n = [], 1
    while True:
        pagina = api("%s%sper_page=100&page=%d" % (path, "&" if "?" in path else "?", n))
        pagina = pagina[chiave] if chiave else pagina
        voci, n = voci + pagina, n + 1
        if len(pagina) < 100:
            return voci


def controlli(sha):
    """assente, in corso, verde o rosso: «kit: controlli» su quel commit di main. Si leggono le run, perché un token a grana fine i check non li può leggere."""
    run = [r for r in tutte("actions/runs?head_sha=" + sha, "workflow_runs") if r["path"].split("@")[0] == ".github/workflows/kit-checks.yml" and r["event"] == "push"]
    if not run:
        return "assente"
    r = max(run, key=lambda r: r["id"])         # una run nuova sullo stesso commit annulla quella di prima
    esiti = {j["conclusion"] for j in tutte("actions/runs/%d/jobs" % r["id"], "jobs") if j["name"] == "kit: controlli"} or {r["conclusion"] and "senza job"}
    return "in corso" if None in esiti else "verde" if esiti == {"success"} else "rosso"


# ---------- le issue ----------

def citato(testo):
    """In un blocco di codice: una menzione, un link o un'immagine scritti nel testo riletto lì non fanno niente. Il forge rifiuta oltre 65536 caratteri, e un testo di soli backtick qui si triplica."""
    testo = testo if len(testo) < 20000 else testo[:20000] + "\n[...] tagliato qui: il resto, che può portare altri rilievi, è nel log di questo giro"
    recinto = "`" * max([3] + [len(m) + 1 for m in re.findall("`+", testo)])
    return "%s\n%s\n%s" % (recinto, testo, recinto)


def segnala(titolo, testo, a_chi):
    """Una issue aperta per titolo e destinatario, riconosciuta dalla prima riga. Se c'è già riceve un commento, e uno solo con lo stesso testo."""
    mia, segno = ("<!-- post-merge-review %s -->" % hashlib.sha256(t.encode()).hexdigest() for t in (a_chi + " " + titolo, testo))
    for i in tutte("issues?state=open"):
        if (i["body"] or "").startswith(mia) and "pull_request" not in i:
            if segno not in i["body"] + "".join(c["body"] or "" for c in tutte("issues/%d/comments" % i["number"])):
                api("issues/%d/comments" % i["number"], "POST", body=testo + "\n\n" + segno)
            print("issue #%d, già aperta: %s" % (i["number"], titolo))
            return
    n = api("issues", "POST", title=titolo[:250], body=mia + "\n" + testo + "\n\n" + segno, assignees=[a_chi])["number"]     # il forge accetta titoli di 256
    print("issue #%d aperta: %s" % (n, titolo))


# ---------- il verdetto ----------

def rilievi_di(uscita, file):
    """I [FAIL] del reviewer, raccolti per file. Senza un file riconosciuto la chiave è vuota, e lì va il testo intero anche quando un FAIL
    è scritto in un'altra forma: meglio un rilievo detto due volte che uno perso."""
    testo = uscita.split("\n-- review LLM --\n", 1)[-1].rsplit("\nreviewer (misurato):", 1)[0]
    trovati, chiave, altri = {}, None, False
    for riga in testo.splitlines():
        if re.match(r"\W*(VERDICT|COPERTURA):", riga):
            continue
        m = re.match(r"\W*\[(FAIL|WARN|UPSTREAM)\][\s*`]*(.*)", riga)
        altri = altri or (not m and bool(re.search(r"(?i)\bfail(ed)?\b", riga)))
        if m:
            chiave = max([f for f in file if m[2].startswith(f) and re.match(r"[\s:,;)`*]|$", m[2][len(f):])], key=len, default="") if m[1] == "FAIL" else None
        if chiave is not None:
            trovati.setdefault(chiave, []).append(riga)
    if altri or not trovati:
        trovati[""] = [testo]
    return {f: "\n".join(righe).strip() for f, righe in trovati.items()}


# ---------- il giro ----------

def giro():
    for chiave, valore in (("clean", ""), ("smudge", ""), ("process", ""), ("required", "false")):
        git("config", "filter.lfs." + chiave, valore)               # un file in Git LFS resta il suo puntatore: il gate non ha il token per scaricarlo
    attributi = os.path.join(CLONE, ".git", "info", "attributes")
    os.makedirs(os.path.dirname(attributi), exist_ok=True)
    if os.path.exists(attributi) and open(attributi, encoding="utf-8").read() not in ("", ATTRIBUTI):
        fine(3, "%s ha righe che non sono di questo job: il clone deve essere solo suo" % attributi)
    with open(attributi, "w") as fh:
        fh.write(ATTRIBUTI)                                         # e a capo, codifica e $Id$ restano quelli del commit: convertiti, per git il file era cambiato
    if not os.path.exists(os.path.join(CLONE, ".git", "index")):     # fatto con --no-checkout: i file si scrivono qui, coi filtri già spenti
        git("reset", "-q", "--hard")
    if git("status", "--porcelain"):
        fine(3, "il clone ha file diversi dal suo commit: se non c'è il lavoro di nessuno, `git reset --hard` e `git clean -fdx`, da %s" % CLONE)
    git("fetch", "-q", "--no-tags", "origin", "+refs/heads/main:refs/remotes/origin/main", rete=True)     # solo main: un altro ramo col nome in conflitto lo fermerebbe
    base, testa = git("rev-parse", BASE), git("rev-parse", "refs/remotes/origin/main")
    stato = controlli(testa)
    print("«kit: controlli» su main, a %s: %s" % (testa, stato))
    if stato == "rosso":
        segnala("Rilettura di main: un controllo è rosso", "«kit: controlli» è rosso su main, a %s." % testa, MAINTAINER)
    if base == testa:
        fine(0, "niente di nuovo su main")
    if git("merge-base", base, testa, ok=(0, 1)) != base:
        fine(3, "main è stato riscritto, e l'ultimo commit riletto (%s) non ne fa più parte. Per ripartire da quello di adesso, da %s: "
             "`git update-ref %s refs/remotes/origin/main`, `git checkout --detach`, `git branch -f main refs/remotes/origin/main`" % (base, CLONE, BASE))
    if git("rev-list", "-n1", "refs/heads/main", "--not", testa, base):
        fine(3, "il main di %s ha commit che sul forge non ci sono: portali altrove, poi `git checkout --detach` e `git branch -f main refs/remotes/origin/main`" % CLONE)
    lucchetto = os.path.join(CLONE, ".git", "review-gate.lock")     # lasciato da un gate ucciso
    if os.path.exists(lucchetto):
        with open(lucchetto, encoding="utf-8") as fh:
            pid = fh.read().split(" ")[0]
        if not pid.isdigit() or "review-gate" not in subprocess.run(["ps", "-o", "args=", "-p", pid], stdout=subprocess.PIPE, text=True).stdout:
            os.remove(lucchetto)
    git("checkout", "-q", "--detach")                               # i file del clone restano dove sono: alla testa ci va il gate
    git("branch", "-f", "main", testa)                              # il gate chiede anche al main di qui che cosa è cifrato
    r = subprocess.run([os.path.join(KIT, "scripts", "review-gate"), "--range", "%s..%s" % (base, testa), CLONE], text=True, errors="replace",
                       env=dict(SENZA_TOKEN, REVIEW_GATE_PROVIDER="claude", REVIEW_GATE_MODEL=MODELLO, REVIEW_GATE_EFFORT="high"),
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(r.stdout)
    del_gate, coda = r.stdout.split("\n-- review LLM --\n")[0], r.stdout.rsplit("\nreviewer (misurato):", 1)[-1]     # in mezzo c'è il testo del modello
    bocciato = r.returncode == 1 and re.search(r"(?m)^== ESITO: FAIL ", coda)
    if not bocciato and r.returncode not in (0, 3, 4):
        fine(2, "il gate non ha dato un verdetto (uscita %d): la base resta %s" % (r.returncode, base))

    intervallo = "%s..%s" % (base, testa)
    file = [f for f in git("diff", "--no-renames", "--name-only", "-z", intervallo).split("\0") + git("ls-tree", "-r", "-z", "--name-only", testa).split("\0") if f]
    rilievi = rilievi_di(r.stdout, file) if bocciato else {}
    classe = {f: (re.findall(r"(?m)^   \S+ +(?:.* -> )?%s \((.*)\)$" % re.escape(f), del_gate) or [""])[0] for f in rilievi}
    for f, testo in rilievi.items():
        segnala("Rilettura di main: " + (f or "un rilievo senza file"),
                "Trovato rileggendo `%s`. Prima di correggere, guarda se su `main` c'è ancora.\n\n%s" % (intervallo, citato(testo)),
                MAINTAINER if classe[f] in ("harness/meta", "cifrato", "nome da segreto") else CONTENT_OWNER)
    fuori = re.search(r"(?m)^   Il reviewer non ha letto tutto.*\n((?:   - .*\n?)+)", coda)
    if fuori or r.returncode == 3:              # un 3 senza quell'elenco: si riporta ciò che il gate ha detto, com'è
        segnala("Rilettura di main: parti che il reviewer non ha letto", "In `%s`:\n\n%s" % (intervallo, citato((fuori[1] if fuori else coda).strip("\n"))), CONTENT_OWNER)
    git("update-ref", BASE, testa, base)
    fine(0, "riletto %s, %d file con un rilievo" % (intervallo, len(rilievi)))


if __name__ == "__main__":
    if len(sys.argv) != 2 or not os.path.isdir(os.path.join(sys.argv[1], ".git")):
        print("uso: post-merge-review.py <clone>")
        sys.exit(3)
    CLONE = os.path.realpath(sys.argv[1])
    sys.stdout.reconfigure(line_buffering=True)     # il log dice dove si era, anche se `timeout` ferma il giro
    print("== %s inizio: %s ==" % (datetime.datetime.now().isoformat(timespec="seconds"), CLONE), flush=True)
    LOCK = os.open(os.path.join(CLONE, ".git"), os.O_RDONLY)
    try:
        fcntl.flock(LOCK, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        fine(1, "un altro giro è in corso su questo clone")
    try:
        if not (os.path.isfile(TOKEN) and os.path.isfile(os.path.join(KIT, "scripts", "review-gate")) and os.path.exists(os.path.join(KIT, ".git"))):
            fine(3, "KIT non è un clone git di kb-kit, o GH_TOKEN_FILE non è un file")
        if not git("rev-parse", "-q", "--verify", "HEAD", dove=KIT, ok=(0, 1, 128)):
            fine(3, "git non legge il clone del kit, %s: se è di un altro utente, assegnalo a quello del job" % KIT)
        if not (shutil.which(CLAUDE) and shutil.which("gh")):
            fine(3, "nel PATH mancano claude o gh")
        REPO = re.sub(r"(\.git)?/?$", "", git("remote", "get-url", "origin"), count=1)
        REPO = "/".join(re.split(r"[:/]", REPO)[-2:])
        CONTENT_OWNER, MAINTAINER = (git("config", "--local", k, ok=(0, 1)) for k in ("post-merge-review.content-owner", "post-merge-review.maintainer"))
        if not (CONTENT_OWNER and MAINTAINER and git("rev-parse", "-q", "--verify", BASE, ok=(0, 1))):
            fine(3, "nel clone mancano i due nomi o la base: docs/hosting.md, «Prepararlo», punto 3")
        chiavi = os.path.join(CLONE, ".git", "git-crypt", "keys")
        if os.path.isdir(chiavi) and os.listdir(chiavi):
            fine(3, "questo clone ha una chiave git-crypt: la rilettura gira solo su uno che non l'ha mai avuta")
        config = os.path.realpath(os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude"))
        vietati = []
        if os.path.isfile(os.path.join(config, "settings.json")):
            with open(os.path.join(config, "settings.json"), encoding="utf-8") as fh:
                vietati = json.load(fh).get("permissions", {}).get("deny", [])
        regole = ["Read(/%s/**)" % cartella for cartella in (os.path.dirname(TOKEN), config, "/proc")]
        if not os.environ.get("CLAUDE_CONFIG_DIR"):
            regole.append("Read(/%s)" % os.path.realpath(os.path.expanduser("~/.claude.json")))
        for regola in regole:
            if regola not in vietati:
                fine(3, "in %s/settings.json, fra i permissions.deny, manca %s" % (config, regola))
        for chi in {CONTENT_OWNER, MAINTAINER}:
            api("assignees/" + chi)            # prima di spendere: il token c'è, e i due nomi sono di chi può ricevere una issue
        giro()
    except Exception as e:
        fine(4, "%s (%s): la base resta dov'era" % (e, type(e).__name__))
```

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

**Il file di log eredita la sensibilità del repo, e va dove va il repo.** Quando il privacy guard del
kit rifiuta il commit del job, scrive il file e il numero di riga, non il contenuto: ma i nomi dei file
ci sono, e il contenuto può arrivarci da altre strade, cioè gli hook di una versione del kit precedente,
che ristampavano la riga trovata, un guard personale su quell'host, l'uscita degli altri passi del giro.
La prescrizione è sul **dove**. Quel file sta in una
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
compare solo nelle note di cablaggio del motore sotto `ingestion/` e nelle righe di `docs/guide.md` e `docs/gate.md` che mandano qui.

**Nessun passo che unisca da solo il branch del job di ingestion**, per il profilo semplice: il kit spedisce la regola (le tre condizioni) e
non il comando che la esegue. **E niente che ripari `main` da solo**: la rilettura dopo il merge, che c'è come ricetta in questa pagina, un errore o un controllo rosso sull'ultimo commit lo segnala, e lo corregge una persona.

**Nessuna prevenzione sul forge dei file riservati che entrano in chiaro**: il workflow li rileva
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
