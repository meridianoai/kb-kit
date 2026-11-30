# Ospitare un'istanza su un server, perché i giri partano da soli

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha un'istanza che funziona e non vuole che qualcuno debba ricordarsi di
lanciare i giri a mano. Si legge per decidere un'impiantazione, e i suoi passi si eseguono una
volta sola.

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
| il review gate | a richiesta | niente, salvo quando lo si invoca per mergiare | il merge di un file **tier human**, o di un diff a cui la politica del gate assegna livello 2 o 3, resta di una persona, ed è la ragione vera; `docs/gate.md` |
| i controlli al commit: il privacy guard, il rifiuto di un file dichiarato cifrato che entrerebbe in chiaro, il rifiuto di un commit durante una review | sì, a ogni commit, **ma solo sul clone che li ha attivati** con `git config core.hooksPath hooks` | niente: rifiutano il commit | sono hook di git, e la configurazione che li attiva non viaggia col clone: un clone fresco ha la cartella `hooks/` e non ne esegue nessuno. Vedi la sezione «Che cosa salta i controlli» qui sotto |
| il guard su `main` al push | sì, a ogni push, **sul solo clone dove è girato `scripts/install-main-guard`** | niente: rifiuta il push su `main` | il file che lo implementa lo genera lo strumento sul clone, ed è ignorato da git: non arriva col clone, e attivare gli hook del commit non lo installa |
| il controllo «leggi prima di scrivere» | sì, in ogni sessione di Claude Code che sulla tua macchina sta nella **radice** di un repo dell'istanza, aperta lì o arrivata lì con `/cd`, dopo che ne hai accettato la fiducia; una sessione che sta in una sua sottocartella che non sia a sua volta la radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, non lo ha, e scrive senza; per una sessione cloud, la sezione qui sotto | niente: nega la scrittura | è un hook di Claude Code registrato nel `.claude/settings.json` del repo, e Claude Code legge quel file dalla cartella in cui la sessione sta, non da quelle sopra (misurato con la CLI 2.1.322: aperta in una sottocartella dell'umbrella, una sessione ha scritto in un function repo senza averne letto niente, e dalla radice la stessa scrittura è stata negata; aperta nella radice e spostata con `/cd` in una sottocartella, la scrittura è passata); guarda le sole scritture fatte con gli strumenti Write, Edit e NotebookEdit: una scrittura da shell non la guarda |
| l'aggiornamento del plugin `kb@kb-kit` | no, finché non lo accendi | la copia installata del plugin | per una marketplace aggiunta da un repository, come questa, Claude Code lo tiene spento di default; senza, si aggiorna con `claude plugin update kb@kb-kit` |

## Che cosa salta i controlli: ogni scrittura che non passa da un clone configurato

I controlli della tabella qui sopra girano **sul clone**: gli hook di git su quello che li ha
attivati, il controllo «leggi prima di scrivere» nella sessione di Claude Code che sta nella sua
radice, aperta lì o arrivata lì con `/cd`. Una scrittura che arriva al repository da un'altra parte non ne incontra nessuno, e
chi la fa non riceve nessun avviso:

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
clone, e il sito e l'API non passano da nessun clone.

**Una sessione cloud di Claude Code sta a metà**, e non è misurata su questo kit. Secondo la
documentazione di Claude Code, in un ambiente ospitato da Anthropic parte da un clone fresco e ne riceve il `CLAUDE.md`; gli hook del
`.claude/settings.json` li riceve **solo in una sessione con un repository solo**, e non in una che
ne monta più d'uno né nei thread di un progetto, quindi il controllo «leggi prima di scrivere» ci
gira solo nel primo caso. Non riceve la configurazione di git del clone, quindi gli hook di git
non girano, a meno che la sessione non esegua il passo che li attiva; e il proxy con cui spinge
non limita su quale branch.

Da cui la regola, che vale per ogni superficie: **le scritture passano dai cloni con i controlli
attivi.** Il sito, l'API e una chat servono a leggere. Una scrittura fatta da lì è una scrittura
senza controlli, e il modo di ricontrollarla dopo esiste per una parte sola del privacy guard:
dalla radice di un clone aggiornato a quel `main`,

```sh
bash hooks/privacy-precheck.sh tree
```

rilegge i file versionati, salvo `hooks/` e `.github/`, invece del solo contenuto in staging; i
file binari e quelli che non riesce a leggere li salta senza dirlo. Esce **1** su ciò che
bloccherebbe anche un commit, nominando file e riga: una chiave privata sempre, i dati personali
(indirizzi email, indirizzi IPv4) solo su un repo dichiarato `tier: public`, o senza nessuna
dichiarazione, che vale come `public`. Su un repo
`tier: private`, che è il default con cui `setup-instance` dichiara i repo che costruisce se il
manifest non chiede `public`, i dati personali li
stampa sotto una riga `report:` per rilevatore, fino a venti righe trovate ciascuno, ed **esce 0**: si leggono le righe, non
l'uscita. **3** vuol dire che
ha rifiutato la propria configurazione, ed è un controllo che non è avvenuto. Ristampa ciò che
trova, quindi l'output eredita la sensibilità del repo. **Non rilegge la denylist per-clone**, il
file `.local/privacy-denylist.txt` che al commit fa girare `hooks/kit-precommit.sh`, cioè l'elenco
dei termini che chi ha il clone ha dichiarato da non far uscire: per quelli serve una ricerca a
parte con quella lista. Gli altri
controlli guardano un commit o un push mentre succedono, e non hanno una forma che si rilanci dopo.

## Che cosa consigliamo

