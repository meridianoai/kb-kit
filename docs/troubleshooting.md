# Problemi comuni: dal messaggio al rimedio

A chi serve: a chi ha davanti un messaggio di uno strumento del kit, o di Claude Code mentre usa
il kit, e non sa che cosa voglia dire. Si cerca nella pagina una parte del messaggio che si vede:
ogni voce porta il messaggio come lo strumento lo stampa, la causa, **un** rimedio, e che cosa si
vede quando il rimedio ha funzionato. Dove il messaggio contiene un percorso o un nome che cambia
da un'istanza all'altra, quella parte è scritta fra `<` e `>`.

Questa pagina non è il contratto degli strumenti. I codici d'uscita e tutti i casi in cui uno
strumento del kit si ferma stanno nell'intestazione dello script, e quelli della cura in
`docs/curation.md`: le voci che ne parlano rimandano lì invece di ricopiarli. Le voci sono raggruppate per fase, nell'ordine in cui
le fasi si incontrano.

## Installazione del plugin

### `Unknown command: /kb:setup`

Lo stesso messaggio esce per ognuna delle sei skill.

**Causa.** Questa sessione di Claude Code non ha la skill del plugin `kb`: è stata aperta prima
che il plugin fosse installato o aggiornato da un terminale, oppure il plugin non è installato,
oppure è installato a una versione di prima della 1.4.113, in cui nessuna skill si chiama `kb:setup`.
Per `kb:contribute` vale anche una versione del plugin che non la porta ancora: la porta dal giro
del changelog che la aggiunge.
Se le skill le hai dai link del gesto per-utente del README di kb-kit e non dal plugin, su Claude
Code si invocano col nome del link, `/kb-setup`.

**Rimedio.** Nella sessione aperta:

```text
/reload-plugins
```

Se dopo la ricarica la skill non c'è ancora, guarda `claude plugin list` da un terminale: se non
mostra `kb@kb-kit` il plugin non è installato, e l'installazione è nella sezione «Installazione» del
README di kb-kit; se lo mostra `enabled`, il gesto è `claude plugin update kb@kb-kit`, poi di nuovo
`/reload-plugins`.

**Quando ha funzionato.** Col plugin, la ricarica risponde con una riga `Reloaded: <n> plugins ·
<n> skills · …`, e digitando `/kb:` il menu elenca `kb:setup` e le altre skill del kit; coi link del
gesto per-utente, `/kb-setup` fa partire la skill.

### `Unknown command: /kb:llm-wiki-<nome>` o `Unknown command: /llm-wiki-<nome>`

**Causa.** È il nome di una skill del kit di prima della 1.4.113, col prefisso del plugin o senza:
da quella versione `llm-wiki-<nome>` si chiama `<nome>`. Può venire dai testi di un'istanza non
ancora aggiornata alla rinomina: che cosa si fa a mano lo dice la voce del changelog di kb-kit
«Dopo la rinomina delle skill: che cosa si rifà a mano».

**Rimedio.** Lo stesso comando col nome nuovo, `/kb:<nome>`: per esempio `/kb:triage`. Coi link del
gesto per-utente del README di kb-kit, su Claude Code, si invoca col nome del link, `/kb-triage`,
dopo averli rifatti come dice quella voce del changelog.

**Quando ha funzionato.** Col plugin, digitando `/kb:` il menu elenca le skill col nome nuovo; coi
link del gesto per-utente, `/kb-triage` fa partire la skill.

## Istanziazione

### `setup-instance: NON HO GUARDATO: <percorso> non risponde a git ls-files: serve un clone git del kit, non una copia (la copia installata come plugin non lo e')`

**Causa.** `scripts/setup-instance` legge dal kit quali file spedisce chiedendolo a git, e la
copia del kit che una sessione carica dal plugin non è un clone. Succede lanciandolo da quella
copia senza dirgli dove sta un clone, per costruire un'istanza o per aggiungere un function repo con
`--add-function`.

**Rimedio.** Lo stesso comando, lanciato dalla copia dello strumento che sta in un clone: da lì
non chiede `--kit`, e strumento e kit sono della stessa versione. Chi ha il plugin un clone ce
l'ha già, quello della marketplace, nella cartella di configurazione di Claude Code (`~/.claude`,
se non l'hai spostata con `CLAUDE_CONFIG_DIR`):

