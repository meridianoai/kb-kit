---
name: update
description: >-
  Porta un'istanza che esiste già, costruita con una versione vecchia del kit, allo stato della
  versione installata adesso: un'istanza di org (umbrella e function repo), una kb personale
  (la radice e i tier clonati sotto, con o senza overlay) o un tier da solo.
  Riconosce che cosa è la kb e da quale versione viene, verifica che il kit sia aggiornato col
  gesto del suo canale, legge le voci del changelog da quella versione in poi, fonde i file del
  template tenendo ciò che l'istanza ha scritto di suo, e porta ogni repo a zero divergenze con
  lo strumento di confronto, fino a `main` (nel rigoroso attraverso il gate, nel semplice con una PR). Per un'istanza di org fa scegliere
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
finito niente che lui non dica a zero.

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
  **non si aggiorna da qui**: si dice, col suo nome, nel rapporto finale. Per un'istanza di org nata
  da `setup-instance` vale di più: `update-instance` lavora sull'istanza intera, e senza tutti i
  function repo clonati si ferma (sezione «Il profilo d'uso» qui sotto); l'aggiornamento lo fa chi li
  può clonare tutti.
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
  `ISTANZE` del changelog.

- **Il profilo d'uso, in un'istanza di org**: il valore di `.kit-profile` di ogni repo, umbrella e
  function repo (`cat <repo>/.kit-profile`; un repo nato prima dei profili non ha il file). Il
  valore è **uno per istanza**, e a verificarlo è questa skill, che attraversa tutti i repo:
  `template-check` ne guarda uno per volta e non lo vede. Se due repo dichiarano valori diversi
  ci si ferma, prima di scrivere qualunque cosa, e si dice a chi aggiorna quale repo dichiara che
  cosa: lo stesso controllo lo fa `update-instance` (sezione qui sotto), che esce 2 elencandoli.
  Le kb personali non hanno la dichiarazione.

**Verifica**: ogni repo che dici di aggiornare risponde a `git -C <repo> rev-parse --show-toplevel`
con la propria cartella, per ciascuno hai scritto l'ancora o che non ce l'ha, e, in un'istanza di
org, il profilo che dichiara o che non ne dichiara nessuno.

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
  risposta di default**; il rigoroso si sceglie scrivendo `profile: strict` in `.kit-profile` di
  ogni repo, o rispondendo «rigoroso», e allora lo scrive lo strumento. **Senza una risposta non
  scrivi niente**: né la dichiarazione, né un altro file di questo giro.

La risposta, «semplice» o «rigoroso», la porti nel rapporto del passo 9. **Il cambio di regime sta
anche nel changelog**, in una voce `ISTANZE` del giro che ha introdotto questo passo: chi aggiorna
senza leggere le voci cambia profilo lo stesso, ed è la ragione per cui la domanda la fai tu.

**Il passaggio lo esegue `update-instance`**, uno strumento del kit, per le istanze di org nate da
`setup-instance` (ogni repo ha un commit `Istanza dal template ... del kit (<commit>)`). Ricostruisce
l'istanza com'era quando il kit l'ha toccata l'ultima volta e come nascerebbe oggi nel profilo
scelto, dallo stesso manifest, e applica alla copia la differenza fra le due con una fusione a tre
vie, file per file: un'istanza che non ha scritto niente di suo arriva **allo stesso stato di una
nuova**, e il testo che l'org ha scritto resta. Vuole il **manifest** dell'istanza, cioè i valori
con cui `kb:setup` l'ha costruita. Se chi aggiorna ha ancora quello della nascita, si usa quello;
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

**Lo strumento lavora sull'istanza intera, e la rifiuta intera** (uscita 2, prima di scrivere): se
anche un solo repo non è nato da `setup-instance` (un repo fatto a mano, o nato prima dello
strumento), e se un function repo del manifest non è clonato sotto l'umbrella. Nel secondo caso lo
si clona e si rilancia; nel primo, il passaggio di **tutti** i repo lo fa la fusione file per file del
passo 5, con il path del template e la base che il passo 5 dice per profilo.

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
  qualcuno ci sta lavorando adesso: non si scrive, si chiede.
- **La misura di partenza**: il confronto del passo 5 e i controlli del passo 6, lanciati su `main` con gli strumenti del
  kit nuovo, prima di toccare qualcosa. Del confronto servono l'elenco delle voci manuali (passo 4)
  e quello di ciò che il passo 5 deve portare a zero. Dei controlli del passo 6, un rilievo che c'è
  già non l'ha portato l'aggiornamento: si riporta a chi aggiorna, che decide se toglierlo in questo
  giro o in uno a parte (passo 6), e non si corregge di nascosto dentro questo lavoro.
- **Un branch per repo**, con la convenzione dell'istanza (in un'org rigorosa `u/<github-username>`,
  come dice il `CLAUDE.md` dell'umbrella; in una semplice `u/<github-username>/<slug>`, nato da
  `main` di adesso; in una kb personale, quella che il repo dichiara, che per un tier può
  essere il prefisso della chiave `branch` della sua voce in `triage.json`, seguito da un nome
  scelto per questo giro, e se non ne dichiara nessuna si lavora su `main`).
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
   sviluppo, o il contrario), l'elenco è fatto di tutte le voci marcate `ISTANZE` del changelog, manuali comprese.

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
  nomina, e si scrive solo dopo averlo confrontato con la copia e avuto il sì di chi aggiorna;
