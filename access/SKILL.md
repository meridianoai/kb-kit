---
name: access
description: >-
  Dà, consegna, prova e toglie l'accesso ai file `.confidential.` di una kb, a una persona o a un
  agente, con `scripts/crypt-access`: l'identità GPG di un agente, la chiave registrata su un
  branch, la prova da un clone che resta bloccato, e la revoca, che cambia la chiave e ricifra i
  file. I comandi che mostrano una chiave o una passphrase li lancia la persona nel suo terminale,
  mai l'agente. Non dà la chiave di default, quella dei `.secret.`, non accende il secondo livello
  di cifratura e non unisce PR.
when_to_use: Quando chi possiede una kb dice «dai a questo agente l'accesso ai file riservati», «fai leggere i confidential a questa persona», «togli l'accesso a», «chi può leggere i confidential?»; quando un agente che ha ricevuto la chiave deve leggere un file `.confidential.`. NON per la chiave di default né per l'uscita di una persona dall'organizzazione (la guida è `docs/onboarding-owner.md`), NON per accendere il secondo livello (`docs/encryption.md`), NON per cercare file in chiaro (`scripts/crypt-audit`).
---

# kb:access

Chi possiede una kb decide che una persona o un agente apra i file `.confidential.`, e non i
`.secret.`. Questa skill porta la decisione fino in fondo, e la disfa quando serve. Il lavoro lo fa
`scripts/crypt-access`, la cui intestazione è il contratto: che cosa promette, contro chi, e con
quali uscite. Come funzionano i due livelli e che cosa una revoca non può fare lo dice
`docs/encryption.md`, che qui non si ricopia.

**Lo strumento** si trova dal path reale della cartella di questa skill:
`<realpath della cartella>/../scripts/crypt-access`. Qui sotto è `crypt-access`.

## Le regole che non hanno eccezioni

