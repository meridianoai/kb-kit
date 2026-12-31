# <org>/kb-meta

Umbrella del knowledge base di **<org>**: kb markdown-first co-gestito, organizzato
per audience/funzione (un meta repo + function repo separati).

## Repos (org `<github-org>`)

| Repo | Folder | Audience | Contiene | Encryption |
|------|--------|----------|----------|------------|
| `kb-meta` | `<path-umbrella>/` | everyone onboarded | handbook org: struttura, convenzioni, repo map, profilo org, access matrix — zero segreti | plaintext |
| `kb-<function>` | `<path-umbrella>/<function>/` | team <function> | contenuto di funzione + ops stack (tools + credentials + skill + MCP config) | git-crypt (i file `.secret.` e `.confidential.`) |

I function repo sono separati di proposito: persone diverse ricevono repo diversi.
Cross-repo link solo a seam espliciti (repo + path).

## Com'è fatto un function repo

Ogni function repo porta **tre strati**, con regole di scrittura diverse. Il `README.md` e il
`CLAUDE.md` di quel repo li descrivono per esteso; la mappa sta qui perché questo è l'unico
repo che chiunque sia onboardato possiede.

| Strato | Cos'è | Chi lo scrive |
|---|---|---|
| Contenuto curato | i domini dati della funzione | chi lo chiede, anche tramite un agente: chi non ne è content owner aggiunge, e ciò che cambia o toglie righe che c'erano lo unisce il content owner del repo |
| Overlay LLM-wiki | `index.md` (catalogo, si legge per primo), `log/` (il journal, una voce per file; `log.md` tiene le voci di prima), pagine entità | anche gli agenti, ed è l'unico strato dove lo fanno anche senza che una persona l'abbia chiesto: un indice da allineare, un rosso dei controlli da correggere |
| Harness | `tools/`, `credentials/`, hook, skill | chi mantiene la funzione |

Due regole che valgono ovunque e che spiegano perché gli strati sono separati. L'overlay
**linka e non duplica**: punta al contenuto curato invece di ricopiarlo, tiene solo aggregati
e riferimenti, e non contiene mai valori di credenziali né dati che vengono da un file
cifrato — per gli altri dati personali vale la soglia che ogni function repo dichiara nel
proprio `CLAUDE.md`, perché quale dato sia contenuto di lavoro dipende dall'audience di quel
repo. E l'harness non è
conoscenza: sta fuori dal grafo, perché è lo strumento con cui si lavora il contenuto, non
contenuto esso stesso.

Questo repo, l'umbrella, non ha overlay: è handbook e basta.

## Onboarding
Chi contribuisce chiede a Claude, da Claude Code o dalla chat di claude.ai (in questo repo solo
da Claude Code), e Claude porta la modifica fino a `main`: come, lo dice la sezione «Come si porta una modifica a main» del
`CLAUDE.md`. Non servono hook da attivare a mano né una firma dei commit. Chi entra fa tre passi:

1. accetta l'invito all'organizzazione `<github-org>` sul forge, con l'account con cui
   lavorerà;
2. se lavora dalla chat, collega il connettore di GitHub in claude.ai, con lo stesso account. **Su un account
   individuale (Pro o Max)** non c'è chi installa il plugin per lui: aggiunge da sé la marketplace del kit da
   Customize > Plugins e installa il plugin `kb`, che chi possiede l'istanza gli indica. Senza, la chat scrive
   senza la skill `kb:contribute`, cioè senza le fermate del kit. Nell'org claude.ai (Team o Enterprise) lo
   installa per tutti il suo Owner, e non c'è niente da aggiungere;
3. se lavora da Claude Code, clona questo repo e i function repo che il suo ruolo riceve,
   ciascuno nella cartella che la tabella «Repos» qui sopra gli assegna, imposta come email
   dei commit quella dell'org per la sola cartella di questi repo (un `includeIf` nel suo
   `~/.gitconfig`), e installa il plugin del kit, che chi possiede l'istanza gli indica.

Che cosa riceve ciascun ruolo, con i servizi e chi tiene le chiavi, lo dice
[`access-matrix.md`](access-matrix.md).

