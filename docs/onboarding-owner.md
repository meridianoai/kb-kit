# Onboarding di un collaboratore — procedura dell'owner

A chi serve: a **chi istanzia e detiene le chiavi**. La procedura complementare, quella
che la persona esegue sul suo nodo, è un file diverso: `onboarding.md` nell'handbook
dell'org, che ogni istanza del profilo rigoroso materializza dal template `templates/org-annex/umbrella/`.

Sono due file perché sono due audience: chi viene onboardato non ha questo kit, e per la
regola di audience non può ricevere un rimando a un documento che non possiede. La
duplicazione qui non c'è: i due file contengono cose diverse.

Questa procedura **resta nel kit e non viene materializzata nelle istanze**: contiene passi
che esegue solo chi detiene le chiavi. L'assenza però va dichiarata dove qualcuno la
cercherà, cioè nell'access matrix dell'org: il template ne porta già la riga.

**Questa procedura è quella del profilo rigoroso**, ed è lì che l'istanza riceve `onboarding.md`.
In un'istanza che dichiara il profilo semplice quel file non c'è: chi entra fa i tre passi della
sezione «Onboarding» del `README.md` dell'umbrella (l'invito all'org, il connettore di GitHub in
claude.ai se lavora dalla chat, il clone e il plugin se lavora da Claude Code), il messaggio qui
sotto si riduce a mandarlo lì, e scrive dalla chat o dal clone come dice il `CLAUDE.md`. **Se la
persona lavora dalla chat con un account individuale (Pro o Max)**, il passo 2 ha una metà in più: è lei
ad aggiungere la marketplace del kit e a installare il plugin `kb`, perché nessuna sincronizzazione dei
plugin dell'org lo fa per lei, e sei tu a dirle da dove (la sorgente della marketplace). Come si
fa, passo per passo, e che cosa fare se qualcosa non va, sta nella sezione «La chat di claude.ai» di
`templates/org-annex/README.md`, punti 1 e 2 e «Se qualcosa non va»: non si ricopia qui né nel messaggio. La Fase 2, per
chi riceve materiale cifrato, vale nei due profili dal tuo lato; i passi che la persona fa dal suo (la chiave
GPG, lo sblocco) li dice `onboarding.md` nel rigoroso, e nel semplice la sezione «Se il tuo ruolo riceve
materiale cifrato» dello stesso `README.md`, che accanto dice anche a che cosa servono le quattro label di stato.

Prerequisito: `access-matrix.md` dell'org aggiornata (ruoli, repo, chiavi e servizi), PRIMA di
toccare credenziali.

## Due fasi

**Fase 1** (lettura) si può fare subito: team, clone, identità git, e la chiave GPG che la
persona genera da sé, se il ruolo riceve materiale cifrato (la concessione è fase 2). **Fase 2**
(scrittura) concede segreti e branch. Tenerle separate non è burocrazia: la fase 1 è
l'unico momento in cui una persona legge davvero l'handbook, perché non ha ancora niente
da fare, ed è quando si verifica la catena delle chiavi senza fretta. Si accorpano quando
il collaboratore è già pratico e il tooling non è in movimento.