- `nota`: un caso che lo strumento non decide (un link cambiato da tutti e due, un file tolto
  dall'istanza che il kit spedisce ancora, un `CODEOWNERS` senza la classe protetta e senza
  `maintainers` nel manifest): lo porti a chi aggiorna;
- **«non hanno il CODEOWNERS della classe protetta»** (solo verso il semplice): i repo che dopo
  l'aggiornamento restano senza `.github/CODEOWNERS` col blocco della classe protetta, di solito
  perché il manifest non porta `maintainers`. La riga esce già nel piano, senza `--apply`: è lì che
  chiedi i nomi a chi aggiorna, li aggiungi al manifest e rilanci il piano, e lo strumento scrive il
  file insieme al resto. Se te ne accorgi dopo `--apply`, il giro in più si fa dopo il commit
  dell'aggiornamento, perché lo strumento non lavora su repo con modifiche non committate. Dove il repo ha un `CODEOWNERS` suo (alla radice, in
  `docs/`), il blocco va in coda a quello, a mano, come dice la `nota`;
- **«ATTENZIONE: il kit installato ha modifiche locali»**: i file scritti non vengono da un commit
  del kit. Non scrivi l'oggetto `Allineamento al kit (<commit>)`: si riparte da un kit pulito;
- **«ma template-check esce ...»** accanto a «niente da cambiare» (nel piano): rilanci
  `template-check` su quel repo e guardi le righe. Se dicono un testo che il kit fissa e che l'org
  ha cambiato, si rimette a posto quello; se dicono file del kit vecchio, l'ancora non descrive i
  file (un allineamento disfatto o parziale), e la fusione di quel repo si fa con la ricetta del
  passo 3 di `docs/updating.md`;
- **«Testo vostro in `CLAUDE.md`»** (solo verso il semplice): le righe che l'org aveva scritto nei
  `CLAUDE.md` e nel `README.md` dell'umbrella, che restano. Fra quelle, una sezione che dice da sé
  come una modifica arriva a `main`, o una riga che nomina una persona come chi unisce, **si
  toglie**, perché il blocco «Come si porta una modifica a main» del kit la sostituisce; la proponi riga per riga, e la togli dopo il sì di chi aggiorna.

Senza `--apply` lo strumento esce 0 dopo aver stampato il piano, anche se il piano porta un
conflitto: lo leggi dalle righe, non dall'uscita. Con `--apply`, uscita 0: niente resta a una
persona, e `template-check` esce a zero su ogni repo (lo strumento lo lancia e ne stampa la riga di
riepilogo). Uscita 1: resta qualcosa di quell'elenco. Uscita 2: si è
fermato prima di scrivere, e dice perché. Uscita 3: nessun profilo scelto, niente scritto. Poi si
prosegue con la verifica in fondo a questo passo, che vale anche qui.

La ricetta file per file che segue resta il gesto per una kb personale, e per un repo di org che
lo strumento rifiuta perché non è nato da `setup-instance`.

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
  che l'istanza porta: la stessa ricerca, sul testo della base, orienta la proposta.

