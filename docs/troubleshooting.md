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

Lo stesso messaggio esce per ognuna delle otto skill.

**Causa.** Questa sessione di Claude Code non ha la skill del plugin `kb`: è stata aperta prima
che il plugin fosse installato o aggiornato da un terminale, oppure il plugin non è installato,
oppure è installato a una versione di prima della 1.4.113, in cui nessuna skill si chiama `kb:setup`.
Per `kb:contribute`, `kb:access` e `kb:query` vale anche una versione del plugin che non le porta ancora: ciascuna c'è
dal giro del changelog che la aggiunge.
Se le skill le hai dai link per-utente, quelli del README di kb-kit o dei passi 11 e 12 di `onboarding.md`,
e non dal plugin, su Claude Code si invocano col nome del link, `/kb-setup`.

**Rimedio.** Nella sessione aperta:

```text
/reload-plugins
```

Se dopo la ricarica la skill non c'è ancora, guarda `claude plugin list` da un terminale: se non
mostra `kb@kb-kit` il plugin non è installato, e l'installazione è nella sezione «Installazione» del
README di kb-kit; se lo mostra `enabled`, il gesto è `claude plugin update kb@kb-kit`, poi di nuovo
`/reload-plugins`.

**Quando ha funzionato.** Col plugin, la ricarica risponde con una riga `Reloaded: <n> plugins ·
<n> skills · …`, e digitando `/kb:` il menu elenca `kb:setup` e le altre skill del kit; coi link
per-utente, `/kb-setup` fa partire la skill.

### `Unknown command: /kb:llm-wiki-<nome>` o `Unknown command: /llm-wiki-<nome>`

**Causa.** È il nome di una skill del kit di prima della 1.4.113, col prefisso del plugin o senza:
da quella versione `llm-wiki-<nome>` si chiama `<nome>`. Può venire dai testi di un'istanza non
ancora aggiornata alla rinomina: che cosa si fa a mano lo dice la voce del changelog di kb-kit
«Dopo la rinomina delle skill: che cosa si rifà a mano».

**Rimedio.** Lo stesso comando col nome nuovo, `/kb:<nome>`: per esempio `/kb:triage`. Coi link
per-utente, quelli del README di kb-kit o dei passi 11 e 12 di `onboarding.md`, su Claude Code si invoca col nome del
link, `/kb-triage`, dopo averli rifatti come dice quella voce del changelog.

**Quando ha funzionato.** Col plugin, digitando `/kb:` il menu elenca le skill col nome nuovo; coi
link per-utente, `/kb-triage` fa partire la skill.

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
solo se il commit è già al sicuro sul tuo branch.

**Nel profilo semplice** il branch è nuovo a ogni modifica, e dopo la catena si apre la PR:

```sh
git switch -c u/<username>/<slug> && git push -u origin u/<username>/<slug> && git branch -f main refs/remotes/origin/main
```

Se si ferma con `cannot lock ref`, c'è ancora il vecchio branch `u/<username>`, e `main` non si è spostato:
chiudilo coi comandi che `docs/updating.md` dà per il branch personale di lunga durata, e rilancia la
catena. Se a rispondere era il remoto (la riga comincia con `remote:`), il branch nuovo in questo clone c'è già, e la catena
da rilanciare è questa:

```sh
git switch u/<username>/<slug> && git push -u origin u/<username>/<slug> && git branch -f main refs/remotes/origin/main
```

**Nel rigoroso** le catene sono due, e quale lo dice se il branch esiste già, in questo clone o solo sul
remoto:

```sh
git branch -a --list '*u/<username>'
```

Se non stampa niente, il branch è nuovo:

```sh
git switch -c u/<username> && git push -u origin u/<username> && git branch -f main refs/remotes/origin/main
```

