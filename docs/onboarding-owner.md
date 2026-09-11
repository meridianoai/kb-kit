# Onboarding di un collaboratore — procedura dell'owner

A chi serve: a **chi istanzia e detiene le chiavi**. La procedura complementare, quella
che la persona esegue sul suo nodo, e' un file diverso: `onboarding.md` nell'handbook
dell'org, che ogni istanza materializza dal template `templates/org-annex/umbrella/`.

Sono due file perche' sono due audience: chi viene onboardato non ha questo kit, e per la
regola di audience non puo' ricevere un rimando a un documento che non possiede. La
duplicazione qui non c'e': i due file contengono cose diverse.

Questa procedura **resta nel kit e non viene materializzata nelle istanze**: contiene passi
che esegue solo chi detiene le chiavi. L'assenza pero' va dichiarata dove qualcuno la
cerchera', cioe' nell'access matrix dell'org: il template ne porta gia' la riga.

Prerequisito: `access-matrix.md` dell'org aggiornata (ruoli x repo x servizi), PRIMA di
toccare credenziali.

## Due fasi

**Fase 1** (lettura) si puo' fare subito: team, clone, identita' git, chiave. **Fase 2**
(scrittura) concede segreti e branch. Tenerle separate non e' burocrazia: la fase 1 e'
l'unico momento in cui una persona legge davvero l'handbook, perche' non ha ancora niente
da fare, ed e' quando si verifica la catena delle chiavi senza fretta. Si accorpano quando
il collaboratore e' gia' pratico e il tooling non e' in movimento.

## Fase 1 — quello che fai tu

1. **GitHub**: aggiungi la persona ai team dei soli repo del suo ruolo (il contenuto si
   scopa per-repo). L'handbook (repo root) lo clonano tutti.
2. **Rimandalo a `onboarding.md`** dell'handbook: e' dentro il repo che ha appena clonato,
   quindi puo' seguirlo per intero senza chiedere niente.
3. Nessuna chiave in questa fase. I file cifrati restano blob illeggibili nel suo working
   tree: e' normale, ed e' scritto nel suo file.

## Fase 2 — concessione dell'accesso ai segreti

4. **Verifica la chiave PRIMA di usarla.**
   - Deve avere una **sottochiave di cifratura**:
     `gpg --list-keys --with-subkey-fingerprint <id>` deve mostrare una riga `[E]`. Senza,
     `git-crypt add-gpg-user` fallisce, e te ne accorgi a meta' procedura.
   - **Riscontra il fingerprint su un canale diverso** da quello che ha portato la chiave
     pubblica. Se viaggiano insieme la verifica e' circolare: avresti verificato che il
     file corrisponde al fingerprint, non che il fingerprint venga dalla persona giusta.
5. **Certifica localmente**: `gpg --lsign-key <fingerprint>`. gpg rifiuta di cifrare verso
   una chiave non certificata, quindi senza questo passo il comando dopo fallisce.
   - La firma locale chiede la passphrase, quindi **serve un TTY**: su una sessione SSH non
     interattiva pinentry muore con "Inappropriate ioctl for device".
   - **Da non fare**: alzare l'ownertrust a *ultimate* per evitare la passphrase. Funziona,
     ma afferma una cosa molto piu' larga, cioe' che quella chiave e' autorizzata a
     validarne altre nella tua web of trust.
6. **Concedi**: `git-crypt add-gpg-user <fingerprint>` su ogni repo a cui ha diritto ai
   segreti (niente file-chiave in circolazione; l'alternativa `git-crypt export-key` +
   unlock sul suo nodo va bene solo se cancelli il file su entrambi i lati).
   - Il comando **crea da solo un commit su `main`**: con `scripts/install-main-guard`
     attivo serve il bypass consapevole (`REVIEW_GATE_OK=1 git push`).
   - **Decisione, non dettaglio**: da questo momento la persona decifra **tutta la
     history**, non solo i commit successivi. Se il repo contiene materiale che non deve
     vedere, la strada e' un altro repo o una named key, non la fiducia.