**Nessun testo dell'istanza si toglie senza che chi aggiorna lo veda.** Trovare una riga nella
storia del kit non prova che quella dell'istanza venga dal kit: l'owner può averla scritta uguale.
Quindi ogni testo del lato istanza che la risoluzione di un conflitto toglierebbe, salvo quello che
è solo la base coi segnaposto sostituiti o ricomposta, si mostra a chi aggiorna, file per file,
con la proposta e la ragione, e si toglie solo dopo il suo sì. Lo stesso per un blocco `RESIDUO`.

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
| `DIVERGE hooks/...` | si copia **byte per byte** da `hooks/` del kit: lì niente è dell'istanza. Su una kb personale la riga esce allo stesso modo; in un tier, un file che manca e che si copia si mette nell'indice per nome, `git add -f -- hooks/<file>`, perché il `.gitignore` del tier lo ignora e il confronto, trovato il file sul disco, smette di segnalarlo anche se nessun clone lo riceve. Un repo della kb senza la cartella `hooks/` non fa uscire nessuna riga, a differenza di un'org |
| `DIVERGE <dotfile>: manca la riga ...` | si aggiunge la riga. Nel `.gitignore` una riga dell'istanza che dà ai path della riga del kit lo stesso esito (`.local` per `.local/`, o una più larga che li copre) non esce più, ma solo dove i `.gitignore` del repo non portano negazioni: in un tier personale, che versiona per eccezione, la riga del kit si aggiunge com'è |
| `MANCA BLOCCO` | il blocco, coi suoi marcatori, dove il template lo mette, col comando `sed` che la riga stampa, lanciato dalla radice del clone degli strumenti, quello a `N` che ha stampato la riga, e non da `K`, che può essere più avanti |
| `RESIDUO` | se il testo viene dal kit si toglie, marcatori compresi; se è dell'owner, si tolgono i soli marcatori. La storia del **file del template da cui la copia viene**, fino alla versione installata (`git -C "$K" log -S'<una riga del blocco>' --oneline "$N" -- "$f"`), orienta la proposta, e il blocco si toglie solo dopo il sì di chi aggiorna, come ogni testo dell'istanza |
| `VECCHIO` | la fusione a tre vie di quel documento, se non è già stata fatta |
| `PLACEHOLDER?` | un segnaposto della prima specie si sostituisce col valore che l'istanza ha già; quelli che dichiarano una scelta di una persona (`<content-owner>`, chi decide che cosa è vero in un repo; `<ruolo>`) si **chiedono** a chi aggiorna, mai dedotti; uno del lettore (`<tuo-github-username>`, `<persona>`) resta, e così uno che il template cita dentro un proprio commento |

**Verifica**: si rilancia il confronto su ciascun repo finché esce **0**, cioè `0 divergenze` e
`0 controlli non eseguiti`, e il diff di ogni repo contro `main` contiene ancora ogni testo che
l'owner aveva scritto fuori dai blocchi del kit (`git -C <repo> diff main -- <path nel repo>`, repo per repo e col
path dentro il repo come qui sopra, non toglie righe che
non vengano dal template vecchio). Se un repo non arriva a zero, si dice quale riga resta e
perché, e non si va oltre su quel repo.

## Passo 6 — gli altri controlli, e che cosa si dichiara letto

Su ogni repo, `refs-audit` (il passo 4 di `docs/updating.md`) e gli altri controlli del kit nello
stato che il repo dichiara (`frontmatter-audit`,
`index-audit`, `deixis-audit`, `rules-audit`, con le cifre «non leggibili» a zero; un 3 vale solo
dove il repo non ha quell'asse, come l'umbrella di un'org per `index-audit`, la radice di una kb
personale o un tier che non hanno scritto file di regole (i template personali non ne spediscono), o `deixis-audit` su un function repo il cui `.deixis-rules` non dichiara
ancora nessuna voce, come quello di un repo appena nato). **Si lanciano dopo `git add -A`**: chiedono a git quali file esistono,
e un file nuovo del kit non ancora in staging esce «fuori perimetro» in ogni riga che lo cita.
**Verifica**: nessun rilievo in più della misura di partenza del passo 3. Lo stato a cui tendono è
zero (`refs-audit` a `0 avvisi` e `0 voci inutili`); un rilievo che c'era già alla partenza la skill
non lo corregge di sua iniziativa: lo riporta a chi aggiorna, che decide se toglierlo in questo giro
o in uno a parte, come il passo 4 di `docs/updating.md` ammette.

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
dell'aggiornamento successivo legge. Fra quel `git add -A` e il commit si rilanciano il confronto
del passo 5 e i controlli del passo 6, e le loro righe di riepilogo devono essere quelle di prima: `.changelog-seen` e la voce
di journal (qui sotto) sono stati scritti dopo, e un path che la voce cita lo legge `refs-audit`. Dove il repo ha un journal, la voce che prescrive (`fix`, con
la versione di partenza e quella di arrivo, e la dichiarazione di aver letto `CLAUDE.md`, skill
operativa e regole richieste del repo prima di scriverci), e va dove il journal la vuole dopo
l'aggiornamento: in un function repo un file nuovo in `log/`, `log/YYYY-MM-DD-<username>--<slug>.md`,
salvo che il repo cifri `log.md` e il suo `.gitattributes` non cifri ancora le voci di `log/` (allora la voce
va in coda a `log.md`, che è cifrato, perché in `log/` finirebbe sul remote in chiaro), e in un tier personale
in coda a `log.md`; l'umbrella senza overlay non ne ha. Dove
l'istanza ha un review gate, `main` si raggiunge **solo** da lì: il ciclo è quello della skill
di blocco dell'umbrella e della regola `.claude/rules/review-gate.md`, che dichiarano criterio e
tetto prima del primo giro. **Un aggiornamento tocca file che l'istanza riserva a una persona**
(`CLAUDE.md`, `.claude/`, gli hook), quindi il gate esce 3: `PASS` ma merge umano, con due
revisori quando il gate stampa il livello 3. Il merge e la spinta di `main` li fa chi possiede
l'istanza, dopo i `PASS`, nella forma che `docs/gate.md` dà per il merge che il gate non fa; la
spinta di quel merge porta il bypass del guard su `main`, e nessun'altra. Un repo di una kb
personale senza gate mergia su `main` com'è sua abitudine.