Se stampa qualcosa (`u/<username>` e `remotes/origin/u/<username>` in un clone che l'ha già usato,
la sola `remotes/origin/u/<username>` in uno che non l'ha mai usato), il lavoro si porta nel
branch che c'è:

```sh
git switch u/<username> && git merge --no-edit refs/heads/main && git push -u origin u/<username> && git branch -f main refs/remotes/origin/main
```

Scambiare le due catene non fa danni: la prima, su un branch che esiste in questo clone, si
rifiuta con `fatal: a branch named 'u/<username>' already exists` e si ferma senza toccare niente.
Se invece la spinta si ferma con `! [rejected]        u/<username> -> u/<username>`, seguito da
`(fetch first)` se questo clone non ha ancora scaricato quei commit o da `(non-fast-forward)` se
li ha già scaricati, il branch remoto ha commit che il tuo non ha, per esempio spinti da un altro
clone: `main` non si è spostato, e la catena si riprende integrando il remoto.

```sh
git pull --no-rebase --no-edit origin u/<username> && git push -u origin u/<username> && git branch -f main refs/remotes/origin/main
```

Se il merge si ferma su un conflitto (una riga che comincia con `CONFLICT`), la catena si ferma lì
e `main` resta dov'è: risolvi il conflitto, poi `git add -- <file> && git commit --no-edit && git push -u origin
u/<username> && git branch -f main refs/remotes/origin/main`.

**Quando ha funzionato.** La spinta stampa la riga del tuo branch (nel rigoroso `* [new branch]      u/<username>
-> u/<username>` la prima volta), e `git rev-parse refs/heads/main` e `git rev-parse refs/remotes/origin/main` stampano lo
stesso commit.

### `!!! kit-precommit: questo commit scriverebbe IN CHIARO nella storia un file che il repo`

La riga dopo comincia con `dichiara cifrato.`.

**Causa.** Il file staged è preso da un pattern che il `.gitattributes` del repo dichiara cifrato
(`secrets.md`, `*.secret.*`, `*.confidential.*`, `.mcp.json`, una cartella di dominio), e quello che entrerebbe nel
commit è in chiaro: di solito perché su questo clone la cifratura non è attiva, a volte perché il
file è stato messo in staging prima che il filtro ci fosse. La riga col trattino sotto il
messaggio nomina il file, il pattern e lo stato del repo. Il caso più frequente è un repo che non cifra ancora niente, che è lo stato in cui
un'istanza nasce: la riga finisce con `nessun ramo o tag che questo clone conosce ha un file cifrato`.

**Prima del rimedio**, per quel caso, si scaricano i rami e i tag che mancano e si ripete il commit: il
messaggio stampa il comando, se il clone ha un remoto. Il controllo vede solo ciò che questo clone ha scaricato, e se la cifratura è già accesa
su un ramo o un tag che qui non c'è, accenderla di nuovo creerebbe una seconda chiave: i file cifrati con la prima
da questo clone non si aprirebbero più. Il remoto di un altro repo non si scarica: i suoi rami farebbero dire
che cifra questo. Se la riga col trattino non cambia, vale il rimedio qui sotto.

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

### `git rebase --continue si e' fermato qui: il commit non e' nato e il rebase e' ancora a meta'.`

**Causa.** Ciò che hai messo in staging risolvendo il conflitto, o fermandoti su un `edit`, non passa i controlli del
commit. Il motivo sta nelle righe sopra, ed è lo stesso di un `git commit` rifiutato: vale la voce di questa pagina col
suo titolo. Sotto, git aggiunge `error: could not commit staged changes.`. Niente è andato perso.

**Rimedio.** Se il file c'era già nel repo, correggilo e rimettilo in staging con `git add -- <file>`. Se è un file nuovo
che non deve entrare, toglilo dallo staging; sul disco resta:

```sh
git rm --cached -- <file>
```

Poi riprendi con `git rebase --continue`. Se il messaggio dice di annullare il rebase, vale quello.

Per un falso positivo confermato del privacy guard si riprende saltando gli hook per quel solo comando:

```sh
git -c core.hooksPath=/dev/null rebase --continue
```

`git commit --no-verify` qui passa lo stesso, ma il commit prende il tuo nome e la data di oggi al posto di quelli
dell'originale, e in uno `squash` o in un `edit` resta un commit in più.

**Quando ha funzionato.** `git status` non dice più `rebase in progress`.

### `L'unione si e' fermata qui: il commit non e' nato, e i file uniti sono in staging.`

**Causa.** Il ramo che stai unendo porta qualcosa che non passa i controlli del commit, e che `main` non ha ancora. Il
motivo sta nelle righe sopra, ed è lo stesso di un `git commit` rifiutato: vale la voce di questa pagina col suo titolo.
Sotto, git aggiunge `Not committing merge; use 'git commit' to complete the merge.`. Niente è andato perso, e il tuo ramo è
ancora quello di prima.

**Rimedio.** Annulla, qualunque rimedio dicano le righe sopra, in tre casi:

```sh
git merge --abort
```

- **un segreto, un termine della denylist o un file riservato in chiaro.** Rifai il ramo senza quel contenuto. Correggerlo a
  metà unione non basta, e nemmeno toglierlo con un altro commit nel ramo: sta già nei suoi commit, che con l'unione
  entrerebbero nella storia. Se quel ramo è già stato spinto, un segreto si cambia anche presso il servizio che lo usa;
- **qualcosa che `main` ha già e il tuo ramo no**, come nel ramo di un collega più aggiornato del tuo. Aggiornati prima da
  `main`, poi rifai l'unione;
- **un review gate in corso.** Rifai l'unione quando ha finito.

Se l'abort risponde `error: Entry '<file>' not uptodate. Cannot merge.`, niente è cambiato: il ramo porta in chiaro un file
che il repo dichiara cifrato, e git lo trova diverso sul disco. Il messaggio del commit stampa, prima
dell'abort, il comando che riporta quei soli file all'ultimo commit: `git restore --staged --worktree -- <file>`. Lancia quello,
poi di nuovo l'abort. Un file nominato che l'ultimo commit non ha si cancella, come farebbe l'abort.

**Che cosa butta l'abort.** I conflitti già risolti, le altre modifiche in staging e i file nuovi già in staging; le
altre modifiche non in staging restano. Per un `git cherry-pick` o un `git revert` fermato a metà è lo stesso, col suo
`--abort`, che butta anche i commit già fatti in quell'operazione. `git rebase --abort` funziona da solo, e butta i conflitti
già risolti e i commit fatti in quel rebase, tutte le modifiche non committate ai file tracciati, e i file nuovi già in
staging. Prima copia fuori dal repo ciò che ti serve.

Per il resto correggi il file, rimettilo in staging con `git add -- <file>` e concludi con `git commit`. Per un falso
positivo confermato del privacy guard, si conclude con `git commit --no-verify`.

**Quando ha funzionato.** `git status` non dice più `you are still merging`.

### `!!! kit-precommit: questo commit cambia un file cifrato da un clone che non sa cifrare.`

**Causa.** Su questo clone la cifratura non è attiva, e il file nominato dalla riga col trattino è
cifrato ma ha un contenuto che non sta in nessun branch né tag: di solito qualcuno ci ha aggiunto del testo
in coda. Il file continua a cominciare come un file cifrato, ma il testo aggiunto entrerebbe in chiaro
nella storia. Un file cifrato che arriva da un altro branch, con un merge o un cherry-pick, passa.

**Rimedio.** Copia fuori dal repo ciò che hai aggiunto. Se c'è un merge, un cherry-pick o un revert a
metà, annullalo con `git merge --abort` (o lo stesso `--abort` dell'altro comando), o coi due comandi in
fondo al messaggio se li stampa; a metà di un rebase, sempre con `git rebase --abort`. L'abort
butta anche i conflitti già risolti e altro lavoro: che cosa, operazione per operazione, lo dice il messaggio. Prima
copia fuori dal repo ciò che ti serve. Poi rifallo senza modificare quel file. Se l'abort si ferma con `not uptodate`, copia fuori dal
repo il file che nomina, lancia, dalla radice, `git restore --staged --worktree -- <il file che nomina>`,
che butta le modifiche a quel file, e ripetilo. Il comando qui sotto, al posto dell'abort, butterebbe la
versione che l'operazione sta portando. Altrimenti riporta il file com'era; il comando butta le modifiche a quel file:

```sh
git restore --staged --worktree --source=HEAD -- <file>
```

La modifica si rifà da un clone sbloccato (`git-crypt unlock`), o la fa chi ha la chiave. In un clone
nuovo prima di tutto si attivano gli hook, come dice il messaggio: senza, committa qualunque cosa. Se il file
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
`git restore --staged --worktree --source=HEAD -- <path>`. Un link che arriva identico da un ramo che
stai unendo non ferma il merge: il messaggio comincia con `avviso:`, e il link va tolto o dichiarato
su quel ramo, da chi mantiene il repo. Se il merge lo cambia, o se lo porta un `merge --squash`, un
cherry-pick o un revert fermato da un conflitto, il commit lo scrive di nuovo e viene rifiutato.

Se il link deve stare proprio lì e il suo bersaglio non è riservato, lo dichiara chi mantiene il
`.gitattributes`, con una riga `/<link> -filter -diff` sotto quella del pattern, nello stesso file e col
path a partire dalla cartella di quel file. La `/` davanti ci vuole: senza, la riga per un link della radice
toglie la cifratura a ogni file con quel nome, anche dentro una cartella cifrata. Le virgolette si mettono come
dice la voce qui sotto, sul nome di un file riservato. Quella riga deve arrivare su
`main` prima del link, con una modifica a parte: il controllo sul forge legge i pattern anche dalla
base della PR, dove la riga non c'è ancora, e con il link e la riga nella stessa PR resta rosso.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! kit-precommit: il nome di questo file dice che e' riservato, o ci somiglia, ma nessun`

La riga dopo comincia con `pattern git-crypt del .gitattributes lo cifra`.

**Causa.** Il file si chiama come uno riservato, o quasi (`x.SECRET.md`, `x.secret` senza estensione,
`x.secret (1).md`, `x.secret1.md`, `x-secret.md`, `secrets.yaml`), e nessuna riga del `.gitattributes` lo cifra: il nome promette una
protezione che non c'è. Succede anche a un nome giusto, come `referto.confidential.md`, se al
`.gitattributes` del repo manca la riga di quel livello.

**Rimedio.** Se il nome è già giusto, si aggiunge al `.gitattributes` la riga che il template del kit porta
per quel livello, con la conferma di chi possiede il repo. Se è riservato e il nome è quasi giusto,
rinominalo col livello, `.secret.` o `.confidential.`, in minuscolo, con l'estensione vera in fondo e un eventuale numero
prima del livello (`contratto1.secret.md`), e aggiungilo di nuovo:

```sh
git mv -- <file> <nome>.secret.<estensione>
git add --renormalize -- <nome>.secret.<estensione>
```

Se non è riservato, cambiagli nome, o dichiaralo con una riga `/<path> -filter` in fondo al `.gitattributes`
della radice, o `/<path> -filter -kit-sensitive` se il file sta in un'area sensibile. La `/` davanti ci
vuole: senza, la riga per un file della radice toglie la cifratura a ogni file con quel nome, anche dentro una
cartella cifrata. Un path con uno spazio, `[`, `*`, `?`, `"` o `\` va fra virgolette, e lì gli ultimi cinque si
scrivono `\\[`, `\\*`, `\\?`, `\"` e `\\\\`: i primi tre, da soli, prenderebbero anche altri file. Un tab o un a capo vuole le virgolette, e si scrive `\t` o `\n`. Poi `git add .gitattributes`: il controllo
legge ciò che il commit porta, non il file sul disco. Dove il repo ha i controlli del kit sul forge, quella riga arriva su
`main` prima del file, con una PR a parte: nella stessa PR il controllo è rosso. Se lo cifra un altro strumento con un suo filtro, quella
riga lo spegnerebbe: cambiagli nome. Un file che era già in un commit lascia le versioni di prima in chiaro
nella storia: se conteneva una credenziale, si cambia.
`git commit --no-verify` non è un rimedio: il file entrerebbe in chiaro nella storia. Se il file non l'hai
messo tu ma è arrivato unendo `main`, sta già lì: lo rinomina o lo dichiara chi mantiene il repo, su `main`, e
il merge si rifà dopo. Vale anche per il messaggio qui sotto.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio. Se il repo non cifra ancora,
stampa `questo commit scriverebbe IN CHIARO`, che ha una voce sua qui sopra.

### `!!! kit-precommit: questo file entrerebbe IN CHIARO in un'area che il .gitattributes dichiara`

La riga dopo comincia con `sensibile (l'attributo 'kit-sensitive')`.

**Causa.** Chi possiede il repo ha dichiarato che in quella cartella i documenti sono di norma riservati, e
questo il livello nel nome non ce l'ha.

**Rimedio.** Se è riservato, gli stessi due comandi della voce qui sopra, con `.secret.` o
`.confidential.`. Se in quella cartella può stare in chiaro, una riga `/<path> -kit-sensitive` nel
`.gitattributes`, sotto quella dell'area e scritta come nella voce qui sopra, poi `git add .gitattributes`; vale anche
qui che, coi controlli del kit sul forge, la riga arriva su `main` prima del file.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! kit-precommit: questo file entrerebbe IN CHIARO, e ha il testo, il posto o il nome di uno cifrato.`

**Causa.** Il file nominato non ha un livello nel nome, ed è uscito da uno che era cifrato: rinominato, copiato, o
tolto e rimesso. Dopo i due punti c'è da quale, o perché.

**Rimedio.** Se è ancora riservato, rimettigli il livello nel nome:

```sh
git mv -- <file> <nome>.secret.<estensione>
git add --renormalize -- <nome>.secret.<estensione>
```

Se è una copia, e il file riservato c'è ancora, togli la copia con `git restore --staged -- <file>` e cancellala. Se il testo è
finito dentro un file che c'era già, non cancellare il file: togli quel testo, poi `git add <file>`. Se non è più
riservato, lo decide chi risponde del documento: la riga che il messaggio stampa va in fondo al `.gitattributes` della
radice, com'è, poi `git add .gitattributes` e il commit. Che cosa comporta lo dice `docs/encryption.md`, «Togliere il livello a
un file». Se i due testi sono uguali per caso, per esempio una riga sola, la riga è la stessa.
`git commit --no-verify` non è un rimedio: il testo resterebbe in chiaro nella storia.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `avviso: kit-precommit: NON HO GUARDATO se questi file hanno lo stesso testo di un file cifrato. La`

**Causa.** Il commit è passato. I file nominati sono lunghi quanto uno cifrato che questo clone non sa aprire, o la storia non
c'è tutta (un clone parziale, o fatto con `--depth`: sopra c'è scritto quale). Può essere un caso.

**Rimedio.** Se il testo non viene da un file riservato, non c'è niente da fare. Se viene da lì, non spingere il commit: annullalo con
`git reset --soft HEAD~1`, togli il file da ciò che è pronto con `git restore --staged -- <file>`, o il commit dopo se lo
riprende, e chiedi a chi ha la chiave.

### `!!! kit-precommit: il nome di questo file dice '.secret.', ma il .gitattributes lo mette sotto`

La riga dopo comincia con `la chiave 'confidential'`.

**Causa.** Nel `.gitattributes` vince l'ultima riga che prende il path, e per quel file è una riga con
`filter=git-crypt-confidential` (o `git-crypt-confidential-2` e così via, dopo una revoca): di solito quella di una cartella, scritta sotto le righe dei livelli. Chi ha
la sola chiave `confidential` lo aprirebbe.

**Rimedio.** Con la conferma di chi possiede il repo, si sposta quella riga sopra `*.secret.*` e `secrets.md`,
poi:

```sh
git add -- <il .gitattributes cambiato>       # della radice, o di una sottocartella
git add --renormalize -- <file>
```

Prima, il file sul disco deve leggersi in chiaro. Se con questo nome era già in un commit, il controllo di
privacy avvisa che la versione di prima non si legge più da lì, e controlla per intero quella nuova. Se
invece rifiuta con `encrypted file has been tampered with!` e **non** c'è la riga `the 'textconv' that shows
this file on this clone did not run`, il suo hook è di una versione del kit precedente: si ricopiano insieme
`hooks/kit-precommit.sh` e `hooks/privacy-precheck.sh`. Se quella riga c'è, vale la voce con quel titolo.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio, e
`git check-attr filter -- <file>` risponde `git-crypt`.

### `!!! kit-precommit: questo file e' cifrato, ma la chiave che il .gitattributes gli assegna non`

La riga dopo comincia con `lo apre`.

**Causa.** Di solito il file è stato rinominato da un livello all'altro con `git mv`, che non lo ricifra:
il contenuto è rimasto sotto la chiave di prima.

**Rimedio.** `git add --renormalize -- <file>`, da un clone che ha tutte e due le chiavi. Se non l'hai
rinominato, il file viene da un branch di prima che la chiave nascesse o cambiasse: la modifica si rifà da
`main`. Se
sul disco il file è illeggibile o manca, prima di tutto si rimette in chiaro la versione che il commit
stava per portare, dalla radice del repo e con la chiave che l'ha cifrata (senza `--key-name` è quella di
default; dopo una revoca il nome può essere `confidential-2` o successivo):

```sh
git cat-file blob :<file> | git-crypt smudge --key-name=confidential > <file>.tmp && mv <file>.tmp <file>
```

Due cause più rare, in cui quel comando non serve. Se è stato aggiunto del testo al file mentre sul disco era
illeggibile, la modifica si mette da parte e si rifà sul file decifrato. Se la chiave è stata ruotata e questo
clone ha ancora quella di prima, il file può essere giusto ed è il clone che deve prendere la chiave nuova: per
i `.confidential.` con `git pull` e `git-crypt unlock`, per la chiave di default come dice l'annuncio della
rotazione (nel profilo semplice con un clone nuovo: il `README.md` dell'umbrella, «Se cambia la chiave di un
repo che cifra»; nel rigoroso con il passo 7 del `clone-update.md` dell'umbrella; per chi la ruota,
`docs/encryption.md`, «Revocare»).

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! kit-precommit: questo commit mette in git le impostazioni personali di Claude Code.`

Sul forge la stessa cosa la dice lo step «impostazioni personali di Claude Code» di `kit: controlli`, rosso su una PR o su `main`.

**Causa.** Il commit aggiunge `.claude/settings.local.json`, o un'unione lo rimette dove un ramo l'aveva tolto: di solito un
conflitto `modify/delete` chiuso con `git add`. Con quel file in git, chi aggiorna il proprio clone si vede riscrivere il suo,
senza un avviso.

**Rimedio.** Il comando che il messaggio stampa, `git rm -f --cached -- <file>`, e poi di nuovo il commit: `--cached` toglie il file
da git e lo lascia sul disco. Ciò che vale per tutti si scrive nel `settings.json` accanto. Se il
file l'ha portato git da un altro ramo, sul disco c'è già quello: il tuo, se ne avevi uno diverso, da git non si recupera. Su una
PR si toglie dal branch prima di unirla. Se è già su `main`, il commit che lo toglie lo cancella dal disco di chi ha aggiornato
dopo che c'era entrato: prima si avvisa, e ciascuno sposta la sua in `.local/`, aggiorna e la rimette (nel rigoroso, il passo 8 di `onboarding.md`).

**Quando ha funzionato.** `git ls-files .claude/settings.local.json` non risponde niente, e il file è ancora sul disco.

### `!!! kit-precommit: questo commit aggiunge a git file che questa kb tiene in un archivio.`

Sul forge, nel passo «binari aggiunti» di `kit: controlli`, dice «questa modifica» al posto di «questo commit».

**Causa.** Il repo ha un file `.kit-archives`, e il commit aggiunge un documento, un'immagine, una registrazione o un altro
binario. Decide l'estensione, e dove l'estensione non dice niente lo decide git, che tratta da binario un file con un byte
NUL all'inizio, o con l'attributo `binary` o `-diff` in un `.gitattributes`. Un `.md`, un `.csv` e un `.json` non si fermano mai; un `.svg` sì, perché è un'immagine.

**Rimedio.** Si copia il file in uno degli archivi che il messaggio elenca, si apre la copia, si scrive la riga in
`_raw/originals.md` (di un file riservato, in `_raw/originals.secret.md` o `.confidential.md`; di un'area con un `_raw/` suo, lì dentro), e lo si toglie dal commit con il comando stampato, `git --literal-pathspecs rm --cached -- <file>`, che lo lascia sul
disco. Due casi restano in git: una credenziale, cifrata dal suo nome (`certificato.secret.p12`; se sta in un PDF, in un'immagine, in un archivio compresso o in un database, i valori si scrivono in un `.secret.md`; se il repo non cifra ancora non si committa, e si chiede a chi possiede la kb), e un logo o una foto di
profilo fino a 1 MB, nella cartella che `.kit-archives` dichiara con `images:`. Se l'archivio dichiarato non è quello
giusto, si corregge `.kit-archives`, non il commit. Toglierlo nello stesso commit non serve: vale quello dell'ultimo commit.

Sul forge il file è già nel branch: si copia e si scrive la riga allo stesso modo, e poi lo si toglie con un altro commit sulla stessa PR.
Una credenziale in chiaro che è arrivata fin lì si cambia presso il servizio che l'ha data: toglierla dal branch non la toglie dalla storia.
Lì il controllo guarda che cosa la PR aggiunge in tutto, non i singoli commit: un binario che c'era già, spostato e cambiato, passa se l'estensione resta la stessa. Su un push che è già in `main` il rosso non ferma niente, e sparisce
con il push dopo: il file va tolto lo stesso.

**Quando ha funzionato.** Il commit passa, e `git ls-files` non elenca il file. Sul forge, il passo esce verde.

### `!!! kit-precommit: reading the staged changes did not succeed, so`

**Causa.** Il controllo della denylist per-clone chiede a `hooks/privacy-precheck.sh` le righe che
il commit aggiunge, e non ha avuto la risposta che si aspetta. Il caso più comune è un
aggiornamento a metà: dei due file `hooks/kit-precommit.sh` e `hooks/privacy-precheck.sh` uno è
stato ricopiato dal kit e l'altro no. L'altro caso è uno strumento che su quella macchina non gira
(`git`, `tr`, `awk`): allora sopra c'è l'errore di git o dello strumento.

**Rimedio.** Ricopia i due file insieme dalla cartella `hooks/` del kit, e committali con gli altri
file dell'aggiornamento.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `privacy-precheck: the 'textconv' that shows this file on this clone did not run,`

La riga dopo comincia con `or failed on the version this commit writes`, e poi c'è il nome del file.

**Causa.** Per mostrare quel file git lancia un programma di conversione (un `textconv`), e sulla versione
che il commit scrive il programma non è partito o è uscito con un errore. Il guard non ha potuto leggere
il testo, quindi rifiuta. Se il file è cifrato con git-crypt, di solito è sotto una chiave diversa da quella
che il `.gitattributes` gli assegna, o sotto una chiave che questo clone non ha. Oppure non è cifrato davvero:
comincia come un file cifrato e non lo è.

**Rimedio.** Per un file di git-crypt, da un clone che ha la chiave: se sul disco si legge in chiaro,
`git add --renormalize -- <file>` lo cifra con quella che il `.gitattributes` gli assegna; se non si legge, si
fa prima `git-crypt unlock`. Senza la chiave, si toglie il file dal commit e lo committa chi ce l'ha. Per un altro programma, `git config --get-regexp
'^diff\..*\.textconv$'` dice quale è: si installa, o si toglie quella riga di configurazione.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

Un messaggio vicino **non** è un rifiuto: `the previous version of N file(s) cannot be read here` dice che a
non convertirsi è la versione di prima, come quando si ripara un file rotto o si cambia la chiave che lo
cifra. Il guard ha letto per intero la versione nuova, quindi può segnalare una riga che nel file c'era già.

### `!!! kit-precommit: looking for the patterns of the list in what this commit adds did`

**Causa.** Il `grep` che cerca i termini della denylist per-clone in ciò che il commit aggiunge non
è arrivato in fondo: la lista non è stata applicata, e il commit è rifiutato per questo, non per un
termine trovato. Sopra il messaggio c'è l'errore di `grep`.

**Rimedio.** Dipende da quell'errore: tipicamente memoria esaurita su un commit molto grande, che
si divide in commit più piccoli.

**Quando ha funzionato.** Il commit successivo non stampa più quel messaggio.

### `!!! leak: private-key`

**Causa.** Il testo staged contiene l'intestazione di una chiave privata. Questo rilevatore blocca
su ogni repo, qualunque `tier:` dichiari `.kit-tier`, e nessuna dichiarazione lo spegne. Sotto il messaggio
c'è il file e il numero di riga, `<file>:<riga>: [value not shown]`: il contenuto della riga non si stampa,
perché la chiave può starci tutta. Legge anche i file binari: lì la riga è `[binary: <file>]`, senza
numero (nell'audit dell'albero, `[link: <file>]` per il bersaglio di un link, dove anche il punto fra due cifre
diventa `_`), e nel nome ogni carattere che non è una lettera, una cifra, `/`, `.`, `_` o `-` compare come `_`.

**È la sola forma di segreto che il commit riconosce.** Una password, un token, una chiave API o una chiave privata senza quell'intestazione
non le riconosce, e può stampare `clean`. In un'istanza di org un token o una chiave API li cerca il controllo sul forge, dopo il push; una kb personale quel controllo non lo ha. L'elenco è in `docs/hosting.md`, «Quali segreti riconosce».

Non guarda dentro un file che il commit scrive **cifrato** con git-crypt: lì una chiave può stare. Conta
ciò che è in staging: un file che il `.gitattributes` dichiara cifrato e che entra in chiaro è rifiutato.

**Rimedio.** Togli la chiave dal file, o mettila in un file che git-crypt cifra (per esempio un
`.secret.`, dove il repo cifra quel nome), poi rifai lo staging e il commit:

```sh
git add -- <file>
git commit
```

Se quella chiave era già in un commit spinto, o è finita in un log, si cambia: toglierla dal file non basta.

**Quando ha funzionato.** Il controllo stampa `OK: privacy-precheck (staged): clean` e git crea
il commit.

### `!!! leak: email` (o `!!! leak: ipv4`)

**Causa.** Il repo dichiara `tier: public` in `.kit-tier`, o non ha quel file, che vale lo
stesso: lì un indirizzo email o un IPv4 nelle righe che il commit aggiunge lo bloccano, salvo i
pochi valori di esempio che il guard esenta da sé. Di un file che git tratta da binario ma che è
testo (per esempio un file in UTF-16) il guard legge tutte le righe, non solo quelle cambiate, a
ogni commit che lo tocca. Sotto il messaggio c'è il file e il numero di riga, senza il valore: per
vederlo si apre il file a quella riga. `(in the text its textconv shows)` vuol dire che il numero è
quello del testo che `git diff` mostra di quel file, per un file cifrato il testo in chiaro. Su un repo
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

Il valore che non deve stare nel repo, invece, si toglie dal file. **Se la riga è un indirizzo con la password dentro**
(`utente:<password>@server`) non si dichiara, si toglie: dichiarare il server farebbe passare anche la password. Il contratto delle
dichiarazioni sta nell'intestazione di `hooks/privacy-precheck.sh`.

**Quando ha funzionato.** Il commit successivo, con `.kit-tier` incluso, stampa `OK:
privacy-precheck (staged): clean` e git lo crea.

### `secret-audit: uscita 1` (il controllo `kit: controlli` rosso su una PR, o su `main`)

Nel log dello step «secret-audit (segreti in chiaro)» ogni credenziale trovata ha una riga che comincia con `SEGRETO`, con il
file, la riga e la regola che l'ha riconosciuta. Il valore non si stampa. Sotto c'è una riga `chiave`, che serve solo per un falso allarme.

**Causa.** Un token, una chiave o un indirizzo con la password dentro è scritto in chiaro in un file che la PR, o il push, porta. Il controllo
arriva dopo: è già sul forge, e chi legge il repository lo può leggere.

**Rimedio.** Nell'ordine:

1. **Si cambia la credenziale presso il servizio che l'ha data**, cioè si revoca quella e se ne crea un'altra. È il solo passo che la rende
   innocua: toglierla dal file, o chiudere la PR, non la toglie dalla storia né dalle copie che altri hanno già scaricato.
2. **Si rifà la modifica senza**, su un branch nuovo da `main`, e la PR vecchia si chiude. Un commit che la toglie sullo stesso branch non
   fa tornare il verde (la riga dice `tolto da un commit dopo: resta nella storia`), perché nei commit di quel branch si legge ancora.
   La credenziale nuova va dove dice «Dove va una credenziale» di `access-matrix.md`.

**Se è già su `main`** (il rosso è sul push, o la riga è `GIA' SU MAIN`), si fa il passo 1, e poi una PR che la toglie dal file. Il rosso del
push resta su quel commit; dalla PR dopo il controllo la dà come `GIA' SU MAIN`, che non ferma, finché il file la porta.

**Se è un falso allarme**, cioè un valore che non apre niente, lo dichiara un maintainer: in `.github/secret-audit-allow`, un file di testo che
all'inizio non c'è, con una riga che è la `chiave` stampata nel log, uno spazio e la ragione: senza la ragione non vale.

```
<blob>:<riga>:<colonna>:<regola>  esempio copiato dalla documentazione del fornitore
```

Quella riga arriva su `main` **prima**, con una PR a parte: nella stessa PR del valore non vale, o una PR potrebbe assolvere il proprio segreto.
Poi si rilancia il controllo della PR ferma, senza toccarla, con «Re-run all jobs». La chiave dice dove sta il valore, non qual è: esenta
quello, in qualunque file compaia, e nessun altro. Vale per quella versione del file: se intanto `main` ha cambiato lo stesso file, la versione
che entra col merge è un'altra, il controllo su `main` esce rosso una volta, e si dichiara la chiave che stampa lì. Se il falso allarme è già su `main`, la PR che lo dichiara basta. Una riga che non esenta niente il log la dice, con `Nota`.

**Un esempio con una password finta** (`postgres://utente:password@server/db`) è fermato come uno vero, perché dalla forma non si distinguono. Si scrive col
segnaposto, `<password>`, e passa.

**Se la riga dice «il nome di un file»**, la credenziale è nel nome, che il log non stampa. Lo dice questo comando, su un clone aggiornato con
`git fetch`, anche se un commit dopo ha tolto o rinominato il file. Se escono più nomi, quel contenuto li ha avuti tutti.

```sh
git -c log.showRoot=true log --all -c --raw --no-abbrev --no-renames --format= | grep <blob>
```

Un nome non ha una chiave da dichiarare: il file cambia nome, su un branch nuovo.

**`DA GUARDARE`** non ferma: è un'etichetta come `password:` seguita da qualcosa. Se è una password vera, si fanno i passi 1 e 2.

**Quando ha funzionato.** L'ultima riga dello step è `-- secret-audit: 0 segreti, …`.

### `secret-audit: i segreti in chiaro NON sono stati cercati in questo giro` (un avviso, il controllo è verde)

**Causa.** Il programma che li cerca non si è scaricato, non ha l'impronta scritta nel workflow, o non parte. Dipende dalla rete o da chi lo pubblica, non dalla
modifica: per questo non ferma. Gli altri controlli sono stati fatti.

**Rimedio.** Si rilancia il controllo (dalla pagina della run, «Re-run all jobs»). Se l'avviso torna per giorni, chi mantiene l'istanza lo segnala
al kit. Se parla di un'**impronta diversa**, si segnala subito: il file pubblicato non è più quello che il kit ha verificato. Nel frattempo nessuno cerca le credenziali: le PR di quel periodo si guardano a occhio.

### `crypt-audit: uscita 1` (il controllo `kit: controlli` rosso su una PR, o su `main`)

Nel log dello step «crypt-audit (file riservati in chiaro)» ogni file ha una riga che comincia con `IN CHIARO`,
`SENZA LIVELLO` o `TROPPO APERTO`.

**Causa.** Un file riservato è entrato in chiaro, o una riga del `.gitattributes` lo mette sotto la chiave data a più persone
(`TROPPO APERTO`). Di solito il commit non è
passato dagli hook: scritto dalla chat, dal sito o dall'API, o da un clone senza gli hook attivi. Oppure la riga
che dichiara il file non riservato sta nella stessa PR del file, che il commit accetta e il forge no. Il
controllo arriva dopo: quel file è già nella storia, sul forge, e se è entrato in chiaro chi legge il repository lo può leggere.

**Rimedio.** Finché è rossa, la PR non si unisce.

- **Il file è riservato**: chi ha un clone sbloccato lo salva col livello nel nome su un branch nuovo da
  `main`, controlla con `crypt-audit --index` che entri cifrato, e apre una PR nuova; la vecchia si chiude senza unirla. Dalla
  chat e dal sito non si può rifare: rientrerebbe in chiaro. Un commit che lo toglie o lo cifra sullo
  stesso branch non basta, perché la versione in chiaro resta nella storia che la PR porta. Se il livello nel nome è già
  giusto (`referto.confidential.md`), manca la riga che lo cifra: si aggiunge quella che il template del kit porta.
- **Non è riservato** (`IN CHIARO` per il nome, o `SENZA LIVELLO`): chi mantiene il `.gitattributes` lo dichiara
  con la riga che dicono le due voci del commit su questi casi, sotto «Lavoro quotidiano». Quella riga arriva su `main` **prima** del
  file, con una PR a parte, poi il branch unisce `main`: il controllo legge le regole anche
  dalla base, o una PR potrebbe assolvere il proprio file. Il commit su un clone, invece, si accontenta della
  riga nello stesso commit. Se il file sta sotto un pattern cifrato (la riga del log dice `sotto filter=git-crypt`),
  unire `main` non basta: si riparte da un branch nuovo.
- **`TROPPO APERTO`**: se il file era già su `main` e la PR ha aggiunto solo la riga, basta correggere la riga. Altrimenti il file si
  rifà da un clone sbloccato, su un branch nuovo da `main`, col rimedio della voce del commit sul nome `.secret.`, sotto «Lavoro
  quotidiano». Se la chiave `confidential` lo apre già, dal forge non si sa: lo dice `crypt-audit --index` da un clone che ha
  quella chiave, dove un file che non apre esce anche `ALTRA CHIAVE`. Se lo apre, chi la ha legge quella versione anche dopo la correzione.
- **La riga dice che dei byte non li ha cifrati nessuno**: di solito qualcuno ha aggiunto del testo in fondo a un file già cifrato,
  dalla chat, dall'API o da un clone senza la chiave. `git add --renormalize` qui non basta. I passi si fanno in ordine, perché
  il primo può dire che il file è sano e che non c'è niente da rimettere.

  1. **Se la riga finisce con «oppure il blob di prima era troncato e questo e' intero», si prova il file di adesso**, prima di
     togliere o rimettere qualcosa. Il blob è quello che la riga nomina subito dopo la parola `blob`, e si prova da un clone sbloccato:

     ```sh
     git fetch
     git cat-file blob <blob> | git-crypt smudge > /dev/null    # con una chiave nominata: git-crypt smudge --key-name=<nome>
     ```

     **Se non stampa niente ed esce 0, ci si ferma qui**: il file è intero, in chiaro non c'è niente, e rovinata è la versione di
     prima. Il file **non** si toglie, e quella versione **non** si rimette. È la sola eccezione: chi unisce può unire la PR
     anche rossa, e l'avviso sparisce alla prima modifica del file da un clone sbloccato; se il rosso impedisce di unire, lo step stampa come si fa.
     Se risponde `encrypted file has been tampered with` con ogni chiave, anche quella di prima di una rotazione, il file non è
     intero e si va avanti. Se stampa altro, per esempio `file not encrypted`, la prova non dice niente anche se esce 0: di solito
     il blob o il path è scritto male, o in quel clone non c'è. Se la riga non finisce così, si comincia dal passo 2.
  2. **Se `main` quel file non lo ha così**, chi ha un clone sbloccato rifà la modifica su un branch nuovo da `main`, e la PR
     vecchia si chiude. Qui si finisce. Se git si ferma con `smudge filter git-crypt failed`, anche `main` ha un file così: si va
     al passo 3. È quello che git scrive lì davanti, e se la PR lo ha rinominato non ha il nome della riga.
  3. **Se `main` lo ha già così**, da un clone sbloccato non riescono più nemmeno `git pull` e `git switch`: prima di rifare la
     modifica si rimette la versione di prima, ancora cifrata.
     **Quale sia si cerca dalla radice di un clone sbloccato** (da una sottocartella l'elenco qui sotto esce vuoto, senza
     errore): è la prima che, col comando del passo 1, non stampa niente ed esce 0. Si comincia con la chiave che il nome ha oggi
     su `main`. La dice, in un clone nuovo che non si sblocca, `git check-attr filter -- <path>`: `git-crypt` è quella di
     default, `git-crypt-<nome>` quella nominata. La riga del log può portare quella di prima.

     - Si comincia dai blob che la riga nomina fra parentesi, nell'ordine: dopo due aggiunte di fila ne nomina due, e il più
       recente è rovinato anche lui.
     - Se la riga non ne nomina nessuno («finisce con almeno 32 byte di testo leggibile»), o nessuno di quelli si apre, si passa
       alla storia. Si provano le versioni che il file ha avuto su `main`, dalla più recente, anche sotto un altro nome.
       L'elenco porta una riga per versione: il blob è l'ultimo codice prima della lettera (`A`, `M`, o `R` e un numero). Il log del
       controllo stampa lo stesso comando, col path già scritto. **`<path>`, qui e sotto, è il nome che il
       file ha su `main`.** Si copia dal log com'è, apici compresi; se la PR lo ha rinominato, è invece quello che git scrive prima di
       `smudge filter git-crypt failed`, e si scrive fra apici singoli: un apostrofo al suo interno diventa `'\''`. Fra virgolette
       doppie la shell cambia un nome con `$`, e il comando può scrivere sul file accanto:

       ```sh
       git fetch
       git --literal-pathspecs -c core.quotePath=false log --root --follow --cc --raw --abbrev=12 --oneline refs/remotes/origin/main -- <path>
       git cat-file blob <blob> | git-crypt smudge > /dev/null    # con una chiave nominata: git-crypt smudge --key-name=<nome>
       ```

       Un codice di soli zeri è un commit che ha tolto il file, e un commit senza righe sotto un merge che non l'ha cambiato:
       si saltano tutti e due.
     - **Se non se ne apre nessuna, ci si ferma: il file non si rimette e non si toglie.** Si scrive a chi custodisce le chiavi del
       repo, col nome del file e il blob che la riga del log nomina. Il testo può essere ancora recuperabile: sotto un'altra
       chiave, perché `encrypted file has been tampered with` è la stessa risposta per un file rovinato e per la chiave sbagliata,
       sotto un nome di prima, o su un altro branch. Finché `main` ha quel file così, un clone sbloccato non si aggiorna.

     La versione che si è aperta si rimette coi passi che il log stampa sotto quel comando, uno per volta e in quell'ordine, da un
     clone nuovo in cui **non** si dà `git-crypt unlock`. Il log dice anche quando fermarsi: se il file su `main` non c'è, se la
     chiave non è quella con cui la versione si è aperta, o se il comando che la legge risponde `fatal`.

     Unita quella PR, in un clone sbloccato si dà `git pull` e si rifà la modifica. Se un `git pull` di prima si era fermato, il
     file manca dal disco e risulta cancellato: si rimette con `git --literal-pathspecs restore -- <path>`, e quella cancellazione
     non si committa. Se `git pull` risponde `untracked working tree files would be overwritten`, i file che elenca li aveva già
     scritti il pull di prima: si spostano fuori dal clone e lo si ripete.

  Il testo aggiunto, se era riservato, va considerato esposto anche dopo la correzione: resta nella storia.
- **Il rosso è su `main`**, dopo un'unione o una spinta: la correzione è una PR nuova da un clone sbloccato, che rinomina il file col
  livello e lo cifra (`git mv`, poi `git add --renormalize`: aggiungerne una copia cifrata lascia lì quello in chiaro), o
  lo dichiara se non è riservato. Per del testo aggiunto in fondo a un file cifrato vale invece la voce qui sopra. Il run di quella spinta resta rosso, i successivi no.

Chiudere la PR non cancella: GitHub conserva i commit di una PR chiusa. Se il file portava una credenziale,
si cambia. Il resto lo può togliere dal forge la sua assistenza, e chi l'ha già letto l'ha letto. Non
riguarda un file entrato cifrato, salvo per chi ha una chiave che lo apre.

**Quando ha funzionato.** Il controllo della PR nuova è verde, o porta il solo avviso su `GIA' SU MAIN`, che riguarda file
di `main` e non quelli della PR. Se fra quelli c'è un file con del testo aggiunto in fondo, si ripara come qui sopra: finché `main` lo
ha così, un clone sbloccato non si aggiorna.

### `crypt-audit: il kit che il workflow ha preso è più vecchio di questo workflow`

**Causa.** Il workflow del repo è stato aggiornato, e gli strumenti che scarica no: la variabile `KB_KIT_REF` fissa una
versione del kit di prima, o `KB_KIT_REPO` punta a una copia non aggiornata. Quegli strumenti non guardano i
nomi e le aree sensibili, e il controllo esce rosso su ogni PR invece di sembrare verde.

**Rimedio.** Chi mantiene l'istanza porta la variabile a una versione che li guarda, o la toglie per prendere
sempre l'ultima, poi rilancia **tutti** i job del run, non solo quelli falliti: con un kit in `KB_KIT_REPO` gli strumenti li scarica un
job a parte, che era verde.

```sh
gh variable set KB_KIT_REF -R <org>/<repo> --body <tag, branch o commit del kit>
```

**Quando ha funzionato.** La riga `-- crypt-audit:` in fondo allo step finisce con `file guardati per nome e area) --`.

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
dal repo con la voce intera e `path` uguale al nome della cartella del worktree o del clone. Per un
clone nell'umbrella, se quel nome è libero, è più semplice rinominare la cartella col nome che la voce
dichiara.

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
in staging, stampa questa riga, poi esegue i cinque controlli e si ferma. Il commit non lo fa per
scelta, così che quello che è sporco dopo di lui sia esattamente quello che ha scritto. Ma la riga
esce **prima** dei controlli: se uno dei cinque esce 1 o 2, lo strumento stampa sotto che cosa e
esce 1, salvo un `(1, atteso: pagine non ancora in .deixis-rules)`.

**Rimedio.** Se lo strumento è uscito 0, rileggi le modifiche e committale tu, sul tuo
branch:

```sh
git diff --cached
git commit
```

Se è uscito 1, non committare: sotto la riga dei file scritti lo strumento stampa i cinque
controlli e, in coda, una riga per ogni esito 1 o 2, che nomina i controlli che l'hanno dato.
Un controllo che esce 3 non fa uscire 1 lo strumento: che cosa vuol dire, lo dice il passo 7 di
`docs/curation.md`. Se la riga dice `e PRIMA no`, quell'esito l'hanno prodotto le sue scritture, e i file,
rimasti scritti e in staging, vanno rimessi a posto; se dice `GIA' PRIMA`, c'era già, e disfare i
file potrebbe non toglierlo.

**Quando ha funzionato.** `git status --short` non stampa niente. Il giro prosegue col
passo 8 di `docs/curation.md`, che lo porta a `main`. I codici d'uscita dello strumento stanno nella sezione «Farselo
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