7. **Registra il key holder** nella tabella dell'access matrix (fingerprint, persona, UID,
   repo, data), subito, non dopo: il repo memorizza solo il fingerprint e l'associazione
   con la persona vive solo nella tua keyring, che e' esattamente lo stato che non
   sopravvive a un cambio macchina o a un offboarding.
   Se hai attivato gli hook, la UID della chiave porta un indirizzo del dominio dell'org
   e il privacy guard rifiuta il commit: si dichiara **una volta per repo** in `.kit-tier`,
   che e' committato e vale quindi su ogni clone di ogni persona. Sono **due** righe, e la
   prima non e' facoltativa: un `.kit-tier` di soli `allow:` viene rifiutato e da li' in poi
   non passa nessun commit.

       tier: public
       allow: @<dominio>

   (vedi il passo che attiva gli hook in `templates/org-annex/README.md`.) Non si passa a
   `--no-verify`.
8. **Digli di sbloccare**: dopo `add-gpg-user` il `git pull` non basta, serve `git-crypt
   unlock` sul suo nodo perche' i file gia' clonati compaiano in chiaro. Verificate insieme
   che legga davvero un file cifrato: e' il passo che trasforma il diritto in accesso.
9. **Guard e branch**: il suo nodo e' una working copy che scrive solo sul proprio branch,
   quindi `scripts/install-main-guard` sui suoi cloni (pre-push che rifiuta `main`), non un
   guard read-only, che bloccherebbe anche i commit che gli chiedi di fare.
10. **Il clone del kit, se questa istanza fa triage**: il passo «Il materiale in ingresso» di
    `onboarding.md` manda la persona a chiederti l'URL da cui si clona questo kit,
    perche' la skill che esegue il triage e' un engine che vive qui e il kit non viaggia con i
    repo dell'istanza. Quel passo non puo' dargli l'URL: la regola di audience vieta a un file
    dell'istanza di nominare un repo che l'istanza non possiede. Quindi glielo dai tu, e
    **verifichi che sia fra i collaboratori di questo repo** invece di presumerlo: in un'org
    dove le due liste coincidono ci puo' gia' accedere, ma e' una proprieta' di quell'org e non
    del kit. Se non lo e', aggiungilo con lo stesso gesto con cui lo hai aggiunto ai repo
    dell'istanza al passo 1: l'accesso al kit e' in sola lettura e non gli concede niente qui. Se l'istanza non ha un `triage.json`, il triage non lo usa e non c'e' niente da
    dare.

## Offboarding

**git-crypt non sa revocare.** Non e' una limitazione sulla history: non esiste proprio il
comando. `rm-gpg-user` risponde "not yet implemented" e l'help elenca solo `add-gpg-user` e
`unlock`. Chi e' stato key holder ha gia' la chiave simmetrica nel suo clone sbloccato, e
quella chiave non cambia perche' tu cancelli qualcosa. Quindi l'offboarding non e' un
comando, e' una sequenza in cui ogni passo protegge una cosa diversa.

1. **Rimozione dai team del remote.** E' l'unico passo che ferma davvero l'accesso ai
   commit **futuri**: senza permessi non fa piu' pull. Farlo per primo.
2. **Rotazione dei segreti presso i servizi** (API key, token, password dei portali) di
   ogni repo a cui aveva la chiave. E' l'unico passo che protegge il **passato**: la
   history resta cifrata con la chiave che lui ha, e la puo' leggere nella copia che si e'
   portato via. Se non ruoti, l'offboarding e' cosmetico.
3. **Riga del key holder rimossa dalla tabella dell'access matrix**, con la data. Il
   fingerprint serve qui e per il passo 4: e' il nome del FILE da togliere, non
   l'argomento di un comando.
4. **Solo se serve che il contenuto futuro sia illeggibile anche a chi conserva una copia
   del repo**: rotazione della chiave del repo. E' un'operazione pesante e va detta per
   quello che e': si cancella `.git-crypt/keys/default/0/<FINGERPRINT>.gpg` (e le altre
   chiavi), si rifa' `git-crypt init` con una chiave nuova, si riaggiungono uno per uno i
   key holder rimasti e si ricommittano i file cifrati, che vengono ricifrati. Ogni altro
   collaboratore deve rifare `unlock`, quindi va coordinata. La history resta comunque
   leggibile con la vecchia chiave: il passo 2 non diventa opzionale.

Cancellare il solo file della chiave senza fare il passo 4 rende la roster veritiera e
**non revoca niente**: e' una scrittura contabile, utile, ma non e' sicurezza.

## Manutenzione dei due file

Quando questo kit aggiorna `templates/org-annex/umbrella/onboarding.md`, le istanze hanno
una copia vecchia: ricopiarla e' parte dell'aggiornamento, come per ogni altro file del
template. La copia nell'istanza porta in fondo la data del template da cui deriva.
