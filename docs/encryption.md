# La cifratura: la tua chiave, quelle degli altri, sbloccare, revocare

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi deve concedere a qualcuno l'accesso ai file cifrati di un repo, a chi deve
ottenerlo, e a chi deve toglierlo. È il documento che mette in fila il **meccanismo** che i due
lati eseguono, e che nel kit vive in due file scritti per due audience diverse.

## Che cosa protegge la cifratura, e contro chi

È la domanda da cui si parte, perché decide che cosa si cifra.

Su un repo **privato**, la cifratura protegge da un accesso al **remote** — un forge compromesso,
un collaboratore aggiunto per errore, un fork — e da chi lavora sul repo senza la chiave. **Non
protegge da chi nel team la chiave ce l'ha.**

**Il prezzo va nominato prima di decidere**: chi non ha la chiave non legge quel materiale, e
quindi non può nemmeno triaggiarlo. Cifrare ciò che il team deve leggere paga un costo certo
contro un rischio che non è quello.

**Il presidio contro la diffusione va dove la diffusione avviene**, cioè alla **pubblicazione** —
un sito, un'app, un allegato, un dataset consegnato a un servizio esterno — non all'ingresso e non
a ogni commit.

**La soglia la dichiara ogni function repo nel proprio `CLAUDE.md`**, e non questo kit: quale dato
personale sia contenuto di lavoro e quale sia materiale che lì non dovrebbe stare dipende
dall'audience di quel repo, e l'audience la conosce chi la dichiara nell'access matrix. Il testo
che comanda sta in `templates/org-annex/function-repo/CLAUDE.md`, sezione «Dato personale: la
soglia di questa org»; nell'istanza lo stesso testo vive nel `CLAUDE.md` di ciascun function repo,
insieme alla soglia vera di quell'org, che è la parte da adattare.

## Che cosa si cifra: il singolo file, con due livelli nel nome

**Il default consigliato è cifrare il singolo file e lasciare in chiaro il resto.** Il motivo è chi
ci aiuta senza avere la chiave, un agente AI o una persona: più contesto legge, meglio lavora, e di
ciò che non può aprire sa che esiste e lo chiede a chi può. Di una cartella cifrata per intero gli
restano solo i nomi dei file: perde anche tutto ciò che riservato non è.

Il livello sta nel nome del file, in qualunque cartella, e l'estensione vera resta in fondo, quindi
vale anche su un binario, come il file di una credenziale (`certificato.secret.p12` è coperto, `certificato.secret` no).
Un documento riservato che non è testo in git non entra: sta in un archivio, e qui la sua riga va in un elenco cifrato
([organization.md](organization.md), «Gli archivi»):

| nome | chi lo apre in una kb personale | chi lo apre in un'org | chiave |
|---|---|---|---|
| `*.secret.*`, `secrets.md` | chi ha la chiave di default del tier: di norma solo chi possiede la kb | chi ha la chiave di default del repo | default |
| `*.confidential.*` | in più, gli agenti e le persone che sceglie | in più, le persone o gli agenti che l'access matrix indica | la named key `confidential` (`confidential-2` e così via dopo una revoca); finché non esiste, la default |
| ogni altro | chi legge il repo | chi legge il repo; `.mcp.json` fa eccezione, e sta sotto la default | nessuna |

I nomi vengono dalle classificazioni statunitense ed europea dei documenti, dove *secret* sta sopra
*confidential*. Una credenziale è sempre `.secret.`, mai `.confidential.`; e chi ha la chiave di default
la legge, quindi la default si dà solo a chi ha titolo a quelle credenziali (`access-matrix.md`).

**Il secondo livello nasce spento.** I template portano il pattern `*.confidential.*` sotto la chiave
di default: un file con quel nome è protetto quanto un `.secret.`, e la seconda chiave si crea quando
serve a qualcuno (sezione «Accendere il secondo livello»). Da quel momento va data **anche a chi ha
già la default**, che da sola i `.confidential.` non li apre più. Un repo nato prima che il
template portasse quella riga può non averla: se `git check-attr filter -- x.confidential.pdf`
risponde `unspecified`, un file così entrerebbe in chiaro.

**Il prezzo, che va letto prima di scegliere.** Ciò che è in chiaro lo legge chiunque arrivi al repo,
compresi chi ospita il remote e il fornitore del modello che ci lavora. E un file sensibile salvato
senza il livello nel nome entra in chiaro. Dove il repo ha dichiarato l'area sensibile il commit lo
rifiuta, sui soli cloni con gli hook del kit attivi, tranne le pagine `.md` se la dichiarazione le lascia fuori (sezione «Dichiarare un'area
sensibile»); per chi scrive senza un clone, in un'istanza di org, lo segnala il controllo sul forge, quando è già entrato. **Una password o un
token scritti dentro una nota in chiaro il commit non li riconosce**: guarda il nome del file, l'area e le chiavi private con
l'intestazione. In un'istanza di org il controllo sul forge riconosce dopo, quando è già entrato, un token o una chiave con una forma nota; una password
in una frase non la riconosce nessuno (`docs/hosting.md`, «Quali segreti riconosce»).

**Ciò che è cifrato si dichiara in chiaro**, o chi non ha la chiave non sa che cosa chiedere. Una cosa
che dura (una persona, una pratica, un contratto) ha una scheda in chiaro che dice quale file
riservato esiste, a che livello, che cosa contiene per categoria e quando serve. Il **nome** di un
file cifrato si legge in chiaro, e con lui la data e l'autore del commit: dice la categoria, mai il
fatto. `visita-specialistica.confidential.md` va bene, un nome che porta la diagnosi l'ha già detta. Se la soglia
del repo vieta i nomi di persona nelle pagine in chiaro, vale la soglia: la scheda dice la categoria.
Se una regola di `.frontmatter-rules` prende la cartella delle schede, prende anche le parti cifrate in
`.md` che ci stanno accanto: quelle senza frontmatter si tolgono con una riga `!<glob>` (`docs/curation.md`, passo 3).

**Sono consigli, e chi istanzia può scegliere altro**, scrivendolo nella soglia del proprio
`CLAUDE.md`. Le scelte che si incontrano, con ciò che ciascuna lascia leggibile a chi non ha chiavi:

| scelta | che cosa resta leggibile |
|---|---|
| due livelli per file (consigliata) | tutto il resto, e chi ha la sola `confidential` apre anche quel livello |
| il solo `.secret.` | tutto il resto; un aiuto autorizzato a metà strada non è possibile |
| solo le credenziali, e i documenti d'identità | anche nomi, indirizzi, telefoni e contenuti delicati: va scelto sapendolo |
| una cartella intera | solo i nomi dei file; è un'eccezione, per un'area di cui nemmeno il contesto va mostrato |

Per una cartella intera la riga in `.gitattributes` (`<cartella>/** filter=git-crypt diff=git-crypt
-text`) si aggiunge prima di quelle dei livelli, nel commit che crea la cartella, e lo stesso con la
chiave `confidential` (o `confidential-2` e così via, dopo una revoca). Con un'altra chiave va dopo: messa
prima, un `.secret.` lì dentro prende la chiave di default. Chi rinuncia al
secondo livello lascia dov'è la riga `*.confidential.*` del template e non crea la chiave: non deve
togliere niente, e né `template-check` né `crypt-audit --index` segnalano queste scelte. Tre cose invece si
segnalano: una riga del template **tolta** (`template-check`); un `.gitattributes` dentro quella cartella, che la riga
cifrerebbe con tutto il resto (`crypt-audit --index`, `REGOLE CIFRATE`, più sotto); e un file `.secret.` che la riga della
cartella mette sotto la chiave `confidential` (il commit, il controllo sul forge e `crypt-audit --index`), perché il suo nome chiede la
cerchia più stretta.

## Dichiarare un'area sensibile

Nessuno strumento può sapere che un PDF è riservato, ma chi possiede il repo sa in quali cartelle i
documenti lo sono quasi sempre. Lo dichiara nel `.gitattributes`, con l'attributo `kit-sensitive`:

```
finance/**       kit-sensitive
finance/**/*.md  -kit-sensitive
```

Da quel momento, sui cloni con gli hook del kit attivi, un file che entrerebbe in chiaro in quella
cartella ferma il commit, finché non porta il livello nel nome (un file vuoto e un link simbolico no: il
controllo non li guarda). La seconda riga lascia fuori le pagine
`.md`, cioè le schede in chiaro che dicono che cosa c'è: una pagina `.md` riservata, senza il livello nel
nome, lì passa. Senza la seconda riga si fermano anche le schede. I file di git (`.gitattributes`,
`.gitignore`, `.gitkeep`) non contano. Il pattern finisce con `/**`: `finance/` da solo non prende nessun
file, e nessuno lo segnala; quanti file sono presi lo dice l'ultima riga di `crypt-audit --index`. Vince
l'ultima riga che prende il path, come per la cifratura, quindi un'eccezione si scrive sotto: `finance/listini/** -kit-sensitive`. **L'attributo non
cifra niente**: a cifrare sono le righe dei livelli. E chi scrive un `.git/info/attributes`
sul proprio clone, che git non versiona e fa vincere sul `.gitattributes`, cambia lì la risposta del commit. Ed è una scelta: senza nessuna riga così il controllo
non guarda nessuna cartella.

