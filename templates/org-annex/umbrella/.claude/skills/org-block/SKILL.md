---
name: org-block
description: Executable procedure for working a block in <org>'s repos - pre-commit checks, review-gate verdict triage, and the closing checklist. Rules live in the umbrella CLAUDE.md and its .claude/rules/ (what a block is, session scoping, how to read the gate's verdict, when the gate is done, how things get stated in these repos); this skill only has what gets executed. Use when starting, committing, or closing a block of work in an <org> repo, or running the review gate.
---

# <org>-block

La parte del ciclo di lavorazione di un blocco che si **esegue**.

> Istanziazione: rinomina la cartella in `<org>-block` e allinea `name:` nel frontmatter (deve
> coincidere col nome cartella; description su una riga). Se questo repo ha già una skill
> scritta a mano per lo stesso scopo, non sostituirla e non rinominarla: lasciala com'è e
> aggiungi in coda, in uno dei suoi file `.md` sotto `.claude/skills/`, i blocchi
> `kit:normativo` di questo file, con i loro marcatori — `template-check` li cerca per
> contenuto in tutto l'albero delle skill, non a un path fisso, quindi funziona lo stesso senza
> fondere niente. Poi elimina questo blocco (ma non i blocchi `kit:normativo` più sotto).

## Cosa non c'è qui

Le regole stanno in questo repo, l'umbrella: nel `CLAUDE.md` del profilo rigoroso cos'è un blocco e lo
scoping delle sessioni, in `.claude/rules/review-gate.md` come si legge il verdetto del review gate e quando il
gate ha finito, in `.claude/rules/claims.md` come si afferma qualcosa in questi repo. Questa skill
non le ricopia: se leggendo qui sembra mancare una regola, sta in uno di quei file; se manca anche
lì, si aggiunge lì e non qui.

**Se stai leggendo questo file da una sessione aperta in un function repo**, ci sei arrivato da un
rimando (nel profilo rigoroso, dal `CLAUDE.md` di quel repo): lì la skill non si invoca. `review-gate.md`, `claims.md` e `onboarding.md` stanno nella
cartella sopra, e i comandi si eseguono comunque dalla radice del repo su cui stai lavorando.

Le convenzioni proprie di quest'org — chi possiede il merge, come si citano le issue a monte —
non sono qui: sono decisioni dell'org, non del kit, e vivono dove l'org le ha scritte. Le
**label di stato** invece no: quelle le prescrive `onboarding.md`, che le raggruppa per assi e
dice a quali condizioni all'asse aperto si aggiunge un valore.

## 1. Prima di committare

Dalla radice del repo su cui stai lavorando. `<kit>` è un clone del kit di architettura di
quest'org, che non viaggia con questo repo. **Se hai installato il plugin di Claude Code**
(passo 11 di `onboarding.md`) un clone ce l'hai già:
`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, di solito
`~/.claude/plugins/marketplaces/kb-kit`. È alla versione del plugin finché nessuno lo porta
avanti da solo, con un `git pull` o con `claude plugin marketplace update kb-kit`. Prima di
usarlo, `claude plugin update kb@kb-kit`, che porta avanti il clone e il plugin insieme:
da un clone rimasto indietro `template-check` confronta i
tuoi repo con un template più vecchio, e segnala come divergenze proprio le copie più nuove
(`VECCHIO`, `MANCA BLOCCO`, `RESIDUO`). Chi non ha né il plugin né un clone chiede a
chi lo ha onboardato di eseguire questi comandi al posto suo.

```sh
python3 <kit>/scripts/template-check .
python3 <kit>/scripts/refs-audit .
python3 <kit>/scripts/frontmatter-audit .
python3 <kit>/scripts/index-audit .
python3 <kit>/scripts/deixis-audit .
python3 <kit>/scripts/rules-audit .
```

`refs-audit` si legge in due colonne: zero avvisi non basta, una voce di `.refs-allow` o di
`.refs-ignore` che non copre più niente esce `INUTILE` e va tolta; se invece un `#` attaccato alla voce comincia un commento, si mette uno spazio prima del `#`. Se quella riga dice che dei file non si sono letti,
per esempio perché questo clone non ha le chiavi, si toglie solo se esce `INUTILE` anche quando si leggono.

