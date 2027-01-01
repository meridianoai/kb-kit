---
name: update
description: >-
  Porta un'istanza che esiste già, costruita con una versione vecchia del kit, allo stato della
  versione installata adesso: un'istanza di org (umbrella e function repo), una kb personale
  (la radice e i tier clonati sotto, con o senza overlay) o un tier da solo.
  Riconosce che cosa è la kb e da quale versione viene, verifica che il kit sia aggiornato col
  gesto del suo canale, legge le voci del changelog da quella versione in poi, fonde i file del
  template tenendo ciò che l'istanza ha scritto di suo, e porta ogni repo all'esito atteso dallo
  strumento di confronto, fino a `main` (nel rigoroso attraverso il gate, nel semplice con una PR). Per un'istanza di org fa scegliere
  prima il profilo d'uso, semplice (il default) o rigoroso, e ce la porta con `update-instance`. La procedura resta in
  `docs/updating.md`, che vale dove i due testi divergono: la skill la esegue, e per i comandi della fusione rimanda a lei. Non tocca cifratura, credenziali né chiavi senza conferma.
when_to_use: Quando qualcuno ha aggiornato il plugin del kit (o il clone) e dice «aggiorna questa kb al kit nuovo», «porta l'istanza alla versione nuova», «template-check dice che sono indietro»; quando un'istanza esce con divergenze dopo un aggiornamento del kit; quando una kb personale o un suo tier, costruiti o adottati mesi fa, vanno riallineati. NON per creare un'istanza o un function repo che non esiste (quella è la skill di istanziazione, `kb:setup`), NON per accendere la cifratura (secondo stadio), NON per far entrare materiale (quella è la skill di triage).
---

# kb:update

Aggiornare un'istanza è una procedura scritta, e resta scritta dove sta: `docs/updating.md`
per chi possiede l'istanza, e, in un'istanza di org rigorosa, `clone-update.md` dell'umbrella per
ogni clone, compreso quello di chi aggiorna (un'istanza semplice quel file non lo riceve). Questa
skill la esegue al posto di una persona nella parte meccanica, e si
ferma dove serve una persona: la scelta del profilo d'uso, una voce del changelog che chiede un
gesto suo, un conflitto fra
un cambio del kit e un testo dell'istanza, la cifratura, le chiavi, il forge. Lo strumento che
decide se l'istanza è arrivata non è questa skill: è `template-check`, e la skill non dichiara
finito niente che lui non dica a zero, salvo la riga attesa di un function repo che cifra `log.md` (passo 5).

## Da dove gira

**Da una sessione aperta nella radice dell'istanza**: l'umbrella per un'istanza di org; la
radice per una kb personale che ne ha una, cioè l'umbrella personale con i tier clonati sotto; il
repo del tier per un tier che una radice sopra non ce l'ha, compreso il tier capofila di una kb
senza radice. Un'istanza con una radice tocca più repo, e quali lo sa prima di cominciare
(l'umbrella e i repo clonati sotto di lui): è il caso che il `CLAUDE.md` della radice ammette da una sessione sola (nel rigoroso lo dice la sezione
«Da dove si lavora», e nel semplice vale lo stesso), **a condizione** di leggere il `CLAUDE.md` e la
skill operativa di ogni repo prima di scriverci, più le regole di `.claude/rules/` che quel
`CLAUDE.md` chiede di leggere prima e che il repo ha già, e di dirlo nella voce di journal di quel
repo. Da una sessione nella radice la skill operativa di un repo clonato sotto non si invoca: se
ne legge il file `SKILL.md`.

### Come trova il kit, cioè gli strumenti

Gli strumenti vogliono un **clone git** del kit, non la copia che la sessione carica dal
plugin, che è una cache estratta. I due canali:

- **plugin**: il clone è quello della marketplace, `<config>/plugins/marketplaces/kb-kit`, dove
  `<config>` è la cartella di configurazione di Claude Code (di solito `~/.claude`). Gli strumenti
  sono `<config>/plugins/marketplaces/kb-kit/scripts/`;
- **clone tuo**: la skill è un link nella cartella delle skill dell'utente che punta dentro il
  clone, e gli strumenti sono `<realpath della directory di questa skill>/../scripts/`.

Lo dice il path **reale** della directory di questa skill: sotto `plugins/cache/kb-kit/kb/<versione>/`
è il plugin, e quella `<versione>` è quella delle skill caricate; altrove è un clone.

## Passo 1 — che cos'è questa kb, e da quale versione viene

Si misura, non si chiede.

- **Il profilo, e quali repo.** La regola che dice che cos'è una cartella sta in `template-check`
  e non si ricopia qui: lanciato senza `--template`, la prima riga che stampa è `(template
  dedotto: <template>; ...)`. Si chiede per la radice e per ogni sottocartella che ha un proprio
  `.git`, con il ciclo del passo 2 di `docs/updating.md` (un glob muore in zsh su una cartella
  senza sottocartelle). La radice risponde uno di tre profili:
  - «org-annex/umbrella»: l'umbrella di un'org. I suoi repo sono le sottocartelle che rispondono
    «org-annex/function-repo» e che il `.gitignore` dell'umbrella elenca;
  - `personal-umbrella`: la radice di una kb personale. I suoi repo sono le sottocartelle che
    rispondono `personal-tier` e che `triage.json` della radice dichiara, **con o senza
    `index.md`**: un tier senza overlay è un repo come gli altri, e si aggiorna. Le
    organizzazioni sotto la stessa radice non sono tier: hanno un aggiornamento loro, da una
    sessione nella loro radice, e quelle nella cartella delle organizzazioni il ciclo non le
    elenca nemmeno, perché stanno un livello più in basso;
  - `personal-tier`: un tier che sopra non ha una radice, compreso il capofila di una kb senza
    radice. Il repo è uno solo: i tier affiancati non si aggiornano da qui, ciascuno ha il proprio
    giro. Un tier così che ha un `index.md` non risponde `personal-tier`: lo strumento si ferma,
    perché senza una radice sopra non lo distingue da un function repo, e allora si conferma con
    chi aggiorna e si confronta con `--template personal-tier`.

  **Una radice personale nata prima del suo template** non ha l'hook di avvio
  (`.claude/hooks/session-routing.py`) da cui lo strumento la riconosce, e risponde
  `personal-tier` o si ferma; i tier sotto di lei, con un `index.md`, si fermano anche loro. Il
  segno che non è un tier sono i repo clonati sotto di lei, e che non è un umbrella di un'org è che
  nessuno di loro risponde «org-annex/function-repo» (un umbrella di un'org rigoroso a cui mancano
  `onboarding.md` e `clone-update.md`, e che non porta `.kit-profile`, si presenta allo stesso modo,
  e i suoi function repo lo tradiscono; uno del profilo semplice quei due file non li ha per
  costruzione, e lo strumento lo riconosce da `.kit-profile`): lo si mostra a chi aggiorna, gli si propone `personal-umbrella` per la radice, e dopo che il passo 5 ha portato l'hook nella radice
  il profilo dei repo sotto si richiede, e risponde `personal-tier`.

  Una sottocartella con un proprio `.git` che la radice non dichiara, o che risponde un profilo
  diverso da quello che la radice aspetta (per esempio un umbrella di un'org clonato direttamente
  sotto una radice personale), non si aggiorna in questo giro, e si dice: lo strumento deduce dalla
  posizione, quindi un repo qualunque clonato lì sotto risponderebbe come uno della radice; se lo strumento si ferma con «template non deducibile», si mostra il
  messaggio a chi aggiorna e si chiede quale template vale, perché la riga che lo forza
  (`--template`) è una scelta sua. La guida del tier è `templates/personal-tier/README.md` del kit,
  quella della radice personale `templates/personal-umbrella/README.md` (con `docs/adoption.md` per
  un albero nato prima del kit). Un repo che la radice dichiara e che non è clonato qui (una riga
  del `.gitignore` dell'umbrella di un'org, una voce di `triage.json` di una radice personale)
  **non si aggiorna da qui**: si dice, col suo nome, nel rapporto finale. In un'istanza di org
  `update-instance` fa lo stesso: aggiorna l'umbrella e i function repo clonati, nomina quelli che
  mancano e con `--apply` esce 1, e ciascuno di quelli lo aggiorna poi chi lo ha clonato, con lo
  stesso profilo (e, sulla strada col manifest, con lo stesso manifest).
- **Da quale kit vengono i suoi file**, repo per repo: il commit del kit che il repo nomina
  nell'oggetto di un suo commit, il più recente che finisca con `kit (<commit>)`
  (`setup-instance` lo scrive alla nascita, questa skill alla chiusura), o con `kit (<commit>) (#<n>)`,
  che è lo stesso oggetto dopo un merge `squash` della PR, quello che il forge scrive col numero in coda:

  ```sh
  git -C <repo> log --format=%s | grep -oE 'kit \([0-9a-f]{7,40}\)( \(#[0-9]+\))?$' | head -1 | sed -E 's/^kit \(([0-9a-f]+)\).*/\1/'
  ```

  Con `-C <repo>` per ogni repo, anche dalla radice dell'umbrella: senza, il comando risponde
  l'ancora dell'umbrella anche per un function repo che ne ha una sua, diversa, come uno aggiunto
  dopo con `--add-function`. Un oggetto `kit (<commit>, con modifiche locali non committate)`, che
  `setup-instance` scrive da un clone del kit sporco, non è un'ancora, perché i file non vengono da
  quel commit, e la forma non lo prende.

  È l'**ancora** `A`, il solo commit, senza parentesi: dice da quale kit vengono i file adesso, ed
  è il punto da cui partono la fusione del passo 5 e la lettura del changelog del passo 4. Questa
  skill scrive il proprio oggetto solo al passo 7, dopo aver letto il changelog al passo 4, quindi
  anche un'ancora di allineamento dice fin dove le voci sono state lette. Un tier fatto a mano o
  un'istanza nata prima di `setup-instance` un'ancora non ce l'hanno: allora la base della fusione
  si cerca file per file al passo 5, e il secondo elenco del passo 4 comprende tutte le voci
  `ISTANZE` del changelog; in un'istanza di org lo strumento della fusione dice un punto di partenza
  più vicino (passo 4).

- **Il profilo d'uso, in un'istanza di org**: il valore di `.kit-profile` di ogni repo, umbrella e
  function repo (`cat <repo>/.kit-profile`; un repo nato prima dei profili non ha il file). Il
  valore è **uno per istanza**, e a verificarlo è questa skill, che attraversa tutti i repo:
  `template-check` ne guarda uno per volta e non lo vede. Se due repo dichiarano valori diversi
  ci si ferma, prima di scrivere qualunque cosa, e si dice a chi aggiorna quale repo dichiara che
  cosa: lo stesso controllo lo fa `update-instance` (sezione qui sotto), che esce 2 elencandoli.
  Le kb personali non hanno la dichiarazione.

- **Come è nato ogni repo, in un'istanza di org, e quindi quale strada vale.** Si chiede allo
  strumento, prima di scrivere un manifest, che serve a una sola delle due strade:

  ```sh
  python3 <clone>/scripts/update-instance <umbrella> --status
  ```

  Non vuole un manifest e non scrive niente. Per l'umbrella e per ogni function repo clonato dice
  la nascita (`da setup-instance`, cioè con un commit `Istanza dal template ... del kit (<commit>)`,
  oppure `a mano`), l'ancora, il profilo dichiarato, e in fondo la riga `Strada:` col comando.
  **Col manifest** se tutti i repo sono nati da `setup-instance`: è la strada della sezione qui
  sotto. **File per file, senza manifest** se anche uno solo è nato a mano, o da un kit con
  modifiche locali: lo strumento col manifest rifiuterebbe l'istanza intera, quindi il manifest non
  si scrive, e la fusione la fa lo stesso strumento con `--file-by-file` (passo 5). Se un clone è superficiale non indica
  nessuna delle due: si lanciano i comandi che stampa, e poi di nuovo `--status`. Senza manifest
  i repo sono quelli del clone: un function repo è una sottocartella che è un repo, che il
  `.gitignore` dell'umbrella ignora e che porta un segno del template (`.kit-profile`, la regola
  `repo-declarations.md`, un `CLAUDE.md` o `AGENTS.md` coi blocchi del kit, o `index.md` accanto a
  `log.md`). Un altro repo clonato lì sotto, o uno il cui `.git` git non legge, lo strumento lo
  nomina, dice perché lo lascia fuori, e non lo tocca: con `--apply` l'uscita è 1, e va nel
  rapporto. Le cartelle che il `.gitignore` dell'umbrella nomina con una riga che finisce con la
  barra (`<nome>/`) e che qui non ci sono, o sono vuote, o sono un link, o hanno un `CLAUDE.md` senza essere un
  repo, lo strumento le stampa, e se sono function repo non clonati questo giro non li aggiorna:
  vanno, col loro nome, nel rapporto. Una riga scritta senza la barra non la riconosce. Un repo coi segni di un
  function repo che sta un livello più sotto (`repos/<nome>`), o che è un link, se git lo legge lo nomina e non lo
  aggiorna: se è dell'istanza si clona nella radice dell'umbrella, col suo nome nel `.gitignore`, e si rilancia.