**Il commit rifiuta anche quattro cose senza che il repo dichiari prima niente**: un nome che dice un livello, o
ci somiglia (`x.SECRET.md`, `x.secret`, `x.secret (1).md`, `x.secret1.md`, `x-secret.md`, `secrets.yaml`), e che nessun pattern cifra; un
testo che era cifrato e che entrerebbe in chiaro sotto un nome senza livello (sezione «Togliere il livello a un file»); un
`.secret.` finito sotto la chiave `confidential`, o `confidential-2` e così via; un file cifrato con una chiave diversa da quella che il
`.gitattributes` gli assegna, dove il clone ha la chiave per accorgersene. Un nome così che riservato non è si cambia, o
si dichiara con una riga `/<path> -filter`, scritta come dice `docs/troubleshooting.md` se il path ha uno spazio, un tab, un a capo, `[`, `*`, `?`, `"` o `\`; in un'area sensibile la
riga è `/<path> -filter -kit-sensitive`. La `/` davanti ci vuole: senza, la riga per un file della radice
toglie la cifratura a ogni file con quel nome, anche dentro una cartella cifrata. Non riconosce un errore di
battitura nel livello (`x.confidental.md`), né la parola in un altro punto del nome (`secret-contratto.pdf`,
una cartella `secret/`). E dove git ignora le maiuscole, di norma su macOS e Windows, `x.SECRET.md` entra
cifrato, ma chi lo riceve su Linux non lo legge: lì lo trova il controllo qui sotto.

**Tutto il repo, e non il solo commit**, lo guarda `scripts/crypt-audit` del kit:

```sh
python3 <kit>/scripts/crypt-audit <repo> --index
```

Va eseguito dopo aver dichiarato un'area e aver fatto `git add .gitattributes`, perché legge ciò che è pronto
per il commit e non il file sul disco, e gli hook non dicono niente dei file che c'erano già.

Per ciò che arriva dal sito del forge, dall'API o dalla chat, che dagli hook non passa, un'istanza di org ha il
controllo sul forge: fa le stesse domande del commit, tranne quella sulla chiave che apre un file e quella sul testo che era cifrato, su ciò che ogni PR e ogni push su
`main` aggiungono o cambiano (tranne quelli fatti col `GITHUB_TOKEN` di un workflow), e sui `.secret.` che una riga nuova mette sotto la chiave `confidential`. Rileva e non previene: quando è rosso il file è già nella storia
(`docs/hosting.md`). E legge le regole anche dal `main` di prima, quindi un'eccezione arriva su `main` prima del
file che assolve. Una kb personale quel controllo non ce l'ha: lì il comando qui sopra va lanciato ogni tanto.

Un documento riservato che `--index` trova in chiaro si rinomina col suo livello, ma le versioni già nella storia restano leggibili a chi ha
il repo: se portava una credenziale, la credenziale si cambia. Elenca anche i file cifrati che nessun
pattern dichiara (`SENZA PATTERN`), che chi clona riceve illeggibili, e quelli col livello
nel nome che nessuna pagina in chiaro nomina: questo secondo elenco è un avviso, non cambia l'uscita, e non
guarda le cartelle cifrate per intero finché non ci sta una pagina in chiaro. È anche un indizio e non una prova:
cerca il nome nel testo delle pagine, quindi può tacere su un file, per esempio fra due che si chiamano allo
stesso modo in cartelle diverse, e può elencarne uno che una pagina descrive con altre parole. Il rimedio per il primo è `git mv` a un
nome col livello della chiave che lo ha cifrato (`x.SECRET.md` diventa `x.secret.md`) e un commit; poi si
cancella la copia sul disco, e da un clone con la chiave `git checkout -- <file>` la rimette leggibile. Per gli altri
rilievi, tranne `CHIAVE VECCHIA` e `REGOLE CIFRATE`, il rimedio è quello del messaggio gemello del pre-commit, in `docs/troubleshooting.md`. `CHIAVE
VECCHIA` il pre-commit non la chiede, e il suo rimedio è qui sotto: si cerca ogni volta che si unisce un branch nato prima di una revoca. Il controllo funziona da un clone senza
chiave, dove però non può provare con quale chiave è cifrato un file; la riga in fondo dice su quanti
l'ha provato. Della storia guarda una cosa sola, se un testo in staging era cifrato: un file già in chiaro in
un commit di prima non lo cerca.

`CHIAVE VECCHIA` è un file che il `.gitattributes` tiene ancora sotto la chiave di prima di una revoca, oppure un
`.gitattributes` con una riga che la nomina, anche se sotto non c'è ancora nessun file: il primo che ci nasce lo
aprirebbe chi è uscito. In questo secondo caso basta cambiare la riga, e un commit. Con dei file sotto, il rimedio
si fa da un clone sbloccato, coi file leggibili sul disco: nella riga che li prende si scrive l'ultima
chiave nata, che è quella che il rilievo nomina per seconda. La riga può stare nel `.gitattributes` della radice o in quello di una
sottocartella: `git check-attr filter -- <file>` dice quale chiave vale, e deve rispondere col nome nuovo. Poi si
nominano **tutti i file che il controllo ha elencato**, `.gitattributes` a parte:

```sh
git add -- <ogni .gitattributes cambiato>
git rm -q --cached -- <file>...               # li toglie dall'indice, sul disco restano
git commit -m "Via le versioni sotto la chiave di prima"
git add -- <file>...
git commit -m "Gli stessi file sotto la chiave in uso"
```

Si finisce rilanciando il controllo da quel clone, che ha le chiavi. Cambiata la riga, `CHIAVE VECCHIA` sparisce anche
se un file non è stato ricifrato: allora esce `ALTRA CHIAVE`, e da un clone senza chiave non esce niente.

`REGOLE CIFRATE` è un `.gitattributes` cifrato: di solito quello di una cartella cifrata per intero, preso dalla riga
che cifra la cartella. Le sue righe valgono solo nei cloni dove sul disco si legge. I controlli, sul clone e sul forge, non
le vedono: un file cifrato con una chiave diversa da quella che la radice gli assegna può passare senza rilievi, e finché quel file non
torna in chiaro gli altri rilievi sulla sua cartella non sono affidabili. Il rimedio si fa dal clone in cui quel
file sul disco si legge, e comincia da quale `.gitattributes` porta la riga che lo cifra:

1. **se è un altro**, di solito quello della radice, sotto quella riga si aggiunge `/<path> -filter -diff`, col path da lì
   (`/finance/.gitattributes -filter -diff`; con uno spazio nel path, `"/studi legali/.gitattributes" -filter -diff`), e un
   commit. Dove c'è il controllo sul forge questa riga arriva su `main` **per prima, con una PR a parte**: il controllo legge
   le regole anche dal `main` di prima, e il file in chiaro nella stessa PR uscirebbe rosso. **Se è il file stesso**, la
   riga è `.gitattributes -filter -diff`, in fondo a lui, e un commit a parte non serve. `git check-attr filter --
   <path>` deve rispondere `unset`;
2. `git add --renormalize -- <path>` e un altro commit, che porta il file in chiaro anche nel repo;
3. si rilancia `crypt-audit --index`, che ora legge quelle righe, e si sistema ciò che trova.

## I due lati, e i due documenti che li eseguono

Concedere e ottenere sono due procedure diverse, ed è per questo che nel kit sono due file:

- **chi concede** segue `docs/onboarding-owner.md`, dieci passi, e resta nel kit perché contiene
  passi che esegue solo chi detiene le chiavi;
- **chi arriva** segue, nel profilo rigoroso, l'`onboarding.md` che la sua istanza materializza
  nell'handbook, passi 4, 5 e 7; nel semplice, il blocco «Se il tuo ruolo riceve materiale cifrato»
  del `README.md` dell'umbrella (chiave con la sottochiave di cifratura, fingerprint su un canale
  diverso, `git-crypt unlock` dopo il pull).

Sono due file perché sono **due audience**: chi viene onboardato non ha questo kit, e per la
regola di audience non può ricevere un rimando a un documento che non possiede.

Questa pagina non sostituisce nessuno dei due: spiega il meccanismo, e dove i due eseguono rimanda
al passo per numero.

## Generare la propria chiave

Serve una chiave con una **sottochiave di cifratura**, o non è utilizzabile per i segreti.

```sh
gpg --quick-generate-key "Nome Cognome <tua@email>" default default 2y
```

I due `default` non sono segnaposto da sostituire: dicono a `gpg` di usare l'algoritmo e l'uso
che ha come predefiniti, ed è così che nascono insieme la chiave principale e la sottochiave di
cifratura. Nominare un algoritmo al posto loro — `ed25519 sign`, per esempio — produce una chiave
che firma e non cifra, e la sottochiave mancante si vede solo alla verifica più sotto.

Il comando chiede una **passphrase**, ed è la stessa che `git-crypt unlock` richiederà su ogni
clone con segreti: va scelta in modo da ritrovarla. Chiederla presuppone un terminale, e dove non
c'è — uno script di setup, una sessione senza TTY — `gpg` si ferma con `cannot open '/dev/tty'`
senza generare niente. La forma per uno script la passa sulla riga di comando:

```sh
gpg --batch --pinentry-mode loopback --passphrase '<passphrase>' \
    --quick-generate-key "Nome Cognome <tua@email>" default default 2y