```sh
python3 <cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit/scripts/setup-instance \
  <manifest.json> <destinazione>
```

con gli stessi argomenti di prima, `--add-function` compreso se c'era. Quel clone di solito è
alla versione del plugin installato, non sempre: un `git pull` o
`claude plugin marketplace update kb-kit` lo portano avanti e lasciano il plugin dov'era, e come
si verifica lo dice `docs/updating.md`, passo 1. Se è più vecchio di questa guida, aggiornalo
prima con `claude plugin update kb@kb-kit`, che porta avanti il clone e il plugin insieme,
perché una versione vecchia di `setup-instance` può non conoscere `--add-function` e rispondere con la sola riga d'uso.

**Quando ha funzionato.** Senza `--apply` lo strumento stampa il piano e finisce con `(piano:
niente scritto. Con --apply costruisce.)`. Per un'istanza nuova il piano comincia con `==
setup-instance: piano per <destinazione> ==` e la riga `kit:` nomina il clone; con
`--add-function` comincia con `== setup-instance: un function repo in piu' in <umbrella> ==`. Gli altri codici d'uscita sono
nell'intestazione di `scripts/setup-instance`, alla riga `Exit:`.

### `gh: Not Found (HTTP 404)` controllando se lo slug dell'org è libero

Sulla stessa riga, subito prima, `gh` stampa il corpo della risposta:
`{"message":"Not Found",…,"status":"404"}gh: Not Found (HTTP 404)`.

**Causa.** Il controllo è stato fatto con `gh api orgs/<slug>`, che risponde 404 anche quando lo
slug è occupato da un **utente**: sul forge utenti e organizzazioni condividono un solo spazio dei
nomi, e `orgs/` risponde solo per le organizzazioni. Un 404 lì sembra «libero» e non lo è. A
seconda del token, `gh` può aggiungere una riga che suggerisce di chiedere uno scope in più: non
è la causa.

**Rimedio.** Il controllo che la guida di istanziazione prescrive, che risponde per tutti e due:

```sh
gh api users/<slug> --jq '"\(.login) \(.type)"'
```

**Quando ha funzionato.** Su uno slug occupato stampa chi lo ha e di che tipo è, per esempio
`octocat User`; su uno slug libero risponde 404. Il controllo sta al passo 1 di
`templates/org-annex/README.md`.

### `blocked: push senza review-gate su refs/heads/main.` alla prima spinta di un'istanza nuova

Il messaggio intero è:

```text
blocked: push senza review-gate su refs/heads/main.
Usa scripts/review-gate --merge, oppure REVIEW_GATE_OK=1 git push per un
bypass consapevole.
```

**Causa.** Nel profilo rigoroso `scripts/setup-instance` installa su ogni repo il guard che rifiuta
le spinte su `main` (`scripts/install-main-guard`), prima che si arrivi al forge; nel semplice il
guard non c'è, e questa voce non lo riguarda. La prima spinta di `main` di
un repo appena nato è quindi rifiutata, anche se sul remoto `main` non esiste ancora. La guida di
istanziazione e la coda di `setup-instance` stampano la creazione del remoto e questa spinta come
due comandi, il secondo già col bypass: la voce serve a chi ha spinto senza, per esempio con il
`--push` di `gh repo create` che le versioni precedenti del kit prescrivevano.

**Rimedio.** La prima spinta, e solo quella, col bypass dichiarato, dalla radice di ciascun repo
dopo aver aggiunto il remoto:

```sh
REVIEW_GATE_OK=1 git push -u origin main
```

**Quando ha funzionato.** git stampa `* [new branch]      main -> main` e `branch 'main' set up
to track 'origin/main'.`. Il guard resta installato e rifiuta le spinte successive su `main`, come
deve: da lì in poi `main` si aggiorna dal review gate, salvo i bypass che il kit dichiara caso per
caso. Se invece la spinta rifiutata era quella di un commit di lavoro, la voce giusta è la prossima.

## Lavoro quotidiano: commit e spinte

### `blocked: push senza review-gate su refs/heads/main.` spingendo un commit di lavoro