`template-check` si legge sull'exit code, o sulle due cifre del riepilogo che lo decidono insieme,
`N divergenze` e `N controlli non eseguiti`: **uscita 3 vuol dire che non ha trovato divergenze ma
non ha guardato tutto**, e non è un pass anche se accanto c'è `0 divergenze`. `N controlli non
eseguiti` conta le `Nota` sopra il riepilogo che dicono di non aver confrontato, cercato o
eseguito qualcosa, e ciascuna dice che cosa: se nomina un file del repo su cui l'hai lanciato, si
sistema lì; se nomina la copia del kit che hai lanciato, non si corregge nella copia e si segnala
al kit. Tre `Nota` restano fuori dal conto ed escono anche con uscita 0, e il loro testo dice
perché: una cartella `hooks/` assente anche dall'indice di git, una skill che è un link a una cartella fuori dal repo che si legge e un
markdown cifrato su un clone senza la chiave.

`template-check` confronta ciò che un clone riceve al prossimo commit, non il disco: un file
sistemato sul disco che quel commit non consegna (un bit, un pattern della sparse checkout, un
lucchetto lasciato da un git ucciso) resta una divergenza, e la riga dice la differenza; uno
sbagliato solo sul disco, che un clone riceve giusto, non esce (salvo due casi: un markdown di una skill che sul disco Claude Code carica e nessun clone riceve, e un `.gitignore` tolto dal disco col bit assume-unchanged, o cambiato sul disco con un bit sulla sua voce, che esce perché il prossimo commit ne ignorerebbe le regole).

Il terzo, il quarto e il quinto leggono le regole che il repo dichiara di sé, non le portano dentro: le trovano
in `.frontmatter-rules`, `.index-rules` e `.deixis-rules` nella radice, e la regola
`repo-declarations` sotto `.claude/rules/` del function repo dice cosa ci va. Come si
leggono:

- **uscita 3 non è un pass**: vuol dire che il file di regole manca o non dichiara nessuna
  regola (c'è ma è tutto commenti), cioè che non è stato guardato niente. L'eccezione è un repo
  **senza overlay** — l'umbrella, e ogni altro che overlay non ne abbia: lì `index-audit` esce 3
  per costruzione e non chiede nulla, perché non c'è nessun indice da confrontare con nessuna
  pagina.
- **la riga di riepilogo ha più di una cifra, e servono tutte.** Zero rilievi con una regola o
  un prefisso `INUTILE` accanto è una dichiarazione da correggere, non un giro pulito; e un
  perimetro a zero — nessun file preso da nessuna regola — è un giro che non ha guardato niente
  e che l'exit code non distingue da un repo a posto.
- **`VUOTO` su un indice** è un overlay inizializzato e mai popolato: uscita 0, stato legittimo,
  e resta scritto perché «nessun rilievo» non si legga come «ho guardato e va bene». **`CATALOGO`**
  è un overlay ritirato e dichiarato tale: uscita 0, e `RITIRATA` è il rilievo di una pagina
  rientrata sotto un prefisso ritirato.
- **`deixis-audit` su un function repo appena nato esce 3**, e non è un difetto: uno strato
  curato in chiaro non ce l'ha ancora. Diventa 0 quando dichiari la prima area, e un'area si
  dichiara **dopo** la passata sull'esistente — uno standard non blocca su un corpus che lo
  precede. Il suo riepilogo porta anche gli **esenti per data nel nome**: un audit datato non è
  un rilievo, e il conteggio sta lì perché «0 rilievi» accanto a sette esenti non è lo stesso
  verdetto di «0 rilievi» accanto a zero.
- **`rules-audit` non legge il repo: legge i tre file di regole fra loro.** Ognuno dei tre
  strumenti risponde bene sul proprio perimetro, e una pagina dichiarata su un asse solo esce
  pulita da tutti e tre, perché due non la stanno guardando. Un rilievo lì nomina il file e
  l'asse che gli manca; sul repo senza overlay dice quale asse non ha, ed esce 0.

<!-- kit:normativo -->
**Se riscrivi a macchina una sezione di testo, conta prima e dopo.** Un riflow automatico che
cerca «il paragrafo fino alla riga vuota» applicato a un elenco puntato senza righe vuote fonde
le voci in una sola, e non lo dice: lo strumento esce pulito, il contenuto è sparito. Prima di
fidarti di una riscrittura automatica su un elenco, conta le voci prima e dopo e verifica che
il numero coincida.
<!-- /kit:normativo -->

## 1-bis. Quando ti chiedi cosa non è ancora entrato nella kb

C'è un settimo strumento, e **non è un controllo pre-commit**: non si esegue prima di committare, e
le pendenze che elenca non sono un compito. Risponde a un'altra domanda, «cosa di questo repo non è ancora
entrato nella kb», e si prende in mano quando quella domanda te la fai.

```sh
<kit>/scripts/ingest-audit .
```

**Per primi elenca gli originali fuori posto**, dove il repo dichiara i suoi archivi in `.kit-archives`, anche se poi esce 2:
un documento che git ignora, una riga di `originals.md` che non porta all'originale. Quelli si sistemano, e ogni voce dice come.

**Non legge nessun file di regole**, quindi la convenzione «uscita 3 non è un pass» del punto
sopra qui non vale, e i suoi esiti si leggono così:

- **uscita 2**: il repo non ha, nell'ultimo commit, `index.md` e un journal (`log.md` o `log/`), cioè non è onboardato
  all'overlay;
- **uscita 0**: ha guardato, ed elenca i domini mai indicizzati più i file di strato 0/1
  cambiati dopo l'ultimo `coverage:` del journal. Se un `coverage:` non c'è, lo dice e considera
  pendente tutto lo strato 0/1 elencato in `index.md`;
- **uscita 3**: il `coverage:` c'è ma il suo commit non è nella history (un rebase, un clone
  shallow), oppure in un clone shallow la storia che c'è non basta a dire quale sia l'ultima voce, oppure il
  journal non si legge (cifrato su un clone senza la chiave, o un filtro che fallisce), quindi la misura non si
  può fare.

Le pendenze che elenca **non sono lavoro arretrato**: la cura è un momento separato dal deposito,
e la maggior parte dello strato 0 sta legittimamente lì senza un curato che la riassuma.

## 2. Il gate, e il triage del verdetto

Prima di lanciarlo dichiara criterio d'uscita e tetto ai giri: `.claude/rules/review-gate.md`
dice come, nella sezione «Quando il gate ha finito».

```sh
<kit>/scripts/review-gate --branch u/<github-username> <repo>
```

Impiega qualche minuto: lancialo in background. Poi:

<!-- kit:normativo -->
```sh
grep -e '\[FAIL\]' -e '\[WARN\]' -e '\[UPSTREAM\]' -e 'VERDICT' -e 'COPERTURA' -e '^review-gate: ' -e '^== ESITO' -e '^-- WARN' -e '^-- politica del gate' -e '^-- livello del diff' -e '^-- commit rivisto' -e '^-- fetch da origin' -e '^-- non so che cosa ha origin' <output>
```

- `VERDICT: FAIL` → correggi i `[FAIL]`, e solo quelli. Rilancia.
- `VERDICT: PASS` (uscita 0, oppure 3 = mergia chi possiede il repo) → **questo giro** è
  passato; se il gate ha stampato **livello 3** ed è il primo, il blocco non è chiuso: ne resta
  uno con l'altro provider, e come si lancia lo dice `.claude/rules/review-gate.md`, sezione
  «Quando il gate ha finito». A livello 1 e 2 un `PASS` chiude. I `[WARN]`
  si smistano secondo lo stesso file, sezione «Come si legge il verdetto del review gate».
- `[UPSTREAM]`, sotto qualunque verdetto → rilievi su ciò che il kit ti spedisce e tu non
  possiedi: i file copiati byte per byte, le righe che stanno dentro un blocco normativo, e
  quelle di `onboarding.md` e `clone-update.md` che il gate riconosce nel template. Le dichiara
  come `<file>:<prima>-<ultima>`. Non si correggono qui, si aprono come
  issue sul tracker del kit. Stessa sezione dello stesso file. Il filtro qui sopra li cerca
  apposta: senza, spariscono. Le voci `COPERTURA` e `^review-gate: ` cercano la
  **copertura** e le righe che il gate stampa di suo, e le voci `politica del gate` e
  `livello del diff` la politica che sta usando e il livello che ne esce: marcatore non ne
  hanno, e senza sparirebbero uguale, per la stessa ragione. Della politica conta la **fonte**:
  se la riga è `-- politica del gate: default del kit: …` il gate non ha usato la politica
  dell'istanza, e il resto della riga dice perché. Se la voce di questo repo la politica la
  dichiara, il gate non l'ha trovata, perché gira da un worktree, da un clone fuori dall'umbrella
  o con un altro nome, perché il repo è l'umbrella stesso, o perché `REVIEW_GATE_MANIFEST` indica
  un file che quella voce non ce l'ha, e il livello che stampa non è quello
  dell'istanza: come si rilancia lo dice `.claude/rules/review-gate.md`, sezione «Quando il gate
  ha finito». Le voci `commit rivisto`, `fetch da origin` e `non so che cosa ha origin` dicono
  quale commit il gate ha rivisto, e se il confronto col branch spinto è stato fatto sul remote di
  adesso o su un ref dell'ultimo fetch: anche loro senza marcatore. La voce `== ESITO` dice com'è finito il
  giro e, in coda, **chi ha dato il verdetto**: provider e modello, e se vengono dalle variabili o dal
  default. È da lì che si copiano quando si chiude il blocco. La voce `-- WARN` nomina, fra l'altro, i file di
  testo che il revisore non ha potuto leggere perché non sono in UTF-8: li legge una persona. Di immagini e altri
  binari il revisore sa solo che sono cambiati, e li nomina la riga `file binari`, che si legge nell'output. Quello che il filtro ti dà
  sono le righe col marcatore; i
  conteggi e gli elenchi completi stanno nelle sezioni del gate e nelle note sotto
  `== ESITO`, che si leggono per intero.
- `[FAIL]` → un `[FAIL]` nomina **un'occorrenza**, non l'inventario della sua classe: prima di
  correggere cerca la stessa specie su **tutto il diff**, non nel solo file segnalato. Il
  reviewer dichiara in coda a ogni `[FAIL]` se l'ha cercata altrove e con quale esito; se
  quella coda manca, cercala tu. Correggerne una per giro consuma il tetto un'istanza alla
  volta, e a ogni giro l'output sembra dire «ne restava una».
- **La copertura**, e compare solo sopra i 60.000 byte di diff, dove il gate consegna il diff
  per path invece di incollarlo. Lì il reviewer scrive, prima del verdetto, una riga
  `COPERTURA: aperti <n>/<N> file del manifesto — non aperti: ...`: leggila, perché è quella
  che dice **dove non è arrivato**. Tre cose il gate le stampa da sé, e sono tre perché
  mandano a guardare in posti diversi: se quella riga **manca**, se il suo `<N>` non è quello
  del manifesto **consegnato**, e se è scritta in una forma che il gate **non sa rileggere**.
  Nessuna delle tre cambia il verdetto e nessuna delle tre è un difetto del tuo branch:
  cambiano come si legge il `PASS`, che lì vuol dire «non giudicato su tutti» e non «tutti
  guardati». Se ti serve la copertura piena, rilancia.
- Uscita 2 con una riga `review-gate: il verdetto del reviewer non si capisce` → una riga `VERDICT:` c'è,
  ma non vale né `PASS` né `FAIL`: non è una delle due forme, o due si contraddicono, o dopo c'è altro
  testo, o è un `PASS` accanto a un rilievo `[FAIL]`. La riga dice quale. Si leggono i rilievi, si correggono i `[FAIL]` e
  si rilancia.
- Uscita 2 con una riga `review-gate: mi sono fermato prima della fine` → il gate si è rotto, o qualcosa lo ha
  interrotto: non c'è un verdetto, anche se sopra si legge `VERDICT: PASS`. Si rilancia. Solo con `--merge`, se una
  riga `== ESITO` dice che cosa ne è del merge, vale quella. E un'uscita 1 senza `== ESITO: FAIL` non è una
  bocciatura: anche lì il gate si è fermato da sé, e si rilancia.
- Uscita 2, senza `VERDICT:` → il gate non ha giudicato: si legge il messaggio **per intero
  nell'output**, che nomina la causa. Il filtro qui sopra ne pesca solo la riga `review-gate:`, e
  il rimedio sta nelle righe rientrate sotto: per esempio i comandi che riallineano il branch locale
  col branch spinto quando il gate si ferma perché il locale è indietro, divergente o riscritto.
- Uscita 2, o il codice di un segnale (129, 130, 143) se il gate è stato interrotto, con una riga `review-gate: verdetto PASS`, solo con `--merge` → il verdetto c'è e il
  merge no (`MERGE NON FATTO`), o c'è in locale e non si sa se sul remote (`MERGE INCERTO`, push
  uscito con errore, interrotto o mai partito): il filtro qui sopra ne mostra la prima riga e quella `== ESITO`, e il messaggio per intero,
  che si legge nell'output, dice quale passo non è riuscito, dove è rimasto il working tree e che cosa fare. Con `MERGE INCERTO`, se il merge sul remote non c'è, prima si riporta `main` dov'era
  col comando che il gate stampa (se non ne stampa, `main` non si tocca e si chiede alla persona), e se `main` sul remote è andato avanti lo si aggiorna. Tolta la
  causa, il gate si rilancia; solo dopo un merge in conflitto prima si porta `main` aggiornato nel
  branch, perché come si risolve nessuno l'ha rivisto. Il gate
  mergia lo stesso commit che il reviewer ha visto, quindi `MERGE NON FATTO` esce anche quando
  durante la review si è mosso il branch o il working tree della review, o `main` in un modo che
  cambia il diff: lì basta rilanciarlo, e i commit comparsi sull'HEAD staccato li ha salvati su
  `gate-rescue-*`. Esce anche quando `main` ha commit che il remote non ha, che il push del gate
  porterebbe sul remote senza review: lì prima si mettono su un branch da rivedere e si riporta
  `main` dove sta sul remote. Le righe che cominciano per `!!`, vicino alla riga d'esito, che il filtro qui
  sopra non pesca, dicono dove li ha salvati e che cosa farne: per i commit fatti sull'HEAD staccato il
  comando che li porta nel branch e il working tree da cui lanciarlo, per quelli fatti e poi
  lasciati il branch da guardare, e se un salvataggio non è riuscito lo sha da salvare a mano. Si
  leggono per intero prima di rilanciare. Con il reflog di HEAD spento i commit fatti e poi
  lasciati il gate non li vede, e lo dichiara con una riga `-- reflog di HEAD spento`, che il
  filtro non pesca: si cerca nell'output.
- Una riga `review-gate: ATTENZIONE, <branch> si e' mosso durante la review`, sotto ogni esito in
  cui il merge non lo fa il gate → il verdetto vale per lo sha che la riga nomina, non per la punta di adesso: chi
  mergia a mano mergia quello sha, o si rilancia il gate.