- **L'archivio, in ogni kb**: se un function repo, l'umbrella di un'org o un tier personale non ha
  `.kit-archives`, chiedi a chi possiede la kb dove stanno documenti, immagini, registrazioni ed
  esportazioni, e non lo deduci da ciò che trovi nei file. Ne serve almeno uno, e possono essere più di uno;
  come si sceglie lo dice `docs/organization.md`, «Gli archivi». La risposta la scrivi nel file del template,
  al posto di `archive: <archive>`, o in `archives` del manifest se l'istanza ne usa uno. Senza una risposta il
  file non si scrive, `template-check` continua a dire `MANCA .kit-archives`, e la domanda va nel rapporto. La radice
  di una kb personale non tiene materiale e non ha il file. **Prima di scrivere il file, cerca chi aggiunge binari a quel
  repo senza una persona davanti**: un job che salva gli allegati, uno script che genera immagini. Dal giorno della
  dichiarazione il suo commit si ferma. Li fa vedere `git log --since=3.months --diff-filter=A --name-only --format='== %an, %s'`.
  Se ce n'è uno, prima lo si porta a scrivere in un archivio, o il repo dichiara dopo: lo decide chi possiede la kb. **Gli originali che il repo ha già in git
  restano dove sono** e nessun commit si ferma per loro: come si portano fuori, quando lo decide chi possiede
  la kb, sta in `docs/updating.md`, «Portare fuori da git gli originali che ci sono già». Lì c'è anche che
  cosa cambia nel `.gitignore` di un tier personale: quello vecchio nasconde i documenti senza dirlo.

**Verifica**: ogni repo che dici di aggiornare risponde a `git -C <repo> rev-parse --show-toplevel`
con la propria cartella, per ciascuno hai scritto l'ancora o che non ce l'ha, e, in un'istanza di
org, il profilo che dichiara o che non ne dichiara nessuno e la strada che `--status` ha stampato.

## Il profilo d'uso: si sceglie prima di toccare qualcosa

Vale per un'istanza di org (le kb personali non hanno profili d'uso). Il kit ha due profili: il **semplice**, il default, e il **rigoroso**. Un'istanza nata prima dei profili è
rigorosa e non dichiara niente, e **al suo primo aggiornamento passa al semplice, salvo che
dichiari il rigoroso**. Chi aggiorna può non sapere niente di tutto questo: glielo dici tu, qui,
prima di scrivere qualunque file.

- **Se tutti i repo dichiarano lo stesso valore**, quella è la risposta, e non la richiedi. Se ne
  dichiara solo una parte, quel valore vale anche per gli altri, che lo ricevono, e lo dici.
- **Se nessuno lo dichiara**, mostri a chi aggiorna, per intero, il testo che stampa

  ```sh
  python3 <clone>/scripts/update-instance --explain
  ```

  dove `<clone>` è il clone degli strumenti (sezione «Come trova il kit»): dice in parole semplici
  che cosa cambia passando al semplice (chi unisce, quali file spariscono, che cosa fa il forge) e
  che cosa vuol dire restare rigorosi. Poi gli chiedi quale sceglie, con il **semplice come
  risposta di default**; il rigoroso si sceglie rispondendo «rigoroso», e allora la dichiarazione
  la scrive lo strumento (`--profile strict`), oppure scrivendo **e committando** `profile: strict`
  in `.kit-profile` di ogni repo prima di aggiornare (lo strumento non lavora su un repo con
  modifiche non committate). **Senza una risposta non
  scrivi niente**: né la dichiarazione, né un altro file di questo giro.

La risposta, «semplice» o «rigoroso», la porti nel rapporto del passo 9. **Il cambio di regime sta
anche nel changelog**, in una voce `ISTANZE` del giro che ha introdotto questo passo: chi aggiorna
senza leggere le voci cambia profilo lo stesso, ed è la ragione per cui la domanda la fai tu.

**Il passaggio lo esegue `update-instance`**, uno strumento del kit, per le istanze di org nate da
`setup-instance` (ogni repo ha un commit `Istanza dal template ... del kit (<commit>)`). Ricostruisce
l'istanza com'era quando il kit l'ha toccata l'ultima volta e come nascerebbe oggi nel profilo
scelto, dallo stesso manifest, e applica alla copia la differenza fra le due con una fusione a tre
vie, file per file: un'istanza che non ha scritto niente di suo arriva **allo stesso stato di una
nuova**, salvo la voce di nascita del journal, che resta la sua, e `.gitattributes`, che si propone e non si scrive; il
testo che l'org ha scritto resta. **Per la fusione il manifest serve solo se al passo 1 `--status` ha
risposto «Col manifest»**: per un'istanza nata a mano non si scrive, e si va avanti senza (passo 5). È il
file coi valori con cui `kb:setup` ha costruito l'istanza. Se chi aggiorna ha ancora quello della nascita, si usa quello;
se no lo scrivi tu dai file dell'istanza (il nome e lo slug dell'org e l'org sul forge nel
`README.md` e nel `CLAUDE.md` dell'umbrella, nodo e firma nella sezione «Node ownership» e nelle
convenzioni, le funzioni con perimetro, audience e content owner nel `CLAUDE.md` di ciascun
function repo, l'owner e i ruoli nell'access matrix, la data nel commit di nascita), con le chiavi
che `setup-instance` documenta in testa al proprio file. Le chiavi nuove del semplice
(`maintainers`, chi unisce la classe protetta; `kb_kit_repo`, `kb_kit_ref`, `kb_kit_private`, solo
per un kit che non è il repository di distribuzione pubblico) le **chiedi** a chi aggiorna, mai
dedotte. Lo strumento **verifica il manifest** prima di scrivere: ricostruisce la nascita di ogni
repo e la confronta col commit di nascita, file per file. Se non coincide, esce 2 dicendo quali file
differiscono: un valore è sbagliato, e le righe nuove del kit lo porterebbero nei file. Lo correggi
e rilanci, finché passa.

**Col manifest lo strumento ricostruisce l'istanza intera, e la rifiuta intera** (uscita 2, prima di
scrivere) se anche un solo repo non è nato da `setup-instance` (un repo fatto a mano, o nato prima
dello strumento): è il caso che `--status` dice al passo 1, prima di arrivare qui, e allora il
passaggio di **tutti** i repo lo fa lo stesso strumento senza manifest, con `--file-by-file` (passo
5). Un function repo del manifest che non è clonato sotto l'umbrella non lo ferma: lo salta, lo
nomina e con `--apply` esce 1. Una cartella con quel nome che non è un repo suo lo ferma ancora, e
lo ferma una funzione del manifest che l'umbrella non ha mai avuto (il suo `.gitignore` non la
nomina): quella la apre `kb:setup`, non un aggiornamento.

## Passo 2 — il kit è aggiornato?

Il gesto e il confronto sono quelli del passo 1 di `docs/updating.md`, e non si ricopiano. In
breve: sul canale plugin la versione di `claude plugin list` per `kb@kb-kit`, quella nel path
reale di questa skill e quella nell'oggetto dell'ultimo commit del clone della marketplace
(`git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s`) devono coincidere; poi
`git -C <clone> ls-remote origin HEAD` contro `git -C <clone> rev-parse HEAD` dice se a monte c'è
una versione più nuova. Su un clone tuo, `git fetch` e `git status -sb`.

**Se non coincidono o il kit è indietro, si dice il comando e ci si ferma**: `claude plugin
update kb@kb-kit` (poi `/reload-plugins`, o una sessione nuova, perché questa ha caricato le
skill di prima), oppure `git pull` sul clone tuo. Mai `git pull` sul clone della marketplace:
porta avanti gli strumenti e non le skill, e niente lo segnala.

## Passo 3 — prima di toccare qualcosa

- **Ogni repo pulito, su `main`, allineato al remoto**: `git status --porcelain` vuoto,
  `git fetch` e nessun commit di differenza col `main` del remoto. Un repo sporco può voler dire che
  qualcuno ci sta lavorando adesso: non si scrive, si chiede. Se è un aggiornamento interrotto, si riprende
  come dice «Un giro interrotto dopo `--apply`», al passo 5. Lo è anche un repo pulito in cui `git stash list` nomina
  «aggiornamento interrotto». Un branch che porta già commit `Allineamento al kit (…)` lo è solo se chi aggiorna lo conferma:
  come si chiede lo dice il punto sul branch, qui sotto.
- **La misura di partenza**: il confronto del passo 5 e i controlli del passo 6, lanciati su `main` con gli strumenti del
  kit nuovo, prima di toccare qualcosa. Del confronto servono l'elenco delle voci manuali (passo 4)
  e quello di ciò che il passo 5 deve portare a zero. Dei controlli del passo 6, un rilievo che c'è
  già non l'ha portato l'aggiornamento: si riporta a chi aggiorna, che decide se toglierlo in questo
  giro o in uno a parte (passo 6), e non si corregge di nascosto dentro questo lavoro.