**Causa.** Il commit è stato fatto su `main`, e sul tuo clone il guard di `main` è installato (nel
profilo rigoroso è il passo 9 dell'`onboarding.md` dell'istanza; in un'istanza passata al semplice
può essere rimasto su un clone che lo aveva). Nel rigoroso si lavora sul branch di persona,
`u/<il tuo username sul forge>`, e su `main` si arriva dal review gate; nel semplice su un branch
per modifica, `u/<il tuo username sul forge>/<slug>`, e su `main` si arriva da una PR.

**Rimedio.** Porta il lavoro sul tuo branch, spingi quello, e solo dopo riallinea il `main` locale
a quello remoto. I comandi sono legati da `&&` apposta: l'ultimo sposta `main`, e deve partire
solo se il commit è già al sicuro sul tuo branch. Quale delle due catene, lo dice se il branch
esiste già, in questo clone o solo sul remoto:

```sh
git branch -a --list '*u/<username>'
```

Se non stampa niente, il branch è nuovo:

```sh
git switch -c u/<username> && git push -u origin u/<username> && git branch -f main origin/main
```

Se stampa qualcosa (`u/<username>` e `remotes/origin/u/<username>` in un clone che l'ha già usato,
la sola `remotes/origin/u/<username>` in uno che non l'ha mai usato), il lavoro si porta nel
branch che c'è:

```sh
git switch u/<username> && git merge --no-edit main && git push -u origin u/<username> && git branch -f main origin/main
```

Scambiare le due catene non fa danni: la prima, su un branch che esiste in questo clone, si
rifiuta con `fatal: a branch named 'u/<username>' already exists` e si ferma senza toccare niente.
Se invece la spinta si ferma con `! [rejected]        u/<username> -> u/<username>`, seguito da
`(fetch first)` se questo clone non ha ancora scaricato quei commit o da `(non-fast-forward)` se
li ha già scaricati, il branch remoto ha commit che il tuo non ha, per esempio spinti da un altro
clone: `main` non si è spostato, e la catena si riprende integrando il remoto.

```sh
git pull --no-rebase --no-edit origin u/<username> && git push -u origin u/<username> && git branch -f main origin/main
```

Se il merge si ferma su un conflitto (una riga che comincia con `CONFLICT`), la catena si ferma lì
e `main` resta dov'è: risolvi il conflitto, poi `git add -- <file> && git commit --no-edit && git push -u origin
u/<username> && git branch -f main origin/main`.

**Quando ha funzionato.** La spinta stampa la riga del tuo branch (`* [new branch]      u/<username>
-> u/<username>` la prima volta), e `git rev-parse main` e `git rev-parse origin/main` stampano lo
stesso commit.

### `!!! kit-precommit: questo commit scriverebbe IN CHIARO nella storia un file che il repo`

La riga dopo comincia con `dichiara cifrato.`.

**Causa.** Il file staged è preso da un pattern che il `.gitattributes` del repo dichiara cifrato
(`secrets.md`, `*.secret.*`, `.mcp.json`, una cartella di dominio), e quello che entrerebbe nel
commit è in chiaro: di solito perché su questo clone la cifratura non è attiva, a volte perché il
file è stato messo in staging prima che il filtro ci fosse. La riga col trattino sotto il
messaggio nomina il file, il pattern e lo stato del repo. Il caso più frequente è un repo che non cifra ancora niente, che è lo stato in cui
un'istanza nasce: la riga finisce con `questo repo non ha ancora cifrato niente`.

**Rimedio**, per quel caso: togli il file dallo staging e tienilo fuori dal repo finché il repo
non cifra. Accendere la cifratura è un gesto a sé, di chi detiene le chiavi, e sta in
`docs/encryption.md`.

```sh
git restore --staged -- <file>
```

e poi sposta il file in una cartella fuori dal repo. Se la riga col trattino finisce in un altro
modo, il messaggio stampa sotto il rimedio del suo caso, e vale quello. `git commit
--no-verify` non è un rimedio: il file entrerebbe in chiaro nella storia, e lì resta anche dopo.

**Quando ha funzionato.** Dopo lo spostamento `git status --short` non elenca più il file; dopo
il solo primo comando lo elenca ancora, come `?? <file>`, cioè non tracciato.

### `!!! kit-precommit: questo commit cambia un file cifrato da un clone che non sa cifrare.`

**Causa.** Su questo clone la cifratura non è attiva, e il file nominato dalla riga col trattino è
cifrato ma ha un contenuto che non sta in nessun branch né tag: di solito qualcuno ci ha aggiunto del testo
in coda. Il file continua a cominciare come un file cifrato, ma il testo aggiunto entrerebbe in chiaro
nella storia. Un file cifrato che arriva da un altro branch, con un merge o un cherry-pick, passa.

**Rimedio.** Copia fuori dal repo ciò che hai aggiunto. Se c'è un merge, un cherry-pick, un revert o un
rebase a metà, annullalo con `git merge --abort` (o lo stesso `--abort` dell'altro comando) e rifallo
senza modificare quel file: il comando qui sotto, lì, butterebbe la versione che l'operazione sta
portando. Altrimenti riporta il file com'era; il comando butta le modifiche a quel file:

```sh
git restore --staged --worktree --source=HEAD -- <file>
```

La modifica si rifà da un clone sbloccato (`git-crypt unlock`), o la fa chi ha la chiave. Se il file
non c'è nell'ultimo commit, si toglie dallo staging con `git rm --cached -- <file>`; se l'avevi
rinominato, riporta anche il nome di prima con il comando qui sopra. `git commit --no-verify` non è un rimedio: il testo resterebbe in chiaro nella storia.

**Quando ha funzionato.** `git status --short` non elenca più il file; uno nuovo tolto dallo staging
lo elenca come `?? <file>`, cioè non tracciato.

### `!!! kit-precommit: questo commit mette un link simbolico sotto un pattern cifrato.`

**Causa.** Il commit aggiunge un link simbolico in un path che il `.gitattributes` dichiara cifrato.
git-crypt non cifra i link: di un link git versiona il bersaglio, e quel testo entrerebbe in chiaro
nella storia, anche da un clone sbloccato.

**Rimedio.** Tieni il link fuori dai path che il pattern prende. Se il link è nuovo, toglilo dallo
staging e ricrealo altrove:

```sh
git rm --cached -- <link>
```

Se invece il link ha preso il posto di un file che il repo versionava già, quel comando metterebbe
in staging la cancellazione del file: riporta il file com'era, con
`git restore --staged --worktree --source=HEAD -- <path>`. E se il link non l'hai messo tu, ma è
arrivato unendo `main`, il link sta già su `main`: va tolto o dichiarato lì, da chi mantiene il
repo, e il merge si rifà dopo.

Se il link deve stare proprio lì e il suo bersaglio non è riservato, lo dichiara chi mantiene il
`.gitattributes`, con una riga `<link> -filter -diff` dopo il pattern (il path fra virgolette, se
contiene uno spazio). Quella riga deve arrivare su
`main` prima del link, con una modifica a parte: il controllo sul forge legge i pattern anche dalla
base della PR, dove la riga non c'è ancora, e con il link e la riga nella stessa PR resta rosso.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! kit-precommit: reading the staged changes did not succeed, so`

**Causa.** Il controllo della denylist per-clone chiede a `hooks/privacy-precheck.sh` le righe che
il commit aggiunge, e non ha avuto la risposta che si aspetta. Il caso più comune è un
aggiornamento a metà: dei due file `hooks/kit-precommit.sh` e `hooks/privacy-precheck.sh` uno è
stato ricopiato dal kit e l'altro no. L'altro caso è uno strumento che su quella macchina non gira
(`git`, `tr`, `awk`): allora sopra c'è l'errore di git o dello strumento.

**Rimedio.** Ricopia i due file insieme dalla cartella `hooks/` del kit, e committali con gli altri
file dell'aggiornamento.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! kit-precommit: looking for the patterns of the list in what this commit adds did`

**Causa.** Il `grep` che cerca i termini della denylist per-clone in ciò che il commit aggiunge non
è arrivato in fondo: la lista non è stata applicata, e il commit è rifiutato per questo, non per un
termine trovato. Sopra il messaggio c'è l'errore di `grep`.

**Rimedio.** Dipende da quell'errore: tipicamente memoria esaurita su un commit molto grande, che
si divide in commit più piccoli.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! leak: private-key`

**Causa.** Il testo staged contiene l'intestazione di una chiave privata. Questo rilevatore blocca
su ogni repo, qualunque `tier:` dichiari `.kit-tier`, e nessuna dichiarazione lo spegne. Legge anche
i file binari: se la riga sotto il messaggio porta, dopo il numero, `[binary: <file>]`,
l'intestazione sta dentro quel file binario. Nel nome stampato ogni carattere che non è una lettera,
una cifra, `/`, `.`, `_` o `-` compare come `_`.

**Rimedio.** Togli la chiave dal file, poi rifai lo staging e il commit:

```sh
git add -- <file>
git commit
```

**Quando ha funzionato.** Il controllo stampa `OK: privacy-precheck (staged): clean` e git crea
il commit.

### `!!! leak: email` (o `!!! leak: ipv4`)

**Causa.** Il repo dichiara `tier: public` in `.kit-tier`, o non ha quel file, che vale lo
stesso: lì un indirizzo email o un IPv4 nelle righe che il commit aggiunge lo bloccano, salvo i
pochi valori di esempio che il guard esenta da sé. Di un file che git tratta da binario ma che è
testo (per esempio un file in UTF-16) il guard legge tutte le righe, non solo quelle cambiate, a
ogni commit che lo tocca, e la riga stampata non dice in quale file sta: lo dice
`bash hooks/privacy-precheck.sh tree`, che stampa il path davanti a ogni riga. Su un repo
`tier: private`, che è il default di `scripts/setup-instance`, questi due rilevatori non bloccano.

**Rimedio.** Se il valore sta nel repo per scelta, tipicamente il dominio di posta dell'org, si
dichiara una volta in `.kit-tier`, che è committato e vale quindi su ogni clone: una riga
`allow:` col valore come compare nel file, sotto la riga `tier: public`. Se il file non c'è, le
righe sono due, e la prima non è facoltativa: un `.kit-tier` di soli `allow:` viene rifiutato, e
da lì non passa più nessun commit.

```text
tier: public
allow: @<dominio>
```

Il valore che non deve stare nel repo, invece, si toglie dal file. Il contratto delle
dichiarazioni sta nell'intestazione di `hooks/privacy-precheck.sh`.

**Quando ha funzionato.** Il commit successivo, con `.kit-tier` incluso, stampa `OK:
privacy-precheck (staged): clean` e git lo crea.

## Cura

### ``curate-page: nessun manifest: non c'e' `--manifest <path>` e `../triage.json` non esiste accanto al repo.``

La riga continua con `Senza, lo strato curato di questo repo non e' dichiarato da nessuna parte.`.

**Causa.** `scripts/curate-page`, e con lui la skill di cura, legge lo strato curato del repo dal
manifest dell'istanza, `triage.json`, che cerca nella cartella sopra il repo, cioè nella radice
dell'umbrella. L'istanza non lo ha scritto, o lo tiene altrove, oppure il repo non sta
nell'umbrella: un worktree o un clone in un'altra cartella non ha `triage.json` sopra di sé.

**Rimedio.** Se l'istanza lo tiene altrove, o il repo è un clone fuori dall'umbrella in una
cartella che ha il nome che la sua voce dichiara, lo stesso comando con `--manifest <percorso>`,
cioè col percorso del `triage.json` dell'istanza. Se l'istanza non l'ha scritto, lo scrive chi
la possiede, nella radice dell'umbrella: come, lo dice il passo 3 di
`templates/org-annex/README.md`, e le chiavi stanno in `triage/references/manifest.md`. A chi
lavora su un clone resta chiederlo all'owner.

Da un worktree, o da un clone in una cartella con un altro nome, il primo rimedio esce di nuovo
2, con ``curate-page: il manifest non conosce nessun repo con `path` `<nome della cartella>` ``:
vale quello del paragrafo «Lo stesso messaggio esce da un worktree», qui sotto.

Su una kb personale senza umbrella il rimedio è un altro, se il repo è il tier che tiene
`triage.json` nella propria radice, o un tier che non sta in una sottocartella diretta di quella
radice: lì passare lo stesso file con `--manifest` esce 2 con ``curate-page: il manifest non
conosce nessun repo con `path` `<nome della cartella>` ``, perché la voce di quel tier non porta
il nome della sua cartella. Serve il secondo file che dice `docs/adoption.md`, passo 7.

Lo stesso messaggio esce da un worktree, o da un clone in una cartella con un nome diverso da
quello che la voce dichiara, col `triage.json` dell'umbrella passato con `--manifest`, o anche
senza, se la cartella sta nell'umbrella e lo strumento lo trova sopra di sé: la voce si
riconosce dal nome della cartella del repo. Il rimedio è la stessa forma, un secondo file fuori
dal repo con la voce intera e `path` uguale al nome della cartella del worktree o del clone.

**Quando ha funzionato.** Lo strumento comincia con `== curate-page: <repo> @ <branch> (<commit>)
==` invece di fermarsi.

### `curate-page: working tree sporco, annullo.`

La riga continua spiegando che dopo `--apply` ciò che è sporco deve essere esattamente ciò che lo
strumento ha scritto.

**Causa.** Nel repo ci sono modifiche non committate, o file non tracciati: lo strumento si
rifiuta di partire, anche senza `--apply`, perché dopo le sue scritture non si distinguerebbero da
quelle che c'erano.

**Rimedio.** Porta l'albero pulito: committa sul tuo branch quello che è lavoro tuo, sposta fuori
dal repo quello che non va versionato, e rilancia lo stesso comando.

**Quando ha funzionato.** `git status --short` non stampa niente prima del rilancio, e lo
strumento comincia con `== curate-page: <repo> @ <branch> (<commit>) ==`.

### `-- curate-page: <n> file scritti e messi in staging, nessun commit --`

**Causa.** Da sola non è un errore: con `--apply` lo strumento scrive i file del piano, li mette
in staging, stampa questa riga, poi esegue i quattro controlli e si ferma. Il commit non lo fa per
scelta, così che quello che è sporco dopo di lui sia esattamente quello che ha scritto. Ma la riga
esce **prima** dei controlli: se uno dei quattro esce 1 o 2, lo strumento stampa sotto che cosa e
esce 1.

**Rimedio.** Se lo strumento è uscito 0, rileggi le modifiche e committale tu, sul tuo branch di
persona:

```sh
git diff --cached
git commit
```

Se è uscito 1, non committare: sotto la riga dei file scritti lo strumento stampa i quattro
controlli e, in coda, una riga per ogni esito 1 o 2, che nomina i controlli che l'hanno dato.
Un controllo che esce 3 non fa uscire 1 lo strumento: che cosa vuol dire, lo dice il passo 7 di
`docs/curation.md`. Se la riga dice `e PRIMA no`, quell'esito l'hanno prodotto le sue scritture, e i file,
rimasti scritti e in staging, vanno rimessi a posto; se dice `GIA' PRIMA`, c'era già, e disfare i
file potrebbe non toglierlo.

**Quando ha funzionato.** `git status --short` non stampa niente. Il giro prosegue con
`rules-audit`, che lo strumento non lancia e che il passo 7 di `docs/curation.md` fa lanciare a
mano, e poi col gate, al passo 8. I codici d'uscita dello strumento stanno nella sezione «Farselo
proporre dalla skill di cura» di quel documento e nell'intestazione di `scripts/curate-page`.

## Review gate

### `review-gate: working tree sporco, annullo`

**Causa.** Nel repo ci sono modifiche non committate, o file non tracciati: il gate passa da un
branch all'altro per la review, e non lo fa sopra un lavoro in corso. Succede tipicamente subito
dopo `curate-page`, che lascia i file in staging.

**Rimedio.** Porta l'albero pulito: committa sul tuo branch quello che è lavoro tuo (dopo
`curate-page`, la voce qui sopra), sposta fuori dal repo quello che non va versionato, e rilancia
il gate.

**Quando ha funzionato.** Il gate non stampa più quella riga: arriva al revisore, o si ferma per
un'altra ragione, che il messaggio dice (per esempio un clone sbloccato con git-crypt). Come si legge
il resto del suo output, e i suoi codici d'uscita, sta in `docs/gate.md`.