La forma consigliata è un **VPS Linux del cliente**, proprio o affittato, con cinque cose. La
prima è quella senza cui nessun comando di questa pagina né di `docs/maintenance.md` ha qualcosa
da invocare.

0. **Un clone di kb-kit sul server**, che è dove stanno gli strumenti: il job invoca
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
   e la chiave esportata nuova.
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

**Il clone del job va sbloccato**, e questo è il primo controllo che il job fa di sé: su un clone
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

**Se il clone del server ha gli hook del kit** — `core.hooksPath hooks`, che l'`onboarding.md`
dell'istanza prescrive — il commit del job passa dal **privacy guard** come quello di una persona:
su un repo `tier: public`, o senza `.kit-tier`, un indirizzo email dentro un arco promosso lo fa
uscire **1**, mentre su un repo `tier: private` passa. Dove serve, si dichiara una volta per repo
in `.kit-tier`, come dice il passo 7 di `docs/onboarding-owner.md`, e **non si mette `--no-verify` in
un job**: sarebbe un guard installato che non protegge più, su un canale che nessuno rilegge.

## Dove scrive il job: un branch suo, e il merge lo fa una persona

I cloni di un'istanza portano un pre-push che rifiuta `main`, ed è il kit a prescriverlo. **Su un
server quel guard blocca un job che committi su `main`**: il commit atterra in locale e il push
esce **1** con `blocked: push senza review-gate su refs/heads/main.`

**La forma consigliata non è aggirare quel guard: è non incontrarlo.** Il job lavora su un branch
suo — `git checkout -b agent/ingest` la prima volta — e spinge quel branch, che **passa senza
nessun bypass** anche con il guard installato. Il merge in `main` lo fa una persona, dal gate, a
cadenza settimanale — ed è la riga che `docs/maintenance.md` porta nella tabella del ritmo.

**Perché non il bypass, ed è una misura e non una preferenza.** L'unica definizione del tier auto
nel kit è la funzione del review gate che riconosce i **domini di scrittura degli agenti**, e il
registry non è in quell'elenco. La chiave `store` non ha un default proprio perché dove finisca il
registry lo decide l'istanza: nel caso di default quei commit sono **tier human**, e il bypass
salterebbe il gate proprio su di loro. E `docs/gate.md` ci aggiunge che le cancellazioni sono
human anche dentro i domini, quindi una rotazione del file del registry lo è comunque.

**Il bypass resta come alternativa condizionata**, e la condizione si scrive per esteso: vale
**solo se** il tuo `store` sta dentro uno dei domini di scrittura degli agenti, cioè `index.md`,
`log.md`, `people/`, `orgs/`, `concepts/` o `_raw/`, **e** la politica del gate tiene `dominio` a
1, che è il default: un'istanza che l'ha alzata ha chiesto una persona anche lì, e il bypass la
salterebbe. In quel caso la forma è
`REVIEW_GATE_OK=1 git push`, ed è misurata: passa. Il precedente che la rende coerente è
`git-crypt add-gpg-user`, che crea da solo un commit su `main` e per cui il kit prescrive già lo
stesso bypass.

**E c'è una forma che quel guard non lo incontra affatto**, per il caso in cui su un clone così
serva concedere una chiave a qualcuno: `git-crypt add-gpg-user -n` non crea il commit, quindi si
committa sul proprio branch e si passa dal gate. Per il **job** vale l'altra strada, perché un
commit lo deve fare davvero.

**Il branch non lo cancella nessuno.** Il gate non tocca i branch, e l'unico che crea è un branch
di soccorso, che è un'altra cosa. Dopo che una persona ha mergiato con `--no-ff`, il giro
successivo del job riparte da lì: il `git merge origin/main` dentro il branch è un fast-forward, e
il branch riprende ad avanzare di un commit per giro.

**Il caso di conflitto ha una sua uscita.** Se una persona ha toccato il file del registry su
`main` mentre il job ne aveva una riga nuova sul branch, il merge va in conflitto: il job fa
`git merge --abort`, esce **4**, e lascia il clone **pulito** — nessun merge a metà, ancora sul
proprio branch. Lo risolve una persona, e il registry è append-only, quindi le due metà si tengono
entrambe.

## Il job, per intero

Lo script fa **sei** cose, in quest'ordine, e ognuna ha la propria uscita: verifica che il clone
di kb-kit ci sia (**2** se manca); verifica che il clone sia sbloccato (**3**); porta a casa
`main` dentro il proprio branch (**4** sul conflitto); esegue il giro (**5** se la pipeline
fallisce); committa il solo registry (**6** se il commit è rifiutato); spinge il branch (**7** se
il push è rifiutato). E scrive tutto in un file di log, con l'ora di inizio e di fine e una riga
`ESITO:` per ogni uscita.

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
echo "ESITO: committato e spinto su $BRANCH; il merge in main lo fa una persona dal gate"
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
scritto questa pagina è il timer systemd, e la sezione «Che cosa consigliamo» lo dice.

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

**Nessuno strumento verifica che il job sia impiantato bene.** Se il cron non gira, niente lo dice
tranne il registry che smette di crescere, ed è la ragione per cui il log e il `git log` si
guardano a un ritmo, che `docs/maintenance.md` dichiara.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0004-harness-taxonomy.md` (il confine di
fiducia dell'host e le tre specie di credenziali), `adr/0002-multi-person-distribution.md` (il
confine delle credenziali è l'istanza, e il guard su `main`) e
`adr/0003-ingestion-engine-e-profili.md` (il motore e che cosa resta all'host).

Un documento del perché viaggia invece con questo repository e si legge:
`ingestion/references/integration-openclaw.md`, le note di cablaggio dentro un host con un agente
residente.