<!-- kit:normativo -->
### Se il tuo ruolo riceve materiale cifrato

Solo se l'access matrix dà al tuo ruolo una chiave di un repo: altrimenti salta questa parte.
Dalla chat il materiale cifrato non si legge né si scrive, quindi serve Claude Code su un clone.

1. Genera una chiave GPG con una **sottochiave di cifratura**:
   `gpg --quick-generate-key "Nome Cognome <tua@email>" default default 2y`. I due `default`
   chiedono a `gpg` l'algoritmo e l'uso predefiniti, ed è la forma che crea la sottochiave nello
   stesso colpo; il comando chiede una passphrase, che ti servirà a ogni sblocco, e vuole un
   terminale interattivo.
2. Verifica che la sottochiave ci sia: `gpg --list-keys --with-subkey-fingerprint "tua@email"`
   deve mostrare una riga `[E]`. Il **fingerprint** è la riga di quaranta caratteri sotto `pub`.
3. Esporta la chiave pubblica, `gpg --armor --export <fingerprint> > chiave-pubblica.asc`, e
   mandala a chi possiede l'istanza; il fingerprint glielo mandi su un **canale diverso**: se
   viaggiano insieme, la verifica non prova niente.
4. Quando ti dice di averti aggiunto, nel clone di quel repo `git pull` e poi `git-crypt unlock`:
   il pull da solo non basta. La verifica è `ls .git/git-crypt/keys`, che deve elencare le chiavi
   che l'access matrix dà al tuo ruolo per quel repo.

Finché non hai sbloccato, i file cifrati nel tuo clone sono blob illeggibili: non modificarli e
non committarli, perché un tuo commit li renderebbe illeggibili per tutti.

### Il tracker delle issue

Le issue del forge sono il canale fra persone e fra sessioni: decisioni, domande e rilievi aperti
stanno lì, perché è il solo posto in cui una sessione dopo li ritrova. A inizio lavoro si legge
il tracker filtrato su di sé (`gh issue list --assignee @me`, o il filtro equivalente sul sito), e
una issue aperta si assegna: se non lo fai è tua. Ogni repo ha quattro label di stato, e nessuna
dice quanto una cosa è importante:

| Label | La issue aspetta |
|---|---|
| `needs-answer` | una risposta da chi è assegnato |
| `needs-decision` | una decisione, e non è di chi l'ha aperta |
| `blocked-upstream` | qualcosa che deve muoversi fuori da qui: la issue dice che cosa, e da dove |
| `blocking` | niente di suo: dice che il lavoro di qualcuno è fermo, e la mette chi è fermo |

Una issue porta al più una label `needs-`; `blocked-upstream` e `blocking` si aggiungono quando
valgono, anche insieme a lei. Una label di stato nuova si crea su tutti i repo dell'org insieme, o non è uno stato
dell'org.
<!-- /kit:normativo -->

<!-- kit:normativo -->
### Se cambia la chiave di un repo che cifra

Quando una persona esce, chi possiede l'istanza può cambiare la chiave di un repo e ricifrarne i file.
Riguarda chi quella chiave ce l'ha, in ogni suo clone di quel repo, su ogni macchina. **Il clone che hai
non si aggiorna: se ne fa uno nuovo, e il vecchio si butta quando ne hai ripreso ciò che ti serve.** Il
vecchio tiene la chiave di prima, che ha anche chi è uscito: `git pull` lì può fermarsi a metà con
`encrypted file has been tampered with!`, e un file cifrato che si committa da lì, o dopo un `git-crypt
unlock` fatto troppo presto, chi è uscito lo legge. Se un `git pull` ti si ferma così e nessuno ti ha
avvisato, non committare niente e chiedi a chi possiede l'istanza se la chiave è cambiata.

