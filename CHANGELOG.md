# CHANGELOG - kb-kit

A chi serve: a chi ha un'istanza costruita con questo kit e ha appena aggiornato la propria
copia. Questo file dice **cosa è cambiato** e **cosa devi rifare**.

Le voci marcate **ISTANZE** chiedono un'azione su un'istanza che esiste già; le altre riguardano
solo chi istanzia da zero. Il sottoinsieme **ISTANZE (manuale)** è quello che nessuno strumento
consegna, perché non tocca nessun file confrontabile: `scripts/template-check` lo elenca a parte,
in coda, fino alla voce che dichiari di aver letto in `.changelog-seen`.

**Il giro di aggiornamento sta in `docs/updating.md`**, che dice in che ordine si fanno i passi e
come si verifica di essere arrivati.

**Questo file parte dal primo rilascio di questo repository**, e non è una perdita: quello che è
successo prima è già dentro i file che hai in mano. Le versioni sono quelle di `.kb-kit-source`,
non le date di lavorazione del kit.
## 2026-12-27 (duecentosettantaseiesimo giro: `update-instance` aggiorna anche un'istanza di org nata a mano, senza manifest, e dice prima quale strada vale; `index-audit` non esce più rosso su un indice cifrato che il forge non può leggere; il ruleset si applica dopo aver visto verde il controllo)
### `index-audit` non conta più come rilievo un indice cifrato su un clone senza la chiave

**ISTANZE (manuale).** Un function repo con l'overlay cifrato dichiara cifrato `index.md`. Su un clone senza la chiave, come quello
del workflow dei controlli sul forge, `scripts/index-audit` trovava al posto dell'indice il blob cifrato, lo contava fra gli indici
non letti e usciva 1: il controllo «kit: controlli» restava rosso a ogni push e a ogni PR, un rosso vero sullo stesso job non si
distingueva più da quello, e nel profilo semplice nessuna PR si univa. Adesso un indice che comincia con l'intestazione di git-crypt
**e** che git dichiara sotto un filtro `git-crypt` (anche con una chiave con nome), su un clone che la chiave di quel filtro non
l'ha, non è un rilievo: lo strumento stampa `NON
GUARDATO <indice>  cifrato con git-crypt, e questo clone non ha la chiave`, lo conta a parte in coda alla riga di riepilogo (`; 1
indici cifrati senza la chiave`, che compare solo se è maggiore di zero) ed esce 0. Le pagine di quell'indice non entrano nel
perimetro: lì «0 pagine in perimetro» è lo stato atteso, e l'indice si controlla da un clone sbloccato, dove lo strumento lavora
come prima. Su una riga `catalog` le pagine rientrate sotto un prefisso ritirato si cercano lo stesso, perché quella domanda non
legge l'indice. Un indice che non si legge per un'altra ragione (non UTF-8, o con quell'intestazione ma senza un pattern che lo
dichiari cifrato) resta un rilievo, con uscita 1; e lo resta un indice che porta l'intestazione su un clone sbloccato, che la
chiave ce l'ha: è un file committato già cifrato, e quel clone è il solo posto da cui si vede. **Perché 0 e non 3**: il workflow tratta un 3 come avviso solo se lo stesso audit
usciva 3 anche sulla base dell'intervallo; la PR che accende la cifratura dell'indice passerebbe da 0 a 3, uscirebbe rossa, e col
ruleset che il kit stampa non si unirebbe mai. Il prezzo: l'uscita non distingue questo caso da un repo pulito, e la fonte resta la
riga di riepilogo. **Che cosa rifare**: niente se il workflow prende il kit dal suo branch principale, che è il default; se fissi
la versione del kit con la variabile `KB_KIT_REF`, portala a una versione che porta questo giro, o il controllo resta rosso. Chi
aveva rimandato il ruleset di un repo cifrato per quel rosso può riguardare il controllo.

### `update-instance` aggiorna un'istanza di org nata a mano, senza manifest, e dice prima quale strada vale

**ISTANZE (manuale).** Un'istanza di org costruita a mano, o nata prima di `setup-instance`, lo strumento la rifiutava, ma solo
dopo aver chiesto un manifest, e la fusione file per file restava una ricetta da eseguire a mano su ogni file. Che cosa cambia:

- `scripts/update-instance <umbrella> --status` non vuole un manifest e non scrive: per l'umbrella e per ogni function repo clonato
  dice come è nato (da `setup-instance` o a mano), da quale kit vengono i suoi file, che profilo dichiara, e in fondo quale strada
  vale, col comando. Si lancia prima di scrivere un manifest, che serve a una sola delle due strade;
- `scripts/update-instance <umbrella> --file-by-file [--profile simple|strict] [--kit <clone con la storia>] [--maintainers @a,@b]
  [--apply]` è la ricetta del passo 3 di `docs/updating.md` eseguita su ogni path del template e su ogni repo clonato. I repo li
  legge dal clone: l'umbrella, e le sottocartelle che sono un repo, che il suo `.gitignore` ignora e che portano un segno del
  template (`.kit-profile`, la regola `repo-declarations.md`, un `CLAUDE.md` o `AGENTS.md` coi blocchi del kit, o `index.md`
  accanto a `log.md`); un altro repo clonato lì sotto, o uno il cui `.git` git non legge, lo nomina, non lo tocca, e con `--apply`
  esce 1. Sceglie il testo del profilo
  per i file che ne hanno due, toglie i file del solo rigoroso da un repo che passa al semplice, riconosce la cartella della skill
  rinominata (dal testo del template che porta, e fra più d'una dal nome che la guida prescrive) e `community-profile.md`, e prende come base
  il template al commit che il repo nomina o, se non lo nomina, la versione più vicina alla copia: per questo `--kit` vuole un
  clone con la storia intera, e con uno superficiale lo strumento si ferma; si ferma anche se un repo è già allineato a un kit più
  nuovo di quello installato, perché fonderlo lo riporterebbe indietro (lo vede se il clone dato come `--kit` quel commit lo
  porta; se non lo porta il repo esce «senza un'ancora che la storia del kit abbia», e prima si aggiorna il clone). Una riga dell'istanza che è la riga del template coi
  segnaposto sostituiti non passa per testo vostro: dove il kit la toglie o la cambia il valore va via con lei, e una `nota` per
  file elenca i valori che dopo l'aggiornamento non restano in nessun'altra riga riempita. Le righe nuove del kit arrivano coi loro
  segnaposto, e un'altra `nota` per file li elenca. Un hook o un workflow in cui l'istanza aveva aggiunto righe arriva com'è nel
  kit, come prescrive il confronto, e una `nota` dice che quelle righe vanno via. Per un function repo il cui
  `.gitattributes` cifra `index.md` o `log.md` la proposta è fusa contro `.gitattributes-encrypted-overlay` e non contro il file
  standard, che usciva uguale e lasciava fuori la riga che cifra le voci di `log/`: senza quella riga le voci nuove del journal
  andrebbero sul remoto in chiaro. `.gitattributes` resta una proposta, che scrive chi aggiorna: finché non è scritta lo
  strumento lo dice con una riga `ATTENZIONE` nel piano di quel repo, che conta fra i punti da rileggere, e se la proposta porta dei conflitti lo dice la sua riga. Con `--maintainers`, verso il
  semplice, scrive `.github/CODEOWNERS` o completa quello che c'è in `.github/`. Il piano ha le stesse righe e le stesse uscite della strada col
  manifest. A differenza di quella, un'istanza che non ha scritto niente di suo qui non arriva byte per byte allo stato di una
  nuova: restano da sostituire i segnaposto delle righe nuove, e da risolvere i conflitti dove l'istanza ha ricomposto una riga.
  Due limiti dichiarati: senza un commit del kit nominato dal repo, un file che l'istanza aveva tolto apposta torna come un file
  nuovo, e il piano lo marca; e un function repo non clonato si riconosce solo dal `.gitignore` dell'umbrella, di cui lo strumento
  stampa le cartelle che mancano, sono vuote, o hanno un `CLAUDE.md` senza essere un repo, fra quelle scritte con la barra finale. I file che un repo cifra non li legge: lì il cambio del kit lo porta a mano chi ha la chiave;
- col manifest, un function repo che non è clonato sotto l'umbrella non ferma più lo strumento: lo salta, lo nomina e con
  `--apply` esce 1, e quel repo lo aggiorna poi chi lo ha, con lo stesso manifest e lo stesso profilo. Una cartella con quel nome
  che non è un repo suo lo ferma ancora, e lo ferma una funzione del manifest che l'umbrella non ha mai avuto;
- su un function repo che cifra `log.md` (l'overlay cifrato) `template-check` esce 1 per la sola riga `manca la riga 'log.md merge=union'`, che
  la variante cifrata toglie di proposito. `update-instance` adesso la riconosce, lo dice, e non la conta fra le cose da
  rileggere: prima quel repo usciva a ogni aggiornamento con un avviso che parlava di un testo cambiato o di un'ancora sbagliata.

**Che cosa rifare**: niente su un'istanza già aggiornata, con un'eccezione. Chi ha già aggiornato a mano un function repo con
l'overlay cifrato, con la ricetta di prima, guarda che la riga che cifra le voci del journal ci sia: `git -C <repo> check-attr
filter -- log.md log/<una voce>.md`, col nome di una voce che c'è o di quella che sta per scrivere, deve rispondere lo stesso
filtro per tutti e due (il comando risponde per il nome che gli si dà, non per ogni voce possibile). Se la voce di `log/` risponde
`unspecified`, nessun confronto lo segnala e una voce scritta in `log/` va sul remoto in chiaro: o si aggiunge al suo
`.gitattributes` la riga `log/*.md` con lo stesso filtro di `log.md`, con una PR, o in quel repo il journal resta in `log.md`. Chi deve aggiornare un'istanza nata a mano parte da `--status`.

### La coda del forge si stampa senza manifest, legge `CODEOWNERS` dall'indice, e mette il controllo verde prima del ruleset

**ISTANZE (manuale).** `scripts/update-instance <umbrella> --forge --profile simple` non vuole più un manifest: i repo li legge dal
clone e il loro nome sul forge da `origin` di ciascuno (un URL di GitHub, senza distinguere le maiuscole), e se un clone non lo
dichiara, o due cloni dichiarano lo stesso repo, si ferma e lo dice; con più URL su `origin` vale il primo, quello da cui git
scarica. Col manifest davanti
confronta quei nomi col manifest, e se non coincidono si ferma invece di stampare comandi per il repo sbagliato. `CODEOWNERS` lo
legge dall'indice e non dall'ultimo commit: un file già passato da `git add` non esce più come mancante, e la coda dice quando è
solo in staging. E nel profilo semplice, prima del comando che applica il ruleset, la coda (anche quella di `update-instance` col
manifest e di `--file-by-file`) stampa per ogni repo il comando che legge il controllo «kit: controlli» sull'ultimo commit di
`main`. **Che cosa cambia nel gesto**: il ruleset di un repo si applica solo dopo aver visto `success` su quel controllo, perché lo
rende obbligatorio, e applicato su un `main` rosso ferma da quel momento ogni PR che non corregge quel rosso. Si legge il
controllo per nome e non l'esito della run, che esce rossa anche per il solo job consultivo `kit: template-check`; `null` vuol
dire che il controllo sta ancora girando, e una risposta vuota che non ha ancora girato: in nessuno dei due casi è verde. La riga della coda sul journal nomina a parte i repo che
lo cifrano, dove `agent_writable` non si tocca. **Che cosa rifare**: niente dove il ruleset è già applicato
e le PR si uniscono. Dove non è ancora applicato, prima il controllo.

### La skill di aggiornamento porta i passi che lasciava a chi aggiorna

**ISTANZE (manuale).** `kb:update` dice ora, nel punto in cui servono: come si sceglie la strada (`--status`,
passo 1); che un'istanza rigorosa che passa al semplice lavora sul branch personale che ha già, portato a `main` dopo aver guardato
che non porti commit non uniti, e non ne apre uno accanto (passo 3); come si applica repo per repo la voce sul journal in `log/`, e che un repo che cifra il journal ci passa solo nel
commit che porta la riga `log/*.md` (passo 4); dove finisce un paragrafo del template che l'istanza ha riscritto o tradotto, e dove
va un blocco normativo nuovo in una sezione riscritta (passo 5); che un function repo che cifra `log.md` non arriva a zero
divergenze, perché resta la riga `manca la riga 'log.md merge=union'` che la sua variante toglie di proposito, che quella riga
non si aggiunge, e che lì la verifica la fa `git check-attr` sulle voci di `log/` (passo 5); come si chiudono gli avvisi di `refs-audit` che l'aggiornamento stesso produce (passo 6); la forma del
merge che il gate non fa, e tre cose del gate che non stanno nell'istanza: il clone bloccato per un repo che cifra e chi produce
il verdetto, che sono nella guida del kit, e da quale copia delle skill legge il revisore (passo 7); che `git-crypt lock -a`
cancella dal clone tutte le chiavi, e che dove anche una sola non si può riavere il clone non si blocca (passo 7); il controllo verde prima del ruleset (passo 8).
E dice che cosa costa rimandare un rilievo che c'era già e che fa uscire 1 uno strumento: dal merge il workflow lo conta rosso
sul forge, e nel semplice, col ruleset, si unisce solo una PR che lo corregge (passo 6); che una voce di journal già scritta non si riscrive per prendere il testo nuovo
del template (passo 5); e che un function repo sbloccato sotto l'umbrella ferma anche il gate dell'umbrella (passo 7).
`docs/updating.md` porta, di questi: la strada, il branch personale, la voce sul journal repo per repo, gli avvisi di `refs-audit`,
il costo del rimandare, il controllo verde prima del ruleset, e la verifica del function repo con l'overlay cifrato.
**Che cosa rifare**: niente; vale dal prossimo aggiornamento.

## 2026-12-26 (duecentosettantacinquesimo giro: il privacy guard legge le righe che cominciano con `++` e i file che git tratta da binari, `crypt-audit` vede un'aggiunta in coda a un file cifrato, e gli audit non aprono un link che esce dal repo)
### `crypt-audit` vede il testo aggiunto in coda a un file cifrato

**ISTANZE (manuale).** `scripts/crypt-audit`, che il workflow dei controlli sul forge lancia su ogni PR e dopo ogni push su `main`,
confronta ora anche ogni file cifrato che un commit dell'intervallo modifica con la versione del commit genitore: se la versione
nuova comincia con tutta la vecchia ed è più lunga, i byte in più non li ha cifrati nessuno, e il file esce `IN CHIARO` con una riga
che lo dice (uscita 1). **Che cosa rifare**: niente sui file dell'istanza: lo strumento arriva col kit, e il workflow lo prende da lì.
Se fissi la versione del kit con la variabile `KB_KIT_REF`, portala a una versione che ha questo confronto: finché non la sposti il
workflow usa lo strumento vecchio, che su un'aggiunta in coda resta verde e non lo dice.
**Che cosa cambia da domani**: una PR o un push che portano un commit così escono rossi, anche se un commit dopo ha rimesso il file
com'era, perché la storia dell'intervallo lo porta. `git add --renormalize` lì non basta, perché git-crypt non apre un file alterato:
si riparte dalla versione di prima, si rifà la modifica da un clone sbloccato e il branch si riscrive senza quel commit; ciò che era
stato aggiunto in chiaro, se era riservato, va considerato esposto. Il perimetro, dichiarato nell'intestazione dello strumento: è la
rilevazione di questa sola forma, fra un commit e il suo genitore allo stesso path, non una verifica dell'integrità di un file
cifrato, per la quale restano il pre-commit dei cloni e la rilettura di chi unisce. Un file che la base porta già così non lo
segnala, e nemmeno una coda che la base raggiunge già nella propria storia: succede quando `main` viene riportato indietro a un
commit successivo a quello che l'ha aggiunta. E può uscire rosso a torto quando una versione cifrata intera
prende il posto di una troncata: lì il file nuovo è quello giusto, e lo dice chi unisce.

### Gli audit non aprono un link che non porta a un file versionato del repo

**ISTANZE (manuale).** `refs-audit`, `frontmatter-audit`, `deixis-audit` e `rules-audit` trattano ora un file in perimetro che è un
link simbolico come `index-audit` trattava già il proprio indice: lo aprono solo se risolve a un file versionato dello stesso repo.
Altrimenti non si legge ed è un rilievo, `ERRORE` per `refs-audit`, con uscita 1: `e' versionato ma esce dal repo attraverso un
link`, oppure `e' versionato ma risolve a un file che versionato non e'`. Anche un link verso un file di un sottomodulo esce così:
per lo strumento non è un file versionato di questo repo. Un file di regole
(`.frontmatter-rules`, `.deixis-rules`, `.index-rules`, `.refs-external`, `.refs-allow`, `.refs-ignore`) che è un link fuori dal
repo, o a un file non versionato, ferma lo strumento che lo legge con uscita 2, `index-audit` compreso; un file di regole che non è
un link si legge anche prima di committarlo, come prima. **Che cosa rifare**: niente, se nessun link versionato dell'istanza porta fuori dal repo o a un file non
tracciato. Altrimenti l'audit che ieri passava oggi lo segnala, e il rimedio è versionare il bersaglio o togliere il link. Dove lo
segnala dipende dal caso: un link che esce dal repo è un rilievo ovunque, sul clone e nel controllo sul forge; un link a un file non
versionato lo è solo dove quel file c'è, cioè sul clone di chi l'ha creato, mentre in un clone nuovo e sul forge è un link rotto, e
conta fra i file non letti. Il repo è il path che si passa allo strumento: lanciato su una sottocartella, un link che porta fuori da
quella esce dal repo, anche se resta nello stesso repository. I link a file versionati, come un `CLAUDE.md` che punta ad
`AGENTS.md`, si leggono come prima.

### Un link simbolico sotto un pattern cifrato viene rifiutato, al commit e sul forge

**ISTANZE.** git-crypt non cifra i link simbolici: di un link git versiona il bersaglio, e quel testo sta in chiaro nella storia anche
su un clone sbloccato. Ora `hooks/kit-precommit.sh` rifiuta il commit che scrive un link sotto un pattern `filter=git-crypt`, con un
messaggio suo (`questo commit mette un link simbolico sotto un pattern cifrato`), e `scripts/crypt-audit` lo riporta come `IN CHIARO`,
dicendo che è un link (uscita 1; se lo porta già la base, `GIA' SU MAIN` e uscita 4). **Che cosa rifare**: ricopia
`hooks/kit-precommit.sh` insieme a `hooks/privacy-precheck.sh`, come dice la voce sul privacy guard; `crypt-audit` arriva col kit
(con `KB_KIT_REF` fissata, quando la sposti).
**Che cosa cambia da domani**: un link come `ln -s normale.md link.secret.md` viene rifiutato anche se il suo bersaglio non ha niente
di riservato. Le uscite sono due: tenere il link fuori dai path che il pattern prende, o dichiararlo non cifrato nel
`.gitattributes`, con una riga `<path del link> -filter -diff` dopo il pattern, che è una modifica di chi mantiene quel file. Quella
riga deve arrivare su `main` prima del link, con una modifica a parte: il controllo sul forge legge i pattern anche dalla base della
PR, dove la riga non c'è ancora, e con il link e la riga nella stessa PR resta rosso. Un repo che ha già un link così su `main` vede
nel controllo sul forge un avviso a ogni PR, finché non sceglie una delle due, e al commit di un merge che porta quel link da `main`
il rifiuto scatta anche per chi il link non l'ha messo, se il merge si chiude con `git commit`; un merge automatico non esegue il
pre-commit, e lì il link lo vede il controllo sul forge. Il testo di quell'avviso nomina il solo rimedio dei
file («chi ha la chiave li cifra da un clone sbloccato»), che per un link non cambia niente: valgono le due uscite qui sopra. Misurato su 24
repository che versionano dei link: nessuno ne ha sotto un pattern cifrato. `docs/troubleshooting.md` ha la voce del messaggio nuovo.

### Il privacy guard legge anche le righe che cominciano con `++`, i file che git tratta da binari e le righe in un'altra codifica

**ISTANZE.** `hooks/privacy-precheck.sh` e il controllo della denylist per-clone in `hooks/kit-precommit.sh` leggono ora anche il testo
che un commit aggiunge nelle forme qui sotto, e lo leggono dallo stesso punto: il secondo lo chiede al primo.

- le righe aggiunte si riconoscono dalla loro posizione nel diff e non da come cominciano: una riga di contenuto che comincia con
  `++` passa dai detector e dalla denylist come le altre. Il diff si chiede a git in una forma fissa, che non dipende dalla
  configurazione di chi committa (i colori, un programma di diff esterno, un `textconv`). Chi ha git
  configurato con `diff.submodule=diff` vedeva letto anche il contenuto di un sottomodulo: ora si legge il solo puntatore, e il
  contenuto si controlla nel repository del sottomodulo. Dove chi committa ha un `textconv` per un
  file, il guard legge anche le righe che quella conversione aggiunge, in più e non al posto del resto: è così che il testo di un
  file cifrato con git-crypt resta letto al commit su un clone sbloccato, come prima, salvo i file cortissimi detti nei limiti;
- un file che git tratta da binario ma che è testo si legge per intero, riga per riga, da tutti i detector e dalla denylist. I casi
  sono tre: un file che un attributo dichiara `-diff` o `binary`; un testo in una codifica a due byte come UTF-16, anche quando sta
  in coda a un testo a un byte; un testo che porta dei byte NUL, per esempio come separatori di campo;
- negli altri binari (immagini, archivi, PDF) il solo detector della chiave privata legge le sequenze di caratteri stampabili; un
  NUL chiude la sequenza, salvo dove è la metà di un carattere a due byte. La
  riga che stampa porta, dopo il numero, `[binary: <file>]`, e nel nome ogni carattere che non è una lettera, una cifra, `/`, `.`,
  `_` o `-` compare come `_`. Indirizzi, IP e denylist lì non guardano: è un limite dichiarato, non un file pulito;
- una riga con un byte che il locale non decodifica (un file in latin-1 su una macchina in UTF-8) si legge come le altre;
- l'audit dell'albero, `privacy-precheck.sh tree`, che è anche quello che gira sul forge, legge gli stessi file. Non segue più i link
  simbolici: di un link il repo versiona il bersaglio, non il contenuto che ci si trova. E legge tutto il repo anche quando un file
  versionato ha un nome che comincia con `-`;
- se git, o uno degli strumenti da cui il testo passa (`tr`, `awk`, `sed`, `wc`, `grep`, `xargs`), non risponde o si ferma a metà,
  il guard rifiuta con un messaggio suo invece di rispondere `nothing to scan`: `reading what to scan did not succeed` oppure
  `looking for '<detector>' in the text to scan did not succeed` (uscita 3) per i detector, `the per-clone denylist has not been
  applied` per la denylist, anche quando a fermarsi è il `grep` che cerca i pattern della lista. Lo stesso quando sul clone un
  programma di conversione (`textconv`) non gira su un file del commit: il testo che mostrerebbe non si può leggere, e prima del
  rifiuto una riga dice che la causa è quella (`the diff of the files that have a 'textconv'`);
- `privacy-precheck.sh` accetta un argomento solo, `staged` o `tree`: con un altro valore, con un argomento vuoto o con un secondo
  argomento esce 3 con una riga `usage:` invece di eseguire il controllo del commit.

**Che cosa rifare**: ricopia `hooks/privacy-precheck.sh` e `hooks/kit-precommit.sh`, **insieme**, in ogni repo che ha la cartella
`hooks/`. Col solo `kit-precommit.sh` nuovo, un repo che ha una denylist per-clone rifiuta ogni commit con `reading the staged
changes did not succeed`: `docs/troubleshooting.md` ha la voce di quel messaggio. Un commit interrotto non lascia più nella cartella
temporanea una copia della denylist: se ne trovi di vecchie (`privacy-patterns.*` in `$TMPDIR` o in `/tmp`), cancellale.
**Che cosa cambia da domani**: un commit può essere rifiutato se aggiunge una riga, o tocca un file, che il guard prima non leggeva
e che porta un indirizzo, un IP, una chiave o un token della denylist. Di un file binario che è testo il guard legge il file intero
e non le sole righe cambiate, anche quando il commit lo rinomina soltanto: un valore che quel file porta già viene segnalato a ogni
commit che lo tocca, finché non lo si toglie o, per un indirizzo o un IP che il repo contiene per costruzione, non lo si dichiara in
`.kit-tier`. Sul forge il controllo `privacy-precheck.sh tree` può uscire rosso su un file che il repo porta da tempo: è contenuto
che nessuno aveva letto, e il rimedio è lo stesso.
**I limiti.** Un file cifrato con git-crypt il cui testo è di 22 byte o meno non si legge al commit nemmeno su un clone sbloccato,
perché `git-crypt diff` non ne stampa il testo: era così anche prima. Un testo in una codifica a due byte che porta caratteri fuori da
Latin-1 e dalla punteggiatura tipografica (in UTF-16 il polacco o il cirillico, o
un simbolo come ✅ in un file corto) si legge come un binario: lì guarda il solo detector della chiave.
Al contrario, un binario fatto quasi solo di stringhe si legge come testo: fra i cataloghi di traduzione compilati (`.mo`) uno su
quattro, e su un repo pubblico gli indirizzi che porta bloccano finché non si dichiarano in `.kit-tier`. Un file binario che git
prende per testo, perché nel tratto iniziale che git guarda non c'è nessun byte NUL, passa riga per riga da tutti i detector, come
prima, e lì i NUL si tolgono soltanto: due campi separati da un NUL si leggono attaccati. Lo stesso in un file che git tratta da
binario dove i NUL sono almeno un byte su quattro, come dei campi a larghezza fissa riempiti di NUL: si tolgono tutti; e dove
sono pochi, un campo di un solo carattere fra due NUL si legge attaccato ai due vicini. La denylist si confronta nel locale di chi
committa: un pattern con una lettera accentata combacia solo con un testo nella stessa codifica della lista, e in un locale UTF-8 un
`.` del pattern non attraversa un byte fuori codifica. Quando il blocco viene da un file binario che è testo, la riga stampata non
dice in quale file sta: `bash hooks/privacy-precheck.sh tree` stampa il path davanti a ogni riga. Nell'audit dell'albero, di `grep`
che legge i file di testo si conosce il solo esito: uno che non stampa niente, o che si ferma su un errore a metà, non si distingue
da uno che ha letto tutto; e lì non si legge il testo del bersaglio di un link (al commit sì), né un file che non si riesce ad
aprire.
**I tempi**, in secondi, misurati su file generati e su una macchina sotto carico, prima e dopo. Al commit: un testo ordinario 0,04
e 0,06; 1.500 immagini 0,11 e 1,1; un binario da 50 MB 0,03 e 2,2; un testo in UTF-16 da 13 MB 0,11 e 3,7; un CSV da 40 MB 12,2 e
19,5, e lo stesso file dichiarato `-diff` 0,30 e 20,8; 2.000 testi piccoli 0,19 e 0,46; 3.000 immagini piccole 0,22 e 1,1; 2.000
file piccoli dichiarati `-diff` 0,16 e 10,4. Nell'audit dell'albero: i 185 file del kit 2,8 e 4,2; 3.000 immagini, 2.000 file `-diff`
e 2.000 testi 0,06 e 6,4; i file grandi qui sopra, circa 150 MB, 26 e 51. Il costo cresce con i byte che il guard legge, con due
eccezioni che crescono col numero dei file: un file che git tratta da binario ma che è testo si legge da solo, circa 5 millisecondi
l'uno, e nell'audit dell'albero ogni file che git tratta da binario costa circa 1 millisecondo.
`docs/hosting.md` dice che cosa l'audit dell'albero legge adesso.

### Una chiave privata sotto `.github/` ferma il commit e il controllo sul forge

**ISTANZE.** Il detector della chiave privata di `hooks/privacy-precheck.sh` legge ora anche ciò che sta sotto `.github/`, al commit e
nell'audit dell'albero che gira sul forge; indirizzi e IP lì restano fuori, come prima, perché la configurazione di un forge li
porta per costruzione. **Che cosa rifare**: ricopia i due hook, come per la voce qui sopra. **Che cosa cambia da domani**: un file
sotto `.github/` che porta la riga di intestazione di una chiave privata, per esempio un workflow che la scrive con un `echo` o la
cerca con un `grep`, ferma il commit che lo tocca e fa uscire rosso `privacy-precheck.sh tree`, anche sul forge. Su quel detector non
c'è niente da dichiarare: la riga si spezza o si toglie. Misurato sulle cartelle `.github/` di 62 repository, 1.058 file: nessuno
porta una riga così, mentre 23 portano un indirizzo e 44 un numero che il detector degli IP prende. `docs/hosting.md` dice la regola
nuova.

## 2026-12-26 (duecentosettantaquattresimo giro: il review gate gira senza i moduli, gli hook e le impostazioni del repo in review)
### Il review gate parte con le impostazioni di chi lancia, e chiama git e python senza passare dal repo in review

**ISTANZE (manuale).** Quando `scripts/review-gate` rivede un branch, adesso: il python con cui legge la politica del gate e il verdetto
parte da una cartella neutra; i comandi git del gate girano senza gli hook del repo, tranne il push di `--merge`, che passa sempre dal guard pre-push
di `main`; e il reviewer parte con le impostazioni di chi lancia, non con quelle del repo in review (`claude` con
`--setting-sources user --strict-mcp-config`, `codex` con il repo dichiarato non fidato per quel solo giro). Il reviewer apre il `CLAUDE.md`
e le regole del repo perché il prompt glielo chiede; `claude` non riceve più da solo il `CLAUDE.md` di una cartella sopra il repo, né i file
che questi importano con `@`, come già non li riceveva `codex`.
**Che cosa rifare**: aggiorna il kit su ogni macchina da cui si lancia il gate; in un'istanza non c'è nessun file da ricopiare. Poi cinque
controlli, ciascuno solo se ti riguarda. Se contavi che il reviewer applicasse una regola scritta solo nel `CLAUDE.md` dell'umbrella o in un file
importato con `@`, riportala nel `CLAUDE.md` o in `.claude/rules/` del repo. Se contavi che il `.claude/settings.json` del repo, o il `settings.local.json` accanto, valesse per il reviewer: un modello o un effort si
dichiarano con `REVIEW_GATE_MODEL` e `REVIEW_GATE_EFFORT`, una regola `permissions.deny` o una variabile di `env` si spostano nelle impostazioni
utente di chi lancia. Se un hook tuo doveva partire durante la review (un `post-checkout`,
per esempio), non parte più. E se la tua CLI `claude` è vecchia e non conosce una delle due opzioni, il gate esce `2` con l'errore della CLI:
aggiornala. E se `python3` viene da uno strumento che sceglie la versione dalla cartella (asdf, mise), serve una versione globale: senza, il gate
esce `2` prima della review e lo dice, con `claude` sempre e con `codex` quando c'è un `triage.json` da leggere.
**E una regola d'uso, che vale anche dopo l'aggiornamento**: un branch scritto da qualcuno di cui non ti fidi si legge come differenza prima di
lanciarci il gate, `git diff --stat main...<branch>` e poi i file che comandano. La trovi in `docs/gate.md`, sezione «Uso».

## 2026-12-24 (duecentosettantunesimo giro: il `CLAUDE.md` della radice di una kb personale porta solo ciò che serve a ogni sessione)
### «Da dove si lavora» della radice personale è più corta, e non dice più che ogni organizzazione registra il guard

**ISTANZE.** Il `CLAUDE.md` della radice di una kb personale lo carica ogni sessione aperta sotto di lei, tier e organizzazioni compresi, ma
la sezione «Da dove si lavora» diceva soprattutto come ci si sposta **partendo dalla radice**. Quei gesti li dà già l'hook di avvio
`.claude/hooks/session-routing.py`, alla sola sessione aperta nella radice, quindi escono dal `CLAUDE.md`: la sezione passa da 1.876 a 839
byte. Restano la regola di fondo (il lavoro su un repo si fa da una sessione aperta in quel repo), che cosa si fa dalla radice, e la
riapertura della sessione fra due repo.
Esce anche una frase falsa: «i repo di un'organizzazione registrano quel guard». Il guard «leggi prima di scrivere» lo registrano i repo
che portano i template attuali delle org; un'organizzazione nata prima, o mai aggiornata, può non averlo, e una sessione che lavora lì si credeva protetta da un
controllo che non c'era. Per andare dalla radice a un'organizzazione si continua ad aprire una sessione nella cartella del suo repo.
**Che cosa rifare**, solo se hai la radice di una kb personale: nel suo `CLAUDE.md` sostituisci il blocco fra i marcatori `kit:normativo`
con quello di `templates/personal-umbrella/CLAUDE.md`, marcatori compresi, e lascia il testo tuo fuori dal blocco. Finché non lo fai,
`scripts/template-check <radice> --template personal-umbrella` esce `MANCA BLOCCO  CLAUDE.md` e `RESIDUO  CLAUDE.md`. Prima controlla che
la radice registri l'hook di avvio nel suo `.claude/settings.json`: senza, nessun testo di avvio dice più il gesto `/cd <tier>`, e resta la
riapertura della sessione, che va sempre bene. L'hook non cambia, e nei tier e nelle organizzazioni non c'è niente da rifare.

## 2026-12-24 (duecentosettantesimo giro: la guida della chat vale anche per un catalogo dei plugin già collegato)
### Un catalogo già collegato si porta su «Required», e un aggiornamento si verifica dal testo, non dalla data

**ISTANZE (manuale).** La sezione «La chat di claude.ai» di `templates/org-annex/README.md` diceva «Default access» su «Required» solo
fra i passi di chi collega il catalogo per la prima volta. Ora dice anche dove si cambia dopo: in «Marketplaces» per tutto il catalogo,
in «Plugins» per la sola voce. Dice come si vede che un aggiornamento è arrivato: chiedendo in una chat nuova un passo della versione
nuova, perché la data della voce in «Plugins» può restare quella di prima. «Se qualcosa non va» ha il caso della skill che risponde
ancora col testo vecchio.
**Che cosa fare**, solo se la tua org Team o Enterprise ha già un catalogo collegato: l'Owner controlla che la voce che porta
`contribute` sia su «Required». Con ogni altro valore, un membro senza il plugin può scrivere nella kb dalla chat senza le regole, e
senza saperlo.

## 2026-12-23 (duecentosessantottesimo giro: la guida della chat dice da dove un'org aggiunge il plugin `kb`, e perché ogni impostazione è quella)
### In un'org il plugin `kb` arriva da un catalogo privato, e a ogni rilascio serve un «Re-sync»

**ISTANZE (manuale).** Il punto 1 di «La chat di claude.ai» in `templates/org-annex/README.md` diceva che in un'org il plugin lo rende
«Required» la sincronizzazione dell'org, senza i passi. Ora li ha: «Sync from GitHub» accetta solo un repository **privato o
interno**, e quello del kit è pubblico, quindi serve un repository privato dell'org con un `marketplace.json` di una voce che rimanda
a `meridianoai/kb-kit`. Il testo da copiare è nella guida. La sezione dice anche **perché** ogni impostazione è quella: «Required»,
i tre override dell'Owner, «No restriction» come default.
Le altre correzioni nella stessa sezione: la app `claude-github-mcp-connector` va anche **sull'umbrella**, che la chat legge per la mappa dei
repo; chi vuole solo il connettore **non** spegne l'esecuzione del codice, che in un'org toglierebbe dalla chat anche le skill dei
plugin (documentazione di Anthropic); sul catalogo scrive solo chi mantiene l'istanza; e «Se qualcosa non va» ha due voci, per il catalogo che non compare e per la skill che in chat manca.
**Che cosa rifare**, solo se qualcuno usa la chat, con qualunque account: controlla che la app del connettore veda l'umbrella. In un'org, anche che «Plugins and skills» e «Cloud
code execution and file creation» siano accesi. Se avevi spento il secondo per usare solo il connettore, riaccenderlo riapre la sandbox:
nello stesso gesto togli i repo della kb dalla selezione della app `claude`, lasciandole il catalogo. E, dopo aver aggiornato il kit, l'Owner preme «Re-sync» sul catalogo in
«Marketplaces» (se il catalogo fissa uno `sha`, prima lo alza), o la chat resta alle skill di prima. Un'org che il plugin non ce l'ha ancora crea il catalogo col punto 1 della guida. Uno
che ha già la sola voce `contribute` va bene per la chat, dove si usa quella; per avere le altre in Claude Code si aggiunge `kb`. `docs/updating.md` e la skill di aggiornamento ora lo ricordano. Niente da rigenerare: nessun file dell'istanza cambia.

## 2026-12-23 (duecentosessantasettesimo giro: un'aggiunta in coda a un file cifrato non entra più in chiaro da un clone senza chiave)
### Il pre-commit rifiuta un contenuto nuovo in un file cifrato, dove il clone non sa cifrare

**ISTANZE.** Su un clone senza la chiave di git-crypt, chi aggiungeva del testo in coda a un file cifrato lo committava **in
chiaro**, con uscita 0: `hooks/kit-precommit.sh` guardava solo i primi dieci byte del file, che un'aggiunta in coda non cambia. Ora,
dove il filtro del file non è configurato, un file cifrato passa solo se il suo contenuto è già in un branch o in un tag (una rinomina, il ritorno a
una versione di prima), o se lo porta un'operazione in corso (un merge o un cherry-pick da un altro branch). Un contenuto nuovo viene rifiutato con
un messaggio suo, `questo commit cambia un file cifrato da un clone che non sa cifrare`, e il rimedio è in
`docs/troubleshooting.md`. Un clone sbloccato si comporta come prima. **Che cosa rifare**: ricopia `hooks/kit-precommit.sh` in ogni
repo che ha la cartella `hooks/`. Vale sui cloni che hanno attivato gli hook, e non guarda i commit già fatti: se da un clone senza
chiave qualcuno ha modificato un file cifrato, da un clone sbloccato quel file non si apre più (`encrypted file has been tampered with!`),
e ciò che era stato aggiunto è leggibile nella storia. Il controllo sul forge non lo segnala: guarda solo l'inizio del file.

## 2026-12-21 (duecentosessantacinquesimo giro: la guida della chat dice che cosa l'Owner di un'org impone davvero)
### Il punto 3 della sezione «La chat di claude.ai» non promette più una protezione piena

**ISTANZE (manuale).** Il punto 3 di «La chat di claude.ai» in `templates/org-annex/README.md` diceva che in un'org la protezione piena sta sui tre
override dell'Owner. Era più di quanto l'Owner impone: su Create branch, Create or update file e Push files non c'è nessun limite dell'Owner, e lì
decide ogni membro. Ora dice che **la sola protezione che l'Owner impone sono i tre override** (Merge pull request su «Restrict to always ask»,
Create repository e Fork repository su «Restrict to blocked»). **Che cosa rifare**: niente da rigenerare. Chi ha letto la frase di prima non deve
contare sul fatto che le scritture dalla chat siano coperte dai limiti dell'Owner: sulle tre scritture sopra restano alla scelta di ciascun membro.

## 2026-12-21 (duecentosessantaquattresimo giro: la guida della chat ha il ramo per un'org Team o Enterprise)
### La sezione «La chat di claude.ai» ha due rami, e un connettore GitHub in sola lettura va ricreato

**ISTANZE (manuale).** La sezione «La chat di claude.ai» di `templates/org-annex/README.md` descriveva i passi con le voci di un
**account individuale** (Customize > Plugins, la scheda Tools per sezione con «Interactive tools»), e un Owner di un'org Team o
Enterprise che la seguiva non trovava quelle voci. Ora ha **due rami**, **org Team o Enterprise** e **account individuale**, ciascuno con
le sole voci della sua interfaccia, scritte in inglese come l'interfaccia le mostra; il ramo individuale tiene le voci di prima.
**Che cosa cambia per l'org**: il connettore GitHub si aggiunge da «Plugins», catalogo «Anthropic Directory», plugin `github`, pulsante
«Set up connector» (non con «Add a custom connector»), senza intestazioni e senza impostare «Auto-connect», e lasciando «Everyone» del plugin su «Not available» (misurato: il connettore funziona lo stesso); la pagina del connettore
dell'Owner **mette solo limiti** («No restriction», «Restrict to always ask», «Restrict to blocked», con «Default restriction for
unconfigured tools» su «No restriction»), non ha l'impostazione per sezione, e «Always allow» e «Needs approval» li sceglie ogni
membro; i tre override sono Merge pull request su «Restrict to always ask», Create repository e Fork repository su «Restrict to
blocked»; «Skills from this connector» va spento. **Il passo dei membri** è un punto a sé (il 5): ogni membro collega il proprio
account GitHub al connettore, una volta, e di nuovo ogni volta che l'Owner ricrea il connettore. Le voci che un membro vede in quel
passo **non sono ancora misurate**, e la guida lo dice. I punti 6 e 7 della sezione, che erano il 5 e il 6, si sono spostati di uno: il
testo fisso per le istruzioni permanenti è ora al punto 7. «Se qualcosa non va» cambia in tre voci: il caso nuovo del connettore GitHub
aggiunto a mano con l'intestazione `X-MCP-Readonly` (la chat dice di avere solo strumenti di lettura e di non avere `issue_write`, e il
rimedio è separato per org e per account individuale), la voce sulle voci «github» dell'elenco, che ora distingue l'org dall'account
individuale, e quella sulla scrittura che la scheda Tools doveva fermare, che per un'org nomina i limiti dell'Owner e la scelta del membro.
**Che cosa rifare**: se hai configurato il connettore con la guida di prima, rileggi i punti 2, 4 e 5 col tuo tipo di account. **Se
nell'org il connettore ha l'intestazione `X-MCP-Readonly`, va ricreato**: un'intestazione non si modifica, quindi «Remove» sul
connettore vecchio, lo si aggiunge di nuovo dal plugin `github` senza intestazioni, e poi ogni membro lo collega di nuovo. La coda di
`setup-instance` porta la stessa sintesi, e `setup/SKILL.md` e `setup/AGENTS.md` la riassumono; niente da rigenerare, nessun file
dell'istanza cambia.

## 2026-12-20 (duecentosessantatreesimo giro: il testo della chat dice cosa fare fuori dalla kb, e chiama la skill col nome nudo)
### Il testo fisso per le istruzioni permanenti ha due frasi in più, e la skill si chiama `contribute`

**ISTANZE (manuale).** Il testo del punto 6 di «La chat di claude.ai» in `templates/org-annex/README.md` cambia in due punti.
**Due frasi nuove**, ciascuna in un capoverso suo, dopo quello che comincia «Per scrivere nella kb carica la skill»: «Fuori dai repo della kb
non cambiare file e non aprire branch: leggi, e per cambiare codice rimanda a Claude Code.» Serve perché la GitHub App che dà alla
chat la sandbox dell'esecuzione del codice sta spesso anche su repo che non sono della kb (codice, siti), e dalla sandbox nessuna
azione chiede conferma. La frase non vieta le **issue**: una skill dell'istanza che ne crea una fuori dalla kb (una bacheca di
attività, per esempio) continua a funzionare. **La seconda**, subito dopo: «Quando una skill caricata copre la richiesta, usa la skill e non gli strumenti di un altro connettore che fanno qualcosa di simile, come un CRM o un'app di note.» In una chat vera, a una richiesta di creare un compito personale, la chat non ha considerato la skill dell'istanza che lo crea e ha usato gli strumenti di altri due connettori installati nell'account. **La skill si scrive «contribute»**, senza il prefisso `kb:`, nelle due righe del
testo che la nominano: il prefisso è il nome del plugin e cambia con il modo in cui la skill arriva alla chat (col plugin del kit
intero è `kb:contribute`; in un catalogo dell'org è una voce di nome `contribute`), e il nome nudo vale per tutti e due. Il testo
resta sotto i 3.000 caratteri delle istruzioni dell'org. **Che cosa rifare**: se hai già copiato il testo nelle preferenze
personali o nelle istruzioni dell'org, sostituiscilo con quello nuovo (cambiando `<github-org>` e, se serve, `kb-meta`).

## 2026-12-20 (duecentosessantaduesimo giro: il testo fisso per le istruzioni permanenti della chat)
### La chat di claude.ai riceve un testo fisso nelle istruzioni permanenti, uguale per ogni org

**ISTANZE (manuale).** La sezione «La chat di claude.ai» di `templates/org-annex/README.md` ha un punto 6 con un testo da mettere
nelle istruzioni permanenti di claude.ai, non da incollare in una chat: nelle preferenze personali per un account individuale
(Pro o Max), nelle istruzioni dell'org per Team o Enterprise (3.000 caratteri al massimo, e il testo ci sta). È uno solo, uguale
per ogni org, e non elenca i repo: dice che vale solo nella chat e non in Claude Code, che non si legge niente da GitHub se la
richiesta non riguarda l'azienda, che il repo si cerca dai nomi `kb-` e solo se non bastano dal README dell'umbrella, che per
scrivere si carica `kb:contribute` (che decide, repo per repo, che cosa va su `main` dalla chat), che il gate a due modelli resta
a Claude Code e che la sandbox serve solo se il lavoro chiede un clone. **Che cosa rifare**: chi configura la chat sostituisce
`<github-org>` (e `kb-meta`, se il suo umbrella ha un altro nome) e mette il testo dove dice il punto. La coda di
`setup-instance` porta una riga che lo rimanda alla guida. Niente da rigenerare: nessun file dell'istanza cambia.

## 2026-12-19 (duecentosessantunesimo giro: l'account individuale della chat negli onboarding, e quale strada per quale lavoro)
### L'onboarding dell'umbrella nomina il ramo dell'account individuale della chat

**ISTANZE.** Il `README.md` dell'umbrella (sezione «Onboarding», passo 2) dice adesso che chi lavora dalla chat con un account
individuale (Pro o Max) aggiunge da sé la marketplace del kit da Customize > Plugins e installa il plugin `kb`, che chi possiede
l'istanza gli indica: nessuna sincronizzazione dei plugin dell'org lo fa per lui, e senza la skill `kb:contribute` la chat scrive
senza le fermate del kit. Nell'org claude.ai (Team o Enterprise) il plugin lo installa per tutti l'Owner, e non c'è niente da
aggiungere. Il file è del template, e `update-instance` lo porta nel profilo semplice: **che cosa rifare**, se l'istanza lo ha
scritto di suo, è aggiungere quel passo al suo `README.md`, e dire a chi usa un account individuale da quale marketplace
installare il plugin.

**Quale strada per quale lavoro, nella guida di istanziazione:** la sezione «La chat di claude.ai» di `templates/org-annex/README.md` dice
adesso che il criterio fra il connettore e la sandbox è **se il lavoro chiede un clone**, non quanti file tocca: una modifica su più
file, spinta con un `push_files` solo, resta del connettore, e la sandbox è per far girare da un clone i controlli del kit prima
della spinta e per leggere molti file per decidere. La skill di contributo si ferma se gli strumenti del connettore mancano o
rispondono 404, e non scrive passando dalla sandbox al posto suo; quando il lavoro va sulla sandbox per quel criterio lo dice a chi
ha chiesto, e le sue fermate valgono uguale. La coda di `setup-instance` porta la stessa frase.

## 2026-12-19 (duecentosessantesimo giro: la chat di claude.ai da un account individuale, e il connettore di GitHub misurato)
### La chat di claude.ai: un ramo per l'account individuale, il connettore del plugin e due GitHub App

**ISTANZE (manuale).** Su un account individuale (Pro o Max) non esiste la sincronizzazione dei plugin dell'org né «Required»: chi
usa l'account aggiunge la marketplace `meridianoai/kb-kit` da Customize > Plugins e installa il plugin `kb`, e nessuno lo
rende obbligatorio. Il connettore di GitHub non è più un connettore personalizzato rifatto a mano senza l'header
`X-MCP-Readonly`: è il plugin `github` del catalogo `anthropics/claude-plugins-official`, con il client OAuth di default.
L'elenco mostra poi tre voci «github» ed è giusto. La variante in sola lettura non si prescrive più. Sull'org GitHub un
owner installa la GitHub App `claude-github-mcp-connector` sui repo della kb dove la chat scrive: «Connect» autorizza e
non installa, e senza l'app il connettore risponde 404 sui repo privati. Anche la GitHub App `claude`, della sandbox dell'esecuzione del codice, si installa sui repo della kb: serve a far
girare da un clone i controlli deterministici (`template-check`, `refs-audit`, `crypt-audit`) prima della spinta, a
leggere molti file e alle modifiche su più file, mentre il gate a due modelli non gira lì. Sulla sandbox la scheda Tools
non vale: reggono la selezione dei repo, il ruolo dell'utente collegato, il forge e la skill, e la app ha `workflows` in
scrittura, quindi può modificare i workflow dei controlli, e la contromisura è la classe protetta e il `CODEOWNERS` su
`.github/`. La scheda Tools si imposta per sezione («Interactive tools» e «Read-only tools» ad «Always
allow»; in «Write/delete tools» Merge pull request ad «Always ask», Delete file a «Needs approval», Create repository e
Fork repository a «Blocked»). Su un account condiviso chi scrive è, per il forge, sempre l'account collegato.

**Che cosa rifare su un'istanza semplice che ha la chat configurata come prima:** un owner dell'org claude.ai legge la
sezione «La chat di claude.ai» di `templates/org-annex/README.md` del kit (la coda di `setup-instance` ne dà una
sintesi) e porta la chat alla forma nuova: sostituisce il connettore personalizzato col plugin `github`; un owner dell'org
GitHub installa `claude-github-mcp-connector` e `claude` sui repo della kb; la scheda Tools passa alla forma per sezione
di sopra (Update pull request branch ad «Always allow», Merge pull request ad «Always ask», Delete file a «Needs
approval»); e se il plugin `github` era «Not available», lo rende disponibile. Chi usa un account individuale installa
il plugin `kb` dalla marketplace, aggiunge il connettore dal plugin `github` del catalogo e imposta la scheda Tools
sullo stesso connettore, e un owner dell'org GitHub installa le due app come sopra. Un'org che non scrive dalla chat non ha niente da fare. Il testo della guida
riporta anche che cosa fare davanti a un 404, a «Error Starting Authentication» dopo l'installazione, alle tre voci
«github» e a una scrittura che la scheda Tools non ha fermato.

## 2026-12-18 (duecentocinquantanovesimo giro: il journal di un function repo ha una voce per file in `log/`, e due PR aperte insieme non scrivono più la voce nello stesso file)
### Il journal di un function repo ha una voce per file in `log/`

**ISTANZE.** Il journal era un file solo, `log.md`, e ogni modifica gli aggiungeva una voce in coda. In locale
`merge=union` univa due aggiunte, ma sul forge no: di due PR aperte che aggiungevano ciascuna una voce, unita la prima,
la seconda restava in conflitto, e non si univa finché qualcuno non la rifaceva. Nel profilo semplice, dove si unisce
dalla PR, era la frizione più frequente. Da questo giro, nei due profili, ogni voce nuova è un file suo:
`log/YYYY-MM-DD-<username>--<slug>.md`, con la data della voce, lo username di chi scrive e lo slug del suo branch (un
branch senza slug ne prende uno dal titolo), separati da due trattini, perché uno username non ne porta due di fila e
così due branch diversi non danno mai lo stesso nome; se quel path c'è già sul branch, si cambia slug. Il file comincia col
prefisso di sempre, `## [YYYY-MM-DD] <op> | <titolo>`, porta quella voce sola, e la voce `ingest` del rigoroso chiude
ancora con `coverage: <sha>`. Un link a un file del repo, dentro una voce, parte da `log/`: `../<path>`. Si legge in
ordine: `log.md`, che tiene le voci di prima e non ne riceve altre, poi le voci di `log/` nell'ordine in cui sono
arrivate su `main`, che dà `git log --first-parent --reverse --diff-filter=A --name-only --format= -- ':(glob)log/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md'`;
il nome dice il giorno della voce, non l'ordine fra due voci dello stesso giorno. Provato su un repository pubblico usa e getta col
ruleset: due PR nate dallo stesso `main`, ciascuna con un file in `log/`, si sono unite una dopo l'altra senza rebase, coi controlli del kit verdi; due PR che aggiungevano in coda a
`log.md`, sullo stesso repository, sono andate in conflitto. Resta un file solo `index.md`: due ingest che aggiungono una
riga alla stessa sezione dell'indice vanno ancora in conflitto.

Che cosa cambia nei file del template del function repo: `log/.gitkeep` nuovo (la cartella esiste da subito, e chi apre
il repo vede dove vanno le voci); in testa a `log.md` la regola del journal per intero, cioè nome, ordine di lettura,
link e correzione di una voce sbagliata, che si fa con una voce nuova (`correction`) e mai riscrivendola; nei due
`CLAUDE.md` la riga del layout, che rimanda a quella testa, e le voci di `log/` fra i domini di scrittura degli agenti, e
nel rigoroso anche l'elenco delle regole su innesco, il watermark (l'ultimo `coverage:` nell'ordine di lettura) e la
riga su `merge=union`; nel `CLAUDE.md` semplice il punto 2 del blocco «Come si porta una modifica a main» (sotto); in
`intake.md` (nei due testi) la voce `seed` del triage, che va in un file nuovo di `log/`, e `log/*.md` fra i file che
fanno caricare la regola; `log/` in `curated-layer.md`, nel `README.md` e nel `.deixis-rules`. La riga `log.md
merge=union` di `.gitattributes` resta, e quel file non cambia. La variante a overlay cifrato,
`.gitattributes-encrypted-overlay`, cifra anche le voci, `log/*.md`. Nel rigoroso gli stessi cambi stanno nei file
della sua variante, `CLAUDE-strict.md` e `.claude/rules/intake-strict.md` del function repo, `CLAUDE-strict.md` e
`README-strict.md` dell'umbrella, in parte fuori dai blocchi: quella parte `template-check` non la segnala, e
`update-instance` la porta.

Il blocco «Come si porta una modifica a main» dei due `CLAUDE.md` semplici, del function repo e dell'umbrella, al punto 2
dice «la voce di journal, se c'è, è un file nuovo», e non legge più il journal per scriverci in coda. E nell'umbrella,
fuori dai blocchi, la riga sull'overlay del `CLAUDE.md` semplice e del rigoroso nomina `log/`, come il `README.md` e il `.deixis-rules`; nel
rigoroso la regola del gate si carica anche su `log/*.md`, la skill di blocco dice che `ingest-audit` riconosce le due
forme, e la regola sulle affermazioni dice che una riga del journal non più vera si corregge con una voce nuova e non
riscrivendola.

Che cosa fanno gli strumenti: una voce, per tutti, è un file col nome di una voce direttamente in `log/`. `ingest-audit`
legge tutto dall'ultimo commit, `HEAD`: l'indice, il journal (`log.md` e poi le voci di `log/` nell'ordine di arrivo su `main`), la
presenza di tutti e due e gli attributi che scelgono il filtro (con git 2.40 o dopo), quindi un file modificato o non ancora committato non conta (una bozza in `log/`, un
`log.md` non versionato); un journal o un indice che non si leggono, cifrati su un clone senza la chiave o con un filtro
che fallisce, escono 3; un repo senza `log.md` è onboardato se versiona `log/.gitkeep` o una voce di `log/`; il review gate mette le voci di `log/` nei domini di scrittura
degli agenti, e il suo revisore non chiede più la voce di un ingest in `log.md` quando sta in `log/`; `curate-page`, col
journal in `log/`, scrive la voce in un file nuovo (`## journal — log/<nome>.md  nuovo` nel piano), e rifiuta un manifest
che dichiari come journal un'altra cartella, che il gate e `ingest-audit` non leggerebbero; senza
la chiave `journal` nel manifest sceglie `log/` dove il repo versiona `log/.gitkeep` o una voce di `log/`; un function
repo aggiunto con `--add-function`, dove la prima voce di `triage.json` porta la chiave `journal`, riceve una voce con
`"journal": "log/"`. Il resto di una cartella `log/` che un repo avesse per i suoi dati (un `.txt`, una sottocartella, un `.md` con un altro nome)
resta com'era: non è journal.

**Che cosa rifare su un'istanza di org esistente**: `kb:update`, con `update-instance`, porta `log/.gitkeep`, la regola in
testa a `log.md` e i testi; niente si sposta, e le voci di prima restano dove sono. `template-check` dice, fra l'altro,
`MANCA log/.gitkeep`, `RESIDUO` e `MANCA BLOCCO` sui blocchi cambiati, e `DIVERGE` sul `paths:` di `intake.md` (e nel
rigoroso della regola del gate), finché l'istanza non si aggiorna. Un tier di una kb personale resta su `log.md`, e non
ha niente da rifare.

### Due cose del journal che l'aggiornamento non scrive da sé

**ISTANZE (manuale).** La prima: un manifest delle skill (`triage.json`) scritto a mano che dichiara
`"journal": "log.md"` per un function repo si porta a `"log/"`, e il suo `agent_writable`, se c'è, prende `log/`, o
triage e cura continuano a scrivere le voci in coda a `log.md`. Senza la chiave, `curate-page` sceglie da sé `log/` dove
il repo versiona `log/.gitkeep` o una voce di `log/`. La seconda: un function repo che ha adottato la variante a overlay cifrato cifra
`log.md` e non le voci di `log/`, quindi le voci nuove del journal
andrebbero sul remote in chiaro. Prima di scriverne una, chi ha la chiave aggiunge al `.gitattributes` di quel repo,
dal clone sbloccato e in una PR che unisce un maintainer:

```text
log/*.md filter=git-crypt diff=git-crypt -text
```

col filtro della riga di `log.md`, se è una chiave con un nome. Le voci e non la cartella: `log/.gitkeep` arriva in
chiaro con l'aggiornamento, e un pattern che lo prendesse farebbe rossi i controlli sulla PR. `update-instance` propone il
file con la riga in coda ed esce 1, perché `.gitattributes` lo scrive chi aggiorna. In quel repo `log.md` è cifrato, e lo
strumento non lo legge: la regola in testa la ricopia dal template chi ha la chiave, e lo strumento lo dice con una
nota. Finché la riga non c'è, la voce di journal dell'aggiornamento stesso va in coda a `log.md`, che è cifrato.

## 2026-12-17 (duecentocinquantottesimo giro: al prossimo aggiornamento un'istanza di org passa al profilo semplice, salvo che dichiari il rigoroso, e nel semplice la prima chiave git-crypt si concede con una PR)
### Al prossimo aggiornamento un'istanza di org passa al profilo semplice, salvo che dichiari il rigoroso

**ISTANZE (manuale).** Questo è un **cambio di regime**, e vale anche se non leggi oltre questa riga: la skill
`kb:update`, al prossimo aggiornamento di un'istanza di org nata prima dei profili d'uso, la porta al
**profilo semplice**, salvo che ogni repo dichiari il rigoroso in `.kit-profile`. Prima di toccare qualunque
file te lo dice e ti chiede quale scegli, col semplice come risposta di default; senza una risposta non scrive
niente.

Che cosa cambia passando al semplice:

- **chi unisce**: chi contribuisce chiede a Claude, da Claude Code o dalla chat di claude.ai, e la PR si unisce
  quando i controlli sul forge sono verdi. Una PR che tocca la classe protetta (`.gitattributes`, `.git-crypt/`,
  `.github/`, `hooks/`, `.claude/`, `.agents/`, `tools/`, `credentials/`, `.mcp.json`, `.kit-tier`,
  `.kit-profile`, i file di regole e i `.refs-*`, ogni `CLAUDE.md` e i blocchi del kit) la unisce un
  maintainer; una che cambia o toglie righe di un documento curato altrui la unisce il suo content owner. Non
  ci sono più il review gate con un modello né il merge umano per livello;
- **quali file spariscono**: dall'umbrella `onboarding.md`, `clone-update.md`, le regole `claims.md`,
  `kit-drift.md`, `nested-repo-writes.md` e `review-gate.md`, la skill di blocco e il link `.agents/skills`;
  dai function repo `repo-declarations.md`. I due `CLAUDE.md` diventano quelli corti del semplice, e chi entra
  segue i tre passi della sezione «Onboarding» del `README.md` dell'umbrella. Il testo che avete scritto voi
  resta: in un file che sparisce resta il solo testo vostro, da rileggere e mettere dove serve;
- **che cosa fa il forge**: un workflow controlla ogni PR e ogni `main`; il branch si cancella dopo il merge;
  i branch personali di lunga durata `u/<username>` si uniscono o si chiudono, perché accanto a loro la forma
  per modifica `u/<username>/<slug>` non esiste. Dove il piano lo regge, cioè un repo pubblico o GitHub Team, un
  ruleset rende i controlli obbligatori e la classe protetta la ferma il forge per chi non è maintainer; su un
  repo privato del piano gratuito i controlli segnalano e non fermano, e la classe protetta è una regola
  scritta: a fermare una PR che la tocca è chi unisce. Anche dove il forge protegge, una PR aperta da un
  maintainer che è l'unico code owner, o dal suo agente nella chat, si unisce senza review: lì la ferma solo la
  regola del `CLAUDE.md`;
- **che cosa resta**: gli hook attivati e il guard su `main` dei cloni che li hanno; i file cifrati, che
  scrive solo chi ha la chiave, dal clone sbloccato; il journal, che non si migra.

**Per restare rigoroso** scrivi `profile: strict` in `.kit-profile` di ogni repo, umbrella e function repo, e
committalo prima di aggiornare: l'aggiornamento allora porta solo ciò che porterebbe comunque, più il workflow
dei controlli sul forge. Il valore deve essere lo stesso in tutti i repo: se due dichiarano valori diversi
l'aggiornamento si ferma e dice quale repo dichiara che cosa.

Il passaggio lo fa uno strumento nuovo, `scripts/update-instance`, per le istanze nate da `setup-instance`:
ricostruisce l'istanza com'era quando il kit l'ha toccata l'ultima volta e come nascerebbe oggi nel profilo
scelto, dallo stesso manifest, e porta nella tua copia la differenza fra le due, con l'algoritmo di `copier
update`. Un'istanza in cui non hai scritto niente arriva così allo stesso stato di una nuova, file per file.
Vuole il manifest con cui l'istanza è nata (senza `date`, vale il giorno del commit di nascita di ogni repo), e
prima di scrivere verifica che ricostruisca la nascita di ogni repo: se non la ricostruisce si ferma, perché un valore sbagliato finirebbe nelle righe nuove. Non committa e
non tocca il forge: i comandi del forge li stampa, da eseguire **dopo** il merge dell'aggiornamento, con la
misura che dice di ogni repo se è protetto o consultivo, e nomina i repo che restano senza il `CODEOWNERS` della
classe protetta, dove il ruleset non ferma una PR su quei file. Un repo nato senza `setup-instance` si porta al
semplice file per file, con la ricetta di `docs/updating.md`, che ora sa da quale testo parte un repo che era
rigoroso, e i comandi del forge glieli stampa `update-instance --forge`, che non scrive niente. `python3 <kit>/scripts/update-instance --explain` stampa che cosa cambia nei due casi, senza
leggere niente.

### Nel profilo semplice la prima chiave git-crypt di un repo si concede con `-n` e una PR

**ISTANZE (manuale).** Nel profilo semplice, con il ruleset su `main` che chiede la PR, il secondo stadio della
cifratura come lo diceva la guida di istanziazione si fermava a metà: `git-crypt add-gpg-user` senza `-n` fa da
sé un commit su `main`, e il forge rifiuta la spinta («Changes must be made through a pull request»), con la
chiave del repo già generata sul clone. La guida e la pagina sulla cifratura dicono ora la strada del
semplice, e lo dice anche la coda di `setup-instance --add-function` su un umbrella semplice: `git-crypt init`, che
non lascia niente da committare; `git-crypt add-gpg-user -n <KEYID>`, che mette
`.git-crypt/` in staging senza committare; un branch `u/<username>/<slug>`, il commit e una PR, che unisce un
maintainer perché `.git-crypt/` sta nella classe protetta. Se hai acceso la cifratura nel semplice e ti sei
fermato lì: guarda prima che `git log --oneline origin/main..main` mostri il solo commit di git-crypt («Add 1
git-crypt collaborator»); poi `git reset HEAD~1`, che toglie quel commit e lascia i file di `.git-crypt/` nel clone,
senza toccare altro, e da lì il branch, `git add .git-crypt`, il commit e la PR. Se il log mostra altri commit,
fermati: sono lavoro tuo, e si separano a mano.

## 2026-12-17 (duecentocinquantasettesimo giro: la classe protetta del profilo semplice prende la concessione di una chiave git-crypt, il link delle skill, `.mcp.json` e i file di `refs-audit`, e sui repository pubblici l'istanziazione stampa la policy che fa girare i controlli sulle PR)
### La classe protetta del profilo semplice prende la concessione di una chiave git-crypt, il link delle skill, `.mcp.json` e i file di `refs-audit`

**ISTANZE.** Nel profilo semplice una PR che concede una chiave git-crypt (`git-crypt add-gpg-user -n`, poi
branch e PR) non stava fra quelle che unisce un maintainer: dà la lettura di tutto ciò che quella chiave
cifra, storia compresa, e git-crypt non sa revocare. Lo stesso per il link `.agents/skills`, che ripuntato
altrove cambia le skill che un agente carica, per `.mcp.json`, che avvia i server MCP del progetto, e per
`.refs-allow`, `.refs-ignore` e `.refs-external`, che configurano `refs-audit` come i tre file di regole
configurano gli altri audit. Il blocco «Come si porta una modifica a main» dei due `CLAUDE.md` semplici ora li
mette fra i file che unisce un maintainer, e chiama la dichiarazione del profilo col suo nome, `.kit-profile`.
La copia del blocco nella skill `kb:contribute` è la stessa, e la sua lista delle fermate nomina la
concessione di una chiave. Restano fuori, per decisione, `.gitignore` e i documenti di contenuto:
`access-matrix.md` dice chi deve ricevere una chiave, ma la concessione passa da `.git-crypt/`.

Contro chi vale: per un agente, come regola del `CLAUDE.md` e della skill, se il modello la legge; sul forge,
col ruleset e `.github/CODEOWNERS`, contro chi non è fra i maintainer (la sottosezione sul ruleset, qui sotto,
dice che cosa è provato).

**Che cosa rifare su un'istanza semplice esistente**: `template-check` dice `RESIDUO` e `MANCA BLOCCO` sul
blocco dei due `CLAUDE.md`, e si ricopia dal template. Un'istanza rigorosa non riceve niente: porta il testo
del rigoroso.

### Il `.github/CODEOWNERS` di un'istanza semplice esistente prende le righe nuove a mano

**ISTANZE (manuale).** `.github/CODEOWNERS` lo scrive l'istanziazione e nessuno strumento lo confronta col
kit, quindi copiare il blocco del `CLAUDE.md` porta `template-check` a zero divergenze e lascia il forge con la
classe di prima. Dove il file c'è, si aggiunge **in coda**, in una PR che un maintainer unisce, nell'umbrella e
in ogni function repo, il blocco intero della classe coi nomi dei maintainer. In coda perché in `CODEOWNERS`
vince l'ultima regola che combacia, e lì supera qualunque riga sopra che toglierebbe i nomi a un path della
classe; le cartelle senza la barra finale, perché con la barra un link o un file con quel nome resterebbe fuori:

```text
.gitattributes @maintainer
/.git-crypt @maintainer
/.github @maintainer
/hooks @maintainer
/.claude @maintainer
/.agents @maintainer
/tools @maintainer
/credentials @maintainer
/.mcp.json @maintainer
/.kit-tier @maintainer
/.kit-profile @maintainer
/.frontmatter-rules @maintainer
/.index-rules @maintainer
/.deixis-rules @maintainer
/.refs-allow @maintainer
/.refs-ignore @maintainer
/.refs-external @maintainer
CLAUDE.md @maintainer
```

Un function repo aggiunto dopo con `--add-function` a un'istanza semplice, se il manifest non porta
`maintainers`, ricopia il file dell'umbrella com'è. Anche quando il manifest porta `maintainers`, la coda dello
strumento dice se il `CODEOWNERS` dell'umbrella manca o non finisce col blocco, e lo stampa intero coi nomi da
scrivere, anche quando il file non assegna nessun nome. Una chiave già concessa con una PR unita senza review non si ritira: la si verifica contro la
tabella «Chiavi» dell'access matrix, e se qualcuno ha una chiave che la tabella non prevede si segue
l'offboarding della guida dell'owner, che dice che cosa si ruota.

### Su un repository pubblico l'istanziazione stampa la policy che fa girare i controlli sulle PR, e il ruleset è provato

**ISTANZE (manuale).** Dal 2 dicembre 2026 GitHub blocca per default l'evento `pull_request_target` nei
repository pubblici, ed è quello con cui il workflow dei controlli del kit gira sulle PR: su un repository
pubblico il run finisce in `startup_failure`, senza nessun job, e dove un ruleset chiede il controllo nessuna
PR si unisce più, perché il controllo non arriva. `scripts/setup-instance` stampa ora, per ogni repo pubblico e
prima della spinta, nei due profili, la policy degli eventi di Actions che nomina
`.github/workflows/kit-checks.yml` e consente tutti e due i suoi eventi: con il solo `pull_request_target` il
workflow sul push di `main` finiva a sua volta in `startup_failure`. Che con la policy attiva gli altri
workflow del repo restino bloccati non è provato: uno di prova, che la policy non nominava, è partito.

La coda del semplice dice anche che cosa del ruleset è provato: su un repository pubblico il forge accetta il
corpo, una PR fuori dalla classe protetta si unisce col solo «kit: controlli» verde, e una PR sulla classe
aperta da chi non è code owner resta ferma, anche per un admin; su GitHub Team con repository privati non è
provato. E non stampa più l'avviso che con un maintainer solo una sua PR sulla classe resterebbe ferma: sul
forge una PR aperta dal code owner unico si è unita senza review. Con più maintainer non è provato se la PR di
uno chieda la review di un altro; dove non la chiede, la ferma solo la regola del `CLAUDE.md`.

**Che cosa rifare su un'istanza esistente con repository pubblici**: per ciascuno, la policy, che è il
comando che la coda stampa:

```sh
printf '%s' '{"name":"kit: eventi del workflow dei controlli","enforcement":"active","conditions":{"workflow_path":{"include":[".github/workflows/kit-checks.yml"],"exclude":[]}},"rules":[{"type":"restrict_action_events","parameters":{"allowed_events":["pull_request_target","push"]}}]}' | gh api -X POST repos/<org>/<repo>/actions/policies --input -
```

Poi una PR qualunque deve mostrare «kit: controlli» fra i suoi controlli. Su repository privati non c'è
niente da fare.

## 2026-12-17 (duecentocinquantaseiesimo giro: il `CLAUDE.md` semplice porta le due fermate della chat e il canale dei difetti del kit, il `README.md` semplice dice come si riceve materiale cifrato e a che cosa servono le label, e l'istanziazione costruisce un'istanza semplice)
### Il blocco «Come si porta una modifica a main» del profilo semplice porta le due fermate della chat, e il canale dei difetti del kit

**ISTANZE.** Nel profilo semplice il blocco del kit «Come si porta una modifica a main», nel `CLAUDE.md`
dell'umbrella e di ogni function repo, era più largo della skill `kb:contribute` su due punti, e chi leggeva
solo il `CLAUDE.md` si faceva un'idea sbagliata di che cosa si fa dalla chat: non diceva che nell'umbrella
dalla chat non si scrive, e teneva aperta la PR che cambia o toglie righe di un documento curato solo quando
chi chiede non ne è content owner, mentre dalla chat chi scrive non si verifica e la PR resta aperta sempre.
Il blocco ora lo dice. E porta in coda la riga che mancava a chi lavora da Claude Code: un difetto del kit non
si corregge nella copia, va nelle issue del repository del kit, per meccanica e senza nominare l'istanza. Per
starci senza allungare il file, il punto 6 non ripete che la PR rifatta si unisce col suo controllo verde,
che il punto 4 dice di ogni PR, e un paragrafo del `CLAUDE.md` del function repo, fuori dai blocchi, va a capo
in altri punti senza cambiare parole. La skill `kb:contribute` toglie
la clausola con cui fin qui le sue fermate valevano anche dove il `CLAUDE.md` era più largo: dove i due
divergono, adesso comanda il `CLAUDE.md` senza eccezioni.

Nello stesso profilo, la regola `.claude/rules/intake.md` del function repo dice che dalla chat lo staging del
triage è il materiale della conversazione, e che ci si ferma anche quando la destinazione è un repo in cui
dalla chat non si può scrivere: frasi che parlavano solo di un clone. Lo stesso rimando lo allarga il blocco
«Perimetro» del `CLAUDE.md` del function repo.

**Che cosa rifare su un'istanza semplice esistente**: `template-check` dice `MANCA BLOCCO` sui blocchi nuovi
nei due `CLAUDE.md` e in `.claude/rules/intake.md`, e `RESIDUO` su quelli di prima; si ricopiano i blocchi
dal template, come per ogni blocco del kit. Un'istanza rigorosa non riceve niente di nuovo da questa
sottosezione: porta il testo del rigoroso, che non cambia.

### Nel profilo rigoroso `onboarding.md` conta sei skill

**ISTANZE.** L'elenco delle skill del plugin in `onboarding.md` porta la sesta, `kb:contribute`, e dice che in
un'istanza rigorosa non serve: porta nella chat di claude.ai le regole del profilo semplice. Il footer è
alzato. **Che cosa rifare**: `template-check` dice `VECCHIO onboarding.md` su ogni umbrella rigoroso; si
rigenera il file dal template, come per ogni revisione.

### Nel profilo semplice il `README.md` dell'umbrella dice come si riceve materiale cifrato e a che cosa servono le quattro label

**ISTANZE.** Un'istanza semplice non riceve `onboarding.md`, e con lui perdeva due cose che servono anche a
lei: i passi della persona che riceve materiale cifrato (la chiave GPG con la sottochiave di cifratura, il
fingerprint mandato su un canale diverso, `git-crypt unlock` dopo il pull) e il significato delle quattro
label di stato che l'istanziazione crea su ogni repo. Le porta ora il `README.md` dell'umbrella, in un blocco
del kit subito dopo la sezione «Onboarding»: «Se il tuo ruolo riceve materiale cifrato» e «Il tracker delle
issue». Nella tabella degli strati dello stesso file, fuori dai blocchi, la riga dell'overlay dice che lì gli
agenti scrivono anche senza che una persona l'abbia chiesto, invece di «da soli», che sembrava contraddire la
riga sopra sul contenuto curato.

**Che cosa rifare**: `template-check` dice `MANCA BLOCCO` sul `README.md` dell'umbrella; si ricopia il
blocco. Fuori dai blocchi, e quindi senza nessuno strumento che lo dica, cambiano due righe da riprendere dal
template se il file non le ha riscritte: quella dell'overlay nella tabella degli strati, e la prima frase della
sezione «Onboarding», che dice che in quel repo si lavora solo da Claude Code. Nel `CLAUDE.md` semplice
dell'umbrella, fuori dai blocchi, la riga sulla root dice che la rete finché non cifra è il controllo sul forge,
e il rifiuto al commit solo sui cloni con gli hook attivati.

### L'istanziazione costruisce un'istanza semplice, e la guida fino al forge e alla chat

**ISTANZE (manuale).** Cambia ciò che `scripts/setup-instance` e la skill `kb:setup` costruiscono e stampano
per un'istanza nuova. Il profilo semplice è il default, e fin qui un'istanza semplice nasceva montata come una
rigorosa: con gli hook attivati, il guard su `main` e una coda che non diceva niente del forge del semplice.

- **Senza hook attivati né guard su `main`**: gli hook del kit sono nel repo, versionati, per chi li attiva;
  i controlli del semplice girano sul forge. La prima spinta di `main` non porta più il bypass del gate.
- **Senza domande su nodi e firma**: `primary_node`, `mirror_nodes` e `commit_signature` stanno solo nel
  `CLAUDE.md` del rigoroso, quindi col semplice il manifest non li porta, e se li porta lo strumento li
  rifiuta. Nel rigoroso `primary_node` resta obbligatorio.
- **Il forge, nella coda**: per ogni repo la creazione, la spinta e `gh repo edit --delete-branch-on-merge`,
  perché i branch `u/<username>/<slug>` li cancella il forge al merge; le label; e con GitHub Team, o con repo
  pubblici, il ruleset su `main` che chiede la PR, «kit: controlli» verde e la review dei code owner. Le
  variabili `KB_KIT_REPO` e `KB_KIT_REF` e il segreto `KB_KIT_TOKEN` escono solo se il manifest le chiede
  (`kb_kit_repo`, `kb_kit_ref`, `kb_kit_private`): il default è il repository di distribuzione, pubblico,
  che non chiede niente a nessuno.
- **`.github/CODEOWNERS`** in ogni repo, se il manifest porta `maintainers`, i nomi sul forge di chi unisce la
  classe protetta: senza, il ruleset non protegge `.github/`, e una PR può registrare un controllo col nome
  di quello richiesto.
- **La chat di claude.ai**, nella coda e al passo 5 della skill: che cosa fa chi è Owner dell'org claude.ai
  dove la chat scrive (il connettore di GitHub senza header, la scheda Tools, il plugin «Required» che porta
  `kb:contribute`) e dove legge soltanto (il connettore con l'header di sola lettura, il plugin «Installed by
  default»).

**Che cosa rifare su un'istanza semplice già costruita**, che `template-check` non vede perché sono
impostazioni del forge e dei cloni: su ogni repo `gh repo edit <org>/<repo> --delete-branch-on-merge`, perché
il blocco del `CLAUDE.md` conta sul forge che cancella i branch al merge; con GitHub Team, o repo pubblici, il
ruleset su `main` che la coda della skill di istanziazione stampa, e un `.github/CODEOWNERS` con una riga per
ciascun path della classe protetta seguito dai nomi dei maintainer (`.gitattributes`, `/.github/`, `/hooks/`,
`/.claude/`, `/tools/`, `/credentials/`, `/.kit-tier`, `/.kit-profile`, `/.frontmatter-rules`, `/.index-rules`,
`/.deixis-rules`, `CLAUDE.md`), con almeno due maintainer o un team, perché chi apre una PR non la può
approvare. Gli hook attivati e il guard su
`main` dei cloni che li hanno possono restare: aggiungono prevenzione, e un function repo aggiunto dopo nasce
come gli altri. Un repo aggiunto prende anche il `CODEOWNERS` che l'umbrella versiona.

Con `kit_profile: strict` l'istanza esce come prima. I testi che cambiano fuori da ogni blocco e senza footer,
che nessuno strumento segnala: `setup/SKILL.md` e `setup/AGENTS.md`, la guida di istanziazione
`templates/org-annex/README.md` (il passo 1 per il semplice, il ruleset, e i rimandi a `onboarding.md` che
adesso dicono che valgono nel rigoroso e che cosa fa il semplice), `triage/references/manifest.md` (lo stesso
rimando), e la guida `docs/onboarding-owner.md` (le skill sono sei, e il lato della persona per il materiale
cifrato nel semplice, e il commit di `git-crypt add-gpg-user` davanti a un ruleset), e
`docs/troubleshooting.md` (la spinta rifiutata dal guard è del solo rigoroso).

## 2026-12-17 (duecentocinquantacinquesimo giro: un'istanza semplice riceve solo i file del suo profilo)
### Un'istanza semplice non riceve più i file del profilo rigoroso, e quelli che riceve non rimandano a ciò che il suo `CLAUDE.md` non porta

**ISTANZE.** Dal giro precedente il `CLAUDE.md` del profilo **semplice** non porta più «Node ownership», «Da dove
si lavora», lo «Scoping delle sessioni» e la tabella delle regole su innesco, ma il template spediva ancora a ogni
istanza file che rimandavano a quelle sezioni o dicevano il contrario: l'onboarding diceva che «il sito e le chat
servono a leggere» mentre il `CLAUDE.md` dice che Claude porta la modifica a `main` «da Claude Code o dalla chat»; una
regola rimandava alla sezione «Da dove si lavora»; la skill operativa del function repo diceva che si modifica dal
nodo primario. Una sessione che seguiva il rimando non trovava niente, e nessun controllo se ne accorgeva.

**Che cosa il semplice non riceve più**: dall'umbrella `onboarding.md`, `clone-update.md`, le regole
`.claude/rules/claims.md`, `kit-drift.md`, `nested-repo-writes.md` e `review-gate.md`, la skill di blocco
`.claude/skills/org-block/` (nell'istanza `<org>-block`) e il link `.agents/skills`; dal function repo
`.claude/rules/repo-declarations.md`. Sono procedure e regole del rigoroso: gli hook attivati su ogni clone, il gate,
la deriva dal kit, il nodo da cui si scrive. **Chi entra in un'istanza semplice** fa i tre passi della sezione
«Onboarding» del `README.md` dell'umbrella: accetta l'invito all'organizzazione sul forge, collega il connettore di
GitHub in claude.ai se lavora dalla chat, e se lavora da Claude Code clona i repo del suo ruolo, imposta l'email
dell'org per i commit di quei repo e installa il plugin del kit.

**Che cosa ha ora due testi, uno per profilo**, come il `CLAUDE.md` dal giro precedente: il `README.md` e il
`.refs-allow` dell'umbrella (`README-strict.md` e `.refs-allow-strict` accanto, il testo di prima byte per byte), e la
regola `.claude/rules/intake.md` e il `.frontmatter-rules` del function repo (`intake-strict.md`,
`.frontmatter-rules-strict`). Nel semplice il `README.md` porta i tre passi dell'onboarding, il `.refs-allow` non porta
le voci che servivano solo a `onboarding.md` e `clone-update.md`, `intake.md` dice che il triage arriva a `main` come
ogni altra modifica invece che «solo dal gate» e non nomina il watermark di copertura, che è del rigoroso, e un
commento del `.frontmatter-rules` non rimanda più a `repo-declarations.md`. Il `CLAUDE.md` semplice del function repo
dice ora di leggere `intake.md` e `curated-layer.md` prima di scrivere, che è ciò che le due regole affermano di lui, e
dice che il perimetro si dichiara lì perché chi porta la modifica a `main` legge quel file, non più per il reviewer del
gate, che il semplice non ha. I file `-strict` non arrivano mai a un'istanza col loro nome.

**Che cosa rifare su un'istanza esistente:**

- **Un repo che dichiara `profile: strict` non ha niente da rifare**: riceve gli stessi file, e `template-check` gli
  chiede gli stessi testi di prima. Cambiano solo testi che l'istanza possiede e che nessuno strumento confronta
  (l'elenco è in fondo a questa voce), quindi una copia costruita prima resta allineata.
- **Un repo che non dichiara un profilo** (oggi ogni istanza costruita prima della dichiarazione): `template-check` gli
  chiede già la dichiarazione con `MANCA .kit-profile`, e per un'istanza rigorosa basta scrivere `profile: strict`;
  ricopiare il file del template, come dice il rimedio, sceglie il semplice e fa uscire tutte le divergenze del punto
  dopo. Finché non la scrive, il kit non sceglie il profilo al suo posto: un file del solo rigoroso che gli manca non
  si chiede, e una Nota nuova, che conta fra i controlli non eseguiti, lo nomina; i blocchi del kit dei file con due
  testi non si confrontano, e la Nota che lo dice, che prima nominava il solo `CLAUDE.md`, ora li nomina tutti
  (nell'umbrella anche il `README.md`, nel function repo anche `.claude/rules/intake.md`). Scritto `profile: strict`,
  tutto torna a confrontarsi come prima. Nella fusione a tre vie di `docs/updating.md` e della skill di aggiornamento,
  per un repo rigoroso il file del template da fondere è la variante (`README-strict.md`, `.refs-allow-strict`,
  `intake-strict.md`, `.frontmatter-rules-strict`), come per `CLAUDE-strict.md`.
- **Un repo che dichiara `profile: simple` e porta ancora i file del rigoroso esce `DIVERGE`**, uno per file: per
  esempio `DIVERGE  clone-update.md: porta i blocchi del file del kit, del solo profilo d'uso strict, e questo repo
  dichiara simple in .kit-profile`. Il file si riconosce dal contenuto del kit (uno dei blocchi normativi di quel file
  del template), non dal nome: un `onboarding.md` o una skill `*-block` scritti dall'org restano suoi e non escono; e la
  skill di blocco si cerca in ogni markdown di ogni skill, perché la nota di istanziazione del rigoroso manda ad
  aggiungerne i blocchi a una skill dell'org. Il rimedio non cancella a scatola chiusa: se è la copia del kit si toglie
  (per un file la riga porta il comando `git rm`), se ci avete scritto testo vostro si tolgono i blocchi fra i marcatori
  e si tiene il resto; o si dichiara il rigoroso. Il link `.agents/skills` non esce mai, perché un'org lo crea uguale
  per le sue skill: tolta la skill di blocco, se nell'umbrella non resta nessuna skill il link non punta più a niente e si
  toglie a mano. In `access-matrix.md` la riga che rimandava a `onboarding.md` si riscrive come nel template («Che cosa
  fa chi entra lo dice la sezione «Onboarding» del `README.md`»), o `refs-audit` esce con un link rotto. Il `README.md`
  dell'umbrella, `intake.md` e il `CLAUDE.md` del function repo, nella copia di prima, escono con un blocco del kit del
  semplice che manca e uno di troppo (`MANCA BLOCCO` e `RESIDUO`), e si fondono col testo del semplice con la fusione a
  tre vie, che porta anche la riga del `README.md` fuori dai blocchi che linkava `onboarding.md`; anche un repo semplice
  costruito col kit del giro precedente, perché in quel `CLAUDE.md` cambia il blocco «Perimetro». Dal `.refs-allow` si
  tolgono le voci che `refs-audit` dice inutili, e il `.frontmatter-rules` del function repo si fonde (finché resta il
  testo di prima, una riga del suo commento esce `PLACEHOLDER?`).
- **Un'istanza nuova**: `setup-instance` non copia nel semplice i file del solo rigoroso e porta il testo del profilo
  per i file che ne hanno due. Il suo stato atteso per l'umbrella del semplice ha una regola inutile, la riga del kit
  `**/SKILL.md` di `.frontmatter-rules`, finché l'org non aggiunge una skill sua; e il piano dice dove sta l'onboarding
  del semplice.
- **`--add-function`**: su un umbrella che dichiara il semplice non stampa più la riga per `onboarding.md` né la nota
  sulla skill di blocco, che lì non ci sono; su uno che non dichiara un profilo le stampa come prima. Il rimedio per
  rendere rigoroso il repo nuovo nato sotto un umbrella senza profilo nomina ora tutti i file che il rigoroso cambia,
  non il solo `CLAUDE.md`.
- **`template-check` riconosce da sé l'umbrella e il function repo del semplice**: li riconosceva da `onboarding.md`,
  `clone-update.md` e `repo-declarations.md`, che nel semplice non arrivano, e senza `--template` si fermava. Ora
  anche da `.kit-profile`: l'umbrella con `access-matrix.md` e senza `index.md`, così un function repo che tiene una
  propria matrice degli accessi resta un function repo.

Nel template cambiano anche, fuori dai blocchi del kit, testo che l'istanza possiede e che `template-check` non
confronta, quindi senza nessuna azione: `templates/org-annex/umbrella/access-matrix.md` (chi entra legge la sezione
«Onboarding» del `README.md`), `templates/org-annex/function-repo/.claude/skills/org-function-ops/SKILL.md` (la
sezione sul nodo primario dice che skill e segreti si modificano come ogni altro file, secondo il `CLAUDE.md`), e i
commenti che rimandavano a file o passi del rigoroso in `templates/org-annex/umbrella/.deixis-rules`,
`templates/org-annex/umbrella/.frontmatter-rules`, `templates/org-annex/umbrella/.gitignore` e
`templates/org-annex/function-repo/.gitignore`.

## 2026-12-17 (duecentocinquantaquattresimo giro: la skill `kb:contribute` porta nella chat di claude.ai le regole con cui una modifica arriva a `main`)
### Una skill nuova nel plugin, `kb:contribute`, per chi scrive dalla chat

**ISTANZE (manuale).** Il plugin `kb` porta una sesta skill, `kb:contribute`. Serve a chi lavora
dalla chat di claude.ai su un'istanza nel profilo semplice, in un'org che ha abilitato la scrittura
dalla chat col connettore di GitHub. In chat il `CLAUDE.md` di un repository non si carica da solo e
gli hook non girano, quindi fino a questo giro una chat che scriveva non riceveva nessuna regola del
kit. La skill le porta:

- il flusso, strumento per strumento: il branch nuovo da `main` **prima** di leggere ciò che si
  modifica, i file letti da quel branch, un commit solo con la voce di journal per ultima, la PR,
  l'attesa del controllo «kit: controlli» per nome, il diff vero della PR letto e, sullo strato
  curato, approvato da chi ha chiesto, il merge sulla testa che il controllo ha visto. L'ordine conta:
  lo strumento che scrive i file li sostituisce senza controllare la versione, quindi un file letto
  da `main` e scritto su un branch creato dopo cancellerebbe in silenzio ciò che altri hanno unito;
- quando si ferma: un file sotto un pattern cifrato, la classe protetta, righe cambiate o tolte di
  un documento curato (sempre, anche quando l'account collegato è del content owner), un controllo rosso che non sa
  correggere; e, prima di creare qualunque cosa, un repository che non dichiara `profile: simple` in
  `.kit-profile`, e l'umbrella, dove dalla chat non si scrive: lì una modifica la fa chi lavora da
  Claude Code o chi mantiene l'istanza;
- che cosa dalla chat non si fa: niente file cifrati, niente binari né file eseguibili (lo strumento
  che scrive toglierebbe il permesso di esecuzione), niente motore di ingestion né audit, niente
  cancellazioni. Triage e cura sì, sui path in chiaro;
- dove si segnala un difetto del kit trovato lavorando, che non lo si corregge nella copia, e che lo
  si descrive per meccanica senza nominare l'istanza.

La skill fa leggere il `CLAUDE.md` del repository prima di scrivere, e quello resta il testo che
comanda; porta in copia, dichiarata, il solo blocco «Come si porta una modifica a main».

**Che cosa fare**, solo dove l'org abilita la scrittura dalla chat: aggiornare il plugin
sincronizzato nell'org alla versione che porta la skill, e renderlo **obbligatorio** per i membri
(«Required»), perché dove si scrive la skill è la sola strada da cui le regole arrivano in chat.
Prima di contarci si verifica in una chat dell'org che la skill ci sia: che la sincronizzazione dei
plugin dell'org la porti non è ancora stato provato. Dove la chat legge soltanto, il plugin resta
«Installed by default» e la skill non serve. Da Claude Code il plugin si aggiorna come sempre,
`claude plugin update kb@kb-kit`; chi ha le skill dal clone diretto rifà il gesto per-utente della
sezione «Canale 2» del `README.md` del repository di distribuzione, che adesso crea anche il link
`kb-contribute`, e la verifica che lo segue.

**I documenti della guida che cambiano**, fuori da ogni blocco e senza footer, quindi nessuno
strumento lo segnala: `docs/hosting.md` (le due righe che dicevano che la skill di contributo non
c'era, e quella su «Un segreto non entra in chiaro»), `docs/guide.md` (una riga nella tabella di «Quale strumento, e quando» e il nome nell'elenco delle
skill), `docs/flow.md` (una riga nella tabella delle skill per fase, e il nome nell'elenco del plugin),
`docs/glossary.md` (la voce «engine skill» dice che la sesta non lo è), `docs/troubleshooting.md`
(le skill sono sei), e il `README.md` del repository di distribuzione (la cartella `contribute/`,
le sei skill, il link del canale 2).

## 2026-12-17 (duecentocinquantatreesimo giro: i controlli sul forge vedono un file in chiaro sotto un pattern cifrato)
### Il workflow dei controlli sul forge rileva un file in chiaro sotto un pattern cifrato

**ISTANZE.** Un file scritto dalla chat, dall'API o dal sito del forge sotto un pattern cifrato (per
esempio `*.secret.*`) entra in chiaro, perché la cifratura la fa il filtro di un clone, e finora lo
rifiutava solo il pre-commit di un clone con gli hook. Da questo giro il job «kit: controlli» del
workflow `.github/workflows/kit-checks.yml` ha uno step in più, `crypt-audit`, che su ogni PR verso
`main` e dopo ogni push su `main` guarda, senza chiave, ogni commit dell'intervallo, e di ognuno
l'albero intero: un file regolare sotto un filtro git-crypt che non comincia con l'intestazione di
git-crypt è **in chiaro**, e lo step esce **rosso** nominando path e commit. Il contenuto non si stampa.

Che cosa promette, e che cosa no:

- **rileva, non previene**: quando il controllo lo vede il blob è già nella storia del branch, e
  git-crypt non sa revocarlo. Se il file conteneva un segreto, il segreto va ruotato. Cifrarlo in un
  commit dopo non basta a tornare verdi, perché il controllo guarda ogni commit: il file si cifra da un
  clone sbloccato e il branch si riscrive senza il commit in chiaro, o si riapre da un branch nuovo. Sul
  piano gratuito del forge il rosso non ferma il merge;
- **un file che la base della PR porta già in chiaro non la fa rossa**, se la PR non l'ha toccato: è un
  avviso, con le righe `GIA' SU MAIN`, che dice che cosa fare (se `main` lo porta ancora, chi ha la chiave
  lo cifra da un clone sbloccato e unisce la correzione; un segreto che c'era dentro va ruotato). La base
  di una PR è il suo merge-base con `main` (il punto da cui è partita, o l'ultimo `main` che ha unito),
  non la punta di `main` letta dopo; quella di un push è il commit
  di prima. Rosso lo è il controllo del push che porta il file su `main`, da quando il repo ha questo
  step: un file arrivato prima, nessuno l'ha visto, e lo dice il primo avviso. Senza un commit di prima
  (il primo push di un repo, o un commit che il forge non dà più dopo un force-push) si guarda tutta la
  storia, e un file così esce rosso;
- **conta solo l'albero della base**: una PR partita da un `main` che aveva un file in chiaro, poi
  cifrato su `main`, esce rossa anche dopo aver unito il `main` riparato, e così il push che la unisce
  con un merge, perché i suoi commit portano ancora il file in chiaro e il controllo non distingue un
  file ereditato da uno rimesso in chiaro. Si riparte dal `main` riparato. E un pattern arrivato su `main` dopo la partenza della PR non conta sulla
  PR: conta sul push che la unisce;
- **guarda i file, non le regole**: un `.gitattributes` indebolito (un pattern tolto, una riga
  `-filter`) non lo vede, e va unito da una persona come il resto della configurazione. Dentro la PR i
  pattern della base valgono ancora sui file nuovi: togliere il pattern insieme al file non lo salva;
- un repo che non dichiara nessun pattern git-crypt dà una nota, non un rosso: non c'era niente da
  controllare. Un link sotto un pattern non lo guarda (il suo bersaglio resta in chiaro).

Nello stesso file, lo step che prende il repo chiede da solo il commit dell'evento: se un force-push
riscrive `main` prima che parta la run di un push precedente, la run prima usciva rossa senza aver
controllato niente; ora lo prende, e se il forge non lo dà più resta rossa con un messaggio che dice che
un force-push ha riscritto `main`.

Che cosa rifare, in ogni repo dell'istanza:

- ricopia `.github/workflows/kit-checks.yml` dal template (lo stesso file nei due): `template-check`
  esce **`DIVERGE .github/workflows/kit-checks.yml`** finché non lo fai;
- se fissi la versione del kit con la variabile `KB_KIT_REF`, portala a una versione che porta
  `scripts/crypt-audit`: con un kit più vecchio lo step esce rosso, con un messaggio che lo dice;
- alla prima PR dopo l'aggiornamento guarda se lo step esce con l'avviso `GIA' SU MAIN`: vuol dire che
  `main` porta già un file in chiaro sotto un pattern cifrato, e va riparato da chi ha la chiave. Lo
  dice ogni PR i cui commit portano quel file.

## 2026-12-16 (duecentocinquantaduesimo giro: la guida all'hosting dice che cosa vale nei due profili d'uso, e il repository di distribuzione del kit è pubblico)
### `docs/hosting.md` qualifica per profilo ciò che prima valeva per uno solo

**ISTANZE.** La guida diceva che il sito, l'API e una chat servono a leggere, e che il branch del job
di ingestion lo unisce una persona dal gate. Con i due profili d'uso, nel rigoroso restano vere; nel
semplice, che è il default, la chat e l'API scrivono e il job può unire da sé. La guida ora ha in
testa una tabella per profilo (da dove si scrive, che cosa guarda la modifica prima di `main`, chiave
privata, file in chiaro sotto un pattern cifrato, chi unisce, branch del job) e, per ciascuna riga,
contro chi vale: **impedita** dove un clone ha gli hook, **rilevata** dal workflow sul forge, **solo
dichiarata** dove la sua forza dipende dal piano del forge o dalla skill che si carica.

Che cosa dice di nuovo, e che cosa non promette:

- il branch del job lo unisce **il job** solo se il diff sta nei domini di scrittura degli agenti, i
  controlli sul forge sono verdi e il repo non cifra; se il repo cifra, o se il registry sta fuori da
  quei domini (è il caso di default), lo unisce una persona. **Il kit non spedisce il passo che
  unisce**: lo script della guida si ferma al push, e la sua ultima riga di `ESITO:` non dichiara più
  chi unisce;
- la riparazione dopo un merge rosso, per chi la vuole, gira preferibilmente su un clone **senza**
  la chiave git-crypt; il kit non la spedisce;
- una sezione nuova dice che cosa fa per davvero il workflow `kit-checks.yml` e che cosa **non** fa:
  non guarda i file in chiaro sotto un pattern cifrato (lo fa solo il pre-commit di un clone con gli
  hook), non guarda `hooks/` e `.github/` per il privacy guard, non gira su un push a un altro
  branch, e su un repository privato del piano gratuito non ferma il merge.

Che cosa rifare, in ogni istanza: rigenera `onboarding.md` nell'umbrella (`VECCHIO` finché non lo
fai): il passo sulla sorgente del plugin e quello sul clone del kit dicono ora che il repository di
distribuzione è pubblico e non chiede nessuna credenziale, e che le credenziali git valgono solo per
chi tiene il kit in un repository privato. Chi ha un server con il job di ingestion rilegge la guida nella sezione sul
branch del job e decide, per il proprio profilo, chi lo unisce.

## 2026-12-16 (duecentocinquantunesimo giro: i due `CLAUDE.md` hanno una variante per profilo d'uso)
### I due `CLAUDE.md` del template hanno un testo per profilo, e `template-check` chiede quello che il repo dichiara

**ISTANZE.** Il template dell'umbrella e quello del function repo portano ora due testi del
`CLAUDE.md`: `CLAUDE.md` è quello del profilo **semplice**, corto, e accanto sta `CLAUDE-strict.md`,
quello del profilo **rigoroso**, che è il testo di prima, byte per byte. L'istanza porta uno solo dei
due, col nome `CLAUDE.md`: l'altro non è un file in più e `template-check` non lo chiede. Il testo che
`template-check` chiede, per i blocchi del kit mancanti e per quelli di troppo, è quello del profilo che
il repo dichiara in `.kit-profile`.

Che cosa porta il semplice, e che cosa toglie, misurato il 2026-12-16 sul template di quel giorno con
`wc -l -m templates/org-annex/umbrella/CLAUDE-strict.md templates/org-annex/umbrella/CLAUDE.md
templates/org-annex/function-repo/CLAUDE-strict.md templates/org-annex/function-repo/CLAUDE.md`:

| file | rigoroso | semplice | differenza |
|---|---|---|---|
| `CLAUDE.md` dell'umbrella | 199 righe, 13.937 caratteri | 54 righe, 3.617 caratteri | −73% in righe, −74% in caratteri |
| `CLAUDE.md` del function repo | 196 righe, 11.569 caratteri | 194 righe, 11.583 caratteri | −1% in righe, meno dell'1% in caratteri |
| una sessione in un function repo (i due insieme) | 395 righe, 25.506 caratteri | 248 righe, 15.200 caratteri | −37% in righe, −40% in caratteri |

Il function repo cala poco perché quello che porta è quasi tutto contenuto (perimetro, soglia del dato
personale, overlay) e vale in tutti e due i profili, e perché riceve anche lui la sezione nuova: in una
sessione la carica due volte, ed è il prezzo di farla arrivare anche in chat. Le righe dei marcatori
`kit:normativo` stanno nel conto del comando e non si caricano (cominciano a colonna 0): 2 nel semplice
dell'umbrella, 8 in quello del function repo. Il semplice toglie «Node ownership», la «Firma dei
commit», il «Branch per persona», «Da dove si lavora», lo «Scoping delle sessioni», la tabella delle
regole su innesco, il coverage watermark e la riga su `merge=union`; riscrive la prima frase di «Content
ownership», la riga sullo strato curato, e la parentesi della riga `ingest` nella tabella degli `op`; e al
posto di «Node ownership» porta la sezione **«Come si porta una modifica a main»**, in un blocco
`kit:normativo` identico nei due file.

**Il controllo che il punto 4 di quella sezione aspetta** («merge quando il controllo del kit è verde») è il workflow sul
forge, `.github/workflows/kit-checks.yml`, che il template spedisce dal giro precedente: un'istanza che dichiara il
semplice lo ha se ha rifatto la fusione di quel giro, e senza non ha nessun controllo da aspettare.

Quella sezione dice anche, e il testo di partenza non lo diceva, **in che ordine si porta una modifica
davanti a un controllo rosso lasciato da altri**: se il file che il controllo segnala non sta nel diff, o
`main` è rosso allo stesso modo, il rosso si corregge **prima**, in una PR a parte, e unita quella la PR
della modifica si rifà da `main` di adesso e si unisce col suo controllo verde. Una PR con un
controllo rosso diverso da `template-check` non si unisce mai; un rosso di `template-check` resta una issue per
il maintainer e non ferma il merge.

**Un repo che non dichiara un profilo che il kit legge** (`.kit-profile` assente, con un valore o una
forma che il kit rifiuta, cifrato o non regolare) non ne ha scelto uno, e `template-check` non ne sceglie
uno al suo posto: i blocchi del kit e i residui del suo `CLAUDE.md` non si confrontano, e una Nota, che
conta fra i controlli non eseguiti, lo dice. La riga sul profilo d'uso (`MANCA` o `DIVERGE`) dice già perché.

**Che cosa rifare su un'istanza esistente**, e una correzione alla voce del giro precedente: lì c'era
scritto che dichiarare il semplice non cambiava ancora niente e che `template-check` chiedeva a un repo
semplice le stesse cose che a uno rigoroso. **Da questo giro non è più vero.**

- **Un repo che dichiara `profile: strict` non ha niente da rifare**: il suo `CLAUDE.md` è già il testo
  del rigoroso, e `template-check` lo confronta con lo stesso. Attenzione alla fusione a tre vie di
  `docs/updating.md` e della skill di aggiornamento: per quel repo il file del template da fondere è
  `CLAUDE-strict.md`, mai `CLAUDE.md`, che gli toglierebbe le regole del rigoroso; e la base della fusione si cerca
  ancora sul path `CLAUDE.md`, perché la storia di `CLAUDE-strict.md` comincia con questo giro (la ricetta ha ora
  una variabile `fb` per questo: senza, la fusione non porta niente ed esce 0).
- **Un repo che ha dichiarato `profile: simple` col `CLAUDE.md` di prima esce con divergenze**: un
  **`MANCA BLOCCO`** per la sezione «Come si porta una modifica a main», col comando `sed` che stampa il
  blocco, e un **`RESIDUO`** per ogni blocco che il semplice non porta più: nell'umbrella tre («Da dove si lavora»,
  «Scoping delle sessioni» e le regole su innesco), nel function repo due (le regole su innesco e il blocco di
  «Content ownership» nella forma vecchia, che ha accanto un `MANCA BLOCCO` per la forma nuova, più quello della
  sezione nuova). Per passare davvero al
  semplice: inserisci il blocco che manca, togli i blocchi di troppo, e togli a mano il testo
  dell'istanza che il semplice non porta (la sezione «Node ownership» e le altre elencate sopra); la
  procedura che lo fa per te è nella skill di aggiornamento e arriva in un giro successivo. Per restare
  com'è basta scrivere `profile: strict` in `.kit-profile` di ogni repo e committarlo.
- **Un'istanza nuova**: `setup-instance` ha una chiave opzionale del manifest, `kit_profile` (`simple`,
  il default, o `strict`), che scrive la riga giusta in `.kit-profile` di ogni repo e porta il
  `CLAUDE.md` del profilo; un valore che non conosce esce 2 e non scrive niente. Non è `profile`, che
  sono le righe del profilo dell'org. Con `--add-function` la chiave si rifiuta: il function repo nuovo
  prende il profilo che l'umbrella ha committato, e ne porta il `CLAUDE.md`. La skill `kb:setup` lo dice.

Nel template cambiano anche, fuori dai blocchi del kit e senza nessuna azione su un'istanza esistente (sono testo
che l'istanza possiede, e `template-check` non li confronta): `templates/org-annex/umbrella/README.md` (la policy
dell'onboarding dice che nel semplice sta nella sezione nuova del `CLAUDE.md`),
`templates/org-annex/umbrella/.claude/skills/org-block/SKILL.md` (due rimandi al `CLAUDE.md` dicono «nel profilo
rigoroso»), `templates/org-annex/function-repo/README.md` (branch e chi scrive lo strato curato, nei due profili) e
`templates/org-annex/function-repo/log.md` (il watermark è del rigoroso). Il piano di `setup-instance` dice che nel
semplice la firma dei commit e il nodo primario non si scrivono in nessun file.

Chi costruisce un'istanza a mano (`templates/org-annex/README.md`, passo 3) copia uno solo dei due
`CLAUDE.md`, col nome `CLAUDE.md`.

## 2026-12-16 (duecentocinquantesimo giro: i controlli del kit girano anche sul forge, per chi non passa dagli hook)
### Un workflow di GitHub Actions fa sul forge i controlli che gli hook fanno su un clone

**ISTANZE.** Finora ogni controllo del kit girava negli hook di un clone, e chi scrive dalla chat,
dall'API o dal sito del forge non passa da nessuno di loro. Da questo giro l'umbrella e
il function repo portano `.github/workflows/kit-checks.yml`, uguale nei due profili, che su ogni PR
verso `main` e dopo ogni push su `main` esegue senza modello e senza chiave:

- il privacy guard sull'albero, e gli audit `refs-audit`, `frontmatter-audit`, `index-audit`,
  `deixis-audit` e `rules-audit`. Un audit che esce 3, «non ho guardato niente», è un avviso e non un
  rosso, salvo che lo stesso audit, sulla base dell'intervallo, guardasse: lì il 3 lo produce la PR
  (un file di regole tolto, svuotato o commentato);
- `template-check`, in un job a parte, «kit: template-check (consultivo)»: dice se il repo è indietro
  rispetto al kit, e un suo rosso si apre come issue per chi mantiene l'istanza. Dove un ruleset
  rende obbligatori i controlli, quel job non va fra quelli richiesti.

Il workflow gira su `pull_request_target`, cioè con la versione che sta su `main`: una PR che lo
riscrive non cambia il controllo che parte da `main` su di lei (ma può registrarne uno con lo stesso
nome, vedi sotto), e il controllo parte anche su una PR in conflitto. Se il job che clona il kit fallisce (una variabile sbagliata, un token
scaduto), i controlli escono rossi invece di risultare saltati: un check richiesto saltato, per
GitHub, vale come superato. Niente
della PR si esegue: gli strumenti vengono da un clone del kit, il segreto per clonarlo sta in un job
che non vede la PR, e i job che leggono la PR hanno il solo permesso di lettura. I check compaiono
sulla PR col loro nome («kit: controlli», «kit: clone degli strumenti»), registrati sulla testa
della PR.

**Il file in chiaro sotto un pattern cifrato non lo controlla ancora**: un file scritto dalla chat,
dall'API o dal sito sotto un pattern cifrato entra in chiaro (la cifratura la fa il filtro di un
clone, e un file scritto dall'API sotto `*.secret.*` resta il testo in chiaro, byte per byte), e
oggi lo rifiuta solo il pre-commit di un clone con gli hook. Quel controllo sul forge arriva in un
giro successivo.

Che cosa rifare, in ogni repo dell'istanza:

- copia `.github/workflows/kit-checks.yml` dal template (lo stesso file nei due) e committalo;
  `template-check` esce **`MANCA .github/workflows/kit-checks.yml`** finché non c'è, e
  **`DIVERGE`** se è diverso dal kit o se il file, o una delle cartelle sopra, è un link: il file si
  copia identico, e ciò che cambia da un'istanza all'altra sta nelle impostazioni del repository;
- nient'altro, se gli strumenti li prendi dal repository di distribuzione del kit, che è pubblico e
  il workflow usa di default. Solo chi tiene un kit altrove imposta le variabili del repository
  `KB_KIT_REPO` (proprietario e nome del repository del kit, separati da una barra) e `KB_KIT_REF`
  (tag, branch o commit; senza, il branch principale), e, se quel repository è privato, il segreto
  `KB_KIT_TOKEN`: un kit privato senza il segreto esce rosso con un messaggio che lo nomina;
- ricopia dal template dell'umbrella `.claude/rules/review-gate.md` (il blocco del kit ora nomina il
  workflow fra i file che il kit spedisce byte per byte, e `template-check` lo chiede);
- rigenera `onboarding.md` nell'umbrella (`VECCHIO` finché non lo fai): il passo che dice che chi
  scrive dal sito o dall'API non incontra i controlli del clone ora dice anche che una parte di loro
  la rifà il workflow, dopo.

Cambia anche l'output del review gate su un diff che tocca `.github/`: il workflow copiato identico
dal kit è riconosciuto come copia del kit, e un rilievo su di lui esce `[UPSTREAM]` invece di
`[FAIL]`, come per gli hook; e ogni file sotto `.github/` è etichettato come configurazione, non
come documento dello strato curato. Il merge resta di una persona.

Che cosa vale il controllo dipende dal piano del forge: sul piano gratuito segnala e non ferma il
merge. Un'avvertenza per chi rende i controlli obbligatori: una PR scritta da chi ha il
permesso di scrittura può aggiungere un workflow suo, che gira sul proprio branch e registra un
check con lo stesso nome; chi richiede «kit: controlli» per nome deve quindi proteggere anche
`.github/` con la review di chi mantiene l'istanza.

## 2026-12-16 (duecentoquarantanovesimo giro: ogni repo dichiara il proprio profilo d'uso in `.kit-profile`)
### Il profilo d'uso si dichiara in `.kit-profile`, e `template-check` lo legge

**ISTANZE.** Il kit ha due profili d'uso: il **semplice**, il default, in cui chi contribuisce
chiede a Claude e la modifica arriva a `main` passando dai controlli sul forge; e il **rigoroso**,
per chi lo sceglie, con hook attivati su ogni clone, gate prima del merge e merge umano per le classi
che la politica del gate gli assegna, cioè quello
che il kit fa oggi. Da questo giro ogni repo dell'istanza, l'umbrella e ogni function repo, dichiara
in quale dei due sta con un file nuovo alla radice, `.kit-profile`, che i due template portano:

```
profile: simple
```

oppure `profile: strict`. Una riga sola, minuscolo, con la stessa grammatica di `.kit-tier`
(commenti su una riga propria, una dichiarazione sola); lo stesso valore in tutti i repo
dell'istanza; una modifica a questo file la deve unire una persona: nel profilo rigoroso lo impone
anche il gate, che su questo file chiede il merge umano, e nel semplice lo impone soltanto un forge
configurato per farlo.

Che cosa vedi su un'istanza esistente: `template-check` esce **`MANCA .kit-profile`** in ogni repo,
con uscita 1, finché il file non c'è. Che cosa rifare, in ogni repo:

- **per passare al profilo semplice**, che per il kit è il default anche per le istanze esistenti,
  ricopia `.kit-profile` dal template (`templates/org-annex/umbrella/.kit-profile` nell'umbrella,
  `templates/org-annex/function-repo/.kit-profile` in un function repo) e committalo;
- **per restare col profilo rigoroso**, scrivi `profile: strict` nello stesso file e committalo.

Dichiarare il semplice oggi dice la scelta, e non cambia ancora niente altro: i `CLAUDE.md` corti
del profilo semplice, il workflow sul forge e la procedura che porta un'istanza esistente da un
profilo all'altro arrivano nei giri successivi, e fino ad allora `template-check` chiede a un repo
semplice le stesse cose che chiede a uno rigoroso. Un valore che il kit non conosce, o un file che
non si legge come una dichiarazione, esce **`DIVERGE .kit-profile`**, uscita 1, e la riga ne dice la
causa: un valore sconosciuto non vale come nessuno dei due profili. Se il file manca dal solo disco,
la riga `MANCA` manda a rimetterlo com'era, non a ricopiare il template. Un'istanza nuova nasce con
`profile: simple`: lo scrive `setup-instance`, cioè la skill `kb:setup`; un function repo aggiunto
dopo a un'istanza esistente prende il valore che l'umbrella ha committato.

Cambia anche l'output del gate su un diff che tocca `.kit-profile`: lo etichetta come file di
configurazione, accanto a `.kit-tier`, invece che come documento dello strato curato. Il tier resta
quello di prima, cioè il merge lo fa una persona.

## 2026-12-08 (duecentoquarantasettesimo giro: che cosa si rifà a mano dopo la rinomina delle skill)
### Dopo la rinomina delle skill: che cosa si rifà a mano

**ISTANZE (manuale).** La voce del giro precedente, sulla rinomina delle skill, chiede azioni che
nessuno strumento consegna, ma era marcata soltanto ISTANZE: `template-check` ne segnalava solo
`onboarding.md`, come `VECCHIO`, e su un repo che non lo ha, un function repo o una kb personale,
esce `0 divergenze` senza nominarla. Le azioni sono queste, nell'ordine.

- **Dal plugin `kb@kb-kit`**: `claude plugin update kb@kb-kit`, poi una sessione nuova o
  `/reload-plugins`.
- **`onboarding.md` non si corregge a mano**: è un documento derivato, e `template-check` lo dice
  `VECCHIO` finché non lo rigeneri dal template, come al passo 3 di `docs/updating.md`. Il
  `git grep` della voce del giro precedente trova anche le sue righe, e sostituire lì il nome di
  prima con `kb:<nome>` fa prescrivere ai passi 11 e 12 link chiamati `kb:triage` e così via,
  invece di `kb-triage`.
- **I testi dell'istanza**: a mano si aggiornano i testi che fanno usare una skill, cioè le
  istruzioni e le skill scritte nell'istanza; `onboarding.md` si rigenera, e le voci di journal e
  gli originali sotto `_raw/` restano come sono.
- **I link per-utente di prima.** Chi ha fatto prima della rinomina il gesto del README di kb-kit,
  o i passi 11 e 12 di `onboarding.md`, ha in `~/.claude/skills` e in `~/.agents/skills` dei link
  che si chiamano `llm-wiki-<nome>`. La verifica del README legge i link nuovi, `kb-<nome>`, e
  risponde `trovata` dieci volte anche con quelli di prima ancora lì. Si tolgono così:

  ```sh
  for r in ~/.claude/skills ~/.agents/skills; do
    for s in ingest triage curate setup update; do
      if [ -L "$r/llm-wiki-$s" ]; then rm "$r/llm-wiki-$s"; fi
      if [ -e "$r/llm-wiki-$s" ] || [ -L "$r/llm-wiki-$s" ]; then echo "$r/llm-wiki-$s: c'è ancora"; fi
    done
  done
  ```

  Toglie solo i link, e non stampa niente quando li ha tolti tutti: una cartella vera con uno di
  quei nomi resta dov'è, e il comando la nomina. Poi si rifà il gesto del README, o dei passi 11
  e 12 dell'`onboarding.md` rigenerato, che chiamano i link `kb-<nome>`.
- **Chi digita ancora un nome di prima**, tolti i link di prima, riceve
  `Unknown command: /kb:llm-wiki-<nome>`, o `Unknown command: /llm-wiki-<nome>` senza il prefisso
  del plugin, e `docs/troubleshooting.md` ha adesso una voce per tutti e due i messaggi. La voce
  `Unknown command: /kb:setup` della stessa pagina dice da quale versione del plugin le skill hanno
  il nome nuovo, la 1.4.113, e con quale nome si invocano su Claude Code coi link del gesto
  per-utente, `kb-<nome>`.

## 2026-12-08 (duecentoquarantaseiesimo giro: le cinque skill del kit si chiamano `kb:setup`, `kb:update`, `kb:triage`, `kb:curate` e `kb:ingest`)
### Le skill del kit cambiano nome

**ISTANZE.** Cambiano i nomi delle cinque skill del kit, e con loro i passi 11 e 12 di
`onboarding.md`, che arriva alla versione 2026-12-08.

- Le skill che si chiamavano `llm-wiki-setup`, `llm-wiki-update`, `llm-wiki-triage`,
  `llm-wiki-curate` e `llm-wiki-ingest` si chiamano `setup`, `update`, `triage`, `curate` e
  `ingest`, e il plugin le mostra come `kb:setup`, `kb:update`, `kb:triage`, `kb:curate` e
  `kb:ingest`. Si invocano con quel nome, per esempio `/kb:triage`, e dal plugin i nomi di prima
  non si invocano più. Nei testi una skill si cita sempre nella forma intera: il nome corto da solo non
  si promette più, perché dove un altro plugin ha una skill con lo stesso nome (quello di Codex ha
  `codex:setup`) è ambiguo.
- **Dal plugin `kb@kb-kit`**: `claude plugin update kb@kb-kit`, poi una sessione nuova o
  `/reload-plugins`.
- **Dal clone diretto di kb-kit**: dopo il `git pull` i link per-utente fatti col gesto del README
  di kb-kit puntano a cartelle che non esistono più, perché `skills/llm-wiki-<nome>` è diventata
  `skills/<nome>`. Si tolgono i cinque link di prima da `~/.claude/skills` e da `~/.agents/skills`
  e si rifà il gesto del README, che adesso li chiama `kb-<nome>`: su Claude Code compaiono con quel
  nome, su Codex come `kb:<nome>`.
- **Dai passi 11 e 12 di `onboarding.md`**: il link `llm-wiki-triage` del punto b del passo 12 e,
  per chi lavora con un altro agente, i link `llm-wiki-curate`, `llm-wiki-ingest`, `llm-wiki-setup` e
  `llm-wiki-update` del passo 11 puntano alle cartelle del kit e funzionano ancora, ma su Claude Code
  compaiono col nome di prima. Si tolgono e si rifanno coi nomi `kb-<nome>`, come dicono adesso i due
  passi. Il passo 11 dice anche che Codex le mostra col prefisso `kb:` solo da un clone che porta
  il manifest del plugin, cioè della sorgente del plugin, e altrimenti col nome corto.
- **Cosa fare:** i testi dell'istanza che citano i nomi di prima, comprese le skill scritte
  nell'istanza, si aggiornano a mano alla forma `kb:<nome>`, che è il nome con cui la skill si cita e con cui la
  invoca chi ha il plugin; chi le ha dal clone diretto, su Claude Code, le invoca col nome del link,
  `kb-<nome>`. Li trova, in ogni repo dell'istanza,
  `git grep -n -E 'llm-wiki-([^k]|$)'`, che prende anche la forma tronca `/kb:llm-wiki-`. Le voci
  di journal, che registrano che cosa è successo, restano come sono.

## 2026-12-08 (duecentoquarantacinquesimo giro: `template-check` tiene il commit che chiude un merge, e chiede a git come tratta gli a capo CRLF dell'indice)
### `template-check`: il commit durante un merge, gli a capo CRLF nell'indice, e una promessa della voce precedente ristretta

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia l'uscita di `scripts/template-check`,
che si aggiorna col kit.

- Le righe che dal giro precedente (e quella sul link `.agents/skills` tolto dal disco, dal giro
  prima) tolgono «e committa» quando l'ultimo commit porta già quello che il rimedio rimette lo
  facevano anche con un merge in corso, cioè fermo su un conflitto o lasciato aperto con `git merge
  --no-commit`. Lì il commit serve anche con l'indice uguale all'ultimo commit, perché chiude il
  merge: il rimedio usciva 0, `template-check` dopo usciva 0, e il merge restava aperto senza arrivare
  a nessun clone. Adesso, con un merge in corso, quelle righe dicono «e committa», e il commit chiude
  il merge, una volta risolti gli altri conflitti se ce ne sono (con un conflitto ancora aperto `git
  commit` esce 128 e lo dice). Le righe che dicono «e committa, se resta qualcosa da committare» non
  cambiano, ma l'esempio che la voce precedente dava per loro, `git diff --cached --quiet || git
  commit`, durante un merge con l'indice uguale all'ultimo commit esce 0 senza committare, e il merge
  resta aperto: lì serve `git commit`.
- Sulla riga della voce col bit skip-worktree o assume-unchanged, o fuori dai pattern della sparse
  checkout, col disco giusto, la voce che `git add` scriverebbe lo strumento adesso la chiede a git
  invece di calcolarla. Il calcolo sbagliava sugli a capo: col `text=auto` che il `.gitattributes` del
  template dà a ogni file, o con `core.autocrlf`, `git add` non converte gli a capo di un file che
  nell'indice li porta già CRLF. Con l'indice in CRLF, il disco in CRLF e l'ultimo commit in LF la
  riga toglieva «e committa»: dopo il rimedio la modifica restava in staging e lo strumento usciva 0.
  Con l'ultimo commit già in CRLF lo teneva, e il commit usciva 1 con «nothing to commit». Adesso la
  riga dice «e committa» nel primo caso e non lo dice nel secondo.
- La voce precedente diceva che la Nota sulla cartella `hooks/` tolta dal disco, dove git non legge
  l'oggetto di un suo file, non stampa più un comando. Vale fuori da un conflitto di merge sotto
  `hooks/`. Con un conflitto aperto lì la Nota stampa ancora `git checkout -m -- hooks`, o dice di
  risolvere i conflitti e poi `git checkout -- hooks`, e con l'oggetto che manca quel comando esce 255
  e non rimette il file il cui oggetto manca. Lo strumento lì non è cambiato.
- **Cosa fare:** niente, se non hai una di queste righe aperta. Se durante un merge avevi eseguito il
  rimedio di una di quelle righe senza committare, `git status` dice che il merge è ancora aperto:
  `git commit` lo chiude. Se avevi eseguito il rimedio della riga sul bit, o di quella sul file fuori
  dai pattern della sparse checkout, con un file che nell'indice aveva gli a capo CRLF, la modifica
  può essere rimasta in staging: `git diff --cached --quiet || git commit`.

## 2026-12-07 (duecentoquarantaquattresimo giro: altri rimedi di `template-check` che chiedevano un commit vuoto, o un `git checkout` di un oggetto che git non legge)
### `template-check`: i rimedi con «e committa» quando l'ultimo commit è già giusto, e i `git checkout` di un oggetto che git non legge

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia l'uscita di `scripts/template-check`,
che si aggiorna col kit.

- Diverse righe chiudevano il rimedio con «e committa» anche quando lo stato sbagliato stava solo
  nello staging o sul disco, e l'ultimo commit dell'istanza portava già quello che il rimedio
  rimette. Rimesso il path, non resta niente da committare: `git commit` esce 1 con «nothing to
  commit», e in una catena con `set -e` ci si fermava lì, su un'istanza già a posto. Adesso, dove
  l'ultimo commit porta già esattamente quello che il rimedio rimette (la stessa specie di voce, file,
  file eseguibile o link, e lo stesso contenuto), la riga dice di metterlo in staging, col comando,
  invece di committare. Dove quel comando è un `git add`, se la voce porta il bit skip-worktree o
  assume-unchanged la riga lo toglie prima, e con la sparse checkout accesa passa `--sparse`. La riga
  sullo slot `hooks/pre-commit` non usa `git add`: cambia il modo con `git update-index --cacheinfo`, e
  sul bit dice quello che diceva prima. Vale per queste righe:
  - la cartella `.agents` sostituita da un link: «togli il link con `rm .agents` e rimettila come
    cartella, e metti in staging il link con `git add -f -- .agents/skills`». Se l'ultimo commit porta
    sotto `.agents` anche un altro file, il commit resta;
  - un `.gitignore` o un `.gitattributes` sostituito da un link: rimesso come file regolare col testo
    a cui il link arriva, e messo in staging con `git add -f --`; e così il link rimasto solo
    nell'indice col bit assume-unchanged, col file regolare già sul disco. Non su un clone con
    `core.symlinks` spento, dove la riga dice ancora «e committa»;
  - il link `.agents/skills` che punta a un altro bersaglio, o al cui posto c'è un file, una cartella o
    un repository annidato: rimesso come nel template, e messo in staging con `git add -f --
    .agents/skills`;
  - lo slot `hooks/pre-commit` registrato non eseguibile nell'indice: i comandi della riga, senza il
    commit, anche con lo slot tolto dal disco;
  - un file o un link del template che git non versiona più, tolto dall'indice senza commit, e che
    l'ultimo commit porta com'è sul disco: il `git add -f --` della riga, senza il commit (anche con
    `core.fileMode` spento, dove `git add` non registra il bit di esecuzione del disco). Dove la stessa
    riga porta anche una nota sulla forma di un pezzo della strada (da mettere in staging, da rimettere
    sul disco com'è nell'indice, o a scelta), il commit resta, come prima;
  - la voce col bit skip-worktree, o fuori dai pattern della sparse checkout, il cui disco è giusto:
    tolto il bit e aggiunto il file, senza il commit.
- Nelle righe in cui quello che si rimette lo sceglie chi corregge (un markdown di una skill che sul
  disco è una FIFO; un link sulla strada di un file con un percorso assoluto, o che esce dall'istanza e
  ci rientra per nome; il `.gitmodules` dell'indice che git non legge, da correggere, quando sul disco è
  uguale a quello dell'indice o non si apre) lo strumento non può sapere se il commit servirà. La
  riga dice «e committa, se resta qualcosa da committare», cioè per esempio `git diff --cached --quiet ||
  git commit`. Le altre righe sul `.gitmodules` che git non legge, con un link o una cartella al suo
  posto sul disco o col disco diverso dall'indice, dicono ancora «e committa».
- In tre righe che rimettevano un file con `git checkout`, dove git non legge l'oggetto di quel file
  (manca, e `git checkout` esce 255 con «unable to read sha1 file»; oppure è rotto, e esce 128), la riga
  lo dice e non stampa un comando. Le tre righe sono quella su un file del template al cui posto c'è una
  cartella, da rimettere dall'indice o dall'ultimo commit, quella sullo slot non eseguibile tolto dal
  disco e la Nota sulla cartella `hooks/` tolta dal disco. Prima stampavano il `git checkout`, che lì non
  riusciva. Con la cartella `hooks/` esclusa tutta dalla sparse checkout e l'oggetto di un suo file
  che git non legge, la stessa Nota adesso non stampa più `git sparse-checkout add hooks`, che lì esce
  254. Con la sparse checkout che esclude solo alcuni file di `hooks/`, se l'oggetto che git non legge
  è di uno di quelli, il `git checkout -- hooks` resta, e rimette gli altri. Le altre righe che
  stampano un `git checkout` non sono state misurate con un oggetto che manca.
  Allo stesso modo la riga su un file o un link che git non versiona non stampa il `git add -f` dove
  l'oggetto che `git add` scriverebbe c'è e git non lo legge: aggiungerlo non lo ripara (`git add` esce
  128, o esce 0 e `template-check`, dopo, esce 3).
- **Cosa fare:** niente, se non hai una di queste righe aperta. Se avevi eseguito il rimedio di prima e
  il commit era uscito con «nothing to commit», `template-check` esce già senza quella riga.

## 2026-12-07 (duecentoquarantatreesimo giro: `template-check` non chiede più un commit vuoto per ricreare un link del template tolto dal disco)
### `template-check`: ricreare un link tolto dal disco che l'ultimo commit porta già

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia l'uscita di `scripts/template-check`,
che si aggiorna col kit.

- Riga `MANCA` di un link del template tolto dal disco, come `.agents/skills`, che dice di
  ricrearlo con `ln -s` (non quella che dice di ripristinarlo con `git checkout`), quando l'ultimo
  commit dell'istanza lo porta già col testo del template: per esempio se il repository ne ha perso
  l'oggetto, o se il link è stato tolto con `git rm` senza committare. Il rimedio diceva «ricrealo
  con `ln -s ../.claude/skills .agents/skills` e committa»: dopo `ln -s` e `git add` per quel link
  non resta niente da committare, e senza altro in staging `git commit` esce 1 con «nothing to
  commit». In una catena con `set -e` ci si fermava lì, su un'istanza già a posto. Adesso la riga
  dice «ricrealo con `ln -s ../.claude/skills .agents/skills` e mettilo in staging con `git add -f
  -- .agents/skills`», e allo stesso modo, senza il commit, quando sul disco manca anche la cartella
  `.agents` (prima un `mkdir -p`) o `.agents` è un file. Il `-f` serve al link tolto con `git rm`
  quando un `.gitignore` copre il suo path: senza, `git add` lo rifiuta ed esce 1.
- Dove la riga dice ancora di ricrearlo e committare, l'ultimo commit porta il link con un altro
  testo o non lo porta, e il commit serve.
- Se l'oggetto del link col testo del template c'è e git non lo legge (rotto, o senza il permesso
  di aprirlo), ricreare il link non lo ripara: `git add` esce 128, o lo strumento, dopo, esce 3. La
  riga lo dice e non stampa un comando; prima stampava il rimedio con «e committa», che lì non
  riusciva.
- **Cosa fare:** niente, se non hai una riga così aperta. Se avevi eseguito il rimedio di prima e il
  commit era uscito con «nothing to commit», `template-check` esce già senza quella riga.

## 2026-12-07 (duecentoquarantesimo giro: nel passo 7 di `clone-update.md`, il `tampered` col file di un job è possibile e non certo, e sta sotto «Se il branch non la contiene»)
### Passo 7: il `tampered` col file di un job sotto la stessa condizione, e possibile e non certo

**ISTANZE.** Cambia `clone-update.md` (passo 7; footer alzato).

- Su un branch diverso da `main`, «Con un file di chiave, come quello di un job, esce invece
  `tampered`» era una frase a sé, fuori da «Se il branch non la contiene». Adesso sta nella stessa
  frase della condizione, e dice «col file della chiave nuova, come quello di un job, può uscire
  invece `tampered`».
- Nello stesso passo, dopo un merge in conflitto e `git merge --abort` su un branch che la
  rotazione non l'aveva ancora, «col file di un job uscirebbe con `tampered`» diventa «potrebbe
  uscire».

## 2026-12-07 (duecentotrentanovesimo giro: quattro frasi su chi legge quello che si committa da un clone con la chiave di default vecchia si restringono a un file della chiave di default)
### Rotazione: quattro frasi ristrette alla chiave di default

**ISTANZE.** Cambia `clone-update.md` (passo 7; footer alzato) e `docs/encryption.md` (sezione «Revocare»).

- Quattro frasi dicevano che quello che si cifra o si committa da un clone con la chiave di
  default vecchia lo legge chi è uscito. Vale per un file della chiave di default, e adesso ognuna
  dice «un file della chiave di default»:
  - in `docs/encryption.md`, dove una concessione mergiata dopo la rotazione consegna la chiave
    vecchia, dove l'owner non sa della concessione, e dove la persona riceve di nuovo la
    concessione e il clone su cui aveva sbloccato prima, se aveva la chiave vecchia, la tiene;
  - in `clone-update.md`, su un branch diverso da `main`, dove `git-crypt unlock` con GPG installa
    in silenzio la chiave vecchia.

  Nel banco, con git-crypt 0.7.0 e chiavi simmetriche, un clone con la chiave di default vecchia
  e una named key committa, dopo la rotazione, un file per chiave: la chiave vecchia decifra quello
  della chiave di default e non quello della named key, e la chiave nuova non decifra il primo.
- In `clone-update.md`, nello stesso paragrafo, il pull di un branch diverso da `main` «può non
  portare» la rotazione, invece di non portarla: nel banco la porta se sul remoto qualcuno ha
  mergiato `main` in quel branch. Che cosa fa lì `git-crypt unlock` vale se il branch non contiene
  la rotazione.
- In `clone-update.md`, passo 7, dopo «come dice il passo 1» è tolto «un clone bloccato non si
  ferma a metà quando la rotazione arriva»: il passo 1 non lo dice più. Resta il rimando a quello
  che il passo 1 dice, cioè `git-crypt lock` prima e la catena subito dopo, e la frase dopo nomina
  la rotazione, che prima era il soggetto sottinteso.
- In `docs/encryption.md`, sulla chiave vecchia esportata prima di ruotare, è tolto «e decifra
  tutta la history». Nel banco non decifra un file di una named key, né la versione di un file
  della chiave di default cifrata prima di una rotazione precedente.

## 2026-12-06 (duecentotrentottesimo giro: dopo la rotazione quattro frasi non prevedono più che il pull di un clone con la chiave nuova si fermi su un file cifrato con la vecchia, e la guida dell'owner dice che cosa chiedere a chi ha avuto la chiave di default da una concessione, non la deve avere e non ha bloccato il clone, se il clone è pulito)
### Rotazione: quattro frasi più strette e una riga per l'owner

**ISTANZE.** Cambia `clone-update.md` (passo 7, verifica del rientro: una frase dell'elenco delle
cause; footer alzato), `docs/encryption.md` (sezione «Revocare»: frasi più strette o tolte e una
riga nuova) e una frase di `docs/onboarding-owner.md`.

- Dopo una rotazione un file cifrato con la chiave vecchia può arrivare su `main`. Quattro frasi
  dicevano che a quel punto il pull, o il merge, di un clone con la chiave nuova si ferma. Nel
  banco, su un branch con un commit suo, il merge del passo 1 esce con `fatal: Not possible to
  fast-forward, aborting.`, l'albero resta pulito e `tampered` non compare. Adesso:
  - in `docs/encryption.md`, il grado «solo rilevabile» si appoggia al solo controllo di
    ricifratura lanciato da un clone nuovo prima che la chiave vecchia esportata si cancelli, che
    quel file lo elenca; è tolto «il `pull` di chi ha la chiave nuova si ferma». Nel banco, senza
    la chiave vecchia esportata, lo stesso controllo risponde `NON CONTROLLATO`, e la stessa
    sezione dice di cancellarla dopo il controllo: la condizione vale anche per la frase «Il
    controllo elenca anche un file...» di «La ricifratura si fa dal clone che ha ruotato». Per la
    stessa ragione è tolto «chi la ignora lo si vede solo quando il file arriva su `main`», dopo la
    richiesta di non committare file della chiave di default fino al rientro, e in
    `docs/onboarding-owner.md` «un file cifrato con la vecchia si vede solo quando arriva su
    `main`»: resta che è una richiesta;
  - nella stessa sezione, sulla concessione mergiata dopo la rotazione, la parentesi dice solo che
    è il caso senza rimedio misurato; è tolto «il merge di chi è sulla chiave nuova si ferma con
    `tampered`»;
  - in «La ricifratura si fa dal clone che ha ruotato» è tolto «il suo `pull` si ferma con
    `tampered` e il controllo, da lì, risponde `NON CONTROLLATO`», e il «quindi» che ne seguiva:
    resta che quel clone il file non lo decifra, e che per elencarlo il controllo si lancia da un
    clone nuovo. Nel banco, da quel clone, il
    controllo risponde `NON CONTROLLATO` dopo un pull fermato, ma dopo `git-crypt lock`, `git pull
    --no-rebase` e `git-crypt unlock` elenca il file;
  - nella verifica del rientro, in `clone-update.md`, quel file «può fermare» il pull di un clone
    già rientrato, invece di fermarlo.
- In `docs/encryption.md`, dove l'owner chiede a chi ha avuto la chiave di default da una
  concessione, e non la deve avere, di pulire e bloccare il clone, una riga nuova dice che cosa chiedergli se torna a
  dire di non averlo bloccato: `git-crypt lock` da quel clone, se il clone è pulito. Nel banco, su
  un clone pulito, anche con un file non tracciato o dopo il passo 1 fermato da un commit suo,
  `git-crypt lock` esce 0 e resta sbloccata la sola named key; su uno con la chiave di default già
  bloccata esce 1 con `Error: this repository is already locked.`, come dice il passo 1. Su un
  clone non pulito, per esempio dopo un pull fermato a metà, esce 1 con `Error: Working directory
  not clean.`: per quel clone la riga non dice niente, e la risposta resta all'owner.

## 2026-12-06 (duecentotrentasettesimo giro: dopo la rotazione il pull su un clone sbloccato con la chiave vecchia «può fermarsi» a metà, e quattro frasi su che cosa fa l'uscita, che valevano solo se l'uscita arriva in fondo, ristrette o tolte)
### Rientro dopo una rotazione: frasi più strette

**ISTANZE.** Cambia `clone-update.md` (passo 1: la frase sul `git-crypt lock` prima della catena e
la riga su `tampered`; passo 7, sezione «Dopo una rotazione della chiave di default»: due frasi
tolte dal paragrafo su chi il rientro non lo fa, e la frase sul clone sbloccato con la chiave
vecchia; footer alzato), due frasi di `docs/encryption.md` e una di `docs/onboarding-owner.md`.

- Quattro frasi dicevano che dopo la rotazione il pull su un clone sbloccato con la chiave vecchia
  si ferma a metà: nel passo 1 e nel passo 7 di `clone-update.md`, nella sezione «Revocare» di
  `docs/encryption.md` e in `docs/onboarding-owner.md`. Nel banco, su un branch con un commit suo,
  il merge del passo 1 esce con `fatal: Not possible to fast-forward, aborting.`, l'albero resta
  pulito e la chiave di default vecchia resta sbloccata; un `git pull --no-rebase` sullo stesso
  branch invece si ferma a metà. Adesso tutte e quattro dicono che il pull «può fermarsi» a metà.
- Il passo 1 diceva anche che su un clone bloccato quel merge «passa». Con un commit suo esce con lo
  stesso `fatal:`, e quella parte è tolta.
- La voce del giro 236 diceva nell'intestazione che a chi il rientro non lo fa il testo non dice più
  che il pull si fermerà. Per il suo paragrafo era vero, ma la frase del passo 7 sul clone sbloccato
  con la chiave vecchia lo diceva a chiunque: adesso dice «può fermarsi».
- A chi il rientro non lo fa, il passo 7 diceva «L'uscita blocca anche le named key: se il tuo ruolo
  ne ha, le sblocchi di nuovo con la catena». Nel banco, dopo un `git pull --no-rebase` fermato a
  metà su un branch con un commit suo, l'uscita stampa `FERMO: questo branch ha commit suoi
  rispetto al remoto` e non tocca niente: le chiavi restano sbloccate, e per quel `FERMO` la sezione
  dell'uscita dice di non lanciare la catena. La frase è tolta: che cosa fa l'uscita, e quando dopo
  si fa la catena, lo dice la sua sezione.
- Nello stesso paragrafo, dopo «Quali named key sono sbloccate lo dice `ls .git/git-crypt/keys`», è
  tolta la previsione di che cosa elenca: «se dopo l'uscita la catena l'hai lanciata solo su quel
  branch, non ne elenca nessuna», con la sua alternativa. Nel banco, dopo il `git reset --hard` che
  la sezione dell'uscita descrive, l'uscita stampa `FERMO: in questo repo non c'è la traccia di un
  pull fermato a metà` e non blocca niente; dopo `git-crypt lock`, il passo 1, lo switch a quel
  branch e la catena, `ls` elenca la named key. Lo dice il comando.
- Per la stessa ragione, nella riga su `tampered` del passo 1 «l'uscita la fai lo stesso, e come dice
  lì scarta le modifiche non committate» diventa «se trova la traccia del pull scarta le modifiche non
  committate», e «se si ferma con il `FERMO` della traccia» diventa «se si ferma con un `FERMO`»:
  dopo il `FERMO` dei commit suoi le modifiche restano.
- In `docs/encryption.md`, dove l'owner chiede a chi ha avuto la chiave di default da una
  concessione di pulire e bloccare il clone, la motivazione «perché se quel pull si ferma a metà
  l'uscita scarta le modifiche non committate» è tolta. Resta la richiesta, «come chiede
  l'annuncio».

## 2026-12-06 (duecentotrentaseiesimo giro: a chi il rientro non lo fa il testo non dice più che il pull si fermerà, e una frase della voce del giro 234 più larga del misurato)
### Rientro dopo una rotazione: la frase vale per un pull che si è fermato

**ISTANZE.** Cambia `clone-update.md` (passo 7, sezione «Dopo una rotazione della chiave di
default»: una frase del paragrafo su chi il rientro non lo fa e aveva la chiave di default da una
concessione su un branch; footer alzato) e una frase di `docs/encryption.md`.

- A chi il rientro non lo fa, il testo diceva «il pull che porta la rotazione si ferma lo stesso sul
  clone in cui hai sbloccato, se non l'hai pulito e bloccato prima». Nel banco, con il clone sul
  branch della concessione e quel branch sul remoto senza la rotazione, il passo 1 esce 0 con
  `Already up to date.`, l'uscita dal pull fermato a metà stampa `FERMO`, e la chiave di default
  sbloccata resta la vecchia. Adesso la frase vale per un pull che si è fermato a metà, e se quel
  clone non l'hai pulito e bloccato, come l'owner ti chiede, lo dici all'owner.
- La stessa frase diceva che dopo l'uscita dal pull fermato a metà «il clone resta aggiornato e senza
  la chiave di default». Nel banco, dopo un `git pull` fermato a metà su un `main` con un commit suo,
  l'uscita stampa `FERMO: questo branch ha commit suoi rispetto al remoto`, non tocca il clone, e la
  chiave vecchia resta sbloccata. Quella parte è tolta: che cosa fa l'uscita lo dice la sua sezione.
- In `docs/encryption.md`, dove l'owner chiede a quella persona di pulire e bloccare il clone prima
  del pull che porta la rotazione, «perché altrimenti il pull si ferma a metà» diventa «perché se quel
  pull si ferma a metà»: la stessa previsione, nella guida dell'owner.

## 2026-12-06 (duecentotrentaquattresimo giro: dopo la risposta dell'owner la frase vale per la catena e non per il passo 1, la verifica non afferma più un rimedio per il file aggiunto, e frasi della voce precedente si restringono)
### Rientro dopo una rotazione: due frasi più strette

**ISTANZE.** Cambia `clone-update.md` (passo 7, nella sezione «Dopo una rotazione della chiave di
default»: una frase del paragrafo su chi il rientro non lo fa e aveva la chiave di default da una
concessione su un branch, e una del punto «Se ne elenca solo una parte» della verifica; footer
alzato).

- **Dopo la risposta dell'owner**, a chi il rientro non lo fa il testo diceva «il passo 1 e la catena
  su quel branch li rifai solo come ti dice lui». Il passo 1 di ogni aggiornamento gira su tutti i
  repo, ciascuno sul branch su cui è, e alla lettera quella frase lo rimetteva all'owner finché il
  clone restava su quel branch. Adesso dice «la catena su quel branch la rifai solo come ti dice lui».
- **Nella verifica**, al punto «Se ne elenca solo una parte», dopo il rimando al paragrafo del file
  aggiunto il testo diceva «Per le altre cause questa procedura non ha un rimedio misurato»: si poteva
  leggere che per il file aggiunto un rimedio misurato c'è, mentre quel paragrafo dice che su quel
  branch non c'è. Adesso dice «Per le altre cause la catena la rifai quando l'owner ti dice di
  rifarla».

La voce del giro precedente diceva più del misurato in queste frasi:

- «perché il branch ha il commit di merge del branch della concessione e il remoto no»: il passo 1 si
  ferma perché il branch e il `main` del remoto hanno ciascuno commit che l'altro non ha, e un commit
  di merge può non esserci;
- «li rifai come ti dice lui»: il testo diceva «solo come», e adesso la frase vale per la catena;
- «chi cercava lì il proprio caso non lo trovava»: l'elenco delle cause continua a non nominare il
  file aggiunto dopo la rotazione da un clone non ancora rientrato, e lo nomina il rimando poche righe
  dopo;
- «diceva «Nessun comando cambia» mentre faceva lanciare quel controllo»: faceva lanciare anche
  `ls .git/git-crypt/keys`.

## 2026-12-06 (duecentotrentatreesimo giro: dopo la risposta dell'owner chi il rientro non lo fa non classifica più il proprio branch, e la verifica non conta più le cause)
### Rientro dopo una rotazione: dopo la risposta dell'owner si rifà quello che dice lui

**ISTANZE.** Cambia `clone-update.md` (passo 7, nella sezione «Dopo una rotazione della chiave di
default»: il paragrafo su chi il rientro non lo fa e aveva la chiave di default da una concessione su
un branch, e il punto «Se ne elenca solo una parte» della verifica; footer alzato). Nessun blocco di
comandi cambia.
Qualcosa da fare c'è in un caso solo.

- **Chi il rientro non lo fa, era fermo sul secondo `FERMO` e ha avuto la risposta dell'owner**: il
  testo del giro precedente faceva guardare `git rev-parse --abbrev-ref '@{upstream}'` e, se non
  stampava il branch del remoto della concessione, mandava di nuovo all'owner. Senza il nome di un
  branch quel comando legge il branch su cui sei, non quello della concessione: chi alla risposta
  dell'owner stava su `main` leggeva il branch del remoto di `main`, e il testo decideva su un branch
  che non c'entrava. E anche sul branch della concessione il passo 1 non porta il commit dell'owner se
  la catena ci aveva fatto un commit di merge, come succede a chi ci arriva da `main`: si ferma con
  `fatal: Not possible to fast-forward, aborting.`, e la `.gpg` resta. Il controllo è tolto, e con
  lui ogni distinzione su quale branch del remoto segua il tuo: dopo la risposta dell'owner, anche
  quando ti dice di aver tolto la concessione, il passo 1 e la catena su quel branch li rifai come ti
  dice lui, e se non te lo dice glielo chiedi. Se sei lì, è quello che fai.

Che cosa poteva andare storto, oltre a questo; nessun gesto cambia:

- nella verifica, al punto «Se ne elenca solo una parte», **«Le cause misurate sono quattro»** non
  comprendeva il file che il branch ha aggiunto dopo la rotazione da un clone non ancora rientrato, che
  lo stesso punto, poche righe dopo, manda al paragrafo del file aggiunto: chi cercava lì il proprio
  caso non lo trovava. Adesso il testo dice che il conteggio non ne distingue le cause e che quelle
  elencate sono fra le misurate, senza un numero. Il rimando non cambia;
- **la voce del giro precedente**, nel secondo punto, diceva che con un branch che segue il `main` del
  remoto il passo 1 stampa `Already up to date.` e la `.gpg` resta: vale finché altri non spingono
  su `main`; dopo, il passo 1 stampa `fatal: Not possible to fast-forward, aborting.`, perché il
  branch ha il commit di merge del branch della concessione e il remoto no, e la `.gpg` resta lo
  stesso. E diceva «Nessun comando cambia» mentre faceva lanciare quel controllo:
  valeva per i blocchi di comandi.

## 2026-12-06 (duecentotrentaduesimo giro: al secondo `FERMO` le named key sbloccate si leggono da `ls`, dopo la risposta dell'owner il passo 1 vale per chi segue il branch della concessione, la verifica rimanda chi ha aggiunto un file alla strada su `main`, e tre riferimenti tornano al loro posto)
### Rientro dopo una rotazione: per chi vale l'attesa delle named key

**ISTANZE.** Cambia `clone-update.md` (passo 7, nella sezione «Dopo una rotazione della chiave di
default»: il paragrafo su chi il rientro non lo fa e aveva la chiave di default da una concessione su
un branch e su chi riceve il solo secondo messaggio, quello su un branch che ha cambiato o aggiunto un file della chiave di default prima della rotazione, quello che
segue il blocco dell'uscita da un pull fermato a metà, e la verifica; footer alzato). Nessun comando
cambia. Qualcosa da fare c'è in tre casi, e solo per chi c'è dentro adesso.

- **Chi il rientro non lo fa, aveva la chiave di default da una concessione su un branch, ed è fermo
  sul secondo `FERMO`**: il testo, e il primo punto della voce del giro precedente, dicevano che fino
  alla risposta dell'owner «le named key che l'uscita ha bloccato restano bloccate». Vale per chi,
  dopo l'uscita, la catena l'ha lanciata solo su quel branch. Chi prima l'aveva fatta su `main`, per
  esempio perché il clone era lì quando è arrivata la rotazione, al secondo `FERMO` ha sbloccate le
  named key che la catena su `main` ha sbloccato, e i loro file in chiaro sul disco: leggendo quella
  frase poteva crederli cifrati. Adesso il testo manda a leggerlo da `ls .git/git-crypt/keys`, dalla
  radice del repo, e di
  quelle che non elenca dice che su quel branch non le sblocchi; non dice più che per riaverle prima
  la procedura non ha una strada misurata, perché se prescriverne una è una domanda ancora aperta. Se
  sei fermo lì, guarda che cosa elenca. L'attesa non cambia.
- **La stessa persona, quando l'owner le dice di aver tolto la concessione con un commit su quel
  branch**: il testo, e la voce del giro precedente, dicevano di fare il passo 1 e poi la catena. Il
  passo 1 porta il branch verso il branch del remoto che segue, quindi il commit dell'owner arriva
  solo se il branch locale segue proprio quel branch; se segue `origin/main`, il passo 1 stampa
  `Already up to date.` e la `.gpg` resta, e la catena si ferma di nuovo sullo stesso `FERMO`, senza
  che il testo dicesse che cosa fare. Adesso si guarda prima, dalla radice del repo,
  `git rev-parse --abbrev-ref '@{upstream}'`: se stampa `origin/` seguito dal nome di quel branch, passo 1
  e catena come prima; se stampa un altro branch, o esce con `fatal: no upstream configured`, lo si
  dice di nuovo all'owner, con quello che ha stampato, senza rifare passo 1 e catena.
- **Chi la verifica del rientro manda al punto «Se ne elenca solo una parte»** perché sul branch aveva
  aggiunto un file della chiave di default prima della rotazione, o dopo da un clone non ancora
  rientrato, che si ferma allo stesso modo, e ha named key: quel punto
  prescrive `git-crypt lock -a --force`, che blocca anche le named key, e mandava ad aspettare
  l'owner, mentre il paragrafo del file aggiunto dice come riaverle con la catena su `main`, dopo lo
  switch. Adesso, se i file elencati sono tutti file aggiunti in uno di quei due modi, il punto
  rimanda a quel paragrafo; per le altre cause l'attesa resta. Se sei lì, segui quel
  paragrafo.

Che cosa poteva andare storto, oltre a questo; nessun gesto cambia:

- **«non si sblocca»**, nel paragrafo del file cambiato o aggiunto e nelle due frasi che rimandano a
  quei casi, e «su quel branch non sblocchi» nella verifica, stavano a poche righe da «tornando poi su
  quel branch [...] restano sbloccate», e si leggevano giusti solo riferiti alla chiave di default:
  adesso dicono «la chiave di default non la sblocchi». Vale anche per il secondo punto della voce del
  giro precedente, «Su quel branch non si sblocca, come prima»: è la chiave di default a non
  sbloccarsi lì;
- **«Per questi due casi questa procedura non ha un rimedio misurato»**, nello stesso paragrafo, dal
  giro precedente seguiva la strada su `main` per le named key, e si poteva leggere come «quella strada
  non è misurata»: adesso nomina il file cambiato e il file aggiunto, e dice che il rimedio che manca
  è su quel branch;
- nel paragrafo dopo il blocco dell'uscita, **l'eccezione per un pull fermato con `tampered`** era
  finita dopo l'attesa delle named key, mentre riguarda la catena: adesso segue «Poi la catena». E
  dopo un `git-crypt lock -a --force`, lì e nel paragrafo su chi il rientro non lo fa, il testo non
  afferma più che le named key «restano bloccate finché l'owner non ti dice che cosa fare»: dice che
  quel comando le ha bloccate, e che chi il rientro non lo fa, per riaverle, aspetta l'owner;
- **la voce del giro precedente**, nel paragrafo «Restano senza qualifica», diceva che le tre frasi del
  passo 7 di `clone-update.md` che parlano di «a clone bloccato» prescrivono il passo 1 e «rinviano al
  `git-crypt lock` del passo 1». Vale per le prime due; la terza sta nell'uscita da un pull fermato a
  metà, non prescrive il passo 1 e viene dopo `git-crypt lock -a --force`, come quella voce diceva
  subito dopo. Nessuna delle tre frasi del testo cambia.

## 2026-12-06 (duecentotrentunesimo giro: dopo una rotazione, che cosa si aspetta e da chi quando le named key restano bloccate, e «file cifrato» dice quale chiave)
### Rientro dopo una rotazione: dopo il secondo `FERMO` e dopo il rimedio per un file aggiunto

**ISTANZE.** Cambiano `clone-update.md` (passo 7, nella sezione «Dopo una rotazione della chiave di
default»: il paragrafo su chi il rientro non lo fa e aveva la chiave di default da una concessione su
un branch, quello su un branch che ha cambiato o aggiunto un file della chiave di default prima della
rotazione, e quello che segue il blocco dell'uscita da un pull fermato a metà; footer alzato),
`onboarding.md` (passo 8, il gesto sul settings locale, i due punti che rimandano al caso del file
cambiato e del file cancellato; footer alzato) e `docs/onboarding-owner.md` (passo 4 dell'uscita di
una persona, la rotazione). Nessun comando cambia. Qualcosa da fare c'è in due casi, e solo per chi
c'è dentro adesso.

- **Chi il rientro non lo fa, aveva la chiave di default da una concessione su un branch, ed è fermo
  sul secondo `FERMO` della catena** dopo l'uscita da un pull fermato a metà: le `.gpg` che il `FERMO`
  elenca le dice all'owner, se non l'ha già fatto, e aspetta. Se è la concessione, a toglierla dal
  branch sul remoto è l'owner. Fino ad allora le named key che l'uscita ha bloccato restano bloccate:
  è un'attesa, e la procedura non ha una strada misurata per riaverle prima. Quando l'owner gli dice
  di averla tolta con un commit su quel branch, fa il passo 1 e poi la catena; se il passo 1 su quel repo stampa `fatal: Not
  possible to fast-forward, aborting.`, per esempio perché il merge della catena aveva fatto un commit
  sul suo branch, quel branch porta ancora la `.gpg`, e lo dice di nuovo all'owner senza rifare la
  catena. Prima il testo diceva solo di dirlo all'owner, e non chi toglie la concessione né che cosa
  rifare dopo. Se invece la catena si è fermata sull'`unlock` e il clone è tornato bloccato con
  `git-crypt lock -a --force`, le named key restano bloccate finché l'owner non gli dice che cosa fare:
  il paragrafo e quello dopo l'uscita adesso lo dicono.
- **Chi ha seguito il rimedio per un file della chiave di default aggiunto prima della rotazione**
  (`git-crypt lock -a --force` e poi `git reset --hard`), e ha named key: quel rimedio le ha bloccate,
  e il testo non diceva come riaverle. Le sblocca di nuovo la catena su `main`, dopo lo switch di
  «Ogni altro branch locale che tieni»: con GPG da sé, e nel clone di un job se all'`unlock` passa i
  file di tutte le sue chiavi. Su quel branch non si sblocca, come prima: la catena lì esce di nuovo
  con `tampered`. Tornando su quel branch con lo switch, le named key restano sbloccate, perché lo
  switch blocca la sola chiave di default. Se lo switch a `main` esce con `fatal: invalid reference: main`,
  per esempio su un clone fatto con `--single-branch` su un altro branch e senza un `main` locale,
  la catena non si lancia, perché girerebbe su quel branch, e si aspetta che l'owner dica che cosa
  fare. Dopo un file **cambiato** prima della rotazione il rimedio è
  `git merge --abort`, che le named key non le blocca, e lì non c'è niente da riavere.

Che cosa poteva andare storto, oltre a questo:

- **«file cifrato» nel gesto del passo 8 di `onboarding.md`**: «su un file cifrato che il tuo branch
  ha cancellato il conflitto è `CONFLICT (modify/delete)`», «su uno che ha cambiato, dopo una rotazione,
  non si chiude» e «esci come per un file cifrato che il tuo branch ha cambiato» valgono per un file
  della chiave di default, che la rotazione ricifra. Un file di una named key la rotazione non lo tocca,
  e il suo conflitto si chiude come ogni conflitto, con un commit: chi aveva una named key si fermava e
  chiamava l'owner senza motivo. E «non si chiude» era più largo di quanto misurato: anche su un file
  della chiave di default il conflitto si chiude prendendo la versione di `main`, cioè buttando la
  modifica del branch. Adesso le frasi dicono «file della chiave di default», e il caso del file cambiato
  è «senza rimedio misurato», com'è nel passo 7 di `clone-update.md`; il gesto per uscirne non cambia;
- **«file cifrati» nella guida dell'owner**: prima di ruotare, i branch aperti da mergiare o chiudere
  sono quelli che cambiano o aggiungono file della chiave di default, come dicono già la guida alla
  cifratura e il passo 7 di `clone-update.md`. Un branch che tocca solo file di una named key la
  rotazione non lo ferma, e non serve chiuderlo per lei.

Restano senza qualifica, ed è voluto, le tre frasi del passo 7 di `clone-update.md` che prescrivono il
passo 1 «a clone bloccato»: rinviano al `git-crypt lock` del passo 1, che blocca la sola chiave di
default, e il pull di quel passo passa anche con una named key sbloccata, quindi nessuna delle tre
promette un esito falso a chi ne ha una; la terza viene dopo `git-crypt lock -a --force`, dove il clone
è bloccato del tutto.

## 2026-12-06 (duecentotrentesimo giro: dopo una rotazione, «bloccato» dice quale chiave, e un file di una named key non ferma il rientro)
### Rientro dopo una rotazione: «bloccato» valeva per la sola chiave di default

**ISTANZE.** Cambia `clone-update.md` (passo 1, la frase su un clone già bloccato; passo 7, nella
sezione «Dopo una rotazione della chiave di default», il paragrafo che segue la catena, quello su
ogni altro branch locale, quello sul conflitto su una `.gpg`, quello su un branch che ha cambiato o
aggiunto un file della chiave di default prima della rotazione, e quello che segue il blocco
dell'uscita da un pull fermato a metà, più la frase del blocco che riporta le `.gpg` come sul `main`
del remoto, quella sulla catena fermata prima dell'`unlock` e quella sul clone senza la chiave di
default nella verifica; footer alzato). Nessun comando cambia. Qualcosa da fare c'è in due casi. Chi
il rientro non lo fa e lancia la catena per le sue named key, su un branch che ha aggiunto un file
della chiave di default prima della rotazione: quel branch non lo spinge, e lo dice all'owner. E chi,
col testo di prima, si è fermato su un merge della catena in conflitto su un file di una named key ed
è uscito con `git merge --abort` senza sbloccare: rifà la catena, chiude quel conflitto come ogni
conflitto, con un commit, e rifà la catena. Per tutti gli altri le frasi corrette descrivevano uno stato, e
lo stato vero è quello che il clone ha già. Ma se, leggendo «bloccato» in uno di quei punti, hai dato per cifrati sul disco i file di una
named key, non lo erano.

Che cosa poteva andare storto:

- **«bloccato» e «già bloccato»**: dopo `git merge --abort`, che chiude un conflitto della catena
  su una `.gpg`; nel passo 1 e nel paragrafo su ogni altro branch locale, dove `git-crypt lock` esce 1
  con `Error: this repository is already locked.`; dove la catena trova il clone già bloccato,
  dopo il passo 1 o dopo lo switch; dove il blocco che riporta le `.gpg` come sul `main` del remoto
  «blocca il clone se non lo è già»; e dove la catena lo blocca da sé, dopo il `FERMO` della traccia
  nel blocco per uscire da un pull fermato a metà; e nella verifica, dove un clone senza la chiave di
  default «è stato bloccato e non ancora sbloccato». Valevano per la chiave di default. La catena e `git-crypt lock`
  senza `-a` non bloccano le named key: su un clone che ne ha una sbloccata, quella resta così, con i suoi
  file in chiaro sul disco, e chi leggeva «bloccato» poteva crederli cifrati. Adesso queste frasi
  dicono che è bloccata la chiave di default, e dove serve che una named key resta sbloccata; e prima
  dello switch, dove il `lock` rifiuta un clone non pulito, dice che lo fa se è sbloccata la chiave
  di default. La stessa frase per un file cambiato prima della rotazione era stata corretta nel giro
  precedente;
- **«un branch che ha cambiato o aggiunto un file cifrato prima della rotazione: il rientro si
  ferma»**, e la frase sul file **cancellato** prima della rotazione, che ferma il rientro con
  `CONFLICT (modify/delete)`: valgono per un file della chiave di default, che la rotazione
  ricifra. Un file di una named key la rotazione non lo tocca: cambiato, aggiunto o cancellato su un
  branch prima della rotazione, da solo non ferma il rientro, e la catena porta avanti quel branch
  come gli altri. Il paragrafo adesso lo dice, e vale anche per la voce del giro precedente, che
  diceva «un file cifrato». E a chi il rientro non lo fa, e lancia la catena per le sue named key,
  un file della chiave di default aggiunto prima della rotazione non la ferma: sul branch quel file
  resta cifrato con la chiave vecchia. Il paragrafo adesso dice di non spingere quel branch e di
  dirlo all'owner. Dove la verifica manda chi si è fermato prima dell'`unlock` su un merge in
  conflitto, il caso della sezione vale per un file della chiave di default: un conflitto su un file
  di una named key si chiude come ogni conflitto, e poi si rifà la catena. Nello stesso paragrafo, dopo il conflitto su un file cambiato, un
  `unlock` installerebbe in silenzio la chiave vecchia con GPG, e col file di un job uscirebbe con
  `tampered` lasciando l'albero a metà: il testo diceva solo la prima. Lo stesso nel paragrafo che
  segue la catena, per un branch a cui la rotazione non era ancora arrivata, dove in più, finché il conflitto è aperto, l'`unlock` rifiuta l'albero non pulito
  per tutti;
- **il rimedio per un file della chiave di default aggiunto prima della rotazione**, `git-crypt
  lock -a --force` e poi `git reset --hard`, blocca anche le named key, come il paragrafo diceva già
  dal giro precedente; adesso dice anche che fra loro ci sono quelle che il tuo ruolo riceve. È voluto: per lo stesso stato c'è una ricetta sola, la stessa che
  dà la verifica del passo 7.

## 2026-12-05 (duecentoventinovesimo giro: dopo una rotazione, il clone fermo su un file aggiunto prima si blocca tutto, e chi il rientro non lo fa non è mandato a un blocco che non lo riguarda)
### Rientro dopo una rotazione: i punti del passo 7 che dicevano più di quanto succede

**ISTANZE.** Cambia `clone-update.md` (passo 7: la combinazione «pattern si, chiave si», il
paragrafo su chi la chiave di default l'aveva da una concessione e non la riceve, quello su come il
clone di un job chiude la catena, la sezione su un
branch che porta una concessione, e quella su un branch che ha cambiato o aggiunto un file cifrato
prima della rotazione; footer alzato) e `onboarding.md` (passo 7, la stessa frase della
combinazione; footer alzato).

Che cosa poteva andare storto:

- **un branch che ha aggiunto un file cifrato prima della rotazione**: il rientro si ferma
  sull'`unlock` con `tampered`, e il testo diceva che il clone torna «pulito e bloccato» con
  `git-crypt lock --force` e `git reset --hard`. Su un clone che ha anche una named key,
  `git-crypt lock --force` blocca la sola chiave di default: il clone tornava pulito, ma la named
  key restava sbloccata, con i suoi file in chiaro sul disco, mentre la verifica del passo 7, per
  la stessa fermata, dava già `git-crypt lock -a --force`. Adesso anche lì è `git-crypt lock -a
  --force`, che blocca anche le named key, e poi `git reset --hard`. Chi ha già riportato così un
  clone fermo in quel caso ha ancora la named key sbloccata, una chiave che quel clone aveva già:
  non c'è un passo da rifare. Il clone di un job, che chiude la catena con `git-crypt unlock <file>`,
  dopo questo rimedio, come dopo quello della verifica del passo 7, passa a quell'`unlock` i file di
  tutte le sue chiavi, o le named key restano bloccate senza nessun segnale: la verifica del passo 7
  guarda la sola chiave di default. Il testo lo diceva solo dopo l'uscita da un pull fermato a metà.
  Se un job ha già chiuso così la catena, lo dice `ls .git/git-crypt/keys` dalla radice del repo,
  come nella combinazione «pattern si, chiave si» del passo 7. Nel paragrafo sul branch che ha
  cambiato o aggiunto un file cifrato prima della rotazione, per un file **cambiato**, dopo `git
  merge --abort` il testo diceva che il clone resta «bloccato»: resta bloccata la chiave di default, come l'ha
  lasciata la catena, che le named key non le blocca, e adesso lo dice;
- **«Su un clone già rientrato e per un file di una named key vale la riga su `tampered`»**, nella
  combinazione «pattern si, chiave si» e nel passo 7 di `onboarding.md`, si leggeva come se le due
  condizioni dovessero valere insieme: chi non era rientrato e si fermava su un file di una named
  key ne concludeva che la riga non lo riguardava. Adesso dice che vale su un clone già rientrato,
  e per un file di una named key su qualunque clone, rientrato o no;
- **chi il rientro non lo fa, e aveva la chiave di default da una concessione su un branch**, se la
  catena per le sue named key si fermava con il secondo `FERMO` era mandato al blocco di «Un branch
  che porta una concessione», che si fa solo dopo il secondo messaggio della rotazione, e quel
  messaggio non gli arriva. Adesso quel blocco non lo lancia se l'owner non glielo dice: lo dice
  all'owner, con le `.gpg` che il `FERMO` elenca: per quel caso la procedura non ha un rimedio
  misurato. La catena rifatta da sola si ferma di nuovo sullo stesso `FERMO` finché il suo branch
  locale porta quella `.gpg`, anche dopo che l'owner l'ha tolta dal branch sul remoto. Se sei in quel caso e il blocco
  l'hai già lanciato, lo dici all'owner insieme al `FERMO`.

## 2026-12-05 (duecentoventottesimo giro: l'uscita da un pull fermato a metà blocca tutte le chiavi, e chi il rientro non lo fa sa quando la catena gli serve)
### Rientro dopo una rotazione: l'uscita da un pull fermato a metà non si ferma più su un file di una named key, e la catena dopo l'uscita la lancia chi ne ha bisogno

**ISTANZE.** Cambia `clone-update.md` (passo 1, la riga su `tampered`; passo 7, la combinazione
«pattern si, chiave si» e la sezione «Dopo una rotazione della chiave di default»: chi aveva la
chiave da una concessione, come il clone di un job chiude la catena, l'uscita da un pull fermato a
metà con il suo blocco, e la verifica; footer alzato) e `onboarding.md` (passo 7, un pull fermato su un clone già sbloccato; footer
alzato).

Che cosa poteva andare storto:

- **l'uscita da un pull fermato a metà su un file di una named key usciva 128**: bloccava la sola
  chiave di default, e il suo `git reset --hard` passava dal filtro della named key, che quel file
  non lo decifra. `HEAD` restava dov'era, il file nuovo che il pull aveva scritto restava sul disco,
  e il clone aveva perso la chiave di default; a chi ha solo named key il blocco non bloccava
  niente. Il testo prometteva un clone «bloccato e al suo upstream». Adesso il blocco fa
  `git-crypt lock -a --force`, che blocca tutte le chiavi, e lo salta solo su un clone mai
  sbloccato: dopo l'uscita non si leggono neanche i file delle named key, e la catena, dove va fatta e
  quando arriva all'`unlock`, li sblocca di nuovo; il clone di un job, che la chiude con `git-crypt unlock <file>`, passa a quell'`unlock` i
  file di tutte le sue chiavi, anche quelli delle sue named key, o queste restano bloccate. La riga su `tampered` del passo 1 dice anche la forma della riga `fatal:` per una named
  key, `smudge filter git-crypt-<nome> failed`, e che lì la rotazione della chiave di default non
  c'entra: il file è danneggiato, o cifrato con un'altra chiave, una dello stesso nome o anche
  quella di default. Si fa l'uscita,
  non la catena né un `git-crypt unlock` che sblocchi la chiave di quel file (con GPG le sblocca
  tutte), che possono fermarsi con l'albero a metà, e lo si dice
  all'owner nominando il file. Lo stesso caso entra nell'eccezione di ogni punto del passo 7 che
  manda alla catena, nella combinazione «pattern si, chiave si» e nel passo 7 di `onboarding.md`. Il
  rimedio della verifica per un clone fermo con l'albero a metà diventa `git-crypt lock -a --force` e
  poi `git reset --hard`: con `git-crypt lock --force` la named key resta sbloccata, e il `git reset
  --hard` esce 128 su un suo file che non si decifra;
- **dopo un'uscita riuscita il testo mandava alla catena anche chi il rientro non lo fa**, mentre a
  chi aveva la chiave di default da una concessione diceva di uscire senza la catena. Adesso la
  catena, dopo l'uscita, quando arriva all'`unlock` sblocca di nuovo anche le named key, con GPG da sé e nel clone di un job se
  all'`unlock` passa i file di tutte le sue chiavi; chi il rientro non lo fa la lancia
  solo se il suo ruolo ha named key, e se la catena si ferma sull'`unlock` con l'albero a metà riporta
  il clone pulito e bloccato con `git-crypt lock -a --force` e poi `git reset --hard`, e lo dice
  all'owner; se non ne ha, non la lancia;
- **la ragione del `fetch` prima della sostituzione `--verify origin/main`** diceva che in un clone
  fatto con `--single-branch` quel `git pull origin main` non aggiorna `origin/main`: vale per un
  clone `--single-branch` su un altro branch, non su `main`, dove il pull lo aggiorna anche quando
  si ferma. Il `fetch` resta giusto in tutti e due i casi. La voce di prima, qui sotto, lo dice
  della sostituzione senza `fetch`, che «tornava a un `main` vecchio» in un clone `--single-branch`:
  vale anche lì solo su un altro branch;
- nella verifica del passo 7, «li elenca tutti», dopo la frase su chi è già rientrato, si leggeva
  come rinvio ai file della riga `fatal:`: adesso dice «tutti i file della chiave di default».

**Se sei un membro**, due cose da fare adesso, non al prossimo rientro.

- Se un'uscita da un pull fermato a metà ti è uscita 128 con `smudge filter git-crypt-<nome>
  failed`, rilancia quella nuova dalla cartella di quel repo: se esce 0, il clone è bloccato e al
  suo upstream; se si ferma con il `FERMO` della traccia, non ha toccato il clone. Poi lo dici
  all'owner nominando il file, e la catena no.
- La voce di prima, «Se sei un membro», va corretta in due frasi. **«il testo nuovo vale dal
  prossimo rientro»** non vale per chi è già fermo: se eri già rientrato, il pull si è fermato con
  `tampered`, e dopo l'uscita hai lanciato la catena, come diceva il testo di prima di quella
  voce, e la catena si è fermata sull'`unlock` con l'albero a
  metà (` M` e ` D` su file cifrati che non hai toccato), il clone torna pulito e bloccato adesso,
  con `git-crypt lock -a --force` e poi `git reset --hard`, e lo dici all'owner nominando il file;
  la riga su `tampered` del passo 1 vale dal prossimo pull. E l'umbrella **«si sblocca di nuovo col
  suo `git-crypt unlock`»** solo se non è fra i repo ruotati: se lo è, quello è un `unlock` da solo
  su un repo in rotazione, che su un branch che segue un proprio upstream senza la rotazione
  installa in silenzio la chiave vecchia, e la si sblocca con la catena del passo 7. Se l'hai già
  sbloccata così, il rientro di quel clone si fa lo stesso con la catena, a clone pulito, e lo
  chiude la verifica del passo 7, non l'`unlock`. Se l'hai sbloccata così su un branch che segue
  un proprio upstream senza la rotazione, i file della chiave di default che da lì hai committato
  sono cifrati con la chiave vecchia: non li spingi, e su quel branch la catena si ferma come su un
  branch che ha cambiato o aggiunto un file cifrato prima della rotazione, in conflitto su un file
  cambiato e con `tampered` sull'`unlock` su uno aggiunto; da lì vale quello che il passo 7 dice per
  quel caso, e lo dici all'owner. Su un branch che contiene il commit della rotazione, quei file li
  spingi solo dopo che la verifica del passo 7 è riuscita.

## 2026-12-05 (duecentoventisettesimo giro: l'uscita da un pull fermato a metà si ferma dove non trova la traccia di un pull fermato, e chi è già rientrato sa che cosa fare di un file cifrato con la chiave vecchia)
### Rientro dopo una rotazione: l'uscita da un pull fermato a metà guarda prima di toccare, e tre rinvii tornano a puntare alla cosa giusta

**ISTANZE.** Cambia `clone-update.md` (passo 1, la riga su `tampered`; passo 7, la combinazione
«pattern si, chiave si» e la sezione «Dopo una rotazione della chiave di default»: l'annuncio, chi
riceve il solo secondo messaggio, l'uscita da un pull fermato a metà e la verifica; footer alzato) e
`onboarding.md` (passo 7, un pull fermato su un clone già sbloccato; passo 8, il comando che prende
le `.gpg` nel gesto per il settings locale; footer alzato).

Che cosa poteva andare storto:

- **l'uscita da un pull fermato a metà, lanciata dalla cartella dell'umbrella per un function
  repo, scartava le modifiche non committate dell'umbrella**: entrava nella sua radice, la bloccava,
  la riportava al suo upstream con `git reset --hard` e usciva 0, e il function repo restava a metà.
  Il testo diceva solo che «guarderebbe l'umbrella». Adesso, prima di toccare il clone, l'uscita
  cerca la traccia che un pull fermato lascia: un file che il commit a cui arriva cambia, e che sul
  disco manca rispetto a `HEAD`, o è già com'è in quel commit, symlink compresi. Senza, stampa
  `FERMO` e non tocca niente, e il testo dice che cosa fare quando lo stampa nel repo giusto dopo un
  `git reset --hard`. Il testo dice anche quando la stessa traccia la lascia un file tuo o la sparse
  checkout, e lì il blocco va avanti: un file che hai cancellato fra quelli che il remoto cambia,
  uno che la sparse checkout tiene fuori dal disco, o uno che hai cambiato o creato proprio com'è
  nel remoto, in un repo rimasto indietro rispetto al suo upstream; per questo si lancia solo dalla
  cartella del repo che si è fermato. Il blocco va lanciato in bash o in zsh: in dash si ferma senza
  toccare il clone;
- **dopo un `git pull origin main` fermato in un clone fatto con `--single-branch`**, la sostituzione
  che il testo dava, `--verify origin/main` nel blocco, tornava a un `main` vecchio, perché quel
  pull non aggiorna `origin/main`, e la catena si fermava di nuovo sui file nuovi. Adesso il testo
  fa precedere il blocco da `git fetch origin '+refs/heads/main:refs/remotes/origin/main'`, la
  stessa forma della catena;
- **un membro che ha già fatto il rientro, e il cui pull si ferma su un file cifrato con la chiave
  vecchia dopo la rotazione e arrivato su `main`**, o su un file danneggiato, che dà lo stesso
  errore, veniva mandato all'uscita e alla catena, che lì non chiudono, e nessuna riga gli diceva di
  avvisare l'owner. Adesso la riga del passo 1 nomina queste due cause, e le nominano anche la
  combinazione «pattern si, chiave si» del passo 7 e il passo 7 di `onboarding.md`, che davano la
  rotazione come causa sola; i punti del passo 7 che mandavano alla catena (la chiusura
  dell'uscita, il `FERMO` della traccia dopo un `git reset --hard`, la verifica con il `main` del
  remoto avanzato e quella su un clone senza la chiave di default) ne fanno un'eccezione per
  l'evento e non per la causa, con la stessa condizione della riga del passo 1: un clone che aveva
  già finito il rientro dopo l'ultima rotazione, con la verifica riuscita, e il cui pull si è
  fermato poi con `tampered`, qualunque file nomini. Il paragrafo sul `FERMO` della traccia dice
  che lo si vede anche nel repo giusto, quando il pull si è fermato prima di toccare qualunque
  file, come su un commit che porta solo un file nuovo che non si decifra. La riga del passo 1 dice di fare l'uscita e non la
  catena e di dirlo all'owner nominando il file
  che la riga `fatal:` del pull nomina, e che da lì, se l'uscita ha bloccato il clone, i file della
  chiave di default non si leggono finché l'owner non rimedia. La verifica del passo 7 dice che cosa vuol dire un
  elenco che conta solo una parte dei file, con le quattro cause misurate (anche un file
  committato in chiaro, e la chiave vecchia in un clone il cui branch porta un file cifrato con lei),
  e come si riporta il clone pulito e bloccato. Il rimedio lato owner resta aperto: per questo caso
  la procedura non ne ha uno misurato;
- tre rinvii del passo 7 puntavano alla cosa sbagliata: il divieto di committare file della chiave
  di default si leggeva come se partisse da quando l'owner sa di una concessione, invece che dalla
  tua risposta all'annuncio; «quei file», per chi riceve il solo secondo messaggio, si leggeva come
  le modifiche non committate; e il `FERMO` del blocco dell'uscita era agganciato alla catena, che
  si lanciava anche dopo. Adesso i rinvii nominano la cosa, e il `FERMO` viene prima della catena;
- nel gesto del passo 8 di `onboarding.md`, il criterio per rilanciare il comando delle `.gpg`
  contava anche una `.gpg` di una named key, che il comando non prende, e il rilancio usciva con un
  errore. Adesso conta le sole `.gpg` sotto `.git-crypt/keys/default/`; e il testo dice che, lanciato
  da una sottocartella, il comando esce con `did not match any file(s) known to git` senza toccare
  niente.

**Se sei un membro**, il testo nuovo vale dal prossimo rientro. Se hai già lanciato l'uscita dalla
cartella dell'umbrella per un function repo, tre cose: le modifiche non committate dell'umbrella il
blocco le ha scartate, e questa procedura non le recupera; l'umbrella, se era sbloccata, adesso è
bloccata, e si sblocca di nuovo col suo `git-crypt unlock`; il function repo è ancora a metà, e
l'uscita, quella nuova, si fa dalla sua cartella.

## 2026-12-04 (duecentoventiseiesimo giro: la rotazione della chiave di default dice contro chi vale, e il rientro dopo una rotazione non si ferma più a metà né manda a fare la cosa sbagliata nei punti trovati)
### Rotazione della chiave di default: la garanzia per gradi, il controllo di ricifratura che sa dire di no da un clone rimasto indietro, e il rientro di chi è avvisato tardi o ha avuto la chiave da una concessione

**ISTANZE.** Cambia `clone-update.md` (passo 1, la condizione per bloccare il clone; passo 7, sezione
«Dopo una rotazione della chiave di default»: l'annuncio, chi fa il rientro, la catena, il blocco
che riporta le `.gpg` e i casi in cui il rientro si ferma; footer alzato) e `onboarding.md` (passo
8, la verifica del gesto per il settings locale; «Se un giorno esci»; footer alzato), e nella guida
del kit `docs/encryption.md` («Revocare», passo 4) e `docs/onboarding-owner.md` (offboarding,
passo 4).

Che cosa poteva andare storto:

- **la rotazione era presentata come la garanzia che il contenuto futuro resti illeggibile a chi
  esce**, ma chiunque abbia avuto la chiave vecchia e resti nel team, un key holder riaggiunto, la
  persona di una concessione, chi rientra tardi, la ricava di nuovo dalla storia quando vuole e può
  cifrare con lei, e quello che cifra così lo legge chi è uscito. Adesso la guida dice contro chi
  vale, per gradi: piena contro chi esce sui file cifrati con la chiave nuova, solo rilevabile
  contro un file cifrato con la vecchia quando arriva su `main`, solo una richiesta contro chi ha
  avuto la vecchia e resta. `onboarding.md`, a chi esce, non dice più che l'owner «rimuove la tua
  chiave», che senza la rotazione non revoca niente;
- **il controllo che la rotazione ha ricifrato, lanciato dal clone che ha ruotato dopo un `pull`
  fermato su un file cifrato con la chiave vecchia, stampava un conteggio pulito**: guardava il
  commit di prima, che quel file non lo ha. Adesso scarica il `main` del remoto e, se il clone non lo
  contiene, risponde `NON CONTROLLATO`: lo si lancia da un clone nuovo, che quel file lo elenca;
- **chi riceve il solo secondo messaggio, perché l'owner ha saputo della sua concessione a
  rotazione già fatta, non bloccava il clone prima del passo 1**: la condizione nominava solo
  l'annuncio, che lui non riceve, e il pull si fermava a metà, con un'uscita che scarta le modifiche
  non committate. Adesso la condizione nomina anche il solo secondo messaggio, e il testo dice cosa
  fare di quelle modifiche: non committarle con la chiave vecchia, ma scartarle o copiarle fuori dal
  repo e rifarle a mano dopo il rientro, perché rimettere la copia intera cancellerebbe quello che
  altri hanno cambiato nel frattempo;
- **l'uscita da un pull già fermato a metà dalla rotazione non bastava**: `git reset --hard` non
  toglie i file nuovi che il pull aveva già scritto, come la `.gpg` di un key holder che la rotazione
  aggiunge, e la catena si fermava di nuovo su quelli. Adesso l'uscita è un comando che blocca il
  clone, se non lo è già, e lo porta al punto a cui il pull voleva arrivare, rimettendo sul disco,
  fuori dall'indice, il settings locale di Claude Code se quel punto lo toglie; su un branch con
  commit suoi stampa `FERMO` e non tocca il clone. Arriva all'upstream del branch: se il pull fermato
  l'hai lanciato nominando un altro branch, come `git pull origin main` da un `u/<nome>`, nel blocco
  si scrive quel branch del remoto al posto dell'upstream. Il passo 1 nomina quell'errore e manda lì;
- **una concessione che il branch non porta più, l'elenco dell'owner non la trova**, e la guida
  diceva che glielo poteva dire chi l'aveva fatta, ma nessun testo glielo chiedeva. Adesso
  l'annuncio chiede a chi ha concesso la chiave di default su un branch non ancora su `main` di
  dire all'owner a chi, anche se scarta il branch; fra le cause c'è anche un branch riscritto e
  spinto con `git push -f`;
- **la persona di una concessione chiusa che la chiave non la deve avere** resta nei team con la
  chiave vecchia, e il suo pull si ferma a metà senza un'uscita scritta: adesso ce l'ha, quella del
  pull fermato a metà, e la guida dice all'owner di chiederle di bloccare il clone prima del pull e di
  non committare più file della chiave di default, e che è una richiesta;
- dopo il primo `FERMO` della catena, **il gesto del passo 8 di `onboarding.md` va in conflitto
  sulla `.gpg` di una concessione fatta prima della rotazione**, e il testo mandava a chiuderlo come
  `git status` spiega, cioè tenendo la `.gpg` vecchia; `git merge --abort`, lì, può rifiutare. Adesso
  il gesto prende le sole `.gpg` della chiave di default in conflitto dal commit che il pull porta,
  cioè dal `main` del remoto, o dal branch scritto nel pull al posto di `main`, con un comando suo,
  e solo se quel commit contiene la rotazione (lo sha del secondo messaggio, in `ROTAZIONE`):
  altrimenti stampa `FERMO` e non sceglie quale `.gpg` tenere. Un conflitto su un file cifrato che il branch ha cancellato si chiude con `git rm`;
  su uno che il branch ha cambiato non si chiude: si rimette la copia del settings, si esce dal
  merge e si avvisa l'owner;
- **la catena lanciata da una sottocartella toglieva il settings locale dal disco**: il primo
  confronto nominava il file relativo alla cartella corrente. Adesso lo nomina dalla radice del repo;
- prima che la rotazione sia su `main`, il blocco che riporta le `.gpg` di un branch a quelle del
  remoto non si fa, ma il divieto stava dopo il blocco, e chi esegue i blocchi man mano che li
  incontra lo leggeva a commit fatto. Adesso sta prima;
- un branch che un file cifrato l'ha **cancellato** prima della rotazione ferma il rientro con un
  conflitto `modify/delete` che il testo non nominava, e che un'uscita ce l'ha: `git rm` del file,
  commit, catena. E la ragione del `-f` nel rientro su un branch rimasto indietro è più larga di
  com'era scritta: lo switch fallito lascia non tracciati i file che quel branch ha e `main` no e
  che ha scritto prima di fermarsi, fra cui di solito la `.gpg` di chi la rotazione ha tolto.

**Se sei un owner e hai già ruotato**, non c'è niente da rifare per la rotazione fatta. Se il
controllo di ricifratura l'hai lanciato dopo un `pull` che si era fermato, rilancialo da un clone
nuovo, sbloccato con la chiave nuova, con `VECCHIA` come dice la guida. Se il file della chiave
vecchia l'hai già cancellato, come la guida chiede dopo il controllo, e in quel commit la chiave di
default aveva una tua `.gpg`, la ricavi da un clone a parte, al commit di prima della rotazione, con
`git-crypt unlock` e `git-crypt export-key <file>`, e dopo il controllo lo cancelli di nuovo; con la
sola chiave simmetrica, o senza una tua `.gpg` in quel commit, non si ricava, e il controllo non si
può rifare. **Se sei un membro**, il testo nuovo vale dal prossimo rientro.

## 2026-12-04 (duecentoventicinquesimo giro: dopo una rotazione, la persona di una concessione chiusa non riceveva i messaggi, e il passaggio a un altro branch si fermava su un clone già bloccato)
### Rotazione della chiave di default: i due messaggi vanno anche a chi aveva la chiave da una concessione su un branch, e il passaggio fra branch a clone bloccato ha la guardia della catena

**ISTANZE.** Cambia `clone-update.md` (passo 1, una frase sul `lock` di un clone già bloccato;
passo 7, sezione «Dopo una rotazione della chiave di default»: chi fa il rientro, e il passaggio
agli altri branch locali, che diventa un blocco di comandi; footer alzato), e nella guida del kit
`docs/encryption.md` («Revocare», passo 4) e `docs/onboarding-owner.md` (offboarding, passo 4).

Che cosa poteva andare storto, in due modi:

- dopo una rotazione, la persona a cui la chiave di default era stata concessa su un branch poi
  chiuso, e che da quel branch aveva sbloccato, non riceveva né l'annuncio né il secondo
  messaggio, perché su `main` non è fra i key holder. Senza, non faceva il rientro e continuava a
  cifrare con la chiave vecchia, quella che ha anche chi è uscito. Adesso la guida dice all'owner
  di mandarle i due messaggi, se la chiave la deve avere: la sua `.gpg` la stampa già l'elenco dei
  branch che si lancia prima di ruotare, l'annuncio le va quando l'elenco la mostra, e l'elenco si
  rilancia quando ha risposto. Il suo rientro è quello che `clone-update.md` descriveva già.
  **Non la trova nessun passo della procedura se, quando l'elenco si lancia, quel branch non porta
  più la sua `.gpg`**: cancellato dal remoto, o con la `.gpg` tolta da un commit successivo (il
  blocco del rientro spinto da un membro, un `git revert` della concessione). Lì serve che l'owner
  lo sappia per un'altra strada, per esempio da chi ha concesso, e la guida lo dice;
- per passare agli altri branch locali a clone bloccato, `clone-update.md` dava `git-crypt lock &&
  git switch <branch>`: su un clone già bloccato, che dopo un `FERMO` della catena è lo stato
  normale, `git-crypt lock` esce 1 con `Error: this repository is already locked.` e lo switch non
  parte. Adesso il `lock` ha la stessa guardia della catena, e su un clone sbloccato e non pulito
  si ferma come prima.

**Se sei l'owner e hai già ruotato la chiave di default**: la guida di prima non ti chiedeva di
avvisare le persone a cui la concedeva un branch che hai chiuso prima di ruotare. Se la chiave la
devono avere e non le hai avvisate, manda loro adesso il secondo messaggio, con lo sha come agli altri, e non l'annuncio: chiede di
spingere il lavoro rimasto nel clone, che a rotazione fatta resterebbe sul remoto cifrato con la
chiave vecchia. Chiedi loro invece di **non spingere** i file della chiave di default che hanno
committato da quel clone prima del suo rientro: sono cifrati con la chiave vecchia e li legge chi è
uscito, anche su un branch già spinto, che non si mergia. Chiedi anche di non concedere la chiave di
default da quel clone prima del suo rientro, né spingere una concessione già committata lì: quella
consegnerebbe la chiave vecchia. Rifai loro la concessione da un clone
rientrato (sezione «Concedere»): finché non c'è, il loro rientro non arriva a sbloccare la chiave di
default, perché l'`unlock` della catena esce con `no GPG secret key`, o esce 0 con le sole named key
a chi ne ha una. Con la concessione rifatta, il loro rientro riesce anche a rotazione fatta da
tempo, ma si ferma, come quello di chiunque, su ogni branch che porta file della chiave di default
cambiati o aggiunti con la chiave vecchia, cioè prima della rotazione o dopo da un clone non ancora
rientrato, e non arrivati su `main` prima della rotazione, in conflitto su un file
cambiato e con `tampered` su uno aggiunto, anche dopo che hai rifatto la concessione: per quel caso
la guida non ha un rimedio misurato. Le loro `.gpg`, che hanno per nome l'impronta della chiave, le
trovi rilanciando adesso l'elenco dei branch del passo 4 di «Revocare», e di chi siano lo dice la
riga della tabella dei key holder, dove c'è, o chi ha fatto la concessione. Anche a rotazione fatta
l'elenco stampa la `.gpg` dei
branch del remoto che concedono **ancora** la chiave di default, mentre quello che hai lanciato
prima di ruotare con una guida più vecchia della voce «prima di ruotare la chiave di default, anche
i branch che la concedono» le `.gpg` non le stampava. Non compare un branch già cancellato dal
remoto, né uno da cui un commit successivo ha tolto la `.gpg` (un membro che, rientrando, ha fatto
il blocco e l'ha spinto, o un `git revert` della concessione): lì te lo può dire solo chi ha fatto
la concessione. Non compare nemmeno un branch entrato in `main` con
un merge vero: lì la `.gpg` sta su `main`, e vale quello che la guida dice per una concessione
mergiata prima o dopo la rotazione. Sull'istanza si ricopia `clone-update.md`; su un clone di un membro
non c'è altro da rifare: il passaggio nuovo fra branch vale dal prossimo rientro.

## 2026-12-03 (duecentoventiquattresimo giro: tre strade per cui la chiave vecchia arrivava ancora a qualcuno dopo una rotazione)
### Dopo una rotazione della chiave di default, il rientro si ferma se dopo il merge le `.gpg` del branch sono diverse da quelle di `main`, e l'owner controlla le `.gpg` quando la rotazione è su `main`

**ISTANZE.** Cambia `clone-update.md` (passo 1, una frase sulla catena; passo 7, sezione «Dopo
una rotazione della chiave di default»: la catena di rientro e il testo che la spiega, il blocco
per un branch che porta una concessione, due frasi dell'annuncio e una della diagnosi delle
fermate; footer alzato), e nella guida del kit `docs/encryption.md` («Revocare», passo 4) e
`docs/onboarding-owner.md` (offboarding, passo 4).

Che cosa poteva andare storto, sempre la stessa cosa: una persona riceveva la chiave di default di
**prima** della rotazione, quella che ha anche chi è uscito, e quello che cifra da lì lo legge chi è
uscito. Per tre strade:

- una concessione mergiata sul remoto mentre l'owner ruotava da un clone che non l'aveva ancora
  tirata: il push della rotazione veniva respinto, il `pull` che lo integra portava su `main` la
  `.gpg` della persona nuova, cifrata con la chiave vecchia, senza conflitti, e il controllo della
  ricifratura passava, perché guarda i file cifrati e non le `.gpg`;
- chi aveva sbloccato dal branch di una concessione poi chiusa, rientrando su quel branch con la
  catena, teneva la propria `.gpg` vecchia, e l'`unlock` installava la chiave vecchia: con un file
  cifrato usciva `tampered`, senza nessuno usciva 0 senza segni;
- il conflitto sulla `.gpg` di una concessione al rientro (concessione rifatta su `main`, o branch
  mergiato prima della rotazione con uno squash o un rebase e tenuto in locale), risolto col gesto
  abituale, `git add` e commit, teneva la `.gpg` del branch, cioè la vecchia; il branch rispinto e
  mergiato la scriveva su `main` sopra quella buona.

- **La catena di rientro** (`clone-update.md`, passo 7) dopo il merge confronta le `.gpg` della
  chiave di default del branch con quelle del `main` del remoto, e se differiscono si ferma
  **prima dell'`unlock`**, con `FERMO: chiavi della chiave di default diverse dal main del remoto:`
  e l'elenco. Su `main` e su un branch che non le tocca non cambia niente. Si ferma anche su una
  concessione buona, rifatta dopo il rientro da un altro clone e non ancora su `main`, perché una
  `.gpg` non dice con quale chiave è stata scritta: il blocco la toglie, e la si rifà dal clone su
  cui la catena si è fermata, dopo il suo rientro. Il conflitto su una `.gpg` non si risolve con `git add`: `git merge
  --abort`. Dopo il gesto per il settings locale, che la catena chiede quando si ferma sul primo
  controllo, si rifà la catena e non un `git-crypt unlock` da solo, che salterebbe il confronto.
- **Il blocco per un branch che porta una concessione** non toglie più la sola `.gpg` con `git rm`:
  porta tutte le `.gpg` della chiave di default del branch a come sono sul `main` del remoto, con
  `git restore`, e il resto del branch resta. Vale per ogni clone che tiene il branch, compreso
  quello della persona a cui concedeva, per un branch chiuso e per uno mergiato con uno squash o un
  rebase, e anche per un branch che toglie la `.gpg` di un key holder riaggiunto. Il `git rm` di
  prima, su un branch mergiato con un merge vero e tenuto in locale, faceva andare in conflitto
  (modify/delete) il merge della catena; questo no. Non chiede più l'impronta della chiave.
- **Il controllo delle `.gpg` a rotazione arrivata su `main`** (`docs/encryption.md`, «Revocare»,
  passo 4): subito dopo il commit di `--renormalize` si annota il suo sha in `RICIFRATURA`, e quando
  la rotazione è su `main`, col push o col merge di un branch, prima di concedere a chiunque, un
  blocco confronta le `.gpg` della chiave di default del `main` del remoto con quelle che la
  rotazione ha scritto. Una riga `A` o `M` è una concessione con la chiave vecchia, e si ripara come
  una concessione mergiata dopo la rotazione, con l'elenco preso dopo il `pull` del riparo e ogni
  `pull` nella forma `git pull --no-rebase --ff --no-edit origin main`; il secondo messaggio agli
  altri key holder va dopo questo controllo e l'eventuale riparo.
- **Che cosa non cambia**: il confronto lo fa la catena, quindi vede solo i branch che passano da
  lei. Un conflitto risolto a mano e un `unlock` lanciato da solo lo saltano, e il branch spinto da
  lì riporta la chiave vecchia su `main`. Il controllo dell'owner guarda `main` nel momento in cui
  lo lancia: un branch con la chiave vecchia mergiato dopo non lo vede, e lì vale il riparo nel
  dubbio, che la guida descriveva già. Per la stessa ragione la catena non si ferma su un branch la
  cui concessione l'owner ha mergiato su `main` dopo la rotazione: il branch e `main` hanno la stessa
  `.gpg` vecchia, e quella la ripara l'owner. Nella finestra dell'annuncio, prima che la rotazione
  sia su `main`, la catena si ferma anche su un branch la cui concessione l'owner non ha ancora
  mergiato o chiuso: lì il blocco non si fa, perché spinto toglierebbe la concessione dall'elenco
  dell'owner, e il branch resta bloccato fino al secondo messaggio.

**Se hai già fatto un rientro** dopo una rotazione da un branch che portava una concessione fatta
prima, o hai risolto un conflitto su una `.gpg` con `git add`, e quel branch non è ancora su `main`:
su quel branch, `git fetch origin '+refs/heads/main:refs/remotes/origin/main' && git diff --name-only
origin/main HEAD -- ':/.git-crypt/keys/default/'` non deve stampare niente. Se stampa qualcosa, il
blocco e la catena del passo 7, e una concessione buona che il blocco ha tolto si rifà da quel clone
rientrato. **Se il branch è già stato mergiato su `main`, o non sai se lo è,
quel confronto non vede niente**, perché `main` ha la stessa `.gpg` vecchia: lo dici all'owner, e
per la persona di quella `.gpg` vale il riparo di una concessione mergiata dopo la rotazione. Se
da un clone che aveva la chiave vecchia hai committato file cifrati con la chiave di default, dillo
all'owner: quelli li legge chi è uscito, e la guida per quel caso non ha un rimedio misurato.

## 2026-12-03 (duecentoventitreesimo giro: prima di ruotare la chiave di default, anche i branch che la concedono)
### Prima di ruotare la chiave di default, l'elenco mostra anche i branch che la concedono, e la guida dice che cosa farne

**ISTANZE.** Cambia `clone-update.md` (passo 7, sezione «Dopo una rotazione della chiave di
default», l'annuncio; footer alzato), e nella guida del kit `docs/encryption.md` («Concedere» e
«Revocare», passo 4) e `docs/onboarding-owner.md` (offboarding, passo 4).

Che cosa poteva andare storto: un key holder concede la chiave di default a una persona nuova su un
branch, con `git-crypt add-gpg-user -n`, come la guida raccomanda. Il file che quel comando aggiunge
sotto `.git-crypt/keys/default/` è la chiave che il clone ha in quel momento, cifrata per la persona
nuova. Se intanto l'owner ruota la chiave e quel branch si mergia dopo, la persona nuova riceve la
chiave **vecchia**, quella che ha anche chi è uscito, e quello che cifra da lì lo legge chi è
uscito. Dove la chiave di default cifra già almeno un file, il suo `git-crypt unlock` esce con
`encrypted file has been tampered with!` e lascia l'albero a metà; dove non ne cifra ancora
nessuno, esce 0 e non dà nessun segno. L'elenco dei branch che l'owner lancia prima di ruotare non lo mostrava, perché quel file
non è sotto un pattern cifrato.

- **L'elenco dei branch** (`docs/encryption.md`, «Revocare», passo 4) mostra adesso anche i branch
  che cambiano un file sotto `.git-crypt/keys/default/`, con quel file: quelli che concedono la
  chiave di default e quelli che tolgono una `.gpg`. Non mostra quelli che concedono una chiave con
  un nome, che la rotazione non tocca, salvo la prima concessione GPG di un repo, che aggiunge
  anche `.git-crypt/.gitattributes` e compare con quel file. Un branch che concede si mergia prima di ruotare, e la
  persona diventa un key holder come gli altri (si riaggiunge con loro e riceve i due messaggi),
  oppure si chiude, e la concessione si rifà dopo la rotazione da un clone rientrato: misurati
  tutti e due, un clone nuovo della persona sblocca con la chiave nuova. Chiuso vuol dire anche
  tolto dal branch nel clone di chi l'ha aperto: portato avanti col rientro, il branch tiene la
  chiave vecchia, e rispinto e mergiato la consegna di nuovo.
- **L'annuncio** (`clone-update.md`) chiede anche di spingere o scartare un commit non spinto che
  concede la chiave di default, e da lì di non concederla da un clone finché quel clone non è
  rientrato: da un clone non ancora rientrato la concessione consegna di nuovo la chiave vecchia.
  Il rientro dei branch locali (passo 7) dice che da un branch che porta una concessione chiusa
  dall'owner si toglie, a clone bloccato e **prima della catena**, la sola `.gpg` di quella
  concessione, con `git rm` e un commit: il resto del branch resta, e il branch porta poi la
  `.gpg` di `main`. Nell'ordine inverso, con la concessione già rifatta su `main`, il merge della
  catena va in conflitto su quella `.gpg`.
- **Che cosa non cambia**: l'elenco e l'annuncio non impediscono niente da soli. Un branch che
  concede spinto dopo l'elenco, o una concessione fatta da un clone non rientrato da chi l'annuncio
  non l'ha letto o non lo segue, consegna ancora la chiave vecchia; il riparo è quello qui sotto.

**Se hai già ruotato** e dopo hai mergiato un branch che concedeva la chiave di default aperto
prima, quella persona ha la chiave vecchia. Spesso non si sa con certezza: la storia di `main` lo
mostra con un merge vero e non dopo uno squash o un rebase, e il suo `unlock` uscito `tampered` lo
dice solo dove la chiave di default cifra almeno un file. Nel dubbio si ripara, perché su una
concessione già buona il riparo non cambia niente (misurato: il clone che la persona aveva fa
`pull`, legge e tiene la stessa chiave). Il riparo misurato, che adesso sta anche nella guida: dal
clone che ha ruotato, `git rm` della sua `.gpg` sotto `.git-crypt/keys/default/0/`, un commit, e
`git-crypt add-gpg-user` di nuovo; da lì un clone nuovo della persona sblocca con la chiave nuova,
e quello su cui aveva sbloccato prima, nel dubbio, non lo usa più. Il `git rm` non si salta: senza, la
concessione esce 0 e non cambia niente. Un file cifrato che quella persona ha committato con la
chiave vecchia lo legge chi è uscito, e la chiave nuova no: il merge si ferma con `tampered`, ed è
il caso per cui la guida non ha un rimedio misurato.

## 2026-12-02 (duecentoventesimo giro: i rilievi dello sweep sul giro precedente)
### Il gate rifiuta `--branch HEAD`, e senza `--branch` nomina tutti i candidati la cui punta spinta, confermata dal remote, contiene HEAD

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia il comportamento di
`scripts/review-gate`, che si aggiorna col kit.

- **`--branch HEAD` stampava un rimedio che, eseguito, toglieva dal clone il ref del branch di default del
  remote.** In un clone `refs/remotes/origin/HEAD` è di solito un riferimento simbolico a quel ref
  (`origin/main`, o il nome che il branch di default ha sul remote): il gate lo prendeva per il ref
  rimasto di un branch `HEAD` cancellato sul remote, si fermava e proponeva `git update-ref -d
  refs/remotes/origin/HEAD`, che cancella il ref a cui punta. Adesso `HEAD` si rifiuta come nome di branch,
  come fa git, con uscita 2 e senza nessun rimedio da eseguire; e il rimedio del ref rimasto, dove resta, è
  `git update-ref --no-deref -d refs/remotes/origin/<branch>`, che su un riferimento simbolico toglie lui e
  non il ref a cui punta.
- **Cosa fare:** se hai eseguito quel rimedio, `git symbolic-ref refs/remotes/origin/HEAD` nomina il ref che
  ha tolto, per esempio `refs/remotes/origin/main`. `git fetch origin` lo riporta se il refspec del clone
  prende quel branch; altrimenti lo riporta `git fetch origin refs/heads/<branch>:refs/remotes/origin/<branch>`,
  col nome del branch al posto di `<branch>`.
- **Senza `--branch`, con HEAD dentro la punta spinta di più branch, il messaggio ne proponeva uno solo**: il
  primo in ordine alfabetico, che poteva portare commit oltre HEAD, tacendo quello la cui punta è HEAD. I
  candidati sono i branch `u/**` e `agent/**` che la ricerca trova nei ref di questo clone.
  Adesso nomina tutti i candidati la cui punta il remote conferma, con un `review-gate --branch <branch>` ciascuno, e
  la scelta resta a chi lancia. Un branch la cui punta spinta questo clone non riesce a portare non è fra
  quelli: se un altro è confermato, il messaggio propone quello, come prima.

## 2026-12-02 (duecentodiciannovesimo giro: i rilievi lasciati sotto il gate del giro precedente)
### Il gate chiede al remote anche dopo un fetch fallito, e senza branch locale, se il remote risponde, non rivede più un branch cancellato

**ISTANZE.** Cambia il comportamento di `scripts/review-gate`, che si aggiorna col kit, e il blocco
normativo «Quando il gate ha finito» in `.claude/rules/review-gate.md` dell'umbrella, dove una frase
cambia e una è nuova: `template-check` le segnala, e si riportano come sono nel template.

- **Un fetch fallito non salta più la domanda al remote.** Il gate chiedeva la punta del branch in
  review solo dopo un fetch riuscito; un fetch che fallisce per una ragione di questo clone (un ref
  di tracciamento rimasto, `u/<nome>`, che va in conflitto col nome nuovo `u/<nome>/<slug>`) aggiorna
  gli altri ref ma non crea quello del nome nuovo, e un branch locale indietro con quel nome usciva
  `PASS` mentre il remote rispondeva. Adesso il gate lo chiede comunque, e si ferma sul confronto. La riga
  `-- fetch da origin non riuscito` ha un testo nuovo, che lo dice. Se il remote ha una punta che
  qui non arriva nemmeno col fetch di quel solo branch, il gate si ferma con uscita 2 e stampa il
  fetch da rilanciare per leggere l'errore di git: senza quel commit non può verificare che la
  versione che rivedrebbe lo contenga. La
  riga `-- non so che cosa ha origin` esce ora solo quando il remote non risponde a `ls-remote`.
- **Senza branch locale, un branch cancellato sul remote non si rivede e non si mergia più, quando
  il remote risponde.** Il fetch del gate non fa `--prune`, e il ref rimasto veniva rivisto e, con
  `--merge`, portato in `main`, mentre il testo diceva che il gate si fermava. Adesso si ferma con
  uscita 2 e stampa `git update-ref -d refs/remotes/origin/<branch>`, che toglie il ref rimasto
  anche dove `git remote prune origin` non arriva, o come mettere quel commit su un branch suo per
  rivederlo apposta. Se il remote non risponde a `ls-remote` il gate non può sapere che il branch è
  stato cancellato, e rivede `origin/<branch>` dell'ultimo fetch, come dice l'intestazione.
- **Senza branch locale e senza `origin/<branch>` dopo i fetch del gate** (un clone
  `--single-branch` o `--depth`, il cui refspec non lo prende, o un fetch fallito che non l'ha
  creato), se il remote il branch ce l'ha il gate stampa come creare il branch locale sulla punta
  spinta, invece di uscire «branch non trovato» senza rimedio. Se l'oggetto qui mancava, il fetch
  di quel solo branch crea anche `origin/<branch>` quando il refspec prende il branch e git riesce a
  scrivere quel ref (glielo impedisce, per esempio, un conflitto di nomi fra ref), e allora il gate rivede la punta. Il rimedio, qui e quando `origin/<branch>` resta vecchio, è ora `git branch <branch>
  <sha>`: lo sha il gate l'ha già portato nel clone, mentre il fetch mirato stampato prima poteva
  fallire dove era fallito quello del gate (un conflitto di nomi fra ref fa fallire anche quello).
  Con il fetch di tutto il remote fallito, il messaggio nomina le due cause possibili, il fetch e il
  refspec, che da lì non si distinguono. Se un
  branch locale ha un nome in conflitto (`u/<nome>` per `u/<nome>/<slug>`), il gate li elenca e
  stampa prima come rinominarli, col nome nuovo lasciato a chi lancia.
- **Senza `--branch`, HEAD staccato sulla punta spinta di un branch `u/**` o `agent/**` che il suo
  locale non contiene** (`git checkout origin/<branch>` per guardare il lavoro di un collega; un branch
  con un altro nome la ricerca senza `--branch` non lo guarda, e lì resta il messaggio generico): il
  messaggio diceva quei commit «fuori» dal
  branch che nominava alla riga sotto, e proponeva di copiarli su un branch nuovo. Adesso, quando il
  remote conferma quella punta, dice che HEAD ci sta dentro e propone `review-gate --branch
  <branch>` (da un branch con un nome, anche `--branch` su quello). Se la punta che il remote dà in
  questo clone non c'è (il fetch è fallito, e il branch è avanzato o riscritto da un altro clone), il gate la
  porta con un fetch dei soli branch le cui punte mancano, uno per tutti, e verifica HEAD su quella, anche quando `origin/<branch>` qui è
  rimasto indietro; se non arriva nemmeno così e HEAD sta dentro `origin/<branch>` dell'ultimo fetch,
  dice che non sa se ci sta ancora, e propone lo stesso `--branch`, dove il gate si ferma finché la
  punta non arriva; un altro candidato confermato in pieno vince su questo. Se il remote non risponde,
  non ha più il branch, ha una punta, arrivata nel clone, che non contiene HEAD, o una punta che non
  arriva con HEAD fuori da `origin/<branch>`, resta il messaggio di prima.
- **La voce del giro precedente diceva cose più larghe del gate, ed è corretta qui sotto**: il
  titolo («diverso da quello spinto»: un branch locale avanti è diverso e si rivede; il criterio è
  che contenga quello spinto), il clone shallow (si ferma per la storia troncata solo quando non trova
  una base comune), e il remote che non risponde (il gate si ferma solo per ciò che il ref
  dell'ultimo fetch porta: un locale indietro rispetto al remote ma non rispetto a quel ref, o quando
  quel ref manca, si rivede senza fermarsi). Lo stesso limite è stato aggiunto alla frase dell'umbrella,
  insieme a quello del remote letto all'URL da cui il clone legge, che esclude un `pushurl` diverso
  (un flusso a fork).

## 2026-12-02 (duecentodiciottesimo giro: il branch locale rimasto indietro rispetto a quello spinto)
### Il gate non rivede più un branch locale che non contiene quello spinto, se il remote risponde, e dice quale commit rivede

**ISTANZE.** Cambia il comportamento di `scripts/review-gate`, che si aggiorna col kit, e due testi
dell'umbrella dentro blocchi normativi: una frase del blocco «Quando il gate ha finito» in
`.claude/rules/review-gate.md`, e il filtro dell'output del gate in `.claude/skills/org-block/SKILL.md`.
`template-check` li segnala, e si riportano come sono nel template.

- **Il gate adesso si ferma con uscita 2, prima della review, quando il branch locale non è la
  versione spinta**: indietro, divergente, o riscritto in locale e non ancora spinto. Prima rivedeva
  il branch locale anche quando era più vecchio della punta spinta, ed usciva come un caso pulito:
  si poteva leggere un `PASS` e mergiare una correzione spinta dopo, che nessuno aveva rivisto, o
  pagare un giro che ripeteva un `FAIL` già corretto. Il caso tipico: un clone su cui il branch è
  aperto, riusato dopo aver corretto e spinto da un altro clone. Un branch locale avanti, cioè lavoro
  committato e non ancora spinto, si rivede come prima.
- **Il messaggio stampa il rimedio del caso**, da eseguire dentro il repo in review, poi si rilancia
  il gate: indietro, `git switch <branch> && git merge --ff-only refs/remotes/origin/<branch>`; divergente, che
  comprende un amend o un rebase non ancora spinti, il comando che mostra che cosa il remote ha in
  più (`git log --oneline refs/heads/<branch>..refs/remotes/origin/<branch>`) e tre rimedi con la loro
  condizione: versioni tue sostituite (`git push --force-with-lease=refs/heads/<branch>:<sha>
  origin refs/heads/<branch>:refs/heads/<branch>`, che sovrascrive solo se il remote ha ancora
  quello sha), commit nuovi sul remote (`rebase`), branch riscritto da altri
  (`reset --keep`). Il push forzato non è mai il solo rimedio: la causa la sa chi lavora, non il gate.
  Su un clone shallow dove la storia troncata non trova una base comune fra le due punte,
  `git fetch --unshallow origin` (con la base visibile il gate dice «divergenti»). Nei rimedi la punta spinta è
  `refs/remotes/origin/<branch>` se quel ref la porta, altrimenti il suo sha, e il branch
  `refs/heads/<branch>`: ogni revisione per intero, perché con un tag dello stesso nome la forma
  corta fa fallire il push e fa prendere il tag a `log`, `fetch`, `rebase` e `reset`.
- **Il branch spinto il gate lo chiede al remote** (all'URL da cui il clone legge, quando risponde),
  non al solo ref di tracciamento: un clone
  `--single-branch` o `--depth` non aggiornava quel ref, e un branch cancellato sul remote lo lasciava
  dov'era. Il gate non crea ref fuori dal refspec del clone per farlo. Senza branch locale, se `origin/<branch>` in quel
  clone non è la punta del remote, si ferma e stampa come creare il branch locale sulla punta spinta.
- **Per rivedere apposta un commit più vecchio** lo si mette su un branch suo,
  `git branch <nome> <sha>`, e si passa quello con `--branch`.
- **Sotto l'intestazione c'è una riga nuova**, `-- commit rivisto: <sha> (…)`, con lo sha per intero,
  il ref da cui è stato letto e come sta rispetto al branch spinto: uguale, avanti, assente dal
  remote, o senza un remote `origin`. Se il remote non risponde, una riga prima dell'intestazione lo
  dice, anche quando poi il gate si ferma: il confronto è allora con il ref di tracciamento com'è nel
  clone, e il
  gate si ferma solo per ciò che quel ref porta, quindi un branch locale indietro rispetto al remote
  ma non rispetto a quel ref, o quando quel ref manca, si rivede senza fermarsi.
- **Il filtro dell'output del gate della skill di blocco dell'umbrella** prende anche queste righe:
  senza, sparivano, come la frase dell'umbrella che manda a leggere la prima. E la skill dice che
  un'uscita 2 senza verdetto si legge per intero: il filtro ne prende la sola riga della causa, e il
  rimedio sta nelle righe rientrate sotto.
- **Senza `--branch` la ricerca guarda anche la punta di `origin/<branch>`**: un branch locale fermo
  su `main`, con il lavoro tutto sul remote, faceva rispondere «nessun branch avanti» (uscita 4,
  quella di un repo senza lavoro); adesso è un candidato, e il gate si ferma sul confronto qui sopra.
  La ricerca legge i ref di tracciamento e non chiede al remote: in un clone il cui refspec non crea
  `origin/<branch>` (`--single-branch`, `--depth`) quel lavoro non lo vede, e il branch si nomina con
  `--branch`.
- Il confronto è col remote `origin` e un branch dello stesso nome: un upstream con un altro nome o su
  un altro remote non lo guarda, e nemmeno un `pushurl` di `origin` diverso dall'URL di fetch (un
  flusso a fork): lì confronta col repository da cui legge. E vale all'avvio: un push sul branch mentre la review gira non lo vede.

## 2026-12-01 (duecentodiciassettesimo giro: il repo sbloccato a cui si arriva da un link simbolico)
### Il gate cerca la chiave anche dietro link simbolici che gli sfuggivano

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia il comportamento di
`scripts/review-gate`, che si aggiorna col kit. Riguarda soprattutto chi lancia il gate su una cartella in
cui un link simbolico porta a un altro repo.

- **Il gate adesso si ferma con uscita 2 in stati in cui partiva, e il reviewer poteva leggere la chiave.**
  Il primo: un link in cima alla cartella in review o a un altro worktree del clone, con un nome che comincia per
  punto, che porta alla cartella di lavoro di un repo sbloccato. Il secondo: un path verso una directory git, o
  verso il working tree principale, risale con `..` dopo un link, e senza seguire il link porta a un'altra
  directory che esiste. Per esempio: un link in cima verso il submodule `dati` di un altro repo, con il modulo omonimo che `git rm` di un
  submodule lascia nella directory git del repo in review; un clone annidato il cui `.git` è un link alla
  directory di un worktree di un altro repo, con la chiave nel working tree principale di quel repo; una directory
  git separata con un `core.worktree` scritto così, vista da un worktree collegato.
- **Dietro un link nascosto valgono anche i rifiuti sui permessi** che `docs/gate.md` descrive: per esempio,
  un `.git` che non si apre ferma il gate anche se lì non c'è nessuna chiave.
- **Cosa fare:** quello che il gate stampa, dalla cartella di lavoro del repo, del worktree o del submodule
  che ha la chiave, che può non essere quella a cui porta il link. Oppure, se un link in cima non serve, toglierlo.
- **Una riga dell'output nominava un worktree che non esiste.** Di un clone annidato il cui `.git` porta
  alla directory di un worktree di un altro repo, con un link o con un `gitdir:` che ha la barra in coda:
  adesso ne dice il nome vero.
- **Che cosa resta fuori, ed è scritto per intero in `docs/gate.md`.** Un link più in basso che non sia un
  `.git`, e un link in cima che non porta alla cartella di lavoro di un repo, col suo `.git`. La frase di prima
  non lo diceva.

## 2026-12-01 (duecentosedicesimo giro: il gate non parte da un clone che decifra i file cifrati)
### Il gate non parte da un clone sbloccato con git-crypt

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia il comportamento di
`scripts/review-gate`, che si aggiorna col kit. Riguarda chi lancia il gate su un repo che usa
git-crypt.

- **Su un clone sbloccato il gate adesso si ferma con uscita 2, prima della review.** Il reviewer
  legge i file del working tree con i propri strumenti, e con `codex` con una shell: escludere i
  file cifrati dal diff non gli impediva di aprirli dal disco, e su un clone sbloccato li trovava in
  chiaro. Il divieto scritto nel prompt era una richiesta. È successo: un reviewer ha stampato un
  file cifrato con una named key, e quel testo è uscito verso il provider. Il gate si ferma se trova
  una chiave git-crypt nella directory git del clone, worktree e submodule compresi, o in un clone
  annidato dentro la cartella in review o dentro un altro worktree del clone (un function repo sotto l'umbrella, un tier sotto la radice
  di una kb personale); oppure un file dichiarato cifrato, che git conserva cifrato e che sul
  disco è in chiaro, nel clone o in un suo worktree. Non c'è una variabile che lo salti.
- **Cosa fare:** bloccare, lanciare il gate, sbloccare.

  ```sh
  # prima, col branch aperto nel clone sbloccato
  python3 <kit>/scripts/refs-audit <repo>
  python3 <kit>/scripts/frontmatter-audit <repo>

  git-crypt lock -a         # dalla cartella di lavoro di ciascun repo, worktree o submodule nominato
  <kit>/scripts/review-gate --branch <branch> <repo>
  git-crypt unlock          # con GPG; con chiavi esportate: git-crypt unlock <file> ...
  ```

- **I due controlli si lanciano prima di bloccare, e non sono un di più.** Il gate li esegue da sé,
  ma da un clone bloccato le pagine cifrate sono blob: `refs-audit` e `frontmatter-audit` di norma
  le contano fra i file che non hanno letto, e un link rotto o un campo fuori regola in una di quelle al gate
  non risulta più. E una voce di `.refs-allow` o di `.refs-ignore` che serve solo a una pagina cifrata
  esce `INUTILE`: da bloccato non si toglie.
- `lock -a` vuole il working tree pulito, come il gate. Con più working tree dello stesso repo
  sbloccati, `git status` in ciascuno prima del primo `lock -a` e di nuovo prima del primo `unlock`.
  Se `lock -a` dice «not clean» per un file cifrato che non hai toccato, `git checkout -- <file>`,
  **mai** `git stash` o un commit: lo metterebbero in chiaro in git. Il perché, e il caso della chiave
  tolta senza `lock`, stanno in `docs/gate.md`.
- **Si ferma anche dove i permessi non lo lasciano guardare** e il reviewer potrebbe aprire lo
  stesso: una cartella che si attraversa ma non si elenca (`x` senza `r`), una cartella chiusa dentro
  una directory git (l'`objects` del clone o del repo annidato a parte), un `.git` annidato che non si legge. Nomina il path, e il
  rimedio, se è tuo, è `chmod u+rX <path>`. `git-crypt` non lascia cartelle in quel modo; una così, nella cartella in
  review, va sistemata anche in un repo che non ha file cifrati.
- **Una riga nuova nell'output**, quando il repo dichiara file cifrati e il gate parte, che comincia
  per `-- confine dei cifrati:` e dice quanti sono.
- **Che cosa non copre.** Un reviewer che decifra da sé, se la GPG del nodo gli risponde. Il reviewer gira con i permessi di chi lancia il gate, quindi un altro
  clone sbloccato dello stesso nodo lo può leggere: il gate risponde della cartella in review, non
  del nodo. Di un repo annidato o di un submodule guarda le chiavi, non i file. L'elenco intero sta in
  `docs/gate.md`. E un file dichiarato
  cifrato ma committato in chiaro è in chiaro anche nella storia: non ferma il gate, e resta escluso
  dal diff.

## 2026-12-01 (duecentoquindicesimo giro: l'annuncio di una rotazione vale per ogni clone, stash compresi, e chi non è stato riaggiunto lo sa)
### Il rientro dopo una rotazione: ogni clone, gli stash, il job, e il membro che l'owner non ha riaggiunto

**ISTANZE.** Cambia di nuovo `clone-update.md` (passo 1, e passo 7, sezione «Dopo una rotazione
della chiave di default», footer alzato), e nella guida del kit `docs/encryption.md` («Revocare»,
passo 4) e `docs/onboarding-owner.md` (passo 4). Corregge il giro precedente, dello stesso giorno,
che resta valido nel resto.

- **L'annuncio vale per ognuno dei propri cloni di quel repo, su ogni nodo**, e il divieto di
  committare file della chiave di default dura, in ogni clone, fino al rientro di quel clone. Prima
  il testo parlava di «tuo clone» e di «tuo rientro» al singolare: chi era rientrato da un nodo
  poteva committare con la chiave vecchia da un altro, e al rientro quel branch si fermava, in
  conflitto su un file cambiato o con `tampered` su un file aggiunto. Per clone anche il passo 1,
  che si fa intorno alla catena fino alla verifica del rientro di quel clone, e la guida del kit
  sull'owner che ruota.
- **Fra il lavoro da spingere o scartare ci sono anche gli `stash`** (`git stash list`): uno stash
  su un file della chiave di default, anche fatto prima dell'annuncio, dopo la rotazione non si
  riapplica (`git stash pop` va in conflitto su un file cambiato e si ferma con `tampered` su un file
  aggiunto, e il contenuto si legge solo con la chiave vecchia).
- **Chi ha rifatto la catena dopo il secondo messaggio e non trova ancora la chiave di default**, se
  il suo ruolo la riceve e il clone sblocca con GPG, legge la causa dall'esito della catena. Uscita
  0 senza la chiave di default, che succede a chi ha anche una named key, o fermata sull'`unlock`
  con `Error: no GPG secret key available to unlock this repository.`: nessuna chiave privata che
  GPG trova su quel nodo è fra i key holder della chiave nuova, perché l'owner non l'ha riaggiunto o
  l'ha riaggiunto con una chiave che GPG lì non trova; rifarla così non cambia niente, e la verifica
  chiude `NON CONCLUSIVA` ogni volta. Chi trova fra le impronte della chiave nuova una sua chiave
  che GPG lì non vede la rende visibile e rifà la catena; altrimenti lo dice all'owner. Fermata
  prima dell'`unlock`, per esempio su un `fetch`: la causa la dice quel comando, e con `FERMO` o con
  un merge in conflitto su un file cifrato vale quello che la sezione dice per quel caso. Prima il
  testo, fuori dai due casi senza rimedio, mandava a rifare la catena qualunque fosse la causa.
- **Il rientro, e l'annuncio, riguardano i key holder della chiave di default**, anche nella guida
  dell'owner: chi ha solo una named key non rientra, perché la rotazione non tocca la sua chiave.
  Prima la guida dell'owner diceva «gli altri key holder», e l'owner poteva aspettare una risposta
  da chi la guida dei membri esonera.
- **Il clone di un job**: oltre a fermarlo fino al suo rientro, chi lo gestisce spinge o scarta il
  suo lavoro non spinto sui file della chiave di default prima che l'owner elenchi i branch.

## 2026-12-01 (duecentoquattordicesimo giro: il rientro dopo una rotazione scatta quando la rotazione è arrivata, non quando è annunciata)
### La verifica del rientro pretende il commit della rotazione, e chi non ha la chiave di default non la confonde con un no

**ISTANZE.** Cambia `clone-update.md` (passo 1 e passo 7, sezione «Dopo una rotazione della
chiave di default», footer alzato), che l'istanza ricopia dal template, e la procedura di uscita di
una persona nella guida del kit, `docs/encryption.md`, sezione «Revocare», passo 4.

- **Un rientro fatto fra l'annuncio e il push dell'owner passava la verifica.** La procedura dei
  membri scattava quando l'owner annunciava la rotazione, ma niente diceva come riconoscere che la
  rotazione era arrivata su `main`. Chi seguiva la catena in quella finestra riportava il `main` di
  prima e reinstallava la chiave vecchia, e la verifica chiudeva con zero file non decifrati, cioè
  come un rientro riuscito: la chiave vecchia quel `main` lo decifra tutto. Adesso l'owner comunica
  due volte. L'annuncio viene prima di ruotare; il secondo messaggio, dopo il push, porta lo sha del
  `main` del remoto da quando contiene la rotazione, letto da `origin/main` e non dal clone che ha
  ruotato, perché un merge con squash o con rebase riscrive il commit della ricifratura.
  Dall'annuncio, su quel repo, il passo 1 si fa a clone bloccato con la catena subito dopo, così un
  pull che arriva dopo la rotazione non si ferma a metà; ma il rientro è finito solo quando lo dice
  la verifica, che pretende quello sha nella variabile `ROTAZIONE`: se lo sha non indica un commit
  che il clone ha, o se il branch non lo contiene, l'ultima riga è `NON CONCLUSIVA`, e la catena si
  rifà quando la rotazione è sul remoto.
  **Prima di lanciare la verifica** si imposta `ROTAZIONE=<sha>`: senza, la verifica chiude sempre
  `NON CONCLUSIVA`.
- **All'annuncio un membro spinge, o scarta, il lavoro sui file della chiave di default che sta
  solo nel suo clone**, commit non spinti su qualunque branch e modifiche non committate (uno
  `stash` fatto con la chiave vecchia dopo la rotazione non si riapplica: `git stash pop` va in
  conflitto), lo dice all'owner, e da lì fino al proprio rientro non committa quei file, su nessun
  branch. Nella guida dei membri non c'era niente; la guida dell'owner diceva che nessuno spinge
  commit sui file cifrati finché gli altri non sono rientrati, e adesso dice, come quella dei
  membri, che per gli altri key holder il limite è il proprio rientro: un file cifrato cambiato e
  spinto con la chiave nuova da chi è già rientrato non ferma né il rientro di chi viene dopo né il
  controllo della rotazione. L'annuncio dell'owner chiede le tre cose, l'elenco dei branch si lancia
  quando gli altri hanno risposto, e un job che committa da solo, che l'annuncio non lo legge, si
  ferma fino al suo rientro. Un commit su quei file fatto dopo che l'owner ha elencato i branch da
  chiudere non compare nell'elenco, e al rientro quel branch si ferma senza un rimedio misurato: in
  conflitto su un file cambiato, con l'`unlock` che esce `tampered` su un file aggiunto.
- **Su un clone che non ha la chiave di default** la verifica elencava tutti i file della chiave di
  default come non decifrabili: su un clone con le sole named key era un no che rifare la catena
  non risolve. Adesso chiude `NON
  CONCLUSIVA: questo clone non ha la chiave di default`, e la sezione dice che il rientro riguarda
  chi per il proprio ruolo riceve la chiave di default, come dice `access-matrix.md`, e non chi la
  trova nel clone, perché dopo il `lock` del passo 1 non la trova nessuno: chi ha solo named key
  aggiorna il clone col passo 1, come sempre, senza `lock`.

## 2026-12-01 (duecentotredicesimo giro: `refs-audit` decodifica il percent-encoding nei link markdown)
### Un link col nome codificato non esce più rotto quando il file c'è

**ISTANZE (manuale)**, e non c'è nessun file da copiare: `refs-audit` si aggiorna col kit. A
cambiare è l'**output dello strumento**, ed è per quello che la voce è marcata.

**Che cosa si rompeva.** `refs-audit` confrontava la destinazione di un link markdown col nome del
file così com'era scritta. Ma la destinazione di un link è un URL, e in un URL `%28` e `%29`
valgono `(` e `)`: un link con destinazione `a%282%29.png` porta al file `a(2).png`. Lo strumento lo segnalava
come `ERRORE ... link non risolvibile` anche col file accanto al documento, e l'unico modo di
farlo tacere era dichiararlo in `.refs-allow`, cioè affermare che il riferimento esce dal
perimetro, che è falso. Capitava a chi genera i link con uno strumento che codifica i nomi per
intero, per esempio `urllib.parse.quote(nome, safe="")`.

**Che cosa cambia.** La destinazione di un link markdown si decodifica prima del confronto, e
solo lei: la cartella del documento che contiene il link è un nome di file e resta com'è. Quindi
`a%282%29.png` e `%C3%A8.png` (cioè `è.png`) si risolvono se il file c'è, e una barra scritta
`%2F` vale come barra nel nome che si cerca, relativo al documento: anche in testa al link non lo
rende assoluto, e assoluto è solo un link scritto con la `/` in testa. Sui punti, tre regole. Un
`..` scritto consuma per intero il segmento che lo precede, anche se contiene un `%2F`, perché la
decodifica viene dopo, come per un browser, che non legge `%2F` come separatore: il segmento è
uno solo anche quando nella ricerca vale due cartelle, e `x%2Fy/../file.md` porta a `file.md`, o
nessuna, e `sub/%2F/../file.md` porta al `file.md` dentro `sub`. Un segmento vuoto scritto, come
in un link che comincia con `sub//..`, invece non conta, e lì lo strumento si discosta da un
browser come prima dell'aggiornamento: il `..` consuma `sub`, mentre un browser consuma il
segmento vuoto e resta dentro `sub`. Un `%2e` vale `.`, come per un
browser: `%2e/file.md` e `sub/%2e/../file.md` portano tutti e due a `file.md`. Un `..` che compare
solo decodificando invece non risale mai di cartella, ed è una scelta dello strumento, più prudente
di un browser, in due forme. Un segmento che decodificato è `..`, come `%2e%2e` o `.%2e`, un
browser lo segue, e qui il link esce rotto anche se dopo viene un `..` scritto:
`sub/%2e%2e/../file.md` esce rotto, dove un browser salirebbe due volte. Un `..` che sta accanto
a una barra codificata, prima o dopo, come in `a%2F../file.md` o in `sub/..%2Ffile.md`, per un
browser fa parte di un nome: qui da solo fa uscire il link rotto, e un `..` scritto che consuma quel segmento lo toglie insieme al nome, come
farebbe un browser (`x%2F../../file.md` porta a `file.md`). Un byte
che non è UTF-8, come `%FF`, trova il file il cui nome è quel byte. Un `%` che non è
seguito da due cifre esadecimali resta un `%`, quindi `100%.png` continua a trovare `100%.png`. La
riga d'errore stampa il link come è scritto nel documento, non decodificato, e una voce di
`.refs-allow` si confronta con quella forma, che è quella che si copia dalla riga. I path fra backtick
non cambiano: sono testo, non URL.

**Tre cose possono comparire dopo l'aggiornamento, e nessuna si risolve dichiarando.**

- **Una riga `INUTILE` in `.refs-allow`.** Se avevi fatto tacere un link codificato
  dichiarandolo, adesso quel link si risolve e la voce non copre più niente: `refs-audit` la
  segnala come `INUTILE`. Si toglie la voce.
- **Un errore su un link verso un nome che contiene davvero un `%`** seguito da due cifre
  esadecimali, di un file o di una cartella. Un link con destinazione `a%41.png` verso il file
  `a%41.png` prima si risolveva e adesso esce rotto, perché come URL `%41` vale `A`; lo stesso
  per un link `d%20x/f.md` verso la cartella `d%20x/`. Il link giusto scrive il `%` come `%25`:
  `a%2541.png`, `d%2520x/f.md`, che adesso si risolvono. Si corregge il link.
- **Un errore su un link con un punto codificato davanti a un `..` scritto.** Prima lo strumento
  leggeva `%2e` e `%2e%2e` come nomi qualunque, e un `..` scritto li consumava. Con il solo
  `file.md` dentro `sub`, `sub/%2e/../file.md` si risolveva, e adesso cerca il `file.md` accanto
  al documento, come un browser. Con un `file.md` accanto al documento, `%2e%2e/../file.md` si
  risolveva, e adesso esce rotto. Si corregge il link scrivendo i punti in chiaro, o togliendoli
  se non servono.

## 2026-11-30 (duecentododicesimo giro: il rientro dopo una rotazione della chiave, da qualunque branch, e un controllo che sa se la chiave è cambiata)
### Dopo una rotazione della chiave di default si rientra anche da un branch che non è `main`, e il controllo prova che la chiave è cambiata

**ISTANZE.** Cambiano due documenti che l'istanza ricopia dal template, `clone-update.md` (passo 1 e
passo 7, footer alzato) e `onboarding.md` (passo 7, footer alzato), e la procedura di uscita di una
persona nella guida del kit: `docs/encryption.md`, `docs/onboarding-owner.md` e `docs/hosting.md`.

- **La sequenza con cui un key holder rientra dopo che l'owner ha ruotato la chiave di default** era
  `git-crypt lock`, `git pull`, `git-crypt unlock`, e reggeva solo su `main`. Su un altro branch,
  come il branch personale `u/<utente>` o quello di un job `agent/<nome>`, il pull porta il branch e
  non la rotazione. Lì un `unlock` con GPG **installa in silenzio la chiave vecchia**, perché legge
  le chiavi dei key holder dall'albero del branch: esce 0, i file si leggono, e quello che si
  committa da lì lo legge chi è uscito. Con un file di chiave, come quello di un job, esce invece
  con `encrypted file has been tampered with!`. Il rientro adesso è una catena di comandi uniti
  da `&&`, la stessa su `main` e su ogni altro branch, che si ferma al primo che fallisce: blocca
  il clone, scarica `main` (nominandolo, così vale anche in un clone fatto con `--single-branch`),
  fissa il commit di `origin/main`, rifà contro di lui il controllo del passo 1
  su `.claude/settings.local.json`, fa il merge di quel commit e sblocca. **Si copia dal passo 7,
  non da qui**: un `unlock` lanciato dopo un merge non riuscito installa su un branch la chiave
  vecchia, e un merge senza quel controllo può togliere dal disco il settings locale (dove il controllo risponde, la catena si ferma con
  `FERMO` e al posto del merge si fa il gesto del passo 8 di `onboarding.md`). Ogni altro branch
  locale che si tiene si porta avanti con la stessa catena, passandoci a clone bloccato
  (`git-crypt lock && git switch <branch>`). Sta **in un
  posto solo**, il passo 7 di `clone-update.md`, sezione «Dopo una rotazione della chiave di
  default»: `onboarding.md` e la guida del kit la citano senza ricopiarla. Prima, la guida dei
  membri non diceva niente del pull che si ferma a metà dopo una rotazione, e chi la seguiva poteva
  committare la cancellazione dei file cifrati per «pulire» l'albero. Il passo 1 di
  `clone-update.md` dice adesso che su un repo ruotato il `lock` va prima del pull e la catena subito
  dopo.
- **La verifica del rientro dice di no anche con GPG**: un ciclo, nel passo 7, scarica `main` dal
  remoto e pretende che il branch contenga `origin/main` (altrimenti, o se lo scaricamento non
  riesce, chiude `NON CONCLUSIVA`), chiede alla chiave del clone
  di decifrare ogni file della chiave di default di `HEAD`, e chiude con una riga che li conta, o
  con `NON CONCLUSIVA` se `git ls-files` o `git check-attr` non riescono. Leggere i file in chiaro non bastava, perché con la chiave vecchia si leggono lo stesso; e
  provare un file solo non basta, perché `git-crypt smudge` lascia passare un blob in chiaro o un
  path che non esiste, e su un file di una chiave con un nome dice di no anche dopo un rientro
  riuscito. **Se un key holder è già rientrato su un branch con un pull**, il ciclo lo dice, e da lì
  si rifà la sequenza.
- **Prima di ruotare, l'owner fa chiudere i branch che cambiano o aggiungono file cifrati.** Dopo
  la rotazione quei file restano cifrati con la chiave vecchia e il rientro si ferma: in conflitto
  su un file cambiato, con `unlock` che esce `tampered` su un file aggiunto. Per quel caso il kit
  non ha un rimedio misurato; la guida dei membri dice come riportare il clone pulito e bloccato, e
  che lì non si sblocca. `docs/encryption.md` porta il comando che elenca quei branch dal remoto; un branch che cambia un
  `.gitattributes` compare con quel file, perché il comando decide coi pattern del clone da cui gira,
  e uno che non ha antenati comuni con `main`, o su cui `git diff` o `git check-attr` non riescono,
  esce `NON CONFRONTATO` e non entra nel conteggio. Se il comando non riesce a scaricare o a leggere
  i branch del remoto, l'ultima riga è `NON CONCLUSO` al posto del conteggio.
- **Il controllo della rotazione prova anche che la chiave è cambiata.** Prima chiedeva solo se la
  chiave del clone decifra i file, e su un clone con la chiave vecchia passava: per esempio il
  clone nuovo di una rotazione committata e non ancora spinta. Adesso chiede anche alla chiave
  vecchia, esportata prima di ruotare e passata nella variabile `VECCHIA`, che non ne decifri
  nessuno, e pretende che quella chiave decifri almeno una versione passata dei file: un file che
  non è una chiave, o la chiave di un altro repo, escono `NON CONTROLLATO` invece di farlo passare,
  e così chiude anche se `git ls-files` o `git check-attr` non riescono.
  **Se hai già ruotato** e vuoi rifare il controllo, la chiave vecchia sta ancora in ogni clone che
  non è rientrato: si esporta da lì con `git-crypt export-key <file>` prima di farlo rientrare.
- **La condizione per togliere le `.gpg` versionate** è «se la chiave di default ha key holder
  GPG», cioè se `git ls-files .git-crypt/keys/default` risponde qualcosa. Prima era «se il repo ha
  key holder GPG», che è vera anche su un repo con key holder GPG solo su una chiave con un nome, e
  lì il `git rm` prescritto falliva.

## 2026-11-30 (duecentoundicesimo giro: le chiavi con un nome in template-check, e la rotazione che non ricifrava)
### Un file sotto una chiave con un nome non esce più DIVERGE, e la rotazione della chiave di default ricifra i file

**ISTANZE (manuale).** Non c'è nessun file da copiare: cambia l'output di `scripts/template-check`,
e cambia la procedura di uscita di una persona nella guida del kit, in `docs/encryption.md`,
`docs/onboarding-owner.md` e `docs/hosting.md`.

- **`template-check` riconosce come cifrato un file sotto una chiave con un nome**
  (`filter=git-crypt-<nome>` nel `.gitattributes`), come già faceva per la chiave di default. Fino a
  oggi, su un clone senza quella chiave, una regola dell'umbrella cifrata così usciva `DIVERGE`
  col rimedio «ricopiala dal template», cioè di sovrascriverla in chiaro, oppure `MANCA BLOCCO`
  cercato nel testo cifrato. Da oggi esce con la stessa `Nota` della chiave di default, «cifrato con
  git-crypt e su questo clone la chiave non c'è», e il controllo si fa da un clone che ha la chiave.
  Se in un giro passato hai ricopiato dal template un file che quella riga ti segnalava, controlla
  che il blob versionato sia ancora cifrato: `git cat-file blob HEAD:<path> | head -c 10 | od -An
  -tx1 | tr -d ' \n'` stampa `00474954435259505400`, l'intestazione di git-crypt, solo se lo è.
- **Ruotare la chiave di default non ricifra da sé i file già versionati.** Dopo `git-crypt init`
  con la chiave nuova git non vede modificati i file cifrati: `git status` non li elenca (salvo un
  file vuoto), un commit non li riscrive, e i file restano cifrati con la chiave vecchia, che chi è uscito ha ancora e con cui
  legge la versione corrente, non solo la history. Il passo che mancava è `git add --renormalize .`
  e un commit, dal clone che ruota, che dev'essere sbloccato con la chiave vecchia: da un clone
  bloccato `--renormalize` cifra una seconda volta il testo già cifrato, e i file non li legge più
  nessuno. **Se hai già ruotato la chiave di default** seguendo la procedura di prima, esegui il
  controllo che la guida adesso prescrive, in `docs/encryption.md`, sezione «Revocare», passo 4,
  da un clone sbloccato con la chiave nuova e alla punta del remoto (un clone nuovo lo è), in bash
  o zsh. Chiude sempre con la riga che conta i
  file guardati; se sopra quella riga elenca dei file, la rotazione è a metà. Quelli che il clone
  che ha ruotato ha in chiaro si ricifrano da lì, con `git add --renormalize .` e un commit; un
  file cambiato dopo la rotazione da un clone rimasto sulla chiave vecchia quel clone non lo
  decifra, e per quel caso il kit non ha una procedura misurata: segnalalo. Un clone nuovo sbloccato con la chiave nuova che esce con `encrypted file has been
  tampered with!` è il segno di una rotazione rimasta a metà. La stessa sezione dice anche in che ordine rientrano gli altri key holder:
  `git-crypt lock` col clone pulito, `git pull`, `git-crypt unlock`. Un pull su un clone sbloccato
  con la chiave vecchia si ferma con `encrypted file has been tampered with!` e lascia l'albero a
  metà; si rientra con `git reset --hard`, che scarta anche le modifiche non committate, quindi il
  clone va pulito prima del pull. Il clone di un job sbloccato con una chiave esportata
  rientra allo stesso modo, con la chiave esportata nuova.

## 2026-11-30 (duecentodecimo giro: i rilievi della review sul blocco delle credenziali)
### Chi esce e aveva delegato una credenziale, una named key che non prende il file già versionato, e la verifica di una chiave che non cifra ancora niente

**ISTANZE.** Riguarda ogni organizzazione: l'umbrella (`access-matrix.md`, `onboarding.md`,
`clone-update.md`), la skill operativa di ogni function repo, e ogni repo dove crei una named key.

- **Ricopia il blocco normativo «Dove va una credenziale» di `access-matrix.md`**: finché non lo
  fai, `template-check` segnala `MANCA BLOCCO` il blocco del template e `RESIDUO` la versione che
  porti, perché un blocco cambiato non si confronta riga per riga. Ha una frase in più sull'uscita
  di una persona: una credenziale delegata di cui era il delegante (la tabella dei servizi lo
  nomina) si riautorizza da un'altra persona, e dove la piattaforma non documenta che cosa succede
  al token si pianifica come se smettesse di funzionare.
- **Ricopia `onboarding.md` (versione 2026-11-30.1) e `clone-update.md` (versione 2026-11-30)**.
  In `onboarding.md` chi riceve la sola named key di un repo rientra nei passi 4, 5 e 7 senza
  ambiguità: prima la condizione chiedeva che valessero «entrambe», e la seconda era scritta come
  `rw` nella tabella dei ruoli, dove chi ha la sola named key resta `r`. Il passo 7 di
  `onboarding.md` e il passo 7 di `clone-update.md` verificano lo sblocco con
  `ls .git/git-crypt/keys` dalla radice del clone, che elenca le chiavi sbloccate e deve contenere
  ogni chiave che il ruolo riceve, anche una che non cifra ancora nessun file. Non lo verificano
  più aprendo un file: un file che i pattern prendono può essere ancora in chiaro, o cifrato con
  un'altra chiave, nel blob versionato, e allora leggerlo non prova niente. Un `git-crypt unlock`
  uscito senza errori non basta, perché esce 0 anche quando sblocca la sola chiave di default; e
  se esce con `encrypted file has been tampered with!` e un file risulta cancellato, quella
  cancellazione non si committa.
- **Sostituisci a mano una riga che sta fuori dai blocchi** della skill operativa di ogni function
  repo (`.claude/skills/<org>-<function>-ops/SKILL.md`, dal template `org-function-ops`), al
  livello «Credentials»: diceva che la chiave la hanno «solo persone con titolo al suo potere», e
  il blocco a cui rimanda conta fra i key holder anche l'host che usa la credenziale. Copiala dal
  template; `template-check` non la segnala.
- **Se crei una named key, la sua riga in `.gitattributes` va dopo quelle generiche.** Vince l'ultima
  riga che corrisponde a un path, e il `.gitattributes` dei template assegna già alcuni path alla
  chiave di default, per esempio `*.secret.*` e `secrets.md`: una riga con nome scritta prima lascia il file sotto la chiave di
  default, quindi leggibile da chi ha quella. `git check-attr filter -- <path>` dice quale riga ha
  vinto, non con quale chiave è cifrato il file già versionato: un file che esisteva prima della
  riga nuova resta sotto la chiave di prima finché non fai `git add --renormalize <path>` e un
  commit, e `git-crypt status` lo dà per `encrypted` in tutti e due i casi. Che sia passato sotto la
  named key lo verifichi leggendolo da un clone sbloccato con la sola named key; su un clone che le
  ha tutte e due, `git show --textconv HEAD:<path>` risponde `git-crypt: error: encrypted file has
  been tampered with!` finché il file è sotto la chiave di prima. Se una named key l'hai già creata,
  la verifica vale per ogni path che le hai assegnato. La versione di prima resta nella history
  sotto la chiave di prima, quindi una credenziale spostata si ruota lo stesso.
- **Il token di un account dell'org non è di livello owner per il solo fatto di essere dell'org**:
  lo è solo se dà un potere che hanno titolo a esercitare i soli owner. Il token dell'account con
  cui una funzione opera su una piattaforma sua va sotto la chiave che le altre domande della guida
  di istanziazione scelgono, non sotto quella degli owner. Rileggi la tabella dei servizi: un token
  del genere messo sotto la chiave degli owner solo perché l'account è dell'org lascia senza
  credenziale chi opera quella funzione.

## 2026-11-30 (duecentonovesimo giro: dove va una credenziale, per casi d'uso)
### Una credenziale si colloca su una chiave, e chi ha la chiave deve avere titolo al potere che dà

**ISTANZE.** Riguarda ogni organizzazione (umbrella, il suo `access-matrix.md` e il suo
`onboarding.md`) e, per una riga, la radice di una kb personale.

- **Ricopia i blocchi normativi di `access-matrix.md`**: nell'umbrella di un'organizzazione il blocco
  nuovo «Dove va una credenziale»; nella radice di una kb personale la riga in più del blocco «Chi ha
  la chiave». `template-check` li segnala `MANCA BLOCCO` finché non lo fai. Ricopia anche
  `onboarding.md` (versione 2026-11-30), che legge la tabella dei ruoli con la legenda nuova.
- **Che cosa dice la regola.** Una credenziale cifrata sotto una chiave è di chiunque abbia quella
  chiave, storia compresa, e il potere che dà sul servizio si toglie solo ruotandola presso il
  servizio. Quindi due condizioni: chi la usa ha la chiave (la regola di prima), e **chi ha la chiave
  ha titolo a ciò che la credenziale permette**, per il proprio ruolo. La casa è una chiave, non un
  repo: la chiave di default di un repo o una named key, che nello stesso repo cifra solo alcuni path
  e si dà solo ad alcune persone. Prima di collocare si chiede se vada custodita affatto: su una
  piattaforma con ruoli ogni persona usa il proprio account, e a chi basta il risultato arriva il
  contenuto. Un host con un clone sbloccato (il nodo di un lavoro programmato) conta fra i key
  holder. Quattro regole fisse: l'umbrella non custodisce segreti, nemmeno sotto una chiave dei soli
  owner; il login che una persona usa a mano su un servizio di livello owner non entra nei repo; un
  esterno di default non ha chiavi; la credenziale di una persona sta in un repo condiviso solo sotto
  una chiave che hanno lei, gli owner o una parte di loro, più l'host che la usa, dichiarata
  delegata, e sotto una chiave sua e dell'host soli se il token dà potere anche fuori dall'org.
- **Sostituisci a mano tre righe che stanno fuori dai blocchi**, quindi `template-check` non le
  segnala: la legenda della tabella dei ruoli, la frase d'apertura del file (che rimanda al blocco
  «Dove va una credenziale») e l'intestazione della tabella dei key holder, la cui quarta colonna
  diventa «Repo e chiave (`default` o il nome)». Copiale dal template: senza la legenda nuova,
  `onboarding.md` legge `r` e `rw` in un modo e la tua tabella li scrive nell'altro.
- **La legenda della tabella dei ruoli cambia significato per `r`**: prima diceva «clone senza
  key (o key parziale)», da oggi `r` è clone senza la chiave di default e `rw` clone
  più la chiave di default; una named key la dice la tabella nuova «Chiavi». **Rileggi la tua
  tabella dei ruoli**: un `r` dato a chi in realtà ha una chiave parziale resta `r`, e quella chiave
  va scritta in «Chiavi», con il suo nome e i path che cifra.
- **Copia dal template le tabelle nuove e compilale** (stanno fuori dai blocchi, prima dei key
  holder, quindi `template-check` non le segnala):
  «Chiavi», una riga per chiave con chi la ha e che cosa si ruota quando esce; «Servizi e
  credenziali», una riga per servizio con chi opera col proprio account e quale ruolo, e la
  credenziale custodita, se ce n'è una, con scope, specie, se è dell'org o delegata (e da chi) e
  sotto quale chiave; «Owner e break-glass», con chi tiene il login degli owner, dove, la via
  d'emergenza, e che cosa si cambia quando esce chi li tiene. Le domande per servizio, in ordine e con gli esempi, stanno nella guida di
  istanziazione al passo 6. La sezione «Collocazioni credenziali derivate» il template non la porta
  più: è tua, e la tabella dei servizi ne prende il posto.
- **Controlla le chiavi che hanno persone senza titolo**: per ogni chiave, chi la ha deve poter fare
  ciò che ogni credenziale sotto di lei permette. Le forme da cercare: un professionista esterno key
  holder di un repo che cifra DNS o posta; il token di un account dell'org che più persone usano in
  comune, che va sciolto in utenti per persona; un segreto nell'umbrella; il token personale di
  qualcuno in un repo condiviso, che va dichiarato delegato **e** messo sotto una chiave che hanno
  solo quella persona, gli owner o una parte di loro e l'host che lo usa (quella persona e l'host
  soli, se dà potere fuori dall'org), e ruotato se altri l'hanno potuto leggere.
- **Ruota ciò che sposti**: una credenziale che una persona senza titolo ha potuto leggere va
  ruotata presso il servizio, non solo spostata, **anche se la sposti prima di darle la chiave**: la
  storia del repo la conserva sotto la chiave di prima, e chi riceve quella chiave la legge da lì.
- **Tre frasi fuori dai blocchi, che nessuno strumento segnala**: la skill operativa di ogni function
  repo (`.claude/skills/<org>-<function>-ops/SKILL.md`, dal template `org-function-ops`) dice al
  livello «Credentials» che la chiave la decide il blocco «Dove va una credenziale»; e
  `company-profile.md` (o `community-profile.md`), nelle note, e la riga «Harness» delle
  Conventions del `CLAUDE.md` dell'umbrella mandano le credenziali di back-office e dei portali a
  quel blocco, invece di dire da sé dove stanno. Le riporti a mano.

## 2026-11-30 (duecentottesimo giro: il taglio del diff del gate a fine riga)
### Sopra i 60.000 byte il gate taglia la porzione incollata a fine riga, e una lettera accentata non lo ferma più

**ISTANZE (manuale)**, e non c'è nessun file da copiare: `review-gate` si aggiorna col kit. A
cambiare è l'**output dello strumento** sui giri sopra soglia, ed è per quello che la voce è
marcata.

**Che cosa si rompeva.** Il gate incollava nel prompt i primi 60.000 byte del diff, tagliati a un
confine di byte. Se quel byte era il primo dei due di una lettera accentata, il prompt finiva a
metà carattere e non era più UTF-8 valido: la CLI di `codex` lo rifiutava («input is not valid
UTF-8») e il gate usciva 2 senza verdetto. Rilanciare non serviva, perché sullo stesso commit il
taglio cade sempre nello stesso punto; e un blocco che aveva bisogno del `PASS` di `codex` su quel
commit non lo poteva avere. Su un repo che scrive prosa accentata capitava spesso.

**Che cosa cambia.** La porzione incollata finisce all'ultima riga intera dentro i 60.000 byte. La
riga che si perde è quella che il taglio avrebbe spezzato, e sta comunque nel file col diff intero
che il prompt consegna sopra soglia. Il numero che il prompt e la riga a chi esegue dichiarano è
quello dei byte incollati davvero, quindi di solito qualche decina meno di 60000:

    -- diff di <N> byte: al reviewer ne arrivano <M> in linea, il resto per path (<K> file nel manifesto) --

Sotto i 60.000 byte non cambia niente. Un `UTF-8` invalido che il reviewer lamenti ancora non
viene più dal taglio del gate: viene da un file del tuo diff che non è in UTF-8, ed è quello il
punto da guardare.

## 2026-11-29 (duecentosettesimo giro: il controllo «leggi prima di scrivere» e il gate sulle sue copie)
### Il controllo «leggi prima di scrivere» guarda che cosa lo strumento Read ha consegnato, e il gate tratta le sue copie come codice del kit

**ISTANZE.** Riguarda ogni istanza che porta `.claude/hooks/read-before-write.py`: gli umbrella e i
function repo di un'organizzazione (lo spediscono dalla 1.4.2), la radice di una kb personale (dalla
1.4.77), e un tier personale che l'ha copiato come dice il suo README.

- **Ricopia `.claude/hooks/read-before-write.py`** dal template, identico. Su un umbrella, un function
  repo o la radice personale `template-check` lo segnala `DIVERGE` finché non lo fai; un tier personale
  il file non lo riceve dal template, quindi lì nessuno strumento lo segnala e la copia si rifà a mano. Il registro della sessione e `.claude/settings.json` non cambiano.
- **Che cosa cambia nel controllo.** La lettura di un `CLAUDE.md` con lo strumento Read vale solo se
  il testo che lo strumento ha consegnato è il file intero, così com'è sul disco; prima si contavano
  le righe del file. Una lettura con `offset` o `limit` che consegna tutto il file adesso vale; prima
  non valeva mai. Una lettura troncata dallo strumento (un file oltre il tetto dei
  token arriva con meno righe, anche sotto le 2000) o con una riga accorciata non vale più: prima
  valeva come intera. Un `CLAUDE.md` di più di 2000 righe che lo strumento consegna intero si
  registra: prima non si registrava mai, e il rifiuto mandava a rileggerlo senza via d'uscita. Il
  confronto ignora il BOM in testa, che lo strumento toglie, e la differenza fra CRLF e LF, e vale per
  un file in UTF-8: uno in un'altra codifica (UTF-16, per esempio) non si registra con una lettura. E una
  risposta di Read senza il contenuto non vale. Un file che Read non consegna intero
  (oltre il tetto dei token) non si registra con una lettura, e nemmeno leggendo dopo un altro file
  della cartella, perché Claude Code non ricarica un `CLAUDE.md` già letto con Read: il rifiuto lo
  dice, e manda a lavorare da una sessione aperta in quella cartella; lo stesso per un file non in UTF-8.
- **Un repo annidato dentro un worktree chiede la lettura.** L'esenzione vale per un worktree della
  radice aperto da Claude Code, cioè una cartella direttamente sotto `.claude/worktrees/` il cui `.git` è
  un file che rimanda alla cartella dei worktree della radice; prima copriva qualunque cartella lì sotto,
  compreso un function repo clonato dentro un worktree o un submodule messo lì, che scrivevano senza
  che le loro regole fossero mai entrate. Un worktree della radice resta esente perché si presume porti le regole della
  radice: se il suo branch ha un `CLAUDE.md` diverso, quelle istruzioni il controllo non le guarda,
  ed è dichiarato fra le cose che non vede, nel file e in `.claude/rules/nested-repo-writes.md`.
- **Il gate marca `[UPSTREAM]` un rilievo su una copia identica di un file di `.claude/hooks/`**, come
  fa per `hooks/`: correggerla ti farebbe uscire `DIVERGE`, e l'azione è aprire una segnalazione sul
  tracker del kit. Su un tier personale che porta lo script copiato a mano il gate lo marca allo
  stesso modo, ma lì una correzione locale non esce `DIVERGE`, perché il template del tier non lo
  spedisce: il difetto resta del kit, e si segnala lo stesso. Prima usciva `[FAIL]`, e un'istanza appena aggiornata restava con un verdetto che
  non poteva risolvere. Lì conta il contenuto e non il bit di esecuzione (Claude Code invoca quegli
  script con `python3`, e un'istanza costruita dal kit li riceve senza il bit); sotto `hooks/` il bit
  resta parte della copia. Le cartelle che il gate considera copie del kit le chiede a `template-check`,
  la stessa fonte che le confronta byte per byte, quindi l'output del gate cambia: la riga dello
  stadio A dice «copie verbatim del kit» e nomina `hooks/ o .claude/hooks/`, e se quella domanda non
  ha risposta (python3 assente) lo dice a ogni giro. Il gate rifiuta anche di concludere da un clone
  del kit in cui `scripts/template-check` ha modifiche non committate, come per gli altri suoi file.
- Due blocchi del kit nelle regole dell'umbrella cambiano, e si riportano col resto del blocco:
  `.claude/rules/review-gate.md` nomina anche `.claude/hooks/` fra ciò che il kit spedisce byte per
  byte, e dice che lì il bit di esecuzione non conta; `.claude/rules/nested-repo-writes.md` dice
  quando una lettura vale, e che dopo una Read del `CLAUDE.md` leggere un altro file della cartella
  non lo ricarica.

## 2026-11-28 (duecentoseiesimo giro: la kb personale nelle skill di istanziazione e di aggiornamento)
### La skill di aggiornamento vede ogni tier di una kb personale, e la skill di istanziazione ne costruisce una

**ISTANZE (manuale).** Riguarda chi ha una kb personale: una radice con dentro i tier, o un tier da
solo. Nessun file che viaggia in un'istanza cambia: cambiano le due skill, `docs/updating.md` e
`scripts/setup-instance`.

- La skill di aggiornamento, `llm-wiki-update`, decide che cosa è una cartella chiedendolo a
  `scripts/template-check` senza `--template`: la prima riga che stampa è il template dedotto.
  Prima prendeva per l'umbrella di un'organizzazione ogni radice con un `access-matrix.md`, e per
  suoi repo le sole sottocartelle con un `index.md`: su una kb personale saltava, senza dirlo, ogni
  tier senza overlay, e il rapporto finale diceva fatto l'aggiornamento con quel tier rimasto
  indietro. Adesso i repo sono le sottocartelle con un proprio `.git` che la radice dichiara (in
  `triage.json`, per una radice personale), con o senza `index.md`, e
  l'aggiornamento di una kb personale con una radice gira dalla radice, per tutti i tier clonati
  sotto. Il ciclo che li elenca sta al passo 2 di `docs/updating.md`. Un tier da solo con un
  `index.md` fa fermare lo strumento, e si confronta con `--template personal-tier`.
- La skill di istanziazione, `llm-wiki-setup`, con `scripts/setup-instance`, costruisce una kb
  personale da zero: `"kind": "personal"` nel manifest, la radice dal template della radice
  personale e un tier per ogni voce di `repos`, con o senza overlay. Il forge non è obbligatorio.
  Gli hook del kit nascono attivi e versionati in ogni repo. Su una kb personale
  `scripts/template-check` li confronta come per un'organizzazione, con due differenze: un repo
  senza la cartella `hooks/` non lo segnala, e in un tier un file nuovo di `hooks/`, che il
  `.gitignore` del tier ignora, risulta presente anche se nessun clone lo riceve: lo si mette
  nell'indice per nome, `git add -f -- hooks/<file>`.
- `scripts/setup-instance --add-function` pretende come destinazione l'umbrella di
  un'organizzazione, riconosciuto da `onboarding.md` o `clone-update.md`: prima un function repo
  poteva nascere dentro la radice di una kb personale.

**Che cosa fai, se hai già una kb personale.** Aggiorna il kit, apri una sessione nella radice
della kb (nel tier, se il tier non ha una radice sopra) e di' alla skill di aggiornamento «aggiorna
questa kb al kit nuovo». Se la tua radice è nata prima del template della radice personale, non ha
l'hook di avvio da cui lo strumento la riconosce, e il confronto la prende per un tier o si ferma:
la skill te lo mostra e ti propone di confrontarla con `--template personal-umbrella`, che è la
risposta giusta per una cartella che ha dei tier clonati sotto. Il confronto elenca allora quello
che le manca (l'hook di avvio, il guard «leggi prima di scrivere» e il loro `.claude/settings.json`,
`writing/voices.md`, i blocchi del kit nel `CLAUDE.md` e nell'access matrix), e la skill lo porta.
Il testo che il `CLAUDE.md` della tua radice ha di suo te lo mostra prima di toglierne anche una
riga: se sono regole di contenuto (dove va un file, come si nomina), il loro posto è il `CLAUDE.md`
dei tier, perché quello della radice lo riceve anche ogni sessione di un'organizzazione che sta
sotto la radice, e spostarle è una scelta tua. Il `triage.json` della radice resta il tuo: non si
fonde con lo scheletro del template. Portata la radice, i tier sotto si riconoscono da soli, e
ciascuno si porta al template del tier. La verifica: `scripts/template-check` esce `0 divergenze` e
`0 controlli non eseguiti` sulla radice e su ogni tier, compresi quelli senza `index.md`.

## 2026-11-28 (duecentocinquesimo giro: i template della kb personale)
### Le regole comuni ai tier arrivano nel `CLAUDE.md` del tier, e una kb personale con più tier ha un template per la radice

**ISTANZE.** Riguarda chi ha una kb personale: un tier costruito da `templates/personal-tier/`, e
la radice che contiene i tier. Le organizzazioni hanno un file da ricopiare, lo script del guard
«leggi prima di scrivere» (penultimo punto), e cambia come `scripts/template-check` deduce il
template quando non gli si passa `--template` (ultimo punto). Che cosa cambia:

- `templates/personal-tier/` spedisce un `CLAUDE.md` nuovo, `templates/personal-tier/CLAUDE.md`,
  con le regole comuni a ogni tier in blocchi
  normativi: chi può vedere, dove stanno gli originali, la cifratura decisa dal path e il segnaposto
  `<SECRET:…>` per un valore discreto col comando che li elenca, la chiave del tier, la soglia di
  sensibilità, come si nomina ciò che nasce, il README corto, il controllo periodico, il substrato
  dei dati. Prima un tier non riceveva nessuna regola comune: le regole d'ingresso arrivavano solo
  dalla skill di triage, quando partiva;
- il `.gitignore` del tier, che versiona per eccezione, ammette `.index-rules`, `.deixis-rules` e
  `.frontmatter-rules`: prima li ignorava, e la cura del kit si rifiutava di scrivere le righe con cui
  una pagina curata del tier entra nei controlli;
- nella skill `<tier>-ops` (`templates/personal-tier/.claude/skills/tier-ops/SKILL.md`), sotto
  il registro delle app, due righe: una capability nata in
  un'istanza agente si promuove nel repo del tier invece di riscriverla, e un server MCP ospitato si
  registra con una riga di transport `MCP`, senza dargli la chiave del tier;
- c'è un template nuovo, `templates/personal-umbrella/`, per la radice di una kb personale con più
  tier: un `CLAUDE.md` col solo instradamento, un hook di avvio che a una sessione aperta nella
  radice elenca i tier dichiarati in `triage.json` e le organizzazioni che trova fino a due livelli
  sotto di lei e dice da dove si lavora, il guard «leggi prima di scrivere», un'access matrix dei
  tier, lo scheletro di `triage.json`, un `.gitignore` che
  esclude tier, organizzazioni e staging, e uno stub di `writing/voices.md`. I markdown che
  spedisce sono `templates/personal-umbrella/CLAUDE.md`,
  `templates/personal-umbrella/access-matrix.md` e `templates/personal-umbrella/writing/voices.md`;
  la guida è il suo `README.md`, che resta nel kit;
- lo script del guard «leggi prima di scrivere», `.claude/hooks/read-before-write.py`, nel rifiuto
  non consiglia più `/cd` verso un repo che registra lo stesso guard: dopo `/cd` lì la prima
  scrittura veniva negata comunque, e adesso il rifiuto dice di aprire una sessione nella cartella di
  quel repo. Verso un repo che non lo registra, come un tier, consiglia ancora `/cd`. Che un repo lo
  registri lo legge dai comandi di hook del suo `.claude/settings.json` e del suo
  `.claude/settings.local.json`. Lo script è identico nell'umbrella di un'org, in ogni function repo
  e nella radice personale: `template-check` esce `DIVERGE .claude/hooks/read-before-write.py`
  finché non lo ricopi dal template, uguale. **In un'org il rifiuto e il `CLAUDE.md` dell'umbrella
  adesso si contraddicono**: il blocco «Da dove si lavora» dice ancora di spostarsi con `/cd` in un
  function repo, e il rifiuto dice di aprire una sessione lì. Vale il rifiuto, perché dopo `/cd` in
  un function repo la prima scrittura viene negata comunque; il blocco si corregge in un giro
  successivo del kit;
- `scripts/template-check` riconosce la radice di una kb personale e un tier con overlay, che
  prima confrontava contro l'umbrella e il function repo di un'org, e accetta
  `--template personal-umbrella`. Senza `--template` un tier dentro la radice personale esce
  `personal-tier`. Per le organizzazioni: un umbrella si riconosce da `onboarding.md` o da
  `clone-update.md`, un function repo da `.claude/rules/repo-declarations.md` o dall'umbrella che lo
  contiene; un repo con un `index.md` che lo strumento non sa attribuire lo fa fermare con un
  messaggio, invece di essere confrontato contro il function repo. Con `--template` non cambia
  niente, ed è la forma da usare: un function repo anteriore al 2026-10-31 clonato direttamente
  sotto la radice personale, senza `--template`, esce `personal-tier`.

**Che cosa vedi su un tier esistente**: `MANCA    CLAUDE.md` se il tier non ha un `CLAUDE.md` alla
radice, oppure un `MANCA BLOCCO` per ogni blocco se ne ha uno suo, e un `DIVERGE` sul `.gitignore`
per le tre righe nuove. **Che cosa fai**: aggiungi quelle tre righe al `.gitignore` del tier. Poi,
se il tier non ha un `CLAUDE.md`, copia `templates/personal-tier/CLAUDE.md` e compila le parti fuori dai blocchi (chi legge il
tier, la soglia, le regole d'ingresso); se ne ha uno, aggiungi i blocchi così come sono e togli dal
resto del file le righe che ora dicono la stessa cosa, o la dicono in un altro modo. Le regole che
il tuo tier ha in più restano tue, fuori dai blocchi. Le due righe nuove della skill `<tier>-ops`
stanno fuori da ogni blocco, quindi nessuno strumento te le segnala: se vuoi, riportale a mano nella
tua skill, sotto il registro delle app. Poi `scripts/template-check <tier> --template personal-tier`
deve uscire senza divergenze.

**Se hai una radice che contiene i tier**, la puoi costruire dal template nuovo seguendo il suo
`README.md`. Il punto che costa se lo salti: il `CLAUDE.md` della radice lo carica anche ogni
sessione aperta in un'organizzazione che sta sotto la stessa radice, quindi le regole di contenuto
(dove va un file, come si nomina, che cosa si cifra) e i dati di nodo o di chiave non ci stanno più,
né nel suo `CLAUDE.local.md`: si spostano nel `CLAUDE.md` dei tier, o nel `CLAUDE.local.md` di un
tier. Dalla radice a un tier che non registra il guard «leggi prima di scrivere» ci si sposta con
`/cd <tier>`; verso un'organizzazione, verso un tier che lo registra, e fra due repo, si apre una
sessione nella cartella del repo.

**La procedura di aggiornamento non riconosce ancora la radice di una kb personale**: la scambia
per l'umbrella di un'organizzazione, perché porta un `access-matrix.md`, e salta i tier senza
overlay. Finché il kit non la corregge, la radice si controlla con `scripts/template-check <radice>
--template personal-umbrella` e ogni tier con `--template personal-tier`.

## 2026-11-27 (duecentotreesimo giro: le correzioni della skill di aggiornamento)
### La skill `llm-wiki-update` guarda davvero dove prima rispondeva vuoto, e non sostituisce più un file senza chiedere

**ISTANZE (manuale).** Le correzioni riguardano chi aggiorna un'istanza con la skill, e le prendi
aggiornando il plugin; chi ha già aggiornato con la versione precedente trova in fondo a questa voce
che cosa controllare. Che cosa cambia:

- le due verifiche che lanciate dalla radice dell'umbrella rispondevano vuoto senza errore (la
  ricerca dei segnaposto nelle righe arrivate dal kit, e il controllo di non aver tolto righe tue)
  adesso usano il path del file dentro il suo repo, e quindi guardano;
- l'ancora, cioè il commit del kit da cui vengono i file, si chiede repo per repo: dalla radice
  dell'umbrella rispondeva quella dell'umbrella anche per un function repo che ne ha una sua, come
  uno aggiunto dopo, e la lettura del changelog partiva dal commit sbagliato, e così la fusione se
  riusava quell'ancora invece di ricalcolarla con la riga della ricetta. Per un repo aggiunto dopo
  l'umbrella quel commit è più vecchio del suo, quindi ha fatto leggere voci e mostrare conflitti in
  più, non in meno;
- un file regolare trovato dove il template vuole un link (per esempio `.agents/skills`) ti viene
  mostrato col suo contenuto, e si sostituisce solo dopo il tuo sì: prima lo sovrascriveva;
- la ricerca dei segnaposto prende anche quelli con gli spazi (`<descrizione dei domini dati>`) e
  quelli che vanno a capo, che `template-check` non segnala;
- le voci di questo changelog che chiedono un gesto a una persona, manuali o no, finiscono nel
  rapporto finale col loro testo, e quelle che chiedono un comando sugli altri cloni arrivano a chi
  ce li ha;
- dopo il merge il passo 2 di `clone-update.md` si esegue anche sul tuo clone, perché è lui a
  togliere il registro scritto dal passo 1.

**Che cosa controllare se hai già aggiornato con la versione precedente della skill**, su ogni
clone dove l'hai eseguita, dalla radice dell'umbrella:

```sh
ls "$(git rev-parse --git-dir)/clone-update-prima.txt"
```

se il file c'è e non hai un giro di `clone-update.md` a metà, è il registro che la skill ha
lasciato: lancia il blocco del passo 2 di `clone-update.md`, che lo consuma e lo toglie. Poi, in
ogni repo che la skill ha toccato, cerca i segnaposto rimasti, con la stessa forma che la skill usa,
nei markdown e nei dotfile (il `.gitignore` dell'umbrella ne porta uno per function repo); gli hook
restano fuori, perché il kit li spedisce byte per byte. Dalla radice dell'umbrella, con `-C` per
ciascun repo, perché i function repo sono cloni a sé e senza `-C` non si guardano:

```sh
git -C <repo> grep -nE '<[^<>!/[:space:]][^<>]*(>|$)' -- ':!hooks/' ':!.claude/hooks/'
```

Stampa anche i segnaposto che non hanno spazi, uno che va a capo troncato a fine riga, e qualche
riga di codice che non è un segnaposto: si leggono, e si sostituiscono quelli che sono
dell'istanza (uno di una persona che legge, come `<la tua email dell'org>`, resta). Se in un repo
`.agents/skills` era un file tuo e adesso è un link, il testo che portava sta nella storia:
`git -C <repo> log -p -- .agents/skills`.

## 2026-11-27 (duecentoduesimo giro: la skill che aggiorna un'istanza, e due risposte di `template-check` che sbagliavano)
### Aggiornare un'istanza è una skill, `llm-wiki-update`

**ISTANZE (manuale).** Fino a oggi un'istanza costruita con una versione vecchia del kit si portava
avanti a mano, seguendo `docs/updating.md` e il `clone-update.md` dell'umbrella. Adesso il plugin
porta una quinta skill, `llm-wiki-update` (`kb:llm-wiki-update`), che esegue quella procedura al
posto tuo, per un'istanza di org (umbrella e function repo) e per un tier personale. Per usarla:

1. aggiorna il kit col gesto del tuo canale: `claude plugin update kb@kb-kit`, poi una sessione
   nuova (o `/reload-plugins`); se hai un clone, `git pull` e un link `llm-wiki-update` alla
   cartella `update` del clone, accanto agli altri quattro;
2. apri la sessione nella radice dell'istanza, cioè l'umbrella o il repo del tier;
3. dille «aggiorna questa kb al kit nuovo».

La skill verifica che il kit sia aggiornato e legge di questo changelog due elenchi di voci, senza
calcolare nessuna data: le voci manuali che `template-check` ti elenca (quelle sopra il tuo
`.changelog-seen`, o tutte se non ce l'hai) e le voci `ISTANZE` entrate nel kit dopo il commit da cui
vengono i file della tua istanza (tutte, se l'istanza non lo nomina). Poi fonde i file del template
**a tre vie** (la tua copia, il template da cui la tua copia viene, il template della versione
installata), lascia allo strumento i link come `.agents/skills`, che non si fondono, e porta ogni
repo a `0 divergenze` e `0 controlli non eseguiti`. Si ferma dove serve una persona: una voce
manuale che chiede un gesto tuo, un conflitto fra una riga del kit e una tua, una dichiarazione
come chi possiede il contenuto di un repo, una modifica di `.gitattributes`, che la skill fonde a
parte e scrive solo dopo un sì, la cifratura, il merge su `main`, che dopo il gate
resta tuo perché un aggiornamento tocca file che l'istanza riserva a una persona.

Il template da cui la tua copia viene lo dice il tuo repo stesso, quando lo nomina: `setup-instance`
scrive il commit del kit nel commit di nascita, e la skill lo scrive nel commit con cui chiude
(`Allineamento al kit (<commit>)`), così l'aggiornamento dopo riparte da lì. Un tier fatto a mano
non lo nomina, e allora la skill cerca nella storia del kit la versione di ogni file più vicina
alla tua copia: una data non basterebbe, perché un'istanza nata da un plugin non aggiornato porta un
testo più vecchio della data.

**Che cosa le serve**: la storia del kit, che il clone del plugin non ha (è superficiale). La skill
ne fa un clone a parte, in una cartella temporanea, dal remoto del clone del plugin: serve la rete
e la lettura di quel repository. Senza, la fusione non si fa e la skill lo dice.

La fusione a tre vie è anche nel passo 3 di `docs/updating.md`, per chi aggiorna a mano: è il modo
in cui un documento derivato si rigenera senza perdere ciò che ci hai scritto tu.

### `onboarding.md` nomina la quinta skill

**ISTANZE.** Il passo 11 dell'`onboarding.md` dell'umbrella conta le skill del plugin, le elenca e dice i link
del canale clone: adesso sono cinque, con `llm-wiki-update`. Versione **2026-11-27**: `template-check` la
segnala `VECCHIO`, e la skill di aggiornamento la rigenera con la fusione.

### Che cosa risponde `template-check` da oggi

**ISTANZE (manuale).** Due risposte cambiano, tutte e due verso il silenzio giusto.

- **Una riga del `.gitignore` con lo stesso effetto di quella del kit non esce più `DIVERGE`.** Se
  al posto di `.local/` hai scritto `.local`, `\.local/` o un pattern più largo, lo strumento usciva
  `DIVERGE .gitignore: manca la riga '.local/'` e ti mandava a scrivere una riga che git non
  distingue dalla tua. Adesso, per una riga che manca alla lettera, chiede a git che cosa ignorano
  i `.gitignore` del tuo repo su alcuni path campione che quella riga copre, e se l'esito è lo
  stesso la riga c'è. Una riga più stretta (`/.local/`, che vale solo alla radice) esce ancora
  `DIVERGE`, e così una riga che c'è solo nella tua configurazione locale o globale di git, che un
  clone non riceve. **Vale solo dove i `.gitignore` del repo non portano nessuna negazione** (una
  riga che comincia con `!`): lì pochi campioni non dicono l'effetto, e il confronto resta alla
  lettera, come prima. È il caso del tier personale, che versiona per eccezione. E i campioni sono
  pochi path: una riga scritta apposta per combaciare con loro e non col resto passerebbe. Se avevi
  aggiunto la riga del kit accanto alla tua solo per far tacere lo strumento, adesso puoi
  toglierla. **Resta scoperto il caso opposto**: una riga aggiunta dopo quella del kit che la
  annulla (`!.local/`) lo strumento non la vede ancora, e lì esce pulito.
- **Un tier personale non esce più `MANCA README.md`.** Il README di `templates/personal-tier/` è
  la guida di istanziazione e resta nel kit, come dice la sua prima riga, e il suo passo 1 non lo
  copia: lo strumento lo contava fra i file spediti, e ogni tier usciva 1 per sempre. Se l'avevi
  copiato nel tuo tier per far tacere lo strumento, puoi toglierlo.

## 2026-11-27 (duecentesimo giro: `template-check`, i residui dell'albero ricevuto e le regole che non decidono più)
### Che cosa cambia nell'output di `template-check`

**ISTANZE**: cambia l'output di `scripts/template-check`. Fra i file che lo strumento confronta non c'è niente da
ricopiare; a mano va ripresa una frase di `.claude/skills/org-block/SKILL.md` dell'umbrella (nella tua istanza la
cartella si chiama `<org>-block`), fuori dai blocchi normativi, quindi `template-check` non la segnala: nel paragrafo
che comincia con «`template-check` confronta ciò che un clone riceve», la parentesi «(salvo un `.gitignore` …)» diventa
«(salvo due casi: un markdown di una skill che sul disco Claude Code carica e nessun clone riceve, e un `.gitignore`
tolto dal disco col bit assume-unchanged, o cambiato sul disco con un bit sulla sua voce, che esce perché il prossimo
commit ne ignorerebbe le regole)». Rilancia lo strumento sui tuoi repo; che cosa può cambiare:

- **Una riga del `.gitignore` o del `.gitattributes` si cerca intera, non dentro il testo.** Il `.gitignore` del kit
  cita `.local/` in un commento, e chi aveva tolto la riga `.local/` usciva pulito mentre il prossimo commit consegnava
  `.local/` a ogni clone. Adesso esce `DIVERGE .gitignore: manca la riga '.local/'`. Gli spazi contano come per git:
  in coda a una riga del `.gitignore` no, ma un tab in coda o uno spazio in testa sì (è un altro pattern); in un
  `.gitattributes` da nessuna parte; il BOM in testa al file non conta.
- **Un `.gitignore` senza le sue regole dice quali file privati entrano nel prossimo commit**: sotto la riga sul
  `.gitignore`, i file che il prossimo commit aggiungerebbe e che il `.gitignore` del template ignora (per esempio un
  appunto lasciato nella cartella locale che il `.gitignore` del kit esclude); non quelli già versionati, né quelli che ignora solo il tuo, né quelli che il
  tuo ignora ancora e hai messo in staging con `git add -f`, che sistemare il `.gitignore` non toglie.
- **Lanciato da root, in una CI in container, lo strumento risponde come da utente.** Le parti dell'albero di cui non si
  sa che cosa riceve un clone (un repo annidato registrato, un file che il filtro di cifratura non estrae) da root si
  leggevano come vuote, e uscivano `MANCA` falsi con uscita 1. Su Linux lo strumento toglie per quei controlli, a sé e
  ai git che lancia, i permessi che scavalcano quelli dei file; dove non può (un altro sistema, o un container senza il
  permesso di farlo), o dove senza quei permessi non legge il kit o l'istanza (di un altro utente, leggibili solo da
  lui), il contenuto non si confronta, e lo dice una Nota che conta, con l'uscita 3. Il consiglio della voce del giro prima, di
  lanciarlo da un utente normale, non serve più.
- **Un file sbagliato nel commit e giusto sul disco, con il bit skip-worktree o assume-unchanged sulla sua voce**: sotto
  la riga, una seconda nomina il bit e dà i comandi che lo tolgono e mettono in staging il disco; con la sparse checkout
  accesa e il file fuori dai suoi pattern, il comando che lo mette in staging (`git add --sparse`, o `git add` su un git più vecchio della
  2.34, che secondo le sue note di rilascio l'opzione non la conosce). Prima il rimedio era
  quello scritto per il disco, che qui era già giusto: ricopiare il blocco (lo duplicava), aggiungere una voce già lì,
  rigenerare un file già rigenerato.
- **Dove il prossimo commit consegna la forma del disco, la riga lo dice.** Una cartella diventata un link (o il
  contrario) diceva sempre «un clone riceve quella dell'indice»; adesso lo dice solo dove è vero, e altrove «il prossimo
  commit consegna quella del disco».
- **Una cartella chiusa sul disco dietro un link dell'indice non nasconde più una divergenza.** Con un link nell'indice
  (`x -> .`, col bit) e sul disco una cartella `x` con dentro una cartella che non si apre, lo strumento chiudeva la
  cartella vera a cui il link porta, e una `MANCA BLOCCO` diventava una Nota con uscita 3.
- **Ctrl-C esce 130**, senza una traceback.

## 2026-11-27 (centonovantanovesimo giro: `template-check` confronta ciò che un clone riceve)
### Che cosa dice `template-check` da oggi: ciò che riceve un clone, non il disco

**ISTANZE**: cambia l'output di `scripts/template-check`, e in uno stato su cui prima rispondeva può
rispondere un'altra cosa. Fra i file che lo strumento confronta non c'è niente da ricopiare: rilancialo sui tuoi repo, e
leggi qui perché una riga è cambiata. A mano va ripreso un paragrafo solo: cambia anche `.claude/skills/org-block/SKILL.md` dell'umbrella (nella tua istanza la cartella si chiama `<org>-block`),
fuori dai blocchi normativi, quindi `template-check` non lo segnala: il paragrafo nuovo, dopo quello sulle tre `Nota`
che non contano, si ricopia a mano dalla stessa skill del template del kit, e comincia con «`template-check` confronta
ciò che un clone riceve».

Fino a ieri lo strumento deduceva che cosa arriva a un clone con regole scritte per ogni caso: un bit skip-worktree o
assume-unchanged, un pattern della sparse checkout, un link cambiato sul disco, un `git add -A` che non può partire. Le
regole si scontravano fra loro, e in stati rari dicevano il falso. Adesso lo chiede a git: fa `git add -A` su una
copia dell'indice (il tuo indice non si tocca), costruisce l'albero che il prossimo commit consegnerebbe, e confronta
quello col template. Che cosa vedi di diverso:

- **Un file giusto sul disco che il prossimo commit non consegna resta una divergenza**, e sotto una riga `MANCA`,
  `DIVERGE`, `MANCA BLOCCO` o `RESIDUO` una seconda dice la differenza («sul disco ..., ma il prossimo commit non lo consegna così»). Prima, con un bit o fuori dai
  pattern della sparse checkout, a volte usciva pulito.
- **Un file sbagliato solo sul disco, che un clone riceve giusto, non esce più**, salvo il `.gitignore` detto sotto. Il caso tipico: un file col bit
  skip-worktree cambiato a mano, o un link cambiato sul disco e non ancora in un commit che un clone riceve. Per lo
  stesso motivo molte `Nota` «sotto `.claude/` c'è un file da confrontare» e «forse» spariscono, sostituite dal
  verdetto vero (spesso un `RESIDUO` che prima non usciva).
- **Un file nuovo non ignorato non esce più `MANCA`**: il prossimo `git add -A` lo prende, e un clone lo riceve dopo il
  commit (i suoi blocchi vecchi escono `RESIDUO`, come prima).
- **Dove una riga la dice anche il disco, il testo resta quello di prima**, col suo rimedio; dove la causa è sul disco
  (un link o una cartella sulla strada di un file spedito, una skill o un profilo rinominati), la riga del disco prende
  il posto di quella dell'albero, una sola. L'ordine delle righe può cambiare: prima quelle dell'albero, poi quelle che
  solo il disco dice.
- **Un markdown di una skill che qui Claude Code carica e nessun clone riceve** (ignorato, una FIFO, uno che un clone
  riceve come link rotto) esce `MANCA`, anche se un clone, che quel file non lo vede, non direbbe niente: è la differenza fra il tuo disco e ciò
  che gli altri ricevono. Lo stesso, come prima, per un `.gitignore` tolto dal disco col bit assume-unchanged sulla
  sua voce, o cambiato sul disco con un bit: un clone lo riceve dall'indice, ma il prossimo `git add -A` non ne applica le regole e prende file che il
  repo ignora. Una FIFO al posto di un markdown ha il rimedio di rimetterla come file
  regolare: `git add` di una FIFO non mette niente in staging.
- **Il commit che non parte lo dice una `Nota` che conta** (uscita 3, o 1 se c'è anche una divergenza), e i verdetti sono quelli dell'albero che un
  clone riceverebbe lo stesso: un lucchetto lasciato da un git ucciso (`index.lock`, `HEAD.lock`, quello del branch),
  una cartella di git in cui non scrivi, un repo annidato senza commit, un file che non si apre, git che si ferma su un
  file speciale (una FIFO al posto di un `.gitignore` o di un `.gitattributes`). Prima un lucchetto vecchio faceva uscire
  `MANCA BLOCCO` falsi senza dire che il commit non poteva partire.
- **«Non si sa», con uscita 3** (o 1 se c'è anche una divergenza), dove git non decide: un submodule o un repo annidato registrato (un clone lo riceve
  vuoto o pieno secondo come clona: la `Nota` lo dice, invece di un `MANCA` sui file là dentro), una cartella che `git
  add -A` non apre, un link che fuori dal repo passa per un altro link che lo riporta nell'istanza, un file che il filtro
  dell'istanza non estrae, un checkout che fallisce (un link col testo vuoto, o che comincia con un byte NUL: prima lo
  strumento usciva 0, e il checkout di ogni clone falliva).
- **Un link col NUL nel testo** si segue troncato al NUL, come lo scrive git in un clone.
- **Un'istanza che è una cartella di un repo** la consegna quel repo: lo strumento ne costruisce l'albero e guarda la
  cartella.
- **Git che non risponde** non ferma più lo strumento: ogni comando di git ha un timeout (60 secondi, o
  `TEMPLATE_CHECK_TIMEOUT`) e un gruppo di processi suo, e dopo il primo che non risponde gli altri aspettano al
  massimo 10 secondi. Un valore di `TEMPLATE_CHECK_TIMEOUT` che non è un numero di secondi esce 2.
- **Il `settings.json` del kit che non è un file regolare** (una cartella, una FIFO, o tolto dalla copia del kit) esce
  2, come gli altri file del template rotti: prima il confronto del tuo `settings.json` saltava in silenzio.
- **Le righe di git nelle `Nota` non portano il path della tua istanza**, e la causa di una cartella che lo strumento
  non apre è quella vera (un repo annidato registrato, un filtro che non risponde), non «PermissionError».

Che cosa esegue in più: i filtri `clean` che l'istanza configura (git-crypt, git-lfs), come il tuo `git add -A`, e per
un file filtrato lo `smudge` dell'istanza. La risposta è quella del git di chi lancia lo strumento, che non ne imita un
altro: con un git più vecchio della 2.35 un file nuovo fuori dai pattern della sparse checkout entra nell'albero, perché
quel git lo mette nel commit (misurato sulla 2.30.9); con uno più vecchio della 2.41 i file filtrati dall'istanza sono
«non si sa» (misurato sulla 2.35.8). Lanciato da root (una CI in un container, per esempio) il «non si sa» non regge
ancora, e lì possono uscire `MANCA` falsi: lancialo da un utente normale. Costa qualche decimo di secondo in più su
un'istanza normale.

Nel kit: `scripts/template-check` (il docstring dice i due passi e la versione di git), `docs/updating.md` e la skill
`org-block` del template, una frase ciascuno. I test riportati al clone hanno tenuto il nome del difetto; quelli nuovi
lo portano (`test_dopo_un_git_fermo_gli_altri_aspettavano_il_timeout_pieno_e_l_istanza_passava_i_due_minuti`, e quelli
delle correzioni trovate dalle lenti), ciascuno provato per mutazione.

## 2026-11-26 (centonovantasettesimo giro: il gate mergia il commit che ha rivisto)
### Il gate mergia il commit che ha rivisto, o non mergia; e i rimedi che stampa si eseguono come sono scritti

**ISTANZE**: cambiano l'output e le uscite di `scripts/review-gate`, un blocco normativo in
`.claude/rules/review-gate.md`, uno nella skill `org-block` e `onboarding.md` (footer alzato).

- **Con `--merge`**, il gate fissa lo sha della punta del branch e quello di `main` prima di classificare il diff: su
  quelli calcola il diff e fa la review, e mergia lo sha rivisto nel `main` di adesso. Il merge non si fa, uscita **2** con `== ESITO: MERGE NON FATTO (review PASS): …` e una riga
  `review-gate: verdetto PASS, ma …`, se durante la review il branch si è mosso o è stato riscritto (`<branch> si e'
  mosso durante la review`), se sono comparsi commit sull'HEAD staccato della review (`commit nuovi sull'HEAD staccato
  durante la review`), se l'HEAD della review si è mosso senza lasciare commit sull'HEAD finale, anche con commit fatti
  e poi lasciati (`l'HEAD del working tree in review si e' mosso durante la review`), o se `main` si è mosso in un modo che cambia il diff rivisto, cioè il punto da cui
  il branch se ne stacca (`main si e' mosso durante la review e il diff non e' piu' quello rivisto`), o se `main` ha
  commit che la destinazione del suo push (`main@{push}`) non contiene (`main ha commit che il remote non ha`): il push del gate scavalca il guard
  pre-push di `main` e li porterebbe sul remote senza review; senza una destinazione del push leggibile il gate si
  ferma prima della review. Il confronto è col ref di tracciamento di `main@{push}`: con un `pushurl` verso un
  repository diverso da quello del fetch il controllo non vale, e il gate non lo sa dire. Il merge del gate gira senza hook, quindi un `post-merge` dell'istanza non parte (poteva committare sopra il
  merge o cambiarne il contenuto); il push li tiene. E dopo il merge, prima del push, il gate controlla che `main` sia
  il merge che ha fatto: se qualcosa lo ha mosso da fuori esce `MERGE NON FATTO (review PASS): main e' cambiato dopo il
  merge, niente e' stato spinto`. Il controllo guarda i genitori: un processo che fra il merge e il push sostituisce
  `main` con un commit dagli stessi genitori e un altro contenuto non lo vede. Un branch che si muove dopo i controlli, con il merge riuscito, lo dice la riga `review-gate:
  ATTENZIONE, <branch> si e' mosso dopo i controlli del gate`. Un `main` andato avanti con commit che il remote ha già
  non ferma il merge. Il working tree torna dov'era, e il gate si rilancia con gli stessi
  argomenti. Prima entrava in `main` il branch com'era **dopo** la review, compreso quello che nessuno aveva rivisto; e
  un commit fatto sull'HEAD staccato, dopo un merge riuscito, non stava su nessun branch. Il rifiuto vede un force push
  solo se è arrivato nel ref che il gate legge (il branch locale, anche creato da un worktree durante la review, o
  quello di `origin` all'ultimo fetch).
- **Con `--merge`, e un diff che il gate mergerebbe da sé, si ferma prima della review**, uscita **2**, anche se
  `main` ha commit che il remote non ha, se `MAIN_BRANCH` non è un branch locale
  (un'espressione di revisione va bene solo senza `--merge`) e se il working tree è su un HEAD staccato con commit che
  nessun branch, remote o tag contiene, che dopo il merge resterebbero nel solo reflog.
- **Quando il merge non lo fa il gate** (uscita 3, un `PASS` senza `--merge`, anche un `FAIL`) e il branch si è mosso
  durante la review,
  l'esito porta `review-gate: ATTENZIONE, <branch> si e' mosso durante la review. Il verdetto vale per <sha>, …`: chi
  mergia mergia quello sha, o rilancia il gate. Il filtro dell'output della skill di blocco la pesca.
- **I commit comparsi sull'HEAD staccato** il gate li salva su `gate-rescue-<data>`, con o senza `--merge`: quelli che
  nessun branch, remote o tag contiene, quindi uno switch fatto nella finestra non fa più nascere un salvataggio, e un
  commit fatto e poi lasciato lo trova nel reflog di HEAD e lo salva a parte (con il reflog di HEAD spento non lo
  vede, e una riga `-- reflog di HEAD spento …` lo dice). Se il
  nome è già preso prova un suffisso (`gate-rescue-<data>-1`), e se nessun nome regge stampa lo sha da salvare a mano. Il
  comando che stampa per portarli nel branch dice da quale working tree lanciarlo e dipende da dove il branch è aperto:
  `git merge --ff-only gate-rescue-…` stando sul branch (anche quando il ritorno l'ha appena riaperto, dove `git branch
  -f` usciva 128), `git branch -f <branch> gate-rescue-…` se non lo apre nessun worktree, `git reset --keep
  gate-rescue-…` se sostituiscono il commit rivisto (un amend sull'HEAD staccato), `git cherry-pick <sha>..gate-rescue-…`
  se il branch nel frattempo si è mosso, o `git merge --no-edit gate-rescue-…` se fra i salvati c'è un merge (il rebase
  che stampava prima lasciava il branch com'era); se il worktree che
  tiene il branch ha perso la cartella, il comando lo toglie prima. I comandi da lanciare stando sul branch portano
  davanti `[ "$(git branch --show-current)" = <branch> ] &&`, così incollati altrove non fanno niente. I nomi sono
  quotati: un nome di branch con `;` incollato così com'era eseguiva un altro comando.
- **La riga `Il repo resta su HEAD staccato fino a fine review`** esce solo dove lo stacco avviene: prima usciva anche
  davanti a un working tree sporco, a un diff vuoto e a `--merge` con `main` aperto altrove, che escono senza staccare
  niente.
- **Il ritorno che non riesce a riaprire il branch di partenza** (aperto da un altro worktree durante la review) e
  ricade su HEAD staccato lo dice con `!! Questo working tree NON e' tornato su …`. Il rimedio di `MERGE INCERTO`
  (`git reset --keep <sha>`) porta davanti `[ "$(git branch --show-current)" = main ] && [ "$(git rev-parse HEAD)" = <sha
  del merge> ] &&`.
- **Con `--branch` e un `MAIN_BRANCH` che non risolve** il gate esce **2** con
  `review-gate: il branch principale '<nome>' non risolve in questo repo.`; prima usciva 128 senza nessuna riga. Lo
  stesso per uno stacco sul commit da rivedere che git rifiuta (un `index.lock` rimasto, per esempio): uscita 2 con
  `review-gate: non riesco a staccare il working tree …`, dove prima usciva 128.
- **`.claude/rules/review-gate.md`**, paragrafo «Da un worktree»: mentre il gate gira sul clone, sul branch dal
  worktree non si committa, perché il blocco dei commit vale solo nel working tree in review e con `--merge` il giro
  va rifatto. **Skill `org-block`**, voce sull'uscita 2 con `review-gate: verdetto PASS`: le cause nuove di
  `MERGE NON FATTO`, e che i comandi di recupero stanno nelle righe `!!` che il filtro non pesca; e una voce nuova
  per la riga `review-gate: ATTENZIONE`. **`onboarding.md`**, passo 8: il rifiuto dei commit durante una review vale nel working tree che il
  gate sta rivedendo, non in un altro worktree dello stesso clone. `template-check` segnala i due blocchi e il footer
  finché la copia non li riprende. **Verifica**: se un tuo script lancia il gate con `--merge` e legge l'uscita, un
  `2` dopo un `PASS` può adesso voler dire che qualcosa si è mosso durante la review; si rilancia, salvo con `main ha
  commit che il remote non ha`, dove prima quei commit vanno su un branch da rivedere e `main` torna dove sta sul remote. Se mergi a mano dopo
  un'uscita 3, guarda se l'output porta la riga `review-gate: ATTENZIONE`.

## 2026-11-26 (centonovantacinquesimo giro: il settings locale tolto da git, negli altri cloni)
### Il settings locale tolto da git: il gesto per gli altri cloni, e il passo 1 che non lo cancella più

**ISTANZE**: cambiano `onboarding.md` (versione `2026-11-26.1`) e `clone-update.md` (versione `2026-11-26.1`).
`template-check` segnala i due footer finché la copia non li riprende.

- **`onboarding.md`, passo 8, paragrafo «Se il file è già versionato»**: il gesto per gli altri cloni fa il pull con
  `--no-edit`, perché da un terminale il merge di un branch con commit propri apriva l'editor, e chi lo chiudeva col
  messaggio vuoto lasciava il merge aperto. La verifica adesso è un blocco di due comandi,
  `git ls-files .claude/settings.local.json` e `git rev-parse -q --verify MERGE_HEAD`, e nessuno dei due deve
  rispondere niente. Se risponde il secondo, il merge è ancora aperto: se il conflitto è sul settings locale (chi
  l'aveva modificato in un commit del proprio branch), si chiude con `git rm --cached .claude/settings.local.json`,
  e non con `git add`, che `git status` propone insieme a `git rm` e che lo lascerebbe versionato; poi
  `git commit --no-edit`. Se risponde solo il primo, le ragioni sono tre: il pull ha stampato una riga `error:` o
  `fatal:`, e il gesto si ripete dopo averne tolto la causa;
  `git ls-tree --name-only origin/main -- .claude/settings.local.json` risponde il path, cioè il gesto è stato eseguito prima che il commit che toglie il file
  arrivasse su `main`, e si ripete quando c'è (con il nome del branch, `u/<nome>`, dove il comando dice `main`, se il
  gesto si è fatto col pull di quel branch); o non risponde niente, cioè il file l'ha rimesso nell'indice un merge
  concluso con `git add`, e si toglie col blocco che lo toglie dall'indice, il primo del paragrafo, e un commit sul tuo
  branch. Se in `.local/` c'è già una copia del file, da un gesto fatto prima su un altro branch, il passo dice di
  spostarla prima del gesto e di confrontarla dopo: il `mv` del gesto la sovrascriverebbe con la copia versionata che
  un `git switch` ha rimesso sul disco. Un ciclo nuovo elenca i branch locali che il file lo tracciano ancora: `main`,
  lasciato indietro dal gesto fatto da `u/<nome>`, si porta avanti con `git fetch origin main:main`, o, se è aperto
  in un altro worktree, col gesto eseguito là; per gli altri, prima di passarci, si rinfresca la copia in `.local/`,
  altrimenti al ritorno si rimetteva la copia di prima del gesto e le modifiche fatte dopo erano perse. E il passo
  dice che uno `git stash pop` di una modifica al file messa da parte prima del gesto lo riscrive e lo rimette
  nell'indice, e che dopo un errore del pull causato da un altro file modificato si mette da parte quel file da solo,
  `git stash push -- <file>`, perché uno stash intero prenderebbe anche il settings locale. **Verifica**, se nella tua istanza il settings locale era versionato e qualcuno l'ha tolto: su ogni
  clone di un repo che lo versionava, dalla radice del repo, `.claude/settings.local.json` c'è (se non c'è, il passo dà
  il recupero dalla storia),
  i due comandi della verifica non rispondono niente, e il ciclo dei branch non stampa `main`, salvo nei casi che il
  passo nomina: un `main` locale con commit suoi, un `main` aperto in un altro worktree finché lì non si esegue il
  gesto, e chi il file l'ha tolto, finché il suo commit non è su `main` nel remoto.
- **`clone-update.md`, passo 1**: il ciclo che aggiorna i repo fa il `git pull --ff-only` in due tempi: `git fetch`,
  poi lo sha di `@{upstream}` fissato una volta, e `git merge --ff-only` di quello sha. In mezzo chiede se
  l'aggiornamento cancellerebbe `.claude/settings.local.json` versionato: in quel caso non lo fa e stampa
  `pull NON fatto: cancellerebbe .claude/settings.local.json, che qui è versionato (passo 8 di onboarding.md)`.
  Prima il pull lo cancellava dal disco senza un avviso a chi non l'aveva modificato, e lo rifiutava a chi l'aveva
  modificato. Il merge applica proprio il commit che il controllo ha guardato: un secondo pull avrebbe scaricato di
  nuovo, e rileggere `@{upstream}` lo avrebbe visto spostato da un `fetch` partito nel frattempo altrove. Quando
  qualcosa prima del merge non riesce, il repo si ferma con una riga `pull NON fatto` che lo dice (`il fetch non è
  riuscito`, `l'upstream non si risolve`, `il confronto col remoto non è riuscito`), e va letta anche senza
  `behind`: dopo un `fetch` fallito la verifica confronta con l'ultimo `fetch` riuscito. Il passo 2 non dice più che
  `ORIG_HEAD` resta quello di un'operazione precedente su un repo già aggiornato: un merge che non porta niente lo
  riscrive uguale a `HEAD`. Un repo clonato vuoto il controllo non lo guarda, e il merge lo aggiorna. Se la cancellazione
  arriva dall'upstream del branch, per esempio `origin/u/<nome>` sul secondo nodo di chi il file l'ha tolto, il passo
  dice di fare il gesto col pull di quel branch al posto di `main`; e dopo il gesto il primo blocco si rilancia dalla
  cartella dell'umbrella, perché da dentro il repo scriverebbe un registro nuovo. Un repo il cui `HEAD`
  il file non lo versiona più non viene fermato. Effetto collaterale, voluto: con `pull.rebase` acceso un file
  modificato che il commit in arrivo non tocca non ferma più l'aggiornamento. Il testo dopo la verifica distingue le
  cause più comuni di un `behind`: `Not possible to fast-forward`, con `ahead` insieme, sono commit che divergono;
  `Your local changes to the following files would be overwritten by merge`, con `behind` da solo, è un file che hai
  modificato e che un commit in arrivo cambia o cancella, e il rimedio scritto è `stash`, il primo blocco rilanciato,
  `stash pop`, con quello che succede se il commit in arrivo ha cambiato le stesse righe o cancellato il file;
  `The following untracked working tree files would be overwritten by merge` è un file mai versionato col nome di
  uno in arrivo, che si sposta fuori dal repo; `pull NON fatto` per il settings locale manda al gesto del passo 8.
  Prima ogni `behind` era «commit locali che divergono». **Verifica**: `template-check` non segnala più
  `clone-update.md` come `VECCHIO`. Il blocco del passo 1 non serve a verificare: aggiorna i repo, e se il registro
  del passo non c'è lo scrive.

## 2026-11-26 (centonovantatreesimo giro: il gate lanciato da un worktree, senza `--branch` e con `--merge`)
### Il gate da un worktree: senza `--branch` si ferma invece di rivedere un altro branch, e `--merge` non esce più a metà

**ISTANZE**: cambiano l'output e le uscite di `scripts/review-gate`, un blocco normativo in
`.claude/rules/review-gate.md` e uno nella skill `org-block`.

- **Senza `--branch`**, se il working tree in review (la cartella corrente, o il repo che passi come argomento) ha
  commit che non stanno né in `main` (locale o di `origin`) né nei branch `u/**` e `agent/**` avanti che il gate
  trova, il gate esce **2**. Vale per il branch `worktree-<nome>` che Claude Code apre in `.claude/worktrees/`, per
  un branch dal nome qualunque e per un HEAD staccato con commit suoi. La riga è
  `review-gate: sei sul branch <nome>, con <n> commit fuori da main e dai branch u/** e agent/** avanti:`, col
  comando `review-gate --branch <nome>`; da un HEAD staccato è `review-gate: sei su HEAD staccato, …`, e il rimedio
  è mettere quei commit su un branch con `git switch -c <nome>`. Prima il gate rivedeva un altro branch e usciva 0,
  o rispondeva `nessun branch u/**|agent/** avanti a main` con uscita 4, quella di un repo senza lavoro: un `PASS`
  letto da lì non riguardava il tuo lavoro. Un working tree senza commit suoi si comporta come prima, salvo due casi in cui adesso esce 2 dove prima
  rispondeva 4: il lock di un altro gate, che il gate legge prima di scegliere il branch e nomina, e un `main` che
  non risolve, per cui stampa `non so dire se HEAD ha commit…` e chiede di dichiarare il branch principale con
  `MAIN_BRANCH`. Il gate
  guarda il working tree in review, non la cartella da cui lo lanci: da un worktree, il clone passato come
  argomento senza `--branch` fa guardare il clone.
- **Con `--merge`**, se il diff è uno che il gate mergerebbe da sé e `main` è aperto in un altro worktree, il gate
  esce **2 prima della review**: il merge lo fa nel working tree in review, e git rifiuta di aprirci `main`. Il
  rimedio stampato è lanciarlo sul worktree che ha `main` aperto; se `git worktree list` lo segna «prunable», la
  sua cartella non c'è più e `git worktree prune` lo toglie. Prima la review girava e il gate usciva 128 senza riga
  d'esito, col worktree su HEAD staccato: un commit fatto lì dopo non stava su nessun branch. Un worktree fermo a
  metà di un rebase o di un bisect su `main` il controllo non lo vede: lì il rifiuto arriva dopo la review, come
  nel punto qui sotto.
- **Se il merge fallisce dopo un `PASS`**, il gate esce **2** con una riga che comincia per
  `review-gate: verdetto PASS`. Uno switch rifiutato (`main` aperto altrove nel frattempo) o un merge in conflitto
  danno `== ESITO: MERGE NON FATTO (review PASS): …`: il merge non c'è, il gate lo annulla e rimette il working
  tree sul branch di partenza, e se una delle due cose non riesce lo dice; se a non riuscire è stato lo switch, i
  commit comparsi durante la review li salva prima su `gate-rescue-*`. Un push uscito con errore dà
  `== ESITO: MERGE INCERTO (review PASS): …`: il merge c'è in locale, il working tree resta su `main`, e il gate non
  dice se sul remote sia arrivato. Se non è arrivato, prima di rilanciare si riporta `main` dov'era col comando che
  il gate stampa, o il giro dopo calcolerebbe il diff contro un `main` che contiene già il branch. Tolta la causa,
  il gate si rilancia; un merge in conflitto, o `main` sul remote andato avanti, chiedono prima di portare `main`
  aggiornato nel branch, perché quel contenuto nessuno l'ha rivisto insieme al branch. Prima usciva 128 sullo
  switch, e 1, cioè come un `FAIL` di review, sul merge in conflitto e sul push respinto; e un merge in conflitto
  lasciava il clone a metà merge.
- **`.claude/rules/review-gate.md`**, sezione «Quando il gate ha finito»: un paragrafo nuovo dice che da un worktree
  `--branch` si dà sempre, e che `--merge` da un worktree si ferma quando `main` è aperto nel clone e il diff è uno
  che il gate mergerebbe da sé; la forma già scritta lì, il gate lanciato sul clone nell'umbrella, serve anche a
  questo. **Skill `org-block`**, passo sul verdetto: una voce nuova per l'uscita 2 con una riga
  `review-gate: verdetto PASS`, che vuol dire verdetto dato e merge non fatto, o fatto in locale e incerto sul
  remote. `template-check` segnala i due blocchi finché la copia non li
  riprende. **Verifica**: se un tuo script lancia il gate e legge l'uscita, un `2` adesso può arrivare dopo un
  `PASS`: con `MERGE NON FATTO` il merge non c'è, con `MERGE INCERTO` c'è in locale e va guardato sul remote. Il filtro dell'output che la skill di blocco prescrive pesca la prima
  riga di ciascun messaggio nuovo, perché comincia per `review-gate: `; il rimedio sta nelle righe sotto, che si
  leggono per intero, come la skill dice di fare sull'uscita 2.

## 2026-11-26 (centonovantunesimo giro: il settings locale nel `.gitignore`, e il gate che da un worktree non trova la politica)
### Il settings locale e i worktree di Claude Code sono nel `.gitignore`, e il gate da un worktree

**ISTANZE**: cambiano `.gitignore` dell'umbrella e di ogni function repo, `onboarding.md` (versione `2026-11-26`),
`clone-update.md` (versione `2026-11-26`) e `.refs-allow` dell'umbrella, e un blocco normativo ciascuno in
`.claude/rules/review-gate.md` e nella skill `org-block`.

- **`.gitignore`, umbrella e function repo**: due righe nuove nella parte dei file per-clone,
  `**/.claude/settings.local.json` e `.claude/worktrees/`, con un commento che dice da dove vengono.
  `template-check` le segnala come `DIVERGE` su ogni repo finché non le riprende. **Verifica**, dalla radice di
  ciascun clone: `git check-ignore -v --no-index .claude/settings.local.json` stampa una riga che comincia con
  `.gitignore:` e il cui pattern non comincia con `!`. Se avevi eseguito il comando che il passo 8 prescriveva prima, la riga che aveva aggiunto in
  `.git/info/exclude` resta, ed è innocua.
- **`onboarding.md`, passo 8**: il comando per-clone che scriveva in `.git/info/exclude` non c'è più, al suo posto la
  verifica qui sopra. Per un settings locale **già versionato** il passo diceva solo che chi lo toglie dall'indice lo
  tiene sul disco; adesso dice che negli altri cloni quel commit è una cancellazione, cioè chi non aveva toccato il
  file lo perde al pull e chi l'aveva modificato si vede rifiutare il pull. Dà il gesto per ciascuno prima del pull,
  con `git pull --no-rebase --ff origin main`, che regge qualunque cosa dicano `pull.rebase`, `pull.ff` e `merge.ff`
  nella configurazione di git, e da un branch `u/<nome>`, con dopo una verifica (`git ls-files` del file non risponde
  niente, `git status` non dice `You have unmerged paths`) che dice se il pull non è riuscito,
  e il recupero per chi l'ha già perso. Chi toglie il file, e chi esegue il gesto, ne tiene una copia in `.local/`: finché esiste un branch che il
  file lo traccia ancora, un `git switch` su quel branch lo riscrive con la copia versionata e il ritorno lo
  cancella. Nello stesso passo, il ciclo che trova i file direttivi sopra l'umbrella stampa con `printf '%s\n'`
  invece che con `echo`: sotto `sh` e `zsh` un nome di cartella con una barra rovescia usciva cambiato, e quel path
  nell'esclusione non escludeva niente; e il passo dice che nel JSON quella barra si scrive doppia.
- **`.claude/rules/review-gate.md`**, sezione «Quando il gate ha finito», e **skill `org-block`**, passo sul verdetto:
  il gate riconosce la voce di `triage.json` dal nome della cartella del repo in review, quindi da un worktree, anche
  quelli che Claude Code apre in `.claude/worktrees/`, o da un clone fuori dall'umbrella o con un altro nome usa il
  default del kit, e
  `dominio` torna al livello 1: con `--merge` il gate prova a mergiare da sé un diff che la tua politica voleva far
  guardare a una persona. Lo dice soltanto la riga della politica, che lì è `-- politica del gate: default del kit: …`.
  Il rimedio scritto, da un worktree, è lanciare il gate fin dal primo giro sul clone che sta nell'umbrella,
  `--branch <branch> <clone nell'umbrella>`, che vede lo stesso branch; da un clone separato vale invece il manifest
  esterno, perché lì il gate può rivedere un branch locale omonimo e più vecchio. Sull'umbrella stesso quel rimedio non serve: la sua politica il gate la trova solo con
  `REVIEW_GATE_MANIFEST` e un file fuori dall'umbrella. Il rimedio vuole il clone pulito, quindi la riga
  `.claude/worktrees/` del `.gitignore` qui sopra. **Verifica**, se la tua istanza dichiara una politica e qualcuno
  lavora da worktree: al prossimo giro del gate lanciato sul clone nell'umbrella, come il rimedio dice, la riga
  della politica deve dire `manifest:` e non `default del kit:`, per un repo la cui voce dichiara `gate`.
- **`.refs-allow` dell'umbrella**: una riga nuova, `.claude/worktrees/`, perché la regola del gate ora nomina quella
  cartella. `template-check` questo file non lo confronta, quindi la riga va copiata a mano dal template: senza,
  `refs-audit` sull'umbrella esce con due avvisi `path fuori perimetro: .claude/worktrees/`, su
  `.claude/rules/review-gate.md` e su `onboarding.md` (corretto il 2026-11-26 nel centonovantacinquesimo giro: qui
  c'era scritto un avviso, su `.claude/rules/review-gate.md` soltanto).
- **`clone-update.md`, passo 9**: porta il confronto che dice se il clone del plugin e il plugin sono alla stessa
  versione, e che anche `claude plugin marketplace update kb-kit`, come un `git pull`, porta avanti il solo clone.
- **`setup-instance --add-function`**: non stampa più il comando che teneva fuori da git il settings locale del repo
  nuovo, che il `.gitignore` del template ora copre.

## 2026-11-25 (centonovantesimo giro: quale voce del manifest il gate riconosce, e il clone della marketplace che non sempre è alla versione del plugin)
### Da un worktree il gate può usare il default, e il clone del plugin può essere avanti

**ISTANZE (manuale)**: cambiano guide del kit; i due punti qui sotto sono verifiche da fare sul tuo nodo.

- **Chi lancia il review gate da un worktree, o da un clone fuori dall'umbrella**: il gate riconosce la voce del
  manifest dal nome della cartella del repo in review, quindi `REVIEW_GATE_MANIFEST` col `triage.json` dell'umbrella
  basta solo se quella cartella ha lo stesso nome del clone nell'umbrella. Altrimenti il gate usa il default del kit al
  posto della chiave `gate` della voce, cioè rimette `dominio` a 1 e il resto a 3 anche dove la voce aveva dichiarato
  altro. Verifica, se la voce dichiara `gate`: la riga `-- politica del gate:` dice
  `manifest: ..., voce «<nome>»`, dove `<nome>` è il nome della cartella del repo in review. Se dice
  `default del kit:` seguito da `non conosce un repo con «path»` o da
  `nessun triage.json accanto al repo`, va passato con `REVIEW_GATE_MANIFEST` un manifest fuori dal repo con una voce
  il cui `path` è quel nome: quello dell'umbrella se la cartella ha lo stesso nome del clone nell'umbrella, altrimenti
  un secondo file con la voce di quel repo e quel solo cambio. Sull'umbrella stesso la voce del manifest esterno porta
  come `path` il nome della cartella dell'umbrella: `.` non combacia.
- **Chi ha il plugin `kb@kb-kit`**: il clone della marketplace non è sempre alla versione del plugin.
  `claude plugin marketplace update kb-kit` e un `git pull` nel clone lo portano avanti e lasciano il plugin dov'era, e
  da lì gli strumenti e le skill sono di due versioni diverse. Verifica: la versione che `claude plugin list` mostra
  per `kb@kb-kit` è quella nell'oggetto dell'ultimo commit del clone, che stampa questo comando, dove `<config>` è la
  cartella di configurazione di Claude Code, di solito `~/.claude`:

  ```sh
  git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s
  ```

  Se divergono, `claude plugin update kb@kb-kit` porta avanti tutti e due.

### La skill di blocco: il clone del plugin non è sempre alla versione del plugin

**ISTANZE**: `.claude/skills/org-block/SKILL.md` dell'umbrella (nella tua istanza la cartella si chiama
`<org>-block`) è cambiato in un passaggio del passo «Prima di committare», fuori dai blocchi normativi, quindi
`template-check` non lo segnala. Il passaggio si ricopia a mano dalla stessa skill del template del kit, intero: va da
«È alla versione del plugin» a «da un clone rimasto indietro», e prende il posto di quello che andava da «Risponde
alla versione del plugin» a «da un plugin rimasto indietro». Se la tua copia non ha il
passaggio vecchio, è indietro anche sul centottantasettesimo giro, che l'ha introdotto: riprendi dal template l'intero
paragrafo che apre il passo.

## 2026-11-25 (centottantanovesimo giro: l'onboarding dice il vero su dove gira il controllo, su chi riceve la chiave e su che cosa carica una sessione)
### Il controllo «leggi prima di scrivere», chi riceve la chiave, e i file direttivi sopra l'istanza

**ISTANZE**: `onboarding.md` è cambiato, e il suo footer porta `2026-11-25.3`; `clone-update.md` è cambiato, e il suo
footer porta `2026-11-25.2`; il `CLAUDE.md` dell'umbrella e `.claude/rules/nested-repo-writes.md` sono cambiati in un
blocco normativo; `.claude/hooks/read-before-write.py` è cambiato nel solo docstring, nell'umbrella e in ogni function
repo, e si ricopia identico. `template-check` li segnala tutti finché le copie non li riprendono.

- **Il controllo «leggi prima di scrivere» gira solo in una sessione che sta nella radice di un repo dell'istanza**,
  perché è stata aperta lì o ci è arrivata con `/cd`. Claude Code legge `.claude/settings.json`, dove l'hook è
  registrato, dalla cartella in cui la sessione sta e non da quelle sopra: una sessione in una sottocartella
  dell'umbrella, aperta lì o portata lì da `/cd`, scrive in un function repo senza averne letto niente, e nessuno la
  ferma. Il passo 8 di `onboarding.md`, la sezione «Da dove si lavora» del `CLAUDE.md` dell'umbrella, la lista dei casi
  scoperti in `nested-repo-writes.md` (da sei a sette) e il docstring dell'hook adesso lo dicono, e la frase «se lo
  script non parte, la scrittura è negata» vale per una sessione che lo registra. Se lavori su un function repo, lavora
  dalla sua radice.
- **`onboarding.md`, passo 4**: diceva di generare la chiave GPG solo a chi ha `rw`, mentre i prerequisiti ammettono `r`
  con una chiave parziale. Chi era in quel caso saltava la chiave che gli serviva. Il passo adesso rimanda alla
  condizione dei prerequisiti senza ripeterla. Se hai `r` con una chiave parziale e non hai generato la chiave, esegui i
  passi 4 e 5, e il 7 quando l'owner ti ha aggiunto.
- **I file direttivi sopra l'istanza**: Claude Code carica le istruzioni di ogni cartella sopra quella da cui la
  sessione parte (il `CLAUDE.md`, il `CLAUDE.local.md`, il `CLAUDE.md` dentro `.claude/` e le regole sotto
  `.claude/rules/`), e un'istanza clonata dentro un tuo albero personale le eredita in ogni sessione. Il passo 8 di
  `onboarding.md` adesso dice come trovarle, come escluderle con `claudeMdExcludes` in `.claude/settings.local.json` di
  ogni clone, come tenere quel file fuori da git, e come verificarlo con `claude -p "/context"`; il passo 12 di
  `clone-update.md` dice quando rifarlo; la sezione «Da dove si lavora» del `CLAUDE.md` dell'umbrella rimanda al passo
  8. Su un clone che hai già: esegui quella parte del passo 8.
- **`.refs-allow` dell'umbrella**: il passo 8 nomina `.claude/settings.local.json`, che non è un file tracciato, e senza
  una dichiarazione `refs-audit` lo segnala come avviso. Il template porta già la riga, ma `template-check` quel file non
  lo confronta, perché ogni istanza ci dichiara i propri riferimenti: aggiungila tu, in coda al `.refs-allow`
  dell'umbrella.

  ```
  .claude/settings.local.json  # impostazioni di Claude Code per-clone, tenute fuori da git: non è un file tracciato di questo repo
  ```

  Verifica: `refs-audit` sull'umbrella senza avvisi su quella riga.

## 2026-11-25 (centottantottesimo giro: quattro guide che facevano fare una cosa diversa da quella che succede)
### Chi ha il plugin, chi ha adottato il kit su una kb personale

**ISTANZE (manuale)**: cambiano guide del kit, nessun file della tua istanza.

- **`docs/updating.md`, passo 1**: diceva `git pull` del kit a tutti. Chi ha il plugin `kb@kb-kit` e lo ha seguito alla
  lettera ha portato avanti il clone della marketplace e non la copia che le sessioni caricano: lancia gli strumenti di
  una versione e le skill di un'altra. Verifica: la versione che `claude plugin list` mostra per `kb@kb-kit` deve essere
  quella nell'oggetto dell'ultimo commit del clone, `kb-kit <versione> - generato da <commit>`, che stampa
  `git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s`, dove `<config>` è la cartella di configurazione di
  Claude Code, di solito `~/.claude`. Se divergono, `claude plugin update kb@kb-kit` porta avanti tutti e due.
- **`docs/adoption.md`, passo 7**: su una kb personale, sul tier che tiene `triage.json` nella propria radice (il
  capofila, o l'unico tier), la skill di cura e `scripts/curate-page` non trovano lo strato curato, nemmeno passando
  quel file con `--manifest`, e il gate usa il default del kit. Lo stesso vale per ogni tier che non sta in una
  sottocartella diretta di quella radice. Se curi uno di quei tier, o vuoi che il gate ne legga la chiave `gate`, il
  passo dice la forma che regge: un secondo file nello stesso formato, fuori dalla cartella del tier, con la voce intera
  del tier e `path` uguale al nome della sua cartella.
- **`docs/hosting.md`**: il controllo «leggi prima di scrivere» gira solo nelle sessioni di Claude Code aperte nella
  radice di un repo dell'istanza. Una sessione aperta in una sua sottocartella, che non sia la radice di un function
  repo, scrive senza.

## 2026-11-25 (centottantasettesimo giro: istanziare e onboardarsi seguendo le guide alla lettera, senza fermarsi)
### `onboarding.md`: con che nome si clonano i function repo, che cosa dice `.kit-tier`, e dove sta l'installer del guard

**ISTANZE**: `onboarding.md` è cambiato, e il suo footer porta `2026-11-25.2`; `scripts/template-check` lo segnala indietro
finché la copia dell'istanza non lo riprende.

- **Passo 1**: chi clonava un function repo con `git clone <url>` dentro l'handbook otteneva la cartella `kb-<function>/`,
  che il `.gitignore` dell'handbook non esclude, perché esclude il nome della funzione: `git status` la mostrava come non
  tracciata, e un `git add -A` ci metteva un riferimento a quel clone, che il commit dopo registrava. Il passo adesso porta
  una riga di clone per function repo, con la cartella come ultimo argomento, e il rimedio per chi l'ha già aggiunta o
  committata. Riprendendo il passo, le righe le scrivi tu con i nomi delle tue cartelle, gli stessi del tuo `.gitignore`:
  `git clone <url di kb-dev> dev`, una per function repo.
- **Il blocco sul privacy guard, al passo che attiva i controlli**: diceva che l'assenza di `.kit-tier` è il caso normale, e
  che vale il regime pubblico. Un repo costruito dallo strumento di istanziazione lo porta dal primo commit, di norma con
  `tier: private`, che al commit non fa girare i rilevatori di indirizzi email e IPv4. Il blocco adesso manda a guardare se
  il file c'è, e riserva il regime pubblico ai repo che non ce l'hanno. È un blocco normativo: `template-check` lo segnala
  finché la copia non lo riprende.
- **Passo 9**: l'installer del guard su `main` lo forniva solo l'owner. Chi ha il plugin di Claude Code ce l'ha già, in
  `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit/scripts/install-main-guard`, e il passo lo dice,
  insieme al rimedio per una copia indietro che viene dal plugin: `claude plugin update kb@kb-kit`.

### Chi ha il plugin di Claude Code ha già il clone del kit

**ISTANZE**: `clone-update.md` è cambiato, e il suo footer porta `2026-11-25.1`; il `README.md` dell'umbrella è cambiato in
un blocco normativo, che `template-check` segnala; la skill di blocco dell'umbrella è cambiata fuori dai blocchi normativi, e
su quella nessuno strumento te lo segnala.

- **`clone-update.md`, passo 9**: diceva a chi non ha il clone del kit che il passo non è suo. Chi ha installato il plugin
  `kb@kb-kit` un clone ce l'ha, in `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, e il passo
  adesso lo dice. Dice anche come si aggiorna: `claude plugin update kb@kb-kit`, perché un `git pull` in quella cartella
  porta avanti il clone e non la copia che le sessioni caricano. Al passo che verifica il guard su `main`, l'installer da
  rilanciare può essere anche quello di quel clone, aggiornato prima: un installer indietro riscrive il guard con uno più
  vecchio.
- **`README.md` dell'umbrella, il blocco sulla guida d'uso del kit**: mandava chi non ha il repository del kit a chiederlo.
  Chi ha il plugin ne ha già un clone, con la guida dentro, e il blocco lo dice.
- **`.claude/skills/<org>-block/SKILL.md` dell'umbrella, sezione «Prima di committare»**: mandava chi non ha il clone del kit
  a chiedere i sei controlli a chi lo ha onboardato. Il primo paragrafo della sezione adesso dice che chi ha il plugin ha
  già il clone e dove sta, e che va aggiornato prima: da un plugin rimasto indietro `template-check` confronta i tuoi repo
  con un template più vecchio, e segnala come divergenze proprio le copie più nuove. La sezione si riprende a mano dal
  template del kit.

### La prima spinta di un repo nuovo esce già col bypass

**ISTANZE (manuale)**: cambia ciò che `scripts/setup-instance` stampa con `--add-function`, e nessun file della tua istanza.
Per creare sul forge un function repo in più, la coda stampa adesso due righe: `gh repo create` senza `--push`, e la prima
spinta di `main` con `REVIEW_GATE_OK=1`, perché il guard su `main` che lo strumento installa la rifiuterebbe anche su un
remoto vuoto. Esegui le due righe nell'ordine, e non aggiungere `--push` alla prima. Stampa anche la riga che il passo 1
di `onboarding.md` deve avere per clonare il repo nuovo col nome giusto: aggiungila se manca. Le spinte successive di
`main` passano dal review gate come prima, salvo i bypass che il kit dichiara caso per caso.

## 2026-11-25 (centottantaseiesimo giro: una pagina dei problemi comuni, e `triage.json` serve anche alla cura)
### Il passo «Il materiale in ingresso» dell'onboarding chiede invece di dedurre

**ISTANZE**: `onboarding.md` è cambiato, e il suo footer porta `2026-11-25.1`; `scripts/template-check` lo segnala indietro
finché la copia dell'istanza non lo riprende.

- **`onboarding.md`, passo 12**: il passo si apriva con `ls triage.json` e leggeva la presenza del file come «questa istanza
  fa triage». Il file serve anche alla skill di cura, che ci legge lo strato curato di ogni repo, quindi c'è anche in
  un'istanza che cura le pagine e non triagia: chi si onboardava creava lo staging e installava la skill di triage per un
  flusso che l'istanza non usa. Adesso il passo manda a chiedere a chi onboarda se l'istanza fa triage e dove sta il suo
  manifest.
- **`onboarding.md`, passo 11**: diceva che chi cerca una skill del plugin col nome senza prefisso non la trova. Con
  il plugin caricato, `/llm-wiki-setup` digitato in una sessione diventa da solo `/kb:llm-wiki-setup` e parte
  (misurato con la CLI 2.1.322): il passo adesso dice che il nome senza prefisso funziona lo stesso. La stessa frase
  è corretta nel README di kb-kit.
- **Se la tua istanza cura le pagine con la skill di cura e non ha `triage.json`**, la skill si ferma e `curate-page` esce 2
  con `nessun manifest`: il file va scritto nella radice dell'umbrella, prima del primo giro di cura. Forma e chiavi sono
  nella reference del manifest della skill di triage.

### Il dominio dell'org nella tabella dei key holder non chiede di cambiare tier

**ISTANZE (manuale)**: chi ha seguito alla lettera il passo 7 della guida dell'owner può aver riscritto il `.kit-tier` di un
repo da `tier: private` a `tier: public` per far passare la riga di un key holder. Su un repo `tier: private` quella riga
passava già, e il cambio ha acceso su quel repo i rilevatori di indirizzi email e IPv4, sui cloni di tutti. Dalla radice
di ogni repo dell'istanza:

```sh
git log --oneline -p -- .kit-tier
```

Il commit che cerchi è quello con le righe `-tier: private` e `+tier: public`. Se ha portato il
tier da `private` a `public` solo per quella riga, si riporta la riga `tier:` a `private` con un commit che
tocca solo `.kit-tier`. Se il repo è `public` per scelta, la riga `allow:` resta, ed è la forma giusta.

## 2026-11-25 (centottantacinquesimo giro: con che nome arrivano le skill del plugin, e che cosa salta i controlli del kit)
### Le skill del kit dal plugin, e le scritture che saltano i controlli

**ISTANZE**: due documenti dell'umbrella sono cambiati, `onboarding.md` e `clone-update.md`, e il footer di entrambi porta la
data di oggi; `scripts/template-check` li segnala indietro finché la copia dell'istanza non li riprende.

- **`onboarding.md`, passo 11**: le skill engine arrivano, per chi lavora con Claude Code, dal suo plugin, con due comandi e la
  sorgente che dà chi onboarda. Il passo dice con che nome compaiono (`kb:llm-wiki-triage` e le altre, col prefisso del
  plugin), quando si vedono (in una sessione nuova, o dopo `/reload-plugins`), come si verifica (`claude plugin list`) e come si
  aggiorna (`claude plugin update kb@kb-kit`). Chi lavora con un altro agente resta sulla strada del clone del kit.
- **`onboarding.md`, passo 12, punto b**: chi ha installato il plugin ha già la skill di triage, e il punto è fatto; il clone e
  i link restano per chi non lo usa, e il passo 11 dice in quali cartelle del kit stanno le altre tre skill.
- **`onboarding.md`, passo 8**: i controlli che il passo attiva guardano solo le scritture che passano da quel clone. Una
  modifica dal sito del forge, dalla sua app, via API, da un server MCP con permesso di scrittura, o da un clone su cui il passo
  non è fatto non ne incontra nessuno, e dove il forge non protegge `main` ci atterra direttamente: si scrive dai cloni su
  cui sono fatti il passo 8 e il 9. Misurato su un'istanza di prova: dallo stesso repository, un clone con i due passi fatti
  rifiuta un commit con una chiave privata e un push su `main`, un clone fresco li accetta tutti e due, e il solo passo 8
  rifiuta la chiave e lascia passare il push.
- **`clone-update.md`, passo 11**: le skill dal plugin non le aggiorna il pull dei repo e non le vede il ciclo su
  `~/.claude/skills`, che prima concludeva «non hai installato nessuna skill» anche a chi le aveva dal plugin. Il passo dice il
  comando che le aggiorna.

## 2026-11-25 (centottantaquattresimo giro: `template-check` non si ferma più su un file che non è un file regolare, e un link col NUL nel testo non lo fa più cadere)
### Che cosa dice `template-check` di un file che non è un file regolare, e di un link col NUL nel testo

**ISTANZE (manuale)**: non c'è niente da ricopiare; cambia che cosa lo strumento dice, e il suo codice d'uscita, in stati
che prima lo fermavano o lo facevano cadere.

- **Una FIFO o un terminale al posto di un file che lo strumento legge, o un link a uno dei due dove lo strumento lo
  segue** (un markdown di una skill, un file spedito, una regola, il `settings.json`, un hook, un file versionato
  qualunque): prima lo strumento restava fermo senza rispondere. Adesso quel file non si legge, e lo dicono le `Nota` che
  c'erano già per un file che non si legge, con la causa dove la riga la porta («non è un file regolare (una FIFO)»); un
  socket, che non si apre, porta la sua. Un link senza bit al posto di un file versionato lo consegna il prossimo commit,
  e lo dice il `DIVERGE` dove il template spedisce un file. Un **device** si legge com'è fino a un mega: un link a
  `/dev/null` resta un file vuoto, come prima; uno a `/dev/zero`, che prima si leggeva finché finiva la memoria (uscita 1
  con una traceback), adesso non si legge.
- **Un file versionato in quello stato che nessun altro controllo legge** (un link al suo posto, solo dove un clone riceve
  il file dell'indice: altrove il prossimo commit consegna il link) lo dice una `Nota` nuova, che conta: «… sul disco
  non si legge (…): i segnaposto che porta non sono stati cercati». La stessa riga esce per una **cartella vuota** al posto
  di un file versionato col bit skip-worktree o assume-unchanged o fuori dai pattern della sparse checkout, e per una
  cartella anche piena dove il prossimo `git add -A` non parte: lì un clone riceve il file dell'indice, coi suoi segnaposto. Un file che non si legge per
  un'altra ragione (permessi, codifica), o una cartella dove il prossimo commit toglie il file, resta saltato in silenzio da
  quella ricerca, come prima.
- **Dove è git a fermarsi**: un `.gitignore` o un `.gitattributes` che è una FIFO in una cartella dell'istanza (un
  `.gitattributes` anche in una cartella che si attraversa e non si elenca), o `.git/info/exclude`, e accanto a lui il file degli attributi e quello dei
  pattern della sparse checkout, che sono una FIFO, anche dietro un link. Se ce n'è uno, lo strumento lancia i comandi di git che su loro restano appesi (anche la domanda sugli
  attributi dei file cifrati o cambiati della loro cartella, che lo strumento fa), con dieci secondi di tempo ciascuno; se uno non
  risponde, prima di chiedere qualunque altra cosa a git lo dice con una `Nota` sola ed esce 3:
  «git non risponde su questa istanza (`…` è fermo dopo 10 secondi), e fra i file che git può aprire questi sono una FIFO:
  … (quale lo fermi non si è misurato). Nessun controllo dell'istanza è stato eseguito: togli quelli che non servono, o
  rimettili come file regolari, e rilancia.» Se rispondono (una FIFO in una cartella ignorata, in un repo annidato, o dove git non la apre),
  prosegue come prima. Un `.gitmodules` che è una FIFO non si dà più a `git config`: vale come assente, e decidono l'indice o
  HEAD.
- **Un link versionato il cui testo nell'indice porta un byte NUL**: prima una traceback (`ValueError: embedded null
  byte`) e uscita 1. Git, in un clone, scrive quel link troncato al NUL, quindi il testo dell'indice non è ciò che un
  clone riceve, e lo strumento non lo segue più. Dove un controllo è passato per quel link e un clone riceve l'indice (il
  link ha il bit skip-worktree o assume-unchanged, sta fuori dai pattern della sparse checkout o git non sa dire se ci stia,
  il prossimo `git add -A` non parte, o `core.symlinks` è spento e sul disco c'è il file col testo dell'indice), una `Nota` nuova, che conta, lo dice;
  dove decide il disco, il prossimo commit consegna il link del disco, e lo strumento non dice niente. Il link
  `.agents/skills` col NUL esce `DIVERGE`, come prima. Uno stato cambia in meglio: un link senza bit il cui testo comincia
  col NUL faceva dire `MANCA` («nessun clone lo riceve») dei file a cui porta, che invece un clone riceve.
- **Che cosa resta fuori**, e dove è segnalato: i file interni di git o di un repo annidato che sono una FIFO, i file che
  la configurazione nomina, un `.gitignore` FIFO in una cartella che non si elenca, e un link a `/dev/zero` al posto del
  file degli attributi di git (git si ferma, o legge senza fine, e con lui lo strumento); un `.gitattributes` FIFO sopra un file nuovo, non ancora versionato, che ferma il tuo `git add
  -A` mentre lo strumento esce 0; un link col NUL in testa, che fa fallire il checkout di ogni clone, uno assoluto col NUL e
  col bit, che fa uscire un `RESIDUO` che nessun clone riceve, e il `DIVERGE` di `.agents/skills` dove il testo troncato al
  NUL è proprio il link del template; un markdown versionato come link su un clone con `core.symlinks` spento.

## 2026-11-24 (centottantatreesimo giro: `template-check`, il commit che non parte: le cause che lo fermano, e una `Nota` che lo dice)
### Che cosa dice `template-check` quando il prossimo commit non può partire

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice, e anche il suo codice d'uscita.

- **Una `Nota` nuova, che conta**: «in questo clone il prossimo git add -A non parte (…)», con la causa e, dove ce n'è
  uno, il path che la porta. Finché la causa resta, un commit consegna ciò che git ha già registrato: le modifiche sul
  disco e i file non versionati non arrivano a nessun clone, e la `Nota` dice che ciò che lo strumento legge dal disco non
  è stato confrontato con ciò che i clone ricevono (dove lo fa, lo dice il punto sul `MANCA BLOCCO` qui sotto). Un'istanza altrimenti in regola, con un repo
  annidato vuoto in una cartella non ignorata, prima usciva 0 e adesso esce 3: è vero, perché il prossimo `git add -A`
  si ferma, e la riga dice che cosa togliere.
- **Le cause che riconosce adesso, oltre al repo annidato senza commit.** Un repo annidato al posto di un file o di un link
  che git versiona, anche con un bit; uno il cui HEAD `git add` non sa risolvere (in un altro formato degli oggetti, di
  una versione o con un'estensione che git non conosce, con un tag o un ramo che si chiama `HEAD` e nessun commit); uno
  con una configurazione che git non sa analizzare; un file non versionato, o versionato e cambiato, che non si apre, o che
  sul disco non è né un file né un link (un file di un altro utente che da qui non si apre non conta: il `git add` di
  chi possiede il clone può leggerlo); un file nuovo in una cartella che si elenca e non si attraversa; un nome di file che git rifiuta (`git~1`, `.GIT`); un repo annidato già
  registrato che git non riesce a leggere; il file dei pattern della sparse checkout che c'è e non si legge, con cui git
  non esclude niente. E `add.ignoreErrors` passato per l'ambiente (`GIT_CONFIG_COUNT`, `GIT_CONFIG_PARAMETERS`), che il
  tuo `git add` legge: vero, il commit parte per le cause che sono errori, non per quelle che lo fanno morire (una
  configurazione che git non sa analizzare, un gitlink che non legge, un file nuovo in una cartella che si elenca e non si
  attraversa); con un valore che non è vero o falso, no, e nemmeno con una configurazione d'ambiente che git non sa
  analizzare, che la riga nomina come tale. Tutte le domande che lo strumento fa a git per questo controllo usano la
  configurazione del tuo ambiente, per esempio un `core.excludesFile` passato così.
- **E un caso che prima si sbagliava nell'altro verso**: un repo annidato con un commit e la configurazione senza permessi
  di lettura, che `git add -A` aggiunge, contava come un commit che non parte.
- **Il `MANCA BLOCCO` di una skill che il disco carica**, in quello stato, si decide sul testo che riceve un clone: un
  file che per git è cambiato, o tolto dal disco, si legge come lo porta git; uno uguale per git dal disco, anche quando i
  suoi byte non sono quelli che git registra (un filtro, git-lfs, git-crypt con la chiave); uno che git non versiona non
  conta. Prima un blocco tolto da una skill solo sul disco usciva mancante, e uno scritto solo sul disco contava trovato.
  Dove il testo che riceve un clone non si legge da qui (cifrato, non UTF-8, una voce in conflitto, un file cambiato con
  un filtro), si legge il disco, come prima.
- **I residui, invece, si leggono ancora dal disco** in quello stato: un blocco vecchio solo sul disco esce da togliere,
  e uno che git porta e il disco non ha più non esce. È una lettura che resta da fare.
- **Le righe del `MANCA BLOCCO`** rimandano alla `Nota` che nomina la causa, invece di una causa vuota, o di un rimedio
  che chiedeva di ricopiare un blocco senza dire che, se sta già in un file sul disco, togliere la causa può bastare: si
  rilancia lo strumento prima di ricopiarlo (non basta se quel file è ignorato, fuori dai pattern o porta un bit). Dove a
  decidere è anche un bit, o un pattern della sparse checkout, nominano quello, come prima.
- **Che cosa lo strumento non vede, e dice qui**: un filtro `required` che fallisce, `core.safecrlf`, un
  `working-tree-encoding` che non converte (servirebbe eseguire i comandi di chi usa il clone); un valore di
  configurazione che fa morire `git add` per altro (`color.ui`, `core.sharedRepository`); il lucchetto dell'indice preso
  da un altro git, o una `.git` in cui chi lancia lo strumento non può scrivere, che dipendono da quando e da chi lo
  lancia; un commit che non parte anche dopo un `git add -A` riuscito (voci in conflitto, un `HEAD` rotto, un valore di `diff.*`
  che git non sa leggere); un repo
  annidato già registrato il cui HEAD non ha più un commit; un `.git/info/exclude` che non è un file; con
  `core.ignorecase` acceso, due file nuovi che differiscono solo per le maiuscole; dietro un link di una skill (cambiato sul disco, o
  col bersaglio tolto), e nei documenti fuori dalle skill come il `CLAUDE.md`, in quello stato il `MANCA BLOCCO` si
  decide ancora sul disco. E
  la sparse checkout accesa o spenta solo dall'ambiente (`GIT_CONFIG_PARAMETERS`) lo strumento non la vede, come prima. E, come prima, su un git che non risponde a `check-rules` con la
  sparse checkout accesa, un repo annidato o un file di cui non si sanno dire i pattern non conta.
- **Correzioni alla voce del giro 182** (il repo annidato senza commit fuori dalla sparse checkout): un repo annidato che `git rev-parse` non sa leggere non è uno che `git add
  -A` «spesso aggiunge»: con una versione o un'estensione che non conosce si ferma sempre, anche con un commit, e con la
  configurazione chiusa lo aggiunge solo se ha un commit. Lo strumento non lo chiede più a `rev-parse`. E le correzioni
  dopo la prima versione di quel giro non toccavano solo chi ha impostato `add.ignoreErrors`: cambiavano anche il verdetto
  su un HEAD verso un oggetto che manca, su un repo di un altro proprietario e su una reinclusione di sola cartella.

## 2026-11-24 (centottantaduesimo giro: `template-check`, il repo annidato senza commit fuori dalla sparse checkout)
### Che cosa dice `template-check` di un repo annidato senza commit fuori dalla sparse checkout

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un repo annidato senza commit fuori dai pattern della sparse checkout**: `git add -A` esce con un avviso e aggiunge
  tutto il resto, ma lo strumento lo contava come un commit che non può partire, se la sparse lo escludeva con un pattern
  di sola cartella (`!/qq/`) o in modalità cone, che è quella predefinita. Un blocco vecchio non committato in una skill
  usciva 0, e un blocco del kit che stava solo in un markdown non committato usciva mancante, mentre un clone li riceve
  tutti e due. E al rovescio: un repo annidato che la sparse riammette con un pattern di sola cartella (`!/qq`, poi `/qq/`)
  ferma davvero `git add -A`, e lo strumento lo contava come un commit che parte: un blocco vecchio non committato usciva da
  togliere, e uno del kit contava trovato, con uscita 0. Adesso il repo annidato si chiede a git come cartella, e risponde
  come `git add -A`.
- **`add.ignoreErrors`** (o la forma vecchia `add.ignore-errors`, vince l'ultima che git legge): con un repo annidato senza
  commit `git add -A` esce 1 e aggiunge il resto, e il commit parte; se però il repo annidato ha un `.git/config` che git
  non riesce ad analizzare, si ferma lo stesso. Con un valore che non è vero o falso (`maybe`) `git add -A` si ferma
  leggendolo e non aggiunge niente, repo annidato o no. Lo strumento adesso lo sa in tutti e tre i casi.
- **Che cosa resta com'era**: su un git che non risponde a `check-rules`, con la sparse checkout accesa e il suo file dei
  pattern presente, lo strumento non sa dire se un repo annidato senza commit fermi `git add -A`, e lo conta come un commit
  che parte. E un repo annidato che `git rev-parse` non sa leggere (una versione o un'estensione che non conosce, un
  `.git/config` senza permessi di lettura, un valore non booleano nella sua config) `git add -A` spesso lo aggiunge: lo
  strumento lo conta fermo come prima, salvo un repo annidato reincluso da un pattern di sola cartella, dove prima lo
  contava partito e ancora lo conta così se la sua config si legge.
- **E un caso che prima si sbagliava**: un repo annidato con un commit il cui oggetto manca, o di un altro proprietario,
  che `git add -A` aggiunge. Lo strumento lo contava come un commit che non parte: un blocco vecchio che un clone riceve
  usciva 0, e uno del kit mancante. Adesso legge HEAD come fa `git add`.

## 2026-11-24 (centottantunesimo giro: `template-check`, un link cambiato sul disco vale com'è sul disco anche per le cartelle che una skill raggiunge, e il commit che non può partire)
### Che cosa dice `template-check` di un link cambiato sul disco, di una cartella che solo il disco ha, e di un clone in cui il prossimo commit non può partire

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un link di una skill cambiato sul disco senza `git add`**, o una skill che è un link, ricollegata: lo strumento
  leggeva la cartella a cui arriva il link com'era in git. Un blocco del kit che stava solo lì contava trovato, mentre
  dopo il prossimo commit un clone riceve l'altra cartella e il blocco no; un blocco vecchio lì usciva da togliere,
  anche se nessun clone lo caricherà; e in una skill che il disco non carica un blocco vecchio nella cartella nuova
  usciva 0. Adesso la cartella è quella che il prossimo `git add -A` consegna: un pezzo alla volta, com'è sul disco,
  salvo i pezzi col bit, o fuori dai pattern, o di cui git non sa dire i pattern, che un clone riceve come sono in git. Cambia così anche un link più avanti
  nella stessa strada, e un pezzo della strada che non è un link e sul disco è cambiato: un file diventato una
  cartella, una cartella diventata un link.
- **Una cartella che git non porta affatto**, raggiunta da un link di una skill, con dentro un markdown che il prossimo
  `git add -A` aggiunge: i blocchi del kit lì uscivano mancanti, col rimedio di ricopiarli, mentre un clone li riceve.
  Adesso si leggono. Un markdown ignorato no. Lo stesso per una skill che è un link verso una cartella che git non
  porta: conta se il prossimo `git add -A` ne consegna lo `SKILL.md`.
- **Un link che git non versiona**, dentro una skill che il disco non carica: il prossimo `git add -A` lo aggiunge e un
  clone lo segue, e un blocco vecchio nella cartella a cui porta usciva 0. Adesso esce. Un link ignorato no.
- **Lo `SKILL.md` di una skill la cui strada passa per un link cambiato senza `git add`, e più avanti per un link col
  bit**: lo strumento seguiva la strada tutta com'era sul disco, anche oltre il link col bit, che un clone riceve com'è
  in git. Una skill che dopo il prossimo commit nessun clone carica (per esempio perché la strada torna su se stessa)
  contava caricata, e un blocco vecchio lì usciva da togliere. Adesso la strada si segue come la consegna il prossimo
  `git add -A`; vale anche per lo `SKILL.md` stesso cambiato sul disco (salvo dove git non sa dire i suoi pattern, e
  per un link assoluto, che resta com'era), e per una skill che il disco carica. Dove il
  disco la carica e un clone no perché lo `SKILL.md` stesso è cambiato sul disco, la sezione dei file mancanti nomina il
  link col bit, col rimedio di metterlo in staging, come prima; con lo `SKILL.md` com'è in git nessuna riga lo dice.
- **Un repo annidato senza commit, dentro i pattern della sparse checkout e non ignorato**: `git add -A` esce con un
  errore e non aggiunge niente, nemmeno i file fuori da quel repo. Lo strumento contava aggiunti i markdown non versionati
  di una skill che un clone riceve: un blocco del kit che stava solo lì contava trovato, con uscita 0, e un blocco vecchio
  usciva da togliere. Adesso, dove `git add -A` non parte, un file non versionato non conta, e un link o un file che git
  porta valgono com'è in git: il prossimo commit consegna quello. Restano letti dal disco i testi che la ricerca dei
  residui legge lì, cambiati o tolti, e in una skill che il disco carica i suoi markdown; e le righe che danno la causa
  di un blocco mancante non nominano il repo annidato. Un file che git non riesce a leggere ferma `git add -A` allo
  stesso modo, e lo strumento non lo vede.
- **Che cosa resta com'era**: un link col bit, fuori dai pattern, o non versionato e ignorato, che sul disco porta a
  un'altra cartella, in una skill che il disco carica,
  si legge ancora sul disco (un blocco del kit che stava solo dal lato del disco conta trovato, e un blocco vecchio lì
  esce da togliere); e una skill che il disco carica, e legge dal disco un file che `git add -A` non consegna, conta
  ancora quel testo. E su un git che non risponde a `check-rules`, con la sparse checkout accesa, un link cambiato sul
  disco o una cartella che solo il disco ha si leggono com'è in git: un blocco vecchio che un clone carica esce 0, un
  blocco del kit che riceve esce mancante.
- **Correzioni alla voce del giro precedente**: un repo annidato mai registrato, «che `git add -A` rende un riferimento
  vuoto», vale se quel repo ha un commit (senza, vale il punto qui sopra); un markdown la cui strada esce dall'istanza
  «si legge sul disco» se sul disco c'è lo stesso link che porta git, e con il link col bit tolto dal disco esce la
  `Nota` dei file esclusi, che conta; un appunto non committato in una cartella che una skill raggiunge per un link esce
  da togliere se quella cartella sta sotto `.claude/skills/`, e fuori resta la `Nota` sul link a una cartella del repo
  fuori dalle skill.

## 2026-11-24 (centottantesimo giro: `template-check`, i markdown che un clone riceve letti tutti come li consegna il prossimo commit, e la skill contata ricevuta per i pattern incerti)
### Che cosa dice `template-check` dei markdown che un clone riceve e la ricerca sul disco non legge

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **I markdown di una skill che un clone riceve e il disco non carica, con lo `SKILL.md` fuori dal disco**, e quelli
  tolti dal disco col bit o fuori dai pattern: si leggevano dall'indice, seguendo la catena che l'indice porta. Un blocco
  del kit che dopo il prossimo commit non arriva (il file in fondo alla catena tolto dal disco senza `git add`, o un link
  della catena cambiato verso un file che il blocco non lo porta) usciva 0 senza una riga; nel verso opposto, un blocco
  che arriva usciva `MANCA BLOCCO`. Adesso si leggono come li consegna il prossimo `git add -A`, come quelli di una skill
  con lo `SKILL.md` sul disco dal giro precedente. Un markdown tolto dal disco di cui non si sa dire che testo riceva un
  clone lo nomina la `Nota` dei file esclusi, come prima. Uno la cui strada esce dall'istanza si legge sul disco, se i
  pezzi dentro l'istanza li consegna `git add -A`, dove prima usciva la `Nota` sul file.
- **I markdown di una cartella che una skill raggiunge per un link e che la ricerca sul disco non legge** (la skill non
  si carica dal disco, o il link non c'è): si leggevano dall'indice, e un file cambiato sul disco o non ancora versionato
  dava un `MANCA BLOCCO` falso, o un blocco tolto sul disco taceva. Adesso come li consegna il prossimo `git add -A`. Un
  link verso un file fuori dall'istanza si segue sul disco, come prima: un clone con la stessa disposizione lo raggiunge,
  purché `git add -A` consegni i pezzi della strada dentro l'istanza (un link non versionato e ignorato la rompe).
  **Dove resta com'era**: una cartella che nessun file versionato porta, a cui il link arriva solo sul disco, non la
  legge nessuno, e un blocco che sta lì esce `MANCA BLOCCO`.
- **Un markdown che git non versiona dentro una skill che un clone riceve e il disco non carica**, o in una cartella che
  una skill così raggiunge per un link, o il bersaglio non versionato di un link versionato: per i blocchi del kit un
  appunto così non lo leggeva nessuno, e un blocco che stava lì usciva `MANCA BLOCCO` (il bersaglio di un link versionato
  dava la `Nota` dei file esclusi, o si leggeva già); per i blocchi residui si saltavano tutti e due, perché «nessun clone
  lo riceve con ciò che git porta oggi». Il prossimo `git add -A` lo aggiunge, e un clone lo riceve con la skill. Adesso
  conta per tutti e due, come in una skill che il disco carica: **un appunto non committato con un blocco vecchio, dove
  prima l'uscita era 0, esce `RESIDUO`**. Non conta se `git add -A` non lo aggiunge: ignorato, fuori dai pattern della
  sparse checkout, o in una cartella non versionata che ha un suo `.git` (un repo annidato mai registrato, che `git add -A`
  rende un riferimento vuoto). **Dove resta com'era**: un link a una cartella che git non versiona, dentro una skill così,
  non lo segue nessuno, e un residuo dietro di lui tace, anche se `git add -A` aggiunge il link. Su un git che non risponde a `check-rules`, dove non si sa se stia fuori dai pattern, il residuo esce,
  nella direzione dell'allarme, e un blocco del kit che sta solo lì ha la `Nota` «forse», che conta.
- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41), **una skill contata ricevuta solo
  perché git non sa dire i pattern** della sua catena (lo `SKILL.md`, un suo link o il file in fondo, senza bit, diversi
  dal disco o non versionati): un blocco del kit in un suo altro markdown, o in una cartella che la skill raggiunge per un
  link, contava trovato, e un blocco che i clone perdono usciva 0, cioè «pulito». Adesso, dove per quei pattern un clone
  forse non apre lo `SKILL.md` delle skill che consegnano quel file, e nessun'altra skill lo consegna per certo, un
  blocco che sta solo lì esce con la `Nota` «forse», che conta; dove ogni strada apre uno `SKILL.md`, il verdetto resta
  quello del testo. **Una correzione alla
  voce del giro precedente**: le frasi «nella direzione dell'allarme» e «invece del silenzio con uscita 0» non valevano
  in questo stato, e valgono da qui.
- **Un markdown che una skill riceve sotto una cartella che il disco non apre** si legge com'è nell'indice: `git add -A`
  non vede il disco lì dentro, avvisa e lascia la voce com'era, quindi un clone riceve il testo dell'indice. Prima, in una
  skill di cui il disco non apre lo `SKILL.md`, usciva una seconda `Nota` sul file accanto a quella sulla cartella, e la
  stessa causa contava due controlli non eseguiti; adesso la `Nota` è una, sulla cartella.
- **Una seconda correzione alla voce del giro precedente**: «un markdown della skill che git non porta affatto resta non
  letto» e «con lo `SKILL.md` della skill fuori dal disco resta com'era» non valgono più, per le due voci qui sopra; e il
  conto delle misure in cui il `MANCA BLOCCO` spariva senza una `Nota`, sceso a nessuna, valeva dentro quella matrice,
  dove il blocco non stava mai in un altro markdown della skill: fuori c'era lo stato corretto qui sopra. E «dove non si
  sa dire che testo riceva un clone (la strada passa per una cartella che il disco non apre ...), la `Nota` sul file»
  non vale più per il file stesso sotto una cartella chiusa, che si legge dall'indice.

## 2026-11-24 (centosettantanovesimo giro: `template-check`, i rami della skill ricevuta rimasti al solo disco, e il rimedio di un link cambiato)
### Che cosa dice `template-check` di un link cambiato sul disco, e di una skill che il disco legge e un clone forse no

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un link sulla strada di un markdown, cambiato sul disco senza `git add`**, verso una strada che arriva, mentre
  quella di git arriva a un file che non c'è (o non può esserci, oltre un file): il `MANCA` resta, perché senza mettere
  il link in staging un clone non riceve il file, ma il rimedio diceva di aggiungere a git il file a cui arriva il link
  di git, che non esiste. Adesso dice di mettere in staging il link com'è sul disco, col comando (e il bit da togliere
  prima, se c'è), e, se il file a cui arriva il disco non è ancora versionato, di aggiungere poi quello, insieme a ogni
  altro pezzo non versionato che lo segue sulla stessa strada (un link e il file a cui arriva, in un giro solo). Vale
  anche per una skill che è un link, cambiata sul disco verso una skill vera. Se la strada del disco arriva fuori
  dall'istanza, la riga non dice quale delle due forme sia giusta: un clone in un'altra cartella non riceve niente per
  quella strada. **Dove resta il rimedio di prima**, quello che propone il file di git che non esiste: se il primo pezzo
  non versionato della strada del disco è un link in mezzo, e non il file, o se il link del disco ha un percorso
  assoluto, o è relativo ed esce dall'istanza per rientrarci per nome.
- **Un link a una cartella sulla catena dello `SKILL.md` di una skill, cambiato sul disco senza bit**: lo strumento
  diceva che non si sa dove porti la catena, e contava la skill ricevuta, quindi un `RESIDUO` usciva su una skill che
  nessun clone carica. Adesso segue la strada come la consegna il prossimo `git add -A`, anche dove un pezzo di quella
  strada fuori dai pattern manca dal disco con la sua cartella, o con la cartella della skill esclusa per intero dalla
  sparse checkout; se lì una cartella non si apre, la `Nota`. **Dove
  sbaglia**: su un git che non risponde a `check-rules`, dove un pezzo tolto su quella strada può stare fuori dai
  pattern, esce il `RESIDUO` anche dove nessun clone carica la skill, nella direzione dell'allarme.
- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41), uno `SKILL.md` fuori dai pattern
  cambiato sul disco in un'altra cosa: lo decideva il solo disco, e un residuo vero usciva 0. Adesso la skill è ricevuta
  se la riceve uno dei due lati, come gli altri pezzi di cui git non sa dire i pattern. **Dove sbaglia, e verso dove**:
  dove nessun clone carica la skill, perché lo `SKILL.md` sta dentro i pattern o perché la catena di git passa per un
  pezzo tolto di cui git non sa dire i pattern, esce il `RESIDUO` dove un git recente tace; e se la strada di git passa per una cartella che non si apre, la `Nota`, con la ricerca dei blocchi del kit
  che si dice incompleta. È la direzione dell'allarme, come per gli altri pezzi.
- **I markdown di una skill il cui `SKILL.md` c'è sul disco ma per il disco non apre, e che un clone riceve** (lo
  `SKILL.md` fuori dai pattern, per esempio, con la catena che passa per un link a una cartella o arriva a un file non
  ancora versionato): il testo dello `SKILL.md` non si leggeva, e ogni `MANCA BLOCCO` dell'istanza taceva senza una riga,
  anche su un git recente; e gli altri markdown si leggevano dall'indice anche dove il disco li aveva cambiati. Adesso il
  testo di ciascuno si legge come lo consegna il prossimo `git add -A`, che è lo stesso criterio con cui lo strumento, nello
  stesso stato, decide che un clone riceve la skill e ne cerca i blocchi residui: un link o un file cambiato sul disco
  senza `git add` vale com'è sul disco, e un file non ancora versionato che `git add -A` aggiunge, sulla strada di un
  markdown che git porta, conta, perché il clone che riceve la skill riceve anche lui (un markdown della skill che git
  non porta affatto resta non letto, come per i blocchi residui). Prima un blocco del kit che stava lì usciva `MANCA BLOCCO`, accanto al `RESIDUO`
  della stessa skill. Un link col bit, o fuori dai pattern, diverso sul disco o tolto dal disco, un clone lo riceve com'è
  in git, e da lì si segue la sua strada. Un file cifrato su quella
  strada si legge come lo legge un clone: con la chiave il testo del disco (ma col bit, o fuori dai pattern, un clone riceve l'indice, che non si decifra da qui, e non si sa), senza la chiave vale la regola dei cifrati,
  con la sua `Nota`, che non conta, se il file cifrato è l'unica cosa che un clone può ricevere (accanto a un'altra
  possibilità, la `Nota` che conta). Dove non si sa dire che testo riceva un clone (la strada passa per una cartella che il disco
  non apre, o il file non si legge), la `Nota` sul file, che conta. Su un git che non risponde a `check-rules`, dove un pezzo
  di quella strada può essere diverso sul disco o un file non versionato può stare fuori dai pattern, un clone riceve un
  testo o l'altro, o niente: se il blocco non sta in nessuno dei due esce `MANCA BLOCCO`, se sta in quello incerto la
  `Nota`, che conta, invece del silenzio con uscita 0. Con lo `SKILL.md` della skill fuori dal disco resta com'era.
- **Una skill che il disco legge intera, di cui non si sa se un clone la riceva** perché la strada di git arriva in una
  cartella che non si apre: la `Nota` diceva che il bersaglio del link dello `SKILL.md` non si raggiunge, mentre sul disco
  si raggiunge. Adesso nomina la strada che un clone riceve e il path che non si raggiunge. La ricerca dei blocchi del
  kit resta dichiarata incompleta, e un blocco che manca non esce `MANCA BLOCCO`: il testo che un clone riceve sta dove
  il disco non arriva, e il blocco può stare lì.
- **Una correzione alla voce del giro precedente**, che diceva il cambiamento solo per il file fuori dai pattern: lo
  stesso giro aveva cambiato, nella direzione giusta, anche il verdetto di una catena il cui file in fondo, col bit
  assume-unchanged o skip-worktree, è tolto dal disco dietro un link non ancora versionato. Un clone carica la skill, e il
  `RESIDUO` esce, dove prima taceva.

## 2026-11-24 (centosettantottesimo giro: `template-check`, la strada che un clone riceve dove git non sa dire i pattern o il disco non la apre)
### Che cosa dice `template-check` dove git non sa dire i pattern, e dove il disco non apre la strada che un clone riceve

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41, come il git di Apple alla
  2.39), con la sparse checkout accesa, un link della catena di uno `SKILL.md` cambiato sul disco senza bit: fuori dai
  pattern il prossimo `git add -A` non lo consegna e un clone riceve quello di git, dentro sì, e lì non si distingue.
  Lo strumento lasciava decidere il disco, e se dal disco la skill non si apriva un residuo vero usciva 0. Adesso la
  skill è ricevuta se la riceve uno dei due lati, il disco o git; per un link a una cartella si chiede al disco se
  apre lo `SKILL.md` per la sua strada, salvo dove la catena di git è rotta, che resta «non si sa» come prima; e lo
  `SKILL.md` stesso cambiato sul disco vale così solo dove la catena passa per un link di cui git non sa dire i
  pattern. **Dove sbaglia, e verso dove**: con il link dentro i pattern, o con un link a una cartella sulla catena
  rotta, dove nessun clone carica la skill, esce il `RESIDUO` (o la `Nota`, se dal lato di git una cartella non si
  apre) dove un git recente tace. È la direzione dell'allarme, come per il file.
- **Un pezzo della strada tolto dal disco senza bit, di cui git non sa dire i pattern**, dietro un link col bit:
  lo strumento lo leggeva cancellato, e un residuo vero usciva 0 (la regressione del giro precedente). Adesso conta
  ricevuto, nella direzione dell'allarme: con il pezzo tolto dentro i pattern, dove nessun clone carica la skill, esce
  il `RESIDUO` dove un git recente tace. E su ogni git: una catena che arriva, per un link non ancora versionato che il
  prossimo `git add -A` consegna, a un file tolto dal disco ma fuori dai pattern (che un clone riceve com'è in git)
  usciva 0; adesso esce il `RESIDUO`. Non ancora se a mancare dal disco è una cartella intera esclusa dai pattern.
- **Una catena che passa per un link col bit e arriva, dal lato di git, a una cartella che il disco non apre**: lo
  strumento la contava ricevuta, perché la strada del disco si apriva, e usciva un `RESIDUO` su una skill che forse
  nessun clone carica. Adesso esce la `Nota` sul bersaglio che non si raggiunge, che conta, salvo che la cartella
  chiusa stia dietro un link senza bit in mezzo alla strada di git, dove il `RESIDUO` resta. Lo stesso con lo
  `SKILL.md` sul disco che il disco apre per un'altra strada. Il rovescio: con lo `SKILL.md` col bit tolto dal disco e
  la cartella chiusa sulla strada del disco, mentre un clone segue git per una strada tutta aperta, usciva la `Nota` al
  posto del `RESIDUO`; adesso il `RESIDUO`. Con lo `SKILL.md` sul disco resta la `Nota` accanto al `RESIDUO` di prima.

## 2026-11-23 (centosettantasettesimo giro: `template-check`, una cartella chiusa che nessuno nominava, e un link a cartella in mezzo al path)
### Che cosa dice `template-check` di una cartella chiusa dietro una skill, e di un link a una cartella in mezzo al path

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Una skill che il disco carica e nessun clone riceve** (a decidere è l'indice di git, e lì la sua catena non porta
  a niente), con un link a una cartella dentro la quale una sottocartella non si apre: lo strumento usciva 0 senza
  nessuna riga, mentre lì non aveva guardato se i markdown della skill arrivano ai clone. Adesso esce una `Nota` su
  quella cartella, che conta (uscita 3). Lo stesso se a non aprirsi è la cartella stessa a cui porta il link, o una
  cartella sopra di lei, o se ci si arriva per un'altra skill che è un link alla prima. Una cartella che legge anche
  una skill ricevuta ha la `Nota` di quella, una volta sola. Una cartella chiusa direttamente nella skill ha la sua `Nota`
  di prima, una volta sola.
- **Una skill il cui `SKILL.md` sul disco è il link che git porta, e lì non porta a niente**, mentre in git la sua
  catena arriva a un file in una cartella che il disco non apre: il prossimo `git add -A` può consegnare quel file, e un
  clone caricare la skill. Lo strumento usciva 0 senza righe. Adesso esce la `Nota` sul link il cui bersaglio non si
  raggiunge, che conta, come quando lo `SKILL.md` porta il bit ed è tolto dal disco. Se quel file `git add -A` non lo
  prenderebbe comunque, perché git lo ignora, o perché lui o un link a una cartella sulla strada per arrivarci sta fuori
  dai pattern della sparse checkout o è ignorato, la skill non è ricevuta, e lo strumento tace, su ogni git per ciò che
  git ignora. Questo vale anche con lo `SKILL.md` col bit tolto dal disco, dove prima uscivano una `Nota` o un
  `RESIDUO` su una skill che nessun clone carica: la voce del giro precedente, «uno in una cartella che non si apre non
  si sa», vale solo per un file che il prossimo `git add -A` prenderebbe.
- **Una skill che è un link la cui catena passa per un altro link a una cartella in mezzo al path** (per esempio
  `.claude/skills/g -> ../../lg/g`, con `lg` un link), quando `lg` è tolto dal disco senza bit e sta fuori dai pattern
  della sparse checkout, quindi un clone lo riceve: lo strumento usciva 0 senza righe, anche con un git recente. Adesso
  dice ciò che dice con `lg` sul disco: la `Nota` sul link a una cartella del repo fuori dalle skill, o il `RESIDUO` se
  la cartella sta sotto le skill. Lo stesso per un link dentro una skill la cui catena passa per un link così, salvo
  su un git che non risponde a `git sparse-checkout check-rules`: lì un link tolto senza bit di cui git non sa dire i
  pattern un link dentro una skill non lo attraversa, come prima, e lo strumento tace.
- **Un link della catena di una skill collegata, o di un link dentro una skill, cambiato sul disco senza bit**, in
  mezzo o in fondo alla catena: il prossimo `git add -A` lo consegna com'è sul disco, e adesso decide il disco. Prima
  decideva git per un link in fondo alla catena, e uscivano la `Nota` sul link a una cartella del repo o il `RESIDUO`
  su una skill che nessun clone carica. Non se il link sta fuori dai pattern della sparse checkout, dove `git add -A`
  non lo consegna, né dove git non sa dire i pattern: lì decide git, come prima.
- **Correzione al giro precedente, sulla catena di uno `SKILL.md` che arriva a un file non ancora versionato.** Quel
  file arriva a un clone solo se il prossimo `git add -A` aggiunge anche ogni link a una cartella sulla strada per
  arrivarci, non solo quelli in fondo: con un link a cartella che git ignora, o che sta fuori dai pattern, nessun clone
  apre lo `SKILL.md`. Lo strumento contava la skill ricevuta, e usciva un `RESIDUO`, con uscita 1, su una skill che
  nessun clone carica. Adesso tace. Su un git che non risponde a `git sparse-checkout check-rules` lo strumento non sa
  dire se quel link stia fuori dai pattern, e lo conta consegnato: sbaglia verso l'allarme, come per il file.

## 2026-11-23 (centosettantaseiesimo giro: `template-check`, la skill che nessun clone riceve raggiunta per un'altra strada, e due catene lette rotte a torto)
### Che cosa dice `template-check` di una skill che nessun clone riceve raggiunta per un altro nome, di una skill collegata la cui catena non si sa dire, e di una catena che arriva a un file non ancora versionato

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Una skill che il disco carica e nessun clone riceve** (a decidere è l'indice di git, perché il suo `SKILL.md`, o un
  link della sua catena, porta il bit o sta fuori dai pattern, e in git quella catena non porta a niente) vale come una cartella che non è una skill. Non valeva se ci si arrivava per
  un'altra strada: un'altra skill che è un link alla sua cartella, un link di una skill verso la sua cartella, o
  `.claude/skills` stessa collegata a una cartella del repo. Lì un blocco del kit che stava solo nel suo `SKILL.md`
  risultava presente, con uscita 0, e un blocco vecchio usciva `RESIDUO`. Adesso il suo `SKILL.md` non si legge per
  nessuna di queste strade, perché un clone lo riceve come un link che non si apre: esce `MANCA BLOCCO`, col rimedio
  sul file che decide, e il residuo tace. Gli altri file della skill raggiunti da un link di un'altra skill un clone li
  riceve, e lì un residuo esce come prima.
- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41), con la sparse checkout
  accesa: una skill che è un link la cui catena passa essa stessa per un altro link a una cartella, tolto senza bit,
  usciva 0 senza nessuna riga. Adesso quel link si attraversa, come già quello sulla catena dello `SKILL.md`: esce la
  `Nota` sul link a una cartella del repo fuori dalle skill, o il `RESIDUO` se la cartella sta sotto le skill, come con
  un git che risponde quando il link è fuori dai pattern. Anche se il link stesse dentro i pattern, dove il prossimo `git
  add -A` ne consegna la cancellazione: senza `check-rules` lo strumento non lo distingue, e sbaglia verso l'allarme.
- **Una skill il cui `SKILL.md` è un link che, in git, arriva a un file che git non versiona**, mentre quel file sul
  disco c'è, git non lo ignora e non sta fuori dai pattern della sparse checkout: il prossimo `git add -A` lo aggiunge,
  e un clone carica la skill. Se quel file è a sua volta un link, deve arrivare anche il file a cui porta; e un file
  di quella catena che git porta col bit, o fuori dai pattern, un clone lo riceve com'è in git, non come sta sul disco. Lo strumento leggeva
  quella catena rotta, e un blocco residuo usciva 0, su ogni git. Adesso la skill conta ricevuta, e il residuo esce. Un
  file che git ignora, che sta fuori dai pattern, che non c'è o che è una cartella resta una catena rotta; uno in una
  cartella che non si apre non si sa, e il residuo tace. Su un git che non risponde a `check-rules` lo strumento non sa
  dire se quel file stia fuori dai pattern, e lo conta consegnato: sbaglia verso l'allarme, come nel punto sopra.
- **Correzione alla voce del giro precedente**. Diceva che una catena «rotta comunque» porta per esempio a un file che
  non c'è, e che lì la skill tace. Vale per un file che non c'è nemmeno sul disco, che git ignora o che sta fuori dai
  pattern della sparse checkout: un file che sul disco c'è, e che git non ignora né esclude, il prossimo `git add -A`
  lo consegna, e la skill è ricevuta.

## 2026-11-23 (centosettantacinquesimo giro: `template-check`, tre stati in cui usciva pulito senza aver guardato, e il rimedio di un blocco del kit mancante che non portava da nessuna parte)
### Che cosa dice `template-check` di una skill collegata la cui catena non si sa dire, e di una skill che il disco carica e nessun clone riceve

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41), con la sparse checkout
  accesa: una skill che è un link a una cartella, il cui `SKILL.md` è un link la cui catena passa per un altro link
  tolto senza bit, usciva 0 senza nessuna riga. Lo stesso per una skill dentro `.claude/skills/` il cui `SKILL.md` sta
  sul disco senza bit. Lì lo strumento non sa dire se quel link sia fuori dai pattern, dove il prossimo `git add -A`
  non ne consegna la cancellazione e un clone riceve la skill, o dentro. Adesso conta la skill ricevuta, come già
  faceva per lo `SKILL.md` escluso dal disco: un blocco residuo esce `RESIDUO`, o la `Nota` sul link a una cartella del
  repo fuori dalle skill, anche se il link stesse dentro i pattern; salvo dove la catena, attraversando quel link, è
  rotta comunque (porta per esempio a un file che non c'è, o torna su se stessa): lì nessun clone carica la skill, e
  tace. E salvo un link della catena cambiato sul disco senza bit, anche oltre quello di cui non si sa: il prossimo `git
  add -A` lo consegna, e decide il disco. Con un git che risponde, dice come prima.
- **Una skill che è un link a una cartella, sul disco com'è in git, il cui `SKILL.md` è escluso dal disco e la cui
  catena passa per una cartella che il disco non apre**: usciva 0 senza nessuna riga, mentre con la skill fuori dal disco usciva la
  `Nota` sul link il cui bersaglio non si raggiunge. Adesso esce quella `Nota` anche qui, una volta, e conta.
- **Una skill che il disco carica e nessun clone riceve, con un link a una cartella**: i `MANCA` su ciò che sta dietro
  il link (il link stesso che git non versiona, un file che git non versiona nella cartella a cui arriva, un altro nome
  di una sua sottocartella) erano spariti dal giro precedente, con uscita 0. Tornano come prima.
  La `Nota` e il `RESIDUO` della ricerca dei residui in quella skill restano fuori, come ha deciso il giro precedente.
- **Il `MANCA BLOCCO` di un blocco che sta in una skill che il disco carica e nessun clone riceve** diceva «mettici il
  blocco», che eseguito non cambia niente: il blocco c'è già. Adesso dice dove sta, che a decidere è l'indice di git,
  e quale file porta il bit o sta fuori dai pattern; il rimedio è su quel file: se il disco ha la versione giusta, togli il bit, o
  reincludilo nella sparse checkout quando è lei a escluderlo, e versionala. Dove il bit non c'entra, perché lo `SKILL.md` sul disco è com'è in
  git e la sua catena arriva a un file che git non consegna, rimanda alla riga `MANCA` su quel file. Anche per un blocco
  scritto con gli apostrofi diritti.
- **Correzione alla voce del giro precedente**. Diceva che una skill dentro `.claude/skills/` il cui `SKILL.md`, o un
  link della sua catena, git porta fuori dai pattern della sparse checkout vale come una cartella che non è una skill.
  Su un git che non risponde a `check-rules`, con la sparse checkout accesa, lo strumento non sa dire se un file
  senza bit e diverso sul disco (tolto o cambiato) sia fuori dai pattern: dove è lo `SKILL.md`, o un pezzo della sua
  catena, la skill resta una skill, anche se lo `SKILL.md` porta il bit, e il suo blocco residuo esce `RESIDUO`. La direzione è quella
  dell'allarme, e non si perde niente.

## 2026-11-23 (centosettantaquattresimo giro: `template-check`, una skill che il disco carica e nessun clone riceve, e i link a cartelle sulla catena dello `SKILL.md`)
### Che cosa dice `template-check` di una skill che il disco carica e nessun clone riceve, e di una catena che passa per un link a una cartella

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Su un git che non risponde a `git sparse-checkout check-rules`** (prima della 2.41: il git di Apple alla 2.39 è fra
  questi), con la sparse checkout accesa: una skill dentro `.claude/skills/` il cui `SKILL.md`, escluso dal disco, è
  un link la cui catena passa per un altro link tolto senza bit usciva 0 senza nessuna riga dal giro precedente, anche dove quel link sta fuori dai pattern e il
  prossimo `git add -A` non ne consegna la cancellazione, cioè dove un clone riceve la skill. Lì lo strumento non sa
  dire se il link sia dentro o fuori dai pattern, e adesso torna a dire come prima di quel giro: conta la skill
  ricevuta, e un blocco residuo esce `RESIDUO`, anche se il link stesse dentro i pattern. Con un git che risponde, dice
  come nel giro precedente, salvo un link a una cartella sulla catena (detto sotto). Resta fuori una skill che è essa stessa un link a una cartella: lì, sullo stesso git, lo
  stesso stato esce 0, come prima di quel giro.
- **Una skill dentro `.claude/skills/` che il disco carica e nessun clone riceve**: lo `SKILL.md` sul disco è un file,
  ma git lo porta col bit skip-worktree o assume-unchanged, o fuori dai pattern della sparse checkout, come un link la
  cui catena nessun clone apre come file (un file in fondo tolto senza bit, un link che porta a un path che git non
  porta, tolto senza bit o in ciclo); oppure lo `SKILL.md` è com'è in git e un link della sua catena, anche un link a
  una cartella, porta il bit, o è fuori dai pattern, ed è diverso sul disco. Il prossimo `git add -A` non consegna il disco, e su ogni clone lo
  `SKILL.md` non si apre. Lo strumento la contava skill, e un blocco residuo nei suoi markdown usciva `RESIDUO`, mentre
  la stessa skill raggiunta per un link taceva. Adesso vale come una cartella che non è una skill: i suoi residui non si
  cercano, e se era una skill del template i blocchi del kit che portava escono `MANCA BLOCCO`, perché nessun clone li
  carica. Il `MANCA` che dice di versionare il file a cui lo `SKILL.md` arriva, quando git non lo versiona, esce come
  prima. Una sua cartella che un'altra skill raggiunge per un link, versionato o no, resta cercata. Dove il prossimo
  `git add -A` consegna il disco (lo `SKILL.md`, o il link, senza bit e cambiato, o un file in fondo che git non
  versiona né ignora e che c'è, o che sta in una cartella che il disco non apre), decide il disco, come prima. Resta fuori una skill così a cui si arriva per un altro nome (una
  skill che è un link a lei, o un link di un'altra skill verso di lei) o con `.claude/skills` stessa collegata: lì
  vale come prima.
- **Uno `SKILL.md` escluso dal disco la cui catena passa per un link a una cartella** (`SKILL.md -> d/F.md`, con `d`
  un link): lo strumento adesso segue anche quel link, come gli altri della catena. Se è tolto senza bit (con un git
  che risponde a `check-rules`; senza, vale il primo punto), in ciclo, o porta a un path che git non porta, nessun clone carica la skill, e un blocco residuo non esce più `RESIDUO`; se porta
  a una cartella, la catena continua lì, e dove prima tacevano escono il `RESIDUO` di una skill che un clone riceve, o
  la `Nota` sul link a una cartella del repo fuori dalle skill, o quella sul link il cui bersaglio non si raggiunge;
  quest'ultima anche dove prima usciva `RESIDUO` perché il link a cartella sta in una cartella chiusa. Se
  quel link, o un link della sua catena, è cambiato sul disco senza bit, dove il disco porti la catena non lo dice, e
  vale la regola di prima; se porta a un file invece che a una cartella, anche. Una catena che arriva a un path
  che git non porta, se un suo link è cambiato sul disco senza bit verso un file che c'è, la riceve un clone: il
  prossimo `git add -A` consegna quel link.
- **Una skill chiusa per i permessi con un suo markdown col bit**, o una sua sottocartella chiusa, o una cartella
  chiusa che una skill raggiunge per un link, col markdown col bit: usciva anche una seconda `Nota`, che contava di nuovo la stessa causa e diceva che il
  file sul disco non c'è. Adesso esce la sola `Nota` sulla cartella che non si apre.
- **Correzione alla voce del giro precedente**. Diceva che dopo il prossimo `git add -A` una catena
  che passa per un link tolto senza bit non porta a niente: su un git che non risponde a `check-rules` non si sa, come
  detto sopra. E diceva che passa dal `RESIDUO` alla `Nota` sul link il cui bersaglio non si raggiunge solo la skill
  la cui catena passa per un link senza bit in una cartella chiusa: vale per **qualunque** pezzo della catena che il
  disco non raggiunge, anche il file in fondo. Finché quella `Nota` esce, i blocchi del kit non si dicono `MANCA BLOCCO`
  in nessuna skill, nemmeno in un'altra: un `MANCA BLOCCO` vero di un'altra skill compare quando la cartella torna
  raggiungibile.

## 2026-11-23 (centosettantatreesimo giro: `template-check`, i bordi della regola «un clone riceve questa skill»)
### Che cosa dice `template-check` di una skill la cui catena si interrompe, gira in tondo o passa per una cartella chiusa

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Uno `SKILL.md` escluso dal disco, link la cui catena di link passa per un altro link tolto senza bit, o torna su un
  link già attraversato, o è più lunga dei link che il sistema segue** (anche lo `SKILL.md` che punta a se stesso): nessun clone carica quella skill, perché dopo il
  prossimo `git add -A` la catena non porta a niente, e un link in ciclo non si apre su nessun clone. Lo strumento la
  contava ricevuta, e un blocco residuo nei suoi markdown usciva `RESIDUO`; nel ciclo usciva anche una `Nota`, che
  conta, secondo cui un clone riceve lo `SKILL.md`. Adesso non esce niente dei due. La stessa `Nota`, sui markdown
  esclusi dal disco di una skill che il disco non carica e il cui `SKILL.md` nessun clone riceve (anche un link rotto,
  o uno `SKILL.md` tolto senza bit), non esce più: quei markdown non li carica nessuno. Se era una skill del template,
  i blocchi del kit che portava escono `MANCA BLOCCO`, come per una skill che manca. Se un link della catena prima di
  quello tolto, o uno del ciclo, o lo `SKILL.md`, è cambiato sul disco senza bit verso un file che c'è, il prossimo `git add -A` lo consegna e un clone
  la skill la riceve: lì lo strumento dice come prima. Da lì decide il disco, anche dove passa per un altro link col
  bit e cambiato sul disco, che un clone riceve com'è in git: è un limite che c'era già per il link intermedio
  cambiato senza bit, e resta aperto. Resta fuori la catena che passa per
  un link a una cartella (`SKILL.md -> d/F.md`, con `d` un link, tolto senza bit, in ciclo o rotto): lì il percorso non
  si sa dire, e vale la regola di prima.
- **Una cartella chiusa per i permessi sulla strada di una skill**, tre stati che prima davano un verdetto sbagliato:
  una skill che è essa stessa un link, fuori dal disco col suo `SKILL.md`, coi blocchi del kit in un altro suo
  markdown e la cartella chiusa usciva `MANCA BLOCCO` per ogni blocco: adesso quei markdown si leggono da ciò che git
  porta, come con la cartella aperta; lo stesso per una skill dentro `.claude/skills/` col suo `SKILL.md` fuori dal
  disco e i blocchi in una sua sottocartella chiusa. Una skill che è un link col bit, o fuori dai pattern della sparse checkout, che
  sul disco porta altrove, con la cartella di git chiusa, usciva 0 senza aver guardato, o con la sola `Nota` sul link
  del disco: adesso la `Nota` sul link il cui bersaglio non si raggiunge, una sola (uscita 3).
  Una skill dentro `.claude/skills/` col suo `SKILL.md` fuori dal disco, link la cui catena passa per un link senza bit
  in una cartella chiusa, usciva `RESIDUO` su una skill che forse nessun clone carica: adesso la stessa `Nota`, che nomina lo
  `SKILL.md`, e i residui di quella skill non si cercano.
- **Correzione alla voce del giro precedente**: diceva che uno `SKILL.md` escluso che in git è un link rotto non fa più
  uscire i residui della skill. Per una catena di link in ciclo non era vero: lo è da questo giro. Per una catena che
  passa per un link a una cartella, tolto, in ciclo o rotto, non lo era e non lo è, come detto sopra. Dei limiti che quella voce
  elencava, sono chiusi da questo giro lo `SKILL.md` col bit la cui catena di link passa per un link tolto senza bit
  (salvo, di nuovo, un link a una cartella sulla strada) e i blocchi del kit di una skill-link con la cartella chiusa.

## 2026-11-23 (centosettantaduesimo giro: `template-check`, una regola sola per «un clone riceve questa skill»)
### Che cosa dice `template-check` di una skill il cui `SKILL.md` il disco mostra diverso da ciò che un clone riceve

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Una skill il cui `SKILL.md` è un link a un file del repo, e quel file, o un link intermedio della sua catena, è fuori
  dal disco col bit skip-worktree o assume-unchanged, o fuori dai pattern della sparse checkout (anche in cone)**: un
  clone riceve il link e il file, quindi la skill, ma lo strumento non la contava. Per una skill dentro `.claude/skills/`
  un blocco residuo negli altri suoi markdown usciva 0, adesso esce `RESIDUO` (un blocco dentro lo `SKILL.md` stesso,
  che il disco non apre, resta non cercato); per una skill che è essa stessa un link a una cartella del repo fuori dalle
  skill mancava la `Nota` che conta, adesso esce. Quando il disco non apre lo `SKILL.md` e lo ha senza bit, conta
  solo se è il link che porta git: uno diverso verso lo stesso file (assoluto invece che relativo) il prossimo `git add
  -A` lo consegna, e un clone che lo riceve lì la skill non ce l'ha; un link intermedio cambiato senza bit, il prossimo
  `git add -A` lo consegna e da lì decide il disco (verso un file che non
  c'è la skill non arriva, verso uno che c'è sì). Un link col bit, o fuori dai pattern della sparse checkout, o fuori dal
  disco, vale com'è in git, salvo una cartella con dentro qualcosa al suo posto, che `git add -A` prende comunque;
  uno `SKILL.md` senza bit che il disco apre come file decide il disco, salvo che lo apra attraverso un link col bit,
  o fuori dai pattern, che sul disco è diverso: lì, per una skill che è essa stessa un link, un clone riceve la catena di git (per una skill
  dentro `.claude/skills/` decide comunque il disco).
- **Il rovescio**: uno `SKILL.md` col bit, escluso dal disco o con un file al suo posto, link a un file del repo che è
  tolto **senza** bit, contava come ricevuto, mentre il prossimo `git add -A` consegna la cancellazione e un clone riceve
  uno `SKILL.md` che non porta a niente. Adesso non conta: la `Nota` che conta non esce più, e nemmeno i residui di
  quella skill; lo stesso con una cartella al posto del file. Fa eccezione la skill dentro `.claude/skills/` col file al
  posto dello `SKILL.md`: per lei lo strumento chiede prima al disco, che apre il file, e i residui escono come prima.
- **Uno `SKILL.md` escluso dal disco che nell'indice è un link rotto**: si leggeva come la skill esclusa di cui un clone
  riceve tutto, e un blocco residuo nei suoi markdown usciva `RESIDUO`, mentre nessun clone carica quella skill. Adesso
  non esce (per una catena di link in ciclo, dal giro successivo; non per una che passa per un link a una cartella,
  tolto, in ciclo o rotto). **E il suo rovescio**: uno `SKILL.md` file regolare nell'indice col bit, e sul disco un link rotto al suo
  posto, taceva sui residui di tutta la skill, mentre ogni clone riceve il file: col bit decide l'indice, perché `git
  add -A` il disco non lo guarda, e i residui adesso escono. Con una cartella al suo posto resta com'era: `git add -A`
  la prende, ed esce il `MANCA` sullo `SKILL.md`.
- **Una skill che è essa stessa un link a una cartella del repo, fuori dal disco** (il bit, o fuori dai pattern della
  sparse checkout), **o sul disco con la cartella, o il suo `SKILL.md`, fuori dal disco**: i blocchi del kit nei suoi
  markdown uscivano `MANCA BLOCCO`, uno per blocco, col rimedio di ricopiarli, mentre ogni clone li riceve. Adesso si
  leggono da ciò che git porta. Se la cartella a cui arriva sta sotto `.claude/skills/`, in una cartella che non è una
  skill, un blocco residuo lì usciva 0, adesso esce `RESIDUO`, come col link sul disco; anche col link cambiato sul disco
  verso la radice del repo, e con lo `SKILL.md` di quella cartella col bit e tolto. E i link dentro quella cartella si
  seguono come quelli di una skill: un residuo in una cartella delle skill a cui uno di loro arriva usciva 0 o con la sola
  `Nota`, adesso esce `RESIDUO`, come col link della skill sul disco.
- **Una skill che è essa stessa un link, fuori dal disco, col suo `SKILL.md` che il disco non raggiunge** (una cartella
  sulla strada chiusa per i permessi, o il bersaglio del link `SKILL.md` chiuso), verso una cartella fuori dalle skill o
  dentro: usciva 0 senza nessuna riga, o con un `MANCA BLOCCO` per blocco se la skill portava blocchi del kit. Adesso
  esce la `Nota` sul link il cui bersaglio non si raggiunge, che conta (uscita 3), la stessa che il link ha sul disco, e
  un blocco del kit che non si trova nelle skill lette non esce `MANCA BLOCCO`, perché può stare lì. Resta un caso:
  con lo `SKILL.md` fuori dal disco col bit e la cartella chiusa, i blocchi del kit in un altro suo markdown escono ancora
  `MANCA BLOCCO`.
- **Correzione alla voce del giro precedente**: diceva che col link di una skill-link sul disco la `Nota` che conta
  usciva già. Non era vero quando la cartella a cui il link arriva, o il suo `SKILL.md`, il disco non lo ha (una sparse
  checkout in cone che esclude la cartella sorgente, o il bit): lì prima usciva 0, e dal giro precedente esce la `Nota`,
  con uscita 3. La frase è corretta in quella voce. E il primo dei due limiti noti che quella voce elencava, lo
  `SKILL.md` collegato a un file che il disco non ha, è chiuso da questo giro per il file in fondo alla catena e per un
  link intermedio col bit o fuori dai pattern; resta il link intermedio tolto senza bit, detto qui sotto.
- Resta fuori: una skill che è essa stessa un link fuori dal disco, quando sul disco non c'è nessun'altra
  skill, esce ancora `MANCA` sul suo `SKILL.md`, perché la presenza delle skill la decide il disco; uno `SKILL.md` la cui
  catena nell'indice lo strumento non sa dire (un link fuori dal repo, o attraverso un altro link) segue la regola di
  prima; e uno `SKILL.md` fuori dal disco col bit la cui catena passa per un link tolto senza bit conta ancora come
  ricevuto, e i residui di quella skill escono, mentre dopo il commit un clone non la carica. Un file o un link cambiato
  sul disco senza bit, in una cartella che una skill raggiunge, si legge com'è nell'indice anche per i blocchi del kit:
  per la cartella di una skill che è essa stessa un link, fuori dal disco, è nuovo di questo giro, e un `MANCA BLOCCO`
  che prima usciva, su un file della cartella cambiato senza bit, non esce più.
- **Una skill che è essa stessa un link, cambiata sul disco senza bit verso un'altra cartella**: questo giro le ha portato
  la stessa regola. I blocchi del kit si leggono dalla cartella dell'indice, e un `MANCA BLOCCO` che prima usciva non
  esce più, anche se il prossimo `git add -A` consegna il link del disco, che quei blocchi non li porta. Se una tua
  skill-link è cambiata sul disco senza bit, il verdetto sui suoi blocchi va rifatto dopo averla committata o rimessa
  com'era. Quale dei due debba decidere è una scelta ancora aperta.

## 2026-11-23 (centosettantunesimo giro: `template-check`, le `Nota` sui link a cartelle le decide l'indice)
### Che cosa dice `template-check` di un link di skill che il disco mostra diverso dall'indice

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un link di skill che nell'indice porta dentro `.claude/skills/` (anche alla loro radice), a un file, o a un path
  che l'indice non porta, e che sul disco è cambiato verso una cartella**: verso una cartella fuori dal repo usciva la
  `Nota` che non conta, col rimedio di lanciare lo strumento sull'altro repo; verso una cartella del repo fuori dalle
  skill quella che conta, con uscita 3. Un clone riceve il link dell'indice, e lì non c'è niente da segnalare: adesso
  nessuna delle due esce, con la skill caricata o esclusa. La voce del giro precedente diceva che questo rovescio
  riceveva ancora la `Nota` del disco: non è più vero.
- **Un link di skill verso una cartella del repo che git non versiona** (ignorata, o soltanto non tracciata), che il
  disco ha: usciva la `Nota` che conta, «lì non li cerca nessuno», mentre un clone riceve un link che non porta a
  niente. Adesso non esce, come già quando il link non è sul disco. Il `MANCA` sul markdown che il link raggiunge,
  quando c'è, resta.
- **Una skill che è essa stessa un link a una cartella del repo fuori da `.claude/skills/`**, con uno `SKILL.md` che un
  clone riceve: col link fuori dal disco (il bit skip-worktree o assume-unchanged, o fuori dai pattern della sparse
  checkout) usciva 0, e usciva 0 anche col link sul disco quando la cartella a cui arriva, o il suo `SKILL.md`, il disco
  non lo ha (una sparse checkout in cone che esclude la cartella sorgente, o il bit messo a mano); la `Nota` che conta
  usciva solo col link e la cartella sul disco. Adesso esce in tutti questi stati, e col link cambiato sul disco o con
  una cartella al suo posto. Tace, come deve, se il link è tolto senza bit (una cancellazione che il
  prossimo `git add -A` consegna), e se la cartella non ha uno `SKILL.md` che un clone riceve. La voce del giro
  precedente dava questo stato fra quelli che restavano fuori: non è più vero.
- **Il rovescio, per una skill che è essa stessa un link**: se nell'indice porta dentro `.claude/skills/` (l'alias di
  un'altra skill), a un file, a un path che l'indice non porta, o a una cartella senza uno `SKILL.md` che un clone
  riceve, e sul disco è cambiata verso una cartella, le `Nota` che il disco le dava non escono più, come per i link
  dentro una skill.
- Resta al disco la `Nota` sul link il cui bersaglio non si raggiunge, che dice che cosa qui non si è letto. Resta
  fuori, come prima, un link il cui percorso nell'indice lo strumento non sa dire (un bersaglio assoluto, uno che esce
  dal repo, uno che attraversa un altro link come pezzo intermedio del percorso, o entra in un repo annidato), e una
  skill che è un link il cui `SKILL.md` è a sua volta un link così: lì le `Nota` le decide il disco. E, come prima,
  quando sul disco non c'è nessuna skill la ricerca dei residui non parte, e nessuna di queste `Nota` esce.
- Due limiti noti, che valgono anche per le skill dentro `.claude/skills/` e restano da chiudere: uno `SKILL.md` che è
  un link a un file che il disco non ha non si segue fino in fondo, quindi lo strumento può tacere su una skill che un
  clone riceve (il file tolto col bit) o parlare di una che dopo il commit non c'è (lo `SKILL.md` escluso e il file
  tolto senza bit); e durante un merge non risolto un link in conflitto si legge nella versione del ramo che si sta
  unendo, non in quella del disco.

## 2026-11-23 (centosettantesimo giro: `template-check`, la `Nota` sul link di una skill verso una cartella del repo fuori dalle skill)
### Che cosa dice `template-check` del link di una skill verso una cartella del repo fuori da `.claude/skills/`, quando il disco non lo mostra come nell'indice

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Il link che sul disco porta fuori dal repo, a niente o a un file, mentre nell'indice porta a una cartella del repo
  fuori da `.claude/skills/`**: usciva 0, e per un link fuori dal repo la sola `Nota` che non conta, col rimedio di
  lanciare lo strumento sull'altro repo. Adesso esce la `Nota` che lo stesso link ha quando il disco è come l'indice,
  che conta: lì i blocchi residui non li cerca nessuno, ed è quella cartella che un clone riceve. La voce del giro
  precedente diceva che due di questi stati restavano senza: non è più vero.
- **Il link verso `.claude` o verso la radice del repo, fuori dal disco, o che sul disco porta fuori dal repo, a niente,
  a un file o dentro `.claude/skills/`, o al cui posto il disco ha una cartella o un file**: la `Nota` non usciva, mentre
  col disco come l'indice esce, e conta. Adesso esce in tutti questi stati. Anche questo la voce del giro precedente lo
  dava fra gli stati che restavano senza. Il link verso `.claude/skills/` stessa continua a tacere, col disco come
  l'indice e fuori dal disco.
- **Il link sul disco, col bersaglio che il disco non ha** (una sparse checkout lo esclude, i suoi file hanno il bit
  skip-worktree o assume-unchanged e sono tolti, la cartella è tolta senza bit, o al suo posto c'è un file o un link
  che non si apre): usciva 0. Adesso esce la stessa
  `Nota`, con la skill caricata o esclusa, come quando la cartella c'è ma è vuota.
- La `Nota` esce una volta per link: dove la ricerca sul disco gliela dà già, o dà quella sul link il cui bersaglio non
  si raggiunge, non si ripete. Un link che nell'indice porta a una cartella del repo fuori da `.claude/skills/`, cambiato
  sul disco e non ancora in staging, conta per quello che porta l'indice, che è ciò che un clone riceve finché il cambio
  non va in staging; il rovescio, un link che nell'indice porta dentro le skill e sul disco altrove, riceve ancora la
  `Nota` del disco, come prima. Un link tolto dal disco senza bit, che il prossimo `git add -A` consegna come
  cancellazione, continua a tacere. Resta fuori, come prima, un link il cui percorso nell'indice lo strumento non sa
  dire (un bersaglio assoluto, uno che esce dal repo, uno che passa per un altro link o entra in un repo annidato), sul
  disco col bersaglio che il disco non ha, o fuori dal disco; e una skill che è essa stessa un link a una cartella del
  repo fuori da `.claude/skills/`, quando il link non è sul disco.

## 2026-11-23 (centosessantanovesimo giro: `template-check`, le cartelle che una skill raggiunge per un link, chieste all'indice)
### Che cosa dice `template-check` di una cartella che una skill raggiunge per un link, quando la skill, il link o il file non sono sul disco

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Una skill che porta un link versionato a una cartella dentro `.claude/skills/` che non è una skill, con il link fuori
  dal disco** (una sparse checkout che esclude la skill o il solo link, o il bit skip-worktree o assume-unchanged messo a
  mano): un blocco vecchio in un file versionato lì usciva 0, mentre ogni clone riceve la skill, il link e il file.
  Adesso esce `RESIDUO`, una volta, come con tutto sul disco. Così anche quando il link sul disco porta altrove che
  nell'indice (conta la cartella dell'indice, che è quella che un clone riceve), e quando ci si arriva per una catena di
  link, anche passando per una cartella del repo fuori da `.claude/skills/`. Resta fuori un link il cui percorso passa
  per un altro link come pezzo intermedio (un link che punta dentro `ponte`, con `ponte` a sua volta un link): lì lo strumento continua a tacere. Un appunto non versionato lì continua a tacere, salvo
  dove una skill caricata arriva alla stessa cartella. Tace anche una cancellazione in corso, che il prossimo `git add
  -A` consegna: un link tolto dal disco senza bit, a qualunque passo della catena, o lo `SKILL.md` della skill tolto
  così; e una cartella il cui `SKILL.md` è un link rotto o una cartella non è una skill, come per il resto dello
  strumento. E dove git non sa dire se i pattern della sparse checkout escludano il link (prima della 2.41) il link non si
  segue, come prima, perché non si sa se un clone lo riceva.
- **Lo stesso link fuori dal disco, o che sul disco porta dentro `.claude/skills/`, verso una cartella del repo fuori da
  `.claude/skills/` che l'indice porta**: usciva 0. Adesso esce la `Nota` che lo stesso link ha sul disco, che conta:
  lì i blocchi residui non li cerca nessuno. Restano senza, come prima, un link verso una cartella che contiene
  `.claude/skills/` (`.claude` stessa, o la radice del repo) e uno che sul disco porta fuori dal repo o a niente.
- **Un markdown escluso dal disco in una cartella che una skill raggiunge per un link** (bit skip-worktree o
  assume-unchanged, o fuori dai pattern della sparse checkout, col bit o senza): un blocco vecchio lì usciva 0. Adesso il
  file si legge dall'indice e, se porta un blocco che il kit non porta più, esce la `Nota` sui file da confrontare, col
  rimedio che lo rimette sul disco, come per un markdown escluso di una skill; vale con la skill caricata, esclusa, o col
  link fuori dal disco. In una cartella fuori da `.claude/skills/` no: lì la ricerca dei residui non cerca nemmeno i file
  che il disco ha, e lo dice la `Nota` sul link.
- **I blocchi del kit spostati in una cartella che una skill raggiunge per un link, con la skill esclusa, il link fuori
  dal disco o che sul disco porta altrove**, anche in una cartella del repo fuori da `.claude/skills/`: uscivano `MANCA
  BLOCCO`, uscita 1, col rimedio di ricopiarli, mentre ogni clone li riceve. Adesso si leggono dall'indice e tacciono,
  salvo dietro un percorso che passa per un altro link come pezzo intermedio, come sopra. Dove
  una skill caricata arriva alla stessa cartella sul disco vale il disco, come prima; un file escluso lì che porta un
  blocco del kit riceve la `Nota` sui file da confrontare, come in una skill. Un file che dall'indice non si legge (un
  link a un file fuori dal repo, un conflitto) si legge dal disco; se non si legge nemmeno lì e un blocco del kit non si
  trova altrove, una `Nota` lo nomina, e conta, e quel blocco non esce `MANCA BLOCCO`, perché può stare lì. Un link rotto o in ciclo è un'assenza, la stessa su
  ogni clone, e lì il blocco esce `MANCA BLOCCO` come prima; così un link che nell'indice non porta a niente, anche se
  sul disco lo risolve un file che git non versiona. Uno cifrato con git-crypt su un clone senza la chiave
  lo nomina invece la `Nota` sui file cifrati, che non conta, come ogni altro file cifrato.

## 2026-11-22 (centosessantottesimo giro: `template-check`, i residui delle skill escluse fuori dai pattern della sparse checkout e dietro un link, e la coda del rimedio col repo annidato in conflitto)
### Che cosa dice `template-check` di un file di skill escluso dai pattern senza bit, di una cartella raggiunta da una skill esclusa per un link, e del repo annidato in conflitto

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un markdown di una skill tolto dal disco, che l'indice porta senza il bit skip-worktree e che i pattern della sparse
  checkout escludono** (ci si arriva rimettendo sul disco un file escluso e togliendolo di nuovo): usciva 0, e il
  prossimo `git add -A` non ne mette in staging la cancellazione, quindi ogni clone riceveva il blocco vecchio. Adesso il
  file si legge dall'indice come uno escluso, e se porta un blocco che il kit non porta più esce la `Nota` sui file da
  confrontare, col rimedio che lo reinclude nella sparse checkout e lo rimette sul disco; al giro dopo esce `RESIDUO`, e
  la correzione arriva al commit. Vale nella skill esclusa e in quella caricata, e per lo `SKILL.md`: una skill il cui
  `SKILL.md` è in questo stato si legge come esclusa, e un blocco vecchio in un suo markdown sul disco esce `RESIDUO`.
  Dove git dice che il file sta dentro i pattern, senza sparse checkout, o con la sparse checkout accesa e il file dei
  pattern mancante (lì git non esclude niente), la cancellazione tace come prima. Dove git non sa dirlo (prima della
  2.41) la `Nota` esce lo stesso e dice «forse», con il modo di capirlo: se `git add -A` non prende né una modifica né
  la cancellazione di quel file, i pattern lo escludono, e va reincluso nella sparse checkout; lì il rimedio lo rimette
  sul disco e non lo reinclude, perché non sa se serva, salvo accanto a un file skip-worktree da reincludere, che gli
  rimetterebbe il bit.
- **Il rimedio della stessa `Nota` per i file senza il bit skip-worktree che git dice esclusi dai pattern, compresi
  quelli assume-unchanged**: li rimetteva sul disco col solo `git checkout --`. Accanto a un file skip-worktree quel checkout
  usciva 1, perché reincludere l'altro riapplica i pattern e a questi rimette il bit; da soli tornavano sul disco fuori
  dai pattern, e la correzione del blocco il prossimo `git add -A` non la prendeva, mentre lo strumento, che legge il
  disco, usciva 0. Adesso il rimedio li reinclude con `git sparse-checkout add` e poi li rimette col checkout.
- **Una skill col `SKILL.md` escluso che porta un link versionato a una cartella dentro `.claude/skills/` che non è una
  skill**: un blocco vecchio in un file versionato lì usciva 0, mentre ogni clone riceve la skill e il link. Adesso esce
  `RESIDUO`, una volta, come quando quella cartella sta in un'altra skill esclusa. Un appunto non versionato lì continua
  a tacere, e così un file dietro un link che git non versiona, o che sul disco, anche più avanti in una catena di
  link, porta altrove che nell'indice: qui non li carica nessuno, e nessun clone li riceve.
- **Un repo annidato in conflitto nell'indice, senza l'url nel `.gitmodules` dell'indice**: la riga chiudeva con «non
  resta niente da committare», o con «committa», e nessuna delle due vale sempre: dopo un merge resta da concluderlo,
  anche tenendo il commit dell'ultimo commit, dopo un rebase o un cherry-pick si conclude in un altro modo, e dopo uno
  stash può non restare niente. Adesso dice di guardare `git status`: se un'operazione è in corso, la si conclude come
  dice lui; se no, si committa ciò che resta in staging, se resta qualcosa.

## 2026-11-22 (centosessantasettesimo giro: `template-check`, i nomi dell'istanza nelle frasi dei rimedi e le skill escluse raggiunte per un link)
### Che cosa dicono i rimedi di `template-check` con un nome dell'istanza che porta un a capo, e una cartella di una skill esclusa che un'altra skill carica per un link

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice.

- **Un repo annidato dell'istanza con un a capo nel nome**, nelle frasi del rimedio sul suo url e su `.gitmodules`
  («porta ancora il repo annidato», «la sezione di», «risolvi prima il conflitto su»): la riga andava a capo a metà del
  nome, e la seconda metà usciva senza prefisso, quindi chi legge l'uscita riga per riga riceveva una riga che non sapeva
  attribuire. Adesso il nome esce come nel resto della riga, con l'a capo scritto `\x0a`, e la riga è una.
- **Una skill col `SKILL.md` escluso** (bit skip-worktree o assume-unchanged, file tolto dal disco) la cui cartella
  un'altra skill, che si carica, raggiunge per un link: un blocco del kit che il kit non porta più, in un file versionato
  lì, usciva `RESIDUO` due volte ed era contato due volte; e in un appunto non versionato lì non usciva, mentre l'altra
  skill lo carica. Adesso esce una volta in tutti e due i casi, come per la stessa cartella fuori da una skill. L'uscita
  resta 1. Lo stesso per una `Nota` su un link o su una cartella che non si apre, lì dentro: usciva due volte e contava
  due controlli non eseguiti, adesso una.

## 2026-11-22 (centosessantaseiesimo giro: `template-check`, i nomi nei comandi che stampa come rimedio, l'indice sparse e i path che git rifiuta)
### Che cosa dicono i rimedi di `template-check` con un nome scelto dall'istanza, con l'indice sparse e con un path che git rifiuta

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice di fare. Le uscite non cambiano.

- **Una skill dell'istanza collegata con un link** che nell'indice punta a un bersaglio e sul disco a un altro: se il nome
  della skill porta un a capo la riga usciva spezzata in due, la seconda metà senza `MANCA`, e con un backtick il comando
  usciva a pezzi. Adesso con quei nomi il comando non si stampa e la riga dice gli stessi passi a parole, come già fanno
  gli altri rimedi che ricevono un nome dell'istanza.
- **Lo `SKILL.md` di una skill dell'istanza al cui posto c'è una cartella**, con un nome che il comando non porta intatto
  e la sparse checkout attiva: la frase diceva di rimettere il file com'è nell'indice, e il checkout naturale usciva con
  un errore. Adesso dice anche di farlo con un checkout che ignora il bit skip-worktree, e con
  `sparse.expectFilesOutsideOfPatterns` acceso di togliere quel bit dopo, non prima: gli stessi passi, nello stesso
  ordine, del rimedio con i comandi.
- **Con l'indice sparse** (`git sparse-checkout set --sparse-index`) e `sparse.expectFilesOutsideOfPatterns` acceso, il
  rimedio per una cartella al posto di un file spedito in una cartella esclusa stampava un checkout che usciva con un
  errore, e il passo dopo lasciava il file cancellato. Adesso il checkout porta `-c index.sparse=false`, che espande
  l'indice per quel solo comando e non cambia la configurazione del clone.
- **Un file che c'è sul disco e git non versiona, con un nome che git rifiuta** (per esempio un componente `.Git` o
  `.GIT`, un link chiamato `.gitmodules`, o `git~1` con `core.protectNTFS` al default): il rimedio stampava un `git add
  -f` che usciva con «invalid path». Adesso la riga dice che git rifiuta quel nome e che va rinominato, o sostituito da un
  file regolare se git lo rifiuta solo come link. Per saperlo lo strumento chiede a git su un indice temporaneo, senza
  toccare l'indice del clone né lanciare gli hook che git esegue quando scrive un indice. Un componente `.git` tutto
  minuscolo non cambia: lì la riga diceva già che un `git add` non lo prende.

## 2026-11-22 (centosessantacinquesimo giro: `template-check`, i comandi che stampa come rimedio: il lucchetto dell'indice, i bit che restavano e i nomi che spezzavano la riga)
### Che cosa dicono i rimedi di `template-check` con un altro git in corso, con i bit e con un nome che porta un a capo o un backtick

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice di fare. Le uscite non cambiano.

- **La riga `MANCA` su un file che c'è sul disco e git non versiona**, con un altro git in corso sullo stesso clone o
  con `.git` in sola lettura, perdeva il comando e diceva che un `git add` da qui non lo prenderebbe, che era falso. Per
  saperlo lo strumento lanciava `git add --dry-run`, che prende il lucchetto dell'indice (`.git/index.lock`): adesso lo
  chiede a `git ls-files -o`, che non lo prende, e uno strumento di sola lettura non può più far fallire un `git commit`
  lanciato nello stesso istante.
- **Lo slot `hooks/pre-commit` registrato non eseguibile, col bit assume-unchanged e tolto dal disco**: il rimedio
  rimetteva il bit e poi lo slot sul disco, e una correzione successiva allo slot non arrivava al commit, senza che
  niente lo dicesse. Adesso il bit non si rimette, e la riga dice che il primo comando lo toglie.
- **Con `sparse.expectFilesOutsideOfPatterns` acceso** i rimedi che rimettono un file com'è nell'indice con `git
  checkout --ignore-skip-worktree-bits` lasciavano il bit skip-worktree, e `git add` su quel file usciva 1. Adesso, con
  l'opzione accesa, il rimedio aggiunge `git update-index --no-skip-worktree -- <file>` dopo il checkout. Senza
  l'opzione, prima dello staging di un `.gitmodules` rimesso dall'indice non compare più quel passo, che lì era
  ridondante.
- **La `Nota` su `hooks/` assente dal disco** portava fra backtick comandi che non erano il rimedio: chi estrae i
  comandi li esegue tutti, e uno, con la sparse checkout, rimetteva file che i pattern escludono. Fra backtick restano i
  soli comandi del rimedio; con voci marcate in parte la `Nota` le nomina, e dice a parole di togliere il bit da quelle
  marcate a mano.
- **Un nome scelto dall'istanza con un a capo o un backtick** spezzava la riga in due, o il comando fra backtick, in
  cinque rimedi: la `Nota` su un markdown di skill escluso, l'url o il nome di una sezione in `.gitmodules`, la
  cartella degli hook, un file sotto `hooks/`, lo `SKILL.md` di una skill al cui posto c'è una cartella. Lì il comando non si stampa e la riga lo dice. E in ogni riga un nome scritto in prosa porta il
  backtick come `\x60`: crudo, si accoppiava con quello di un comando, e chi estrae i comandi riceveva un pezzo di
  frase.

## 2026-11-22 (centosessantaquattresimo giro: `template-check`, i rimedi che escono con un errore su un file escluso dalla sparse checkout o col bit, e un `.gitmodules` che git legge in parte)
### Che cosa dicono i rimedi di `template-check` su un file escluso dalla sparse checkout o col bit, e su un `.gitmodules` letto in parte

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento dice di fare. Le uscite non
cambiano: le righe sono le stesse, con un rimedio che adesso arriva in fondo.

- **La riga `MANCA` su un file che c'è sul disco e git non versiona** chiudeva con «aggiungilo e committa, con `git
  add -f` se un `.gitignore` lo esclude»: un comando a metà, e su un file escluso dai pattern della sparse checkout
  `git add -f -- <file>` esce 1 («outside of your sparse-checkout definition»). Adesso stampa il comando intero,
  `git add -f -- <file>`, con `--sparse` quando la sparse checkout è attiva; `-f` su un file che nessun
  `.gitignore` esclude non cambia niente. Lo stesso nelle due righe sorelle: il link sulla strada che git non
  versiona, e la forma del disco diversa dall'indice. Se il comando prende davvero il file lo chiede a git, con
  `--dry-run`. Dentro un repo annidato `git add` dall'istanza non lo prende, e il comando non si stampa: la riga
  nomina il repo annidato, e dice che un clone riceve il file solo se quel repo lo versiona e arriva ai clone di
  questo, cioè col suo commit nell'indice del repo che lo contiene, il suo url nel `.gitmodules` di quel repo e quel
  commit pubblicato a quell'url, e così ogni repo fra lui e questo. Anche con un nome che porta un a capo, un altro
  carattere di controllo o un backtick il comando non si stampa, perché un comando su una riga, fra backtick, non lo
  porta intatto.
- **La riga su una cartella al posto di un file spedito**, quando nell'indice c'è un repo annidato marcato a mano
  skip-worktree o assume-unchanged, diceva `git add -f -- <file>`, che col primo bit esce 1 e col secondo esce 0
  lasciando il repo annidato nell'indice. Adesso toglie prima il bit (`git update-index --no-skip-worktree --
  <file>`, o `--no-assume-unchanged`), e dice perché.
- **La riga su un repo annidato il cui `.gitmodules` dell'indice git non legge come configurazione** diceva
  «correggilo, mettilo in staging e committa» a parole: con `.gitmodules` escluso dalla sparse checkout `git add`
  esce 1, e col bit messo a mano e il file tolto dal disco esce 0 senza toccare l'indice. Adesso, se il file non è
  sul disco, il rimedio lo rimette com'è nell'indice togliendo i bit che servono, e stampa lo staging, `git add -f
  --sparse -- .gitmodules`, preceduto da `git update-index --no-skip-worktree -- .gitmodules` dove il bit resta; e
  lo stampa anche col file sul disco uguale, per git, a quello dell'indice, togliendo prima un bit messo a mano;
  diverso, resta a parole, perché lo staging del disco butterebbe ciò che sta solo nell'indice, e così se git il file
  non lo legge. Con un link o una cartella al posto di
  `.gitmodules` resta a parole, perché `git add` metterebbe in staging quelli, e la riga lo dice, insieme al fatto che
  al loro posto va un file.
- **Un `.gitmodules` che git legge solo fino a una certa riga** (per esempio i marcatori di un conflitto committati
  attorno alle righe `url`): il rimedio del repo annidato diceva che nessuna copia di `.gitmodules` porta l'url,
  mentre il file lo porta fra i marcatori, e con `.gitmodules` escluso dalla sparse checkout lo rimetteva senza dire
  di correggerlo. Adesso nomina le copie che git non legge per intero, dove cercare l'url, e dopo averlo rimesso,
  dall'indice o dall'ultimo commit, dice di correggerlo prima di aggiungere l'url.

## 2026-11-22 (centosessantatreesimo giro: `template-check`, il `.gitignore` col bit assume-unchanged, i residui delle skill escluse, i rimedi che lasciavano il bit e i nomi letti come pattern)
### Che cosa risponde `template-check` su un `.gitignore` tolto dal disco, sulle skill escluse, e che cosa dicono i suoi rimedi

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde, e che cosa dice di
fare. Un repo che ieri usciva 3 può uscire 1, e uno che usciva 1 può uscire 0.

- **Un `.gitignore` marcato assume-unchanged e tolto dal disco** usciva dal giro precedente con la `Nota` sui file
  esclusi, «non confrontato», che conta come controllo non eseguito. Ma git, senza il file sul disco, ne rilegge
  le regole dall'indice solo se la voce porta il bit skip-worktree: con il solo assume-unchanged `.local/` e
  `CLAUDE.local.md` non sono più ignorati, e un `git add -A` li consegna a tutti i clone. Adesso esce `MANCA`, che
  conta come divergenza, col rimedio: `git update-index --no-assume-unchanged -- .gitignore`, poi `git checkout --
  .gitignore`. Il giro precedente diceva che un file così «ha la stessa `Nota` di uno escluso dalla sparse
  checkout»: per `.gitignore` era falso. Con il bit skip-worktree la `Nota` resta, perché lì git le regole le
  applica; e resta per `.gitattributes`, che git rilegge dall'indice con tutti e due i bit, e per lo slot
  `hooks/pre-commit`, che tolto dal disco git non lancia con nessuno dei due.
- **Una skill il cui `SKILL.md` è escluso dalla sparse checkout**, o marcato a mano con uno dei due bit: i suoi
  blocchi vecchi si cercavano sul disco, e un appunto mai committato, o il bersaglio non versionato di un link
  versionato verso un file del repo, uscivano `RESIDUO` (uscita 1), mentre nessun clone li riceve finché non li
  aggiungi a git, e qui Claude Code la skill non la carica. Adesso la ricerca li salta, e quei due casi escono 0
  (aggiunti a git, escono di nuovo `RESIDUO`); ogni altro markdown di quella
  skill si legge sul disco come prima, quindi un blocco vecchio in un file versionato, anche se non ancora
  committato, o in un link versionato verso un file fuori dal repo, esce `RESIDUO`.
- **Tre rimedi lasciavano il bit messo a mano**: la `Nota` su `hooks/` assente dal disco con voci marcate
  skip-worktree, la riga su una cartella al posto di un file spedito, e il rimedio che rimette `.gitmodules` intero
  com'è nell'indice. Senza
  sparse checkout dicevano `git checkout --ignore-skip-worktree-bits`, o `git checkout --` col bit assume-unchanged,
  che rimettono i file e lasciano il bit: poi `git add` ignora il disco, e una modifica a quei file non arriva al
  commit. Adesso il rimedio toglie prima il bit
  (`git update-index --no-skip-worktree -- <file>`, e `--no-assume-unchanged` con un comando suo, per primo), poi
  rimette il file con `git checkout --`. La `Nota` su `hooks/` intera adesso vede anche le voci col bit
  assume-unchanged, che prima rimetteva lasciandole marcate. **Se hai già seguito uno di quei rimedi**, guarda
  quali bit portano ancora i file (`git ls-files -v -- <file>`) e toglili come dice la voce del giro precedente,
  senza il `git checkout`, che riscriverebbe il file con la versione dell'indice.
- **Un rimedio che passa a git il nome di un file** lo passava come pattern: con una parentesi quadra nel nome,
  `git checkout -- 'x[1].md'` rimetteva anche `x1.md`, e buttava le sue modifiche non committate; lo
  stesso con `\` e con i due punti in testa al nome, e con `*`, `?` e `[!` un `git add` metteva in staging altri
  file. Adesso, dove il nome porta uno di quei caratteri, il comando porta `--literal-pathspecs` (`git
  --literal-pathspecs checkout -- 'x[1].md'`), e tocca quel file solo; un nome senza quei caratteri riceve il
  comando di prima. In una sparse checkout cone una cartella col nome che porta `*?[]` riceveva `git
  sparse-checkout add <cartella>`, che git rifiuta: adesso riceve `--skip-checks`, che la reinclude lei sola.

## 2026-11-22 (centosessantaduesimo giro: `template-check` sui file che l'indice porta e il disco no, e il rimedio che lasciava il bit)
### Che cosa risponde `template-check` su un file che l'indice porta e il disco no

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde, e che cosa dice di
fare. Un repo che ieri usciva 0 può uscire 3 o 1, e uno che usciva 1 può uscire 0 o 3.

- **Una skill il cui `SKILL.md` è escluso dalla sparse checkout**, o marcato a mano, con un blocco del kit in un
  suo altro markdown che git versiona, usciva `MANCA BLOCCO`, col rimedio di ricopiare un blocco che ogni clone
  riceve già. Adesso i markdown di una skill così si leggono da ciò che git ha nell'indice, cioè da ciò che i clone
  ricevono: il blocco si trova lì, e la riga non esce. In un markdown che git non versiona il blocco non conta, e
  la riga esce come prima; se il markdown è un link a un file che git non versiona, esce la `Nota` sui file
  esclusi, perché lì non si sa che cosa riceva un clone.
- **Un markdown di una skill escluso dal disco che nell'indice è un link** si leggeva come il percorso del suo
  bersaglio: un blocco vecchio raggiunto per quel link usciva 0, e un blocco del kit che stava lì usciva
  `MANCA BLOCCO`. Adesso il link si segue nell'indice fino al file che porta; se porta un blocco vecchio esce la
  `Nota` sui file esclusi, che conta (uscita 3), e se porta il blocco del kit la riga `MANCA BLOCCO` non esce.
  Una catena di link si segue. Dove il link non si segue (un bersaglio con un percorso assoluto, fuori dal repo,
  che git non versiona, che non finisce con il nome di un file, o il cui percorso passa per una cartella che git
  versiona come link) esce la `Nota`, perché lì non si sa che cosa porti.
- **Un file marcato assume-unchanged e tolto dal disco**: git non lo vede cancellato, quindi ogni clone lo
  riceve, ma lo strumento non lo guardava. Un blocco vecchio in un markdown di skill così usciva 0, e un file
  spedito così usciva `MANCA`: adesso hanno tutti e due la `Nota` sui file esclusi, come uno escluso dalla sparse
  checkout. E con lo `SKILL.md` così di una skill dell'istanza che non porta blocchi del kit, accanto a un'altra
  skill sul disco, un blocco vecchio in un suo markdown sul disco usciva 0: adesso esce `RESIDUO`.
- **Il rimedio della `Nota` sui file esclusi, senza sparse checkout**, era `git checkout
  --ignore-skip-worktree-bits -- <file>`, che rimette il file e lascia il bit: poi `git add` ignora il disco, e
  chi toglieva un blocco vecchio seguendo le righe arrivava a un'uscita 0 col blocco ancora in ciò che i clone
  ricevono. Adesso è `git update-index --no-skip-worktree -- <file>`, poi `git checkout -- <file>`. Un file col
  bit assume-unchanged riceve per primo `git update-index --no-assume-unchanged -- <file>`, anche in una sparse
  checkout, dove `git sparse-checkout add` quel bit non lo toglie. **Se hai già seguito il rimedio vecchio** su
  un file che hai poi cambiato, guarda quali bit porta ancora (`git ls-files -v -- <file>`) e toglili tutti, un
  comando per bit: `git update-index --no-assume-unchanged -- <file>` se la lettera è minuscola, e `git
  update-index --no-skip-worktree -- <file>` se è `S` o `s` (con `s` servono tutti e due). **Senza** il `git
  checkout`, che riscriverebbe il file con la versione dell'indice e cancellerebbe la tua modifica; poi rimetti in
  staging la modifica.
- **Lo slot `hooks/pre-commit` registrato non eseguibile, col bit skip-worktree e tolto dal disco**, riceveva
  accanto alla riga sul modo, che rimette il bit, anche la `Nota` sui file esclusi, che adesso dice di toglierlo.
  Adesso esce la sola riga sul modo; se lo slot resta escluso, la `Nota` esce al giro dopo.

## 2026-11-22 (centosessantunesimo giro: `template-check` guarda dove una sparse checkout toglie i file dal disco, e i suoi rimedi lì non escono più 1)
### Che cosa risponde `template-check` su un markdown di skill escluso, su un rimedio in una sparse checkout e sull'url di un repo annidato

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 0 può uscire 3 o 1, e uno che usciva 1 può uscire 3.

- **Un blocco del kit vecchio in un markdown di una skill escluso dalla sparse checkout**, o marcato
  skip-worktree a mano, usciva 0: la ricerca dei blocchi residui guardava solo il disco, mentre ogni altro
  clone riceve il file e lo carica. Adesso il file si legge da ciò che git ha nell'indice, e se porta un
  blocco `kit:normativo` che nessuna skill del template porta, o non si legge (cifrato, non UTF-8, marcatori
  sbilanciati), esce la `Nota` sui file esclusi, che conta (uscita 3), col comando che lo rimette sul disco;
  lì il controllo dei residui stampa la riga col suo rimedio. Un markdown escluso senza blocchi, o con i soli
  blocchi che il template porta, non fa uscire niente di nuovo. Vale anche per `.MD` e `.markdown`, e in quel
  caso un blocco del kit che stava solo lì, che usciva `MANCA BLOCCO`, adesso esce con la `Nota`. E con lo
  `SKILL.md` di una skill escluso dalla sparse checkout, o marcato skip-worktree a mano, la ricerca non
  entrava nella skill: con un'altra skill sul disco, un blocco residuo in un suo markdown che sul disco c'è
  usciva 0, adesso esce `RESIDUO`.
- **Tre rimedi che stampano `git add -f` o `git rm --cached`** uscivano 1 («outside of your sparse-checkout
  definition») su un path escluso dai pattern della sparse checkout: quello di una cartella al posto di un file
  che git non ha più, e i due di un file che nell'indice è un link, su un clone con `core.symlinks` spento. I
  due del link uscivano 1 anche su una voce marcata skip-worktree a mano, senza sparse checkout. Adesso tutti e
  tre portano `--sparse` ogni volta che una sparse checkout è attiva (anche su un path che i pattern includono,
  dove il flag non cambia niente), e i due del link anche quando la voce porta il bit; fuori da questi stati i
  comandi sono quelli di prima.
- **Un repo annidato che è una cartella che il template spedisce, o sta sotto una di loro (per esempio
  `.claude/hooks`, o una skill), il cui url il `.gitmodules` dell'indice non porta**, o porta in un `.gitmodules`
  che git non legge come configurazione, usciva 0 se al suo posto non c'era un link: un clone nuovo riceve quel `.gitmodules`, e lì `git submodule update --init` fallisce.
  Succedeva anche dopo aver eseguito il rimedio della riga sul link, con lo staging dell'url fallito per la
  sparse checkout o per un bit messo a mano. Adesso esce `DIVERGE`, uscita 1, col rimedio che mette l'url nel
  `.gitmodules` dell'indice e chiude con un commit (o, se quello dell'indice git non lo legge, con quello di
  correggerlo; se il passo lo rimette intero dall'ultimo commit, che porta l'url, non c'è niente da
  committare, e la riga lo dice). Non esce se nessun `.gitmodules` che git legga dichiara il path del repo annidato e quello
  dell'indice si legge, né con `.gitmodules` in conflitto; con un link al suo posto, se esce la riga sul link resta solo
  quella, che lo stesso passo lo porta già.
- **Tre frasi**: con i due bit insieme il motivo dello staging dice «farebbero», non «farebbe»; e nella voce
  del centocinquantanovesimo giro, quella su un markdown di skill escluso e su `.gitmodules` escluso, due frasi
  sono corrette: quella su «sul disco non è un file regolare» (la
  frase resta, qualificata come lo stato letto prima dei passi) e quella sulla `Nota` che nomina il file in
  cui il blocco sta (se uno dei markdown esclusi non si legge, li nomina tutti).

## 2026-11-22 (centosessantesimo giro: su una catena di link `template-check` incolpava il link sbagliato, e diceva dentro un bersaglio che sta fuori)
### Che cosa risponde `template-check` su una catena di link che passa per la cartella del tuo repo

**ISTANZE (manuale)**: non c'è niente da ricopiare, e l'uscita non cambia: cambia quale link nomina una riga
`MANCA` e che cosa dice del bersaglio.

- **Su una catena di link, un link interno con un percorso assoluto**, o relativo che esce dalla cartella
  del tuo repo e ci rientra per nome, faceva nominare nel `MANCA` il link esterno che lo contiene, col
  rimedio di rendere relativo un link che lo era già. Per esempio, con `access-matrix.md -> lnk/access-matrix.md`
  e `lnk` assoluto, la riga incolpava `access-matrix.md`. Adesso nomina `lnk`.
- **Una catena che esce dal tuo repo e ci rientra attraverso un link che sta fuori** usciva `MANCA` con
  una causa e un rimedio del link nominato («ci rientra per nome», o «con un percorso assoluto» e «rendilo
  relativo»), e il rimedio eseguito non toglieva la deviazione. Adesso la
  riga dice che la strada rientra attraverso un link che sta fuori, dove sta il bersaglio, e chiede di
  correggere la catena perché non esca dal tuo repo per tornarci. Quale link sia da correggere lì è una
  domanda ancora aperta sui link che portano fuori, e la riga non lo sceglie.
- **Un link che rientra nella cartella del tuo repo e poi ne esce di nuovo** usciva `MANCA` con «il
  bersaglio sta dentro l'istanza». Adesso la riga dice che il bersaglio sta fuori. Per uno con un percorso
  assoluto che passa per un link del tuo repo il rimedio resta «rendilo relativo»; per uno relativo che passa
  per la cartella del tuo repo col suo nome (`../<nome della cartella>/../<cartella fuori>/t`) il rimedio è
  togliere quel passaggio (`../<cartella fuori>/t`), perché su un clone in una cartella con un altro nome quel
  passaggio non c'è e la strada è rotta.

## 2026-11-22 (centocinquantanovesimo giro: quattro residui di `template-check` dal giro precedente, fra cui una regressione)
### Che cosa risponde `template-check` su un markdown di skill escluso, su `.gitmodules` escluso e su una cartella al posto di un file che nessun controllo apre

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 3 può uscire 0 o 1, e uno che usciva 0 può uscire 1.

- **Un markdown di una skill escluso dalla sparse checkout, o marcato skip-worktree a mano**, su
  un'istanza sana usciva 3 da ieri, con una `Nota` che diceva il file «non confrontato», anche quando i
  blocchi del kit erano già tutti sul disco e non c'era niente da confrontare: per esempio un file di
  una skill tua che escludi apposta, o un markdown in più della skill del kit. Il rimedio della `Nota`
  obbligava a rimettere sul disco file che avevi escluso. Adesso esce di nuovo 0. La `Nota` esce ancora
  quando un blocco del kit non è sul disco e sta nel file escluso, letto da ciò che git ha nell'indice, e
  con un'altra skill sul disco nomina quel file, o tutti i markdown esclusi se uno di loro non si legge da
  ciò che git ha nell'indice, perché il blocco può stare lì; se un blocco manca anche lì esce il `MANCA BLOCCO`, senza
  più una `Nota` sui file esclusi che sono stati letti e non lo portano.
- **`.gitmodules` escluso dalla sparse checkout, o marcato skip-worktree a mano e tolto dal disco**, con
  un repo annidato da rimettere: il rimedio cominciava con `git checkout -- .gitmodules`, che lì esce 1;
  il passo dopo, eseguito lo stesso, creava un `.gitmodules` col solo url, e `git submodule update`
  usciva 128. Adesso il comando è `git checkout --ignore-skip-worktree-bits -- .gitmodules`, ogni volta che
  il file porta il bit o che una sparse checkout è attiva (git nasconde il bit finché al suo posto c'è
  qualcosa sul disco, per esempio una cartella, e lo rimette appena la sposti). Lo stesso flag, per la stessa
  ragione, prende il rimedio di un file spedito al cui posto c'è una cartella. Dove il rimedio aggiunge anche
  la sezione del repo annidato, la mette in staging con `git add -f --sparse -- .gitmodules`, preceduto da
  `git update-index --no-skip-worktree -- .gitmodules` o `--no-assume-unchanged --` se il file porta un bit:
  `git add .gitmodules` in quello stato esce 1, e anche senza bit se la sparse checkout lo esclude o un
  `.gitignore` lo ignora. Se l'url va messo in staging a mano dopo che il rimedio ha toccato `.gitmodules`, la
  riga nomina la causa nello stato che lo strumento ha letto, i bit per primi e tutti e due se ci sono, e dice
  che lo stato che esce dai passi prima non è verificato. Così anche quando la causa letta è «sul disco non è un
  file regolare», di un file che il passo prima rimette: la frase resta, qualificata come lo stato letto prima
  di quel passo (questa voce diceva che la frase non esce più, e l'uscita la stampa ancora: corretta nel
  centosessantunesimo giro).
- **Una cartella al posto di `.deixis-rules` del function repo**, cioè di un file spedito che nessun
  controllo apre perché non porta righe del kit, usciva 0, anche dopo un commit che la consegnava ai
  clone. Adesso esce `DIVERGE`, uscita 1, con la riga e il rimedio che gli altri file spediti hanno da
  ieri: togli la cartella, poi rimetti il file com'è nell'indice o nell'ultimo commit, o a mano se git
  non lo ha più. `.refs-allow` e `.gitattributes-encrypted-overlay` restano fuori, come per la loro
  assenza, e così il path della skill del template quando l'istanza l'ha rinominata.
- **Una cartella al posto di un file spedito, su una cartella che git non versiona o con un indice che
  git non legge**: fuori da git la riga diceva che git non aveva il file «né nell'indice né nell'ultimo
  commit» e stampava `git add -f --`, mentre l'indice non era stato letto; con l'indice illeggibile
  stampava `git checkout HEAD --`, che lì esce 128. Adesso dice che git non risponde, o che l'indice non
  si legge e se l'ultimo commit ha il file, e nessuno dei due comandi esce.

## 2026-11-22 (centocinquantottesimo giro: sei rimedi di `template-check` che, eseguiti alla lettera, non portavano dove dicevano)
### Che cosa stampa `template-check` in sei stati in cui il suo rimedio non funzionava

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 3 può uscire 1, e uno che usciva 1 può uscire 3.

- **Lo slot `hooks/pre-commit` registrato non eseguibile e marcato skip-worktree.** Il rimedio di
  ieri, `git update-index --cacheinfo`, toglieva il bit senza dirlo: una modifica allo slot che avevi
  nascosto a git tornava visibile, e un `git commit -a` l'avrebbe consegnata a tutti i clone; con lo
  slot tolto dal disco, dopo il rimedio usciva un `MANCA hooks/pre-commit` senza rimedio e il commit
  di prova non faceva girare nessun controllo. Adesso il rimedio rimette il bit subito dopo, con `git
  update-index --skip-worktree hooks/pre-commit`; lo stesso per il bit assume-unchanged, che quel
  comando toglie allo stesso modo, con `git update-index --assume-unchanged hooks/pre-commit`. Con lo
  slot tolto dal disco si arriva a 0 in due passi: dopo il rimedio della riga resta la `Nota` sullo slot
  escluso, e il pre-commit su quel clone non gira finché non esegui anche il suo comando, `git checkout
  --ignore-skip-worktree-bits -- hooks/pre-commit`, che lo rimette sul disco eseguibile e lascia il bit
  dov'è. Se hai
  eseguito il rimedio di ieri su uno slot marcato, guarda `git ls-files -v hooks/pre-commit`: una `H`
  maiuscola al posto della `S`, della `h` o della `s` minuscola (i due bit insieme) vuol dire che il bit
  è caduto, e lo rimetti con lo stesso comando.
- **`hooks` versionata come submodule vero.** Il rimedio diceva di spostare «la cartella hooks, che
  contiene il repo annidato»; in un submodule il `.git` della cartella è un file che rimanda a
  `.git/modules/hooks`, e i dati stanno lì. Adesso la riga lo dice, col path che il rimando nomina (o che
  nomina un `.git` che è un link), e se quel path non c'è dice che su quel clone i dati non ci sono:
  i commit che non avevi spinto non sono nella cartella spostata, e `.git/modules/hooks` non è un
  residuo da cancellare. Se la cartella non contiene nessun repo (un clone fatto senza
  `--recurse-submodules`), la riga non dice più che lo contiene.
- **La nota sulla forma di una strada** diceva «mettila in staging con `git add`» senza il path, e
  `git add` da solo non fa niente. Adesso nomina i pezzi: `git add --sparse -- <pezzo>` (`--sparse`
  perché su un pezzo escluso da una sparse checkout git lo rifiuterebbe); se il pezzo porta il bit
  skip-worktree messo a mano, o il bit assume-unchanged, prima lo toglie con `git update-index
  --no-skip-worktree --` o `--no-assume-unchanged --`, perché con il bit `git add` esce 0 senza guardare
  il disco.
- **Una skill esclusa dalla sparse checkout, o marcata skip-worktree a mano, accanto a un'altra skill
  presente** dava un `MANCA BLOCCO` per ogni blocco della skill esclusa, uscita 1, mentre i blocchi
  stanno nel file escluso che l'indice porta e un clone riceve. Adesso esce la `Nota` sulla cartella
  esclusa, uscita 3, come quando la skill esclusa era l'unica. Un blocco che non sta nemmeno nel file
  escluso, letto da ciò che git ha nell'indice, esce ancora `MANCA BLOCCO`.
- **Un file spedito al cui posto sul disco c'è una cartella** (per esempio `CLAUDE.md`, `README.md`,
  `access-matrix.md`, `.gitattributes`, `.gitignore`, i file di regole che lo strumento confronta come
  `.deixis-rules` e `.frontmatter-rules` dell'umbrella, `.claude/settings.json`, lo `SKILL.md` di una
  skill, e nel function repo `index.md`, `log.md` e il README di tools) usciva come `Nota` «non si legge (IsADirectoryError)», uscita 3, o con una
  riga senza rimedio; lo `SKILL.md` di una skill rinominata, o accanto a un'altra skill, usciva solo
  con un `MANCA BLOCCO` per ogni blocco, che mandava a ricopiarli altrove. Adesso esce `DIVERGE` (`MANCA` per lo `SKILL.md`), uscita 1, che dice che è una
  cartella e la toglie (`rmdir` se è vuota, se no la riga dice di spostarla fuori dal repo), poi rimette
  il file com'è nell'indice con `git checkout --`, o, se l'indice non lo porta più, com'è nell'ultimo
  commit con `git checkout HEAD --`, che butta ciò che hai in staging al suo posto (i file della
  cartella, un repo annidato, la sua cancellazione: la riga lo dice, e va salvato prima); se nemmeno
  l'ultimo commit lo ha, la riga dice di
  rimetterlo a mano e di metterlo in staging con `git add -f --` (`-f` perché un `.gitignore` che lo
  esclude farebbe rifiutare il comando). Se il file è in conflitto nell'indice, la riga dice di risolvere
  prima il conflitto, senza comando, perché quale versione tenere è una scelta. Se il file è marcato skip-worktree il
  comando è `git checkout --ignore-skip-worktree-bits --`, e se nell'indice è un link lo rimette com'è
  (su un clone con `core.symlinks=false` come git lo tiene lì, un file col nome del bersaglio: come lo
  strumento giudica poi quel file non cambia con questo giro).
  Il profilo (`company-profile.md`), che l'istanza può rinominare, tiene il `MANCA` che aveva («c'è ma è
  una cartella, non un profilo») e riceve in più la riga `DIVERGE` col rimedio: due divergenze per una
  causa sola, e il rimedio della seconda le toglie tutte e due.
- **Un repo annidato che `.gitmodules` dichiara per path e non per url**, su un clone che non lo ha
  mai inizializzato, con un link al suo posto: il rimedio `git submodule update --init` usciva 128
  («No url found») e la riga tornava. Adesso la riga dice che l'url manca e dove va, nella sezione di
  quel submodule in `.gitmodules`, con il comando `git config -f .gitmodules` se il valore lo porta
  un'altra copia di `.gitmodules` (l'indice o l'ultimo commit) o la configurazione del tuo clone, e a
  parole se non lo porta nessuno, perché allora il valore lo sai solo tu. L'url deve stare anche nel
  `.gitmodules` dell'indice, che è ciò che un clone nuovo riceve: lo dice anche quando sta solo nella
  configurazione del tuo clone, o solo sul disco, dove il rimedio funziona lo stesso. Il comando per
  metterlo in staging, `git add -f --sparse -- .gitmodules`, esce solo nello stato in cui non fa danni:
  `.gitmodules` è un file vero e non un link, non è in conflitto, non porta i bit skip-worktree o
  assume-unchanged, e nell'indice è uguale all'ultimo commit o al disco. In ogni altro stato la riga dice
  a parole di metterlo nell'indice senza toccare il resto, e perché lì un comando non è sicuro.

## 2026-11-22 (centocinquantasettesimo giro: `hooks/` come repo annidato non è più accettata, e lo slot che git salta non esce più pulito)
### Che cosa risponde `template-check` su `hooks/` versionata come repo annidato e su uno slot che non è eseguibile

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 0 o 3 può uscire 1.

- **`hooks` versionata come repo annidato** (un submodule, o un repo con un suo `.git` dentro la
  cartella) usciva 0 con la cartella piena, ma chi clona senza `--recurse-submodules` riceve una
  cartella vuota, e gli hook del kit non girano senza che nessuno lo veda. Non è la forma in cui il kit
  spedisce gli hook, che si copiano come file in una cartella versionata: adesso esce `DIVERGE
  hooks/` in ogni stato (piena, vuota, tolta dal disco, sostituita da un link o da un file, in
  conflitto dopo un merge), con una riga sola e senza un `MANCA` per ogni hook, e il rimedio lo
  converte in file: togli il repo annidato dall'indice con `git rm --cached -f -q --sparse hooks`, sposta fuori
  dal repo la cartella `hooks`, che contiene il repo annidato col suo `.git` (in un submodule vero no: lì
  il `.git` rimanda a `.git/modules/hooks`, dove stanno i dati; corretto nel giro successivo, lo stesso
  giorno), ricopia i file del kit in
  una cartella `hooks/` nuova, rendi eseguibile lo slot con `chmod +x hooks/pre-commit` e mettili
  nell'indice con `git add -f --sparse --chmod=+x --` seguito dai loro nomi, che la riga elenca
  (`--chmod=+x` perché con `core.fileMode=false` git li registrerebbe non eseguibili, `-f` perché un
  `.gitignore` che li esclude farebbe rifiutare il comando, come sul personal-tier, `--sparse` perché
  una sparse checkout che esclude `hooks`, o il bit skip-worktree messo a mano sul repo annidato,
  farebbero rifiutare il `git add` o il `git rm`). Dalla cartella spostata, o da
  quella a cui puntava il link che ha preso il posto di `hooks`, rimetti a mano ciò che è tuo: lo slot `pre-commit`, se era un file con le righe che invocano
  `kit-precommit.sh`, e i file del tuo clone che il `.gitignore` tiene fuori dall'indice, come
  `hooks/pre-push`; il resto resta lì, e se versionarlo lo decidi tu. Con il `.git` del repo annidato
  dentro la cartella `git add` lo rimetterebbe nell'indice com'era. Se al posto di `hooks` c'è un link
  il rimedio lo toglie con `rm hooks`; se c'è un file, che git non ha, dice di spostarlo. `.gitmodules` non lo tocca: una sezione
  rimasta per `hooks` un clone la ignora, anche con `--recurse-submodules`. Dopo il push, su un altro
  clone col submodule inizializzato `git pull` si ferma sui file non tracciati: lì lo strumento stampa la
  stessa riga, e dopo il rimedio il pull passa. Ieri lo strumento diceva di
  rimettere il repo annidato con `git submodule update`: era il rimedio verso la forma che adesso
  rifiuta.
- **Lo slot `hooks/pre-commit` registrato non eseguibile** (nell'indice `100644`) usciva pulito,
  mentre git lo salta a ogni commit («ignored because it's not set as executable») e nessun controllo
  del kit gira, privacy guard compreso; ogni clone lo riceve così. Adesso esce `DIVERGE`, col rimedio
  `chmod +x hooks/pre-commit` e, nell'indice, `git update-index --cacheinfo` col modo `100755` e il
  blob che l'indice ha già, poi il commit: cambia il solo modo, e una modifica che hai solo sul disco
  non finisce in staging. Se lo slot non è sul disco il rimedio lo rimette dopo, con `git checkout --
  hooks/pre-commit`, salvo che l'indice lo marchi skip-worktree (ma `--cacheinfo` toglie quel bit, e il
  rimedio non lo rimetteva: corretto nel giro successivo, lo stesso giorno). Esce anche se lo slot che git
  usa davvero, presente e con le righe che invocano il kit, non è eseguibile sul disco (per esempio
  con `core.fileMode=false` e l'indice che lo registra eseguibile), e così lo slot in `.git/hooks`
  quando il tuo clone non ha `core.hooksPath`, anche se lo slot committato in `hooks/` invoca il kit:
  lì il rimedio è il solo `chmod +x`. Se lo slot si legge attraverso una `hooks/` collegata, che
  un'altra riga rifiuta, il rimedio passa da quella, perché `chmod` cambierebbe il bersaglio del link.
- **Su un clone con `core.symlinks=false`**, il rimedio per lo slot che nell'indice è un link finiva
  con `git add -f hooks/pre-commit`, che registrava lo slot ricopiato `100644`: `cp` sopra il file del
  link ne conserva il modo. Adesso finisce con `chmod +x hooks/pre-commit` e `git add --chmod=+x -f
  hooks/pre-commit`. Se hai seguito il rimedio di ieri su quello slot, rilancia lo strumento: la riga
  sullo slot non eseguibile te lo dice.

## 2026-11-21 (centocinquantaseiesimo giro: i rimedi che `template-check` stampava in uno stato di git di bordo, sbagliati, rifiutati o in tondo)
### Che cosa risponde `template-check` su una cartella esclusa dalla sparse checkout, su un repo annidato non inizializzato e su un file il cui posto è occupato

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 1 può uscire 3, per i primi due casi qui sotto; negli altri l'uscita resta quella e cambia
il rimedio, che adesso si esegue.

- **Un file spedito che il tuo clone esclude dalla sparse checkout**, o che l'indice marca
  skip-worktree a mano, usciva `MANCA`, e per il link `.agents/skills` il rimedio era un `git
  checkout` che git rifiuta. Il file è nell'indice e un clone lo riceve: adesso esce una `Nota` per
  cartella di primo livello, che conta (uscita 3), col comando che lo rimette sul disco per
  confrontarlo: `git sparse-checkout add` con le cartelle in modalità cone, coi path preceduti da `/`
  in modalità no-cone, `git checkout --ignore-skip-worktree-bits --` coi path se la sparse checkout
  non è attiva. Vale anche per un file solo di `hooks/`, per lo slot, per il profilo e per la skill
  rinominati, quest'ultima quando nessun'altra skill è sul disco: accanto a un'altra skill escono
  ancora dei `MANCA BLOCCO`, ed è un difetto aperto.
- **`hooks` versionata come repo annidato, con la cartella vuota sul disco** (un clone fatto senza
  `--recurse-submodules`) usciva con un `MANCA` per ogni hook, come se andassero ricopiati lì dentro.
  Adesso esce una `Nota` sola, che conta, col rimedio del repo annidato: `git submodule update --init
  --checkout -- hooks` se `.gitmodules` lo dichiara. Se il repo annidato è in conflitto nell'indice,
  dopo un merge, la `Nota` chiede prima di risolvere il conflitto: lì `git submodule update` risponde
  «Skipping unmerged submodule» ed esce 0 senza rimettere niente.
- **Un `.gitmodules` sul disco che non si legge o non dichiara `hooks`** (un link rotto, una
  cartella, un file vuoto), con l'indice che lo dichiara: il rimedio diceva che il contenuto del repo
  annidato non arriva da questo repo. Arriva: adesso dice di rimettere `.gitmodules` con `git
  checkout -- .gitmodules`, poi `git submodule update`. Se sul disco `.gitmodules` è una cartella con
  dei file dentro, la riga dice prima di spostarla fuori dal repo, perché quel `git checkout` la
  toglierebbe con tutto ciò che contiene. Se invece il `.gitmodules`
  che verrebbe sostituito porta qualcosa (sul disco un file con del contenuto, o uno qualunque
  nell'indice, dove è uno stato in staging), la riga dice di rimettere la sola sezione di `hooks`, che
  mostra `git show :.gitmodules`, perché il `checkout` cambierebbe anche il resto; se la sezione viene
  dall'ultimo commit, dice anche di metterla in staging con `git add .gitmodules`, salvo che anche
  l'indice porti un suo `.gitmodules`: lì l'unione è a mano, e la riga dice di rimettere la sezione in
  tutti e due senza un comando che sovrascriva. Un `.gitmodules`
  tolto anche dall'indice si rimette dall'ultimo commit, e la riga dice perché: finché `hooks` è
  nell'indice, un commit senza `.gitmodules` lascia chi clona senza il suo indirizzo.
- **Un file spedito a cui si arriva attraverso un link che c'è solo sul disco**, con un file regolare
  al suo posto nell'indice, usciva `MANCA` col rimedio `git add -f`, che git rifiuta («beyond a
  symbolic link»). Adesso la riga dice perché, e il rimedio è la forma del pezzo collegato: un link
  relativo dentro l'istanza si mette in staging con `git add`, uno assoluto non è giusto nemmeno lui,
  e per uno che arriva fuori dall'istanza la riga non sceglie, perché se un file spedito possa
  arrivare da fuori è una domanda ancora aperta. Sotto `.claude/hooks/` quel `MANCA` non esce più,
  perché la riga sulla cartella collegata lo dice già.
- **Lo slot `hooks/pre-commit`, un hook o una regola che sul disco sono una cartella** ricevevano il
  rimedio di ricopiare il file, e con `cp` il file finiva dentro la cartella. Adesso il rimedio
  comincia togliendo la cartella: con `rmdir` se è vuota; se contiene dei file la riga dice di
  spostarla fuori dal repo, e non stampa nessun comando che li cancelli.
- **Su un clone con `core.symlinks=false`**, un file che nell'indice è un link (un hook, lo slot, una
  regola, un `.gitattributes`) riceveva il rimedio di ricopiarlo: git conserva il link anche dopo il
  `git add`, e la riga restava identica. Adesso il rimedio comincia togliendolo dall'indice con `git
  rm --cached -f`, e finisce rimettendo nell'indice il file ricopiato con `git add`.

## 2026-11-21 (centocinquantacinquesimo giro: i link che `template-check` non vedeva, sullo slot, sui dotfile di git e sul solo disco)
### Che cosa risponde `template-check` su uno slot collegato, su un dotfile di git collegato e su un file collegato sul solo disco

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 0 può uscire 1, per uno dei primi tre casi qui sotto, o 3 se sul terzo un repo annidato
non risponde; uno che usciva 3 perché lo slot o un
dotfile di git collegati non si aprivano può uscire 1, perché il link è già una divergenza; uno che
usciva 1 per un link con un percorso assoluto verso fuori dall'istanza può uscire 0, per il quarto.

- **Lo slot `hooks/pre-commit` che è un link** usciva 0 se il bersaglio invocava i controlli del kit,
  anche quando il bersaglio stava in una cartella ignorata o fuori dal repo: su un clone il link non
  risolve, e `git commit` esce 0 senza nessun controllo del kit, guard della privacy compreso. Adesso
  esce `DIVERGE hooks/pre-commit: e' un symlink, non una copia`, come ogni altro file di `hooks/`,
  qualunque cosa invochi il bersaglio, anche rotto. Se il link è committato, il rimedio è togliere il
  link e rimettere al suo posto un file: il `pre-commit` del kit, o il tuo con le righe che invocano i
  controlli del kit. Se è sul solo disco, al posto del file che git ha già, la riga dice `sul disco e'
  un symlink` e il rimedio è rimettere sul disco il file com'è nell'indice. La riga sullo slot che non invoca il kit, con le righe da aggiungere, non esce più
  per un link, perché eseguita alla lettera scriveva nel suo bersaglio.
- **Un `.gitattributes` o un `.gitignore` che è un link** usciva 0: git non segue questi due file
  quando sono un link, quindi le loro righe non valgono, comprese quelle che dichiarano cifrato un file
  o che normalizzano i fine riga, mentre lo strumento le leggeva attraverso il link. Adesso esce
  `DIVERGE`, nell'indice o sul solo disco al posto del file che l'indice porta.
- **Un file o una cartella spediti che nell'indice sono un file o una cartella vera, e sul solo disco
  un link a qualcosa dentro l'istanza che git non versiona** (una cartella ignorata come `.local/`), o
  con un percorso assoluto, uscivano 0 finché
  un commit non toglieva il file a chi clona. Adesso esce `MANCA` già prima, e dice che oggi un clone
  lo riceve dall'indice e che un commit che prende il disco senza ciò a cui il link arriva glielo
  toglierebbe: rimetti sul disco la forma dell'indice, o versiona ciò a cui il link arriva. Vale per `CLAUDE.md`,
  `access-matrix.md`, `.claude/settings.json`, la cartella `tools/` del function repo e ogni altro file
  spedito fuori da quelli che lo strumento rifiuta già come link, profilo compreso. Più link sul disco
  allo stesso bersaglio sono una riga sola. Se sulla strada del disco un repo annidato non risponde,
  esce la `Nota` che lo dice, che conta: uscita 3. Un link a qualcosa fuori dall'istanza resta com'è: è
  una domanda ancora aperta. Una voce precedente diceva che un file regolare nell'indice sostituito sul
  disco da un link non esce più `MANCA` per il bersaglio del link: adesso esce, quando il bersaglio non
  arriva ai clone, ma con la causa giusta, cioè che il file oggi arriva dall'indice.
- **Un link con un percorso assoluto scritto come `<cartella dell'istanza>/../x`** usciva `MANCA` con
  la causa «il bersaglio sta dentro l'istanza» per un bersaglio che sta fuori. Passare per l'istanza
  non è rientrarci: adesso è trattato come qualunque link assoluto verso fuori, che lo strumento lascia
  com'è. Un link relativo che passa per la cartella dell'istanza col suo nome resta `MANCA`, perché su
  un clone con un altro nome si rompe.
- **La riga su `hooks/` collegata sul solo disco, quando nell'indice `hooks` è un file**, non portava
  nessun rimedio. Il giro precedente aveva tolto «ricopiali» contando sulla nota in coda alla riga, ma
  quella nota, in questo stato, dice solo che nessuna delle due forme è giusta: la frase della voce
  precedente, «in coda alla stessa riga c'è già il rimedio giusto», qui non era vera. Adesso la riga
  dice di togliere il link e ricopiare i controlli. Lo stesso vale per la riga sulla cartella `.claude/`
  o `.claude/hooks/` nello stesso stato. La riga su `.agents/` un rimedio lo aveva già, rimetterla come
  cartella: adesso comincia col togliere il link, sul solo disco come nell'indice, perché lavorare dentro
  un link scrive nel suo bersaglio.
- **Il rimedio su un `hooks` versionato come repo annidato e tolto dal disco** diceva che il suo
  contenuto non arriva da questo repo quando `.gitmodules` mancava dal solo disco, mentre `git
  submodule update`, che lo legge dall'indice o dall'ultimo commit, lo rimette. Adesso lo legge da lì
  anche lo strumento, e propone di rimettere prima `.gitmodules` sul disco (`git checkout --
  .gitmodules`, o `git checkout HEAD -- .gitmodules` se è rimasto solo nell'ultimo commit), perché
  senza il prossimo commit lo toglierebbe a chi clona, e poi `git submodule update --init --checkout --
  hooks`.

## 2026-11-21 (centocinquantaquattresimo giro: i rimedi che `template-check` stampa sulle cartelle collegate, su un repo annidato e dove git rifiuta il ripristino)
### Che cosa risponde `template-check` su un repo annidato, su una cartella esclusa o in conflitto, e sotto un link che rifiuta

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 0 può uscire 3, per il primo caso qui sotto; uno che usciva 3 può uscire 1, per il secondo.

- **`hooks` versionata come repo annidato e tolta dal solo disco** usciva 0: sull'org-annex con la
  riga del passo 5 non eseguito, che non conta e dava una causa falsa, sul personal-tier senza nessuna
  riga. Adesso esce la `Nota` che conta di una cartella
  `hooks/` nell'indice e non sul disco, col rimedio di un repo annidato: `git checkout -- hooks` ne
  ricrea la sola cartella, vuota, quindi la riga dice `git submodule update --init --checkout -- hooks` se il tuo
  `.gitmodules` lo dichiara, e se no di rimettere il repo annidato al suo posto; se lì c'è un file,
  prima di toglierlo. Lo stesso rimedio prende la riga che esce quando sul disco un link sta al posto
  del repo annidato, e comincia col togliere il link: sopra un link `git submodule update` esce senza
  errori e non cambia niente.
- **`.agents` collegata a una cartella che non si attraversa** usciva 3 con la sola `Nota` sulla
  cartella chiusa, e il link si scopriva al giro dopo. Adesso esce anche `DIVERGE .agents/`, come
  `hooks/` e `.claude/` nello stesso stato.
- **La `Nota` su `hooks/` nell'indice e non sul disco** proponeva `git checkout -- hooks`, che git
  rifiuta in tre stati, e chi lo eseguiva restava fermo sulla stessa riga. Adesso con un conflitto non
  risolto sotto `hooks/` propone `git checkout -m -- hooks`, che rimette anche il conflitto da
  risolvere, e se un lato del conflitto ha cancellato un file, che `-m` non sa rimettere, chiede di
  risolvere prima tutti i conflitti sotto `hooks/` e poi di ripristinare la cartella con `git checkout --
  hooks`; con `hooks/` esclusa da una sparse checkout lo dice e propone `git sparse-checkout add
  hooks`, preceduto da `rm hooks` se al posto della cartella c'è un file, che quel comando lascerebbe
  dov'è; se la sparse checkout ne esclude solo una parte, propone `git checkout -- hooks` e dice che le
  voci escluse restano fuori; con le voci marcate skip-worktree a mano propone `git checkout --ignore-skip-worktree-bits --
  hooks`. Conta in tutti e tre: gli hook non sono stati confrontati.
- **Un file letto attraverso un link che un'altra riga rifiuta** (una regola che è un link, o un file
  sotto `hooks/`, `.claude/`, `.claude/hooks/` o `.claude/rules/` quando la cartella è un link sul disco)
  riceveva anche le righe sul suo contenuto con il loro rimedio: copiare un blocco del kit, ricopiare il
  file, togliere un blocco residuo, aggiungere una voce al `settings.json`, rimettere il `paths:`,
  aggiungere le righe che invocano il kit allo slot `pre-commit`. Eseguito alla lettera, quel rimedio
  scriveva nel bersaglio del link, che può stare fuori dal repo o essere una regola cifrata. Le righe
  restano, ma al posto del rimedio dicono che il file si legge attraverso il link e che il rimedio passa
  dalla riga sul link. La riga su una cartella collegata sul solo disco non dice più di ricopiarla,
  perché in coda alla stessa riga c'è già il rimedio giusto, rimettere sul disco la cartella com'è
  nell'indice; e le righe sul link che dicono di ricopiare (la cartella, un hook, una regola) dicono
  adesso di togliere prima il link, perché ricopiare sopra un link scrive nel suo bersaglio. Prima segui
  la riga sul link, poi rilancia: se il contenuto resta diverso, lo strumento lo dice con il suo rimedio.

## 2026-11-21 (centocinquantatreesimo giro: la regola dell'indice anche su un file spedito, sulla cartella delle regole intera e sotto una cartella collegata)
### Che cosa risponde `template-check` su un file collegato sul solo disco, sulla cartella delle regole collegata e sotto una cartella collegata

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo che
ieri usciva 0 può uscire 1, per uno dei primi tre casi qui sotto; uno che usciva 3 perché dietro una
`.claude/rules` collegata qualcosa non si guardava (un repo che non risponde, git che non risponde sul
clone, una cartella che non si attraversa) esce 1, perché la riga sulla cartella è una divergenza
certa, e la `Nota` su ciò che non si è guardato resta accanto.

- **Un hook del kit confrontato byte per byte (non lo slot `pre-commit`), un hook di Claude Code o
  una regola che nell'indice di git sono un file**, e che
  sul disco hai sostituito con un link a una copia giusta senza `git add`, uscivano 0: il prossimo
  commit consegnava proprio il link che lo strumento rifiuta. Adesso esce `DIVERGE <file>: sul disco
  e' un symlink, non una copia`, con la riga che dice che la forma giusta è quella dell'indice, da
  rimettere sul disco (`rm <file> && git checkout -- <file>`). È la regola che dal giro precedente
  valeva per le cartelle, adesso anche per il file.
- **La cartella `.claude/rules/` intera sostituita da un link** usciva 0 se le regole erano giuste,
  sul solo disco, committata, o con un percorso assoluto verso fuori dal repo, mentre un singolo file
  di regola collegato usciva già `DIVERGE`. A chi clona arriva il link, che con un percorso assoluto o
  verso fuori risolve altrove o da nessuna parte, e le regole che si caricano su innesco non si
  caricano. Adesso esce `DIVERGE .claude/rules/: ... non una cartella`: il rimedio è rimetterla come
  cartella con dentro i file che ha adesso, non ricopiarli dal template, perché una regola cifrata si
  riscriverebbe in chiaro. Con il link nell'indice le righe `MANCA` sulle regole dietro di lui (un
  bersaglio che git non versiona, un percorso assoluto da rendere relativo) non escono più accanto,
  perché mandavano a sistemare il link che questa riga rifiuta. Lo stesso con il link sul solo disco:
  lì un `MANCA` su una regola che git non versiona mandava ad aggiungerla, e git rifiuta `git add`
  attraverso il link; il file lo dice il giro dopo, a cartella rimessa. Con un link che git non
  versiona e l'indice che la cartella non la porta, esce questa riga al posto del `MANCA` sul link, e
  il rimedio si rovescia: prima diceva di committare il link, adesso di rimettere la cartella.
- **Sul personal-tier, `.claude` cartella nell'indice e link sul solo disco** usciva 0, e dopo `git add
  -A` (che per il `.gitignore` del tier non mette in staging il link e toglie dall'indice i file sotto
  la cartella) usciva `MANCA`. Adesso esce subito `DIVERGE .claude/: sul disco e' un symlink`, con la forma giusta
  nell'indice; un `MANCA` su un file della skill che git non versiona, che mandava a un `git add` che
  git rifiuta attraverso il link, non esce più accanto. Un `.claude` committato come link, dove il template sotto
  `.claude` spedisce solo una skill, resta com'era.
- **Sotto una `.claude` collegata sul solo disco**, le righe sui pezzi dentro (`.claude/hooks/` o una
  regola che nell'indice sono un link) proponevano di mettere in staging la forma del disco, e git lo
  rifiuta attraverso il link sopra («beyond a symbolic link»), e contraddicevano la riga su `.claude/`,
  che dice giusta quella dell'indice. Adesso la riga su `.claude/hooks/` non esce più accanto a
  quella su `.claude/`, né quella su `.claude/rules/`, e la riga su una regola dentro dice che è un
  link senza proporre di mettere in staging niente, né i `MANCA` sui file dentro; un difetto della
  cartella dentro, se resta, lo dice il giro dopo, quando `.claude/` è tornata vera. Vale solo per una
  `.claude` collegata sul disco: con il link nel solo indice e la cartella vera sul disco, il prossimo
  commit ne prende i pezzi, e le righe su `.claude/hooks/` e `.claude/rules/` escono accanto.

## 2026-11-21 (centocinquantaduesimo giro: `template-check` guarda anche il disco sulle cartelle che il template spedisce vere)
### Che cosa risponde `template-check` su una cartella collegata, o tolta dal solo disco

**ISTANZE**: rigenera `clone-update.md` dal template (footer `2026-11-21`), e riporta a mano nella
skill di blocco dell'umbrella la frase cambiata di `.claude/skills/org-block/SKILL.md`, nel
paragrafo che comincia con «`template-check` si legge sull'exit code»: fra le tre `Nota` che restano
fuori dal conto, «una cartella `hooks/` assente» diventa «una cartella `hooks/` assente anche
dall'indice di git». La skill è la copia di quel file che hai rinominato in `<org>-block`, oppure,
se all'istanziazione hai tenuto una skill tua per lo stesso scopo, quella. Il paragrafo sta fuori
dai blocchi del kit e la skill non porta un footer di versione, quindi `template-check` non te lo
segnala. Per il resto non c'è niente da ricopiare: cambia che cosa lo
strumento risponde. Un repo che ieri usciva 0 può uscire 1, per una cartella collegata, un link
nell'indice o `.agents/` collegata, o 3, per una cartella `hooks/` tolta dal solo disco (i quattro
casi qui sotto); uno che usciva 3 per un link sul solo disco al posto di `hooks/`, `.claude/` o
`.claude/hooks/` che l'indice porta, anche verso un bersaglio che non si raggiunge, o al posto di un
file `hooks` dell'indice, esce 1, e così uno che usciva 0 per un link a un file al posto di un file
`hooks` dell'indice.

- **Le cartelle `hooks/`, `.claude/` e `.claude/hooks/`** (queste due dove il template spedisce hook
  di Claude Code, cioè l'umbrella e il function repo; **dal centocinquantatreesimo giro anche
  `.claude/rules/`, e `.claude/` sul personal-tier per il solo link sul disco al posto della cartella
  dell'indice, ciascuna con la propria riga: vedi quella voce**) che nell'indice di git sono
  cartelle e che sul disco hai sostituito con un link, senza `git add`, uscivano 0 se il contenuto era giusto: il
  prossimo commit consegnava proprio il link che lo strumento rifiuta. Adesso esce `DIVERGE
  <cartella>: sul disco e' un symlink, non una copia`, con la riga che dice che la forma giusta è
  quella dell'indice, da rimettere sul disco (per esempio `rm hooks && git checkout -- hooks`). Vale
  anche per un link rotto, accanto ai `MANCA` dei file che sotto `.claude/` non ci sono, e per uno
  con un percorso assoluto, che non si stampa. È la regola che dal
  2026-11-04 valeva per il link `.agents/skills`, adesso per tutte e quattro: l'indice decide che
  cosa riceve un clone, e una differenza sul solo disco che il prossimo `git add -A` porterebbe nel
  commit esce `DIVERGE`. Sull'org-annex porterebbe il link; sul personal-tier, il cui `.gitignore`
  ignora tutto tranne ciò che elenca, il link non entra e escono invece dall'indice i file che
  stavano sotto la cartella: in tutti e due i casi i clone smetterebbero di ricevere la cartella.
- **Un link nell'indice al posto di una di quelle cartelle esce `DIVERGE` anche se l'hai tolto dal
  disco o è rotto**: un clone lo riceve comunque. Prima un link rotto valeva come un'assenza, e per
  `hooks/` usciva la riga del passo 5 non eseguito, che non conta. Un link rotto che git non versiona
  resta un'assenza, come prima.
- **`.agents/` sostituita da un link sul solo disco** usciva 0, e il prossimo `git add -A` toglieva
  la cartella ai clone; con il link `.agents/skills` sbagliato nell'indice usciva una riga
  che proponeva `git add`, e git lo rifiuta attraverso un link. Adesso esce `DIVERGE .agents/: sul
  disco e' un symlink, non una cartella`, e il link dentro non si giudica finché la cartella non
  torna vera. Con il link nell'indice e la cartella sul disco la riga dice `nell'indice e' un
  symlink`, come le righe sulle altre cartelle; prima diceva `e' un symlink`.
- **Una cartella `hooks/` che l'indice porta e che sul disco non c'è**, tolta senza `git rm` o
  sostituita da un file, usciva con la riga del passo 5 non eseguito, che non conta: uscita 0, e una
  causa falsa, perché il passo 5 è stato eseguito e gli hook arrivano a chi clona. A mancare è il
  confronto, e il prossimo `git add -A` li toglierebbe a tutti. Adesso esce una `Nota` che conta,
  «gli hook del kit non sono stati confrontati», col rimedio `git checkout -- hooks`, che rimette la
  cartella anche sopra un file. La riga del passo 5 resta per una cartella `hooks/` che non c'è né
  sul disco né nell'indice, e resta fuori dal conto. La `Nota` vale anche sul personal-tier, che
  il passo 5 non ce l'ha, se gli hook li hai versionati: lì prima non usciva nessuna riga, e adesso
  l'uscita è 3.

## 2026-11-04 (centocinquantesimo giro: `template-check` chiede all'indice anche se un file è un link, e guarda il link `.agents/skills`)
### Che cosa risponde `template-check` su un link

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo
che ieri usciva 0 può uscire 1, per uno dei primi due casi qui sotto; uno che usciva 3 per una
cartella sotto un repo annidato che non risponde può uscire 1; uno che usciva 1 per un link sul
disco che non hai ancora messo in staging può uscire 0, o 3 se è `hooks/` collegata a un file
(**dal 2026-11-21 non più per le cartelle `hooks/`, `.claude/` e `.claude/hooks/`, queste due dove
il template spedisce hook di Claude Code, che lì escono di nuovo 1: vedi la voce del
centocinquantaduesimo giro**); uno che usciva 0 può uscire 3 se la cartella `.agents/`
non si attraversa, se git non legge il bersaglio che l'indice porta per `.agents/skills`, o se
nell'indice `hooks` è un file e sul disco una cartella.

- **Il link `.agents/skills`**, che il template spedisce verso `../.claude/skills` perché gli agenti
  che seguono lo standard aperto trovino le skill, non lo guardava nessuno: tolto, collegato
  altrove, sostituito da una cartella, l'uscita era 0. Adesso un link a una cartella che il template
  spedisce si confronta come link. Se sul disco non c'è esce `MANCA .agents/skills`, col comando che
  lo ricrea, o che lo ripristina se l'hai tolto solo dal disco e nell'indice di git ha il bersaglio
  giusto. Se nell'indice è una cartella o un file esce `DIVERGE`, e così se è un link a un
  altro bersaglio; e se nell'indice è giusto ma sul disco l'hai cambiato senza `git add`, esce
  `DIVERGE` con la riga che dice di rimetterlo com'è nell'indice, perché il prossimo `git add` lo
  consegnerebbe così. Il bersaglio si confronta col testo del template, normalizzato rispetto alla
  cartella del link, quindi `../.claude/skills/` va bene come `../.claude/skills`; se git non legge il
  bersaglio che l'indice porta, esce una `Nota` che conta. Un link con un
  percorso assoluto, o uno che esce dalla cartella del tuo repo, esce `DIVERGE` senza stampare il
  percorso, che è un percorso della tua macchina. Il template spedisce `.agents/` come cartella vera:
  se è un link esce `DIVERGE .agents/`, una riga sola, perché sposta la cartella da cui il bersaglio
  si legge. Un repo annidato che versiona il link lo consegna lui, e lì forma e bersaglio si leggono
  dal disco, come per ogni pezzo che versiona un repo annidato: l'indice che lo strumento legge è
  quello del tuo repo. Un pezzo della strada del link che git non versiona esce
  `MANCA` col rimedio di aggiungere quel pezzo. Se manca la cartella a cui il link porta, lo dicono le
  righe sulle skill, una volta sola. Che il template spedisca un link lo dice l'indice del kit,
  quindi il controllo c'è anche su un clone del kit senza link simbolici, e un clone del kit di cui git
  non legge quel link si rifiuta, con uscita 2, come una copia del kit rotta. Su un clone Windows senza `core.symlinks` il link arriva come
  file di testo, ma nell'indice resta un link, e lo strumento non lo segnala: lì vale ancora la nota
  sui symlink della guida di onboarding.
- **Una regola, un hook di Claude Code o un hook del kit che nell'indice di git è un link**, e che
  sul disco hai sostituito con una copia senza `git add`, usciva 0, e il prossimo commit consegnava
  ai clone proprio il link che lo strumento rifiuta. Adesso esce `DIVERGE ...: nell'indice e' un
  symlink, non una copia`, e la riga dice che la forma giusta è quella del disco, da mettere in
  staging, o che non lo è nessuna delle due, se sul disco al posto di un file c'è una cartella o il
  contrario. Lo stesso per le cartelle `hooks/`, `.claude/hooks/` e `.claude/`, e per una regola
  dichiarata cifrata, che sul disco porta l'intestazione di git-crypt; dentro un repo annidato la
  forma resta quella del disco, perché l'indice che lo strumento legge è quello del tuo repo. Il
  rovescio: un file regolare
  nell'indice che sul disco hai sostituito con un link non esce più «symlink, non una copia», perché
  un clone riceve il file; il contenuto si confronta comunque sul disco, attraverso il link, e se
  una riga lo giudica dice che la forma giusta è quella dell'indice, da rimettere sul disco. Se il
  contenuto è uguale non esce nessuna riga. Una `hooks/` che nell'indice è una cartella e sul disco
  un link a un file esce con una `Nota` che conta: un clone riceve la cartella, ma qui gli hook non
  si possono confrontare; e lo stesso se nell'indice `hooks` è un file e sul disco una cartella.
  **Dal 2026-11-21 il rovescio non vale più per le cartelle `hooks/`, `.claude/` e
  `.claude/hooks/` (queste due dove il template spedisce hook di Claude Code), né per un link
  `hooks` sul disco dove l'indice porta un file `hooks`: il prossimo `git add -A` cambierebbe che
  cosa ricevono i clone, ed escono `DIVERGE`; vedi la voce del centocinquantaduesimo giro.** Per
  un file spedito (un hook, una regola) restava com'era: **dal centocinquantatreesimo giro non più,
  esce `DIVERGE <file>: sul disco e' un symlink`; vedi quella voce.** Su un
  clone con `core.symlinks` spento un link dell'indice è un file sul
  disco per costruzione, e la riga non propone di metterlo in staging.
- **Di due cartelle da cui la strada di un file risale con `..`**, la prima sotto un repo annidato
  che non risponde e la seconda certamente vuota, si diceva la prima, con la `Nota` sul repo
  (uscita 3); adesso esce il `MANCA` sulla seconda (uscita 1).
- **La frase sulla forma diversa fra indice e disco** con due o più pezzi diceva «sono diversa»:
  adesso «sono diverse», e nomina anche il caso di una cartella.

## 2026-11-04 (centoquarantanovesimo giro: come `template-check` giudica la strada di un file spedito: la forma dall'indice, una catena di link, un link assoluto, una cartella col nome di un profilo)
### Che cosa risponde `template-check` sulla strada di un file spedito, e sul profilo

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo
che ieri usciva 0 può uscire 1, per uno dei primi tre casi qui sotto o per una cartella al posto
del profilo; uno che usciva 0 può uscire 3, se un link in mezzo a una catena sta in un repo
annidato che non risponde; uno che usciva 1 per un link sul disco che non hai ancora messo in
staging può uscire 0; uno che usciva 3 per una radice che non si elenca, col profilo rinominato,
versionato e sul disco, esce 0.

- **Un file che nell'indice di git ha un'altra forma che sul disco**, un link nell'indice e un file
  regolare sul disco o il contrario, per un cambio non ancora messo in staging con `git add`, si
  giudica per come sta nell'indice, perché è quello che il prossimo commit consegna a un clone. Un
  link nell'indice verso un file che git non versiona esce `MANCA`, anche se sul disco al suo posto
  c'è il file, o un link a un altro bersaglio, e la riga dice che indice e disco sono diversi: se è
  giusto il disco, il rimedio è metterlo in staging, se è giusto l'indice rimettere il disco
  com'era. Lo dice ogni riga che giudica la strada di un
  file, anche quella su un link non versionato o su un link che punta a questa macchina. Un file regolare nell'indice, che sul disco hai
  sostituito con un link, non esce più `MANCA` per il bersaglio del link, e lo stesso una cartella i
  cui file sono nell'indice e che sul disco hai sostituito con un link. Vale per ciò che versiona il
  tuo repo: un file dentro un repo annidato si giudica per come sta sul disco.
- **Una catena di link** sulla strada di un file spedito si segue un passo alla volta: un link in
  mezzo che git non versiona esce `MANCA <link>: e' un link sulla strada di ...`, una riga sola per
  tutti i file che ci passano, perché su un clone quel link non c'è e i file non arrivano. Prima si
  guardavano solo il primo link e il file a cui la catena arriva, e l'uscita era 0. Un link in mezzo
  che sta in un repo annidato lo consegna quel repo, e se il repo non risponde esce la `Nota` che lo
  dice, che conta. Una strada che
  segue più di 40 link, un ciclo o una catena troppo lunga, esce `MANCA` anche lei, dopo un link
  della strada che git non versiona, se c'è. E una strada che entra in una cartella del tuo repo
  sotto cui git non versiona niente e ne risale con `..`, per esempio un link scritto passando per
  una cartella vuota, esce `MANCA <cartella>/`: su un clone quella cartella non c'è, e il link è
  rotto. Se la cartella sta in un repo annidato, decide quel repo, e se non risponde esce la sua
  `Nota`.
- **Un link con un percorso assoluto** sulla strada di un file spedito, il cui bersaglio sta dentro
  il tuo repo, esce `MANCA <link>: e' un link con un percorso assoluto`, col rimedio di renderlo
  relativo: su un clone in un'altra cartella punta alla cartella della macchina di chi l'ha creato,
  anche quando da lì la strada prosegue fuori. La skill che sta dietro un link del genere non
  riceve il rimedio di toglierla come avanzo.
  Lo stesso un link relativo che per arrivare al bersaglio esce dalla cartella del tuo repo e ci
  rientra per nome (`../<nome della cartella>/...`). Un link verso fuori dal tuo repo resta com'è,
  perché è il modo in cui un function repo può collegare una skill dell'umbrella, e lì decide il
  repo in cui il bersaglio vive. Se sulla stessa strada c'è anche un file che git non versiona, la
  riga su quello viene prima.
- **Una cartella col nome di un profilo** (`acme-profile.md/`) non conta più come profilo
  rinominato: senza nessun file di profilo esce `MANCA company-profile.md`, come senza la cartella.
  E una cartella col nome del profilo del template (`company-profile.md/`), che prima dava solo la
  `Nota` di lettura con uscita 3, esce `MANCA company-profile.md (c'e' ma e' una cartella, non un
  profilo)`.
  E con la radice del tuo repo che si attraversa e non si elenca, un profilo rinominato che git
  versiona, e che c'è sul disco, si trova lo stesso, e la `Nota` che diceva che il profilo non era stato cercato non
  esce più: resta per un profilo rinominato che git non versiona, che con la radice chiusa lo
  strumento non vede.

## 2026-11-04 (centoquarantottesimo giro: `template-check` sulla skill e sul profilo rinominati che git non versiona, su un appunto nella cartella del template e sulla causa di uno `SKILL.md` che non si legge)
### Che cosa risponde `template-check` sulla skill e sul profilo che git non versiona, su un appunto nella cartella del template, e su uno `SKILL.md` che non si legge

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde. Un repo
che ieri usciva 0 può uscire 1, se una sua skill o il suo profilo ci sono sul disco e git non li
versiona, o 3, se stanno in un repo annidato che non risponde e che potrebbe versionarli; uno che
usciva 1 per un file, o per un blocco del kit, che il kit non spedisce esce 0.

- **Una skill che git non versiona**, in tutto o in parte, esce `MANCA <file>: c'e' sul disco, ma git
  non versiona il file`, con il nome della skill: Claude Code la carica sul tuo clone, e a un clone
  nuovo non arriva, o non arriva intera. Vale per ogni markdown di ogni skill sotto `.claude/skills/`,
  le stesse in cui lo strumento cerca i blocchi del kit, qualunque nome abbia la cartella: la skill
  del template rinominata all'istanziazione, e anche una skill tua che il template non spedisce. Il
  rimedio è aggiungere il file e committarlo, con `git add -f` se un `.gitignore` lo esclude; se la
  skill è un avanzo, per esempio la cartella col nome del template rimasta accanto a quella
  rinominata, toglila. Un link non versionato sulla strada di una skill esce una riga sola, sul link,
  anche quando è un secondo nome di una skill che c'è già, o un secondo link allo stesso bersaglio; e
  lo stesso file non versionato raggiunto anche da un link esce una riga sola. Il rimedio di
  togliere la skill compare solo se il suo `SKILL.md` non arriva e un'altra skill sì: per un file che
  manca da una skill che arriva si aggiunge il file, e l'unica skill non si toglie. Non si guardano gli altri file di una skill, uno
  script per esempio, né ciò che sta fuori dal tuo repo dietro un link: quello lo consegna il repo in
  cui vive. Una skill che sta in un repo annidato dentro il tuo la consegna quel repo, come per ogni
  altro file: vale per chi clona anche i repo annidati al loro path, e un clone del solo tuo repo
  quella skill non la riceve. Lo strumento legge dal disco la forma di un file: uno che nell'indice
  è un link e sul disco hai sostituito con un file regolare senza `git add`, o il contrario, lo
  giudica per come sta sul disco, e questo vale per ogni file che il template spedisce. Fuori da quel
  caso, da questo giro l'indicazione del giro precedente, controllare a mano skill e profilo con
  `git ls-files`, non serve più.
- **Il profilo che git non versiona**, col nome del template o con un altro (`<x>-profile.md` nella
  radice), esce `MANCA` allo stesso modo, ma solo se nessun profilo della radice arriva ai clone: un
  avanzo ignorato accanto a quello versionato non è una divergenza. Arriva anche un profilo che è
  nell'indice di git e che hai tolto dal disco senza `git rm`: è nel commit che un clone riceve; se
  nell'indice è un link, arriva solo se il file a cui punta è versionato anche lui. Un
  profilo versionato lo strumento lo trova nell'indice anche se la radice del tuo repo non si elenca;
  uno rinominato che git non versiona, in una radice che non si elenca, non lo vede, e se manca anche
  quello col nome del template esce la `Nota` che dice che il profilo non è stato cercato.
- **Un file che il kit non versiona nella cartella di un template**, per esempio un appunto lasciato
  da chi mantiene il kit nel suo clone, non esce più `MANCA` sulla tua istanza, e un blocco del kit
  dentro un appunto del genere sotto le skill del template non esce più `MANCA BLOCCO`: il kit non li
  spedisce.
  Su una copia del kit senza `.git`, dove git non può rispondere, l'elenco resta quello del disco.
- **Un markdown di una skill che non si legge**, per esempio uno `SKILL.md` coi permessi a 000, ha la
  `Nota` della ricerca dei blocchi del kit con la causa vera (`PermissionError`, `UnicodeDecodeError`).
  Prima diceva «non decodifica come UTF-8 (o non si apre)», due cause di cui una assente. Le `Nota`
  restano due, e la cifra dei controlli non eseguiti resta 1.

## 2026-11-04 (centoquarantasettesimo giro: `template-check` su un file spedito che git non versiona, e su due `Nota` che non dicevano la causa giusta)
### Che cosa risponde `template-check` su un file spedito che git non versiona, e su due `Nota` che non dicevano la causa giusta

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde su tre
casi. Un repo che ieri usciva 0 può uscire 1, se un file che il template spedisce c'è sul disco e
git non lo versiona, o 3, se un repo annidato che potrebbe versionarlo non risponde; uno che usciva 3
per una sola causa con due `Nota`, o con una `Nota` che non la nominava, esce ancora 3, con una
`Nota` sola che la dice.

- **Un file che il template spedisce, al suo path, sul disco ma non versionato**, perché un
  `.gitignore` lo esclude o perché non è mai stato aggiunto, esce `MANCA <file>: c'e' sul disco, ma
  git non versiona il file`, uscita 1. Prima il confronto col template guardava il file che c'è
  qui, e usciva 0: su un clone nuovo quella regola, o quel documento, non c'era. Vale anche dietro
  un link: una `.claude/rules` versionata come link a una cartella che git ignora esce `MANCA` per
  ogni regola, nominando il file a cui il link arriva; un link che git non versiona esce una riga
  sola, sul link, con l'elenco dei file spediti che ci passano. **Dal centocinquantatreesimo giro
  una `.claude/rules` collegata esce invece `DIVERGE .claude/rules/`: versionata come link, i `MANCA`
  sulle regole dietro di lei non escono più; non versionata, con l'indice che la cartella non la porta,
  la riga sostituisce il `MANCA` sul link; sul solo disco al posto della cartella dell'indice, i `MANCA`
  dietro di lei non escono nemmeno, perché git rifiuta `git add` attraverso il link; la regola sui file dietro un link resta per le cartelle in cui
  un link è ammesso: vedi quella voce.** Un file aggiunto e non ancora committato è versionato. Il rimedio è aggiungerlo e committarlo: se un `.gitignore` lo esclude,
  togli da lì la riga che lo esclude, oppure aggiungilo con `git add -f`.
- **Chi versiona il file** è il primo repo sopra di lui che lo traccia, fino al tuo: un function
  repo annidato nell'umbrella, o un sottomodulo, lo consegnano loro, e lì non esce niente. Vale per
  chi clona l'istanza e poi i repo annidati al loro path, come prescrive la procedura
  dell'umbrella: un clone della sola istanza non riceve ciò che sta in un repo annidato. Un repo
  fuori dal tuo che lo contiene non lo consegna a chi clona il tuo, quindi non conta. Se il tuo repo
  non versiona il file e un repo annidato che sta sulla strada non risponde, esce una `Nota` per
  quel repo, che conta, con l'elenco dei file spediti che ci passano: può essere lui a versionarli. Non conta un pezzo della
  strada che sta fuori dal tuo repo, dietro un link: lo consegna il repo in cui vive.
- **Che cosa resta fuori**: la skill e il profilo, che all'istanziazione si possono rinominare,
  col nome del template o col tuo; i file la cui assenza non conta (le liste `.refs-*` e la
  variante del `.gitattributes` per l'overlay cifrato); e un link che un'altra riga rifiuta già
  come «symlink, non una copia», sotto `.claude/hooks/`, sotto `.claude/rules/` o per `.claude/`
  intera, dove il rimedio è ricopiare il file e non committare il link. Per la skill e il profilo
  controlla a mano con `git ls-files`. Resta fuori anche un link che punta a un altro link: lo
  strumento guarda il primo link e il file a cui la catena arriva, non i link in mezzo. In una
  cartella che non sta in nessun repo git, o dove git non risponde, la `Nota` che dice che i
  segnaposto non sono stati cercati dice anche che questo controllo non è stato fatto; in una
  cartella che è una sottocartella di un altro repo il controllo gira, e chiede a quel repo.
- **Una skill collegata fuori dal repo con lo `SKILL.md` che è un link a un file che non si
  raggiunge**, accanto a un'altra skill che si legge, esce con una `Nota` sola, quella che nomina
  lo `SKILL.md`, e la quarta cifra del riepilogo conta 1. Prima usciva anche una seconda `Nota` sul
  link della skill, con la stessa causa, e la cifra contava 2. Se sotto quel link un altro file non
  si legge, la seconda `Nota` resta, perché è un'altra causa, e adesso dice la causa di quel file.
- **Un markdown che non si apre o non decodifica**, per esempio un `company-profile.md` coi
  permessi a 000, esce con una `Nota` che dice che non si legge e perché (`PermissionError`,
  `UnicodeDecodeError`), e sotto le skill dice anche che un blocco del kit che manca dalle skill
  lette può stare lì. Prima usciva la `Nota` che elencava tre cause possibili, fra cui i marcatori
  sbilanciati, senza nominare quella vera. Quella `Nota` resta per i marcatori sbilanciati e per un
  fence mai chiuso che ne contiene, e non dice più «non si legge». L'uscita resta 3.

## 2026-11-04 (centoquarantaseiesimo giro: `template-check` su `.claude/` collegata, su un file che git non traccia e su uno `SKILL.md` chiuso accanto ad altre skill)
### Che cosa risponde `template-check` su `.claude/` collegata, su un file che git non traccia e su uno `SKILL.md` chiuso accanto ad altre skill

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde su tre
casi. Un repo che ieri usciva 0 può uscire 1 se `.claude/` è un link, o se una regola con
l'intestazione di git-crypt git non la traccia; uno che usciva 3 su `.claude/` collegata a un
bersaglio chiuso esce 1; un altro markdown con l'intestazione che git non traccia può uscire 3, o 1
se dopo l'intestazione il testo si legge e gli mancano i blocchi del kit; uno che usciva
1 su una regola cifrata da un repo fuori dal tuo, sotto una cartella in cui è nato un altro `.git`,
esce 0; uno che usciva 3 su uno `SKILL.md` collegato a un file chiuso esce ancora 3, con una `Nota`
che dice perché.

- **`.claude/` intera che è un link**, a una cartella fuori dal repo o dentro, o a un bersaglio che
  non si raggiunge, esce `DIVERGE .claude/: e' un symlink, non una copia`, come `.claude/hooks/` dal
  giro precedente. Vale dove il template spedisce hook di Claude Code, cioè per l'umbrella e il
  function repo: il `.claude/settings.json` li registra per path, con `onFailure: block`, e su un
  clone dove il link risolve altrove ogni scrittura si ferma. Prima gli hook si confrontavano
  attraverso il link, e con i file giusti dall'altra parte l'uscita era 0. Il rimedio è una
  cartella `.claude/` vera, con i file del kit copiati e committati. Nel tier personale, che sotto
  `.claude/` spedisce solo skill, la risposta resta quella di prima (**dal centocinquantatreesimo giro
  salvo per un link sul solo disco al posto della cartella dell'indice, che esce `DIVERGE`: vedi
  quella voce**).
- **Un file con l'intestazione di git-crypt che git non traccia**, cioè che non sta nell'indice
  perché è ignorato o perché non è mai stato aggiunto, non si dice più cifrato: nessun clone lo
  riceve, quindi nessun clone con la chiave lo controllerà. Vale dietro una cartella collegata e
  senza. Prima usciva la `Nota` «li confronta lo strumento lanciato su un clone che ha la chiave»,
  con uscita 0; adesso lo strumento lo tratta come un file con l'intestazione che nessuna regola
  dichiara. Per una regola esce `DIVERGE`, uscita 1; un altro markdown si legge come testo, e se non
  decodifica esce la `Nota` che non si legge, uscita 3. Un file dentro il tuo repo ma in un **repo
  annidato**, che il tuo repo non traccia, si chiede al repo annidato, che è quello che lo filtra:
  un attributo scritto nel tuo repo su quel path non decide niente, e se lo dichiara cifrato il tuo
  repo e non quello annidato, una regola che ieri usciva 0 oggi esce 1. Se il repo annidato non
  risponde esce la `Nota` che non si sa, uscita 3, anche se il tuo repo traccia il file: non si sa
  quale dei due lo filtri, e ieri lo decideva il tuo, con uscita 0. Lo stesso
  vale fuori dal tuo repo: decide il primo repo sopra il file che lo traccia, e un `.git` nato dopo
  in una sua cartella non gli toglie il file.
- **Uno `SKILL.md` che è un link a un file che non si raggiunge**, quando un'altra skill si legge,
  esce con una `Nota` che nomina quel file e la causa, e dice che un blocco del kit che manca
  dalle skill lette può stare lì, per cui non esce `MANCA BLOCCO`. Prima la `Nota` elencava tre
  cause possibili, di cui due assenti. La stessa `Nota` con la causa vale per ogni markdown che
  è un link a un file che non si raggiunge, per esempio un `company-profile.md` collegato a una
  cartella chiusa; fuori dalle skill senza la frase sui blocchi del kit. Lo stesso quando è la cartella della skill a essere un link
  e il suo `SKILL.md` un link a un file che non si raggiunge: prima la `Nota` dava la colpa alla
  cartella, che si raggiunge. L'uscita resta 3.

## 2026-11-04 (centoquarantacinquesimo giro: `template-check` sulla cartella degli hook di Claude Code collegata, su un file cifrato fuori dal repo, su uno `SKILL.md` collegato e chiuso e su un link fra le skill che non è una skill)
### Che cosa risponde `template-check` sulla cartella degli hook di Claude Code collegata, su un file cifrato dietro una cartella collegata fuori dal repo, su uno `SKILL.md` collegato a un file chiuso e su un link fra le skill senza `SKILL.md`

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde su quattro
casi. Un repo che ieri usciva 0 può uscire 1 se `.claude/hooks/` è un link, o se una regola dietro
una cartella collegata fuori dal repo si diceva cifrata per un attributo scritto nel tuo repo; uno
che usciva 3 su `.claude/hooks/` collegata a un bersaglio chiuso esce 1; uno che usciva 1 su quella
stessa regola, cifrata dal repo che la contiene, esce 0, e se quel repo non risponde esce 3; uno che
usciva 3 per sempre su un link fra le skill a una cartella del repo senza `SKILL.md` esce 0.

- **`.claude/hooks/` che è un link**, a una cartella fuori dal repo o dentro, o a un bersaglio che
  non si raggiunge, esce `DIVERGE .claude/hooks/: e' un symlink, non una copia`, come già un singolo file
  lì dentro che è un link e come `hooks/` dal giro precedente. Il `.claude/settings.json` registra
  gli hook per path, con `onFailure: block`: su un clone dove il link risolve altrove lo script non
  parte, e ogni scrittura si ferma; un link dentro il repo i file li porta, ma non è la forma che la
  guida prescrive. Prima, con i file giusti dall'altra parte, l'uscita era 0. Il
  rimedio è una cartella `.claude/hooks/` vera, con i file del kit copiati e committati. Un link
  rotto resta un'assenza, e ogni hook esce `MANCA`. **Dal 2026-11-21 solo se l'indice non porta
  quel link: uno committato, o uno sul solo disco al posto della cartella dell'indice, esce anche
  `DIVERGE`; vedi la voce del centocinquantaduesimo giro.**
- **Un file con l'intestazione di git-crypt dietro una cartella collegata fuori dal repo**, per
  esempio una `.claude/rules` che è un link a una cartella di un altro repo, si dice cifrato solo
  se lo dichiara cifrato il repo che lo contiene davvero, il primo sopra di lui. Prima decideva un
  attributo scritto nel tuo repo sul path che passa per il link, che non cifra niente, e usciva la
  `Nota` «li confronta lo strumento lanciato su un clone che ha la chiave», con uscita 0. Se nessun
  repo lo contiene non lo decifrerà nessuno, e lo strumento lo tratta come ogni file che non si
  legge: per una regola, `DIVERGE`. Se il repo che lo contiene non risponde, esce la `Nota` che non
  si sa, che conta. **Dal centocinquantatreesimo giro la `.claude/rules` collegata esce anche
  `DIVERGE .claude/rules/`: vedi quella voce.** Un markdown cifrato in una skill collegata da un altro repo, per esempio la
  skill dell'umbrella in un function repo, dà una `Nota` che non conta, come ogni markdown cifrato
  su un clone senza la chiave: prima la `Nota` sul link contava, e un clone senza la chiave
  dell'altro repo usciva 3 per sempre.
- **Uno `SKILL.md` che è un link a un file che non si raggiunge**, per esempio in una cartella
  chiusa, quando nessun'altra skill si legge esce con una `Nota` che nomina quel file e la causa.
  Prima la `Nota` diceva che `.claude/skills` non si apriva, che si apre, e ne usciva una seconda
  più vaga sullo stesso file: adesso una sola, che conta. L'uscita resta 3. Se un'altra skill si
  legge, la risposta resta quella di prima.
- **Un link al primo livello di `.claude/skills/` a una cartella senza `SKILL.md`**, nel repo o
  fuori, non dice più niente: non è una skill, e Claude Code non la carica. Prima un link a una
  cartella del repo fuori dalle skill dava la `Nota` «lì non li cerca nessuno», che conta, e il repo
  usciva 3 per sempre, mentre la stessa cartella messa dentro le skill usciva 0. Con uno `SKILL.md`
  è una skill, e la `Nota` resta com'era.

## 2026-11-04 (centoquarantaquattresimo giro: quattro casi in cui `template-check` usciva pulito, o divergente, a torto)
### Che cosa risponde `template-check` su una cartella fra le skill, sul `settings.json` del kit, sulla cartella degli hook collegata e su una regola cifrata dietro un link

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde su quattro
casi. Un repo che ieri usciva 0 può uscire 1 se fra le skill tiene una cartella che non è una skill,
o se `hooks/` è un link (che usciva 3 se il bersaglio non si raggiungeva); 2 se il `settings.json`
della copia del kit che lanci è malformato. Un repo che usciva 1 su un `RESIDUO` fuori da una
skill, o su una regola cifrata dietro un link, può uscire 0, e lo stesso uno che usciva 3 su una
cartella chiusa dentro una cartella che non è una skill; e uno che usciva 0 può uscire 1 se
dichiara cifrata la regola sul path che passa per il link invece che su quello reale.

- **Una cartella sotto `.claude/skills/` senza `SKILL.md`**, per esempio un archivio di appunti, o
  un file al primo livello di `.claude/skills/`, non si legge più come una skill: Claude Code non li
  carica. Prima una copia dei blocchi del kit lì dentro nascondeva i blocchi tolti dalla skill vera,
  con uscita 0; adesso esce `MANCA BLOCCO`. Per la stessa ragione un blocco che nessuna skill del
  template porta, lì, non esce più `RESIDUO`, né una cartella chiusa lì dentro la `Nota` che contava
  perché non si apriva. Una skill vera che sta dentro una di quelle cartelle
  e che le skill raggiungono con un link si legge come prima, perché Claude Code la carica.
  **Un `SKILL.md` che è una cartella** non fa una skill: se nel tuo repo non c'è nessun'altra
  skill esce `MANCA` con la nota che c'è ma non è un file regolare, dove prima usciva 0; se un'altra
  skill c'è, lo strumento non sa quale delle tue sia la skill di blocco rinominata, e se ne accorge
  solo dai blocchi del kit che mancano (`MANCA BLOCCO`).
- **Il `.claude/settings.json` del template, nella copia del kit che hai lanciato,** con una voce
  di hook il cui `type` manca o non è uno di quelli che Claude Code conosce (`command`, `http`,
  `mcp_tool`, `prompt`, `agent`), una voce `command` senza un `command` stringa, un `matcher` che
  non è una stringa o un `onFailure` che non vale `continue` né `block`, esce 2. Prima la voce non
  si confrontava e l'uscita era 0, un `matcher` lista o un `onFailure` scritto male uscivano
  `DIVERGE` sul tuo repo, e un valore di un altro tipo faceva uscire lo strumento con un errore Python e codice 1. Una voce `prompt` o
  `http` senza `command` resta valida.
- **`hooks/` che è un link**, nel repo o fuori, a una cartella, a un file o a un bersaglio che non
  si raggiunge, esce `DIVERGE hooks/: e' un symlink, non una copia`, come già un singolo file di
  `hooks/` che è un link: a chi clona un link fuori dal repo porta il solo path. Prima, con i file
  giusti dall'altra parte, l'uscita era 0; con un file, 0 con la riga «nessuna cartella hooks/»; con
  un bersaglio chiuso, 3. Il rimedio è una cartella `hooks/` vera, con i file del kit copiati e
  committati. Un link rotto resta un'assenza, come una cartella che non c'è. **Dal 2026-11-21 solo
  se l'indice non porta quel link: uno committato, o uno sul solo disco al posto della cartella
  dell'indice, esce `DIVERGE`; vedi la voce del centocinquantaduesimo giro.**
- **Una regola cifrata con git-crypt dietro una `.claude/rules` collegata**, dichiarata cifrata
  sul suo path reale, su un clone senza la chiave, non esce più `DIVERGE ... ricopiala dal
  template`, che mandava a sovrascrivere il file cifrato con il testo in chiaro: esce la `Nota` sul
  file cifrato, come quando la cartella non è un link. Conta il path reale perché è il solo che git
  filtra: una regola dichiarata cifrata soltanto sul path che passa per il link non la cifra
  nessuno, e adesso lo strumento la tratta come ogni file con l'intestazione di git-crypt che
  nessuna regola dichiara cifrato: una regola che non si legge, `DIVERGE`. Se quel file doveva
  essere cifrato, l'attributo va dichiarato sul path reale. **Dal centocinquantatreesimo giro la
  cartella collegata esce anche `DIVERGE .claude/rules/`, col rimedio di rimetterla come cartella e non
  di ricopiare le regole: vedi quella voce.**

## 2026-11-03 (centoquarantaduesimo giro: `template-check` sui link versionati, sul `settings.json` del kit e su git che non risponde)
### Che cosa risponde `template-check` su un link versionato, sul `settings.json` del kit e su git che non risponde

**ISTANZE (manuale)**: non c'è niente da ricopiare, cambia che cosa lo strumento risponde su sei
casi. Un repo che ieri usciva 0 può uscire 1 se una skill è un link a una cartella che non è una
skill, un blocco del kit manca dalle tue skill e una sua copia sta in quella cartella; 3 se git non
risponde sul tuo clone, se la cartella su cui lanci lo strumento non è un repo git, o se `hooks/` è
un link a una cartella che non si raggiunge; 2 se il `settings.json` della copia del kit che lanci è
malformato.

- **Un file spedito che nel tuo repo è un link a un bersaglio che c'è ma non si raggiunge**, per
  esempio dietro una cartella chiusa, non esce più `MANCA`, che mandava a ricopiare un file che c'è.
  Un hook in `hooks/` o in `.claude/hooks/` e una regola sotto `.claude/rules/` escono `DIVERGE ...
  e' un symlink, non una copia`, come quando il bersaglio si raggiunge; il `.claude/settings.json`
  esce `DIVERGE` con la causa; un markdown o un dotfile che lo strumento apre escono 3, con una
  `Nota` che conta per ogni controllo che non si è fatto (un documento derivato ne ha due, perché
  anche la sua versione non è stata confrontata). Un `.refs-*` non lo apre nessun controllo, e non
  dice niente. Se il link è la cartella `hooks/` intera, prima usciva 0 con la `Nota` «nessuna
  cartella hooks/», che non conta, e adesso esce 3 con una `Nota` che conta. **Dal
  centoquarantaquattresimo giro un link che l'indice porta, o che git non versiona, esce 1 col
  `DIVERGE hooks/` accanto alla `Nota`; dal 2026-11-21 anche un link sul solo disco al posto della
  cartella che l'indice porta, che fino ad allora usciva 3: vedi la voce del centocinquantaduesimo
  giro.** Un link rotto, o a un
  nome troppo lungo, resta un'assenza ed esce `MANCA` come prima, e per un markdown a path fisso,
  come `CLAUDE.md`, senza più la `Nota` contata che accanto al `MANCA` diceva che non si leggeva.
- **Un markdown sotto `.claude/skills/` che è un link rotto o che punta a se stesso** non fa più
  uscire 3 a ogni giro con una `Nota` che diceva che non si leggeva: è un'assenza, e se il resto è
  allineato l'uscita è 0.
- **Il `.claude/settings.json` del template, nella copia del kit che hai lanciato,** con un evento
  che non è una lista, un suo gruppo che non è un oggetto con una lista `hooks`, o una voce che non è
  un oggetto, esce 2 invece di 0: prima le voci di quell'evento non si confrontavano, e niente lo
  diceva. Esce 2 anche se il tuo repo il `settings.json` non ce l'ha, dove prima usciva 1 col solo
  `MANCA`, e lo stesso vale per un `settings.json` del kit che non si legge. Lo stesso caso nel tuo
  `.claude/settings.json` resta un `DIVERGE` sulla voce del kit che manca: Claude Code scarta quella
  voce e tiene il resto del file.
- **Con git che non risponde sul tuo clone**, per esempio perché il suo proprietario è un altro
  utente, la ricerca dei segnaposto rimasti non esce più `0 placeholder` come se non ce ne fossero:
  esce 3 con una `Nota` che dice che non sono stati cercati. Sotto una radice che non si attraversa
  quella `Nota` non esce, perché lo dice già la `Nota` sulla radice.
- **Un file con l'intestazione di git-crypt, su un clone dove git non risponde,** non si legge più
  come testo, perché non si sa se il repo lo dichiari cifrato. Una regola sotto `.claude/rules/` non
  esce più `DIVERGE ... ricopiala dal template`, che mandava a sovrascrivere un file cifrato con il
  testo in chiaro; un markdown non esce più `MANCA BLOCCO` cercato nel testo cifrato. Esce 3, con una
  `Nota` che dice che non si sa se sia cifrato e che cosa non è stato confrontato.
- **Una skill che è un link**: i blocchi del kit si cercano attraverso il link solo se il bersaglio
  ha un `SKILL.md`, cioè se Claude Code la carica come skill, o se non si sa perché il bersaglio non
  si raggiunge. Un link a una cartella senza `SKILL.md`, o a una che contiene `.claude/skills/` (la
  radice del repo, `.claude`, la radice del filesystem), lo strumento non lo segue: prima faceva
  leggere come skill ogni markdown di quella cartella, e un blocco tolto da una skill risultava
  presente perché ne stava una copia altrove, con uscita 0 se la cartella era fuori dal repo; verso
  la radice del filesystem lo strumento non finiva più. Adesso esce `MANCA BLOCCO`. Dentro una skill
  un link si segue come prima, perché è materiale della skill, salvo verso una cartella che contiene
  `.claude/skills/`, anche quando `.claude` o `.claude/skills` sono a loro volta un link fuori dal
  tuo repo.

## 2026-11-03 (centoquarantunesimo giro: `template-check` smette di leggere «non ci arrivo» come «non c'è» dove era rimasto)
### Che cosa risponde `template-check` su una skill che non legge, uno slot che non vede e il `settings.json` del kit

**ISTANZE.** Rigenera `clone-update.md` (versione **2026-11-03.2**), e riporta a mano nella skill di
blocco dell'umbrella, nel paragrafo che comincia con «`template-check` si legge sull'exit code», le
parole «che si legge» dopo «una skill che è un link a una cartella fuori dal repo». La skill è la
copia che hai rinominato in `<org>-block`, o la skill tua che ne fa le veci; quel paragrafo sta fuori
dai blocchi del kit e la skill non porta un footer di versione, quindi `template-check` non te lo
segnala. Il resto non chiede niente da ricopiare: casi che uscivano 1, o con una traceback, escono
adesso 0 o 3; casi che uscivano 0 senza aver guardato escono 3; uno può far uscire 2 un repo che ieri
usciva 1, e solo se la copia del kit che lanci è rotta.

- **Una skill che è un link a una cartella fuori da `.claude/skills/`**, nel repo o fuori, si legge attraverso
  il link quando si cercano i blocchi del kit, perché è quella che Claude Code carica: una skill di
  blocco condivisa con un link non dà più `MANCA BLOCCO` sui blocchi che porta. I blocchi residui
  lì dentro continuano a non cercarsi, e la `Nota` sul link lo dice; quella su un link fuori dal
  repo che si legge continua a non contare. Un link il cui bersaglio non si raggiunge o non si
  elenca, o sotto cui una parte non si legge, conta invece: prima, accanto a un'altra skill che si
  leggeva, usciva 0 o un `MANCA BLOCCO` senza nessuna `Nota`, e adesso esce 3.
- **Una skill che la ricerca dei blocchi del kit non riesce a leggere per intero** non dà più
  `MANCA BLOCCO` sui blocchi che porta. I casi sono una cartella sotto `.claude/skills/` che si
  attraversa ma non si elenca, un file che non si apre, un markdown cifrato con git-crypt su un
  clone senza la chiave, e un link come quelli del punto sopra. Il blocco può stare in ciò che non si è letto, e lo dice la
  `Nota` su quella causa: l'uscita è 3, salvo per il markdown cifrato, la cui `Nota` non conta,
  dove è 0 e il controllo lo fa un clone che ha la chiave. Vale per tutte le skill insieme: se una
  sola non si legge, nessun blocco delle skill esce `MANCA BLOCCO`, anche uno che manca davvero da
  una skill che si legge, perché lo strumento non sa in quale file sarebbe dovuto stare. Un link
  rotto o che punta a se stesso non è fra questi casi: lì non c'è niente da leggere, e un blocco che
  manca esce `MANCA BLOCCO` come prima.
- **Lo slot `pre-commit` che git usa**, in `.git/hooks/` o nella cartella che `core.hooksPath`
  nomina fuori dal tuo repo, quando `hooks/pre-commit` non c'è o non invoca i controlli del kit: se
  la strada fino a lì non si attraversa, o lo slot c'è ma non si apre, non esce più `MANCA
  hooks/pre-commit` né `DIVERGE hooks/pre-commit: non invoca`: esce 3, con una `Nota` che conta e
  nomina lo slot, senza il path quando sta fuori dal tuo repo. Se git non risponde su quel clone,
  per esempio perché il suo proprietario è un altro utente o perché `.git` è chiusa, lo strumento
  non sa dove git cerchi gli hook, e lo dice con una `Nota` che conta invece di indovinare. Se uno slot invoca i controlli del kit, lo
  strumento esce 0 come prima e non guarda quello che non vede. Una cartella al posto dello slot
  resta `DIVERGE`, perché git non la esegue.
- **La radice del tuo repo che si attraversa ma non si elenca**, con il profilo rinominato (per
  esempio `community-profile.md`), non va più in traceback stampando il path del tuo clone: esce 3
  con una `Nota` che dice che il profilo non è stato cercato.
- **La cartella `hooks/` della copia del kit che hai lanciato, se non si attraversa**, dà una
  `Nota` sola sulla cartella invece di una per hook che diceva che il file non c'era. L'uscita resta
  3, e il conteggio dei controlli non eseguiti scende a 1. Come ogni `Nota` che nomina la copia del
  kit, si segnala al kit.
- **Il `.claude/settings.json` del template che non si legge, nella copia del kit che hai
  lanciato,** esce 2, che è il codice di un template rotto, invece di 1, che è quello delle
  divergenze del tuo repo. Lo stesso se la sua chiave `hooks` non è un oggetto, che prima finiva in
  una traceback. Il messaggio nomina il file relativo alla copia del kit e la causa senza
  il path assoluto. Anche il `DIVERGE` sul tuo `.claude/settings.json` che non si legge porta adesso
  la causa senza il path del tuo clone.

## 2026-11-03 (centoquarantesimo giro: due testi dell'umbrella dicono quali `Nota` di `template-check` contano)
### Quali `Nota` spiegano un'uscita 3

**ISTANZE.** Rigenera `clone-update.md` (versione **2026-11-03.1**), e riporta a mano nella skill di
blocco dell'umbrella le due frasi nuove del passo 1 «Prima di committare» di
`.claude/skills/org-block/SKILL.md`, nel paragrafo che comincia con «`template-check` si legge
sull'exit code»: quella che dice che cosa conta `N controlli non eseguiti` e quella che nomina le
tre `Nota` che restano fuori, dove «un file cifrato» diventa «un markdown cifrato». La skill è la
copia di quel file che hai rinominato in `<org>-block`, oppure, se all'istanziazione hai tenuto una
skill tua per lo stesso scopo, quella. Il paragrafo sta fuori dai blocchi del kit e la skill non
porta un footer di versione, quindi `template-check` non te lo segnala. Lo strumento risponde come
prima.

Il passo 9 di `clone-update.md` e la skill mandavano, per capire un'uscita 3, alle `Nota` che dicono
di non aver confrontato o cercato qualcosa. Due `Nota` che contano non lo dicono: quella sugli hook
del kit di cui lo strumento non sa l'elenco e quella sul `CHANGELOG.md` del kit che manca o non si
legge dicono che il controllo non è stato eseguito. Chi cercava la causa con quel criterio saltava
proprio quelle. Adesso i due testi mandano alle `Nota` sopra il riepilogo che dicono di non aver
confrontato, cercato o eseguito qualcosa, e nominano le tre che restano fuori: una cartella `hooks/`
assente, una skill che è un link a una cartella fuori dal repo e un markdown cifrato su un clone
senza la chiave.

La skill, e la voce del centotrentaseiesimo giro qui sotto, dicevano «un file cifrato». Lo
strumento esenta solo i markdown: un dotfile cifrato, per esempio un `.gitignore`, non si legge, e
la sua `Nota` conta.

## 2026-11-03 (centotrentanovesimo giro: `template-check` distingue un file che manca da uno che non vede)
### Che cosa risponde `template-check` su una regola cifrata, una cartella chiusa e un hook del kit che non si legge

**ISTANZE (manuale)**: quattro casi in cui lo strumento usciva pulito senza aver guardato, o
segnalava una divergenza che non c'era. Non c'è niente da ricopiare. Tre casi che uscivano 1
escono adesso 0 o 3; il quarto può far uscire 2 un repo che ieri usciva 0, e solo se la copia del
kit che lanci è rotta.

- **Una regola sotto `.claude/rules/` cifrata con git-crypt, su un clone senza la chiave**, non
  esce più `DIVERGE` col rimedio di ricopiarla dal template, che faceva sovrascrivere il file
  cifrato col testo in chiaro. Esce una `Nota`, che non conta, come per gli altri markdown cifrati:
  né i suoi blocchi del kit, né quelli residui, né il suo `paths:` sono stati confrontati, e li
  confronta lo strumento lanciato da un clone che ha la chiave. Le voci del centotrentacinquesimo
  e del centotrentasettesimo giro dicevano che una regola cifrata esce `DIVERGE`: da oggi non è
  più vero. Un file che porta l'intestazione di git-crypt senza che il `.gitattributes` del repo
  lo dichiari cifrato non è un file cifrato per lo strumento, e si confronta come prima. Non lo è
  nemmeno un link simbolico, che git non passa dai filtri: una regola che è un link esce `DIVERGE`
  come prima, e un altro markdown spedito che è un link a un file cifrato esce adesso come un file
  che non si legge, con una `Nota` che conta.
- **Una cartella del tuo repo che non si attraversa**, per esempio `.claude` o `hooks/` senza il
  permesso di esecuzione, una `.claude/skills` che si elenca ma non si attraversa, o l'unica skill
  chiusa, non dà più un `MANCA` per ogni file che il kit spedisce lì sotto. Esce 3 con una `Nota`
  per cartella, che conta: lì non è stato cercato né confrontato niente. Rendi la cartella
  attraversabile e rilancia. Sotto `.claude`, un link simbolico che punta a se stesso o un file al
  posto di una cartella non sono una cartella chiusa: quello che nascondono manca su ogni clone, ed
  esce `MANCA` come prima. Una skill che è un link a una cartella fuori dal repo resta, come prima,
  alla sua `Nota`, che non conta: si controlla sul repo in cui vive.
- **Un hook sotto `.claude/hooks/` che non si legge nella copia del kit che hai lanciato** esce 3
  con una `Nota`, come lo stesso caso in `hooks/`, invece di `DIVERGE` col rimedio di ricopiarlo
  nel tuo repo. Come ogni `Nota` che nomina la copia del kit, si segnala al kit.
- **Una cartella del template che non si elenca, nella copia del kit che hai lanciato,** esce 2
  col nome della cartella. Una che si elenca ma non si attraversa esce dove si legge il primo file
  che contiene: 2 su un markdown, 3 con la `Nota` su un hook. Prima i file che conteneva sparivano dal controllo senza che niente lo
  dicesse, e lo strumento poteva uscire 0 accanto a una regola che mancava davvero. È la copia del
  kit a essere rotta: si rifà quella, oppure, se la cartella è estranea al kit, si toglie. Se il
  kit che lanci è un clone git e sotto quella cartella non versiona niente, per esempio un
  `__pycache__` scritto da un altro utente, lo strumento la ignora come prima.

## 2026-11-03 (centotrentottesimo giro: due guide dicono che cosa fa `template-check` dopo gli ultimi tre giri)
### Che cosa dicono le guide sui blocchi residui e sull'uscita 3

**ISTANZE (manuale)**: non c'è niente da rifare, e lo strumento risponde come ieri. Cambiano due
guide, perché dicevano meno di quello che lo strumento fa.

- **La guida di istanziazione del template dell'org** (`templates/org-annex/README.md`, sezione
  «Quattro classi di file»): la tabella dice che sui render target, sulle regole e sui seed lo
  strumento cerca anche i blocchi `kit:normativo` che il template in quel file non porta, e un
  paragrafo nuovo dice che cosa succede quando l'org scrive un blocco suo fra quei marcatori in un
  file che considera suo, per esempio nel `README.md` dell'umbrella: esce `RESIDUO`, con uscita 1.
  Non è un falso allarme, perché i marcatori dichiarano testo del kit e lo strumento non distingue
  un blocco dell'org da uno che il kit ha spostato o riscritto. Se il testo è tuo, togli i
  marcatori e il testo resta; è il rimedio che lo strumento stampa accanto al blocco.
- **La guida di aggiornamento** (`docs/updating.md`, passo 2) mandava a «la `Nota` sopra il
  riepilogo» per sapere perché lo strumento era uscito 3. Le `Nota` possono essere più d'una, e
  quella su una cartella `hooks/` assente non conta ed esce anche con uscita 0, pur potendo essere
  la più vicina al riepilogo: chi la prendeva attribuiva il 3 a una condizione facoltativa invece
  che al file non letto. Ora la guida manda alle `Nota` che dicono di non aver confrontato,
  cercato o eseguito qualcosa, nomina le tre che non contano (nessuna cartella `hooks/`, una
  skill che è un link a una cartella fuori dal repo, un markdown cifrato su un clone senza la
  chiave), e dice che il blocco scritto da te fra i marcatori del kit esce `RESIDUO`.

## 2026-11-03 (centotrentasettesimo giro: `template-check` non si ferma più su un file che non si legge)
### Che cosa risponde `template-check` su un file che non si legge

**ISTANZE (manuale)**: dove prima lo strumento si fermava con una traceback e uscita 1, che è il
codice delle divergenze, adesso risponde con la riga di riepilogo e un'uscita che dice che cosa è
successo. La traceback stampava anche il path assoluto del tuo clone, che è l'output che si
incolla in una segnalazione. Non c'è niente da ricopiare; un caso cambia l'esito su un repo che
prima usciva 0, ed è il terzo.

- **Un markdown spedito a un path fisso che porta blocchi del kit e non si legge**, per esempio una
  copia di `onboarding.md` o di `access-matrix.md` con un byte non UTF-8, o una cartella al suo
  posto, esce 3 con una `Nota` che conta: lì non sono stati confrontati né i blocchi del kit né
  cercati quelli residui. Un documento che porta anche un footer di versione, come `onboarding.md`,
  ne ha una seconda, anch'essa contata: la sua versione non è stata confrontata. Rendi leggibile il
  file. Se il file è cifrato con git-crypt e su quel clone la chiave non c'è, la `Nota` lo dice e
  non conta, come per gli altri file cifrati: quel file lo controlla lo strumento lanciato da un
  clone che ha la chiave. Vale anche per il confronto della versione di un documento che porta un
  footer, come `onboarding.md`. Fuori da tutto questo restano le regole sotto `.claude/rules/`: una
  regola che non si legge, anche perché cifrata, esce `DIVERGE`, come prima.
- **Una cartella `.claude/skills` che non si apre** esce 3 con una `Nota`, come una sua
  sottocartella: lì non sono stati cercati i blocchi, e non si sa se il repo porti le skill del
  template. Rendila leggibile.
- **Un file di `hooks/` che è una cartella, un file che non si legge o un link simbolico a un file
  esce `DIVERGE`**, col rimedio di ricopiarlo dal kit; un link che non punta a niente esce `MANCA`,
  come prima. Il link prima usciva allineato quando puntava a una copia identica, ed è il caso che
  può far uscire 1 un repo che ieri usciva 0: su un altro clone il link risolve altrove, e per git è
  un oggetto diverso dal file del kit. Sostituiscilo con una copia del file. Non vale per lo slot
  `pre-commit`, che non si confronta come una copia: lì si verifica, come prima, che invochi i
  controlli del kit.
- **Un file di `hooks/` che non si legge nella copia del kit che hai lanciato** esce 3 con una
  `Nota`: quel file non è stato confrontato. Non si corregge nel tuo repo né nella copia: come ogni
  `Nota` che nomina la copia del kit, si segnala al kit.
- **Un markdown del template che non si legge, nella copia del kit che hai lanciato,** esce 2 col
  nome del file, come ogni altro template rotto. È la copia del kit a essere rotta: si rifà quella,
  oppure, se il file è estraneo al kit e sta solo nella cartella del template, si toglie.

## 2026-11-03 (centotrentaseiesimo giro: due testi dell'umbrella dicono che l'uscita 3 di `template-check` non è un pass)
### Che cosa vuol dire un'uscita 3 con `0 divergenze`

**ISTANZE.** Rigenera `clone-update.md` (versione **2026-11-03**), e riporta a mano nella skill di
blocco dell'umbrella il paragrafo nuovo del passo 1 «Prima di committare» di
`.claude/skills/org-block/SKILL.md`, quello che comincia con «`template-check` si legge sull'exit
code». La skill è la copia di quel file che hai rinominato in `<org>-block`, subito dopo il
paragrafo su `refs-audit`; oppure, se all'istanziazione hai tenuto una skill tua per lo stesso
scopo e vi hai aggiunto solo i blocchi del kit, è quella, nel punto in cui elenca i controlli da
lanciare prima di committare. Il paragrafo sta fuori dai blocchi del kit e la skill non porta un
footer di versione, quindi `template-check` non te lo segnala.

Prima i due testi non lo dicevano. La verifica del passo 9 di `clone-update.md` era «lo strumento
risponde `0 divergenze`», che è vero anche quando lo strumento esce 3, cioè quando non ha trovato
divergenze ma non ha guardato tutto; e la skill di blocco spiegava che «uscita 3 non è un pass»
solo per il terzo, il quarto e il quinto strumento che fa lanciare, non per il primo, che è
`template-check`. Chi seguiva la procedura poteva leggere un riepilogo a zero divergenze e chiudere
senza aver guardato tutto.

Adesso la verifica del passo 9 chiede uscita 0, cioè `0 divergenze` **e** `0 controlli non
eseguiti`, e la skill spiega l'uscita 3 di `template-check` con le parole dello strumento: la
quarta cifra del riepilogo conta le `Nota` che dicono di non aver confrontato o cercato qualcosa,
ognuna dice che cosa, e si rimedia nel repo se nomina un file del repo, al kit se nomina la sua
copia. Tre `Nota` restano fuori dal conto ed escono anche con uscita 0: nessuna cartella `hooks/`,
una skill che è un link a una cartella fuori dal repo, un file cifrato su un clone senza la chiave.

## 2026-11-03 (centotrentacinquesimo giro: `template-check` dice quando non ha guardato, e guarda dove taceva)
### Che cosa risponde `template-check` da oggi

**ISTANZE (manuale)**: da oggi lo strumento può rispondere diversamente sul tuo repo, in otto punti.
Non c'è niente da ricopiare; se uno dei casi qui sotto ti riguarda, il rimedio è nella riga.

- **Può uscire 3 dove prima usciva 0.** Ogni `Nota` che dice di non aver confrontato qualcosa
  adesso conta fra i «controlli non eseguiti»: un `.frontmatter-rules`, `.index-rules`,
  `.deixis-rules`, `.gitattributes` o `.gitignore` dell'istanza che non si legge, uno dei primi tre
  che non si legge nella copia del kit, e una copia del kit senza `CHANGELOG.md` o con uno che non
  si legge. Prima stavano accanto a
  `0 controlli non eseguiti`, e chi legge solo l'uscita vedeva un verde su righe che nessuno aveva
  guardato. Rendi leggibile il file che la `Nota` nomina. Un markdown spedito a un path fisso che
  porta blocchi del kit e non si legge, come una copia rotta di `onboarding.md`, fa invece ancora
  morire lo strumento con una traceback: è un difetto noto, non ancora corretto. Una regola sotto
  `.claude/rules/` che non si legge esce `DIVERGE`, come prima.
- **Può uscire `RESIDUO` in un file dove prima non guardava.** La ricerca dei blocchi `kit:normativo`
  che il template non porta copre adesso ogni markdown che il template spedisce a un path fisso, non
  solo il `CLAUDE.md`: per esempio le regole sotto `.claude/rules/`, `access-matrix.md`, `README.md`,
  `onboarding.md`. Ciascuno si confronta con il file omonimo del template. Se il blocco viene dal kit
  è una copia vecchia, e si toglie; se è testo tuo, togli i marcatori, che dichiarano testo del kit.
  Un markdown tuo che il template non spedisce resta fuori.
- **In quegli stessi file, e sotto `.claude/skills/`, un fence mai chiuso che contiene un marcatore
  esce 3.** Per il markdown tutto ciò che lo segue è codice, quindi da lì non si distingue un
  esempio da un blocco: chiudi il fence. Una riga con un altro backtick dopo i tre di apertura, come
  in una frase che nomina un comando fra tre backtick, non ne apre uno. Il rientro invece non conta:
  una riga di soli backtick rientrata di quattro spazi apre un fence anche dove il markdown non lo
  apre, ed è così che un esempio in codice indentato che contiene un fence resta una citazione.
- **Un markdown cifrato con git-crypt, su un clone senza la chiave, si nomina e non conta**, sotto
  `.claude/skills/` e nei file a path fisso in cui il template non porta blocchi. Cifrato vuol dire
  che porta l'intestazione di git-crypt **e** che il tuo `.gitattributes` lo dichiara cifrato; con
  la sola intestazione conta come un file che non si legge. Con l'overlay cifrato del function repo
  succede a `index.md` e `log.md`: la ricerca dei blocchi lì la fa lo strumento lanciato da un clone
  che ha la chiave. Per il resto un file cifrato si comporta come uno che non si legge: se porta
  blocchi del kit fa morire lo strumento, se è una regola esce `DIVERGE`.
- **Lanciato da un hook di git dà la stessa risposta che da fuori.** Con `GIT_DIR` impostato, come
  in un hook che gira in un worktree collegato, chiedeva a git l'elenco dei file del repo sbagliato
  e poteva uscire `0 divergenze` con un hook mancante e una riga tolta. Lo strumento prende il repo
  per path: un repo senza `.git` nella cartella, raggiungibile solo da quella variabile, da lì non
  si vede.
- **Sotto `.claude/skills/` guarda tre posti che saltava.** Una sottocartella che non si apre esce
  3 con una `Nota`. Un file `.MD` o `.markdown` si legge come un `.md`. Una skill che è un link a una
  cartella di questo stesso repo fuori da `.claude/skills/` esce 3: lì non la controlla nessuno.
  Una che è un link a una cartella fuori dal repo non si attraversa, come prima, ma lo dice in una
  `Nota` e non conta: i suoi blocchi si controllano lanciando lo strumento sul repo in cui la
  cartella vive, tipicamente l'umbrella.
- **Il comando per segnare le voci come lette non si stampa se l'uscita non è UTF-8 e il nome della
  voce ha caratteri fuori dall'ASCII**, come un accento, le virgolette basse o il trattino lungo.
  Copiato da un'uscita ascii o latin-1, avrebbe scritto in `.changelog-seen` un nome diverso da
  quello della voce, e il giro dopo l'elenco tornava intero. Rilancia con l'uscita in UTF-8, per
  esempio `PYTHONIOENCODING=utf-8`.
- **In `.index-rules`, il path dell'indice scritto con `./` davanti vale lo stesso path senza.** È
  come lo legge `index-audit`; prima usciva `DIVERGE` e il rimedio mandava a riscrivere una riga
  giusta.

## 2026-11-02 (centotrentaduesimo giro: il gate costa quanto il diff, per istanza)
### Il gate ha tre livelli, e la politica la dichiara l'istanza

**ISTANZE.** Nell'umbrella sono cambiati due blocchi normativi, e `scripts/template-check
<umbrella>` esce `MANCA BLOCCO` finché non li riporti: «Quando il gate ha finito» in
`.claude/rules/review-gate.md`, e il passo che legge il verdetto in
`.claude/skills/org-block/SKILL.md`. Dicono la stessa cosa: il rigiro con l'altro provider è
dovuto per i diff di **livello 3**, a livello 1 e 2 un `PASS` chiude, e il tetto onesto lì è
`n + 1`. Il livello si ricava prima del primo giro dalle classi dei file e dalla politica.

Da oggi `scripts/review-gate` stampa, prima della review, la **politica** che sta usando e il **livello**
del diff, con i file che lo decidono. I livelli sono tre: 1, un revisore e il gate può mergiare da
sé; 2, un revisore e poi il merge di una persona; 3, due revisori dentro il tetto e poi il merge di
una persona. Ogni file sta in una classe — `dominio`, `curato`, `harness`, `cancellazione`, e un
file curato che porta un blocco normativo del kit costa almeno quanto `harness` — e il diff prende il
livello più alto.

**Senza politica dichiarata il gate decide il merge come prima**: vale il default, `dominio` 1 e
tutto il resto 3, e il gate lo dice. Una cosa cambia anche così: se accanto al repo c'è un
`triage.json`, il gate lo legge, quindi chiede `python3` su qualunque provider ed esce `2` se
rifiuta quel file. L'altra cosa che cambia è la regola sul rigiro, che adesso si lega al
livello: un diff tutto nei domini di scrittura degli agenti, senza cancellazioni, è di livello 1
e non lo chiede. Per tararlo, in `triage.json`
dell'umbrella si aggiunge alla voce di un repo la chiave `gate`, per esempio `"gate": {"curato": 2}`
perché la prosa curata costi un revisore solo; `curato` prende ogni file fuori dai domini che non
sia harness, quindi anche una pipeline di CI o uno script fuori da `tools/`. Il livello 1 si ammette solo per `dominio`, e una
chiave scritta male fa uscire il gate con `2` prima della review, col motivo. Senza
`REVIEW_GATE_MANIFEST` la politica vale solo quando il gate gira dal clone che sta nell'umbrella:
da un clone altrove vale il default, dall'umbrella stesso sempre, e la riga della politica lo dice. Forma, rifiuti e limiti stanno in
`triage/references/manifest.md`; il gate in `docs/gate.md`, «Quanto costa un diff».

`scripts/setup-instance --add-function` copia la chiave `gate` dalla prima voce di `triage.json`,
come già faceva con `branch` e `journal`.

Nella guida sono cambiati anche `docs/hosting.md`, dove il bypass del pre-push vale solo per un diff
che il gate mergerebbe da sé, cioè tutto nei domini e di livello 1; `docs/adoption.md`, che dice
per quale tier di una kb personale vale la chiave `gate`; `docs/glossary.md`, con la voce
«livello»; `docs/maintenance.md`, dove una persona mergia anche i diff di livello 2 e 3.

## 2026-10-31 (centotrentunesimo giro: un function repo in più, e un overlay che si può ritirare)
### Un overlay ritirato ha uno stato suo

**ISTANZE.** In `.claude/rules/repo-declarations.md` del function repo il blocco normativo è
cambiato, e `scripts/template-check <repo> --template function-repo` esce `MANCA BLOCCO` finché non
lo riporti. Fuori dai blocchi sono cambiati il commento di `.index-rules` del function repo e la
lista «Come si leggono» in `.claude/skills/org-block/SKILL.md` dell'umbrella: nessuno strumento lo
segnala, e non sono da riportare per forza.

Se un repo ha tolto le pagine e tiene `index.md` come catalogo del curato, in `.index-rules` la
riga `index.md  pages  concepts/` può diventare `index.md  catalog  concepts/`. `index-audit` esce
`CATALOGO` con codice 0 invece di `VUOTO`, `RITIRATA` con codice 1 se una pagina rientra sotto
quel prefisso, e `VOCE MORTA` se l'indice ne nomina una che non c'è; `template-check` accetta quella
riga al posto dell'altra. Chi non la usa non vede nessuna differenza. Quando un overlay ripaga, e i
gesti del ritiro, li dice `docs/model.md`.

### Passare materiale fra due funzioni

**ISTANZE (manuale)**: non c'è niente da rifare. `docs/organization.md` ha una sezione nuova,
«Passare materiale da una funzione all'altra: l'esperienza di un'istanza»: è una guida, con le sue
misure e ciò che non ha retto, e nessuno strumento la verifica.

### Un function repo in più, su un'istanza che esiste

**ISTANZE (manuale)**: non c'è niente da rifare. Da oggi `scripts/setup-instance` con
`--add-function` costruisce un function repo dentro un umbrella esistente, con lo stesso stato
atteso della nascita, senza toccare l'umbrella e senza toccare il forge. La procedura sta in
`templates/org-annex/README.md`, sezione «Un function repo in più, su un'istanza che esiste», e
nella skill `llm-wiki-setup`.

## 2026-10-31 (centotrentesimo giro: `template-check` sa fin dove hai letto, e una copia del kit non fa più rumore)
### Le voci da leggere a mano si possono segnare come lette

**ISTANZE.** In `.claude/rules/kit-drift.md` dell'umbrella il blocco «La deriva dal kit non si
annota: si rimisura» è cambiato, e `scripts/template-check <umbrella> --template umbrella` esce
`MANCA BLOCCO` finché non lo riporti. `clone-update.md` esce `VECCHIO`: rigeneralo. Il suo passo 9
dice come si usa il file nuovo. In un repo creato da `templates/personal-tier/`, il `.gitignore` esce
`DIVERGE` finché non aggiungi `!.changelog-seen`: quel `.gitignore` versiona per eccezione, e senza
la riga il file non si committa.

### Che cosa risponde `template-check` da oggi

**ISTANZE (manuale)**: da oggi lo strumento risponde diversamente sul tuo repo, in quattro punti,
e non c'è niente da ricopiare.

- **L'elenco delle voci da leggere a mano ha una fine.** Sotto l'elenco stampa un comando che
  scrive `.changelog-seen` nella radice del repo: eseguilo quando hai letto, e committa il file.
  Dalla volta dopo elenca solo le voci più recenti, oppure dice che non ce n'è. Vale per il repo in
  cui sta, e dice che hai letto, non che hai fatto. Se la voce che nomina non c'è più, l'elenco
  torna intero e lo dice. Una voce aggiunta dopo sotto quella riga non esce: nessuno strumento lo può
  sapere.
- **L'elenco può crescere di una voce.** Una voce marcata con il punto dentro il grassetto non vi
  compariva, e il controllo adesso accetta le stesse forme con cui si scrive il changelog spedito: «Da oggi lo stesso repo può ricevere una risposta diversa da ieri» del
  centoventottesimo giro. Se non l'avevi letta, leggila.
- **I `PLACEHOLDER?` possono scendere senza che tu abbia cambiato niente, e nessuna riga si perde.**
  Le righe uguali a quelle del template, se in quel file il segnaposto non si vede sostituito, escono
  come **una** riga con tutti i numeri, invece che una per riga. Se il segnaposto è sostituito altrove
  nel file, e sulle righe che hai scritto tu, escono ancora una per una: è lì il residuo vero. Le
  skill rinominate adesso si confrontano con quella del template che più le somiglia.
- **Il gate classifica `.changelog-seen` come configurazione**, non come documento dello strato
  curato: la ragione stampata accanto al file cambia, il merge umano no.

## 2026-10-31 (centoventinovesimo giro: la skill di blocco da un function repo)
### Il `CLAUDE.md` del function repo manda a leggere il file della skill

**ISTANZE.** In ogni function repo il blocco normativo «Le regole che si caricano su innesco» ha una
voce in più, e nell'umbrella il blocco «Da dove si lavora» ha una frase in più.
`scripts/template-check <function repo> --template org-annex/function-repo` e
`scripts/template-check <umbrella> --template org-annex/umbrella` escono `MANCA BLOCCO` finché non li
riporti: copiali dal template e togli i vecchi, che escono `RESIDUO`. La skill di blocco ha anche un
paragrafo in più, per chi la legge da un function repo: sta fuori dai blocchi, quindi nessuno
strumento te lo segnala, e si copia a mano.

**Se il nome della tua skill di blocco non finisce in `-block`**, la voce nomina un file che da te non
c'è, e una sessione lo dice invece di tacere. Il blocco si porta verbatim, quindi il rimedio non è
riscriverlo: nell'umbrella, un symlink `<org>-block` accanto alla tua, che punta a lei e non la tocca.

**Se nei tuoi function repo hai già un symlink verso la skill dell'umbrella**, può restare: da te
`Skill` la trova, e la voce porta allo stesso file. Il kit non lo spedisce perché va rifatto per ogni skill e ogni repo, e in un
clone fuori dall'umbrella la skill sparisce senza dire niente.

**Che cosa non cambia.** La voce va letta, non scatta da sola: nelle sessioni di prova una su sei ha
committato senza aprire il file, e nessuno strumento controlla che i comandi siano stati eseguiti. Il
file sta fuori dalla cartella della sessione, quindi la lettura chiede conferma; una sessione non
interattiva senza un permesso che la consenta se la vede negare.

## 2026-10-31 (centoventottesimo giro: `template-check` non dice più «tutto a posto» senza aver guardato)
### `template-check` può uscire 3, e vede un blocco vecchio dentro una skill

**ISTANZE (manuale).** Da oggi lo stesso repo può ricevere una risposta diversa da ieri, in due modi.

**Il confronto degli hook e la ricerca dei blocchi residui non passano più per un verde se non hanno
guardato.** La riga di riepilogo ha una quarta cifra, `N controlli non eseguiti`, e con zero
divergenze e quella cifra sopra zero lo strumento esce **3** invece di 0. Una divergenza trovata
resta uscita 1. Succede, su un'istanza con la cartella `hooks/`, se lo strumento non sa quali file il
kit spedisce lì o se la copia del kit che sta girando ha perso uno di quei file; e su qualunque
istanza se il `CLAUDE.md` ha i marcatori `kit:normativo` sbilanciati, o se un markdown sotto
`.claude/skills/` non si legge o li ha sbilanciati. Le altre `Nota` che dicono di non aver confrontato
un file restano a uscita 0: leggile.

Se uno script tuo tratta come errore tutto ciò che non è 0, quei casi prima passavano e adesso si
fermano, che è il punto. Se confronta l'uscita con 1, un 3 gli passerà per buono: aggiungilo.

**Dalla copia installata il controllo degli hook adesso gira.** Prima stampava una `Nota` e usciva
`0 divergenze` anche se all'istanza mancava davvero un hook del kit: chi ha lanciato lo strumento
dalla copia installata e ha letto un verde sugli hook non aveva un verde. Con la prossima versione
di kb-kit rilancialo. L'elenco sta nelle righe `shipped-hook:` di `.kb-kit-source`.

**Un blocco `kit:normativo` vecchio sotto `.claude/skills/` esce `RESIDUO`.** Prima chi aggiungeva
il blocco cambiato senza togliere il vecchio leggeva `0 divergenze` con due copie, e quella falsa
restava in contesto a rimandare a sezioni che non stanno più lì. Il confronto è con tutte le skill
del template, quindi un blocco che hai portato in un altro file della tua skill non è un residuo.
Il rimedio è quello che lo strumento stampa: se viene dal kit si toglie; se è testo tuo, togli i
marcatori, che dichiarano testo del kit.

## 2026-10-31 (centoventisettesimo giro: i due CLAUDE.md sotto le 200 righe)
### Le regole del kit passano in `.claude/rules/`, e che cosa si rifà

**ISTANZE.** Sette regole escono dai due `CLAUDE.md`, con lo stesso perimetro e la stessa soglia:

- function repo: `intake.md` (Ingresso di materiale), `curated-layer.md` (Cosa può stare nello
  strato curato), `repo-declarations.md` (Che cosa questo repo dichiara di sé);
- umbrella: `review-gate.md` (Come si legge il verdetto, Quando il gate ha finito), `claims.md`
  (Come si afferma qualcosa), `kit-drift.md` (La deriva dal kit), `nested-repo-writes.md` (il
  controllo sulla lettura prima di scrivere).

**È un declassamento, e va saputo.** Una regola che stava sempre in contesto adesso entra quando
si legge o si modifica un file che matcha il suo `paths:`. Misurato sulla CLI 2.1.301: arriva anche
da una sessione aperta nell'altro livello dell'istanza e dentro un subagente, ma **dopo** la prima
scrittura e non prima, e una scrittura da Bash (`cp`, un heredoc) non la fa arrivare. Per questo i due `CLAUDE.md`
tengono un indice e tre obblighi di lettura: `intake.md` prima di portare dentro materiale da fuori o
di scrivere sotto un pattern cifrato, `curated-layer.md` prima di scrivere un documento curato,
`review-gate.md` prima di lanciare il gate. Perimetro e soglia restano nel `CLAUDE.md`.

**Il giro, su ogni repo dell'istanza.** Lanciato sulla sola radice, lo strumento non guarda i
function repo e non lo dice, quindi quel verdetto non basta:

```sh
scripts/template-check <istanza> --template umbrella
for d in <istanza>/*/; do
  [ -f "$d/index.md" ] && scripts/template-check "$d" --template function-repo
done
```

Dalla radice del kit, un repo alla volta e in un commit solo, perché a metà una sessione avrebbe
la regola due volte o nessuna.

1. **Copia le regole dal template.**

   ```sh
   mkdir -p <umbrella>/.claude/rules <function>/.claude/rules
   cp templates/org-annex/umbrella/.claude/rules/*.md <umbrella>/.claude/rules/
   cp templates/org-annex/function-repo/.claude/rules/*.md <function>/.claude/rules/
   ```
2. **Ogni blocco che esce `RESIDUO` nel `CLAUDE.md` si cancella**, marcatori compresi: lo strumento
   stampa l'intervallo di righe. Se accanto esce un `MANCA BLOCCO` con lo stesso inizio di testo, è
   lo stesso blocco riscritto, e quello nuovo va al suo posto; se non esce, il blocco si è spostato
   e si cancella e basta.
3. **Ogni `MANCA BLOCCO` si scrive dove il template lo tiene**: il `sed` che lo strumento stampa
   parte dalla radice del kit e scrive a schermo. L'umbrella riceve anche il titolo dell'indice nuovo,
   `## Le regole che si caricano su innesco`, che lì sta fuori dal blocco.
4. **Togli il testo fuori dai blocchi rimasto falso**, che nessuno strumento vede. Nell'umbrella,
   titolo e righe di «Come si legge il verdetto del review gate», «Quando il gate ha finito», «Come
   si afferma qualcosa in questi repo» e «La deriva dal kit non si annota: si rimisura»: il kit le ha
   spostate nei file di regola. Nel function repo, la frase in testa all'overlay che dice che le regole
   sono tutte lì («sono QUI sotto»), da riscrivere come nel template. Nei due `README.md`, i rimandi al
   `CLAUDE.md` per le regole spostate. Se ci hai scritto qualcosa di tuo, lo tieni e lo riscrivi
   perché regga da solo.
5. **Nella skill `<org>-block` sostituisci il blocco col `grep` del gate** con quello che il `sed`
   stampa: lì lo strumento non segnala il vecchio, e aggiungere soltanto lascerebbe un doppione.
6. **Rigenera i due documenti che escono `VECCHIO`**: `clone-update.md` non porta segnaposto e si
   ricopia con `cp`, `onboarding.md` si ricopia e si risostituiscono i segnaposto.
7. Rilancia i comandi qui sopra, fino a `0 divergenze` su ogni repo, e misura con `wc -l` i due
   `CLAUDE.md`: se il testo tuo fuori dai blocchi li tiene sopra 200 righe, lo strumento non lo dice.

Una riga di `paths:` puoi allargarla, non restringerla.

**Quello che gli strumenti non vedono.** Se hai riscritto a mano un blocco, il suo `RESIDUO` e il suo
`MANCA BLOCCO` escono uguali a quelli di una copia intatta: quel testo tuo va riportato fuori dal
blocco prima di toglierlo.

**`template-check` ha due uscite nuove, che anche un'istanza allineata incontra a ogni giro del kit**:
`RESIDUO` (un blocco che il template, in quel file, non porta più, compresa la versione vecchia di un
blocco riscritto, accanto al suo `MANCA BLOCCO`) e un `DIVERGE` sul `paths:` di una regola che non
copre più quello che copre nel template. Entrambi contano fra le divergenze.

**Il review gate adesso legge `.claude/rules/` del repo e applica le regole del repo.** Un vincolo
verificabile che il `CLAUDE.md` o una regola dichiara, e che il diff viola, è un rilievo: `[FAIL]` se
la regola nomina la propria conseguenza, `[WARN]` se no. Prima non lo era nemmeno per il `CLAUDE.md`,
quindi **un verdetto può cambiare a parità di diff**. Il perimetro è il repo in review: le regole
dell'umbrella, sul gate di un function repo, non si leggono, come prima.

## 2026-10-31 (centoventiseiesimo giro: la rilettura di chi possiede il contenuto)
### Senza content owner non si rifiuta ogni documento

**ISTANZE.** Il blocco «Cosa può stare nello strato curato» del function repo diceva che in un repo
senza content owner la domanda rifiuta: letto alla lettera, rifiutava anche un documento che
dichiara un nome suo. Adesso dice che quel documento dichiara un nome suo, o non entra. Se hai già
copiato quel blocco, `scripts/template-check` lo segnala: ricopialo.

Nella guida: chi lascia l'organizzazione e figura in `owner:` su qualche documento ha adesso una riga
nell'offboarding, col comando che trova quei documenti. L'esempio del passo 5 porta `owner:`, perché
chi lo mantiene non è il content owner del repo.

## 2026-10-30 (centoventicinquesimo giro: chi possiede il contenuto di un function repo)
### Un function repo dichiara chi decide che cosa è vero, e l'ammissione ha un default

**ISTANZE.** Il `CLAUDE.md` del template del function repo acquista la sezione «Content ownership»,
un blocco normativo nuovo, e il blocco «Cosa può stare nello strato curato» acquista un capoverso.
Lanciato su un function repo già esistente, `scripts/template-check` esce `MANCA BLOCCO` per
entrambi, finché non li copi: un blocco cambiato si segnala così.

Che cosa rifare, per ogni function repo:

1. copia il blocco «Content ownership» dopo `## Node ownership`. **Il rimedio stampato dallo
   strumento non basta**: copia il blocco e non la riga del nome, che sta fuori. Scrivi tu, subito
   sotto il blocco, `- **Content owner**: ` seguito da un nome di persona, non un ruolo: lo
   strumento non vede quella riga, e il suo `0 divergenze` non dice che c'è. Se hai già una sezione con quel titolo, togli il tuo
   titolo: il tuo testo resta dopo la riga;
2. aggiorna il blocco «Cosa può stare nello strato curato», che adesso dice che cosa succede a un
   documento senza la chiave `owner:`.

Se il repo aveva già il nome in ogni curato, non devi toglierlo. **Il nome è la sola cosa che il
kit chiede.** La seconda linea, il patto sulle domande e la delega vengono dall'esperienza di
un'istanza sola: sono guida, in `docs/curation.md`, e non obbligo.

`scripts/setup-instance` acquista la chiave **obbligatoria** `content_owner` per funzione, senza
default: un manifest scritto prima esce 2 finché non la porta. Una riga rimasta col segnaposto
`<content-owner>` su un repo istanziato a mano esce `PLACEHOLDER?` da `template-check`. La procedura
di offboarding di `docs/onboarding-owner.md` dice di riscrivere la riga quando se ne va chi è nominato.

## 2026-10-27 (centoventiquattresimo giro: il triage del mestiere nato in un'istanza)
### La guida della cura racconta come un'istanza ha conciliato originali discordi, e quando un thread si congela

**ISTANZE (manuale)**, e non c'è nessun file da copiare: un `git pull` basta. Nessun template né
strumento cambia, quindi `scripts/template-check` continua a rispondere come prima, e senza questa
marcatura la voce non ti arriverebbe per nessuna strada.

`docs/curation.md` acquista una sezione, «Quando due originali dicono cose diverse: l'esperienza
di un'istanza». Racconta come un'istanza ha conciliato depositi dello strato 0 che si
contraddicevano: l'autorità si decide prima di leggerli insieme e per tipo di affermazione, non
per data; l'autorità decide che cosa è vero e non il dettaglio; una riga cade quando un atto
successivo cambia ciò che presupponeva; e il caso in cui l'originale autorevole ha perso. **Non è
una regola**: è esperienza di un'istanza sola, e se la tua incontra il caso, com'è andata è ciò
che serve al kit per farne una regola o lasciarla cadere.

Il passo 3 della stessa pagina acquista un capoverso: quando il curato afferma una decisione presa
rispondendo a una segnalazione, la domanda e la risposta si congelano nello strato 0 appena la
risposta arriva, passando dal triage, perché il thread continua a cambiare. Applica una regola che
il `CLAUDE.md` del function repo porta già, nella sezione «Ingresso di materiale».

## 2026-10-18 (centoventitreesimo giro: una sessione non scrive in un repo di cui non ha caricato le regole)
### Il hook «leggi prima di scrivere» viaggia nei due template, e `template-check` lo confronta

**ISTANZE**, e sono quattro cose. La prima: copia nell'umbrella e in ogni function repo i due
file nuovi che il template porta sotto `.claude/`, il `settings.json` e
`.claude/hooks/read-before-write.py`, identici al template (lo script si copia byte per byte,
come i controlli di `hooks/`; se un `settings.json` sotto `.claude/` ce l'hai già, aggiungi le
quattro voci di hook accanto alle tue, compreso `onFailure: block` sulla voce di controllo). Il
hook vuole `python3`, che il kit già richiede. La seconda: il blocco normativo «Da dove si lavora»
del `CLAUDE.md` dell'umbrella è cambiato, e `template-check` te lo dirà come `MANCA BLOCCO`:
rimetti il testo del template. La terza: `onboarding.md` e `clone-update.md` passano alla versione
`2026-10-18` (il passo 8 dice che il hook non ha un passo di attivazione ma vuole la fiducia della
cartella e `python3`; il passo 2 della procedura di aggiornamento guarda anche i due file nuovi):
rigenerali. La quarta: `template-check` da questo giro confronta anche quei due file, quindi
un'istanza che non li ha vede due `MANCA` in più; una copia toccata dello script, o un path che
non è un file leggibile, un `DIVERGE`; e un `settings.json` senza una delle voci, senza `onFailure: block` sulla
voce di controllo, che non si legge come JSON, o con `disableAllHooks` acceso, un `DIVERGE` che
dice quale voce manca o perché gli hook non girano. Un matcher più largo o riordinato di quello del template non è una divergenza.

Che cosa fa il hook. Il `CLAUDE.md` di un function repo clonato dentro l'umbrella entra in
contesto solo quando la sessione legge, scrive o modifica un file di quella cartella: una
sessione aperta nella radice poteva scrivere in un function repo senza averne mai caricato le
regole, e niente lo diceva. Il hook nega una scrittura fatta con Write, Edit o NotebookEdit in
un repo annidato, cioè una cartella che porta un file di istruzioni proprio (`CLAUDE.md`, un
`CLAUDE.md` dentro `.claude/`, o `CLAUDE.local.md`) ed è la radice di un repo git, finché quel file non è
entrato in contesto per chi scrive, e il rifiuto dice quale file leggere; una copia di un repo
depositata fra gli originali porta un `CLAUDE.md` senza essere la radice di un repo, e non conta.
Registra i caricamenti con l'evento che Claude Code emette quando un file di istruzioni entra in
contesto, più la lettura diretta e intera di quel file con lo strumento Read, perché quella
lettura l'evento non lo produce (misurato: scatta leggendo un altro file della cartella, non il
`CLAUDE.md` stesso, né con Read né con `cat`); una lettura parziale non vale. Conta per agente,
perché così si comporta il caricamento: un subagent non eredita il `CLAUDE.md` annidato caricato
dalla sessione madre, e la sessione madre non eredita quello caricato da un subagent. Dopo una
compattazione del contesto i file annidati escono e si ricaricano a richiesta, e il hook azzera i
marcatori di quell'agente. Se lo script non parte o va in errore, la voce di registrazione dice a
Claude Code di negare la scrittura. Sei limiti, scritti nel testo normativo accanto al hook:
una scrittura da Bash non passa dal hook; un `AGENTS.md` letto dall'impostazione delle istruzioni
di progetto non produce l'evento, mentre un `CLAUDE.md` che è un symlink a un `AGENTS.md` sì; la
skill operativa del repo non è guardata; un `CLAUDE.local.md` accanto a un `CLAUDE.md` letto con
Read entra solo leggendo un altro file della cartella; una lettura e una scrittura composte nello
stesso turno; e in un clone di cui non si è accettata la fiducia Claude Code non esegue nessun hook
del repo.

Due fatti misurati che il testo dell'umbrella adesso dice: `/cd` carica `CLAUDE.md`, settings,
hook e skill della nuova cartella; `--add-dir` non carica il `CLAUDE.md` senza la variabile
`CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`, e la skill operativa di un function repo, che è
un clone annidato, non si carica in una sessione aperta nella radice nemmeno dopo una lettura là
dentro, mentre arriva con `/cd` o con `--add-dir` di quella cartella; la skill di una sottocartella
dello stesso repo, invece, si carica dopo una lettura.

Il review gate non classifica ancora `.claude/hooks/` come copia byte per byte del kit: un
rilievo del reviewer su quel file in una PR di un'istanza esce `[FAIL]` e non `[UPSTREAM]`, e
l'azione resta la stessa di un `[UPSTREAM]`, aprire una segnalazione sul tracker del kit invece
di correggere la copia.

## 2026-10-18 (centoventiduesimo giro: l'istanziazione è una skill, e i tre file di regole si confrontano fra loro)
### Un'organizzazione si istanzia con la skill `llm-wiki-setup`, e la parte meccanica la fa `scripts/setup-instance`

**ISTANZE (manuale)**, una cosa sola: chi ha installato il kit dal clone (canale 2) aggiunge il
quarto link di scoperta, `skills/llm-wiki-setup`, accanto ai tre che ha già, con lo stesso
gesto del README del repository di distribuzione; chi lo ha dal plugin la riceve con
l'aggiornamento. Per il resto riguarda chi istanzia da zero. Il kit spedisce una quarta skill, `llm-wiki-setup`, accanto alle tre di triage, cura e ingestion, ed è la prima
in ordine d'uso: nel momento in cui si istanzia non esiste ancora nessun repo, quindi l'unica
cosa installata è il plugin. La skill fa le domande sulla partizione (quanti repo, con quali
nomi, con quale perimetro), con risposte candidate e una raccomandata, scrive un manifest che
una persona legge e conferma, e passa la parte meccanica allo strumento, che costruisce in
locale l'umbrella e un function repo per voce, con gli hook attivi, due commit nell'ordine che
la guida prescrive (prima `.kit-tier` da solo), il guard su `main` installato, e poi esegue i
sei strumenti su ogni repo e li confronta con lo stato che un repo appena nato deve avere.
Il forge non si tocca mai da dentro lo strumento, perché un comando lanciato da uno script
passa sotto i controlli che chi esegue ha sul proprio canale: i comandi escono in coda, uno per
riga, e si eseguono dopo una conferma esplicita. Lo strumento si ferma e stampa in quattro
condizioni invece di decidere: un segnaposto sopravvissuto, una riga oltre misura che la
sostituzione ha prodotto, un commit rifiutato, uno strumento che risponde diversamente
dall'atteso. Perché la fase delle domande non si automatizza: misurato su un'istanziazione
reale, la partizione derivata dai soli documenti era di tre repo, dopo il confronto con chi
conosce l'organizzazione sette, e quattro dei sette nascevano da informazioni dette a voce.

**La variante a overlay cifrato non è una scelta del primo stadio, e il manifest la rifiuta.**
Dichiara cifrati `index.md` e `log.md`, e il pre-commit del giro precedente rifiuta di
committarli in chiaro su un repo che non ha acceso la cifratura, cioè rifiuta il primo commit
di quel repo (misurato costruendo un'istanza di prova). Si adotta al secondo stadio, insieme a
`git-crypt init`, e il passo 3 della guida di istanziazione adesso lo dice.

La guida di istanziazione ha un passo 0 (invocare la skill), dice di interrogare il forge
prima di scegliere lo slug (`gh api users/<slug>`, non `orgs/`, che risponde 404 anche su uno
slug occupato da un utente), descrive il percorso locale-prima (`git init`, commit,
`gh repo create --source=. --push`), porta la verifica delle quattro label dopo averle create, e
dice che un primo commit rifiutato per il nome del licenziante del kit non è un errore di chi
istanzia: il rimedio è l'allowlist del proprio controllo, non spegnerlo. Un'istanza costruita
dalla skill esce a zero da `template-check`, `refs-audit` e `frontmatter-audit` su ogni repo al
primo giro, e lo strumento lo misura prima di dire di aver finito; un test della suite lo rifà
a ogni giro. Tutto questo parte dalla decisione che un'istanza nasce senza cifratura, presa
nel giro precedente.

### I tre file di regole si confrontano fra loro: `scripts/rules-audit`

**ISTANZE**, e sono due cose. La prima è un blocco normativo del `CLAUDE.md` del function repo
che cambia: `template-check` segnalerà `MANCA BLOCCO` su «Che cosa questo repo dichiara di sé»
finché non lo ricopi dal template, con i marcatori. La seconda è **manuale su ogni istanza**: la
lista dei comandi «Prima di committare» nella skill di blocco dell'umbrella ha adesso un sesto
comando, `python3 <kit>/scripts/rules-audit .`, e quella lista non è testo normativo, quindi
nessuno strumento ti dirà che manca: si aggiunge a mano, nella tua copia della skill, riscritta
o no.

Perché serve: ognuno dei tre strumenti che leggono `.frontmatter-rules`, `.index-rules` e
`.deixis-rules` guarda il proprio perimetro e risponde bene sul proprio, e il difetto che
nessuno dei tre può vedere sta fra di loro. Una pagina dichiarata su un asse solo esce pulita
da tutti e tre, perché due non la stanno guardando, e la cifra dei file in perimetro mostra un
numero più piccolo del vero senza che niente lo dica: è successo su un'istanza reale, con una
pagina nuova dichiarata in `.deixis-rules` e non in `.frontmatter-rules`, e l'ha vista il
reviewer del gate. Il nuovo strumento legge i tre file con i parser dei tre strumenti e segnala
due cose: un file dichiarato curato o pagina dell'overlay che apre con un frontmatter e che
nessuna regola di `.frontmatter-rules` seleziona, e una pagina dell'overlay che nessuna voce di
`.deixis-rules` dichiara. Le combinazioni legittime sono scritte nella sua intestazione (una
`SKILL.md` ha frontmatter e non è curata; un documento curato senza frontmatter è completo),
non dedotte. Sul repo senza overlay dice quale asse non ha ed esce 0; con nessuno dei tre file
esce 3.

### Due comandi di `onboarding.md` interrogavano l'org sbagliata quando slug e nome sul forge differiscono

**ISTANZE**: `onboarding.md` passa alla versione `2026-10-17.2`, e `template-check` ti dirà
`VECCHIO` finché non lo rigeneri dal template. I due comandi della sezione «Il tracker delle
issue è il canale fra sessioni» (`gh label list -R ...` e la ricerca `org:...`) usavano il
segnaposto dello slug dove serve il nome dell'organizzazione sul forge: su un'istanza in cui i
due coincidono non si vedeva, su una in cui differiscono il primo fallisce e il secondo
restituisce zero issue senza errore. Adesso portano il segnaposto giusto.

### Le dichiarazioni dei riferimenti dell'umbrella arrivano attive

**ISTANZE (manuale)**: nel `.refs-allow` del tuo umbrella attiva le cinque voci che il template
portava commentate «da scommentare quando il riferimento compare davvero» e aggiungi
`.git/info/exclude`, perché quei riferimenti li portano i documenti che il template spedisce e
compaiono già al primo commit. Misurato su un umbrella appena costruito: senza, `refs-audit`
esce con diciassette avvisi, tutti su righe del kit; con le voci attive, zero.

## 2026-10-17 (centoventunesimo giro: un file dichiarato cifrato non entra più in chiaro)
### Un file dichiarato cifrato il cui blob staged è in chiaro non entra più: il commit lo rifiuta

**ISTANZE**, e sono quattro cose. La prima è `hooks/kit-precommit.sh`, che `template-check` ti
segnalerà `DIVERGE` finché non lo ricopi dal kit: porta un terzo controllo, accanto al lock del
gate e al privacy guard. Per ogni file staged che il `.gitattributes` **nell'index** dichiara
`filter=git-crypt` (o `git-crypt-<chiave>`) legge il blob che sta nell'index, cioè esattamente
ciò che il commit scriverebbe, e se i suoi primi dieci byte non sono l'intestazione che git-crypt
mette a ogni file cifrato **rifiuta**, nominando il file e la riga del `.gitattributes` alla
radice che lo ha preso. Vale sui cloni che hanno attivato gli hook: un clone senza
`core.hooksPath` non esegue nessun controllo, ed è il passo 8 dell'onboarding.

Perché serve: un'istanza nasce con i pattern dichiarati e la cifratura **spenta**, ed è una
decisione, non una dimenticanza, perché creare una chiave e configurarla all'installazione
scoraggia l'uso di tutto il resto. Prima di questo giro quello stato era un guasto silenzioso:
misurato su git-crypt 0.7.0 col `.gitattributes` del template e questi stessi hook attivi, un
file `nota.secret.md` committato senza `git-crypt init` usciva **0**, con sopra una riga `OK:
privacy-precheck (staged): clean`, e il blob in HEAD era il testo in chiaro. Chi segue la
convenzione del suffisso credeva di aver protetto il file. Adesso quel commit esce 1, e il
rifiuto distingue tre stati con tre rimedi, nessuno dei quali è `--no-verify`. Repo che non ha
mai cifrato: accendere la cifratura (`git-crypt init && git-crypt add-gpg-user <fingerprint>`,
con `-k <chiave>` per un filtro a chiave nominata, poi `git add --renormalize` sul file, perché
`git add` da solo può non riscrivere un blob già staged; e un `init` con un nome di chiave
nuovo non tocca le chiavi esistenti), oppure tenere il file fuori dal repo
o dargli un nome o una collocazione che nessun pattern prende, se quel repo per ora non cifra;
un file a nome fisso come `.mcp.json`, che i template dichiarano cifrato, non si rinomina e
quindi non si versiona finché il repo non cifra. Filtro già configurato e blob in chiaro, che
succede a chi ha fatto lo staging prima di accendere o ha rinominato un file dentro un
pattern: il solo `--renormalize`. Repo che cifra già con la chiave di quel filtro, versionata
in `.git-crypt/keys/<nome>/`, su un clone non sbloccato: `git-crypt unlock`, e **mai**
`git-crypt init`, che creerebbe una seconda chiave e renderebbe illeggibili i file cifrati con
la prima. Repo che ha già file cifrati in HEAD ma senza quella chiave versionata (una chiave
simmetrica senza titolari, o un dominio appena dichiarato con una chiave nominata nuova): da
lì non si vede quale chiave sia, e il rifiuto porta le due uscite, `unlock` se esiste altrove e
`init -k <nome>` se è nuova. Un symlink col suffisso e la cancellazione di un file dichiarato non si
rifiutano: il primo non passa mai per un filtro, la seconda non scrive niente. Se il controllo
non riesce a interrogare git o a creare la propria cartella temporanea rifiuta dicendolo,
invece di lasciar passare col verdetto di un commit pulito.

Il limite, dichiarato: il controllo presidia la **convenzione dichiarata**, cioè i file che un
pattern prende. Un segreto incollato in un file che nessun pattern copre non lo vede, e per
quello restano i layer del privacy guard. E guarda il solo `.gitattributes` alla radice per
nominare la riga: un file preso da un `.gitattributes` di sottocartella viene rifiutato lo
stesso, e il messaggio dice che la riga non sta alla radice invece di inventarne una.

Che cosa rifare, oltre a ricopiare il file: cercare nei tuoi repo i file dichiarati cifrati che
sono **già** entrati in chiaro prima di questo giro, perché il controllo guarda il commit che
stai facendo e non la storia, e un blob in chiaro già committato resta invisibile a tutti gli
strumenti. Da ogni clone, con la cifratura spenta o accesa:

```sh
git ls-tree -r -z --name-only HEAD | git check-attr --cached --stdin -z filter |
while IFS= read -r -d '' f && IFS= read -r -d '' _a && IFS= read -r -d '' v; do
  case "$v" in git-crypt|git-crypt-*) ;; *) continue ;; esac
  case "$(git cat-file blob "HEAD:$f" | head -c 10 | od -An -tx1 | tr -d ' \n')" in
    00474954435259505400) ;; *) echo "IN CHIARO: $f ($v)" ;;
  esac
done
```

Stampa i file **già committati** presi da un pattern, con la chiave senza nome o con una
nominata, il cui blob in HEAD non comincia con l'intestazione: legge i path da HEAD e gli
attributi dall'index, così un file staged e non ancora committato non dà un falso allarme. Per
ciascuno la cifratura accesa dopo non fa niente: quel contenuto va trattato come esposto (se è
una credenziale, si ruota) e il file si toglie dalla storia o si accetta che resti.

La seconda: `onboarding.md` passa alla versione **2026-10-17**, che ti uscirà `VECCHIO` finché
non lo rigeneri. L'onboarding è a due livelli: `gpg`, la chiave, il fingerprint e lo sblocco
riguardano solo chi riceve materiale cifrato, e se lo riceve lo dicono due cose: il repo, con
`git ls-files .git-crypt`, che risponde qualcosa solo in un repo che cifra e ha almeno un key
holder (con la sola chiave simmetrica lo dice chi onboarda), e l'access matrix, che dice se il
suo ruolo riceve la chiave. Chi riceve solo materiale in chiaro entra senza chiave. Il passo che attiva gli hook nomina i tre
controlli invece di due, e la sezione sui file cifrati dice che in un repo che non cifra ancora
il suffisso `.secret.` non si usa, e perché.

La terza: `clone-update.md` passa anch'esso alla versione **2026-10-17**. Il punto 7, quello
sui file cifrati, leggeva «pattern sì, chiave no» come un clone da sbloccare, e nel primo
stadio quello stato è invece un repo che non ha mai cifrato: adesso distingue i due, e dice che
da lì `git-crypt init` non si esegue in nessuno dei due casi. E il `CLAUDE.md` del function
repo cambia una riga **dentro** un blocco normativo, che `template-check` ti segnalerà: lo
stato normale di un repo appena nato ha il dominio dati «dichiarato cifrato», non «cifrato»;
fuori dal blocco, il paragrafo sul suffisso `.secret.` dice che vale nei repo che hanno acceso
la cifratura. E, dentro il blocco normativo della soglia, la «verifica che conclude» dopo un
deposito sotto un pattern cifrato confronta i dieci byte esatti dell'intestazione in
esadecimale, come il hook: la forma di prima (`head -c 9 | tr -d '\0'`) accettava un file in
chiaro che comincia con `GITCRYPT` seguito da un a capo. La stessa riga cambia nella skill di
triage che il plugin spedisce (`llm-wiki-triage`): arriva con il prossimo giro del repository
di distribuzione.

La quarta è **ISTANZE (manuale)**, perché sta fuori dai blocchi normativi e `template-check` non
la confronta: nel `CLAUDE.md` dell'umbrella la riga delle convenzioni che diceva «`main`
protetto, merge dopo review» prometteva una cosa che su un'organizzazione sul piano gratuito con
repo privati il forge rifiuta (misurato: 403 su ogni repo). Il template adesso dice contro chi
vale, con un segnaposto che ogni istanza compila: protezione sul remote attiva o assente, e dove
è assente `main` lo protegge il pre-push `install-main-guard` di ogni clone, cioè una regola che
il clone applica a sé. Riporta quella riga nella tua copia e compila il segnaposto (nessuno
strumento te lo segnala: `template-check` riconosce i segnaposto per nome, e questo è nuovo);
nella stessa voce la convenzione sul materiale sensibile dice che la cifratura si accende repo
per repo, che il rifiuto vale sui cloni con gli hook attivi, e che il suffisso si usa solo nei
repo che cifrano. Stessa cosa nel `CLAUDE.md` del function repo, fuori dai blocchi normativi:
la riga «Privacy dell'overlay» dice che i domini dati sono «dichiarati» git-crypt e si cifrano
dal secondo stadio, e il paragrafo sul suffisso `.secret.` dice che vale nei repo che hanno
acceso la cifratura.

## 2026-09-12 (centodiciottesimo giro: la cura acquista una skill e uno strumento)
### La cura acquista una skill e uno strumento

**ISTANZE (manuale)**: una skill nuova, `llm-wiki-curate`, e lo strumento che invoca,
`scripts/curate-page`. Che cosa devi rifare: installare la terza skill accanto alle due che hai
già, con il gesto per-utente del README del repository di distribuzione. Niente altro nei tuoi
repo.

Che cosa scoprirai al primo giro, ed è la misura che vale la pena portare: una pagina curata in
un'area che il repo non ha dichiarato non è guardata da tre controlli su quattro
(`frontmatter-audit`, `index-audit`, `deixis-audit`), e nessuna cifra della riga di riepilogo lo
dice. La skill propone le righe che la presidiano come voce separata del piano, e dove la passata
sull'esistente manca propone un rinvio esplicito invece di bloccarti.

Lo strumento non scrive senza `--apply` e non committa: il commit sul branch di persona resta un
gesto tuo. Il merge resta di chi possiede il repo, perché un documento curato nuovo è classificato
tier human.

## 2026-09-12 (centodiciassettesimo giro: la guida del kit si completa)
### La guida del kit adesso copre anche l'impianto e la vita dell'istanza

**ISTANZE (manuale)**, e non c'è nessun file da copiare: un `git pull` basta. Il giro precedente
aveva portato in `docs/` l'uso quotidiano della kb — i tre strati, come un file entra e diventa
conoscenza, come si deriva una pagina curata, le parole del kit. Restava fuori tutto il resto:
come si organizzano i repo di un'organizzazione e perché, come funziona la cifratura dai due lati,
come si configura la pipeline che costruisce il grafo su una kb costruita col template, come si
ospita un'istanza su un server perché i giri partano da soli, e con che ritmo si rifà la
manutenzione. Da questo giro sta in cinque documenti nuovi: `docs/organization.md`,
`docs/encryption.md`, `docs/ingestion.md`, `docs/hosting.md` e `docs/maintenance.md`.

**Che cosa devi rifare nei tuoi repo: niente.** Nessun blocco normativo nuovo, nessun documento
derivato indietro, nessuna riga da aggiungere a mano: su un'istanza allineata
`scripts/template-check` continua a rispondere `0 divergenze`, e risponderebbe così anche se
questo giro non fosse mai esistito. È la ragione per cui la voce è marcata `(manuale)`: non c'è
nessun file su cui lo strumento possa dire MANCA o DIVERGE, quindi senza quella marcatura non ti
arriverebbe per nessuna strada.

**Che cosa conviene leggere, e in che ordine.** `docs/guide.md`, che è l'indice del resto: il suo
elenco porta dieci documenti invece di cinque, la tabella «Quale strumento, e quando» risponde a
quattro situazioni in più — decidere quanti repo aprire, concedere o togliere a qualcuno l'accesso
ai file cifrati, ogni quanto rifare i controlli, far partire i giri da soli su un server (tre righe
nuove, e la quarta è la riga dello scheduler riscritta) — e la sezione
«Che cosa questa versione del kit non copre» si è accorciata di due voci, perché quelle due
domande adesso hanno una risposta. Da lì si scende al documento che serve.

**Tre cose che scoprirai se cabli la pipeline sotto uno scheduler**, e che stanno con la loro
meccanica in `docs/hosting.md` e `docs/ingestion.md`:

1. **Il clone su cui gira il job va sbloccato.** Su un clone bloccato il primo file di un dominio
   cifrato è un blob binario, e il giro non si ferma con un messaggio: muore con un traceback.
2. **La cartella di stato della pipeline va aggiunta al `.gitignore` del function repo.** Il
   `.gitignore` che il template spedisce non la contiene, quindi dopo il primo giro il working
   tree risulta sporco e il review gate si rifiuta di partire.
3. **Il job scrive su un branch suo**, e il merge in `main` lo fa una persona passando dal gate.
   Spingere diritto su `main` chiederebbe di saltare il gate proprio sui commit che il gate
   classifica come human.

## 2026-09-11 (centosedicesimo giro: la guida d'uso del kit)
### La guida d'uso del kit vive in `docs/`, e i tuoi repo ne ricevono il rimando

**ISTANZE.** Fino a questo giro il kit ti consegnava l'impianto — come si istanzia, come si
onboarda una persona, come si aggiorna un'istanza, come gira il review gate — e non l'uso
quotidiano: che cosa siano i tre strati, come un file entra e diventa conoscenza, come si deriva
una pagina curata da un originale, che cosa vuol dire ciascuno dei termini che il kit usa. Quel
materiale non era scritto in nessun posto che tu ricevessi. Da questo giro sta in `docs/`, in
cinque documenti: `docs/guide.md` (da dove si comincia, e in che ordine si legge il resto),
`docs/model.md`, `docs/flow.md`, `docs/curation.md` e `docs/glossary.md`.

**Che cosa devi rifare sulla tua istanza**, e sono quattro cose.

1. **Il `README.md` del tuo repo umbrella ha un blocco normativo nuovo**, «La guida d'uso del
   kit», che manda chi lavora nei tuoi repo a quella cartella. `scripts/template-check` te lo
   segnala come `MANCA BLOCCO` finché non lo riporti.
2. **Il tuo `onboarding.md` è indietro.** La versione nuova, `2026-09-11`, porta due cose che
   prima il documento chiedeva senza dire come: l'installazione di `gpg` e `git-crypt` fra i
   prerequisiti di piattaforma, e al passo 4 il comando che genera una chiave **con** la
   sottochiave di cifratura, la trappola che la fa nascere senza, che cosa succede alla
   passphrase e come si esporta la chiave pubblica. È un documento derivato: si **rigenera** dal
   template, non si corregge a mano.
3. **Aggiungi a mano una riga al `.refs-allow` del tuo repo umbrella** — **ISTANZE (manuale)**,
   perché `.refs-allow` non è un blocco normativo e niente te lo consegna da solo:

       docs/guide.md  # la guida d'uso del kit, nel repository da cui il kit si installa: non e' un file di questo repo

   Senza quella riga, il blocco nuovo del `README.md` nomina un path che nel tuo repo non
   esiste, e `scripts/refs-audit` lo conta come avviso: il tuo giro di aggiornamento non arriva
   più a `0 avvisi`, che è la soglia che il kit ti ha insegnato a usare.
4. **Se rigeneri la skill `<org>-block` dal template**, ci trovi una sezione nuova su
   `ingest-audit` — lo strumento che dice che cosa di un repo non è ancora entrato nella kb — con
   i suoi esiti spiegati uno per uno. Non è un controllo pre-commit e non è obbligatoria: la
   stessa spiegazione viaggia in `docs/`, quindi se non rigeneri quella skill non perdi niente.

**Due righe che cambiano quello che leggi, e non chiedono nessuna azione.** Il `README.md` di
questo repository dichiara che l'**interrogazione con provenienza** — fare una domanda alla tua
base di conoscenza e ottenere una risposta che cita le note da cui viene — non è costruita, né
qui né altrove: chi la cercava sapeva di non trovarla, ma non sapeva se stesse cercando male. E
il `CLAUDE.md` del template di function repo non dice più che lo script che verifica il
watermark di copertura «non è distribuito con questo repo»: lo nomina, `ingest-audit`, e dice
che viaggia col kit. Quella riga arriva solo alle istanze nuove, perché non è normativa: se il
tuo `CLAUDE.md` porta ancora la frase vecchia, lo strumento ce l'hai lo stesso.

