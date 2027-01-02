# Onboarding su <org> — cosa fare sul tuo nodo

Questo file è tutto quello che ti serve per lavorare: vive nel repo handbook che hai
appena clonato e non ti manda a cercare istruzioni altrove. Dove cita documentazione
interna dell'org lo dichiara, e quella citazione non ti chiede niente: è provenienza, non
un compito. L'owner segue una procedura complementare (verifica della chiave, concessione
dei segreti, registro dei key holder).

<!-- kit:normativo -->
**Questo è primo impianto, e si esegue una volta.** Quando questo clone sarà da aggiornare — un
`git pull` che porta un giro nuovo, un repo comparso, un hook cambiato — la procedura è
[`clone-update.md`](clone-update.md), accanto a questo file. Vale la pena saperlo **adesso**:
`git pull` non basta, e nel momento in cui servirebbe non c'è niente che te lo dica.
<!-- /kit:normativo -->

## Che ruolo ha il tuo nodo

| Ruolo | Cosa fa | Guard |
|---|---|---|
| Primary | host git di record: da lì partono i merge su `main` | pre-push su `main`, con bypass consapevole |
| Mirror read-only | consulta e basta: solo `git pull` | rifiuta ogni scrittura |
| **Working copy (il tuo)** | scrive, ma solo sul proprio branch `u/<username>` | rifiuta `main`, lascia passare il resto |

Il tuo nodo è la terza riga: un guard read-only ti bloccherebbe anche i commit sul tuo
branch, cioè il lavoro che ti viene chiesto.

## Prerequisiti di piattaforma

Il tooling assume un ambiente POSIX. Su Windows, prima di iniziare:

- **git-crypt non ha binari ufficiali per Windows**: o lo compili, o lavori dentro WSL.
  Senza, cloni e leggi tutto il resto ma non sblocchi i file cifrati. Se il tuo ruolo
  riceve materiale cifrato, dillo subito all'owner, prima che ti conceda le chiavi.
- **Fine riga.** Dipende da chi vince fra la configurazione del tuo git e quella del
  repo, e vince il repo: dove il `.gitattributes` porta `* text=auto eol=lf`, il tuo
  `core.autocrlf` non ha effetto e non devi toccarlo.

  Il caso che morde è il repo che quella riga **non ce l'ha ancora** (istanza vecchia, repo
  non ancora allineato). Lì, con `core.autocrlf=true`, il checkout nasce in CRLF e
  disattivare il flag dopo fa risultare modificato ogni file: la verifica va fatta prima di
  clonare, non dopo. Su Windows il flag è spesso impostato a livello **system**, in
  `C:\Program Files\Git\etc\gitconfig`, quindi guardando la tua configurazione utente
  non lo vedi:

  ```sh
  git config --show-origin --get core.autocrlf     # prima di clonare
  git clone -c core.autocrlf=false <url>           # se rispondeva true
  ```

  A clone fatto, la verifica che il repo faccia la sua parte è
  `git check-attr text eol -- README.md`, che deve rispondere `text: auto` **e** `eol: lf`.
  Se `eol` è `unspecified`, quel repo non normalizza ancora: segnalalo a chi ti ha
  onboardato, e finché non è sistemato committa con `core.autocrlf=false`.
- **Symlink versionati**: alcuni repo usano un symlink (`.agents/skills`) perché gli
  agenti trovino le skill. Serve `git config core.symlinks true` e, su Windows, i
  privilegi per crearli (Developer Mode). Senza, arriva come file di testo con dentro un
  path e la skill non viene scoperta: nessun errore, semplicemente non funziona.