- **Un branch per repo**, con la convenzione dell'istanza (in un'org rigorosa `u/<github-username>`,
  come dice il `CLAUDE.md` dell'umbrella; in una semplice `u/<github-username>/<slug>`, nato da
  `main` di adesso; su un altro forge è lo username di quel forge, e senza un forge il nome che chi aggiorna usa già nei
  propri branch o voci di `log/`, o uno che sceglie, sempre ridotto a lettere senza accento, cifre e trattini singoli, mai in
  testa o in coda; in una kb personale, quella che il repo dichiara, che per un tier può
  essere il prefisso della chiave `branch` della sua voce in `triage.json`, seguito da un nome
  scelto per questo giro, e se non ne dichiara nessuna si lavora su `main`). **Vale la convenzione
  che l'istanza ha all'inizio del giro, anche quando il giro la cambia**: un'istanza rigorosa che
  passa al semplice lavora ancora su `u/<github-username>`, perché il suo gate rivede quel branch.
  Se quel branch c'è già, in locale o sul remoto, non se ne apre uno nuovo accanto (git non ammette
  `u/<github-username>/<slug>` finché esiste `u/<github-username>`): prima si guarda se porta
  commit che `main` non ha, dopo un `git fetch`, con `git log --oneline
  refs/heads/main..refs/remotes/origin/u/<github-username>` e, se il branch c'è anche in locale, con `git log --oneline
  refs/heads/main..refs/heads/u/<github-username>`. Se uno dei due ne stampa, è lavoro di qualcuno non ancora unito: non
  si scrive, si chiede. Vale anche per i commit `Allineamento al kit (…)`, che possono essere di un collega che sta aggiornando
  adesso: solo se chi aggiorna conferma che sono del suo giro interrotto si passa a quel branch e si riprende da lì.
  Un errore (il branch non c'è da quel lato) non è «niente»: vale l'altro comando. Se nessuno dei due stampa commit, si passa a quel branch e lo si porta a `main` di adesso
  (`git switch --no-overwrite-ignore u/<github-username>`, poi `git merge --ff-only --no-overwrite-ignore refs/heads/main`: lanciato restando su `main`,
  il merge non sposta niente; se uno dei due rifiuta e nomina un file, quello sta solo su questo disco: non si va avanti, e che cosa farne lo decide chi aggiorna). Da solo il merge non dice se il branch porta commit non uniti: su un
  branch che è `main` più dei commit risponde «Already up to date» ed esce 0. In un'istanza che è semplice, o lo
  diventa, dopo il merge dell'aggiornamento quel branch si chiude col passo 8; in una che resta rigorosa resta.
- **La storia del kit, che serve al passo 5.** Il clone della marketplace è superficiale
  (`git -C <clone> rev-parse --is-shallow-repository` risponde `true`) e non porta le versioni
  vecchie dei template. Le prime quattro righe della ricetta del passo 3 di `docs/updating.md`,
  letta nel clone degli strumenti (`<clone>/docs/updating.md`), clonano il kit intero in una
  cartella temporanea fuori dall'istanza, senza toccare il clone del plugin, e fissano `H` (i file
  di lavoro della fusione), `K` (la cartella con la storia, che i passi 4 e 5 usano) e `N`, la
  versione installata, quella degli strumenti con cui il passo 5 confronta: si eseguono come sono
  scritte lì, compreso il caso di chi ha già un clone suo con la storia, e non si ricopiano qui.
  **Verifica**: `git -C "$K" cat-file -e "$N^{commit}"` esce 0. Se non si può clonare (niente rete, niente accesso), il passo 5 resta a
  metà: si dice, e ci si ferma prima della fusione.

## Passo 4 — il changelog: due elenchi, nessuna data

Il changelog è quello della versione installata, `git -C "$K" show "$N:CHANGELOG.md"`, e non il
file nella cartella di `K`, che può essere più avanti di `N`. Una **voce** è una sottosezione `###` che porta
il marcatore `ISTANZE`, oppure il corpo diretto di un giro `##` quando il marcatore sta lì, prima di
ogni `###`. Per ogni repo si leggono le voci di due elenchi, e nessuno dei due si calcola da una
data:

1. **le voci `ISTANZE (manuale)` che `template-check` stampa** sotto la riga `Nota: <n> voce/i
   ISTANZE (manuale)` nella misura di partenza del passo 3 su quel repo: tutte quelle e nessun'altra.
   Il segno `.changelog-seen` lo applica lo strumento, non tu: se il repo ce l'ha, lo strumento
   stampa le voci scritte nel changelog sopra quella del segno; se non ce l'ha, le stampa tutte,
   anche quelle che il changelog aveva prima che l'istanza nascesse;