Se è cambiata la sola chiave dei file `.confidential.`, di norma bastano `git pull` e poi `git-crypt
unlock`, col path del file nuovo in fondo per chi usa una chiave esportata. Fra i due non si committano file
`.confidential.`: entrerebbero in chiaro. Un branch nato prima si riprende solo dopo averci unito `main`, o
i `.confidential.` che ci aggiungi vanno sotto la chiave di prima; se ne tocca già uno non si porta avanti,
e la modifica si rifà da `main` dopo l'`unlock`. Se uno dei due comandi si ferma, fatti dare lo sha e segui
quello che c'è qui sotto.

**All'annuncio**, prima del cambio: porta su `main`, o scarta, ogni modifica ai file cifrati di quel repo,
e dillo a chi te l'ha annunciato. Se hai dato la chiave a qualcuno su un branch che non è su `main`, digli
anche a chi, **anche se quel branch lo scarti, o l'hai già cancellato o riscritto**: quella persona tiene la
chiave di prima, e può saperlo solo da te. Da lì, in ogni tuo clone finché non è rifatto quello, non
committare file cifrati e non dare la chiave a nessuno.

**A cambio fatto** ti arriva lo sha di un commit di `main`: senza, aspetta. I comandi si lanciano dalla
cartella dell'umbrella, in un terminale tuo, perché lo sblocco chiede la passphrase. Al posto di
`<cartella>` va quella del repo, senza barra finale.

1. **Guarda che cosa sta solo nel clone vecchio.** Il comando elenca modifiche non committate, file che git
   ignora, `stash`, commit che non stanno in nessun branch del remoto, altri worktree, impostazioni, chiavi e
   hook (i `.sample` li mette git). **È un aiuto e può non mostrare tutto**: ciò che non compare può esserci
   lo stesso. Un commit che nessun branch tiene più si cerca con `git reflog`, e le modifiche messe da parte
   da un `git pull` fermato e rilanciato con `git fsck`; quelle dell'ultimo pull compaiono fra i commit come
   `autostash`. I file cifrati dei branch già spinti e non uniti dal clone nuovo non si leggono. Se i worktree
   sono più di uno, lancia `git status` in ognuno prima del punto 3, che li scollega:

   ```sh
   f="<cartella>"
   ( export GIT_PAGER=cat; cd "$f" && git status --short --ignored -unormal && git stash list &&
     git fetch -q --prune --refmap= origin '+refs/heads/*:refs/remoto-adesso/*' &&
     git log --oneline --exclude=refs/stash --all \
       $(cd .git && cat MERGE_AUTOSTASH rebase-merge/autostash rebase-apply/autostash 2>/dev/null) \
       --not --glob=refs/remoto-adesso &&
     git worktree list && git config --local --list --name-only && ls .git/git-crypt/keys .git/hooks )
   ```

2. **Fai il clone nuovo e sbloccalo.** Il vecchio non viene toccato:

   ```sh
   f="<cartella>"
   r=<sha>
   mkdir -p .local &&
     git -C "$f" clone "$(git -C "$f" remote get-url origin)" "$PWD/.local/$f-nuovo" &&
     { git -C ".local/$f-nuovo" merge-base --is-ancestor "$r" HEAD ||
       { echo "FERMO: questo main non contiene quello sha"; false; }; } &&
     ( cd ".local/$f-nuovo" && git-crypt unlock && ls .git/git-crypt/keys )
   ```

   È riuscito se in fondo elenca le chiavi che l'access matrix dà al tuo ruolo per quel repo. Se no, non
   usarlo e cancella `.local/<cartella>-nuovo`. Se il messaggio è `already exists`, ne era rimasto uno da
   prima, e se è `GPG error` la passphrase non è passata: cancellato quello, rifai questo punto. Negli altri
   casi dillo a chi ti ha mandato lo sha: con `FERMO` il cambio non è ancora su `main`, o lo sha è
   sbagliato; con `no GPG secret key`, o se manca una chiave, quella nuova non è stata data alla tua, o la
   tua non sta su questa macchina; con `tampered` su `main` è rimasto qualcosa cifrato con la chiave vecchia.