- Una riga `review-gate: ATTENZIONE, origin/<branch> adesso e' <sha>`, sotto qualunque esito → mentre la
  review girava qualcuno ha spinto commit che nessuno ha rivisto, e chi unisce la PR dal forge li porta
  dentro: prima si prende la punta spinta e si rilancia il gate. Il codice di uscita non lo dice.
- Uscita 4, senza `VERDICT:` → non c'era niente da riesaminare: nessun branch avanti a `main`,
  oppure diff vuoto. Capita lanciandolo prima di committare o da `main`; da un branch con commit
  suoi fuori da `u/**` e `agent/**` il gate esce invece 2 e chiede `--branch`. Un
  controllo che legge l'exit code deve distinguerla da un `PASS`: non è un giudizio. Se sotto c'è una riga
  `review-gate: ATTENZIONE`, `main` ha commit che il remote non ha, forse il merge di un giro interrotto:
  si guarda sul remote, e se non c'è si rilancia con `--branch` e il nome di quel branch, e si esegue il
  comando che il gate stampa. Se non ne stampa, `main` non si tocca e si chiede alla
  persona: quel merge può averlo fatto lei, o `main` può essere andato avanti.
<!-- /kit:normativo -->

## 3. La lista di chiusura

```sh
git status --short                                             # vuoto
git -C <ogni-repo-toccato> fetch origin main
git -C <ogni-repo-toccato> rev-list --count refs/heads/main..refs/remotes/origin/main   # 0 = main locale allineato
```

Poi le domande che non hanno un comando. Cosa rispondere lo dicono `.claude/rules/review-gate.md`,
sezione «Quando il gate ha finito», e `.claude/rules/claims.md`; qui si controlla solo
che siano state poste.

1. Criterio, tetto e giri effettivi sono nel commento che chiude il blocco?
2. La PR è mergiata, o il merge è stato proposto a chi possiede il repo?
3. Quello che è saltato fuori per strada è diventato una issue o una nota dell'org, invece di
   essere assorbito nello stesso blocco?
4. Lo sweep sui residui è stato fatto, e si è detto cosa ha trovato?
5. Le memorie o il journal riflettono lo stato finale?
6. Il prossimo blocco è stato nominato, senza iniziarlo?