- **`gpg` e `git-crypt` devono esserci prima della fase 2, se il tuo ruolo riceve materiale
  cifrato**, e il tooling non li installa. Su macOS con Homebrew:
  `brew install gnupg git-crypt`. Su Debian e Ubuntu: `sudo apt install gnupg git-crypt`. Su
  Windows vale il primo punto di questa sezione: git-crypt non ha binari ufficiali, quindi o
  lo compili o lavori dentro WSL. La verifica che siano arrivati è `gpg --version` e
  `git-crypt --version`: rispondono entrambi con un numero, oppure non ci sono.

  **Se lo ricevi lo dicono due cose, e servono tutte e due.** La prima è se il repo cifra: un
  repo che cifra ha una cartella `.git-crypt/` versionata, e `git ls-files .git-crypt` dentro
  il clone risponde qualcosa (un repo cifrato con la sola chiave simmetrica quella cartella
  non ce l'ha, e allora è chi ti ha onboardato a dirtelo). La seconda è se **il tuo ruolo**
  riceve una chiave di quel repo. La chiave di default è scritta nella tabella dei ruoli di
  `access-matrix.md`: `rw` sì, `r` no. Una named key, cioè la chiave di alcuni path soltanto dentro
  un repo, in quella tabella non compare: se il tuo ruolo ne ha una lo dice la tabella «Chiavi»
  dello stesso file, anche dove la tabella dei ruoli scrive `r`. Ricevi materiale cifrato solo se
  per almeno un repo del tuo ruolo valgono entrambe, con la chiave di default o con una named key
  soltanto, ed è quella la condizione dei passi 4, 5 e 7; con la sola named key quei passi
  riguardano i path che cifra. Se nessun repo del tuo ruolo cifra,
  la cifratura non è ancora accesa, che è lo stato normale di un'istanza appena nata: quei
  passi non ti riguardano finché non cambia, e quando cambia chi ti ha onboardato te lo dice e
  li esegui allora. Il resto di questo documento vale identico nei due casi.

## Fase 1 — lettura

1. **Clona** l'handbook in `~/<path-dei-cloni-org>/` e, dentro quella cartella, i function
   repo del tuo ruolo. Il path conta: il passo 2 ci aggancia la tua identità git. Se
   preferisci clonare altrove, adatta il passo 2 di conseguenza, altrimenti la regola non
   scatta e committi con l'identità del tuo `--global` senza nessun errore visibile.

   I function repo **non sono submodule**: sono cloni indipendenti, e il `.gitignore`
   dell'handbook li esclude apposta. Vedere una cartella ignorata dentro un repo è normale
   qui; `git submodule update` non serve e non fa niente.

   **Li esclude per nome, e il nome è quello della funzione, non quello del repo.** Quindi la
   cartella si scrive nel comando, come ultimo argomento. Dalla radice dell'handbook, una riga
   per ogni function repo del tuo ruolo (`access-matrix.md`), con lo stesso forge e la stessa
   forma di URL con cui hai clonato l'handbook, e con `-c core.autocrlf=false` dopo `clone` se
   i prerequisiti di piattaforma te l'hanno fatto usare per l'handbook:

   ```sh
   git clone <url di kb-<function-1>> <function-1>
   git clone <url di kb-<function-2>> <function-2>
   ```

   Senza l'ultimo argomento git crea la cartella `kb-<function>/`, che il `.gitignore` non
   esclude: `git status` dell'handbook la mostra come `?? kb-<function>/`, e un `git add -A`
   ci mette un riferimento al tuo clone (`warning: adding embedded git repository`), che il
   commit dopo registra. Se è già successo, dalla radice dell'handbook:

   - **se l'avevi solo aggiunta**, `git restore --staged kb-<function>`. Il suggerimento che
     stampa git, `git rm --cached`, qui si rifiuta;
   - **se l'avevi committata**, `git rm --cached kb-<function>` e un commit che registra la
     rimozione. Gli altri commit restano dove sono; se stanno su `main`, non si spingono, come
     ogni commit su `main` (passo 10).

   Poi, in tutti e due i casi, `mv kb-<function> <function>`: `kb-<function>/` sparisce da
   `git status`.
2. **Identità git: mai `--global`.** La tua macchina ospita anche i tuoi repo personali, e
   un `--global` glieli firma tutti con l'identità di <org>. Si usa un include condizionato
   per path, che copre da subito anche i repo che non esistono ancora:

   ```gitconfig
   # ~/.gitconfig
   [includeIf "gitdir:~/<path-dei-cloni-org>/"]   # la barra finale è obbligatoria
       path = ~/.gitconfig-<org>
   ```
   ```gitconfig
   # ~/.gitconfig-<org>
   [user]
       name = <Nome Cognome>
       email = <la tua email dell'org>
   ```

   Verifica dentro un clone dell'org: `git config user.email` deve rispondere l'indirizzo
   di <org>, non il tuo personale.
3. **Firma dei commit**, se l'org la richiede: guardalo nell'handbook, e se non c'è
   scritto chiedilo prima di committare. Sono tre cose, e la terza è quella che nessuno
   ricorda perché non produce nessun errore.

   La regola del passo 2 (niente `--global` per l'identità) vale anche qui, e con un
   motivo in più: `gpg.format` globale cambierebbe il formato di firma di **tutti** i tuoi
   repo, inclusi quelli dove firmi in GPG. Quindi formato, chiave e attivazione stanno nel
   file incluso per path. In globale resta solo il file dei firmatari, che serve a
   verificare e non identifica nessuno.

   ```gitconfig
   # ~/.gitconfig-<org>, accanto al blocco [user] del passo 2
   [gpg]
       format = ssh
   [user]
       signingkey = ~/.ssh/<chiave>.pub
   [commit]
       gpgsign = true
   ```
   ```sh
   mkdir -p ~/.config/git      # git non la crea da sé
   git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
   printf '%s %s\n' "<la tua email dell'org>" "$(cat ~/.ssh/<chiave>.pub)" \
     >> ~/.config/git/allowed_signers
   ```
   Il file `allowed_signers` serve solo a te, per verificare: una riga per firmatario,
   `<email> <tipo-chiave> <chiave>`. Se lo lasci vuoto la verifica non gira, ed è
   esattamente la trappola descritta qui sotto.

   Poi, sul forge: registra la chiave **come signing key**, che è una voce distinta dalla
   authentication key anche quando la chiave è la stessa. E infine **associa all'account
   del forge l'indirizzo email dell'org**, quello che il passo 2 ti fa usare come
   committer: senza, la firma è valida ma il forge non sa a chi attribuirla e i commit
   restano *Unverified*. È l'unico passo senza messaggio d'errore: il commit riesce, e te
   ne accorgi solo guardando il badge su una PR. Quando lo aggiungi, il forge ricalcola da
   solo anche i commit già pushati, senza riscrivere niente.

   **Come si verifica, e come NON si verifica.** `git log --format='%G?'` non distingue
   "non firmato" da "non verificabile": senza `allowedSignersFile` configurato restituisce
   `N` o `U` anche su commit firmati, cioè può dire l'opposto del vero. La misura che
   guarda il commit invece della configurazione è:

   ```sh
   obj="$(git cat-file commit <sha>)"
   case "${obj%%$'\n\n'*}" in *gpgsig*) echo firmato ;; *) echo "NON firmato" ;; esac
   ```

   Il taglio alla prima riga vuota tiene solo l'**header**, che è dove la firma sta per
   definizione: cercarla nell'oggetto intero direbbe di sì anche per un messaggio di commit
   che la nomina. E `gpgsig` copre tutti e due i formati, ssh e GPG.

   Non `git cat-file commit <sha> | grep -q ...`: `grep -q` esce **appena trova** e chiude
   la pipe, quindi su un commit con un messaggio molto lungo `git` prende SIGPIPE ed esce
   diverso da zero. A mano non lo noti; dentro uno script con `set -o pipefail` quella forma
   dichiara **non firmato** un commit firmato.
4. **Chiave GPG**, solo se il tuo ruolo riceve materiale cifrato, secondo la condizione dei
   prerequisiti di piattaforma («Se lo ricevi lo dicono due cose»), che è la sola e qui non si
   ripete; altrimenti salta al passo 6. Se non ne hai una, generala. Deve avere una
   **sottochiave di cifratura**, o non è utilizzabile per i segreti.

   ```sh
   gpg --quick-generate-key "Nome Cognome <tua@email>" default default 2y
   ```

   `default default` non è un segnaposto: sono i due argomenti che chiedono a `gpg` il proprio
   algoritmo e il proprio uso predefiniti, ed è la forma che produce **in un colpo solo** la
   chiave principale e la sottochiave di cifratura. Chiedendo un algoritmo per nome — per
   esempio `ed25519 sign` — la sottochiave di cifratura **non nasce**, e te ne accorgi soltanto
   alla verifica qui sotto. Se preferisci scegliere gli algoritmi a mano,
   `gpg --full-generate-key` li chiede uno per uno.

   **Il comando chiede una passphrase**, ed è quella che sblocca la tua chiave privata: te la
   richiederà `git-crypt unlock` su ogni clone che tiene segreti, quindi scegline una che tu
   possa ritrovare. La richiesta ha bisogno di un terminale interattivo: senza — dentro uno
   script di setup, in una sessione che non ne ha uno — il comando muore con
   `cannot open '/dev/tty'` e la chiave non nasce. Chi genera la chiave da uno script usa la
   forma che dichiara la passphrase sulla riga di comando:

   ```sh
   gpg --batch --pinentry-mode loopback --passphrase '' \
       --quick-generate-key "Nome Cognome <tua@email>" default default 2y
   ```

   La passphrase vuota di quella riga **è una scelta, non un dettaglio di sintassi**: la chiave
   privata resta sul disco senza nessuna protezione in più, e chiunque legga quel file la usa.
   Si accetta dove il disco è già il confine; altrove, fra le due virgolette va una passphrase
   vera.

   La verifica, e deve mostrare una riga `[E]`:

   ```sh
   gpg --list-keys --with-subkey-fingerprint "tua@email"
   ```

   Il **fingerprint** è la riga di quaranta caratteri esadecimali sotto `pub`: è quello che
   mandi all'owner al passo 5, e non l'identificativo corto.

   La chiave pubblica si esporta così, e il file `.asc` che ne esce è l'artefatto che al passo 5
   viaggia su un canale, mentre il fingerprint viaggia sull'altro:

   ```sh
   gpg --armor --export <fingerprint> > chiave-pubblica.asc
   ```

5. **Manda il fingerprint all'owner su un canale diverso** da quello con cui gli mandi la
   chiave pubblica: se viaggiano insieme, la verifica non prova nulla. Vale solo se hai
   eseguito il passo 4.
6. **Leggi**: handbook di questo repo (convenzioni, repo map, profilo org, access matrix) e
   il `CLAUDE.md` dei function repo che ti competono, con le regole di `.claude/rules/` che
   ciascuno indica. Poi la sezione «Il tracker delle issue
   è il canale fra sessioni», in fondo a questo documento: dice dove ci si coordina e che a
   inizio sessione il tracker si legge filtrato su di te. È un'azione **ricorrente** e non
   la deduci da nessun altro file, quindi saltarla ha un effetto preciso: la prima issue che
   aspetta te non ti arriva.

### I file cifrati in questa fase

Finché l'owner non ha aggiunto la tua chiave, i file cifrati sono nel tuo working tree
come **blob illeggibili**. È normale, non è un clone rotto.

**Non modificarli e non committarli.** Senza chiave (o senza git-crypt installato) quello
che vedi è il contenuto cifrato: un tuo commit ci scrive dentro il blob alterato e rende
il file illeggibile per tutti, owner compreso.

**In un repo che non cifra ancora** non ci sono file cifrati, e i suffissi `.secret.` e
`.confidential.` non si usano: i pattern nel `.gitattributes` sono dichiarati ma il filtro non è configurato, quindi
un file così chiamato entrerebbe nella storia **in chiaro**. Il pre-commit del passo 8 lo
rifiuta, e il rifiuto dice come si accende la cifratura: non è un passo tuo, è di chi
detiene le chiavi, e finché non è fatto quel materiale non entra in quel repo.

## Fase 2 — scrittura

7. **Sblocca**, se ricevi materiale cifrato: quando l'owner ti ha aggiunto come key holder,
   `git pull` **non basta**.
   Serve `git-crypt unlock` nel clone, perché i file già scaricati compaiano in chiaro.
   Verifica con `ls .git/git-crypt/keys` dalla radice del clone: elenca le chiavi sbloccate,
   `default` e il nome di ogni named key, e ci devono essere tutte quelle che `access-matrix.md`
   dà al tuo ruolo per quel repo. Vale anche per una chiave che non cifra ancora nessun file. Che
   `git-crypt unlock` sia uscito senza errori non basta: esce senza errori anche quando sblocca la
   sola chiave di default e non la named key che ti spetta. Se invece esce con `encrypted file has
   been tampered with!` e `git status` mostra un file come cancellato (` D`), il blob di quel file
   non si decifra con la chiave che il `.gitattributes` gli assegna, di solito perché è ancora
   cifrato con quella di prima: non committare niente in quel clone, perché la cancellazione
   entrerebbe nel commit, e dillo a chi ti ha onboardato. Se a fermarsi così, più avanti, è un `git
   pull` su un clone che avevi già sbloccato, di solito la causa è opposta: l'owner ha ruotato la
   chiave, e il clone ha ancora quella di prima. Neanche lì si committa la cancellazione, e la
   sequenza per rientrare, la stessa su `main` e su un altro branch, è in `clone-update.md`, passo
   7, sezione «Dopo una rotazione della chiave di default». Su un clone che quel rientro l'ha già
   fatto, la causa è di solito un file cifrato con la chiave vecchia dopo la rotazione, o un file
   danneggiato. Se la riga `fatal:` del pull dice `smudge filter git-crypt-<nome> failed`, rientro
   fatto o no, il file è della named key `<nome>`, che la rotazione non tocca. Su un clone già
   rientrato, e per un file di una named key su qualunque clone, rientrato o no, che cosa fare lo
   dice la riga su `tampered` del passo 1 di `clone-update.md`.
8. **Attiva i controlli sul tuo clone.** I repo dell'org portano una cartella `hooks/`
   committata: quei file arrivano con il clone, ma **committati non vuol dire attivi**. Git
   esegue gli hook di una directory sola, e finché nessuno gliela indica su quel clone non
   gira nessuno dei cinque controlli che ci sono dentro: il **privacy guard** sul contenuto che
   stai per committare, il **rifiuto dei commit mentre una review è in corso**, nel working tree
   che il gate sta rivedendo (in quella finestra è su HEAD staccato, e un commit atterra dove
   nessun branch lo seguirà; un altro worktree dello stesso clone non è bloccato),
   il **rifiuto di un file dichiarato cifrato** (dal suffisso `.secret.` o `.confidential.`, o da
   un pattern di cartella) **su un clone dove la cifratura non è accesa**, perché entrerebbe in chiaro, e il
   **rifiuto di un commit che mette in git le impostazioni personali di Claude Code** (più sotto), e il
   **rifiuto di un documento, di un'immagine o di un altro binario aggiunto**, che va in un archivio: il messaggio dice quale.

   Nessuno strumento te lo segnala: i file ci sono, e il controllo che verifica che ci
   siano resta verde su un clone dove non gira niente.

   **E guardano solo quello che passa da questo clone.** Una modifica fatta dal sito del
   forge o dalla sua app, una scrittura via API o da un server MCP a cui hai dato il permesso
   di scrivere, un commit da un altro clone su cui questo passo non è stato fatto: nessuna
   incontra questi controlli. Una parte di loro la rifà il workflow dei controlli sul forge, su
   ogni PR e dopo ogni push su `main` (tranne quelli fatti col `GITHUB_TOKEN` di un altro workflow), ma **dopo**: segnala, e il file è già nella storia del
   branch. Dove il forge non protegge `main`, una
   scrittura così ci atterra direttamente. Quindi **si scrive da un clone su cui questo passo e il
   9 sono fatti**: questo attiva i controlli al commit, il 9 il rifiuto del push su `main`. Il sito
   e le chat servono a leggere.

   I repo portano anche un hook di **Claude Code**, `.claude/hooks/read-before-write.py`,
   registrato in `.claude/settings.json`: non ha un passo di attivazione, gira in una sessione
   che sta nella **radice** del repo, perché è stata aperta lì o ci è arrivata con `/cd`, appena
   ne accetti la fiducia, e vuole `python3` (senza, Claude Code nega la scrittura che il hook
   doveva guardare). **Una sessione che sta in una sottocartella che non sia a sua volta la
   radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, non lo ha, e scrive
   senza**: Claude Code legge `.claude/settings.json` dalla cartella in cui la sessione sta, non
   da quelle sopra. Misurato con la CLI 2.1.322: aperta in una sottocartella dell'umbrella, una
   sessione ha scritto in un function repo senza averne letto niente, e dalla radice la stessa
   scrittura è stata negata; in una sessione aperta nella radice, dopo `/cd` in una
   sottocartella la scrittura è passata, e tornata nella radice è stata negata. Che cosa fa, e
   che cos'altro non vede, lo dice `.claude/rules/nested-repo-writes.md` dell'umbrella.

   **Guarda prima cosa c'è**, perché la strada dipende da questo:

   ```sh
   ls -1 .git/hooks/ | grep -v '\.sample$'
   ```

   - **Non risponde niente**: `git config core.hooksPath hooks`, e hai finito.
   - **Risponde qualcosa**: **non impostare `core.hooksPath`.** Quel comando non aggiunge
     una directory, la **sostituisce**: da quel momento git smette di guardare in
     `.git/hooks/` per intero, e ciò che hai appena elencato resta lì, eseguibile, senza che
     lo chiami più nessuno. Nessun file sovrascritto, nessun errore, nessun segnale. Invece:
     se lo slot `pre-commit` lì dentro è libero, copiaci `hooks/pre-commit` del repo; se è
     occupato, aggiungi al file che c'è le righe

     ```sh
     [ -f hooks/kit-precommit.sh ] && [ -s hooks/kit-precommit.sh ] || {
       echo "commit rifiutato: hooks/kit-precommit.sh manca, e' vuoto o non e' un file" >&2; exit 1
     }
     rc=0
     bash hooks/kit-precommit.sh || rc=$?
     [ "$rc" -le 1 ] || echo "commit rifiutato: i controlli del kit sono usciti $rc, fuori dal loro contratto (0 si, 1 no): prova 'bash -n hooks/kit-precommit.sh'" >&2
     [ "$rc" -eq 0 ] || exit 1
     ```

     Poi lo slot `prepare-commit-msg` della stessa cartella: git non lancia `pre-commit` per il commit di
     `git rebase --continue`, e lo lancia quel file. Se è libero, copiaci `hooks/prepare-commit-msg` del repo; se è
     occupato, aggiungi al file che c'è, prima del resto, le righe

     ```sh
     case "${GIT_REFLOG_ACTION:-}" in *"(continue)")
       kit_pre="$(git rev-parse --git-path hooks/pre-commit)"; kit_prima="$(git write-tree)"
       [ ! -x "$kit_pre" ] || "$kit_pre" || exit 1
       [ "$(git write-tree)" = "$kit_prima" ] || { echo "Il pre-commit ha cambiato lo staging: rilancia il rebase --continue" >&2; exit 1; } ;;
     esac
     ```

     Lo stesso per lo slot `pre-merge-commit`, che lancia `pre-commit` in un `git merge` senza conflitti, dove git non lo
     fa: se è libero, copiaci `hooks/pre-merge-commit` del repo; se è occupato, le righe da aggiungere prima del resto le
     riporta l'intestazione di quel file.

     Sono righe di shell: se quel file è in un altro linguaggio, dagli un altro nome nella stessa cartella e al suo
     posto metti uno script di shell con le righe e poi `exec "$(dirname "$0")/<il tuo file>" "$@"`.

     Nelle prime righe il nome è relativo alla root del repo apposta: git esegue gli hook da lì, quindi quelle
     righe valgono da tutti e due i posti in cui lo slot può vivere.

     **Non è prudenza, e sono due cose distinte.** La guardia: `bash` su un file **vuoto** esce
     0, quindi con una copia vuota di `kit-precommit.sh` il `|| exit 1` non scatterebbe e non
     girerebbe nessun controllo, senza una riga a schermo — ed è la forma più comune di copia
     fallita (un `cp` interrotto, un `>` che tronca). `[ -s ]` da solo non basta, perché è vero
     su una **directory**. La lettura del codice: il contratto di quel file è «0 si può
     committare, 1 no», e un codice diverso (2 è l'errore di sintassi di `bash`, cioè una copia
     troncata) non vuol dire «ha rifiutato lui».

     `rc=0` prima e `|| rc=$?` dopo non sono un vezzo: se il tuo hook gira sotto `set -e`, un
     comando che esce non-zero fa uscire la shell **prima** della riga dopo, quindi la diagnosi
     non si vedrebbe mai e resterebbe a schermo la sola riga di `bash`. La forma con `||` regge
     in tutti e due gli ambienti.

     Sono le stesse due cose che `hooks/pre-commit` del repo fa: se lo slot è tuo, le devi avere
     qui, altrimenti valgono per una sola delle due strade.

   <!-- kit:normativo -->
   **Il regime del guard e ciò che questo repo contiene per costruzione si dichiarano in
   `.kit-tier`, alla radice del repo, e sono committati.** Non è un file per-clone: se lo
   fosse andrebbe rifatto da ogni persona su ogni clone, nessuno strumento potrebbe
   segnalarne l'assenza altrove, e due cloni dello stesso repo si comporterebbero
   diversamente senza che niente lo dica. Quindi si scrive una volta, e da lì in poi vale
   per tutti — **e per questo, se lo scrivi o lo cambi, la riga la concordi con chi ti ha
   onboardato invece di deciderla da solo**: stai cambiando cosa gira sul clone di tutti.

   Due chiavi. **Guarda prima se il file c'è**, con `cat .kit-tier` dalla radice del repo: un
   repo costruito dallo strumento di istanziazione del kit lo porta dal primo commit, di norma
   con `tier: private`, ed è quello il regime che gira già sul tuo clone. **Un repo senza il
   file**, nato prima di quello strumento o costruito a mano, sta nel regime pubblico, cioè il
   comportamento di sempre. Se lo scrivi o lo cambi, la riga `tier:` **ci deve essere**: un
   file di soli `allow:` viene rifiutato, e da quel momento non passa nessun commit finché
   non la aggiungi. `allow:` invece è facoltativa e ripetibile.

   ```
   tier: private
   ```

   Un repo il cui contenuto **è** materiale di lavoro su persone dichiara `private`: al
   commit i detector di dati personali (`email`, `ipv4`) non girano più. Il motivo non è
   che siano tarati male: guardando la forma non si distingue «un dato personale che non
   dovrebbe stare qui» da «un dato personale che ci sta per lavoro», e in un repo del
   secondo tipo quel rifiuto è rumore quasi puro. Quello che resta al commit — e non lo
   sposta nessun tier — sono le chiavi private con l'intestazione `BEGIN … PRIVATE KEY`, e la
   denylist per-clone se su questo clone ne hai una. **Una password, un token o una chiave API al commit
   non li riconosce nessun controllo**, con qualunque tier, e il messaggio può dire `clean`. Il controllo sul forge trova un
   token o una chiave con una forma nota quando è già lì, e allora va cambiato; una password in una frase non la trova. Non si
   scrivono mai in una nota in chiaro: dove vanno lo dice «Dove va una credenziale» di `access-matrix.md`.
   **La perdita va detta**: da quel momento un indirizzo estraneo finito per sbaglio in
   questi repo al commit non lo vede più nessuno.

   ```
   tier: public
   allow: @dominio.dell-org.esempio
   ```

   Un repo che resta pubblico ma contiene per costruzione qualcosa che i detector
   segnalano lo **dichiara** invece di aggirarlo. È il caso della tabella dei key holder
   dell'access matrix, che porta indirizzi del dominio dell'org: senza la dichiarazione il
   primo commit che tocca quelle righe viene rifiutato, e l'unica uscita che il messaggio
   nomina (`--no-verify`) diventerebbe l'abitudine, cioè il modo in cui un guard smette di
   proteggere restando installato.

   Una riga `allow:` per valore, e il valore è **letterale**: si scrive come compare nel
   file, senza `\.` e senza nient'altro che assomigli a una regex. Se ci finisce un carattere
   che un indirizzo non può contenere, il guard rifiuta invece di lasciarti una riga che non
   fa niente.

   L'ancoraggio lo mette lo strumento, e la regola è una frase: **un valore dichiarato esenta
   un indirizzo o un IP che finisce con quel valore, e davanti al valore ci può stare solo la
   parte locale di un indirizzo**. Quindi un dominio dichiarato non esenta un dominio più
   lungo che comincia allo stesso modo, né un secondo indirizzo attaccato al primo. «Finisce»
   è dell'indirizzo e non della riga: un indirizzo e un IP terminano sempre con una lettera o
   una cifra, quindi la punteggiatura che li segue non ne fa parte, e un indirizzo dichiarato
   a fine frase resta esente.
   **Estende** l'allow dei detector che ne hanno già uno, non lo sostituisce: gli indirizzi di
   ogni altro dominio restano bloccati, e le chiavi private in chiaro non sono esentabili in
   nessun caso. In un file che git-crypt cifra possono starci, senza dichiarare niente.

   Il dominio da scriverci te lo dice chi ti ha onboardato. Righe vuote e commenti su riga
   propria sono ammessi; un `#` dopo un valore fa parte del valore. Tutto ciò che il guard
   non riesce a risolvere **rifiuta** il commit invece di ricadere sul regime pubblico,
   perché ricadere ti lascerebbe convinto di aver dichiarato l'altro.
   <!-- /kit:normativo -->

   **Su questo clone una sessione di Claude Code carica anche file direttivi che non sono
   dell'org.** Claude Code carica le istruzioni di ogni cartella che contiene quella da cui la
   sessione parte, e risale il path reale: il `CLAUDE.md`, il `CLAUDE.local.md`, il `CLAUDE.md`
   dentro `.claude/` e le regole sotto `.claude/rules/`, queste ultime anche più tardi, quando
   la sessione legge un file che la loro intestazione `paths:` nomina. Se hai clonato l'umbrella
   dentro un tuo albero che ne porta qualcuno, ogni sessione aperta qui lo riceve. Può
   contraddire le regole di questi repo, e da dentro la sessione non si distingue da una di loro;
   e occupa contesto in ogni sessione. Si trovano dalla radice dell'umbrella, e il ciclo va bene
   in `sh`, `bash` e `zsh`:

   ```sh
   c=$(cd "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" 2>/dev/null && pwd -P)
   d=$(pwd -P)
   while [ "$d" != / ]; do
     d=$(dirname "$d")
     for f in "${d%/}/CLAUDE.md" "${d%/}/CLAUDE.local.md"; do
       if [ -f "$f" ]; then printf '%s\n' "$f"; fi
     done
     if [ "$(cd "${d%/}/.claude" 2>/dev/null && pwd -P)" != "$c" ]; then
       if [ -f "${d%/}/.claude/CLAUDE.md" ]; then printf '%s\n' "${d%/}/.claude/CLAUDE.md"; fi
       if [ -d "${d%/}/.claude/rules" ]; then find "${d%/}/.claude/rules" -type f -name '*.md'; fi
     fi
   done
   ```

   La cartella di configurazione di Claude Code, `~/.claude/` o quella che indica
   `CLAUDE_CONFIG_DIR` se l'hai impostata, il ciclo la salta apposta: sono le tue istruzioni
   personali, e restano. Con `CLAUDE_CONFIG_DIR` impostata, invece, `~/.claude/` è una cartella
   come le altre, Claude Code la carica come istruzioni di progetto, e il ciclo la stampa. Il ciclo
   non segue i symlink sotto `.claude/rules/`, e non è una svista: da una cartella sopra, una
   regola che è un symlink, o che sta in una cartella di regole che è un symlink, Claude Code non
   la carica (misurato con la CLI 2.1.322); e una riga `find: ... Permission denied` nomina una
   cartella che non si apre, che Claude Code, col tuo stesso utente, non apre nemmeno lui, e da cui
   non carica niente. Se il ciclo non stampa niente non c'è niente da escludere, e questa parte è
   finita. Altrimenti quei path vanno in `.claude/settings.local.json` **dell'umbrella e di ogni
   function repo**, sotto la chiave `claudeMdExcludes`: l'impostazione vale solo per le sessioni
   aperte da quel clone, e una sessione aperta in un function repo senza la sua li riceve tutti. La
   lista è la stessa per tutti, quella stampata dalla radice dell'umbrella: rifatto da dentro un
   function repo, il ciclo stamperebbe anche il `CLAUDE.md` dell'umbrella, che invece deve entrare,
   perché è da lì che le regole comuni arrivano nei function repo.

   ```json
   { "claudeMdExcludes": ["/home/<tu>/note/CLAUDE.md", "/home/<tu>/note/CLAUDE.local.md"] }
   ```

   Nel JSON una barra rovescia di un path si scrive doppia: `a\b` diventa `"a\\b"`.

   Se il file c'è già, aggiungi la chiave a quelle che porta invece di sostituirlo, e se porta già
   `claudeMdExcludes` aggiungi i path alla sua lista. Il file è del tuo nodo e non va committato,
   e il `.gitignore` di questi repo lo ignora, con la riga che Claude Code scrive nel tuo ignore
   globale la prima volta che scrive lui quel file, e che manca finché il file l'hai solo creato
   a mano. Dalla radice di ciascun clone:

   ```sh
   git check-ignore -v --no-index .claude/settings.local.json
   ```

   La riga che stampa deve cominciare con `.gitignore:`, e il pattern dopo il numero di riga non
   deve cominciare con `!`: con `-v` git stampa anche una riga che il file lo riprende, ed esce 0 lo
   stesso, e quella riga va tolta dal `.gitignore` con un commit sul tuo branch. Se non stampa
   niente, o nomina un altro file, il `.gitignore` di quel repo è più vecchio di questa pagina: lo
   strumento di confronto col kit, `template-check`, lanciato come dice `clone-update.md`, lo
   segnala, e le righe che segnala, `**/.claude/settings.local.json` e `.claude/worktrees/`, vanno
   aggiunte con un commit sul tuo branch. Senza, il file da non tracciato sporca il clone, e il
   review gate non parte, salvo che un ignore del tuo nodo lo copra già: è il caso in cui la riga
   nomina un altro file, e lì il commit serve ai colleghi.

   **Se il file è già versionato**, cioè `git ls-files .claude/settings.local.json` risponde il
   path, qualcuno l'ha committato, e il `.gitignore` non vale per lui: ogni tua modifica lo mostra
   come cambiato. Si toglie dall'indice, e chi lo fa ne tiene prima una copia in `.local/`, che
   questi repo ignorano. Il `cp` qui sotto sovrascrive una copia che ci fosse già in `.local/`: se
   c'è, guardala e spostala prima. Dalla radice del clone,
   e poi un commit sul tuo branch:

   ```sh
   mkdir -p .local
   cp .claude/settings.local.json .local/settings.local.json
   git rm --cached .claude/settings.local.json
   ```

   Il file resta sul tuo disco. **Sul tuo, non su quello degli altri**: quando quel commit arriva in
   un altro clone, per git è una cancellazione. Chi non aveva toccato il file lo perde al pull; chi
   l'aveva modificato, cioè chi ha già eseguito questo passo, si vede rifiutare il pull con `Your
   local changes to the following files would be overwritten by merge`, o con `cannot pull with
   rebase: You have unstaged changes` se ha `pull.rebase` a `true`. Quindi avvisa chi ha un clone di
   quel repo prima che il commit arrivi su `main`: ciascuno, prima del pull che lo porta, sposta il
   file in `.local/` e dopo ne rimette una copia, dalla radice del clone e dal branch su cui lavora,
   `main` o un suo `u/<nome>`: il pull prende `main` dal remoto in tutti e due i casi. Il passo 1 di
   `clone-update.md` il pull che porterebbe questa cancellazione non lo fa, e manda qui. **Se in
   `.local/` c'è già `settings.local.json`**, perché il gesto l'hai fatto prima da un altro branch,
   il `mv` qui sotto la sovrascrive con il file sul disco, che dopo un `git switch` può essere la
   copia versionata: spostala prima, con
   `mv .local/settings.local.json .local/settings.local.json.prima`, e dopo il gesto confrontala con
   `diff .local/settings.local.json.prima .claude/settings.local.json`. Se la tua è quella di prima,
   la rimette `cp .local/settings.local.json.prima .claude/settings.local.json`. Fatto il confronto, la
   copia `.prima` non serve più, e si toglie. Se la copia `.prima` c'è già prima di cominciare, viene
   da un giro interrotto e può essere l'unica che hai: quel `mv` la sovrascriverebbe, quindi prima
   guardale tutte e due e tieni da parte, con un altro nome, quella che vuoi.

   ```sh
   mkdir -p .local
   mv .claude/settings.local.json .local/settings.local.json
   git pull --no-rebase --ff --no-edit origin main
   mkdir -p .claude
   cp .local/settings.local.json .claude/settings.local.json
   ```

   **La verifica**, dalla stessa cartella. Il blocco non dice se il pull è riuscito, se non con le
   righe che il pull stesso stampa, e nessuno dei due comandi qui sotto deve rispondere niente:

   ```sh
   git ls-files .claude/settings.local.json
   git rev-parse -q --verify MERGE_HEAD
   ```

   - **Se il secondo risponde**, il merge è ancora aperto, e il gesto non è finito: senza una
     conclusione, il merge si chiude da solo dentro il tuo prossimo commit, insieme a quello che ci
     metti. I file su cui si è fermato li elenca
     `git diff --name-only --diff-filter=U`. Se c'è `.claude/settings.local.json`, sul tuo branch
     avevi committato una modifica al file, e quel conflitto si chiude togliendolo dall'indice,
     con `git rm --cached .claude/settings.local.json`, che lo lascia sul disco. **Non con
     `git add`**, che `git status` propone insieme a `git rm` e che terrebbe il file versionato sul tuo
     branch: dove gli hook sono attivi il commit si ferma e lo dice, altrove passa. Se c'è una `.gpg` sotto `.git-crypt/keys/default/`, di
     solito il gesto l'hai fatto dal rientro dopo una rotazione della chiave di default (passo 7 di
     `clone-update.md`), e il tuo branch porta la `.gpg` di una persona scritta prima della
     rotazione: **nemmeno lei si chiude con `git add`**, che terrebbe quella del branch, cioè la
     chiave vecchia; e `git merge --abort`, che `clone-update.md` dà per gli altri conflitti su una
     `.gpg`, qui può rifiutare, per la copia del settings che il gesto ha appena rimesso, o riuscire e
     sostituirla con quella versionata sul branch. Si prende quella del commit che il pull sta
     portando, `MERGE_HEAD`, cioè del `main` del remoto, o del branch che hai scritto nel pull al
     posto di `main`, dalla radice del clone, per le sole `.gpg` della chiave di default in conflitto,
     e solo se quel commit contiene la rotazione. Prima, la variabile `ROTAZIONE` deve contenere lo
     sha che l'owner ti ha comunicato col secondo messaggio, come per la verifica del passo 7 di
     `clone-update.md`: `ROTAZIONE=<sha>`.

     ```sh
     { git merge-base --is-ancestor "${ROTAZIONE-}" MERGE_HEAD ||
       { echo "FERMO: ROTAZIONE non è un commit che questo pull porta"; false; }; } &&
       git diff -z --name-only --diff-filter=U -- ':(top,glob).git-crypt/keys/default/**/*.gpg' |
       xargs -0 git restore --source=MERGE_HEAD --staged --worktree --
     ```

     Se stampa `FERMO`, e `ROTAZIONE` è lo sha del secondo messaggio, il conflitto su quella `.gpg`
     non viene dal rientro dopo la rotazione: per esempio la rotazione sta sul tuo branch e non
     ancora nel commit che il pull porta, e lì la `.gpg` giusta è la tua. Il comando non sceglie
     quale tenere: esci come per un file della chiave di default che il tuo branch ha cambiato, qui
     sotto, e lo dici
     all'owner.

     Lanciato da una sottocartella esce con `did not match any file(s) known to git` e non tocca
     niente: lo rilanci dalla radice del clone. Se esce con `is unmerged`, una delle `.gpg` in
     conflitto quel commit non l'ha più, perché il
     branch l'ha cambiata e la rotazione l'ha tolta: la togli con `git rm <file>`, e se
     `git diff --name-only --diff-filter=U` elenca ancora una `.gpg` sotto `.git-crypt/keys/default/`
     rilanci il comando: senza niente
     da prendere, a seconda della versione di `xargs`, esce con un errore o non fa niente. Su
     un **file della chiave di default** che il tuo branch ha cancellato il conflitto è
     `CONFLICT (modify/delete)`,
     e si chiude come nel passo 7 di `clone-update.md`, con `git rm <file>`. Su uno che il tuo branch
     ha cambiato, invece, dopo una rotazione è il caso senza rimedio misurato di quel passo.
     Rimetti la copia del settings dov'era, con
     `mv .claude/settings.local.json .local/settings.local.json`, esci con `git merge --abort`, che
     in `.claude/` rimette la copia versionata sul branch, e dopo riprendi la tua con
     `cp .local/settings.local.json .claude/settings.local.json`. Su quel branch non sblocchi, e lo
     dici all'owner.

     Gli altri file si sistemano come `git status` spiega. Poi `git commit --no-edit` conclude il
     merge, e la verifica si rifà; dopo una rotazione si torna poi alla catena del rientro, che
     confronta le altre `.gpg` del branch.
   - **Se risponde solo il primo**, il pull non ha portato la cancellazione, e il tuo file è ancora
     versionato. Le ragioni sono tre, e si distinguono in quest'ordine:
     - il pull ha stampato una riga che comincia con `error:` o `fatal:`: il clone è com'era prima
       del gesto, e il gesto si ripete dopo averne tolto la causa. Se la causa è un altro file che
       hai modificato, mettilo da parte da solo, con `git stash push -- <file>`: un `git stash`
       intero prenderebbe anche il tuo settings locale, e il gesto ripetuto metterebbe in `.local/`
       la copia versionata al posto della tua;
     - `git ls-tree --name-only refs/remotes/origin/main -- .claude/settings.local.json` risponde il path: su
       `main` nel remoto il file c'è ancora, cioè il gesto l'hai eseguito prima che arrivasse il
       commit che lo toglie, e il pull ha risposto `Already up to date.` o ha portato soltanto
       altri commit. Il gesto si ripete quando quel commit è su `main`. Se il gesto l'hai fatto col
       pull di un altro branch, come il passo 1 di `clone-update.md` dice quando la cancellazione
       arriva da lì, il comando e la condizione valgono per quel branch, e nel comando si scrive il
       suo nome, `u/<nome>`, dove c'è `main`;
     - non risponde niente: la cancellazione il tuo branch la contiene già, e il file l'ha rimesso
       nell'indice un merge concluso con `git add`, di questo gesto o di uno precedente (rieseguito,
       il pull risponde `Already up to date.` o porta altri commit, e il file resta versionato). Lo
       togli tu come chi l'ha tolto per primo, col blocco che lo toglie dall'indice, il primo di
       questo paragrafo, e un commit sul tuo branch.

   Il pull non tocca `.local/`. `--no-rebase --ff` fissa come il pull concilia, qualunque cosa
   dicano `pull.rebase`, `pull.ff` e `merge.ff` nella tua configurazione di git: un fast-forward
   dove si può, cioè su `main` finché nessuno ci committa, come queste regole chiedono, e un merge
   dove il branch ha commit propri. Senza, con `pull.rebase` impostato il pull rifiuta la
   cancellazione che il `mv` lascia, senza nessuna impostazione un branch con commit propri si vede
   chiedere come conciliare, e con `merge.ff=only` si rifiuta di fare il merge: sono i casi che la
   verifica prende. `--no-edit` c'è per quel merge: da un terminale il pull aprirebbe l'editor per
   il messaggio, e chi lo chiude col messaggio vuoto, o con un editor che esce con un errore, lascia
   il merge aperto.

   La copia in `.local/` serve **finché esiste un branch locale che il file lo traccia ancora**, e
   li elenca questo ciclo, dalla stessa cartella e in `sh`, `bash` o `zsh`:

   ```sh
   git for-each-ref --format='%(refname)' refs/heads | while IFS= read -r b; do
     if git cat-file -e "${b}:.claude/settings.local.json" 2>/dev/null; then printf '%s\n' "${b#refs/heads/}"; fi
   done
   ```

   Un `git switch` su uno di quei branch riscrive il file con la copia versionata, senza avvisare,
   e il ritorno lo cancella. Se il ciclo stampa `main`, è il tuo `main` locale: il gesto fatto da
   `u/<nome>` lo lascia indietro, e chi il file l'ha tolto lo ha indietro finché il suo commit non
   arriva su `main` nel remoto. Da lì in poi, dal tuo branch, lo porta avanti senza passarci sopra
   `git fetch origin main:main`, e rifatto il ciclo `main` non c'è più. Se lo rifiuta con
   `non-fast-forward`, il tuo `main` ha commit suoi, e vale quello che segue per gli altri branch.
   Se lo rifiuta con `refusing to fetch into branch`, `main` è aperto in un altro worktree, che ha
   una copia sua del file: il gesto si esegue anche là, dalla sua cartella, ed è il suo pull a
   portare avanti `main`. Prima di passare su uno degli altri branch rinfresca la copia, con
   `cp .claude/settings.local.json .local/settings.local.json`, e dopo il ritorno la rimettono gli
   ultimi due comandi del gesto. Senza quel `cp`, rimetterebbero la copia di prima del gesto, e
   quello che hai cambiato dopo, per esempio le esclusioni che questo stesso passo fa aggiungere,
   sarebbe perso. Lo stash non è un branch e il ciclo non lo guarda: se prima del gesto avevi messo
   da parte una modifica al file con `git stash`, `git stash pop` riscrive il file col contenuto
   dello stash e lo rimette nell'indice in conflitto, con una riga `CONFLICT (modify/delete)` che non
   dice che il contenuto di dopo il gesto è stato sovrascritto. Si chiude con
   `git rm --cached .claude/settings.local.json`, e lo stash resta finché non lo togli con
   `git stash drop`; se il contenuto che vuoi è quello di dopo il gesto, rinfresca la copia in
   `.local/` prima del `pop` e rimettila dopo con gli ultimi due comandi del gesto. **Il gesto, una volta
   che la verifica è passata, non si riesegue così com'è**: rieseguito dopo un `git switch` su un
   branch vecchio, il `mv` metterebbe in `.local/` la copia versionata al posto della tua. Se te lo
   chiede il passo 1 di `clone-update.md`, vale quello che questo paragrafo dice, prima del gesto,
   per una copia che c'è già in `.local/`. Il gesto vale
   anche per chi aveva nascosto le proprie modifiche con `git update-index --skip-worktree` o
   `--assume-unchanged`, e per loro va eseguito **prima di qualunque pull**: senza, il pull viene
   rifiutato, ma con `--assume-unchanged` un pull che fa un merge vero, cioè su un branch con commit
   propri, il file l'ha già sovrascritto con la copia versionata quando lo rifiuta, e il tuo
   contenuto la storia non ce l'ha. Chi il pull l'ha già fatto e ha perso il file, non avendolo
   toccato, aveva la copia versionata, e la riprende dalla storia:

   ```sh
   c=$(git log -1 --format=%H --diff-filter=D -- .claude/settings.local.json)
   mkdir -p .claude
   if [ -n "$c" ] && [ ! -e .claude/settings.local.json ]; then git show "${c}^:.claude/settings.local.json" > .claude/settings.local.json; fi
   ```

   La condizione c'è perché il comando non tocchi niente dove non serve: se il file c'è già, o la
   storia del clone non ha il commit che l'ha tolto, il file non viene scritto.

   **La verifica, e deve poter dire di no**: dalla radice di ciascun clone, `claude -p "/context"`
   stampa la tabella `Memory Files` con i path di ciò che la sessione carica. Nessuno dei path
   esclusi deve comparire, e il `CLAUDE.md` dell'umbrella sì; le righe di tipo `User` sono le tue
   istruzioni personali. Un path scritto male non dà nessun errore, e il file resta in tabella: è
   l'unico modo in cui te ne accorgi. **Il caso che la verifica non vede**: una regola con
   `paths:` non è in tabella all'avvio né con l'esclusione né senza, perché entra solo su innesco.
   Per quelle, controlla che il path nella lista sia uguale, carattere per carattere, a quello che
   il ciclo ha stampato.

   Questo passo va **prima** del prossimo, e non è un dettaglio d'ordine: vedi lì perché.
9. **Guard su `main`**: installa il pre-push che rifiuta `main` sui tuoi cloni (te lo
   fornisce l'owner; se hai già il plugin di Claude Code del passo 11, è
   `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit/scripts/install-main-guard`).
   Serve a proteggerti da un push distratto, non a impedirti di lavorare.

   **Vuole il path del repo come argomento, sempre**, anche quando sei già dentro quel repo:

   ```sh
   INSTALLER=~/percorso/dell/installer   # quello che ti ha dato l'owner, o quello del plugin

   bash "$INSTALLER" .                   # il clone in cui ti trovi adesso
   bash "$INSTALLER" ~/percorso/repo-a ~/percorso/repo-b   # o più cloni in un colpo
   ```

   Lanciarlo **senza path non è la forma comoda**: è un errore, e risponde con tre righe che
   dicono cosa manca, uscendo diverso da zero. Se il tuo installer in quel caso stampa il
   **blocco di verifica** — quello lungo, che comincia con `ATTENZIONE` — e esce 0, è una copia
   indietro: fattela arrivare di nuovo da chi te l'ha data, o, se è quella del plugin,
   aggiornalo con `claude plugin update kb@kb-kit`, perché quel blocco si legge come una
   conferma su un clone dove il guard non c'è.

   Il guard vive negli hook del clone, quindi **non si propaga**: va reinstallato su ogni
   clone nuovo, di ogni repo. È la metà che ci si dimentica.

   **Se hai impostato `core.hooksPath` al passo 8, fallo dopo averlo impostato**, e se lo
   imposti in seguito **rilancia l'installer**. Il guard risolve da sé la directory che git
   guarda davvero, quindi installato prima finirebbe in `.git/hooks/`, e `hooksPath` lo
   accecherebbe subito dopo: la verifica qui sotto ti direbbe che non c'è, il che è vero, ma
   dopo che te l'avevano detto verde. Nel caso l'ordine sia già andato storto, **rimuovi il
   `pre-push` rimasto in `.git/hooks/`**: fra sei mesi si legge come un guard installato.

   **Git tiene un solo hook per evento.** Se su quel clone lo slot `pre-push` è già
   occupato, l'installer si ferma e lo dice (`rifiutato:`) invece di scrivergli sopra.

   `rifiutato:` significa **«non è questo guard»**, non «è di un altro strumento»:
   l'installer riconosce il proprio marcatore e nient'altro, e non prova a indovinare cosa
   ci sia in quello slot. I due casi che ci si possono trovare vogliono azioni **opposte**,
   e a scegliere è chi sa cosa c'è lì dentro:

   - **quell'hook protegge altro**: uniscili a mano, perché sovrascriverlo cancellerebbe
     l'altra protezione senza che nessuno dei due installer se ne accorga;
   - **è una variante di questo stesso guard**, per esempio uno che ti eri scritto tu prima
     di ricevere quello dell'org: sostituiscilo con `--force`, perché unirlo ti lascerebbe
     due volte la stessa protezione.

   Rilanciare l'installer su un clone già protetto è invece innocuo, e risponde
   `invariato:` se il guard è aggiornato o `aggiornato:` se la tua copia era indietro: è
   così che si sa non solo *se* c'è, ma se è la versione giusta.

   Verificalo, perché installare senza verificare non è installare. Questo comando
   conclude da qualunque branch e non può spingere niente, perché non parla col remote:
   passa all'hook la riga che gli passerebbe `git push`, nella directory hook che git usa
   davvero.

   ```sh
   printf 'refs/heads/probe %s refs/heads/main %s\n' "$(git rev-parse HEAD)" "$(git rev-parse HEAD)" \
     | REVIEW_GATE_OK= "$(git rev-parse --git-path hooks)/pre-push" origin "$(git remote get-url origin)"
   ```
   Deve stampare **per intero** la frase `blocked: push senza review-gate`, e uscire 1. È
   una *frase discriminante*, non la riga intera: la riga prosegue con ` su
   refs/heads/main.` e finisce lì. Il messaggio no: continua su altre due righe, con l'invito
   a usare il review-gate e con il modo di scavalcarlo di proposito. La frase si ferma dove
   finisce ciò che non ha motivo di cambiare, ed è per questo che ci si può appoggiare: il
   nome del branch resta fuori perché dipende dall'istanza, e la coda pure perché nomina uno
   strumento e un flag, cioè la parte che una revisione del guard cambierebbe per prima.
   Il solo prefisso `blocked:` non basta: lo slot `pre-push` è uno, e l'hook di
   un altro strumento può cominciare allo stesso modo e uscire 1 allo stesso modo. È già
   successo con un guard che rifiuta i commit su un mirror di sola lettura: stesso
   prefisso, stesso exit code, guard di `main` assente e verifica verde. Se il guard non
   c'è affatto, la shell risponde `No such file or directory` sul path che git guarda
   davvero: è quello l'esito da leggere.

   Il push di prova (`git push --dry-run origin HEAD:main`) è più fedele, ma conclude solo
   se git ha davvero un aggiornamento **fast-forward** da proporre, e tre stati danno un
   falso verde. Da `main` allineato a origin: nessun ref da aggiornare, git risponde
   `Everything up-to-date` e l'hook non viene raggiunto. Da un **branch che non integra
   `main`** (lo stato normale dopo che `main` è avanzato): git rifiuta il ref come
   non-fast-forward prima di interpellare il guard, l'hook parte con stdin vuoto ed esce 0
   in silenzio, e l'`exit 1` che leggi è di git, identico a guard mai installato. E con
   `REVIEW_GATE_OK=1` nell'ambiente, che il guard rispetta per definizione.

   **In uno script** il criterio non è una frase da tradurre, è questo blocco. Nessun exit
   code partecipa al giudizio: si guarda solo il testo che la sonda ha prodotto.

   ```sh
   out="$(printf 'refs/heads/probe %s refs/heads/main %s\n' "$(git rev-parse HEAD)" "$(git rev-parse HEAD)" \
     | REVIEW_GATE_OK= "$(git rev-parse --git-path hooks)/pre-push" origin "$(git remote get-url origin)" 2>&1 || true)"
   case "$out" in
     *'blocked: push senza review-gate'*) ;;           # protetto: prosegui
     *) printf 'guard di main assente su questo clone. La sonda ha risposto:\n%s\n' \
          "$out" >&2; exit 1 ;;
   esac
   ```

   Le tre parti che sembrano ornamentali e non lo sono.

   - **`2>&1`**: il guard scrive quella frase su **stderr**, quindi senza redirezione `out`
     resta vuoto e il criterio conclude «guard assente» su un clone dove il guard c'è ed è
     la versione giusta. A mano non lo vedi, perché stderr esce comunque a video: morde
     solo dove la regola è scritta per essere usata, cioè in uno script.
   - **`|| true`**: con `set -e` un assegnamento eredita lo stato del comando, e la sonda
     esce 1 proprio quando il guard funziona. Senza, lo script muore invece di misurare.
   - **`case` invece di una pipeline in `grep`**: con `set -o pipefail` lo stato della
     pipeline non è quello dell'ultimo comando, ma quello dell'**ultimo uscito diverso da
     zero**. Qui il guard che blocca esce 1 e `grep` esce 0, quindi la pipeline risponde 1,
     cioè «guard assente» sul clone protetto. Se automatizzi dentro questi repo `pipefail`
     ce l'hai quasi certamente, perché è l'idioma degli hook che ti sono stati consegnati.

     La regola è *l'ultimo che fallisce*, non il primo: `(exit 3) | (exit 4)` risponde `4`,
     `(exit 3) | (exit 0)` risponde `3`. Qui non cambia la conclusione, perché a fallire è
     solo il guard, ma se la applichi altrove è quella che conta.

   Il filo comune: un exit code non distingue «ha bloccato» da «non è stato interpellato»,
   quindi il criterio non ne legge nessuno. E si cerca la frase **per intero**, perché il
   solo prefisso non distingue questo guard dal `pre-push` di un altro strumento.
10. **Branch**: lavora su `u/<tuo-github-username>`, identico su ogni repo dell'org. Mai
    commit diretti su `main`. Una PR per sessione di lavoro: piccole, così i conflitti sono
    rari e la review resta leggibile.
11. **Strumenti**: le skill "engine" si installano per-utente sul tuo nodo (mai copiate
    dentro i repo dell'org); la skill `<org>-<function>-ops` dentro un function repo è
    invece l'indice delle app di quella funzione ed è il primo file da leggere per sapere
    come si parla a un servizio.

    Le skill engine (istanziazione, aggiornamento, triage, cura, ingest, accessi ai file riservati) arrivano dal
    kit, che non viaggia con questi repo. **Se lavori con Claude Code la strada è il suo plugin**: due
    comandi da un terminale, con la sorgente che ti dà chi ti ha onboardato, perché questi
    repo non la possono nominare. `kb@kb-kit` invece è scritto: è il nome del plugin e della sua
    marketplace, che il secondo comando chiede, e anche se `kb-kit` è pure il nome del repository
    non dice dove sta né chi te lo dà:

    ```sh
    claude plugin marketplace add <sorgente che ti dà chi ti ha onboardato>
    claude plugin install kb@kb-kit
    ```

    Il repository di distribuzione del kit è pubblico e non chiede nessuna credenziale. Se la
    sorgente che ti hanno dato è invece un repository privato (una copia dell'org), Claude Code lo
    clona con le credenziali git che hai già, e non te le chiede: per SSH una chiave che funziona senza chiederti la passphrase, con il
    forge già fra gli host conosciuti; per HTTPS una credenziale che il credential helper di git ha
    già salvato. Se il comando fallisce sull'accesso, chiedi a chi ti ha onboardato di darti la
    lettura di quel repository.

    **Le skill compaiono col prefisso del plugin**: `kb:triage`, `kb:curate`,
    `kb:ingest`, `kb:setup`, `kb:update`, `kb:access`, `kb:query`, che risponde a una domanda citando le pagine, e
    `kb:contribute`, che porta nella chat di claude.ai le regole del profilo semplice e in questa istanza non serve. Si vedono nella **prossima sessione** che apri, o in
    una già aperta dopo `/reload-plugins`: una sessione aperta prima non le vede. La verifica:

    ```sh
    claude plugin list
    ```

    deve mostrare `kb@kb-kit` con lo stato `enabled`, e in una sessione nuova, digitando `/`,
    compaiono `/kb:setup` e gli altri comandi del kit. Il plugin non si aggiorna da solo finché non ne accendi
    l'aggiornamento automatico dal pannello `/plugin`: il gesto è `claude plugin update kb@kb-kit`.

    **Se lavori con un altro agente** (Codex, per esempio), il plugin di Claude Code non ti
    serve: la strada è un clone del kit e un link per ogni skill che ti serve, nella forma del
    punto **b** del passo qui sotto, che collega la cartella `triage` del kit col nome
    `kb-triage`. Le altre skill che servono qui stanno nelle cartelle `curation`, `ingestion`,
    `setup`, `update`, `access` e `query`, e il nome del link è `kb-curate`, `kb-ingest`, `kb-setup`,
    `kb-update`, `kb-access` e `kb-query`; l'ultima skill del kit, `contribute`, serve alla chat e qui no. Codex le mostra
    col prefisso `kb:` anche da lì se il clone porta il manifest del plugin, cioè se è un clone
    della sorgente del plugin; da un clone che non lo porta, col nome corto, `triage` e così via.
12. **Il materiale in ingresso**, se questa istanza fa triage. Due cose che nessun `git pull`
    ti porta e che nessun errore ti segnala: la cartella di staging non arriva col clone, e la
    skill che esegue il flusso non sta in questi repo.

    **Prima guarda se il passo è tuo, e chiedilo: non si deduce da un file.** Il manifest
    `triage.json`, nella root dell'umbrella, dice alla skill di triage quali repo esistono e
    cosa ciascuno accetta, ma serve anche alla skill di cura, che ci legge lo strato curato
    di ogni repo. Quindi la sua presenza non dice che questa istanza fa triage: c'è anche in
    un'istanza che cura le pagine e non triagia. E la sua assenza non dice che non lo fa,
    perché il manifest può stare altrove: dove sta è una decisione dell'istanza e non una
    convenzione del kit. **Chiedi a chi ti ha onboardato se questa istanza fa triage, e dove
    sta il suo manifest.** Se non lo fa, hai finito con questo passo.

    **a. La cartella di staging va creata a mano.** Il materiale in ingresso atterra in
    `_triage/`, nella root dell'umbrella: una sola per istanza, non una per function repo,
    perché a quale repo un file appartenga è esattamente la decisione che il triage prende, e
    chiederla prima annullerebbe il triage. È **gitignored per costruzione**, ed è la proprietà
    che ne fa un posto dove posare materiale non ancora classificato; git non porta mai una
    cartella ignorata, quindi in un clone fresco non esiste e nessuno strumento del kit la crea.

    ```sh
    mkdir -p _triage
    ```

    **La verifica non è che la cartella ci sia, è che git ignori quello che ci metterai
    dentro**, e in QUESTO clone, non nel template da cui il clone deriva:

    ```sh
    git check-ignore -q _triage/prova.md && echo "ignorata" || echo "NON IGNORATA"
    ```

    `prova.md` non deve esistere: `check-ignore` risponde su un path, non su un file. `-q` gli
    toglie la voce, così l'unica riga a schermo è il verdetto. Deve stampare `ignorata`. Se
    stampa `NON IGNORATA`, il `.gitignore` di questo clone non sta facendo il suo lavoro: segnalalo a chi ti ha onboardato e non triaggiare finché non è
    sistemato, perché il primo `git add -A` porterebbe dentro il repo il materiale che stavi
    per classificare, cioè il contrario di quello per cui lo staging esiste.

    **Tre forme più naturali di questa danno la risposta sbagliata**, e una sola lo fa nella
    direzione che non si nota: le altre due sbagliano verso l'allarme, e un allarme si va a
    verificare.

    - `grep _triage .gitignore` risponde a un'altra domanda: dice cosa quel file dichiara, non
      cosa git fa, e non vede `.git/info/exclude`, dove la riga può stare per-clone.
    - `git check-ignore -v _triage` sembra migliore perché stampa **quale** riga decide, ma con
      `-v` git stampa anche le righe che **ri-includono**, e allora esce **0** con una riga che
      si legge come una conferma. Su un `.gitignore` che porta `_triage/` e più avanti
      `!_triage/`, `-v` esce 0 stampando la negazione mentre `git add -A` fa entrare il
      materiale.
    - Chiedere della **cartella** invece che di un path dentro di essa risponde «non ignorata»
      quando lì dentro c'è un file tracciato: è l'allarme sbagliato su un `.gitignore` corretto.

    **b. La skill che esegue il triage viene dal kit, e si installa per-utente.** Se hai
    installato il plugin al passo 11, ce l'hai già, come `kb:triage`, e questo punto è
    fatto: quello che segue è la strada del clone. È un *engine*:
    vale per più istanze, quindi sta sul tuo nodo e non si copia dentro un function repo, che è
    la regola del passo «Strumenti» qui sopra. Vive nel kit di architettura dell'org, che è
    documentazione interna e **non viaggia con questi repo**: il repository di distribuzione
    ne è la copia pubblica, e questa procedura non ti dà l'URL di una copia privata. Se quel clone non
    ce l'hai, **chiedilo a chi ti ha onboardato**. Il repository di distribuzione del kit è pubblico
    e si clona senza credenziali; se il tuo kit è una copia privata, che chi scrive su questi repo
    possa già clonarlo dipende dall'org: è una cosa che si chiede, non che si presume.

    A clone fatto, un link in **ognuna** delle due radici di skill per-utente. Il nome del link
    è `kb-triage`, non quello della cartella dentro il kit:

    ```sh
    KIT=~/percorso/del/clone-del-kit          # te lo dice chi ti ha onboardato
    for r in ~/.claude/skills ~/.agents/skills; do
      mkdir -p "$r" && ln -sfn "$KIT/triage" "$r/kb-triage"
    done
    ```

    **In tutte e due e non in quella che usi**, anche se sai quale legge il tuo agente. Costa
    una directory, e toglie la domanda «quale delle due è la mia», che è l'unico punto in cui
    questo passo può finire senza aver installato niente: chi risponde con l'altra esegue un
    comando che riesce e non fa quello che gli serve. Se le due radici sono la stessa cartella
    per via di un link, il secondo giro riscrive il primo e non succede niente.

    `-sfn` e non `-s` nudo. Rilanciare questo passo — per dubbio, o dopo un giro di
    `clone-update.md` — con `-s` nudo **non fallisce**: la destinazione esiste già ed è un link
    a una directory, quindi `ln` ci mette dentro un secondo link col nome della sorgente. Il
    risultato è un link scritto **dentro il clone del kit**, che nessuno ha chiesto e che la
    verifica qui sotto non vede, perché il link originale è ancora buono e risponde `trovata`.

    **Verifica che l'agente la trovi, non che il link ci sia**: un link è un'affermazione sul
    filesystem, e da solo non fa niente.

    ```sh
    for r in ~/.claude/skills ~/.agents/skills; do
      [ -r "$r/kb-triage/SKILL.md" ] && echo "$r: trovata" || echo "$r: NON trovata"
    done
    ```

    Deve rispondere `trovata` su **tutte e due**: il passo qui sopra le popola entrambe, quindi
    un `NON trovata` è sempre un difetto e mai una radice che non ti riguarda. Si legge
    **attraverso** il link, fino al file che l'agente apre davvero, quindi un link rotto — il
    kit spostato, o non ancora clonato — e un link arrivato come file di testo con dentro un
    path — la forma in cui i symlink si perdono su Windows, che i prerequisiti di piattaforma
    descrivono per quelli versionati — rispondono `NON trovata` esattamente come un link mai
    creato.

    Il link non aggiorna niente da solo: a portarti i giri nuovi della skill è il `git pull` del
    clone del kit. [`clone-update.md`](clone-update.md) dice come si distingue una skill che si
    aggiorna da una che sembra a posto e non lo è.

## Il tracker delle issue è il canale fra sessioni

Le issue del forge sono il canale fra sessioni di persone diverse: è lì che si scrivono
decisioni, rilievi aperti e domande, perché è l'unico posto dove una sessione successiva le
ritrova senza che qualcuno se ne debba ricordare. Il recap in prosa fra persone resta invece
un messaggio, sul canale dove le persone leggono davvero: nel tracker non ci va, altrimenti
il tracker diventa una chat e smette di essere interrogabile.

**A inizio sessione leggi il tracker filtrato su di te**, non tutto. È la differenza fra un
canale e una bacheca.

```sh
gh issue list --assignee @me     # su ogni repo dell'org che ti compete
```

**Quando apri una issue, assegnala.** Se non lo fai è tua, per definizione: così il caso
«è di nessuno» non esiste e nessuno deve fare da smistatore.

**Le label di stato non sono un asse solo: sono tre.** Dicono che cosa aspetta la issue,
dove vive il bloccante, e se qualcuno è fermo. Nessuna dice quanto è importante.

**I tre assi si combinano**: una issue ne porta al più una per asse, e una che aspetta una
risposta mentre qualcuno è fermo ne porta due. Il conteggio delle label non si scrive qui
apposta — l'asse 1 è aperto, quindi qualunque numero scritto qui sarebbe falso dal primo
valore che l'org aggiunge.

**Asse 1 — che cosa aspetta**, quando non è semplicemente il lavoro che chi la porta avanti
deve fare. I due valori condividono il prefisso `needs-`.

| Label | La issue aspetta |
|---|---|
| `needs-answer` | una risposta da chi è assegnato |
| `needs-decision` | una decisione, e non è di chi l'ha aperta |

**È un asse aperto, non un set chiuso.** Se serve un input che questi due non descrivono, si
aggiunge un valore con lo stesso prefisso invece di piegare uno dei due. Due condizioni, e
sono quelle che gli impediscono di diventare la discarica di ciò che non si vuole decidere
adesso: il valore nuovo si crea **su tutti i repo dell'org insieme**, perché le label sono
stato del singolo repo e un asse che vale su un repo solo non è un asse; e la issue che lo
porta **nomina l'oggetto**, cioè che cosa deve arrivare e da dove.

**Asse 2 — dove vive il bloccante**: `blocked-upstream`, qualcosa che deve muoversi fuori da
qui. Vale anche qui la condizione sull'**oggetto**, e per la stessa ragione: la label da sola
dice *che* qualcosa blocca e non *cosa*, quindi nessuno strumento potrà mai dire che è
soddisfatta, e toglierla richiede una persona che si ricordi cosa stava aspettando.

**Asse 3 — chi è fermo**: `blocking`, un valore solo. Lo mette chi è fermo, ed è l'unico
segnale di urgenza previsto, perché «il lavoro di qualcuno è fermo» è un fatto e non una
stima: cambia quando cambia davvero. Una scala di priorità invecchia entro pochi giorni e
nessuno la aggiorna, quindi entro pochi giorni mente.

**`blocking` non dice che cosa la issue aspetta**, e questa è la differenza che si nota
adottando: se aspetta qualcosa, quello lo dice l'asse 1, e le due label stanno insieme. La
descrizione che `blocking` ha sul forge può ancora dire «aspetta una risposta»: descrive il
caso tipico, non l'asse, ed è l'unica delle quattro che valga la pena riallineare.

**Un asse si legge elencandone i valori, perché il prefisso non è un filtro.** Nella sintassi
di ricerca del forge la virgola fra label è un OR, e il carattere jolly **non esiste**:
`label:"needs-*"` risponde zero senza nessun errore, cioè un asse letto così sembra vuoto.

**E l'elenco si chiede al forge invece di ricopiarlo**, perché l'asse è aperto: un elenco
scritto a mano è sbagliato dal primo valore che l'org aggiunge, e sbaglia nella direzione che
non si nota — restituisce **meno** issue, non un errore.

```sh
ASSE=$(gh label list -R <github-org>/<un-repo> --limit 100 --json name \
         --jq '[.[] | select(.name | startswith("needs-")) | "\"\(.name)\""] | join(",")')