1. **Non lanci mai un comando che mostra un segreto, e non ne leggi l'uscita.** `crypt-access
   handoff` e il file che `identity` scrive li apre la persona, in un terminale suo. Non li fai
   incollare nella sessione, e non proponi di passarli in una chat, in una issue o in un file del
   repo. Se un segreto compare nella sessione, dillo: quell'identità è bruciata. Si toglie con
   `revoke` da ogni repo dove è registrata, e l'agente ne riceve una nuova, con un altro slug.
2. **Dare e togliere sono decisioni di chi possiede la kb.** Prima di `grant` e di `revoke` ripeti
   chi, quale repo e che cosa ne segue, e aspetti un sì.
3. **Il commit va su un branch, e in un'organizzazione su una PR** che unisce un maintainer:
   tocca `.git-crypt/`, e con una revoca `.gitattributes`. Tu non la unisci. Su una kb personale
   senza PR la persona fa `git merge --ff-only` da `main`.
4. **La riga nell'access matrix è parte del gesto**: chi, quale chiave, fingerprint, data. git-crypt
   registra fingerprint e non persone, quindi senza la riga nessuno sa più di chi sono. Il file sta
   nell'umbrella, o nella radice di una kb personale: se è un altro repo, è un secondo commit lì.
5. **Una modifica alle chiavi per volta.** Prima di `grant` o `revoke` nessun'altra PR del repo tocca
   `.git-crypt/`. Se la tua va in conflitto con `main`, il conflitto non si risolve: si butta il
   branch. Se era una `revoke`, si toglie dal clone la sola chiave che ha creato, `git-crypt lock -k
   confidential-<n>`, col nome che ha stampato: mai `lock -a`, che le cancella tutte, anche una che sta solo
   lì. Poi si aggiorna `main`, `git-crypt unlock`, e si rilancia il comando.

## Prima di cominciare

Dalla radice di un clone sbloccato della persona, aggiornato e senza modifiche in corso:

```sh
crypt-access list .
```

Se risponde che il secondo livello non è acceso, fermati: lo accende la persona, con la sezione
«Accendere il secondo livello» di `docs/encryption.md`. Poi un branch nuovo da `main`: su `main` lo
strumento non scrive.

## Dare l'accesso a una persona

1. La persona manda la chiave pubblica, e il fingerprint **su un canale diverso**. Chi possiede la
   kb importa la prima (`gpg --import <file>`), confronta il secondo, e certifica nel suo terminale,
   perché gpg chiede la passphrase: `gpg --lsign-key <fingerprint>`.
2. `crypt-access grant . <fingerprint>`.
3. Il push, la PR, e la riga nell'access matrix.
4. A PR unita, `crypt-access list .` su `main` lo elenca. Chi ha ricevuto la chiave fa `git pull` e `git-crypt unlock` nel suo clone.

## Dare l'accesso a un agente

**Da dire prima**: chi controlla la macchina dell'agente ha la stessa chiave, quindi la riceve
l'istanza intera. Apre tutti i `.confidential.` di quel repo, comprese le versioni passate cifrate
con la chiave in uso: quelle di prima di una revoca no.

1. `crypt-access identity <slug> "<nome>" <email>` crea l'identità e stampa il fingerprint e il path
   del file. Lo puoi lanciare tu; il file non lo apri. La persona ne mette una copia nel gestore di
   password.
2. La persona, nel suo terminale: `gpg --lsign-key <fingerprint>`.
3. `crypt-access grant . <fingerprint>`, il push, la PR, la riga nell'access matrix. A PR unita,
   `crypt-access list .` su `main` lo elenca.
4. La persona, nel suo terminale: `crypt-access handoff <slug>`. Stampa due valori,
   `KB_AGENT_GPG_KEY` e `KB_AGENT_GPG_PASSPHRASE`, che vanno nel gestore di segreti della macchina
   dell'agente.
5. Sulla macchina dell'agente la chiave si importa una volta:
   `printf %s "$KB_AGENT_GPG_KEY" | base64 -d | gpg --batch --import`. Da lì in poi serve la sola
   passphrase.

## Provare che funziona

Dal clone di chi ha ricevuto l'accesso, a PR unita e dopo `git pull`:

```sh
crypt-access read . <file>.confidential.md >/dev/null && echo aperto
git ls-files '.git-crypt/keys/default/0/<fingerprint>.gpg'   # vuoto: non è registrato per i .secret.
crypt-access check .                                   # chiuso, uscita 0: per un agente
```

Il secondo comando guarda i registrati: chi avesse avuto anche la chiave di default **esportata** in un
file aprirebbe i `.secret.` senza comparire lì, e lo sa solo chi gliel'ha data. Il clone di un agente resta **bloccato**: non fa `git-crypt unlock`, e legge un file alla volta con
`read`, che non scrive niente sul disco. Per una persona, che sblocca, `check` risponde «aperto», ed
è giusto così.

## Se sei tu l'agente che ha ricevuto la chiave

`crypt-access read <repo> <file>`, col path dalla radice del repo. Ciò che stampa è riservato: non
lo scrivi in un file, in una pagina in chiaro, in un commit, in una issue o in una PR, e in una chat
riporti solo ciò che chi chiede può sapere. `read` legge ciò che git ha nel clone: prima `git pull`.
Un file `.confidential.` da un clone bloccato non lo modifichi: lo chiedi a chi ha il clone sbloccato.

## Togliere l'accesso

**Da dire prima**: da quando i commit arrivano su `main` chi esce non apre più i file ricifrati, né
quelli cifrati dopo con la chiave nuova. **La storia, e ciò che ha già letto, restano suoi**: ciò che
si può cambiare, una password o un numero di carta, si cambia. Se esce dall'organizzazione, prima di
tutto gli si toglie l'accesso al repository.

1. Si uniscono o si chiudono i branch aperti che toccano un `.confidential.` o il `.gitattributes`:
   uniti dopo, portano file cifrati con la chiave di prima.
2. `crypt-access list .`, e chi possiede la kb conferma anche chi **resta**: riceve la chiave nuova.
   Se escono in più di uno, tutti tranne uno si tolgono con `git rm` del loro
   `.git-crypt/keys/<chiave>/0/<fingerprint>.gpg` e un commit; `revoke` si lancia sull'ultimo.
3. `crypt-access revoke . <fingerprint>`. Crea una chiave nuova (`confidential-2`, poi `-3`), la dà a
   chi resta e ricifra i file, in due commit (uno, se non ce n'è da ricifrare) che vanno sulla stessa PR. Se qualcosa non torna, il
   branch torna com'era e il messaggio dice perché; se non ci è riuscito, dice anche quello, e il
   commit di partenza. Fermato con un altro segnale che Ctrl-C o un `kill` semplice, come `kill -9`, non rimette a posto niente. Mentre gira, in quel clone non si lavora. Il push, la PR; nell'access matrix via la riga di
   chi esce, e il nome nuovo della chiave nelle altre.
4. A PR unita, chi resta fa `git pull` e `git-crypt unlock`; un agente che legge con `read` fa solo
   `git pull`. Fino ad allora chi resta non committa file `.confidential.`: dopo il
   `pull` e prima dell'`unlock` entrerebbero in chiaro, e li ferma solo l'hook. Chi ha una chiave
   esportata, come un job, riceve quella nuova. Un branch rimasto aperto si porta avanti dopo
   l'`unlock`, con un merge di `origin/main` o con un rebase; se gli hook del repo sono di una versione del
   kit precedente il merge può essere rifiutato con `tampered`, e allora si usa il rebase. Se porta un file
   `.confidential.` non si porta avanti in nessuno dei due modi: la modifica si rifà da `main`, dopo l'`unlock`.
5. La prova, da un clone nuovo di `main`: `crypt-access list .` non elenca più chi è uscito, e dopo
   `git-crypt unlock` `python3 <kit>/scripts/crypt-audit . --index` dice «0 rilievi». Si rifà quando si
   unisce un branch nato prima della revoca, e quando a qualcuno `git pull` o `unlock` si ferma con
   `encrypted file has been tampered with!`: c'è un file cifrato con la chiave di prima, che chi è
   uscito legge. Lo si ricifra come dice `docs/troubleshooting.md`, alla voce sul file che la sua chiave
   non apre, nominando solo quel file: dopo un `unlock` fermato a metà altri sul disco sono ancora
   cifrati, e un `git add` li cifrerebbe due volte senza che l'audit lo dica. Quel clone poi si butta.
6. Se era un agente, e in nessun altro repo la sua identità serve ancora: il file della sua identità si
   cancella, e dalla sua macchina si tolgono i due valori e la chiave importata. Il solo
   `--delete-secret-and-public-key` lascia sul disco la sottochiave, quindi prima si toglie quella (un
   `No secret key` è la chiave principale, che lì non c'è mai stata):

   ```sh
   gpg --with-colons --with-keygrip --list-secret-keys <fingerprint> | awk -F: '/^grp/{print "DELETE_KEY --force " $10}' | gpg-connect-agent
   gpg --batch --yes --delete-secret-and-public-key <fingerprint>
   ```

   Se l'accesso va tolto ovunque, prima un `revoke` in ogni repo.