2. **le voci marcate `ISTANZE`, manuali comprese, alle quali `git -C "$K" diff "$A" "$N" -- CHANGELOG.md` aggiunge
   almeno una riga**, con `A` l'ancora del repo (passo 1): sono quelle entrate nel kit dopo il
   commit da cui vengono i file del repo. Se il repo non ha un'ancora, o `git -C "$K" cat-file -e
   "$A^{commit}"` esce diverso da 0 (un commit del repository di distribuzione cercato in un clone di
   sviluppo, o il contrario), si guarda il paragrafo qui sotto; dove nemmeno quello dà un punto di partenza,
   l'elenco è fatto di tutte le voci marcate `ISTANZE` del changelog, manuali comprese.

**Senza un'ancora, in un'istanza di org, il punto di partenza lo stampa `update-instance`.** Si lancia
già qui il piano del passo 5, la forma con `--file-by-file` e senza `--apply`, che non scrive niente. Sotto l'intestazione di
ogni repo senza ancora c'è una riga `changelog:`:

- **`changelog: dal kit <commit> in poi`**: quel commit prende il posto di `A` nel comando del secondo
  elenco, per quel repo solo. È un **limite inferiore, non un'ancora**: dice che i file confrontati arrivano almeno
  a quella versione, non che qualcuno abbia letto le voci di prima. Se resta indietro fa solo leggere
  qualche voce in più. È troppo avanti se qualcuno ha portato a mano dei file da un kit più nuovo, anche con un
  aggiornamento lasciato a metà, senza leggere le voci che li accompagnavano, e i file rimasti indietro non si vedono:
  sono fra quelli che la riga dice di stimare, perché portano testo vostro, o di non aver confrontato, o non ce ne
  sono. Gli hook e il workflow dei controlli non contano, perché il changelog chiede di ricopiarli. A chi aggiorna dici da quale commit parti e
  questo caso: se sa che è successo, o non lo può escludere, si parte dalla versione che conosce, o da tutte le voci.
  Il limite va nel rapporto del passo 9. Se il passo 1 un'ancora l'ha
  trovata ed è `K` a non averla, prima si prova a dare a `K` quel commit (passo 5, `--kit`);
- **`changelog: tutte le voci`**: nessun file lo prova, e l'elenco è quello intero.

Una voce che sta in tutti e due gli elenchi si legge una volta. Ogni voce letta finisce in una di
tre classi, e ne decide la classe il testo della voce, non il titolo. Una voce che chiede più di una
cosa va nella classe più esigente fra quelle che il suo testo tocca: un gesto di una persona conta
più di una verifica, una verifica più di niente.

- **dice soltanto che cosa risponde da oggi uno strumento, o che cosa cambia in un file del
  template**, compreso «ricopia» o «rigenera» un file che il template spedisce: non chiede niente.
  Il cambio del file lo porta la fusione del passo 5;
- **chiede una verifica che puoi fare tu su questo clone**: la fai, e ne riporti l'esito;
- **chiede un gesto di una persona** (una decisione, un account, una chiave, il forge, un comando
  su ogni clone): la porti a chi aggiorna **per intero**, col testo della voce e non col titolo, e
  aspetti la sua risposta.

Tre casi che il testo di una voce non scioglie da solo. Una voce che vale a una condizione che qui
non c'è, o che chiede un gesto che questo aggiornamento fa già (aggiornare il kit, portare un file),
non chiede niente. Una voce che chiede un comando «su ogni clone» è una verifica su questo clone, e
per gli altri cloni un gesto di una persona, che il passo 8 porta a chi ce l'ha.

**La voce sul journal in `log/` si applica repo per repo, e in un repo che cifra il journal in due
tempi.** Se un function repo cifra `log.md` lo dice git (`git -C <repo> check-attr filter -- log.md`
risponde `git-crypt`, o `git-crypt-<nome>` per una chiave con nome):

- **un repo che non lo cifra passa subito**: la voce di journal di questo aggiornamento è già un
  file di `log/` (passo 7), e nel manifest delle skill, `triage.json`, dove l'istanza ne ha uno, la
  voce di quel repo prende `"journal": "log/"`; nel suo `agent_writable`, se c'è, entra
  `log/` ed esce `log.md`, che non riceve più voci;
- **un repo che lo cifra passa solo insieme alla riga che cifra le voci**, `log/*.md`, nel suo
  `.gitattributes`: la propone il passo 5, e la scrive chi aggiorna dopo il suo sì. Se la riga entra
  nel commit di questo aggiornamento, la voce di journal va in `log/` e la voce di `triage.json`
  prende `"journal": "log/"`, e dal suo `agent_writable` esce `log.md`, se c'è; se non entra, la voce di
  journal va in coda a `log.md` e `triage.json` resta com'è, perché un file di `log/` finirebbe sul
  remoto in chiaro. In tutti e due i casi in `agent_writable` non entra `log/`: i file cifrati li scrive
  chi ha la chiave, dal clone sbloccato.

A chi aggiorna dici quante voci aveva ciascun elenco e quante chiedevano un gesto. **Ogni voce che
chiede un gesto di una persona, di tutti e due gli elenchi e manuale o no, finisce nel rapporto del
passo 9 col suo testo**: il commit di allineamento del passo 7 sposta l'ancora oltre di lei, e al
giro dopo il secondo elenco non la ristampa più; il primo la ristampa solo se è manuale e
`.changelog-seen` non è stato scritto.

## Passo 5 — i file del template, fino a zero divergenze

Il confronto si lancia **su ogni repo dell'istanza**, con le forme del passo 2 di
`docs/updating.md` (`--template umbrella`, `--template function-repo`, `--template
personal-umbrella`, `--template personal-tier`), col template che il passo 1 ha dedotto per quel
repo. Il suo output è l'elenco di ciò che resta, e si legge con le regole che quel
passo scrive: che cosa conta come divergenza, quali `Nota` contano, che cosa vuol dire un'uscita 3.

**Prima di scrivere in un function repo**, se ne leggono il `CLAUDE.md`, la skill operativa e le
regole di `.claude/rules/` che quel `CLAUDE.md` chiede di leggere prima (la condizione della
sezione «Da dove gira»): la fusione è la prima scrittura.

**Un'istanza di org nata da `setup-instance` si fonde con `update-instance`**, in tutti e due i
profili e non solo al passaggio: prima il piano, che non scrive, poi lo stesso comando con
`--apply`, dalla radice dell'umbrella, con `K` del passo 3 e il manifest della sezione sul profilo:

```sh
python3 <clone>/scripts/update-instance <manifest.json> . --kit "$K" [--profile simple|strict]
python3 <clone>/scripts/update-instance <manifest.json> . --kit "$K" [--profile simple|strict] --apply
```

`--profile` solo se i repo non dichiarano un profilo, con la risposta di chi aggiorna. Il piano
dice, file per file, che cosa scrive, che cosa toglie, che cosa fonde e che cosa lascia a una
persona; lo mostri a chi aggiorna prima di `--apply`. Lo strumento scrive i file e non committa.
Dopo, quello che stampa si tratta così:

- `conflitto`: il file porta i marcatori `<<<<<<< istanza`, `||||||| base`, `=======`,
  `>>>>>>> kit`, e si risolve con le regole dei conflitti più sotto;
- `tieni`: un file che il profilo scelto non riceve (un file del solo rigoroso, passando al
  semplice) in cui l'org aveva scritto: resta il **solo testo dell'org**, e lo mostri a chi
  aggiorna, che decide dove metterlo;
- `mostra`: `.gitattributes`, che lo strumento non scrive mai: il testo proposto sta nel file che
  nomina, e si scrive solo dopo averlo confrontato con la copia e avuto il sì di chi aggiorna. Una
  riga dell'istanza che cifra una cartella, e che il template non porta, la proposta la tiene e
  la nota la nomina: toglierla è una decisione di chi possiede il repo. La cartella delle proposte
  lo strumento la lascia: la cancelli quando non serve più;
- **«ATTENZIONE: da decidere PRIMA di unire»**: il `.gitattributes` di quel repo non cifra un nome che
  per i testi del kit dice un file cifrato, di solito `*.confidential.*`, o git non ha
  saputo dirlo, e la riga lo dice. Lo porti a chi aggiorna prima del
  commit, insieme alla proposta se c'è: o la riga entra nello stesso aggiornamento, o finché manca nessun file
  prende quel nome. Guarda pochi nomi campione alla radice del repo, non dentro le cartelle che hanno un `.gitattributes` loro;
- `ostacolo`: un file che lo strumento non potrebbe scrivere (un file o una cartella che git non versiona dove il
  kit vuole il suo, un link nel percorso, una cartella senza il permesso di scrittura). Finché ce n'è uno
  `--apply` si ferma prima di scrivere qualunque cosa: si toglie con chi aggiorna, e si rilancia il piano;
- `nota`: un caso che lo strumento non decide (un `CLAUDE.md` che l'istanza tiene come link, e la nota
  dice in quale file sta il testo a cui portare la differenza; un link cambiato da tutti e due, un file tolto
  dall'istanza che il kit spedisce ancora, una cartella dell'istanza dove il kit vuole un link, come
  `.agents/skills`, un `CODEOWNERS` senza la classe protetta e senza i nomi
  di chi unisce, un file che git non fonde perché lo tratta come binario, un hook o un workflow
  che portava righe vostre e che arriva com'è nel kit): lo porti a chi aggiorna;
- **«non hanno il CODEOWNERS della classe protetta»** (solo verso il semplice): i repo che dopo
  l'aggiornamento restano senza `.github/CODEOWNERS` col blocco della classe protetta, di solito
  perché il manifest non porta `maintainers`. La riga esce già nel piano, senza `--apply`: è lì che
  chiedi i nomi a chi aggiorna, li aggiungi al manifest e rilanci il piano, e lo strumento scrive il
  file insieme al resto. Se te ne accorgi dopo `--apply`, il giro in più si fa dopo il commit
  dell'aggiornamento, perché lo strumento non lavora su repo con modifiche non committate. Dove il repo ha un `CODEOWNERS` suo (alla radice, in
  `docs/`), il blocco va in coda a quello, a mano, come dice la `nota`;
- **«ATTENZIONE: il kit installato ha modifiche locali»**: i file scritti non vengono da un commit
  del kit. Non scrivi l'oggetto `Allineamento al kit (<commit>)`: si riparte da un kit pulito;
- **«ATTENZIONE: non so se il kit installato è più vecchio...»**: la storia data con `--kit` non basta a dirlo (non ha uno dei due commit, o li ha su due rami diversi).
  Prima di `--apply` si aggiorna il kit installato (passo 2), o si passa un clone che ha tutti e due i
  commit. Dove la storia basta, e l'ancora di un repo è di un kit più nuovo, lo strumento esce 2 da sé, su tutte e due
  le strade;
- **«FERMO A METÀ»**, con uscita 1: il sistema ha rifiutato una scrittura che nessun controllo poteva prevedere
  (il disco pieno). La riga dice quali repo sono completi, quale è a metà e quali non toccati: lo si dice a chi
  aggiorna, si toglie la causa, e si riprende come dice «Un giro interrotto dopo `--apply`», qui sotto;
- **«ma template-check esce ...»** accanto a «niente da cambiare» (nel piano): rilanci
  `template-check` su quel repo e guardi le righe. Se dicono un testo che il kit fissa e che l'org
  ha cambiato, si rimette a posto quello; se dicono i marcatori di un conflitto, è stato committato
  senza risolverlo, e si risolve adesso; se dicono file del kit vecchio, l'ancora non descrive i
  file (un allineamento disfatto o parziale), e la fusione di quel repo si fa con la ricetta del
  passo 3 di `docs/updating.md`, con l'ancora di prima data a mano (in fondo a «Un giro interrotto dopo `--apply`»);
- **«Testo vostro in `CLAUDE.md`»** (solo verso il semplice): le righe che l'org aveva scritto nei
  `CLAUDE.md` e nel `README.md` dell'umbrella, che restano. Fra quelle, una sezione che dice da sé
  come una modifica arriva a `main`, o una riga che nomina una persona come chi unisce, **si
  toglie**, perché il blocco «Come si porta una modifica a main» del kit la sostituisce; la proponi riga per riga, e la togli dopo il sì di chi aggiorna.

Senza `--apply` lo strumento esce 0 dopo aver stampato il piano, anche se il piano porta un
conflitto: lo leggi dalle righe, non dall'uscita. Con `--apply`, uscita 0: niente resta a una
persona, e `template-check` esce a zero su ogni repo, o con la sola riga attesa di un function repo che cifra `log.md` (lo strumento lo lancia e ne stampa la riga di
riepilogo). Uscita 1: resta qualcosa di quell'elenco. Uscita 2: si è
fermato prima di scrivere, e dice perché. Uscita 3: nessun profilo scelto, niente scritto. Poi si
prosegue con la verifica in fondo a questo passo, che vale anche qui.

**Un giro interrotto dopo `--apply`** (la sessione caduta, lo strumento ucciso, «FERMO A METÀ»). Vale
sulle due strade. I repo restano con file cambiati e non committati, e lo strumento, rilanciato, si
ferma su «non e' pulito». `git status` non basta a dire di chi è un file: una cartella nuova la mostra in
una riga sola, e un file dell'aggiornamento può portare già una correzione a mano. Quindi non si sceglie
che cosa tenere: si mette da parte tutto, si rilancia, e si riporta il lavoro fatto a mano.

1. Si chiede a chi aggiorna se qualcun altro, o un'altra sessione, sta lavorando adesso in quei repo. Se
   sì, si aspetta che abbia finito. Se in un repo `git status` dice che c'è un merge o un rebase aperto, o
   `git -C <repo> diff --cached --name-only` stampa qualcosa, non viene dallo strumento, che non mette niente in
   staging: si chiede di chi è, e si aspetta che lo concluda o lo tolga dallo staging.
2. In ogni repo sporco, compreso l'umbrella (`.`), si mette da parte tutto. I commit già fatti restano, e i file
   che git ignora non si toccano. Fa eccezione un giro che si è fermato mentre scriveva `.gitignore`: vanno da parte
   anche quelli, e il passo 4 li elenca, insieme alle cartelle dei function repo, che restano dove sono:

   ```sh
   git -C <repo> add -A && git -C <repo> stash push -q -m "aggiornamento interrotto"
   ```

3. Si rilanciano il piano e `--apply`. Un repo che quel giro aveva già completato e committato esce «niente
   da cambiare». Un `ostacolo` su un file nuovo in un path che il repo ignora può essere un resto di quel giro:
   si guarda, e se è il testo del kit si toglie a mano. Si va avanti quando
   `--apply` è arrivato in fondo: esce 0, o 1 senza «FERMO A META'».
4. Prima di committare, in ogni repo si cercano i file che erano cambiati e che adesso sono diversi da com'erano. Si fa
   per ciascuno degli stash «aggiornamento interrotto» che `git -C <repo> stash list` elenca, col suo numero al posto di
   `<n>`: se anche la ripresa si è interrotta sono più d'uno, e il lavoro a mano può stare nel più vecchio. Si lancia
   per tutti prima di riportare qualcosa.

   ```sh
   git -C <repo> add -A &&
     git -C <repo> diff --name-only -z --no-renames 'stash@{<n>}^' 'stash@{<n>}' |
     xargs -0 git -C <repo> -c core.quotePath=false --literal-pathspecs diff --cached --no-renames --name-status -R 'stash@{<n>}' --
   ```

   Ogni riga è lavoro fatto a mano, e si riporta. In un repo che cifra, per primo `.gitattributes`. Prima di riportarla
   si guarda se un commit arrivato dopo il passo 2, per esempio con un pull, ha cambiato lo stesso file: lo dice
   `git -C <repo> diff 'stash@{<n>}^' HEAD -- <file>`, se stampa qualcosa. Ciò che stampa è lavoro di un altro e si tiene, e
   si riporta il resto. Si chiede a chi aggiorna prima di rimettere (`A`) o cancellare (`D`) quel file, e quando i due hanno
   cambiato la stessa riga, lo stesso link o un file che non è testo. Si chiede anche per un file che esce da più di uno
   stash, perché il secondo riportato coprirebbe il primo.

   - `A`, un file scritto: `git -C <repo> restore --source='stash@{<n>}' -- <file>` lo rimette com'era, permessi e
     link compresi;
   - `M` o `T`, un file cambiato: `git -C <repo> diff -R 'stash@{<n>}' -- <file>` dice che cosa era diverso, nel
     testo, nel permesso o nel link, e lo si riporta sul testo nuovo;
   - `D`, un file cancellato: si cancella di nuovo.

   Possono non esserlo il file che lo strumento stava scrivendo quando si è fermato e, se nel frattempo il kit è
   stato aggiornato, i file del kit. Finito un repo, `git -C <repo> reset -q` toglie dallo staging ciò che ci ha
   messo il confronto.
5. Quando chi aggiorna conferma che non manca niente, quegli stash si tolgono, dal numero più alto:
   `git -C <repo> stash drop 'stash@{<n>}'`.

**Non si committa per far ripartire lo strumento.** Quel commit dichiara allineato un repo scritto a metà, e
i file rimasti vecchi passano per testo dell'istanza, senza che il piano o `template-check` li nominino
tutti. Se è già successo, si fondono con la ricetta del passo 3 di `docs/updating.md`, scrivendo `A=<commit>` al posto della
sua riga `A=$(…)`, col commit del kit dell'allineamento di prima, perché da sola prende quello del commit a metà. L'elenco, dal più nuovo, lo dà
`git -C <repo> log --format=%s | grep -oE 'kit \([0-9a-f]{7,40}\)'`: è il primo diverso sotto quello del commit a metà.

**Un'istanza di org che `--status` dice nata a mano si fonde con lo stesso strumento, senza
manifest**, in tutti e due i profili: prima il piano, poi `--apply`, dalla radice dell'umbrella:

```sh
python3 <clone>/scripts/update-instance . --file-by-file --kit "$K" [--profile simple|strict] [--maintainers @chi-unisce,...]
python3 <clone>/scripts/update-instance . --file-by-file --kit "$K" [--profile simple|strict] [--maintainers @chi-unisce,...] --apply
```

È la ricetta del passo 3 di `docs/updating.md` eseguita su tutti i path del template e su tutti i
repo clonati: sceglie da sé il testo del profilo per i file che ne hanno due, toglie da un repo che
passa al semplice i file del solo rigoroso, riconosce la cartella della skill che l'istanza ha
rinominato, e non porta nell'istanza i file che sono la variante di un altro. La skill rinominata
la riconosce dal testo del template che porta, e fra più d'una che lo porta da quella col nome che
la guida prescrive (`<org>-block`, `<org>-<function>-ops`): una skill dell'istanza che del template
non ha niente resta sua, comunque si chiami, e se anche così ne restano più d'una, una `nota` lo
dice e nessuna si fonde. Il piano ha le stesse righe e le stesse uscite della strada col manifest, e si tratta con
l'elenco qui sopra. Quello che cambia:

- **`--kit` vuole la storia intera**: con un clone superficiale del kit lo strumento si ferma
  (uscita 2), perché la base di ogni file si cerca nelle versioni che il template ha avuto. È il
  clone `K` del passo 3, non quello della marketplace, che non si tocca. E si ferma se un repo è già
  allineato a un kit più nuovo di quello installato: fonderlo da qui lo riporterebbe indietro, e
  prima si aggiorna il kit (passo 2). Lo vede se `K` quel commit lo porta: se il piano di un repo
  si apre con «senza un'ancora che la storia del kit abbia» mentre il passo 1 un'ancora l'ha
  trovata, `K` quel commit non lo ha: prima di `--apply` si scaricano i commit nuovi (`git -C "$K" fetch`) e si rilancia;

- **la base**: il template al commit dell'ancora, se il repo ne ha una; se no, per ogni file, la
  versione del template più vicina alla copia. L'intestazione di ogni repo, nel piano, dice quale
  delle due. Una base che non è quella vera sbaglia in due versi: una più vecchia del testo vero
  lascia conflitti in più, che si risolvono con le regole qui sotto; una più nuova fa tenere in
  silenzio il testo vecchio del kit come se fosse dell'istanza, senza un conflitto e a volte senza
  una riga nel piano. Per questo senza un'ancora la base è la versione più vicina alla copia e, a
  parità, la più vecchia; e una riga del kit rimasta indietro così la vede il confronto di questo
  passo solo dove il kit fissa il testo (blocchi normativi, hook, copie verbatim). Senza un'ancora, inoltre, un file che l'istanza aveva tolto apposta torna
  come un file nuovo del kit: il piano marca quelle righe («l'istanza non lo ha…»), e l'elenco si
  mostra a chi aggiorna prima di `--apply`;
- **i segnaposto**: una riga dell'istanza che è la riga del template coi segnaposto sostituiti lo
  strumento la riconosce, e non la tratta come testo vostro. Le righe nuove del kit arrivano coi loro
  segnaposto, e una `nota` per file li elenca: si trattano come dice il paragrafo «I segnaposto che
  le righe nuove portano», più sotto. Dove il kit toglie o cambia una riga così, la riga va via,
  valore compreso: verso il semplice succede al nodo della sezione sul nodo da cui si scrive, che
  il semplice non ha, e a una frase che l'org avesse scritto al posto del segnaposto (la firma dei
  commit «richiesta, tranne…»). Una `nota` per file elenca i valori che dopo l'aggiornamento non
  restano in nessun'altra riga riempita: li mostri a chi aggiorna, che dice se uno serve ancora e
  dove va riscritto. Un valore che un'altra riga porta ancora, come il nome dell'org, non è
  nell'elenco;
- **un function repo con l'overlay cifrato**, cioè uno il cui `.gitattributes` cifra `index.md` o
  `log.md`: la proposta per `.gitattributes` è fusa contro la variante del template per quel caso,
  `.gitattributes-encrypted-overlay`, e non contro il file standard, e porta la riga che cifra le
  voci del journal, `log/*.md`. È una riga `mostra` come le altre: si confronta con la copia e si
  scrive dopo il sì di chi aggiorna. In uno che cifra il solo `index.md` il journal è già in chiaro: la voce va
  in `log/` comunque (passo 4), e le righe del journal che la proposta porta (`log.md`, `log/*.md`) le vuole solo chi
  decide di cifrarlo. In uno che cifra
  `log.md` si scrive **prima del commit**, perché senza quella riga le voci nuove del
  journal andrebbero sul remoto in chiaro; se chi aggiorna dice no, vale la seconda strada del
  passo 4, e in `log/` di quel repo non si scrive niente. Se la riga `mostra` dice che la proposta porta
  dei conflitti (succede con una chiave con nome, contro quella di default della variante), si
  risolvono nel file proposto prima di scriverlo. I file che quel repo cifra lo strumento non li
  legge: escono come `nota` dove il kit li ha cambiati dall'ancora in poi, e sempre dove un'ancora
  non c'è, perché lì non sa se il kit li ha cambiati. Il cambio del kit lo porta a mano chi ha la chiave, dal clone
  sbloccato, un file alla volta, con la ricetta del passo 3 di `docs/updating.md`. Per `log.md` è la
  regola del journal in testa al file, e nessuno strumento segnala che manca;
- **`.github/CODEOWNERS`**, verso il semplice: i nomi di chi unisce la classe protetta si
  **chiedono** a chi aggiorna, mai dedotti, e si passano con `--maintainers`. Lo strumento scrive il
  file, o completa quello che il repo ha già in `.github/` (uno alla radice o in `docs/` resta
  com'è, con la `nota` che dice di aggiungere il blocco in coda a mano); senza, il piano dice «non
  hanno il CODEOWNERS della classe protetta», come sulla strada col manifest. Nel rigoroso
  l'opzione non vale, e lo strumento la rifiuta;
- **l'oggetto del commit** lo stampa lo strumento in fondo: finisce con `kit (<commit>)`, ed è
  l'ancora del giro dopo (passo 7).

La ricetta scritta, che segue, resta il gesto per una kb personale, ed è la spiegazione di che cosa
lo strumento fa su un'istanza di org.

**Il gesto per i file che il template spedisce e l'istanza ha già è la fusione a tre vie**, con
la ricetta del passo 3 di `docs/updating.md`, file per file: la copia dell'istanza, il template
alla **base** (il commit che il repo nomina, passo 1, e se non lo nomina la versione del template
più vicina alla copia, che la ricetta cerca nella storia), il template alla versione installata
`N`. Vale per i markdown (`CLAUDE.md`, il `README.md` dell'umbrella e del function repo, i documenti derivati, `access-matrix.md`, il
profilo, la skill rinominata) e per i dotfile e i file di regole.

**Il `CLAUDE.md` di un'org ha due testi nel template, uno per profilo d'uso**: `CLAUDE.md` per il semplice e
`CLAUDE-strict.md` per il rigoroso. Per un repo che dichiara `profile: strict` il path del template da fondere è
`CLAUDE-strict.md`, mai `CLAUDE.md` (gli toglierebbe le regole del rigoroso); per uno che dichiara `profile: simple` è
`CLAUDE.md`. **La base è il testo del profilo che il repo aveva all'ancora**: per un repo che era rigoroso e passa al
semplice, `CLAUDE-strict.md` all'ancora se l'ancora lo porta, e `CLAUDE.md` all'ancora se è anteriore alla variante
(allora `CLAUDE.md` era il testo del rigoroso). Con quella base la fusione porta il testo del semplice e tiene quello
dell'istanza; con la base sbagliata, il testo semplice all'ancora, la fusione scambierebbe tutto il rigoroso per testo
vostro. Gli altri file con due testi (il `README.md` e il `.refs-allow` dell'umbrella, la regola
`intake.md` e il `.frontmatter-rules` del function repo: l'elenco vivo è `VARIANTI_PER_PROFILO` in `scripts/template-check`)
seguono la stessa scelta del path e della base; un repo
semplice non riceve i file del solo rigoroso (`SOLO_NEL_PROFILO`, stesso strumento): se li porta, `template-check` li
dice `DIVERGE`, e non si fondono: si tolgono, o se portano testo vostro se ne tiene il solo testo vostro, cioè le
righe che il file del kit alla base non ha (`git diff --no-index <base> <copia>`, le righe con `+`), da rileggere e
mettere dove serve: i blocchi del kit non sono il solo testo del kit in quei file.

**Quali path.** Quelli che `git -C "$K" ls-tree -r --name-only "$N" -- <template>/` elenca, con
`<template>` la cartella del template nel kit (`templates/org-annex/umbrella`,
`templates/org-annex/function-repo`, `templates/personal-umbrella` o `templates/personal-tier`),
**tranne un file che nelle prime righe dichiara di restare nel kit**: è una guida, non una copia, e
non viaggia nell'istanza; oggi è il `README.md` di `templates/personal-tier` e di
`templates/personal-umbrella`, e `template-check` non lo confronta. Un `README.md` del tier è
quindi dell'owner, e non si fonde. **Nemmeno `triage.json` della radice personale si fonde**: il
template ne spedisce lo scheletro, e la copia è il manifest dell'istanza, una voce per tier; appena
lo scheletro cambia fra una versione e l'altra, una fusione porterebbe nel manifest i suoi
segnaposto. Lo confronta `template-check`, che ne pretende la presenza. La copia sta allo stesso path nel
repo, salvo due: la cartella della skill, che il template chiama col nome generico (`org-block`,
`org-function-ops`, `tier-ops`) e l'istanza col suo, e il profilo dell'umbrella, che il template
chiama `company-profile.md` e una community `community-profile.md`. Un path che il repo non ha non
si fonde: lo giudica il confronto, e se manca davvero lo stampa `MANCA`.

**Si fondono solo i file regolari**: è la prima condizione della ricetta, che per ogni altro path
stampa «non si fonde», e la ragione sta lì. Un link, come `.agents/skills`, una cartella, o un path
che è un link da una parte e un file dall'altra, li confronta `template-check`, e il gesto è quello
della riga che stampa (la tabella qui sotto).

**Un file che l'istanza ha scritto a mano**, come il `CLAUDE.md` o l'access matrix di una radice
personale nata prima del suo template, una base vera non ce l'ha: la ricetta prende la versione del
template più vicina, che può coincidere con quella installata, e allora la fusione esce senza
conflitti e senza portare niente. Non è un file allineato: lo dice il confronto rilanciato, e i
blocchi che mancano arrivano dalla riga `MANCA BLOCCO` della tabella qui sotto.

La fusione tiene ciò che l'istanza ha
scritto di suo, porta i blocchi del kit nuovi, riscritti o spostati, e lascia un conflitto solo
dove il kit e l'istanza hanno cambiato la stessa riga. Nei conflitti, con le tre versioni a
schermo (`--diff3`):

- in `.gitattributes`, una riga dell'istanza che cifra (`filter=git-crypt`, con o senza un nome in
  coda) **si tiene sempre**, anche se il lato del kit è vuoto e anche se è la base coi segnaposto
  sostituiti: senza, i file nuovi di quella cartella entrano in chiaro. Se il kit porta una riga
  con lo stesso pattern, è **quella del kit** che si mette sopra tutte le righe che cifrano, e quella
  dell'istanza resta dov'è: vince l'ultima, e spostare la sua cambierebbe la chiave delle cartelle in
  mezzo. Vale prima delle regole qui sotto, e togliere la riga è una decisione di chi possiede il
  repo;
- se il lato dell'istanza è il testo della base con i segnaposto sostituiti, o solo ricomposto
  in righe diverse, si prende il lato del kit e si sostituiscono i segnaposto con i valori
  dell'istanza. Il valore si legge dalle righe vicine che l'istanza ha già sostituito: lo stesso
  `<org>` è il nome in prosa in una frase e lo slug in un identificatore (`acme-<function>-ops`);
- se il lato dell'istanza porta testo che la base non aveva, la storia **orienta** la proposta e
  non decide: si cerca nello stesso file del template e nella storia fino alla base, con la
  ricerca `git log -S` che il passo 3 di `docs/updating.md` scrive. Se tutto il
  testo c'è, la proposta è che sia una versione del kit più vecchia della base, e di prendere il
  lato del kit; se non c'è, è dell'owner, e si tiene accanto al testo nuovo del kit, con le righe
  vuote che lo separano. Il caso più frequente è una sezione dell'owner in coda a un file da cui
  il kit ha tolto la coda: il conflitto la ingloba, e si tiene solo lei. Col canale plugin la
  storia di `K` comincia al primo rilascio del repository di distribuzione: per una copia nata da
  un kit più vecchio la ricerca non trova il testo del kit di allora, quindi la proposta «è
  dell'owner» lì si dice incerta, col testo a schermo;
- se il lato dell'istanza è vuoto, la riga l'ha tolta l'istanza, o la base è più nuova del testo
  che l'istanza porta: la stessa ricerca, sul testo della base, orienta la proposta;
- se il lato dell'istanza è un paragrafo del template **riscritto o tradotto**, non è la base
  ricomposta, e il confine si misura: tolti gli a capo e sostituiti i segnaposto, il lato
  dell'istanza e la base hanno le stesse parole nello stesso ordine? Se sì è ricomposto, e vale la
  prima regola. Se no è testo dell'istanza: resta, e il cambio che il kit ha fatto a quel paragrafo
  (la differenza fra la base e il lato del kit) si mostra a chi aggiorna, che decide se riportarlo
  nel suo testo. Fa eccezione ciò che sta dentro un blocco `kit:normativo`: lì il testo è del kit
  alla lettera, si prende il lato del kit, e la versione dell'istanza si mostra e si toglie dopo il
  sì;
- se il kit porta una **riga o un blocco normativo nuovo dentro una sezione che l'istanza ha
  riscritto**, il blocco va, coi suoi marcatori, in coda alla sezione dell'istanza che ha lo stesso
  titolo; se quel titolo l'istanza non l'ha più, in coda al file, prima del footer di versione se
  c'è. Poi si rilancia il confronto, che dice `MANCA BLOCCO` finché il blocco non c'è;
- una **voce di journal già scritta non si riscrive**, nemmeno per prendere il lato del kit. In
  `log.md` il testo del kit è la testa del file, fino alla prima voce (`## [YYYY-MM-DD] ...`), e lì
  vale il lato del kit; una voce datata resta com'è, anche dove il template ha cambiato la voce
  d'esempio da cui era nata. `update-instance` lo fa da sé, sulle due strade: di `log.md` fonde la sola testa,
  e il piano lo dice. Se invece dice di non averci riconosciuto nessuna voce, quelle che ci sono stanno nel testo fuso,
  anche dentro un conflitto: si tengono tutte, e del kit si prende solo la regola in testa. Vale a mano dove si
  usa la ricetta: per `log.md` si prende solo la testa.

**Nessun testo dell'istanza si toglie senza che chi aggiorna lo veda.** Trovare una riga nella
storia del kit non prova che quella dell'istanza venga dal kit: l'owner può averla scritta uguale.
Quindi ogni testo del lato istanza che la risoluzione di un conflitto toglierebbe, salvo quello che
è solo la base coi segnaposto sostituiti o ricomposta, si mostra a chi aggiorna, file per file,
con la proposta e la ragione, e si toglie solo dopo il suo sì. Lo stesso per un blocco `RESIDUO`.
Di una riga che è la base coi segnaposto sostituiti si mostra il **valore**, quando la riga va via
e quel valore non resta altrove: sulla strada file per file lo elenca la `nota` dello strumento,
nella ricetta a mano lo guardi tu nel conflitto.

**`.gitattributes` non si fonde nella copia.** Dichiara che cosa si cifra e come si normalizza: la
ricetta lo fonde in un file a parte, e la skill lo scrive al posto della copia solo dopo averne
mostrato il diff contro la copia a chi aggiorna e avuto il suo sì. Lo stesso vale per una riga che
il confronto chieda in `.gitattributes`.

**I segnaposto che le righe nuove portano.** Il testo nuovo del kit arriva coi segnaposto che
l'istanziazione aveva sostituito, e il confronto non li vede tutti: `<function-1>` e `<function-2>`,
nelle righe che `setup-instance` moltiplica per ogni function repo (i comandi di clone
dell'`onboarding.md`), non sono fra quelli che segnala, e nemmeno uno con gli spazi
(`<descrizione dei domini dati>`) o che va a capo. Si cercano nelle righe aggiunte di ogni file fuso
con la ricerca che il passo 3 di `docs/updating.md` scrive, lanciata nel repo che contiene il file e
col path del file **dentro quel repo**, `CLAUDE.md` e non `<function>/CLAUDE.md`: git lo legge a
partire dalla cartella del repo, e un path scritto dall'umbrella risponde vuoto senza errore. Ciascuno si
sostituisce col valore dell'istanza (una riga per function repo, dove il template ne mostra due
d'esempio), si chiede (vedi la riga `PLACEHOLDER?` qui sotto), o resta se è del lettore.

Poi, per le righe che il confronto stampa ancora, il gesto dipende dal tipo:

| riga | gesto |
|---|---|
| `MANCA` o `DIVERGE` di un link (la riga dice «link a ...») | il link si ricrea col bersaglio del template, quello che la riga nomina dopo «spedisce come link a» (una riga `DIVERGE` nomina prima quello che c'è), con `ln -sfn <bersaglio> <path>`, che sostituisce anche il link sbagliato che c'è già (un `ln -s` senza `-fn`, su un link che punta a un'altra cartella, crea il link dentro quella cartella ed esce 0). Se al suo posto c'è un file regolare o una cartella vera (la riga dice `e' un file`, `e' una cartella` o `e' un repo annidato`), può portare testo dell'istanza: lo si mostra a chi aggiorna, col contenuto, e si sostituisce solo dopo il suo sì, spostando prima il file o la cartella fuori dal repo, perché `ln -sfn` su un file lo sovrascrive senza chiedere. Mai copiando il contenuto del file del template, che per un link è il testo del bersaglio |
| `MANCA <file>` | si copia dal template nuovo, e i segnaposto della prima specie (l'elenco sta nella guida del template) si sostituiscono coi valori dell'istanza |
| `DIVERGE hooks/...` | si copia **byte per byte** da `hooks/` del kit: lì niente è dell'istanza, salvo i tre slot, `pre-commit`, `prepare-commit-msg` e `pre-merge-commit`: se uno è dell'istanza non si sovrascrive, gli si aggiungono le righe che la riga stampa. Su una kb personale la riga esce allo stesso modo; in un tier, un file che manca e che si copia si mette nell'indice per nome, `git add -f -- hooks/<file>`, perché il `.gitignore` di prima lo ignora e il confronto, trovato il file sul disco, smette di segnalarlo anche se nessun clone lo riceve. Un repo della kb senza la cartella `hooks/` non fa uscire nessuna riga, a differenza di un'org |
| `DIVERGE <dotfile>: manca la riga ...` | si aggiunge la riga. Nel `.gitignore` una riga dell'istanza che dà ai path della riga del kit lo stesso esito (`.local` per `.local/`, o una più larga che li copre) non esce più, ma solo dove i `.gitignore` del repo non portano negazioni: in un tier personale il `.gitignore` si sostituisce con quello del template, tenendo in fondo le righe dell'istanza: il `*` in testa a quello di prima nasconde i documenti, e ha una riga `DIVERGE` sua |
| `DIVERGE <dotfile>: la riga N, ..., annulla righe del kit: ...` | le righe del kit elencate ci sono, e quella nominata, di solito dell'istanza, toglie loro l'effetto: un file riservato entrerebbe in chiaro, o un file privato nei commit. Si mostra a chi aggiorna e, dopo il suo sì, si fa quello che la riga dice: le righe del kit elencate si ripetono **sotto** quella, nello stesso file, scritte come la riga stampata le scrive (in una sottocartella un path cambia); oppure la si toglie, se non serve. Dove l'istanza ha una chiave con nome o file dichiarati in chiaro la riga stampata non dice di ripeterle, e non si ripetono: un file passerebbe alla chiave di default, e chi ha solo l'altra non lo leggerebbe più. Lì la riga dell'istanza si restringe, e si guarda con `git check-attr filter -- <file>` che cosa prende ciascuno. **Non la si sposta sopra le righe del kit**: in un tier col `.gitignore` di prima la prima è `*`, e un'eccezione sopra di lei non vale più, senza che niente lo dica. Se la riga annulla `*`, si restringe o si toglie. Un file solo che deve stare in chiaro si dichiara col suo path, `/<path> -filter`, e uno solo da versionare si aggiunge con `git add -f`: nessuno dei due esce più. Corretto il file e messo in staging, `scripts/crypt-audit <repo> --index` dice i file riservati che ha già lasciato in chiaro, e `git ls-files -ci --exclude-standard`, dalla radice del repo, quelli privati già versionati: ciò che un commit porta già resta nella storia |
| `DIVERGE <file>: marcatori di un conflitto non risolto` | si risolve il conflitto con le regole qui sopra e si tolgono quelle righe. Se sono un esempio scritto apposta, basta uno spazio davanti a ciascuna. Lo strumento li cerca nei file del template, nei markdown delle skill, nel `CODEOWNERS` e negli slot degli hook, non nelle altre pagine dell'istanza |
| `FORMA? <file>: sette ...` | non conta: è un titolo o una tabella, oppure ciò che resta di un conflitto risolto a metà. Si guarda la riga |
| `MANCA BLOCCO` | il blocco, coi suoi marcatori, dove il template lo mette, col comando `sed` che la riga stampa, lanciato dalla radice del clone degli strumenti, quello a `N` che ha stampato la riga, e non da `K`, che può essere più avanti |
| `RESIDUO` | se il testo viene dal kit si toglie, marcatori compresi; se è dell'owner, si tolgono i soli marcatori. La storia del **file del template da cui la copia viene**, fino alla versione installata (`git -C "$K" log -S'<una riga del blocco>' --oneline "$N" -- "$f"`), orienta la proposta, e il blocco si toglie solo dopo il sì di chi aggiorna, come ogni testo dell'istanza |
| `VECCHIO` | la fusione a tre vie di quel documento, se non è già stata fatta |
| `PLACEHOLDER?` | un segnaposto della prima specie si sostituisce col valore che l'istanza ha già; quelli che dichiarano una scelta di una persona (`<content-owner>`, chi decide che cosa è vero in un repo; `<ruolo>`) si **chiedono** a chi aggiorna, mai dedotti; uno del lettore (`<tuo-github-username>`, `<persona>`) resta, e così uno che il template cita dentro un proprio commento |

**Verifica**: si rilancia il confronto su ciascun repo finché esce **0**, cioè `0 divergenze` e
`0 controlli non eseguiti` (con un merge, un rebase o un'altra operazione di git lasciata a metà esce 3, e una `Nota` la nomina), e il diff di ogni repo contro `main` contiene ancora ogni testo che
l'owner aveva scritto fuori dai blocchi del kit (`git -C <repo> diff refs/heads/main -- <path nel repo>`, repo per repo e col
path dentro il repo come qui sopra, non toglie righe che
non vengano dal template vecchio). Se un repo non arriva a zero, si dice quale riga resta e
perché, e non si va oltre su quel repo.

**Un function repo che cifra `log.md` (l'overlay cifrato) non arriva a zero, ed è atteso.** In uno
che cifra il solo `index.md` e tiene il journal in chiaro questo paragrafo non vale: lì la riga qui
sotto è una divergenza vera, e `log.md merge=union` si aggiunge. Dove `log.md` è cifrato resta una riga sola,
`DIVERGE .gitattributes: manca la riga 'log.md merge=union'`: la sua variante quella riga la toglie
di proposito, perché un file cifrato non si unisce con quel driver, e lo strumento di confronto
guarda sempre il file standard. La riga **non si aggiunge**. Per quel repo la verifica è un'altra,
in due parti. Il confronto, lanciato dal clone sbloccato, esce 1 con quella sola riga `DIVERGE` e
con `0 controlli non eseguiti`: `update-instance` la riconosce, lo dice, e non la conta fra i punti
da rileggere. E, poiché quel confronto esce uguale con e senza la riga che cifra le voci del
journal, lo si chiede a git:

```sh
git -C <repo> check-attr filter -- log.md log/2000-01-01-a--b.md log/2026-12-18-chi-scrive--slug.md log/2999-12-31-z--z.md
```

Se tutte le righe rispondono lo stesso filtro (`git-crypt`, o `git-crypt-<nome>`), quei nomi sono
cifrati come `log.md`. **Il comando risponde per i nomi che gli dai, non per ogni voce possibile**:
i tre nomi sono gli stessi campioni che usa lo strumento, e un pattern più stretto di `log/*.md`
(un anno, un autore) può prenderli tutti e tre e lasciarne fuori un'altra. Per questo il passo 7 lo
rilancia sul nome vero della voce, prima di committarla. Se una voce di `log/` risponde
`unspecified`, la riga che la cifra non c'è, e una voce scritta in `log/`
andrebbe sul remoto in chiaro: lo strumento lo dice con una riga `ATTENZIONE` nel piano di quel
repo, e la conta fra i punti da rileggere. Le strade sono le due del passo 4. Se chi aggiorna dice
sì alla proposta di `.gitattributes`, la si scrive prima del commit e si rilancia il comando qui
sopra. Se dice no, il commit si fa lo stesso, ma in `log/` di quel repo non entra nessun file: la
voce di journal va in coda a `log.md`, `triage.json` resta com'è, e il rapporto del passo 9 dice
che in quel repo le voci di `log/` non sono cifrate. In tutti e due i casi si prosegue, e la riga
`DIVERGE` attesa si copia nel rapporto.

## Passo 6 — gli altri controlli, e che cosa si dichiara letto

Su ogni repo, `refs-audit` (il passo 4 di `docs/updating.md`) e gli altri controlli del kit nello
stato che il repo dichiara (`frontmatter-audit`,
`index-audit`, `deixis-audit`, `rules-audit`, con le cifre «non leggibili» a zero e nessun `link rotti`; un 3 vale solo
dove il repo non ha quell'asse, come l'umbrella di un'org per `index-audit`, la radice di una kb
personale o un tier che non hanno scritto file di regole (i template personali non ne spediscono), o `deixis-audit` su un function repo il cui `.deixis-rules` non dichiara
ancora nessuna voce, come quello di un repo appena nato). **Si lanciano dopo `git add -A`**: chiedono a git quali file esistono,
e un file nuovo del kit non ancora in staging esce «fuori perimetro» in ogni riga che lo cita.
**Verifica**: nessun rilievo in più della misura di partenza del passo 3. Lo stato a cui tendono è
zero (`refs-audit` a `0 avvisi` e `0 voci inutili`); un rilievo che c'era già alla partenza la skill
non lo corregge di sua iniziativa: lo riporta a chi aggiorna, che decide se toglierlo in questo giro
o in uno a parte, come il passo 4 di `docs/updating.md` ammette.

**Prima che scelga, gli dici che cosa costa rimandare.** L'aggiornamento porta nel repo il workflow
dei controlli, che dal merge lancia sul forge questi stessi strumenti e li conta rossi a ogni uscita
diversa da 0 e da 3 (e a un 3 che prima dell'intervallo non c'era). Un rilievo di prima che ne fa uscire 1 uno rende quindi rosso «kit: controlli»
su `main` dal primo push: nel profilo semplice, col ruleset, da lì si unisce solo una PR che lo
corregge (il controllo guarda la testa della PR), e il ruleset non si applica finché `main` è rosso
(passo 8). Rimandarlo si può, ma è questo che si rimanda.

**Una riga in più che è attesa**: passando al semplice, `frontmatter-audit` dell'umbrella esce con
una regola `INUTILE`, quella sulle `SKILL.md`. Tolta la skill di blocco non seleziona più niente, ed
è lo stato atteso finché l'umbrella non ha una skill sua: lo dice il commento accanto alla regola,
in `.frontmatter-rules`.

**I rilievi che porta l'aggiornamento stesso.** Togliendo file e regole, un aggiornamento fa uscire
avvisi di `refs-audit` che alla partenza non c'erano. Non sono rilievi di prima, e si chiudono in
questo giro, ciascuno col gesto della sua specie:

- una **voce di journal, o un documento datato** (un brief, un verbale), cita un file che
  l'aggiornamento ha tolto: è storia, e non si riscrive. Il riferimento si dichiara nel
  `.refs-allow` del repo, una riga `<path citato>  # <motivo>`, col motivo scritto per chi la
  rileggerà (che il file l'ha tolto l'aggiornamento al kit, e che lo cita un testo datato);
- un **documento vivo** (un `CLAUDE.md`, una pagina curata, una skill dell'istanza) cita un file
  tolto: si corregge la riga, e se è testo dell'istanza la si mostra prima a chi aggiorna;
- una **voce di `.refs-allow` o di `.refs-ignore` esce `INUTILE`**: di solito il riferimento che
  copriva non c'è più, e la riga si toglie. Se invece un `#` attaccato alla voce comincia un
  commento, si mette uno spazio prima del `#` e la voce resta. Si toglie solo dal clone sbloccato: su un clone bloccato esce
  `INUTILE` anche una voce che serve a una pagina cifrata, e lì non si tocca. Le righe `LARGHE` e
  `RIDONDANTI` non sono contate e non bloccano: si riportano a chi aggiorna, con ciò che dicono di fare.

Dopo, `refs-audit` torna ai numeri della misura di partenza, e le righe aggiunte a `.refs-allow`
vanno nel rapporto del passo 9.

**`.changelog-seen`**, uno per repo, dichiara lette **tutte** le voci del primo elenco del passo 4,
e niente di più: dice «lette», non «fatte». Lo si scrive col comando che `template-check` stampa
sotto quell'elenco, e solo quando sono vere tutte e due le cose: hai letto ogni voce dell'elenco, e
chi aggiorna ha risposto su ogni voce che chiedeva un suo gesto. Se una delle due manca, il file non
si scrive: al giro dopo lo strumento elenca di nuovo le stesse voci, che è la direzione giusta, e il
rapporto lo dice.

## Passo 7 — i commit, e le spinte attraverso il gate

Ogni repo ha il suo commit sul proprio branch, **dopo un altro `git add -A`**, perché
`.changelog-seen` e la voce di journal sono stati scritti dopo lo staging del passo 6, con **un oggetto che finisce con il commit del kit
a cui l'hai portato**, `Allineamento al kit (<N, forma corta>)`: è l'ancora che il passo 1
dell'aggiornamento successivo legge, e la legge anche l'avviso che il plugin dà all'avvio. Un repo rimasto senza niente da committare
lo riceve lo stesso, con `git commit --allow-empty`: senza, l'avviso lo direbbe indietro ogni giorno. Il gate su un branch così esce 4,
«diff vuoto», che non è un `PASS`: non c'è niente da rivedere, e chi possiede l'istanza lo unisce scrivendo quello nel messaggio. Dove si passa da una PR, GitHub la apre e la unisce anche con zero file cambiati. Il resto del commit segue le convenzioni che il `CLAUDE.md` di
quel repo chiede a chi committa (in un'org rigorosa, il trailer di provenance di un agente). Fra quel `git add -A` e il commit si rilanciano il confronto
del passo 5 e i controlli del passo 6, e le loro righe di riepilogo devono essere quelle di prima: `.changelog-seen` e la voce
di journal (qui sotto) sono stati scritti dopo, e un path che la voce cita lo legge `refs-audit`. Dove il repo ha un journal, la voce che prescrive (`fix`, con
la versione di partenza, cioè l'ancora del passo 1, o «nessuna ancora» se il repo non ne aveva una,
mai una versione dedotta, e quella di arrivo, e la dichiarazione di aver letto `CLAUDE.md`, skill
operativa e regole richieste del repo prima di scriverci), e va dove il journal la vuole dopo
l'aggiornamento: in un function repo un file nuovo in `log/`, `log/YYYY-MM-DD-<username>--<slug>.md`,
salvo che il repo cifri `log.md` e il suo `.gitattributes` non cifri ancora le voci di `log/` (allora la voce
va in coda a `log.md`, che è cifrato, perché in `log/` finirebbe sul remote in chiaro; in un repo che cifra
`log.md` la voce scritta in `log/` si committa solo dopo che `git -C <repo> check-attr filter -- log.md
log/<quel file>` ha risposto lo stesso filtro per tutti e due: è il nome vero, non un campione), e in un tier personale
in coda a `log.md`; l'umbrella senza overlay non ne ha. Dove
l'istanza ha un review gate, `main` si raggiunge **solo** da lì: il ciclo è quello della skill
di blocco dell'umbrella e della regola `.claude/rules/review-gate.md`, che dichiarano criterio e
tetto prima del primo giro. **Un aggiornamento tocca file che l'istanza riserva a una persona**
(`CLAUDE.md`, `.claude/`, gli hook), quindi il gate esce 3: `PASS` ma merge umano, con due
revisori quando il gate stampa il livello 3. Il merge e la spinta di `main` li fa chi possiede
l'istanza, dopo i `PASS`, nella forma della sezione «Merge quando il gate non mergia da sé» di
`<clone>/docs/gate.md`, che è questa:

```sh
git switch --no-overwrite-ignore main
git merge --no-ff <branch> -m "merge <branch>: <cosa> (gate PASS <provider>, <n> giri su tetto <m>)"
REVIEW_GATE_OK=1 git push
```

Se git rifiuta di aprire `main` e nomina un file che `git status` non mostra, sta solo su questo disco: si sposta fuori dal repo. Il
`git merge` invece non si ferma: un file ignorato che sta dove il branch ne porta uno, o dove git sposta un file nuovo perché
l'altro lato ne ha rinominato la cartella, si perde senza un avviso. Prima si copia fuori dal repo.

`<provider>` è chi ha dato i `PASS`, `codex+claude` se sono due, e si copia dalla riga `== ESITO` di quei giri. La spinta di quel merge porta il bypass del guard su `main`, e nessun'altra. Un repo di una kb
personale senza gate mergia su `main` com'è sua abitudine.

**La regola del gate, applicata a un aggiornamento** (dove un gate c'è):

- **Il tetto.** Si stima un solo giro di merito, `n = 1`: tetto 4 a livello 3, 2 a livello 1 o 2. È una misura: di 202
  aggiornamenti passati da un gate, 199 si sono chiusi entro quattro giri, e nessuno ne ha chiesti più di sei.
- **Un `[WARN]` fondato arrivato con un `PASS`.** Si aspetta l'ultimo `PASS` dovuto, perché il secondo revisore vuole lo stesso
  commit. Poi un errore di fatto in una frase scritta da questo aggiornamento (la voce di
  journal, un conflitto risolto) si corregge sul branch prima del merge, e il gate non si rilancia. Quel commit nessuno
  l'ha rivisto, e il messaggio del merge lo dice: `(gate PASS <provider>, <n> giri su tetto <m>; corretto dopo il PASS: <cosa>)`.
  Ogni altro rilievo si mostra a chi possiede l'istanza prima del merge, che è suo: se vuole cambiare che cosa fa ciò che
  si unisce, quella correzione passa dal gate. Un testo che il kit fissa non si corregge nella copia.

**Tre condizioni del gate non stanno nell'istanza.** Le prime due sono nella guida del kit,
`<clone>/docs/gate.md`: si leggono lì prima del primo giro, e non si cercano altrove. La terza è una
conseguenza di ciò che la guida dice, e sta qui.

- **Un repo che cifra.** Il gate non parte da un clone che decifra: si ferma con uscita 2 e nomina
  le chiavi o i file. Vale anche per i repo annidati: un function repo sbloccato sotto l'umbrella
  ferma il gate dell'umbrella. Il rimedio è nella sezione «Tre cose che il gate fa e che conviene sapere»,
  al paragrafo sui file cifrati: dal clone sbloccato si lanciano `refs-audit` e `frontmatter-audit`, si spinge
  il branch, e il gate si lancia da un clone fatto apposta, che la chiave non l'ha mai avuta, coi
  comandi scritti lì. **Il clone di chi aggiorna non si blocca**: `git-crypt lock -a` cancella dal clone
  tutte le chiavi, e in un repo mai condiviso quella è l'unica copia, quindi i file che cifra non si
  aprirebbero più. Se chi aggiorna lo vuole bloccare lo stesso, prima si fa la verifica che quella sezione
  chiede, gliela si mostra, e si aspetta il suo sì. Si sblocca appena il gate ha finito, prima di correggere un file e prima
  del merge: da bloccato, `git add` mette in staging in chiaro un file scritto sotto un path cifrato, e allora `git-crypt unlock` si
  rifiuta. Se è già successo si porta il testo fuori dal repo, si rimette il clone com'era, si sblocca e lo si riscrive, senza lo
  stash né il commit che git-crypt suggerisce. La voce di journal è già nel commit che il gate rivede.
- **Chi produce il verdetto.** Lo dicono le variabili `REVIEW_GATE_PROVIDER`, `REVIEW_GATE_MODEL` e
  `REVIEW_GATE_EFFORT` dell'ambiente di chi lancia (`env | grep REVIEW_GATE`); senza, il gate usa il
  suo default. La sezione «Chi produce il verdetto» dice come si dichiarano, e che provider e
  modello si cambiano insieme: è da lì che si prende il secondo revisore del livello 3, non da un
  appunto.
- **Da quale copia legge il revisore.** La guida dice che il revisore apre anche file fuori dal repo, e
  che con `codex` riceve l'elenco delle skill di chi lancia. Ne segue che può leggere le skill della
  cartella dell'utente, `<config>/skills/`: una copia vecchia di una skill del kit rimasta lì (una cartella
  o un link di prima del plugin) gli fa citare un testo che il kit non spedisce più. Prima del
  primo giro si guarda (`ls -la <config>/skills/`): una voce col nome di una skill del kit, quello
  di adesso (li elenca, ognuno col suo file, `grep '^name:' <clone>/*/SKILL.md`, e valgono anche
  nella forma `kb-<nome>` che il kit dà ai link per utente) o quello di prima della rinomina (lo riporta
  `<clone>/docs/troubleshooting.md`), che non punta al clone di adesso si segnala a chi aggiorna,
  che la toglie. E un rilievo che cita il testo di una skill si verifica contro il file che il kit
  installato spedisce prima di applicarlo, quello che lo stesso comando dà per quel nome. Se in quel
  file il testo citato non c'è, il rilievo cade, e lo si dice nel rapporto.

**Il passaggio al semplice passa dalla strada che l'istanza ha all'inizio del giro**, perché il
profilo cambia solo quando il commit arriva su `main`: un'istanza rigorosa lo porta dal gate, col
merge di chi possiede l'istanza, come sopra. La skill di blocco e la regola del gate che quel giro
segue sono fra i file che il branch dell'aggiornamento toglie: si leggono come stanno su `main`
(`git show refs/heads/main:.claude/rules/review-gate.md`), non dal branch, e **prima del primo merge**: unito
l'umbrella, su `main` non ci sono più, mentre i function repo devono ancora passare dal gate. In un'istanza già semplice l'aggiornamento è un branch
`u/<username>/<slug>` da `main` e una PR per repo, che un maintainer unisce: tocca la classe
protetta (`CLAUDE.md`, `.claude/`, `hooks/`, `.github/`), quindi non la unisce l'agente.

## Passo 8 — i cloni, e il forge

**In un'istanza di org semplice**, compresa una appena passata al semplice, `clone-update.md` non
c'è: sui cloni non si esegue niente, salvo `git pull`, e i controlli girano sul forge. Gli hook
attivati e il guard su `main` dei cloni che li hanno possono restare. Quello che resta è il
**forge**, e si fa **dopo il merge** dell'aggiornamento in ogni repo, non prima: un ruleset che
chiede il controllo «kit: controlli» fermerebbe la PR dell'aggiornamento stesso, perché `main` il
workflow non lo ha ancora. I comandi li stampa la coda di `update-instance`, un comando per riga,
sulle due strade del passo 5, ed è chi aggiorna a eseguirli dal proprio canale `gh`, uno per volta.
La stessa coda, da sola, la stampa `python3 <clone>/scripts/update-instance <umbrella> --forge
--profile simple`, che non ricostruisce e non scrive niente: senza manifest legge i repo dal clone
e il loro nome sul forge da `origin` (se un clone non lo dichiara, si ferma e lo dice). Se `origin` è un fork
quei nomi sono del fork: dove c'è un remoto `upstream` una `Nota` lo dice, e i comandi si scrivono per il repo
dell'istanza. Col
manifest davanti, confronta quei nomi col manifest e si ferma se non coincidono. Il `CODEOWNERS` lo
legge dall'indice, quindi vale già dopo `git add`, prima del commit, e dice quando un file è solo in
staging. Per ogni repo:

1. **si misura**, non si suppone: la visibilità (`gh api repos/<org>/<repo> --jq .visibility`) e il
   piano del proprietario (`gh api orgs/<org> --jq .plan.name` per un'org, `gh api user --jq
   .plan.name` per l'account di chi lancia). Il campo `plan` arriva solo a chi è owner: se non
   arriva, il piano è **non misurato**, e non vale come piano che applica il ruleset;
2. su un repo **pubblico**, prima di tutto il resto, la policy degli eventi di Actions: senza, i
   controlli non girano sulle PR, e col ruleset nessuna PR si unisce più;
3. la cancellazione del branch dopo il merge (`gh repo edit --delete-branch-on-merge`);
4. il ruleset su `main` **solo dove il piano lo regge**: un repo pubblico, o privato su un piano
   che non è `free` né non misurato. Dove non lo regge non si applica. **E solo dopo aver visto
   verde il controllo «kit: controlli» sull'ultimo commit di `main` di quel repo**: il merge
   dell'aggiornamento è la prima volta che il workflow gira lì, e il ruleset rende obbligatorio quel
   controllo. Applicato su un `main` rosso, da quel momento ferma ogni PR che non corregge quel
   rosso. Il comando lo stampa la coda, repo per repo:

   ```sh
   gh api 'repos/<org>/<repo>/commits/main/check-runs?check_name=kit:%20controlli' \
     --jq '.check_runs[] | "\(.conclusion) \(.head_sha[0:8])"'
   ```

   Si legge **il controllo per nome**, che è ciò che il ruleset chiede, e non l'esito della run. `success` sul commit di adesso:
   il ruleset si applica. `null`: il controllo è in coda o sta girando, e si aspetta. Un'altra
   conclusione: si apre il log di quel job, il rilievo si corregge
   con una PR (un rilievo che c'era già prima dell'aggiornamento è di chi aggiorna, passo 6), e si
   riguarda. **Nessuna riga non vuol dire verde**: il controllo su quel commit non ha ancora girato,
   e si aspetta. Su un function repo che cifra l'indice `index-audit` dice che lì non l'ha guardato
   ed esce 0: quel controllo non è rosso per questo;
5. **si dice in quale dei due casi è**, misurato dopo:
   `gh api repos/<org>/<repo>/rules/branches/main` con il filtro `--jq` che la coda stampa, che
   dice tre cose: se una PR è obbligatoria, se lo è la review dei code owner, e se è richiesto il
   controllo «kit: controlli». **Protetto** se sono vere tutte e tre; **consultivo** in ogni altro caso
   (un 403, una sola delle tre falsa, perché un ruleset che c'era già può chiedere una PR e un altro
   controllo, un repo privato del piano gratuito, un piano non misurato, un ruleset rifiutato). Per
   un repo consultivo lo dici a chi aggiorna in parole semplici: i controlli segnalano e non
   fermano, la classe protetta è una regola scritta che nessuno strumento fa rispettare, e una PR
   che la tocca la ferma chi unisce. **Non scrivi mai «protetto» per un repo consultivo.** E dici
   contro chi vale anche il protetto: ferma chi non è code owner; una PR aperta da un code owner, o
   dal suo agente nella chat, che agisce col suo account, con un code owner solo si è unita senza
   review, e lì la ferma solo la regola del `CLAUDE.md` e della skill di contributo;
6. i branch personali di lunga durata `u/<username>` che la coda elenca si chiudono, coi comandi del punto 3 di
   «Passando al semplice» in `docs/updating.md`, che cancellano solo un branch che `main` contiene già. Quello di un altro lo chiude chi lo possiede;
7. il `CODEOWNERS`: dove il manifest porta `maintainers`, o la strada file per file ha avuto
   `--maintainers`, lo strumento l'ha scritto, o ha completato quello in `.github/`; dove no, la
   coda lo dice, e senza la review dei code owner non scatta.

Se la chat scrive, chi è Owner dell'org claude.ai, o chi usa un account individuale, la configura come dice la
sezione «La chat di claude.ai» di `templates/org-annex/README.md`; dall'umbrella, dalla chat, non si scrive.

Anche qui **questa sessione ha caricato i `CLAUDE.md` e le regole di prima**, e passando al
semplice cambiano più che in ogni altro giro: il lavoro che segue si fa da una sessione nuova,
aperta dopo il merge. Agli altri che hanno un clone si dice di fare `git pull` e di aprire una
sessione nuova, e insieme le voci del passo 4 che chiedono un comando su ogni clone, ciascuna col
suo testo.

**In un'istanza rigorosa, e in una kb personale**, un `push` porta il contenuto, non la configurazione per-clone: hook attivi, guard su `main`,
file gitignored che il kit ha mandato in pensione. **Dopo il merge, su questo clone si esegue
`clone-update.md` dell'umbrella** (solo nel rigoroso), passo per passo con le sue verifiche (in una kb personale non
c'è: lì basta rilanciare il confronto dopo il pull, su ogni repo; il confronto non dice se su
quel clone gli hook del kit sono attivi, cioè se `git config core.hooksPath` risponde `hooks`, e
su un clone fatto dopo la nascita si attivano a mano). Con una differenza, su questo clone e solo
qui: il registro del suo passo 1 si scriverebbe dopo il merge, e il passo 2 risponderebbe «niente
da rileggere» mentre i file di regole sono appena cambiati. Al posto dell'elenco del passo 2 vale il diff
dell'aggiornamento stesso (`git -C <repo> diff <main di prima>..refs/heads/main`, per repo), e la conseguenza che quel
passo trae: **questa sessione ha caricato i `CLAUDE.md` e le regole di prima**, quindi il lavoro
che segue si fa da una sessione nuova, aperta dopo il merge. Il blocco del passo 2, dopo quello
del passo 1, si esegue lo stesso, perché è lui a togliere il registro che il passo 1 ha scritto (se resta, al giro dopo il
passo 1 lo crede di un giro interrotto e il confronto riparte da lì); il suo elenco qui non vale,
vale il diff dell'aggiornamento. Agli altri che hanno un clone si dice di eseguire
`clone-update.md`, con il nome del documento e non con un riassunto, e insieme le voci del passo 4
che chiedono un comando su ogni clone, ciascuna col suo testo.

## Passo 9 — il rapporto

Si chiude con questi elenchi, per repo:

- **che cosa è cambiato**: il profilo d'uso scelto e chi l'ha scelto, i file toccati, le voci del
  changelog eseguite, le versioni di partenza e di arrivo, e i testi dell'istanza tolti dopo il sì
  di chi aggiorna;
- **il forge, in un'istanza semplice**: per ogni repo «protetto» o «consultivo», misurato al passo
  8, e per un repo consultivo la frase che dice che cosa vuol dire;
- **che cosa resta a una persona**: le voci del passo 4, manuali o no, che chiedono un gesto suo,
  col loro testo, comprese quelle che chiedono un comando sugli altri cloni; i conflitti risolti
  tenendo un testo dell'owner, i function repo non clonati qui, i cloni degli altri;
- **la chat di claude.ai, se qualcuno la usa**, in tutti e due i profili e con qualunque account: il rilascio nuovo ci arriva col
  gesto del passo 6 di `docs/updating.md`. Dillo con quel gesto: salvo dove l'aggiornamento è automatico, senza di lui la chat resta alle skill di prima;
- **l'esito degli strumenti**: la riga di riepilogo di ciascuno, copiata dall'output.

## Che cosa questa skill non fa

- **Non crea** un'istanza, un function repo o un tier: l'istanza e il function repo li costruisce
  `kb:setup`, un tier in più si costruisce dalla guida del template del tier;
- **non tocca `.gitattributes`, credenziali o chiavi senza conferma** di chi aggiorna: una riga
  che il confronto chiede in `.gitattributes` si mostra e si aggiunge solo dopo un sì, e la
  cifratura non si accende da qui;
- **non scrive un foglio della deriva**: il record è l'output del confronto, e gli unici stati che
  si tengono sono `.changelog-seen` e l'oggetto del commit di allineamento, che il passo 1 rilegge;
- **non corregge il kit nella copia**: un difetto del kit trovato aggiornando si segnala sul
  registro del repository da cui il kit è installato, descritto per meccanica e senza nominare
  l'istanza;
- **non spinge `main` senza gate** dove l'istanza ne ha uno;
- **non tocca il forge**: i comandi li stampa `update-instance`, e li esegue chi aggiorna, uno per
  volta, dal proprio canale `gh`.