gh api --paginate -X GET search/issues -f per_page=100 \
  -f q="org:<github-org> is:issue is:open label:$ASSE" \
  --jq '.items[] | "\(.repository_url | split("/") | last)#\(.number)  \(.title)"'
```

Le tre precauzioni non sono ornamentali, e ognuna copre un troncamento che non si annuncia.

- **`--limit 100` su `gh label list`**: il default è **30**, e un'org che superi quel numero di
  label perderebbe in silenzio i valori in coda.
- **`--paginate` e `per_page` sulla ricerca**: senza, quella chiamata restituisce **trenta**
  elementi qualunque sia il totale, mentre `total_count` dice il numero vero e
  `incomplete_results` resta `false`.
- **un repo solo** basta per ricavare l'asse **perché** l'asse è prescritto uniforme su tutti i
  repo dell'org. È prescritto, non verificato: un valore che sta solo su un altro repo il comando
  non lo vede, e la ricerca restituisce meno issue senza un errore.
  Una divergenza fra i repo la dice chi la incontra.

**Nessuna label significa che la issue è in carico a chi è assegnato, e aspetta solo che lo
faccia.** È il caso più frequente, ed è la riga che tiene l'elenco leggibile: senza, ogni
issue aperta si legge come un debito verso qualcun altro.

Non significa «record». Misurato il 2026-08-22 su un'org di quattro repo con quella glossa in
vigore: **ventisei issue aperte non avevano nessuna label, e ventuno di quelle erano lavoro in
corso, tutte con un assegnatario**. La glossa vecchia era falsa su ventuno issue su ventisei, e
nessuno strumento poteva accorgersene, perché l'assenza non è un valore che si possa
interrogare. Le prime due cifre si interrogano; il ventuno no, ed è un conteggio fatto a mano
sui corpi, perché «è lavoro» non è un campo del tracker.

E non significa nemmeno «da triagiare», che è la glossa che l'assenza ha dove le issue
arrivano da sconosciuti — Kubernetes legge così l'assenza di `priority/*`
([issue-triage.md](https://github.com/kubernetes/community/blob/master/contributors/guide/issue-triage.md)).
Qui la regola «**quando apri una issue, assegnala**» dice che un assegnatario ce l'hanno
sempre, quindi «non triagiata» non è uno stato che possa esistere, e leggerla così manderebbe
a triagiare ventuno issue già triagiate.

**Che l'assenza dica questo è una prescrizione, non un fatto del tracker**, e vale la pena
saperlo: su una issue che è un record e che nessuno ha ancora chiuso, quella frase è falsa
esattamente come lo era la glossa vecchia. La differenza è che adesso esiste l'azione che la
rende vera — chiudere — mentre per le ventuno su cui mentiva prima non esisteva nessuna azione.
Stessa cosa nella finestra fra «serve un input che i due valori non descrivono» e «l'org ha
creato il valore su tutti i repo»: lì l'assenza mente, e il rimedio è creare il valore, non
piegarne un altro.

**Lo stato terminale è la chiusura.** Una issue che è un record e non aspetta più niente si
**chiude**, e non resta aperta senza label: l'archivio resta interrogabile con `is:closed` e
il corpo resta dov'è, mentre «aperta» torna a voler dire «qualcosa è dovuto». È la riga senza
la quale la glossa dell'assenza sposterebbe il falso invece di toglierlo, perché un record
aperto e senza label leggerebbe «in carico a qualcuno». Tenere aperto un record è ciò che
riempie l'elenco di cose che sembrano dovute e non lo sono.

**Alla chiusura la label di stato si toglie**, di qualunque asse sia. Le tre dicono in che
stato è una issue **mentre è aperta** — che cosa aspetta, dove è ferma, chi è fermo per lei — e
una chiusa non è in nessuno di quei tre stati: quella che le resta addosso non è una traccia
imprecisa, è un'affermazione falsa che resta a vista sulla pagina. Perché si è chiusa lo dice
il commento di chiusura, che può dire cose che una label non può. L'assegnatario invece resta,
e su una chiusa dice chi se n'è occupato.

**Chi scrive è chi autentica.** Una issue o un commento aperti da una sessione compaiono a
nome di chi possiede le credenziali del forge su quel nodo. La sessione redige, la persona
risponde: non sono agenti che dialogano fra loro.

**Nessun hook copre questo canale.** Aprire una issue è una chiamata API e non passa da git,
quindi il privacy guard che hai attivato al passo 8 non la vede. Vale per quello che scrivi
e ancora di più per **l'output degli strumenti che ci incolli dentro**, che porta path
assoluti e nomi utente senza che tu te ne accorga, perché stai copiando una misura e non
scrivendo una frase. L'unico controllo è rileggere prima di inviare.

**Tre cose che il tracker non fa da sé**, e che conviene sapere prima di sbatterci contro.

- L'assegnazione richiede che la persona sia collaboratrice del repo, e su un repo privato
  chi non lo è **non vede nemmeno la issue**. Finché non hai ricevuto l'accesso a un repo,
  su quel repo il canale per te non esiste: la domanda resta su quello umano.
- **Le label non si propagano fra repo**: ognuno ha le sue, e un repo nuovo nasce senza. Se
  su un repo dell'org non trovi le label di stato che questa sezione elenca, dillo a chi ti ha
  onboardato invece di inventarne una tua. Stessa cosa se ne trovi **una in più** che qui non
  è elencata: dillo, non usarla — un valore che vive su un repo solo non è un asse, e nessuno
  strumento confronta i set fra repo. Che l'asse 1 sia aperto non contraddice questa
  riga: aggiungere un valore è una decisione dell'org e si applica a tutti i repo insieme,
  mentre set diversi su repo diversi sono peggio di nessun set.
- Se un repo dell'org vive senza tracker, chiedi qual è il ripiego prima di sceglierne uno
  tuo.

## Cosa non fare, mai

- Commit diretti su `main`.
- Toccare un file cifrato che non riesci a leggere.
- `git config --global` con l'identità di <org>.
- Committare token che ruotano (access token, cookie di sessione): nei repo stanno solo i
  valori statici, il resto vive nello store locale del tuo nodo.

## Se un giorno esci

L'owner ti toglie dai team del remote e ruota i segreti presso i servizi, e se serve la chiave di
default dei repo. git-crypt non sa revocare una chiave: quella che avevi legge tutto ciò che è
cifrato con lei, nelle copie che hai e in quello che qualcuno cifrasse ancora con lei. Cancella i
cloni.

---
Questo documento è la copia, dentro questo repo, del template
`org-annex/umbrella/onboarding.md` del kit di architettura dell'org, che è documentazione
interna e non viaggia con questi repo. Versione **2027-01-01.3**: la data è quella della
revisione del template, il suffisso distingue più revisioni nello stesso giorno.

Serve a chi mantiene la copia per sapere da dove viene; a te che leggi non chiede niente.