3. **Mettilo al posto del vecchio.** Prima chiudi i terminali, gli editor e le sessioni di Claude aperti in
   quella cartella: resterebbero nel clone vecchio, anche se il percorso che mostrano è lo stesso, e ciò
   che si committa da lì ha la chiave di prima.

   ```sh
   f="<cartella>"
   r=<sha>
   n=".local/$f-nuovo" v=".local/$f-vecchio" k=.git/git-crypt/keys m= t=
   a=$(set -o pipefail
     git -C "$n" grep --no-color -ahoE '^[[:space:]]*[^#[:space:]].*[[:space:]]filter=git-crypt[^[:space:]]*' -- .gitattributes '*/.gitattributes' |
       sed 's/.*filter=git-crypt$/default/; s/.*filter=git-crypt-//') || a=
   for c in default $({ ls "$f/$k"; ls "$v/$k"; echo "$a"; } 2>/dev/null | sort -u); do [ -e "$n/$k/$c" ] && t=$a || m="$m $c"; done
   if [ -e "$f" ] && [ -e "$v" ]; then echo "FERMO: c'è già $v"
   elif ! git -C "$n" merge-base --is-ancestor "$r" HEAD; then echo "FERMO: $n non c'è, o non contiene quello sha"
   elif [ -n "$m" ]; then echo "FERMO: al clone nuovo manca questa chiave:$m"
   elif [ -z "$t" ]; then echo "FERMO: chiavi non controllate: la riga for è vuota o scritta male, o i .gitattributes non si leggono"
   elif [ -n "$(git -C "$n" status --porcelain)" ]; then echo "FERMO: in $n git vede file cambiati"
   else { [ ! -e "$f" ] || mv "$f" "$v"; } && mv "$n" "$f" && echo "fatto"; fi
   ```

   Se c'è già un `.local/<cartella>-vecchio`, è di un'altra volta: finisci quello, dal punto 4, o
   dagli un altro nome. Se manca una chiave, o git vede file cambiati, il clone nuovo non si usa: dillo a chi
   ti ha mandato lo sha.
   Se quella che manca è una chiave che il tuo ruolo non riceve, o non riceve più, nella riga `for` dopo `in`
   si scrivono solo i nomi di quelle che riceve adesso, per esempio `default confidential-2`: te li dice chi ti
   ha mandato lo sha.

4. **Rifai nel clone nuovo ciò che ti serve del vecchio.** Prima di ogni commit le impostazioni, per esempio
   `core.hooksPath` o un'identità, e i file ignorati che usavi. Poi le modifiche,
   su un branch nuovo da `main` e sul file com'è lì: copiarci sopra quello vecchio cancellerebbe ciò che
   altri hanno cambiato. Una versione committata si legge in chiaro dalla cartella del clone vecchio, con
   `git cat-file blob "<commit>:<file>" | git-crypt smudge`; se il file sta sotto un'altra chiave, in fondo
   si aggiunge `--key-name=<chiave>`, col nome che il punto 1 ha elencato. Per uno `stash` il commit è
   `stash@{0}`, e per i file nuovi messi via con `git stash -u` è `stash@{0}^3`. Dal clone vecchio non si
   committa, non si spinge e non si portano branch nel nuovo. Nemmeno un branch nato prima del cambio e già
   spinto si riprende: lo `switch` si ferma a metà con `tampered`, e ciò che lascia sul disco non si
   committa. Se ci sei finito senza altre modifiche in corso, se ne esce con `git reset --hard` e cancellando
   i file nuovi che `git status` elenca. La modifica si rifà da `main`.

5. **Butta il vecchio quando hai ripreso ciò che ti serve e l'hai controllato, non prima**: la cancellazione
   è definitiva. Se a cambiare chiave è stata l'umbrella, **prima** sposta nel clone nuovo, allo stesso posto, i
   cloni dei function repo e ciò che c'è nella sua `.local/`: stanno lì dentro. Il comando è
   `rm -rf ".local/<cartella>-vecchio"`. Se non sei sicuro tienilo lì, sapendo che ha i file in chiaro e la
   chiave di prima, e intanto da lì non committare.