**Il passaggio al semplice passa dalla strada che l'istanza ha all'inizio del giro**, perché il
profilo cambia solo quando il commit arriva su `main`: un'istanza rigorosa lo porta dal gate, col
merge di chi possiede l'istanza, come sopra. La skill di blocco e la regola del gate che quel giro
segue sono fra i file che il branch dell'aggiornamento toglie: si leggono come stanno su `main`
(`git show main:.claude/rules/review-gate.md`), non dal branch. In un'istanza già semplice l'aggiornamento è un branch
`u/<username>/<slug>` da `main` e una PR per repo, che un maintainer unisce: tocca la classe
protetta (`CLAUDE.md`, `.claude/`, `hooks/`, `.github/`), quindi non la unisce l'agente.

## Passo 8 — i cloni, e il forge

**In un'istanza di org semplice**, compresa una appena passata al semplice, `clone-update.md` non
c'è: sui cloni non si esegue niente, salvo `git pull`, e i controlli girano sul forge. Gli hook
attivati e il guard su `main` dei cloni che li hanno possono restare. Quello che resta è il
**forge**, e si fa **dopo il merge** dell'aggiornamento in ogni repo, non prima: un ruleset che
chiede il controllo «kit: controlli» fermerebbe la PR dell'aggiornamento stesso, perché `main` il
workflow non lo ha ancora. I comandi li stampa la coda di `update-instance`, un comando per riga,
ed è chi aggiorna a eseguirli dal proprio canale `gh`, uno per volta; per un'istanza che lo
strumento non fonde (un repo nato senza `setup-instance`, fuso file per file al passo 5) la stessa
coda la stampa `python3 <clone>/scripts/update-instance <manifest> <umbrella> --forge --profile
simple`, che non ricostruisce e non scrive niente. Per ogni repo:

1. **si misura**, non si suppone: la visibilità (`gh api repos/<org>/<repo> --jq .visibility`) e il
   piano del proprietario (`gh api orgs/<org> --jq .plan.name` per un'org, `gh api user --jq
   .plan.name` per l'account di chi lancia). Il campo `plan` arriva solo a chi è owner: se non
   arriva, il piano è **non misurato**, e non vale come piano che applica il ruleset;
2. su un repo **pubblico**, prima di tutto il resto, la policy degli eventi di Actions: senza, i
   controlli non girano sulle PR, e col ruleset nessuna PR si unisce più;
3. la cancellazione del branch dopo il merge (`gh repo edit --delete-branch-on-merge`);
4. il ruleset su `main` **solo dove il piano lo regge**: un repo pubblico, o privato su un piano
   che non è `free` né non misurato. Dove non lo regge non si applica;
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
6. i branch personali di lunga durata `u/<username>` che la coda elenca si uniscono o si chiudono,
   con chi li possiede;
7. il `CODEOWNERS`: dove il manifest porta `maintainers` lo strumento l'ha scritto o completato;
   dove non li porta, la coda lo dice, e senza la review dei code owner non scatta.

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
dell'aggiornamento stesso (`git -C <repo> diff <main di prima>..main`, per repo), e la conseguenza che quel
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