```

Lasciare vuoto il valore fra le virgolette è una decisione con un costo preciso: la chiave privata
sul disco non ha nessuna protezione oltre ai permessi del file, e chi lo legge la usa.

La verifica, che deve mostrare una riga `[E]`:

```sh
gpg --list-keys --with-subkey-fingerprint "tua@email"
```

Il **fingerprint** che si manda a chi concede è la sequenza di quaranta esadecimali stampata sotto
`pub`, non l'identificativo corto. La chiave pubblica si esporta così:

```sh
gpg --armor --export <fingerprint> > chiave-pubblica.asc
```

**`gpg` e `git-crypt` sono prerequisiti che il tooling non installa**, e la verifica che ci siano
è che `gpg --version` e `git-crypt --version` rispondano entrambi con un numero. Su Windows
git-crypt non ha binari ufficiali: o lo si compila, o si lavora dentro WSL, e conviene dirlo a chi
concede **prima** che conceda.

## Mandarla: due artefatti, due canali

Il file `.asc` e il fingerprint viaggiano su **canali diversi**. Se viaggiano insieme la verifica
è circolare: si sarebbe verificato che il file corrisponde al fingerprint, non che il fingerprint
viene dalla persona giusta.

## Concedere: i tre passi di chi detiene le chiavi, e il secondo è quello che si salta

Il repo deve avere una chiave propria prima di tutto questo: `git-crypt init`, dalla radice, e
**prima** che dentro ci finisca qualunque segreto. È il secondo stadio del passo 4
dell'istanziazione, quello che si accende quando esiste qualcosa da proteggere: prima, il repo
ha i pattern dichiarati e il filtro non configurato, ed è il pre-commit del kit, sui cloni con gli
hook attivi, a impedire che un file dichiarato cifrato entri in chiaro, rifiutandolo e stampando
i comandi del secondo stadio (`init` e `add-gpg-user`). Su un
repo che una chiave ce l'ha già non si rifà — la sezione «Verificare che un file sia davvero
cifrato» qui sotto dice perché.

**Verifica prima di usare** (passo 4 di `docs/onboarding-owner.md`). La sottochiave `[E]` deve
esserci, o il comando che concede fallisce a metà procedura. E il fingerprint si riscontra sul
canale diverso, che è la metà che rende la verifica una verifica.

**Certifica localmente** (passo 5), perché gpg rifiuta di cifrare verso una chiave non
certificata:

```sh
gpg --lsign-key <fingerprint>
```

Senza questo passo, `git-crypt add-gpg-user` esce **1** con
`gpg: … There is no assurance this key belongs to the named user`, `Unusable public key` e
`git-crypt: GPG error: Failed to encrypt`. Con la certificazione lo stesso comando esce 0.

La firma locale **chiede la passphrase e vuole un terminale**: senza, muore con
`cannot open '/dev/tty'`. Da uno script la forma che regge è
`gpg --batch --yes --pinentry-mode loopback --passphrase '<passphrase>' --lsign-key <fingerprint>`,
che esce 0 e avverte che la firma è non esportabile. **Alzare l'ownertrust a *ultimate* per
evitare la passphrase non è la stessa cosa**: funziona, e afferma qualcosa di molto più largo,
cioè che quella chiave è autorizzata a validarne altre.

**`--trusted` non è la scorciatoia del passo 5: è la sua cancellazione.** La usage di
`git-crypt add-gpg-user` lo offre, e salta il rifiuto di gpg. Quello che la firma locale afferma è
che *quel* fingerprint è di *quella* persona, riscontrato su un canale diverso; con `--trusted`
quell'affermazione non la fa nessuno.

**Concedi** (passo 6), per ogni chiave che la tabella «Chiavi» dell'access matrix assegna al ruolo di
quella persona:

```sh
git-crypt add-gpg-user <fingerprint>              # la chiave di default del repo
git-crypt add-gpg-user -k <nome> <fingerprint>    # una named key, e niente altro
```

Senza `-k` si concede la chiave di default, cioè tutto ciò che il repo cifra fuori dalle named key:
a chi deve leggere solo alcuni path si dà la sola named key, che registra il key holder in
`.git-crypt/keys/<nome>/0/`.

Il comando **crea da solo un commit** — `[main <sha>] Add 1 git-crypt collaborator` — e aggiunge
`.git-crypt/keys/default/0/<FINGERPRINT>.gpg`, o `.git-crypt/keys/<nome>/0/<FINGERPRINT>.gpg` con
`-k`. Su un clone con il guard che rifiuta i push su
`main` quel commit chiede il bypass consapevole, e `docs/onboarding-owner.md` lo dice nel passo
stesso.

**E `-n` (`--no-commit`) esiste, e cambia che cosa serve dopo**: senza il commit automatico non
c'è niente da spingere su `main`, e `.git-crypt/` resta in staging, quindi la forma che non chiede
nessun bypass è quella. Nel profilo rigoroso si committa sul proprio branch e si passa dal gate.
Nel **semplice** si committa su un branch `u/<username>/<slug>` nato da `main`, lo si spinge e si
apre una PR, che **unisce un maintainer**, perché `.git-crypt/` sta nella classe protetta: con il
ruleset su `main` che l'istanziazione stampa, la forma senza `-n` non si spinge affatto (il forge
risponde «Changes must be made through a pull request»), e lo stesso vale la prima volta, quando
`git-crypt init` ha appena generato la chiave del repo sul clone e `add-gpg-user -n` registra il
primo key holder. Per un **processo** che gira da solo vale l'altra
strada, perché un commit lo deve fare davvero: è `docs/hosting.md`. Il file che la concessione
aggiunge è la chiave che il clone ha **quando concede**, cifrata per quella persona: una concessione
della chiave di default fatta prima di una rotazione, o da un clone non ancora rientrato, e
mergiata dopo, consegna la chiave di prima. Che cosa se ne fa lo dice «Revocare», passo 4.

**La conseguenza irreversibile, che è una decisione e non un dettaglio**: da quel momento la
persona decifra **tutta la history** dei file che quella chiave cifra, non i soli commit successivi;
le versioni di un file scritte prima che passasse sotto un'altra chiave restano cifrate con quella
di prima, e le legge chi ha quella. Se il repo contiene materiale
che non deve vedere, la strada è un altro repo o una **named key**, non la fiducia. Una named key
cifra solo i path che un pattern le assegna e si dà solo ad alcune persone: `git-crypt init -k
<nome>` la crea, il pattern in `.gitattributes` è `filter=git-crypt-<nome> diff=git-crypt-<nome>
-text`, e `git-crypt add-gpg-user -k <nome>` registra il key holder in `.git-crypt/keys/<nome>/0/`,
accanto a quelli della chiave di default in `.git-crypt/keys/default/0/`. **La riga della named key
va dopo quelle generiche che prendono gli stessi path** (per `confidential` il posto esatto lo dice la
sezione «Accendere il secondo livello»): in `.gitattributes` vince l'ultima riga che corrisponde a un path, e i
template assegnano già alcuni path alla chiave di default (per esempio `*.secret.*` e
`secrets.md`), quindi una riga con nome scritta prima lascia il file sotto la chiave di default. Quale riga ha vinto lo dice
`git check-attr filter -- <path>`, che risponde `git-crypt-<nome>`; **non dice con quale chiave è
cifrato il blob già versionato**. Un file che esisteva prima della riga nuova resta sotto la chiave
di prima finché non lo si riscrive: `git add --renormalize -- <path>` e un commit, come nel passo 4 di
«Accendere il secondo livello». Intanto
`git-crypt status` lo dà per `encrypted` come dopo. La verifica che il blob sia passato sotto la
named key è leggerlo da un clone sbloccato con la sola named key; su un clone che le ha tutte e due,
`git show --textconv HEAD:<path>` risponde `git-crypt: error: encrypted file has been tampered
with!` finché il blob è sotto la chiave di prima. Misurato su git-crypt 0.7.0. E la versione di
prima resta nella history sotto la chiave di prima: una credenziale spostata si ruota lo stesso.
Quale chiave dare a chi lo decide l'access matrix, nel blocco «Dove va una credenziale».

**Ricifrare un file non è rivederlo**, e vale per ogni `git add --renormalize` di questa pagina e per `crypt-access revoke`. Se una
regola `fresh` di `.frontmatter-rules` prende quel file, la sua data di revisione resta vera anche dopo
quel commit. Che cosa risponde `frontmatter-audit` dipende dalle chiavi del clone:

- **apre la versione di prima e quella di dopo**: vede che il testo è lo stesso, non segnala niente, e una
  `NOTA` dice perché;
- **ne apre una sola**: esce un `RILIEVO` che dice di non poterlo sapere. Se le due chiavi hanno nomi diversi e
  un altro clone le ha tutte e due, si lancia lì: dopo una revoca è quello di chi resta, rifatto `git-crypt unlock`. Dopo
  la rotazione della chiave di default nessun clone le ha, perché la nuova prende il posto della vecchia: si aggiorna la
  data nel file;
- **è bloccato**: un file cifrato non lo legge, e lo conta fra i non leggibili. Uno che era cifrato e che un
  commit ha rimesso in chiaro lo legge, e lì vale il punto qui sopra.

Una rinomina che cambia livello (`git mv` e `--renormalize` insieme) per git è un file nuovo: lì la data si
aggiorna nello stesso commit, o esce il rilievo.

**Registra il key holder subito** (passo 7), nella tabella dell'access matrix: fingerprint,
persona, UID, repo e chiave, data. Lo UID della chiave porta un indirizzo del dominio dell'org, e con gli
hook attivi il commit passa o no secondo il `tier:` del repo. Su un repo `tier: private`, il
default di `scripts/setup-instance`, passa, e non c'è niente da dichiarare né un tier da cambiare.
Su un repo `tier: public`, o senza `.kit-tier`, il privacy guard lo rifiuta, e il dominio si
dichiara **una volta per repo** in `.kit-tier`, che è committato e vale quindi su ogni clone di
ogni persona: il passo 7 di `docs/onboarding-owner.md` dice come. **Non si passa a `--no-verify`**: un guard installato che si scavalca per
abitudine è un guard che non protegge più.

## Accendere il secondo livello: la chiave `confidential`

Si fa quando qualcuno, persona o agente, deve aprire i `.confidential.` e non i `.secret.`. Serve un
clone sbloccato con la chiave di default, e la conferma di chi possiede il repo, perché cambia
`.gitattributes`.

**Prima si uniscono o si chiudono i branch aperti che toccano un `.confidential.`.** Un file nato su un
branch di prima è cifrato con la chiave di default: unito dopo, entra in `main` senza conflitti e senza
che il commit lo segnali, e da lì il `git pull` e il primo `unlock` di chi ha la chiave nuova si
fermano su quel file. Un branch che non può aspettare si rifà da `main` dopo l'accensione.

Eseguito su git-crypt 0.7.0, con gli hook del kit attivi:

1. `git-crypt init -k confidential`: crea la chiave in questo clone. Una volta sola per repo.
2. In `.gitattributes` si **aggiunge** una riga subito sotto quella del template, che resta:

   ```
   *.confidential.* filter=git-crypt diff=git-crypt -text
   *.confidential.* filter=git-crypt-confidential diff=git-crypt-confidential -text
   *.secret.* filter=git-crypt diff=git-crypt -text
   secrets.md filter=git-crypt diff=git-crypt -text
   ```

   L'ordine conta, perché vince l'ultima riga che prende il path. Sopra quella del template la riga
   nuova non avrebbe effetto; sotto le righe `.secret.`, un file che porta tutti e due i livelli nel
   nome finirebbe sotto la chiave che si dà a più persone. Se il repo cifra una cartella intera, decide
   la stessa regola: con la riga della cartella sopra queste, un `.confidential.` lì dentro passa al
   secondo livello; con la riga sotto, resta con la chiave della cartella. Quale riga vince lo dice
   `git check-attr filter -- <file>`; `template-check` dice quando una riga
   toglie la cifratura a un nome con un livello, non quale delle due chiavi vince.
3. `git-crypt add-gpg-user -n -k confidential <fingerprint>`, una volta per ogni key holder:
   **anche per chi ha già la chiave di default**, che non apre i file dell'altra. Un file che era
   leggibile smette di esserlo per chi viene dimenticato. Per un processo
   senza keyring la forma è `git-crypt export-key -k confidential <file>`, con le cautele della
   sezione «I due casi della chiave».
4. `git add .gitattributes` e il commit. **Se file `.confidential.` ce ne sono già**, nello stesso commit
   si ricifrano, o restano sotto la chiave di prima:

   ```sh
   git add .gitattributes
   git add --renormalize -- '*.confidential.*'
   git commit -m "Secondo livello: la chiave confidential"
   ```

   Il pre-commit del kit avvisa che la versione di prima di quei file non si legge più da lì, perché è
   sotto l'altra chiave, e controlla per intero quella nuova. Se invece rifiuta con
   `encrypted file has been tampered with!`, si guarda se c'è anche la riga `the 'textconv' that shows this
   file on this clone did not run`, col nome di un file. Se c'è, quel file non si apre con la chiave che la
   riga nuova gli assegna: la voce con quel titolo in `docs/troubleshooting.md`. Se non c'è, gli hook del
   repo sono di una versione del kit precedente: si ricopiano dal kit `hooks/kit-precommit.sh` e
   `hooks/privacy-precheck.sh`, insieme, e si rifà. Poi la
   PR, che nel profilo semplice unisce un maintainer.
5. Ogni altro key holder fa `git pull` e poi `git-crypt unlock`. Fra i due, i `.confidential.` sul suo
   disco sono blob illeggibili, come prima di una concessione: non si committano.
6. La verifica è leggere un `.confidential.` da un clone nuovo sbloccato con la sola chiave nuova
   (`git-crypt export-key -k confidential <file>`, poi `git-crypt unlock <file>` nel clone: l'`unlock`
   con la propria chiave GPG le installa tutte), e constatare che lì un `.secret.` resta illeggibile.
   Il file della chiave poi si cancella. `git show --textconv` non basta da solo: su un file
   cortissimo, una ventina di caratteri, non stampa niente ed esce 0 anche quando la chiave è giusta.
7. Le righe nell'access matrix: la chiave, e chi l'ha.

**Che cosa apre, e che cosa no.** Chi ha la sola `confidential` apre i `.confidential.` e le loro
versioni passate cifrate con quella chiave; le versioni di quando il file stava sotto la chiave di
default no, e su quelle `git log -p` e `git diff` si fermano con un errore anche per chi ha tutte e due
le chiavi: si leggono da un clone a parte, portato al commit di prima e sbloccato con la default. Non
scrive file `.secret.`: sul suo clone quel filtro non c'è, e il file entrerebbe in chiaro. Il pre-commit
del kit lo rifiuta, dove gli hook sono attivi. Lo stesso vale a parti invertite per chi ha la sola chiave
di default.

**Cambiare livello a un file** è una rinomina con `git mv` seguita da `git add --renormalize <file>`,
da un clone che ha **tutte e due le chiavi**. La rinomina da sola lascia il contenuto cifrato con la
chiave di prima: con gli hook attivi il commit è rifiutato, ma solo dal clone che ha la chiave del livello
nuovo e `git-crypt` installato, l'unico che può accorgersene. Con la sola `confidential`, e senza hook, un file che sale a `.secret.`
entrerebbe in chiaro al primo `git add`. Salire a `.secret.` non toglie a chi aveva la `confidential` ciò che ha già potuto leggere,
versioni passate comprese.

**`git-crypt lock` da solo riguarda la chiave di default.** Su un clone sbloccato con la sola
`confidential` risponde che il repository è già bloccato, esce 1 e lascia i file leggibili: serve
`git-crypt lock -a`. Su un clone che le ha tutte e due esce 0 e non lo dice: blocca i file della default, e
i `.confidential.` restano leggibili sul disco. **Tutti e due i comandi cancellano la chiave dal clone**, e
`unlock` la riprende solo se è registrata per una tua chiave GPG o se ne hai il file esportato: prima di
bloccare il clone in cui una chiave è nata, la verifica è in `docs/gate.md`, dove dice «L'altra strada è
bloccare il clone».

## Togliere il livello a un file

Un documento può smettere di essere riservato: un contratto pubblicato, una scheda ripulita. **Da quel commit il suo
testo lo legge chiunque arrivi al repo**, e toglierlo dopo non basta, perché resta nella storia. Lo decide chi risponde
del documento, non un agente da solo.

Il gesto è la rinomina più una riga in fondo al `.gitattributes` della radice, nello stesso commit. I comandi vanno dalla
radice del repo, col percorso intero del file:

```sh
git mv -- contratto.secret.md contratto.md
git add --renormalize -- contratto.md
printf '\n/contratto.md kit-declassified=%s\n' "$(git rev-parse :contratto.md)" >> .gitattributes
git add .gitattributes
git commit
```

Senza la riga, su un clone sbloccato con gli hook del kit attivi, il commit si ferma, e il messaggio stampa la riga
pronta, già scritta come vuole un path con uno spazio o un segno speciale. La riga vale per quel file con quel testo: non
spegne nessun altro controllo, e chi rilegge la PR la vede. Se il testo cambia prima del commit, la riga si rifà. In un'area
sensibile (`kit-sensitive`) il commit chiede anche la riga di quell'area, `/<path> -kit-sensitive`. Quando il
file è su `main` non serve più, e si può togliere. Chi toglie la cifratura a una cartella intera ne scrive una per file: il
messaggio le stampa tutte.

**Il commit si ferma in tre casi**, per un file in chiaro che nessun pattern prende:

- ha lo stesso testo di un file cifrato che la storia del clone conosce, con qualunque nome: una rinomina, una copia, una
  cancellazione in un commit e l'aggiunta in quello dopo;
- nell'ultimo commit, allo stesso path, era cifrato;
- è un file nuovo, e il suo nome è quello di un file cifrato che il commit toglie, nella stessa cartella e senza il livello,
  anche se il testo è cambiato. La scheda in chiaro che stava già accanto alla parte riservata si aggiorna come sempre.

Un testo che l'ultimo commit, `main` o il ramo remoto hanno già in chiaro non lo ferma: non è questo commit a portarlo fuori.

**È una difesa dalla distrazione, e ha dei limiti.** Quando il testo è cambiato lo riconosce solo dal posto o dal nome, quindi non lo vede se:

- il file ha preso un altro nome, o è finito in un'altra cartella o dentro un file che c'era già;
- il riservato è stato tolto in un commit di prima, o il commit porta solo il file nuovo (`git commit -- <file>`).

Vale come testo cambiato anche quello a cui git converte gli a capo all'ingresso (un file con gli a capo di Windows).

Né vede la copia in chiaro di un file riservato che nasce nello stesso commit: un testo cifrato la storia non lo ha ancora.

Da un clone bloccato il testo non si confronta affatto: se un file nuovo o cambiato è lungo quanto uno cifrato, il commit passa e stampa
`NON HO GUARDATO` col suo nome. In un clone parziale o con la storia tagliata (`git clone --depth`) lo stampa per ogni file
nuovo o cambiato. Un `git cherry-pick` e un `git rebase` senza conflitti non lanciano il controllo, e chi scrive dal sito o dalla
chat non lo incontra: lì a vederlo è chi rilegge la PR. `crypt-audit --index` fa la stessa domanda a ciò che è pronto per il commit; dopo il commit non resta
niente da chiedere.

## Dare, provare e togliere la chiave `confidential`

Col secondo livello acceso, i gesti di ogni giorno li fa `scripts/crypt-access` del kit, da un clone
sbloccato e su un branch; la skill `kb:access` li guida uno per uno, per una persona e per un agente.

| gesto | comando | che cosa fa |
|---|---|---|
| dare | `crypt-access grant <repo> <fingerprint>` | registra la chiave GPG, già certificata, con un commit |
| creare l'identità di un agente | `crypt-access identity <slug> <nome> <email>` | una chiave GPG con passphrase, in un file fuori dai repo |
| consegnarla | `crypt-access handoff <slug>` | mostra i due valori per la macchina dell'agente: solo in un terminale, e lo lancia una persona |
| leggere | `crypt-access read <repo> <file>` | stampa un file `.confidential.` senza sbloccare il clone e senza scrivere sul disco |
| provare | `crypt-access check <repo>` | dice se il clone è chiuso |
| togliere | `crypt-access revoke <repo> <fingerprint>` | cambia la chiave, la dà a chi resta e ricifra i file |
| sapere chi l'ha | `crypt-access list <repo>` | i fingerprint registrati sulla chiave in uso |

**Dopo una revoca la chiave ha un altro nome**: `confidential-2`, poi `confidential-3`. Quella di prima
resta, perché chi rimane ci legge la storia. Quindi un comando di questa guida con `-k confidential` va
scritto col nome che stampa `crypt-access list`; `grant` lo trova da sé.

**Che cosa toglie una revoca, e contro chi.**

- **Piena** contro chi esce, sui file che ricifra e su quelli cifrati dopo con la chiave nuova, da
  quando i commit arrivano su `main`.
- **Solo rilevabile** contro un file cifrato con la chiave vecchia dopo la revoca, da un branch di
  prima o dal clone di chi non ha ancora rifatto `git-crypt unlock`. Prima di revocare, quindi, si
  uniscono o si chiudono i branch aperti che toccano un `.confidential.` o il `.gitattributes`. Un file
  così a chi resta ferma `git pull` o `git-crypt unlock` con `encrypted file has been tampered with!`, e
  lo trova `crypt-audit --index` da un clone nuovo: `ALTRA CHIAVE`, dopo `git-crypt unlock`, anche se
  l'unlock si ferma; oppure `CHIAVE VECCHIA`, anche senza chiave, se il branch ha portato la riga di
  attributi che la nomina, e allora il pull non si ferma. Trovarlo non basta: va ricifrato, e quella
  versione resta nella storia. Se l'unlock si è fermato, il rimedio è in `docs/troubleshooting.md`, alla
  voce «questo file e' cifrato, ma la chiave che il .gitattributes gli assegna non», e si nomina **solo
  quel file**: altri sul disco sono ancora cifrati, un `git add` li cifrerebbe due volte, e l'audit non
  lo vede. Quel clone poi si butta, perché resta sporco.
- **Nessuna** se due modifiche alle chiavi nascono insieme su due branch: due revoche unite tengono
  fuori una persona sola, e chi ha ricevuto la chiave su un branch parallelo a una revoca ha quella
  vecchia. Se ne fa una alla volta. Se la PR va in conflitto con `main` il conflitto non si risolve: si
  butta il branch, poi `git-crypt lock -k confidential-<n>`, `main` aggiornato, `git-crypt unlock`, e si
  rilancia. Il `lock -k`, col nome che la revoca buttata ha stampato, toglie dal clone la sola chiave che
  quella ha creato, e che ha lo stesso nome di quella buona; dopo un `grant` buttato non c'è niente da
  togliere. Non `lock -a`: cancellerebbe anche la chiave di default, che se non è registrata per chi lancia
  sta solo in quel clone.
  Chi ha la chiave alla fine lo dice `crypt-access list` su `main`.
- **Nessuna** sulla storia e su ciò che ha già letto: i valori che si possono cambiare si cambiano. E
  nessuna contro chi resta, che la chiave nuova la può passare ad altri.

La chiave nuova la ricevono solo i key holder che il gpg di chi lancia ritiene validi: `revoke` si ferma
sugli altri, e alla fine elenca chi l'ha. Serve perché un nome in `.git-crypt/` ce lo mette chiunque
scriva nel repo. Di norma sono quelli certificati con `gpg --lsign-key`; con `trust-model always` in
`gpg.conf` lo sono tutti, e con una fiducia piena data a una persona anche quelli che ha certificato
lei: lì l'unico controllo è leggere `crypt-access list` prima di revocare.

Se escono in più di uno, tutti tranne uno si tolgono con `git rm` del loro
`.git-crypt/keys/<chiave>/0/<fingerprint>.gpg` e un commit, poi `revoke` sull'ultimo: la chiave nuova
non la riceve nessuno di loro. Tolto il file e basta, senza `revoke`, chi esce la chiave la ha ancora.

Chi resta fa `git pull` e poi `git-crypt unlock`, e **fra i due non committa file `.confidential.`**: il
suo clone non conosce ancora la chiave nuova, e un file aggiunto lì entra **in chiaro**. Lo ferma il
pre-commit del kit, dove gli hook sono attivi, e nient'altro. Un
branch rimasto aperto lo porta avanti dopo l'`unlock`, con un merge di `origin/main` o con un rebase; se
porta un file `.confidential.` non lo porta avanti in nessuno dei due modi: rifà la modifica da `main`, dopo
l'`unlock`.
Con gli hook di una versione del kit precedente il merge può essere rifiutato con `encrypted file has been
tampered with!`: lì si usa il rebase. Chi ha
ricevuto la chiave esportata non compare in `list`, e riceve quella nuova.

**Ogni chiave concessa a un agente vale quanto la sua macchina**: chi la controlla legge ciò che legge
l'agente. E `read` dice che il file non passa dal disco, non dove finisce ciò che stampa.

## Sbloccare, dall'altro lato

Dopo `add-gpg-user`, **`git pull` non basta**: serve `git-crypt unlock` nel clone, perché i file
già scaricati compaiano in chiaro. La verifica è `ls .git/git-crypt/keys` dalla radice del clone,
che elenca le chiavi sbloccate (`default` e il nome di ogni named key) e deve contenere ogni chiave
concessa: è il passo che trasforma il diritto in accesso. Un `unlock` uscito senza errori non
basta, perché esce 0 anche quando sblocca la sola chiave di default; e leggere un file non prova
la chiave, perché un file che i pattern prendono può essere ancora in chiaro, o cifrato con
un'altra chiave, nel blob versionato.

**Prima della concessione i file cifrati sono blob illeggibili nel working tree**, ed è lo stato
normale, non un clone rotto. **Non si modificano e non si committano**: senza chiave quello che si
vede è il contenuto cifrato, e un commit ci scrive dentro il blob alterato, rendendo il file
illeggibile per tutti, incluso chi ha concesso.

**Dove sta la chiave, e perché il percorso conta.** Da `git-crypt` 0.6 la chiave **di quel clone**
vive in `.git/git-crypt/`, dentro la directory di git; le versioni precedenti usavano
`.git-crypt/` nella working tree. Guardare nel posto sbagliato dà un «no» su un clone sbloccato,
cioè manda a rifare un `unlock` già fatto. Da non confondere con `.git-crypt/keys/`, che è
un'altra cosa ancora: sono le **chiavi dei key holder**, committate, e ci sono in tutti i cloni.
Su un clone sbloccato esistono entrambe.

**Una `.gpg` nuova comparsa sotto `.git-crypt/keys/` è un altro key holder**, e non chiede niente
a chi la vede: `unlock` serve solo se il key holder nuovo sei tu.

## Verificare che un file sia davvero cifrato, e la verifica che non basta

`git check-attr filter -- <file>` legge `.gitattributes` e non sa niente di `.git/config`:
risponde `git-crypt` anche se git-crypt non è installato, se `init` è fallito o se il clone non è
sbloccato. È **necessaria e non sufficiente**, e fermarsi lì significa committare segreti in
chiaro credendo di averli cifrati, in silenzio.

La verifica conclusiva guarda il blob nell'index:

```sh
git config --get-regexp '^filter\.git-crypt'
git add <file> && git cat-file -p :0:<file> | head -c 10 | od -An -tx1 | tr -d ' \n'
```

Il primo deve stampare tre righe (`smudge`, `clean`, `required true`) per ogni chiave: in questo clone
un filtro è configurato, e senza, `git add` mette in index il testo in chiaro e non si ferma. Non dice che
quel filtro cifra: tre righe con gli stessi nomi le scrive anche `install-crypt-clean`, in un clone che la
chiave non ce l'ha. Che cifri lo dice il secondo, **lanciato su un file nuovo**: deve rispondere
`00474954435259505400`, cioè `\0GITCRYPT\0`, i dieci byte esatti dell'intestazione letti in esadecimale.
In un clone che non cifra, su un file nuovo i byte sono altri, o `git add` si ferma; su un cifrato che la
storia ha già la risposta può essere quella buona lo stesso. I dieci byte sono la stessa misura che il pre-commit del kit fa su ogni file
dichiarato, e si leggono tutti e dieci perché un testo in chiaro che cominci con
`GITCRYPT` seguito da un a capo, confrontato senza i byte nulli, passerebbe. **Il controllo sa
dire di no**: sullo stesso repo, su un file che il pattern non copre, quei dieci byte sono i primi
dieci caratteri del testo in chiaro.

**Il pattern `<domain>/**` che la variante `.gitattributes-encrypted-overlay` porta non si lascia
com'è**, e nemmeno quello di un `.gitattributes` nato da una versione precedente del template: non è
inerte, perché prenderebbe una cartella chiamata letteralmente `<domain>`. Si sostituisce col nome
della cartella che si cifra per intero, o si cancella.

**`.git-crypt/keys/` c'è solo dove esistono key holder GPG, e la sua assenza non è una diagnosi.**
Un repo che usa la sola chiave simmetrica — la forma che `docs/hosting.md` consiglia per un server
— quella cartella non ce l'ha affatto, ed è cifrato lo stesso: `ls -d .git-crypt` risponde «No
such file or directory», `check-attr` risponde `git-crypt`, il blob nell'index è `GITCRYPT` e
`git-crypt status -e` elenca il file. **Quindi quell'assenza non autorizza nessun
`git-crypt init`**: `init` su un repo che ha già una chiave ne genera un'altra, e il contenuto
cifrato esistente non si decifra più con la chiave che c'era.

**Il caso che costa davvero è un altro**: pattern dichiarati in `.gitattributes` e
`git cat-file -p :0:<file>` che risponde **testo in chiaro**. Lì quel file non è cifrato: in
questo clone il filtro manca, o lo staging è di prima del pattern o del filtro, o il filtro è quello di
`install-crypt-clean`, che lascia com'è un testo già in chiaro nella storia. I file committati in quello
stato sono in chiaro nella history (quelli cifrati prima restano cifrati): li elenca il comando del
changelog del kit, giro del 2026-10-17.

## I due casi della chiave: una per persona, oppure una esportata

**Chiave GPG per persona** — `git-crypt add-gpg-user`. Ogni key holder ha la sua, il repo registra
il fingerprint, e la tabella dell'access matrix dice a chi appartiene. È la forma per le persone,
perché il fingerprint le identifica e il registro le rende revocabili sul piano contabile.

**Chiave simmetrica esportata** — `git-crypt export-key <file>`. È un file solo, di 148 byte, in
modo `600`, che sblocca quel repo a **chiunque lo abbia**: `git-crypt unlock <file>` funziona su
un clone mai sbloccato, senza nessuna chiave GPG.

**E qui la regola del kit si restringe al suo attore**, perché per una persona e per un processo
la stessa chiave costa cose diverse:

- per una **persona**, la chiave esportata è un **ponte** e si cancella su entrambi i lati: una
  chiave in circolazione non si ritira, e il fingerprint di quella persona non la identifica più.
  È la regola del passo 6 di `docs/onboarding-owner.md`;
- per un **processo** che gira da solo, il ponte non si può smontare: la chiave resta. È per
  questo che il suo costo si paga in un altro modo — il file leggibile solo dall'utente del job, e
  la sola revoca possibile è ruotare la chiave del repo, ricifratura dei file compresa (sezione
  «Revocare», passo 4). Dopo la rotazione il clone del job rientra come gli altri key holder, con la chiave esportata nuova,
  `git-crypt unlock <file>`: nel profilo semplice si rifà da capo, nel rigoroso rientra sul suo branch. Che
  cosa seguire nei due profili lo dice `docs/hosting.md`, «Che cosa consigliamo».

**È l'unica eccezione dichiarata** a quella regola, e vale perché l'attore è un processo e non una
persona. La forma completa, con il resto di quello che un server chiede, è `docs/hosting.md`.

**Quando l'una e quando l'altra**, in una riga: per una persona la chiave GPG; per un processo che
gira su un server — che non ha un terminale a cui `git-crypt unlock` possa chiedere la passphrase di una
chiave GPG — la chiave esportata. Per i soli `.confidential.` c'è una terza strada, senza clone sbloccato:
un'identità GPG dell'agente e `crypt-access read`, che la passphrase la prende dall'ambiente.

**Il vincolo che non dipende da quale delle due si sceglie**: non si consegna la chiave di
**default** di un **tier personale**, né quella di una cartella cifrata per intero, a un'istanza ospitata
da terzi, perché farlo dichiara quell'host parte del tier. L'eccezione, che concede solo chi possiede la kb, è la named key `confidential`: apre i
soli file `.confidential.`, e la riceve l'istanza intera e non un suo agente. Per toglierla si cambia la
chiave, e la storia resta letta: sezione «Dare, provare e togliere la chiave `confidential`». Per tutto il resto gli
accessi previsti, in ordine di preferenza, sono tre: una vista derivata e
depurata, prodotta dal nodo che detiene le chiavi; un tool eseguito sul nodo con le chiavi e
invocato dall'istanza; il clone completo con la chiave, solo su un host la cui superficie è
consapevolmente accettata come parte del tier.

## Revocare: git-crypt non sa revocare

Non è una limitazione sulla history: **il comando non esiste**. `rm-gpg-user` risponde che non è
implementato. Chi è stato key holder ha già la chiave simmetrica nel suo clone sbloccato, e quella
chiave non cambia perché si cancelli qualcosa.

L'offboarding è quindi una **sequenza**, e ogni passo protegge una cosa diversa:

1. **rimozione dai team del remote** — è l'unico passo che ferma l'accesso ai commit **futuri**, e
   va fatto per primo;
2. **rotazione dei segreti presso i servizi** sotto ogni chiave che quella persona aveva, named key
   comprese: quali fossero lo dicono le sue righe nella tabella dei key holder (colonna «Repo e
   chiave»), e per ciascuna la lista è la colonna «All'uscita si ruota» della tabella delle chiavi.
   È l'unico passo che protegge il **passato**, perché la history resta cifrata con la chiave che
   quella persona ha già nella copia che si è portata via. Senza, l'offboarding è cosmetico. Una
   credenziale delegata di cui era il delegante va riautorizzata da un'altra persona, e dove la
   piattaforma non documenta che cosa succede al token si pianifica come se smettesse di
   funzionare; e se teneva
   un login della tabella «Owner e break-glass», quei login si cambiano e gli si toglie l'accesso
   al password manager degli owner, perché stanno fuori da ogni chiave;
3. **riga del key holder tolta dalla tabella**, con la data: il fingerprint serve qui e al passo
   4, ed è **il nome del file da togliere, non l'argomento di un comando**;
4. **solo se serve che il contenuto futuro sia illeggibile anche a chi conserva una copia**, la
   rotazione della chiave del repo, dalla radice del repo, col clone pulito e **sbloccato con la
   chiave vecchia**: da un clone bloccato `--renormalize` cifra una seconda volta il testo già
   cifrato che trova nell'albero, e la chiave nuova restituisce quel testo cifrato invece del
   contenuto, a chiunque.

   **Contro chi vale, per gradi**, perché git-crypt non revoca, e la chiave vecchia chi l'ha avuta
   la tiene: nella storia, cifrata per ogni key holder GPG, e nel file esportato, per chi l'ha
   ricevuta così, come un job:

   - **piena** contro chi esce, sui file che la rotazione ricifra e su quelli che si cifrano dopo con
     la chiave nuova, finché nessuno cifra per lui con quella vecchia;
   - **solo rilevabile** contro un file cifrato con la chiave vecchia dopo la rotazione, e solo
     quando arriva su `main`: il controllo di ricifratura, qui sotto, lanciato da un clone nuovo
     prima che la chiave vecchia esportata si cancelli, lo elenca.
     Il kit non ha un rimedio misurato, e
     finché quel file resta su un branch l'elenco dei branch lo mostra fra i file cambiati o
     aggiunti, ma non dice con quale chiave è cifrato;
   - **solo dichiarabile** contro chi ha avuto la chiave vecchia e resta: un key holder riaggiunto,
     la persona di una concessione, chi rientra tardi, chi gestisce un job. Anche dopo il rientro la
     ricava di nuovo quando vuole, con `git-crypt unlock` da un commit di prima della rotazione che
     porta la sua `.gpg`, o dal file esportato se l'ha avuta così, e cifra con lei: che non lo faccia
     è una richiesta, quella dell'annuncio e dei due messaggi qui sotto, o quella che si fa a chi
     l'ha avuta da una concessione e non la deve avere. E contro chi ha la chiave nuova, che la può
     passare a chiunque.

   **Prima di ruotare, l'annuncio agli altri key holder della chiave di default** (che cosa chiede
   lo dice «Gli altri key holder della chiave di default rientrano», più sotto; alle persone a cui
   la concede un branch va dopo, quando l'elenco qui sotto le mostra o quando quel branch si mergia
   su `main`, e solo se la chiave la devono avere), **e poi due cose,
   dallo stesso clone.** I branch del remoto che cambiano o aggiungono file della chiave di default
   rispetto a `main` si mergiano o si chiudono: dopo la rotazione quei file restano cifrati con la
   chiave vecchia, e il rientro di chi ci lavora si ferma, in conflitto su un file cambiato, con
   `unlock` che esce `tampered` su un file aggiunto.
   Per quel caso il kit non ha un rimedio misurato. Un branch che un file della chiave di default
   l'ha cancellato compare anche lui, e il rientro su quel branch si ferma con un conflitto
   `modify/delete`; quello invece un'uscita ce l'ha, che la sequenza di rientro descrive.

   Si mergiano o si chiudono anche i branch che cambiano un file sotto `.git-crypt/keys/default/`,
   e per quelli che concedono la chiave di default con `git-crypt add-gpg-user -n` (sezione
   «Concedere») le due strade sono misurate. Il file che un branch così aggiunge è la chiave
   **vecchia** cifrata per la persona a cui concede: mergiato dopo la rotazione, le consegna la
   chiave che ha anche chi è uscito, e un file della chiave di default che quella persona committa da lì lo legge
   chi è uscito e la chiave nuova no (è il caso senza rimedio misurato di sopra). Dove la chiave di
   default cifra almeno un file,
   il suo `unlock` esce con `tampered`, lascia l'albero a metà e installa la chiave vecchia; dove
   non ne cifra ancora nessuno, esce 0 e installa la chiave vecchia senza nessun segno. Mergiato
   prima di ruotare, la persona è un key holder come gli altri: si riaggiunge con loro, riceve i due
   messaggi (l'annuncio, se il branch è stato mergiato dopo che era partito, glielo si manda appena
   è su `main`: dopo un merge vero l'elenco non mostra più quel branch), e se ha
   sbloccato prima della rotazione rientra come loro. Chiuso, la concessione si rifà dopo la
   rotazione da un clone rientrato, se la persona la chiave la deve avere; se non la deve avere, per
   la rotazione è come chi è uscito, e i messaggi non li riceve; ma resta nei team, e se da quel
   branch ha sbloccato, il suo clone ha la chiave vecchia. Le si chiede, prima di ruotare, di pulire
   e bloccare quel clone prima del pull che porta la rotazione, come chiede l'annuncio; e di non
   committare più file della chiave di default, da nessun clone, ed è una richiesta, perché la chiave vecchia la ricava
   dalla storia quando vuole; e se il repo non lo deve nemmeno leggere, è come chi è uscito anche
   per il passo 1. Se dice di non aver bloccato quel clone, e il clone è pulito, le si chiede
   `git-crypt lock` da lì. **E in tutti e due i casi
   la persona che la chiave la deve avere riceve i due messaggi**, anche se su `main` non è fra i
   key holder (il solo secondo, se l'owner lo viene a sapere a rotazione già fatta, più sotto): se ha sbloccato da quel branch, il suo clone ha la chiave vecchia, e senza il secondo
   messaggio non rientra e continua a cifrare con quella, che ha anche chi è uscito. Il suo rientro è
   quello degli altri: sul branch chiuso la catena si ferma con il secondo `FERMO`, o in conflitto
   sulla sua `.gpg` se la concessione è già rifatta su `main`, e la sequenza dice come se ne esce;
   finché la concessione non è rifatta, il suo `unlock` non trova una chiave di default per lei.
   L'elenco qui sotto stampa la sua `.gpg`, che ha per nome l'impronta della sua chiave; di chi sia
   lo dice la riga che il passo 7 di «Concedere» scrive nella tabella dei key holder, dove c'è, o chi
   ha fatto la concessione. L'annuncio le va quando l'elenco la mostra, quindi dopo gli altri, e
   l'elenco si rilancia quando ha risposto, perché un suo branch spinto dopo il primo elenco non ci
   compare. **L'elenco non la mostra se, quando lo si lancia, il branch non porta più la sua
   `.gpg`**: per esempio perché è già cancellato dal remoto, perché un commit successivo l'ha tolta
   (un membro che ha fatto il blocco del rientro e l'ha spinto, chi ha concesso che ha annullato la
   concessione con `git revert`), o perché il branch è stato riscritto e spinto con `git push -f`,
   mentre il clone in cui la persona aveva sbloccato tiene la chiave vecchia. Allora non la trova
   l'elenco: l'annuncio chiede a chi ha concesso la chiave di default su un branch che non è su
   `main` di dire all'owner a chi, anche se il branch lo scarta, ed è la sola altra strada, che vale
   quanto la sua risposta. Se l'owner sa della concessione così, e lo sa prima di ruotare, le manda i due
   messaggi come agli altri, e il rientro è lo stesso; se non lo sa, quel clone tiene la chiave
   vecchia, e un file della chiave di default che cifra da lì lo legge chi è uscito. **Se l'owner lo viene a sapere a
   rotazione già fatta**, l'annuncio non le si manda: chiede di spingere il lavoro rimasto nel clone,
   che prima della rotazione l'owner mergia o chiude e dopo resterebbe sul remoto cifrato con la
   chiave vecchia. Le si manda il secondo messaggio, e le si chiede di non spingere i file della
   chiave di default che ha committato da quel clone prima del suo rientro: sono cifrati con la
   chiave vecchia e li legge chi è uscito, anche su un branch che ha già spinto, e un suo branch
   spinto che li porta non si mergia. E le si chiede di non concedere la chiave di default da quel
   clone fino al suo rientro, né spingere una concessione già committata lì: consegnerebbe la chiave
   vecchia. Il suo rientro si ferma, come quello di chiunque, su ogni
   branch che porta file della chiave di default cambiati o aggiunti con la chiave vecchia, cioè
   prima della rotazione o dopo da un clone non ancora rientrato, e non arrivati su `main` prima
   della rotazione: sono i due casi senza rimedio misurato di sopra, in conflitto su un file cambiato
   e con `tampered` su uno aggiunto, anche dopo che la concessione è rifatta. Chiuso, o mergiato con uno squash o un rebase, il branch della concessione resta con la `.gpg` vecchia
   nei cloni che lo tengono, in quello di chi l'ha aperto e in quello della persona se ci ha
   sbloccato. Portato avanti così, nel clone della persona reinstalla la chiave vecchia, e da
   qualunque clone, rispinto, la riporta su `main`. La catena di rientro dei membri, dopo il merge,
   confronta le `.gpg` della chiave di default del branch con quelle di `main`, si ferma prima
   dell'`unlock` se differiscono, e la sequenza dice come toglierle; un conflitto su una `.gpg`
   risolto a mano la salta, e la sequenza dice di non farlo. Una concessione già mergiata su `main`
   dopo la rotazione sta da tutti e due i lati, e la catena non la vede: è il caso del riparo nel
   dubbio, qui sotto. Mergiato prima di ruotare, o chiuso e rifatto da un clone rientrato, un clone
   che la persona fa dopo sblocca con la chiave nuova; uno su cui aveva già sbloccato ha la chiave vecchia,
   come quello di ogni key holder che non è ancora rientrato. Rifatta da un clone non ancora
   rientrato, la concessione consegna di nuovo la chiave vecchia, ed è per questo che l'annuncio
   chiede anche di non concedere la chiave di default fino al rientro (più sotto). **Se un branch
   che concede è stato mergiato dopo la rotazione, o non si sa** — e spesso non si sa: la storia di
   `main` lo mostra con un merge vero e non dopo uno squash o un rebase, e l'`unlock` della persona
   lo dice solo dove la chiave di default cifra almeno un file — dal clone che ha ruotato si toglie
   la `.gpg` di quella persona con `git rm` e un commit, e si concede di nuovo. Un clone nuovo della
   persona sblocca con la chiave nuova; quello su cui aveva sbloccato prima, se aveva la chiave
   vecchia, la tiene, e un file della chiave di default che cifra da lì lo legge chi è uscito, quindi nel dubbio non lo usa
   più. Su una concessione che era già buona il riparo non cambia niente: il clone che la persona
   aveva fa `pull`, legge e tiene la stessa chiave. Il `git rm` non si salta: `add-gpg-user` su una
   `.gpg` che c'è già esce 0 e non cambia niente. Compare anche un branch
   che toglie una `.gpg`, e vale lo stesso: si mergia prima di ruotare o si chiude.

   Gli uni e gli altri li elenca questo comando, una riga per ogni branch e file, e in fondo quanti branch del remoto ha confrontato con `main`; un branch che non
   ha nessun antenato comune con `main` non si confronta, ed esce su una riga sua, `NON
   CONFRONTATO`, da guardare a mano; esce così, e non entra nel conteggio, anche un branch su cui
   `git diff` o `git check-attr` non riescono. Se non riesce a scaricare o a leggere i branch del remoto, anche
   dopo averne dato una parte, l'ultima riga è `NON CONCLUSO` al posto del conteggio, e l'elenco
   sopra non vale. Il `fetch` nomina tutti i branch del remoto perché un clone fatto con
   `--single-branch` o con `--depth` ne scaricherebbe solo uno, e l'elenco ne conterebbe zero.
   Gira in bash, anche nella 3.2 di macOS, o in zsh (i casi del `case` aprono con
   una parentesi perché quella bash, dentro `$( … )`, senza la parentesi si ferma con un errore di
   sintassi): in dash, che non ha
   `pipefail`, stampa `Illegal option -o pipefail` e si ferma senza la riga finale, cioè senza
   aver guardato niente.

   ```sh
   (
     set -o pipefail || exit
     cd "$(git rev-parse --show-toplevel)" || exit
     git fetch -q --prune origin '+refs/heads/*:refs/remotes/origin/*' ||
       { echo "NON CONCLUSO: git fetch non è riuscito"; exit; }
     out=$(git for-each-ref --format='%(symref)%09%(refname:lstrip=2)' refs/remotes/origin |
       awk -F'\t' '$1 == "" && $2 != "origin/main" { print $2 }' | {
         n=0
         while IFS= read -r r; do
           git merge-base refs/remotes/origin/main "refs/remotes/$r" >/dev/null ||
             { printf '%s\tNON CONFRONTATO: nessun antenato comune con origin/main\n' "$r"; continue; }
           if git diff --no-renames --name-only -z refs/remotes/origin/main..."refs/remotes/$r" | git check-attr -z --stdin filter |
             while IFS= read -r -d '' f && IFS= read -r -d '' a && IFS= read -r -d '' v; do
               case "$f" in (.gitattributes | */.gitattributes | .git-crypt/keys/default/*) ;; (*) [ "$v" = git-crypt ] || continue ;; esac
               printf '%s\t%s\n' "$r" "$f"
             done
           then n=$((n + 1))
           else printf '%s\tNON CONFRONTATO: git diff o git check-attr non è riuscito\n' "$r"
           fi
         done
         echo "branch del remoto confrontati: $n"
       }) || { echo "NON CONCLUSO: la lettura dei branch del remoto non è riuscita"; exit; }
     printf '%s\n' "$out"
   )
   ```

   Un branch mergiato in `main` con un merge vero non compare più; uno mergiato con uno squash o un
   rebase continua a comparire finché esiste sul remoto, e smette quando lo si cancella. Uno che
   cambia solo file in chiaro, fuori da `.git-crypt/keys/default/` e diversi da un
   `.gitattributes`, o file di una named key, non compare mai, e nemmeno uno che concede una named key, perché la rotazione non la
   tocca, salvo che sia la prima concessione GPG del repo: quella aggiunge anche
   `.git-crypt/.gitattributes`, e il branch compare con quel file. I pattern con cui decide sono quelli del `.gitattributes` di
   questo clone: un branch che porta un pattern nuovo, e file che solo quel pattern prende, lo
   vedrebbe in chiaro. Per questo un branch che cambia un `.gitattributes` compare con quel file,
   e si guarda a mano. Un commit che esiste solo nel clone di qualcuno, su un branch nuovo o in
   coda a uno già spinto, qui non si vede: chi lo ha lo spinge prima di questo elenco, e
   l'annuncio glielo chiede (più sotto). La seconda cosa: si esporta la chiave vecchia **fuori dal
   repo**, con `git-crypt export-key <file>`, che lo scrive in modo `600`.
   Serve al controllo qui sotto, che con quel file prova che la chiave è cambiata davvero. È la
   chiave che chi è uscito ha ancora, quindi si tiene come lei, e dopo
   il controllo si cancella.

   Poi si cancellano i file della chiave. Quelli versionati si tolgono con
   `git rm .git-crypt/keys/default/0/*.gpg` (un `rm` che li toglie dal solo disco fa uscire
   128 il `--renormalize` più sotto, che allora non ricifra niente) **se la chiave di default ha
   key holder GPG**, cioè se `git ls-files .git-crypt/keys/default` risponde qualcosa; con la sola
   chiave simmetrica, o con key holder GPG soltanto su una named key, non risponde niente e quel
   `git rm` si salta. Quello locale, `"$(git rev-parse --git-dir)/git-crypt/keys/default"`, si
   cancella in ogni caso: finché c'è, `git-crypt init` rifiuta («already been
   initialized»). Poi si rifà `git-crypt init` con
   una chiave nuova, si riaggiungono uno per uno i key holder rimasti, e **si ricifrano i file già
   versionati**: `git add --renormalize .` e un commit, e subito dopo il commit, nella stessa shell,
   `RICIFRATURA=$(git rev-parse HEAD)`, che serve al controllo delle `.gpg` (più sotto). Senza il
   commit di `--renormalize` la rotazione non
   ha ricifrato niente: con la chiave nuova git non vede modificati i file cifrati, `git status`
   non li elenca (salvo un file vuoto, che git riguarda sempre) e un commit non li riscrive, e il
   blob resta quello cifrato con la chiave vecchia,
   con cui chi è uscito continua a leggere la versione corrente dei file, non solo la history.
   `--renormalize` può mettere in staging anche un file di testo committato prima che
   `.gitattributes` ne normalizzasse gli a capo: è la normalizzazione che quel file chiede, e va
   nello stesso commit o si toglie con `git restore --staged <path>`.

   **Il controllo che la rotazione ha ricifrato** chiede a ogni file della chiave di default, così
   com'è in `HEAD`, due cose: se la chiave di questo clone lo decifra, e se la chiave vecchia **non**
   lo decifra più. Elenca i file per cui una delle due risposte è sbagliata, quelli che non sono
   cifrati affatto e quelli che decifrati sono ancora cifrati (la doppia cifratura di sopra). La
   seconda domanda è quella che prova che la chiave è cambiata: un clone che ha ancora la chiave
   vecchia decifra tutto, e senza quella domanda il controllo passerebbe. Succede, per esempio, al
   clone nuovo del remoto quando la rotazione è committata e non ancora spinta: sbloccato con GPG,
   riceve la chiave che il remoto registra, cioè la vecchia. Si lancia da un clone sbloccato con la
   chiave nuova e che contenga il `main` del remoto, perché guarda l'`HEAD` di questo clone e non il
   remoto: un clone nuovo, fatto dopo il push, lo contiene per costruzione. Il controllo scarica il `main` del remoto e
   pretende che `HEAD` lo contenga: un clone rimasto indietro, per esempio perché il suo `pull` si è
   fermato su un file cifrato con la chiave vecchia, stamperebbe un conteggio pulito senza quel
   file, e lì non controlla. Uno avanti invece lo controlla, perché il clone che ruota lo è già
   prima del commit di `--renormalize` (ogni `add-gpg-user` fa un commit), e guarda l'albero di
   `HEAD`, cioè quello che i suoi commit porteranno su `main` quando li spinge. Prima, la variabile `VECCHIA` deve
   contenere il path del file della chiave esportata prima di `init`, e il controllo pretende che
   quella chiave decifri almeno una versione passata di un file della chiave di default: un file
   che non è una chiave, la chiave di una named key o quella di un altro repo non decifrano niente,
   e senza questa pretesa farebbero passare un clone con la chiave vecchia. Prova che `VECCHIA` è
   **una** chiave passata di questo repo, non che sia quella di prima di questa rotazione. Gira in
   bash o in zsh:

   ```sh
   (
     set -o pipefail || exit
     cd "$(git rev-parse --show-toplevel)" || exit
     [ -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ] ||
       { echo "NON CONTROLLATO: questo clone non ha la chiave di default"; exit; }
     [ -f "${VECCHIA-}" ] ||
       { echo "NON CONTROLLATO: VECCHIA non indica il file della chiave esportata prima di init"; exit; }
     git fetch -q origin '+refs/heads/main:refs/remotes/origin/main' ||
       { echo "NON CONTROLLATO: git fetch non è riuscito"; exit; }
     git merge-base --is-ancestor refs/remotes/origin/main HEAD ||
       { echo "NON CONTROLLATO: questo clone non contiene il main del remoto"; exit; }
     testa() { head -c 10 | od -An -tx1 | tr -d ' \n'; }
     decifra() {
       [ "$(git cat-file blob "$1" | testa)" = 00474954435259505400 ] || return 1
       if [ -n "${2-}" ]; then git cat-file blob "$1" | git-crypt smudge --key-file "$2"
       else git cat-file blob "$1" | git-crypt smudge; fi >/dev/null 2>&1
     }
     out=$(git ls-files -z | git check-attr -z --stdin filter | {
       n=0; storia=
       while IFS= read -r -d '' f && IFS= read -r -d '' a && IFS= read -r -d '' v; do
         [ "$v" = git-crypt ] && [ ! -L "$f" ] || continue
         n=$((n + 1))
         [ -n "$storia" ] || storia=$(git log --format=%H -- "$f" | while IFS= read -r c; do
           b=$(git rev-parse -q --verify "$c:$f") && decifra "$b" "$VECCHIA" && { echo si; break; }
         done)
         b=$(git rev-parse -q --verify "HEAD:$f") &&
           decifra "$b" &&
           [ "$(git cat-file blob "$b" | git-crypt smudge 2>/dev/null | testa)" != 00474954435259505400 ] &&
           ! decifra "$b" "$VECCHIA" ||
           printf '%s\n' "$f"
       done
       if [ -n "$storia" ]; then echo "file della chiave di default controllati: $n"
       else echo "NON CONTROLLATO: VECCHIA non decifra nessuna versione passata dei $n file della chiave di default"; fi
     }) || { echo "NON CONTROLLATO: git ls-files o git check-attr non è riuscito"; exit; }
     printf '%s\n' "$out"
   )
   ```

   A rotazione finita stampa la sola riga finale, e il numero deve essere quello dei file che la
   chiave di default cifra. Li elenca tutti sopra quella riga in due casi misurati, ed è la prova
   che sa dire di no: lanciato prima del commit di `--renormalize`, e lanciato da un clone che ha
   ancora la chiave vecchia e contiene il `main` del remoto, come un clone nuovo fatto quando la
   rotazione è committata e non ancora spinta. Quando non può concludere, la riga finale è `NON CONTROLLATO` col
   motivo, e quello che sta sopra non vale: su un clone senza la chiave di default, con `VECCHIA`
   vuota o che non indica un file, se il `fetch` non riesce o il clone non contiene il `main` del
   remoto, con una `VECCHIA` che non decifra nessuna versione passata, e se
   `git ls-files` o `git check-attr` non riescono, anche dopo aver dato una parte dei file.
   **Una riga finale che manca, o che dice zero file dove ce ne sono, vuol dire che non ha guardato
   niente**: succede, per esempio, in una shell POSIX come dash, che non ha `pipefail` e si ferma
   con `Illegal option -o pipefail` prima di guardare. Conta quello che stampa, non il codice
   d'uscita.
   Non guarda i file di una
   named key, che `--renormalize` lascia com'erano perché la loro chiave non è cambiata, né un
   link simbolico sotto un pattern cifrato, che git non passa dal filtro e quindi non è mai stato
   cifrato.

   **A rotazione arrivata su `main`, il controllo che le `.gpg` della chiave di default del `main`
   del remoto siano quelle che la rotazione ha scritto.** Il controllo di sopra guarda i file
   cifrati, non le `.gpg`, e una concessione mergiata sul remoto dopo l'ultimo `pull` del clone che
   ruota non la vede né lui né la rotazione: se il push della rotazione viene respinto, il merge che
   lo integra porta su `main`, senza conflitti, la `.gpg` della persona nuova cifrata con la chiave
   vecchia; se la rotazione arriva su `main` col merge di un branch, la concessione ci sta già. Se
   invece il clone che ruota aveva riaggiunto anche quella persona, il merge va in conflitto
   add/add sulla sua `.gpg`, e nell'albero resta quella del branch su cui si sta. Nel `pull` che
   integra il push respinto con un merge, e in quello che porta così `main` sul branch della
   rotazione, è quella della rotazione: lì `git add` e il commit del merge sono giusti, e la persona riceve la chiave nuova.
   Stando su `main` e mergiando il branch della rotazione è invece quella di `main`, cioè la vecchia:
   `git add` la tiene, e il controllo qui sotto la stampa come riga `M`, da riparare come le altre.
   È la stessa ragione per cui, nel rientro dei membri, lo stesso conflitto tiene la `.gpg` del
   branch, che lì è la vecchia. Si
   lancia dallo stesso clone quando la rotazione è su `main`, col push o col merge che ce la porta, e
   prima di concedere la chiave di default a chiunque, in bash o in zsh. `RICIFRATURA` è lo sha
   del commit di `--renormalize`, annotato subito dopo, o dopo un riparo dell'ultimo commit del
   riparo. Se la shell in
   cui l'hai annotata non c'è più, lo sha si ritrova nella storia del clone, e non è quello di
   `git rev-parse HEAD` dopo un `pull`, che con un merge concorrente indica un commit che ha già quella
   concessione, e il controllo non la vedrebbe:

   ```sh
   (
     cd "$(git rev-parse --show-toplevel)" || exit
     git rev-parse -q --verify "${RICIFRATURA-}^{commit}" >/dev/null ||
       { echo "NON CONTROLLATO: RICIFRATURA non indica un commit che questo clone ha"; exit; }
     git fetch -q origin '+refs/heads/main:refs/remotes/origin/main' ||
       { echo "NON CONTROLLATO: git fetch non è riuscito"; exit; }
     out=$(git diff --no-renames --name-status "$RICIFRATURA" refs/remotes/origin/main -- .git-crypt/keys/default/) ||
       { echo "NON CONTROLLATO: git diff non è riuscito"; exit; }
     [ -z "$out" ] || printf '%s\n' "$out"
     echo "chiavi della chiave di default del main del remoto confrontate con RICIFRATURA"
   )
   ```

   Su una rotazione arrivata pulita stampa la sola riga finale. Ogni riga sopra è una `.gpg` del
   `main` del remoto diversa da quella che la rotazione, o l'ultimo riparo, ha scritto: una `A` o una
   `M` è una concessione con la chiave vecchia, e si ripara come una concessione mergiata dopo la
   rotazione (più sopra): la `.gpg` si toglie sempre, e si concede di nuovo solo a chi la chiave la
   deve avere, non, per esempio, a chi è uscito. Il riparo si fa dal clone che ha ruotato, sul branch
   su cui sta, e ogni `pull` di questo riparo ha la forma `git pull --no-rebase --ff --no-edit origin
   main`: con due storie divergenti un `git pull` nudo, in un clone che non configura `pull.rebase`
   né `pull.ff`, esce 128 senza fare niente, e con `pull.rebase` fa un rebase, che riscrive i commit
   del riparo, e con loro lo sha che `RICIFRATURA` deve indicare.

   **L'elenco da riparare è quello che il controllo stampa dopo il `pull` del riparo**, non il primo:
   si fa `pull`, si rilancia il controllo con la stessa `RICIFRATURA`, e si riparano tutte le righe
   `A` e `M` che stampa questa seconda volta, perché il `pull` può aver portato anche una concessione
   arrivata dopo il primo controllo, e il commit del riparo la conterrebbe. Se la `.gpg` di una riga
   `A` o `M` nel clone non c'è, il remoto è andato avanti dopo il `pull`: di nuovo `pull` e
   controllo. Una riga `D` è una `.gpg` che la rotazione aveva scritto e che un merge ha tolto da
   `main`, e nel clone, dopo il `pull`, non c'è: non consegna la chiave vecchia a nessuno e non si
   ripara; se quella persona deve avere la chiave, gliela si concede di nuovo, altrimenti non si fa
   niente, e il secondo messaggio non la aspetta. Subito dopo l'ultimo commit del riparo, prima di
   spingerlo, `RICIFRATURA=$(git rev-parse HEAD)`; quando il riparo è su `main`, col push o col
   merge, il controllo si rilancia: una concessione arrivata dopo quel `pull` non sta nel commit di
   riferimento, e compare. Con `RICIFRATURA` spostata dopo averne riparata una sola, o su un commit
   che ne contiene una non riparata, il controllo non la mostrerebbe più.

   Lanciato prima che la rotazione sia su `main` elenca le `.gpg` di tutti i key holder, ed è la
   prova che sa dire di no; quelle righe non si riparano. Quando non può concludere, la riga finale è
   `NON CONTROLLATO` col motivo. Guarda il `main` del remoto nel momento in cui lo si lancia: un
   branch con la chiave vecchia mergiato dopo non lo vede, ed è il caso del riparo nel dubbio. Una
   concessione rifatta dopo la rotazione compare anche lei, perché la rotazione non l'ha scritta:
   per questo il controllo si lancia prima di rifarne una.

   **La ricifratura si fa dal clone che ha ruotato**, l'unico che ha insieme la chiave nuova e i
   file in chiaro. Il controllo elenca anche un file che un clone rimasto sulla chiave vecchia ha
   cambiato o aggiunto dopo la rotazione, quando è arrivato su `main`, se la chiave vecchia esportata
   non è ancora cancellata, e quel file il clone che ha ruotato non lo decifra. Per elencarlo il
   controllo si lancia da un clone nuovo, sbloccato con la chiave nuova anche se `unlock` esce con
   `tampered`. `--renormalize` non lo ricifra, e il kit non ha una procedura
   misurata per rimediare. Per questo l'annuncio chiede agli altri key holder della chiave di
   default di non committare file di quella chiave, da nessuno dei loro cloni, fra la propria
   risposta all'annuncio e il rientro di quel clone (più sotto): è una richiesta. Da un clone
   rientrato sì: un file cifrato cambiato e spinto con la
   chiave nuova non ferma né il rientro di chi viene dopo né questo controllo.
   Dopo una rotazione rimasta a metà, un clone nuovo sbloccato con la chiave nuova esce con
   `encrypted file has been tampered with!`, e la chiave gli resta installata: il controllo si
   lancia anche da lì.

   **Gli altri key holder della chiave di default rientrano con una sequenza precisa**: chi ha solo
   una named key non rientra, perché la rotazione non tocca la sua chiave. Quindi la rotazione va
   annunciata e coordinata: su un clone ancora sbloccato con la chiave vecchia il pull che la porta
   può fermarsi con `encrypted file has been tampered with!` e lasciare l'albero a metà, con file
   che risultano cancellati. Si comunica **due volte**, salvo a chi l'owner viene a sapere a rotazione
   già fatta, che riceve il solo secondo messaggio (più sopra). L'annuncio va prima dell'elenco dei branch qui
   sopra, e chiede a loro tre cose, per ognuno dei loro cloni: di spingere, o scartare, il lavoro
   sui file
   della chiave di default che sta solo nel clone (commit non spinti, su qualunque branch, compreso
   uno che concede la chiave di default, modifiche non committate e `stash`: uno stash fatto con la
   chiave vecchia, dopo la rotazione non si riapplica), di rispondere quando l'hanno fatto, dicendo
   anche a chi hanno concesso la chiave di default su un branch che non è su `main`, e da lì di non committare quei file né concedere la chiave di default da un
   clone finché quel clone non è rientrato. Un
   commit spinto dopo l'elenco non ci compare, quindi l'elenco si lancia quando hanno risposto.
   Rientra con loro, e riceve i due messaggi, la persona a cui la chiave di default la concede un
   branch che l'elenco mostra, anche chiuso, se la chiave la deve avere: l'annuncio le va dopo
   l'elenco, che si rilancia quando ha risposto (più sopra). Un
   job che committa da solo l'annuncio non lo legge: lo si ferma fino al suo rientro, e il suo lavoro
   non spinto su quei file lo spinge o lo scarta chi lo gestisce, prima dell'elenco. Il secondo
   messaggio va dopo i due controlli, a rotazione arrivata su `main`, e dopo il riparo se il secondo
   ha elencato una concessione, e porta lo sha del `main` del remoto da quando
   contiene la rotazione, quello che
   `git fetch -q origin '+refs/heads/main:refs/remotes/origin/main' && git rev-parse refs/remotes/origin/main`
   stampa a rotazione arrivata su `main`, col push o col merge che ce la porta. Non lo sha del commit
   di `--renormalize` nel clone che ha ruotato: un merge con squash o con rebase, o un rebase per
   integrare un push respinto, lo riscrivono, e la verifica di chi rientra non lo troverebbe mai e
   chiuderebbe `NON CONCLUSIVA` anche dopo un rientro riuscito. Chi rientra chiude il rientro con
   quel messaggio: la sua verifica pretende quel commit, perché un rientro fatto prima che la
   rotazione sia sul remoto reinstalla la chiave vecchia e senza quel commit la verifica passerebbe.
   In un'istanza di org come si rientra sta in un testo solo per profilo, che ogni membro ha nell'umbrella,
   e i due messaggi lo nominano. Qui non si ricopia:

   - **nel profilo semplice**, il `README.md` dell'umbrella, sezione «Se cambia la chiave di un repo che
     cifra»: un clone nuovo al posto del vecchio, qualunque sia lo stato del vecchio. Dove questo passo
     dice che il rientro si ferma su un branch di prima, lì quel branch non si porta avanti: la modifica
     si rifà da `main` nel clone nuovo;
   - **nel profilo rigoroso**, `clone-update.md` (nel kit `templates/org-annex/umbrella/clone-update.md`),
     passo 7, sezione «Dopo una rotazione della chiave di default»: la sequenza, la stessa su `main` e su
     un altro branch, che porta avanti il clone che c'è, con quello che fa chi ha già tirato e chi tiene
     più branch locali.

   Vale anche per il clone di un job, che sblocca con la chiave esportata nuova. La history resta comunque leggibile con la
   chiave vecchia: il passo 2 non diventa opzionale. Misurato su git-crypt 0.7.0 con chiavi GPG usa
   e getta: prima di `--renormalize` la chiave esportata prima della rotazione decifra la versione
   corrente dei file, dopo non ne decifra nessuno.

   Vale per la chiave di default. La `confidential` si cambia con `crypt-access revoke`, che la
   ricifratura la fa da sé (sezione «Dare, provare e togliere la chiave `confidential`»). Su un'altra
   named key questa sequenza non è mai stata eseguita e non si prescrive, e per chi ne aveva una il
   passo che protegge è il 2.

**Cancellare il solo file della chiave senza ruotare rende veritiera la tabella e non revoca
niente**: è una scrittura contabile, utile, e non è sicurezza.

## Perdere la chiave

**Perdere la chiave GPG non è perdere il repo, se c'è ancora un clone sbloccato.** La chiave del
repo vive in `.git/git-crypt/` di quel clone e da GPG non dipende più: `git-crypt export-key
<file>` la estrae e `git-crypt unlock <file>` sblocca qualunque altro clone. Misurato su un repo
con un solo key holder: distrutta la keyring, il clone sbloccato continua a leggere i file
cifrati, e l'export produce gli stessi 148 byte dell'export fatto prima della distruzione.

Da lì si rientra generando una chiave GPG nuova e rifacendo i passi 4, 5 e 7; il fingerprint
vecchio si toglie dalla tabella dei key holder e il file della chiave dal repo.

**Il caso senza uscita è un altro, e va nominato per quello che è**: nessun clone sbloccato da
nessuna parte, e nessuna chiave esportata. Lì non esiste comando, e lo strumento lo dice —
`git-crypt unlock` risponde «no GPG secret key available to unlock this repository» ed esce **1**.
Il contenuto cifrato resta cifrato.

**Il caso della chiave persa non è trattato in nessun altro documento del kit**: nel documento
dell'owner il fingerprint compare nell'offboarding, cioè nel caso in cui la persona se ne va **con**
la chiave, non in quello in cui la perde.

**E la chiave esportata di un job è anche la copia di servizio del repo**: se un server ce l'ha, il
caso senza uscita non si presenta. È una ragione in più per sapere dove sta quel file e chi lo
legge, e `docs/hosting.md` ci si sofferma.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del
kit, che non viaggiano con questo repository: `adr/0002-multi-person-distribution.md` (il doppio
gate per repo e il registro dei key holder), `adr/0004-harness-taxonomy.md` (le tre specie di
credenziali e il confine di fiducia dell'host) e `adr/0007-enforcement-boundary.md` (dove va il
presidio, e perché alla pubblicazione e non al commit).