Chi sblocca con una chiave esportata, come un job, al punto 2 scrive `git-crypt unlock <file>`, col path
assoluto del file nuovo e di quelli delle altre sue chiavi. Di una `confidential` superata da una revoca, se
il file esportato non c'è più, va bene quello che sta nel clone vecchio:
`<cartella>/.git/git-crypt/keys/confidential`, col path assoluto anche lui. Un job resta fermo dall'annuncio
al punto 4, e il suo branch, unito prima del cambio, si cancella dal remoto prima del punto 2: un clone fatto
prima lo riprende, e può togliere da `main` righe che altri hanno aggiunto.

Se a cambiare chiave è questo repo, l'umbrella, che di norma non cifra, i comandi sono gli stessi, dati
dalla cartella che la contiene, con l'avviso del punto 5.
<!-- /kit:normativo -->

## La guida d'uso del kit

<!-- kit:normativo -->
Questi repo sono materializzati da un kit, e la **guida d'uso di quel kit** — il modello a tre
strati, come un file entra e diventa conoscenza, come si deriva una pagina curata, il glossario
dei termini — non vive qui dentro: vive nella cartella `docs/` del repository da cui il kit si
installa, e comincia da `docs/guide.md`. È uguale per ogni organizzazione, quindi il kit non ne
materializza una copia in questi repo: una copia divergerebbe al primo aggiornamento.

**Se hai installato il plugin di Claude Code** (passo 3 della sezione «Onboarding» qui sopra) ne hai già un
clone, in `~/.claude/plugins/marketplaces/kb-kit`, o sotto la cartella di configurazione di
Claude Code se l'hai spostata. **Se no, chiedilo a chi ti ha onboardato.** Non è una lettura
facoltativa e non è materiale per chi sviluppa il kit: è il documento che risponde a «ho un file
in mano, che cosa ne faccio?», che qui dentro nessun file risponde per intero.
<!-- /kit:normativo -->

## Placement rule
Prima ancora della collocazione: "quel materiale deve entrare?". Un registro il cui valore è
essere corrente — chi abbiamo contattato, a che stadio sta una trattativa — ha già il proprio
proprietario nel sistema che lo tiene, e qui dentro entra al più uno snapshot datato o un
derivato che lo cita. Il criterio per esteso sta in ogni function repo, nella regola `intake`
che il suo `CLAUDE.md` chiede di leggere, sezione "Ingresso di materiale".

Poi: "chi può vederlo?". L'audience sceglie il repo; il tipo di contenuto sceglie la
sottocartella. E che cosa un repo copra e che cosa no lo dichiara la sezione "Perimetro" del suo
`CLAUDE.md`, che è dove un confine contestato si va a citare.

## Operational tooling
Lo stack SaaS dell'org vive nel function repo che lo usa, indicizzato dalla skill
`<org>-<function>-ops` (`<function>/.claude/skills/`). Access matrix in
`access-matrix.md`: compilarla a ogni onboarding, prima di collocare credenziali
condivise.

## Licenza di ciò che viene dal kit

<!-- kit:normativo -->
Questi repo sono materializzati da un kit di template, e i file che ne provengono — gli hook,
gli script di verifica, le skill, i blocchi normativi dentro i documenti — restano soggetti alla
licenza del kit, una Business Source License 1.1 di cui è licenziante Talent Garden Cosenza
S.r.l. L'uso in produzione è concesso alle organizzazioni che aderiscono al programma MeridianoAI,
per la durata dell'adesione, alle condizioni del loro accordo e **per le sole proprie operazioni
interne**: non consente né di offrire a terzi prodotti o servizi costruiti col kit, né di offrire
prodotti o servizi che gli facciano concorrenza.

**Il contenuto che questa organizzazione produce è suo e non è coperto da quella licenza**: le
pagine, i documenti, i registri e i dati che vivono in questi repo appartengono
all'organizzazione, che ne dispone liberamente **anche dopo la fine dell'adesione**. Quello che
si ferma con l'adesione è il diritto di usare in produzione gli strumenti che il kit spedisce,
non il diritto al proprio materiale: le copie che restano sui vostri computer continuano a
esistere, e da quel momento valgono le sole condizioni base della licenza.
<!-- /kit:normativo -->