**La fase 2 ha senso solo nei repo che cifrano.** Un'istanza nasce con la cifratura spenta
(pattern dichiarati, filtro non configurato, nessuna chiave: è lo stato normale, e il
pre-commit del kit rifiuta intanto ogni file che un pattern prende, perché entrerebbe in
chiaro, sui cloni con gli hook attivi), e la accende repo per repo quando c'è qualcosa da
proteggere. Finché un repo non
l'ha accesa, della fase 2 restano per quel repo i passi 9 e 10, guard e branch e le skill del
kit, e la persona lo sa da due cose scritte nel suo file: la misura sul repo (`git ls-files
.git-crypt` risponde qualcosa solo in un repo che cifra e ha almeno un key holder; un repo con la
sola chiave simmetrica non ce l'ha, lì glielo dici tu) e l'access matrix, che dice se il suo ruolo
riceve la chiave. Quando accendi un repo che prima non cifrava, rifai tu i passi 4-8 per i key
holder di quel repo, allora.

## Fase 1 — quello che fai tu

1. **GitHub**: aggiungi la persona ai team dei soli repo del suo ruolo (il contenuto si
   scopa per-repo). L'handbook (repo root) lo clonano tutti.
2. **Rimandalo a `onboarding.md`** dell'handbook: è dentro il repo che ha appena clonato,
   quindi può seguirlo per intero senza chiedere niente.
3. Nessuna **concessione** di chiave in questa fase: la persona genera la propria chiave GPG
   seguendo il suo file, se il ruolo riceve materiale cifrato, e tu la aggiungi ai repo solo
   nella fase 2. Fino ad allora i file cifrati restano blob illeggibili nel suo working tree:
   è normale, ed è scritto nel suo file.

### Il messaggio da mandare

Il testo che mandi alla persona dopo il passo 1, quando i repo dell'istanza sono sul forge. Porta
quello che `onboarding.md` non può portare — dove sta l'handbook, la sorgente del plugin, da dove
prendere l'installer del guard, il canale per il fingerprint — più due promemoria che il suo file
dice per esteso più avanti, e che conviene sapere dal primo giorno. Il percorso in cui clonare non
c'è perché lo dice già il passo 1 del suo file, che `setup-instance` ha scritto per questa istanza.

**Prima di mandarlo, il passo 10**: se la sorgente del plugin è il repository di distribuzione del
kit, che è pubblico, non c'è niente da verificare; se è una copia privata, la persona deve poterla
leggere, o il punto 2 del messaggio fallisce sull'accesso.

```text
Ciao <nome>, ti ho aggiunto ai repo della kb di <org> che servono al tuo ruolo.

1. Apri onboarding.md nella radice di <URL di kb-meta>: si legge anche dal sito.
   Seguilo dal passo 1, che ti dice dove clonare l'handbook e i repo del tuo ruolo.
2. Le skill del kit (passo 11), se usi Claude Code, da un terminale:
     claude plugin marketplace add <sorgente del plugin>
     claude plugin install kb@kb-kit
   In una sessione nuova compaiono come /kb:triage e le altre sette.
3. L'installer del guard su main (passo 9): con il plugin installato è
     ~/.claude/plugins/marketplaces/kb-kit/scripts/install-main-guard
   (se hai spostato la configurazione di Claude Code, sotto quella cartella).
4. Lavori sul branch u/<il tuo username GitHub>, su ogni repo; mai su main.
5. Scrivi solo dai tuoi cloni, dopo i passi 8 e 9: dal sito di GitHub o da una
   chat i controlli non girano.
6. Se il tuo ruolo riceve materiale cifrato, il fingerprint della tua chiave GPG
   mandamelo su <un canale diverso da questo>.
```

**La sorgente del plugin** è quella da cui lo hai installato tu: `claude plugin marketplace list`
la stampa alla voce `kb-kit`, nella riga `Source:`, e per un repository su GitHub è la forma
`<owner>/<repo>` fra parentesi, che è proprio ciò che `marketplace add` accetta. Il punto 3 vale per
chi ha il plugin; a chi lavora con un altro agente mandi l'installer come file, o l'indirizzo per
clonare il kit (per il repository di distribuzione, pubblico, `https://github.com/<owner>/<repo>.git`,
che non chiede nessuna credenziale; per una copia privata su GitHub `git@github.com:<owner>/<repo>.git`),
che lo porta in `scripts/`. Il
punto 6 c'è solo se il ruolo riceve materiale cifrato, e la ragione del canale diverso è il passo 4
qui sotto.

## Fase 2 — concessione dell'accesso ai segreti (nei repo che cifrano)

4. **Verifica la chiave PRIMA di usarla.**
   - Deve avere una **sottochiave di cifratura**:
     `gpg --list-keys --with-subkey-fingerprint <id>` deve mostrare una riga `[E]`. Senza,
     `git-crypt add-gpg-user` fallisce, e te ne accorgi a metà procedura.
   - **Riscontra il fingerprint su un canale diverso** da quello che ha portato la chiave
     pubblica. Se viaggiano insieme la verifica è circolare: avresti verificato che il
     file corrisponde al fingerprint, non che il fingerprint venga dalla persona giusta.
5. **Certifica localmente**: `gpg --lsign-key <fingerprint>`. gpg rifiuta di cifrare verso
   una chiave non certificata, quindi senza questo passo il comando dopo fallisce.
   - La firma locale chiede la passphrase, quindi **serve un TTY**: su una sessione SSH non
     interattiva pinentry muore con "Inappropriate ioctl for device".
   - **Da non fare**: alzare l'ownertrust a *ultimate* per evitare la passphrase. Funziona,
     ma afferma una cosa molto più larga, cioè che quella chiave è autorizzata a
     validarne altre nella tua web of trust.
6. **Concedi**, per ogni chiave che la tabella «Chiavi» dell'access matrix assegna al suo ruolo: la
   chiave di default di un repo con `git-crypt add-gpg-user <fingerprint>`, una named key con
   `git-crypt add-gpg-user -k <nome> <fingerprint>` (niente file-chiave in circolazione;
   l'alternativa `git-crypt export-key` + unlock sul suo nodo va bene solo se cancelli il file su
   entrambi i lati: l'unica eccezione è un processo che gira da solo su un server, e sta in
   `docs/encryption.md`). **Senza `-k` si concede la chiave di default**, cioè tutto ciò che il
   repo cifra fuori dalle named key: a chi deve leggere solo alcuni path si dà la sola named key.
   - **La chiave dei `.confidential.`** si concede con `scripts/crypt-access grant <repo> <fingerprint>`, che
     lavora su un branch: dopo una revoca quella chiave ha un altro nome, e lo strumento lo trova da sé.
   - `git-crypt add-gpg-user` **crea da solo un commit su `main`**: con `scripts/install-main-guard`
     attivo serve il bypass consapevole (`REVIEW_GATE_OK=1 git push`). Nel profilo semplice,
     con un ruleset su `main` che chiede la PR, quel commit il forge lo rifiuta: la strada è
     `git-crypt add-gpg-user -n`, che non committa, poi un branch e una PR. **Quella PR la unisce
     un maintainer**: tocca `.git-crypt/`, che sta nella classe protetta del blocco «Come si porta
     una modifica a main» del `CLAUDE.md`, perché una chiave concessa dà la lettura di tutto ciò
     che quella chiave cifra, e toglierla dopo non toglie ciò che è già stato letto. Contro chi vale: come regola del `CLAUDE.md`, se il
     modello la legge; col ruleset (GitHub Team, o un repository pubblico) e il
     `.github/CODEOWNERS` che l'istanziazione scrive quando il manifest porta `maintainers`, la
     impone il forge a chi non è fra i maintainer: una PR aperta dall'unico code owner si è unita
     senza review. Con più maintainer non è provato se la PR di uno chieda la review di un altro;
     dove non la chiede, la tua concessione la ferma solo la regola.
   - **Decisione, non dettaglio**: da questo momento la persona decifra **tutta la
     history** dei file che quella chiave cifra, non solo i commit successivi; le versioni di
     un file scritte prima che passasse sotto un'altra chiave restano cifrate con quella di
     prima. Se il repo contiene materiale che non deve
     vedere, la strada è un altro repo o una named key, non la fiducia.
7. **Registra il key holder** nella tabella dell'access matrix (fingerprint, persona, UID,
   repo e chiave, data), subito, non dopo: il repo memorizza solo il fingerprint e l'associazione
   con la persona vive solo nella tua keyring, che è esattamente lo stato che non
   sopravvive a un cambio macchina o a un offboarding.
   La UID della chiave porta un indirizzo del dominio dell'org, e se hai attivato gli hook il
   commit passa o no secondo il `tier:` che il repo dichiara in `.kit-tier`. **Su un repo
   `tier: private`**, che è il default di `scripts/setup-instance`, gli indirizzi non bloccano
   il commit e non c'è niente da dichiarare: non cambiare il tier per questo, perché `tier:
   public` farebbe bloccare da lì in poi gli indirizzi email e IPv4 che un commit aggiunge
   al repo, salvo i pochi valori di esempio che il guard esenta da sé, sui cloni di tutti. **Su un repo `tier: public`**, o senza `.kit-tier`, che vale
   lo stesso, il privacy guard rifiuta il commit (`!!! leak: email`), e il dominio si dichiara **una volta per repo** in
   `.kit-tier`, che è committato e vale quindi su ogni clone di ogni persona: una riga
   `allow:` sotto la riga `tier: public`. Se il file non c'è, sono **due** righe, e la prima
   non è facoltativa: un `.kit-tier` di soli `allow:` viene rifiutato e da lì in poi non
   passa nessun commit.

       tier: public
       allow: @<dominio>

   (vedi il passo che attiva gli hook in `templates/org-annex/README.md`.) Non si passa a
   `--no-verify`.
8. **Digli di sbloccare**: dopo `add-gpg-user` il `git pull` non basta, serve `git-crypt
   unlock` sul suo nodo perché i file già clonati compaiano in chiaro. Verificate insieme che
   `ls .git/git-crypt/keys`, dalla radice del suo clone, elenchi ogni chiave che gli hai concesso:
   è il passo che trasforma il diritto in accesso.
9. **Guard e branch**: il suo nodo è una working copy che scrive solo sul proprio branch,
   quindi `scripts/install-main-guard` sui suoi cloni (pre-push che rifiuta `main`), non un
   guard read-only, che bloccherebbe anche i commit che gli chiedi di fare.
10. **L'accesso alle skill del kit**: il passo 11 di `onboarding.md` manda la persona a chiederti
    la sorgente del plugin, e il passo «Il materiale in ingresso» l'indirizzo da cui si clona
    questo kit se lavora con un altro agente, perché le skill sono engine che vivono qui e il kit
    non viaggia con i repo dell'istanza. Quei passi non possono dargliele: la regola di audience
    vieta a un file dell'istanza di nominare un repo che l'istanza non possiede. Plugin e clone
    vengono dallo stesso repository, e la sorgente gliela dai tu, col messaggio della fase 1.
    Il plugin porta tutte e otto le skill, quindi vale anche per un'istanza che non fa ancora
    triage né cura.

    **Se la sorgente è una copia privata del kit, prima di mandare il messaggio verifichi che
    possa leggere quel repository**, invece di presumerlo (il repository di distribuzione è
    pubblico e non lo chiede): in un'org dove le due liste coincidono ci può già accedere, ma è una proprietà di
    quell'org e non del kit. Senza lettura, `claude plugin marketplace add` esce 1 con un errore
    d'autenticazione. Se non può leggerlo, l'accesso lo concede chi
    amministra quel repository: tu, se il kit lo ospiti tu, con lo stesso gesto con cui lo hai
    aggiunto ai repo dell'istanza al passo 1; altrimenti lo chiedi a chi te lo ha dato. L'accesso
    al kit è in sola lettura e non gli concede niente sui repo dell'istanza.

## Offboarding

**git-crypt non sa revocare.** Non è una limitazione sulla history: non esiste proprio il
comando. `rm-gpg-user` risponde "not yet implemented" e l'help elenca solo `add-gpg-user` e
`unlock`. Chi è stato key holder ha già la chiave simmetrica nel suo clone sbloccato, e
quella chiave non cambia perché tu cancelli qualcosa. Quindi l'offboarding non è un
comando, è una sequenza in cui ogni passo protegge una cosa diversa.

Se la persona è il content owner di un function repo, nella sezione «Content ownership» di quel
repo la riga si riscrive con il nome di chi subentra: cambia la risposta per ogni documento che non
ne dichiara una propria. Se la persona figura nella chiave `owner:` di qualche documento, quei
documenti vanno a chi li aggiorna da adesso, altrimenti risultano di chi se n'è andato e nessuno
strumento lo segnala. Li trova, in ogni function repo:

```sh
git grep -lE "^owner: *[\"']?<Nome Cognome>"
```

1. **Rimozione dai team del remote.** È l'unico passo che ferma davvero l'accesso ai
   commit **futuri**: senza permessi non fa più pull. Farlo per primo.
2. **Rotazione dei segreti presso i servizi** (API key, token, password dei portali) sotto
   ogni chiave che aveva: le sue righe nella tabella dei key holder dicono quali (colonna «Repo
   e chiave»), e per ciascuna la tabella «Chiavi» dell'access matrix dà la lista nella colonna
   «All'uscita si ruota», named key comprese. La rotazione è l'unico passo che protegge il
   **passato**: la history resta cifrata con la chiave che ha, e la può leggere nella copia che
   si è portata via. Se non ruoti, l'offboarding è cosmetico.
   Se era il **delegante** di una credenziale delegata (tabella dei servizi), quella va
   riautorizzata da un'altra persona, e dove la piattaforma non documenta che cosa succede al
   token si pianifica come se smettesse di funzionare. Se teneva un login della tabella «Owner e break-glass»
   (un owner, o chi custodisce l'accesso d'emergenza), quei login si cambiano presso i servizi,
   e gli si toglie l'accesso al password manager degli owner: stanno fuori da ogni chiave, e
   nessun'altra riga li elenca.
3. **Riga del key holder rimossa dalla tabella dell'access matrix**, con la data. Il
   fingerprint serve qui e per il passo 4: è il nome del FILE da togliere, non
   l'argomento di un comando.
4. **Solo se serve che il contenuto futuro sia illeggibile anche a chi conserva una copia
   del repo**: rotazione della chiave di default del repo, con la ricifratura dei file già
   versionati. Vale contro chi esce, e solo finché nessuno cifra per lui con la chiave vecchia: non
   contro chi la chiave vecchia l'ha avuta e resta, che la tiene, nella storia o nel file esportato,
   e può cifrare con lei, né contro chi ha la nuova e la passa. Lì è una richiesta (la guida dice
   contro chi vale, per gradi). È
   un'operazione pesante e va detta per quello che è: si annuncia e si coordina con
   gli altri key holder della chiave di default, e con le persone a cui la concede un branch del
   remoto, anche uno che si chiude, se la devono avere, perché da lì possono aver sbloccato con la
   chiave vecchia, e a chi l'ha avuta così e non la deve avere si chiede di non cifrare più con lei; i
   branch aperti che cambiano o aggiungono file
   della chiave di default, o che concedono o tolgono la chiave di default a qualcuno, si mergiano o si chiudono
   prima, e chi resta e riceve la chiave di default rientra con
   una sequenza precisa, perché un pull su un clone sbloccato con la chiave vecchia può fermarsi a metà.
   La procedura, il controllo che prova che la chiave è cambiata e che i file sono ricifrati, quello
   che, a rotazione arrivata su `main`, prova che nessuna concessione con la chiave vecchia ci è
   arrivata insieme a lei, e il rimando alla sequenza di rientro stanno in un posto solo, `docs/encryption.md`, sezione
   «Revocare», passo 4, e qui non si ricopiano. La history
   resta comunque leggibile con la vecchia chiave: il passo 2 non diventa opzionale.
   **Questo passo vale per la chiave di default.** Per la chiave dei `.confidential.` il gesto è
   `scripts/crypt-access revoke <repo> <fingerprint>`, che la cambia, la dà a chi resta e ricifra i
   file: che cosa toglie, e che cosa no, sta in `docs/encryption.md`, «Dare, provare e togliere la
   chiave `confidential`». Su un'altra named key la sequenza non è mai stata eseguita, e qui non si
   prescrive: per chi ne aveva una il passo che protegge è il 2.

Cancellare il solo file della chiave senza fare il passo 4 rende la roster veritiera e
**non revoca niente**: è una scrittura contabile, utile, ma non è sicurezza.

## Manutenzione dei due file

Quando questo kit aggiorna `templates/org-annex/umbrella/onboarding.md`, le istanze hanno
una copia vecchia: ricopiarla è parte dell'aggiornamento, come per ogni altro file del
template. La copia nell'istanza porta in fondo la data del template da cui deriva.
