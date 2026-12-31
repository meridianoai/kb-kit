# curation — dall'originale alla pagina che qualcuno mantiene

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

Come un originale già entrato in un function repo diventa una pagina curata che qualcuno
mantiene: ammissione che può rifiutare, nome, frontmatter, voce di indice, voce di journal, e
le righe con cui il repo dichiara che quella pagina esiste. Conversazionale e propose-first: un
umano legge il piano intero e lo conferma prima di ogni scrittura, e lo strumento scrive solo
con il gesto esplicito.

La procedura a mano che questa skill esegue sta in `docs/curation.md`, che viaggia con il
repository di distribuzione del kit. Quella pagina è la specifica; questa skill la esegue e non
la sostituisce.

**Gli ADR citati in questo componente sono quelli del kit**, e non viaggiano con la skill: se
non hai il clone del kit, i rimandi dicono da dove viene una regola e non sono un file che puoi
aprire. Quello che serve per eseguire il flusso è tutto qui e nelle regole del repo in cui
scrivi (`CLAUDE.md` e `.claude/rules/curated-layer.md`).

## Non è

- **Non è la skill di triage.** Quella è come il materiale **entra** in un'istanza: staging,
  audience, sensibilità, deposito nello strato 0. Questa è che cosa quel materiale **diventa**
  quando qualcuno decide di affermare qualcosa su di lui. Le due si incontrano in un punto solo,
  la voce di journal: il triage chiude con `seed`, la cura non lo scrive mai.
- **Non è `ingestion/`.** Quello è il motore che costruisce relazioni tipizzate da materiale già
  entrato. Una pagina curata non è un arco del grafo: è un documento che afferma.
- **Non è un permesso di scrittura.** Produce file su un branch, e a `main` si arriva per la strada
  che il repo ha già: nel profilo semplice quella della sezione «Come si porta una modifica a
  main» del suo `CLAUDE.md`, nel rigoroso, e in un'organizzazione nata prima dei profili, il review gate. La skill non ne duplica nessun criterio, e non toglie nessun controllo a nessuno: chi vuole scrivere quei
  file a mano può, esattamente come prima.
- **Non è obbligatorio per lavorare.** Le regole di merito viaggiano per esteso in ogni function
  repo (`CLAUDE.md` e `.claude/rules/`), che per la regola di audience è self-contained, e la procedura sta in
  `docs/curation.md`. Chi non ha installato la skill non è bloccato: la skill rende il gesto
  comodo e uniforme, non possibile.

## I file

- `SKILL.md` / `AGENTS.md` — gli entrypoint della skill `kb:curate` (frontmatter Claude
  Code e mirror per agenti generici; stesso corpo).
- `references/plan.md` — il contratto del file di piano, cioè che cosa un umano conferma e che
  cosa lo strumento scrive.

**Il manifest è quello della skill di triage**, e non ce n'è un secondo formato: `triage.json` lo
scrive l'host una volta per istanza, e il suo contratto completo sta in
`triage/references/manifest.md`. Su una kb personale senza umbrella, per curare il tier che tiene
`triage.json` nella propria radice, o un tier che non sta in una sottocartella diretta di quella
radice, serve un secondo file nello stesso formato, fuori dal repo del tier: lo dice
`docs/adoption.md`, passo 7. Lo stesso vale, in qualunque istanza, da un worktree o da un clone in una cartella con
un nome diverso da quello della voce.
Questa skill ne legge sette chiavi e le elenca nella propria `SKILL.md`, con che cosa fa quando
una manca.

## Come si installa

La skill è un **engine multi-tenant**: opera su più istanze, quindi si installa per-utente
(`~/.claude/skills/`, `~/.agents/skills/`) e **non si copia dentro un function repo**. Un fork
per org sono N copie della stessa logica che divergono al primo caso particolare.

Le strade per installarla sono due, e il README di kb-kit, il repository di distribuzione, le
descrive nella sezione «Installazione»: il plugin di Claude Code `kb@kb-kit`, da cui compare
come `kb:curate`, e il clone diretto con un link per-utente, con cui su Claude Code
si invoca come `/kb-curate`.

L'engine non conosce nessuna istanza: tutto ciò che è specifico lo inietta il manifest, che
scrive l'host. Il kit spedisce il motore che lo legge, non il file — stessa forma di `triage/` e
di `ingestion/`, e per lo stesso motivo.

## Cosa non c'è, ed è dichiarato invece che omesso

- **Lo strumento sta in `scripts/`, non qui.** `scripts/curate-page` è della stessa specie dei
  sei audit: gira **contro** un repo, dal clone del kit, e chi lo invoca lo invoca nella
  forma `python3 <kit>/scripts/<nome> .` che `docs/curation.md` già prescrive cinque volte
  nella stessa pagina. Metterlo qui produrrebbe una seconda forma di invocazione nella stessa
  pagina, e una terza radice di suite da nominare accanto alle due che il kit già ha. La
  cartella `ingestion/scripts/` non è il precedente che sembra: esiste perché quel componente è
  stato estratto da un altro repository con la propria suite e il proprio changelog.
  **Come la skill trova quello strumento** è scritto nella `SKILL.md`, e si risolve dal path
  reale della directory della skill: vale per tutti e due i canali di installazione.
- **L'idempotenza non è decisa, e qui non si decide.** Che cosa si faccia di un secondo giro di
  cura sullo stesso originale — su cosa si riconosce, e cosa farne — non ha ancora una misura
  su cui deciderla, e deciderla senza sarebbe progettare a priori la parte non provata. Lo
  strumento intanto rifiuta di sovrascrivere una pagina che esiste già.
- **La skill non lancia il gate e lo strumento non committa.** Dove il gate c'è, è un comando che
  la skill stampa e non esegue; il commit lo fa la sessione. Git non si
  reimplementa, e il guard sull'albero sporco dello strumento ha senso proprio perché dopo
  `--apply` ciò che è in staging è esattamente ciò che ha scritto lui.
- **La via con cui una skill engine arriva a chi si onboarda** non è dichiarata da nessun
  documento, e i tenant su cui opera non sono enumerati da nessuna parte. Vale per tutte
  le skill engine del kit, e questo componente non lo risolve.

## Dove sta il perché

`adr/0008-curated-layer-standard.md` (ammissione, nome, registro dello strato curato, e
l'addendum che dice contro chi vale la promessa del gate sui commit di un giro di cura),
`adr/0005-intake-triage.md` (il prefisso di famiglia delle skill engine, e perché la cura è un
file nuovo che linka l'originale), `adr/0012-deposit-provenance-contract.md` (perché la cura è
una fase a sé rispetto al deposito) e `adr/0009-layer-zero-placement.md` (dove sta lo strato 0,
che il manifest non dichiara e che il kit assume).
