# Template umbrella personale (la radice di una kb personale con più tier)

> Questo README resta nel kit: è la guida di istanziazione, non un file che viaggia dentro la kb.
> Solo i file elencati nei passi vengono copiati.

Scheletro della **radice** di una kb personale: un repo umbrella che fa da handbook della kb, con
dentro i tier clonati come cartelle ignorate da git, e a volte, sotto la stessa radice, le istanze
di qualche organizzazione, ciascuna col proprio umbrella. Ogni tier si costruisce da
`../personal-tier/`; questo template porta solo ciò che sta sopra di loro.

**Il nome.** *Umbrella* è il nome che il kit dà già al repo che contiene gli altri repo come cloni
annidati (`../org-annex/umbrella/`, e la voce del glossario), lo stesso che il mestiere usa per un
progetto che ne raccoglie altri (gli *umbrella project* di Mix, in Elixir). *Personal* è quello del
template gemello `../personal-tier/` e della *personal knowledge management*: una kb con un solo
scrittore, non necessariamente privata, perché un tier può avere altri lettori. Non si usa
*consumer*, che nel kit è il ruolo di chi legge senza clone attraverso una vista mediata.

## Che cosa porta, e perché la radice non porta regole di contenuto

Claude Code carica il `CLAUDE.md` di ogni cartella che contiene quella in cui una sessione parte,
quindi il `CLAUDE.md` di questa radice arriva **anche** alle sessioni aperte nei tier e nelle
organizzazioni sotto di lei; lo stesso vale per il suo `CLAUDE.local.md` e per ogni regola in
`.claude/rules/`, con o senza `paths`. Il suo `.claude/settings.json` invece si legge solo da una
sessione che sta nella radice. Da qui la divisione:

- `CLAUDE.md`: il solo instradamento, in un blocco normativo scritto in modo da restare vero letto
  da qualunque cartella sotto. Nessuna regola di contenuto, nessun dato di nodo o di chiave;
- `.claude/settings.json`: un hook `SessionStart` (`.claude/hooks/session-routing.py`) che, a una
  sessione aperta nella radice, dice che cosa si fa da lì ed elenca i repo (i tier da
  `triage.json`, le organizzazioni che trova sotto la radice); e il guard «leggi prima di
  scrivere» (`.claude/hooks/read-before-write.py`), lo stesso dell'umbrella delle org, che nega una
  scrittura con Write, Edit o NotebookEdit in un repo annidato che porta un `CLAUDE.md` proprio
  finché quel file non è entrato in contesto (le altre eccezioni le elenca l'intestazione dello
  script, fra cui una cartella col solo `AGENTS.md` e ogni scrittura da Bash);
- `access-matrix.md`: la mappa dei tier, che vincola la scelta dell'audience nel triage;
- `triage.json`: lo scheletro del manifest che le skill del kit leggono, una voce per tier;
- `.gitignore`: esclude i tier, le organizzazioni sotto la radice e lo staging `_triage/`;
- `writing/voices.md`: il registro delle voci di scrittura della radice, nella convenzione di path
  `writing/voices.md` che il kit fissa senza dipendere da nessuno strumento di scrittura. Un tier
  con una voce sua tiene il proprio `writing/voices.md` alla sua radice.

Le regole comuni ai tier non stanno qui: stanno nel `CLAUDE.md` di `../personal-tier/`, che ogni
tier porta. La radice non ha `onboarding.md`: un solo scrittore non ha persone da onboardare, e un
tier con altri lettori lo dice nel proprio README.

## Passi di istanziazione

Da zero, `scripts/setup-instance` con `"kind": "personal"` nel manifest (la skill
`kb:setup`) esegue la parte meccanica di questi passi e di quelli della guida del tier, e
misura lo stato in cui la kb nasce; ciò che resta a una persona (fra cui il registro delle app di
ogni tier e i segnaposto della sua skill) lo stampa in coda. I passi restano la specifica, e servono
a chi porta sul template una radice che c'è già.

1. Crea il repo della radice e copiaci `CLAUDE.md`, `.claude/`, `access-matrix.md`, `triage.json`,
   `.gitignore` e `writing/`.
2. Per ogni tier: una riga in `.gitignore` uguale alla cartella del tier, e una voce in
   `triage.json` con `name` e `path` (la cartella del tier dentro la radice). `branch` è il
   prefisso del branch di lavoro, per esempio `u/`, e il resto del nome lo sceglie chi lavora (dove
   si usa il review gate è lo username): è facoltativo, e quando manca triage e cura propongono un nome e lo chiedono prima di scrivere.
   `curated` lo usano tutti e due: la cura ci scrive, il triage ci deposita solo nelle cartelle
   `_raw/` che ha dentro. `archetypes` serve solo alla
   cura, che presuppone l'overlay (`index.md`) e su un tier senza overlay si rifiuta. `journal`
   serve anche al triage, che ci scrive la voce `seed` di ogni deposito: anche un tier senza
   overlay lo dichiara, e il file di registro (`log.md`) c'è prima del primo deposito. `gate` è
   facoltativo: senza, il review gate tratta ogni file curato di un tier col livello più alto, due
   revisori e il merge di una persona, anche con un solo scrittore.
3. Se sotto la radice stanno istanze di organizzazioni, sostituisci `<orgs>/` nel `.gitignore` con
   la cartella che le contiene, di solito `orgs/`; senza organizzazioni togli la riga. L'hook di
   avvio le trova fino a due livelli sotto la radice, purché portino `access-matrix.md` e `.git`,
   fuori dai tier e dalle cartelle il cui nome comincia con un punto o con un trattino basso (come
   lo staging `_triage/`), e dice quante cartelle o link non è riuscito a leggere, senza nominarli: lì
   un'organizzazione non comparirebbe nell'elenco.
4. Compila `access-matrix.md` fuori dai blocchi: un tier per riga, chi lo legge, che cosa ci va,
   e i segni che fanno riconoscere un suo materiale; la tabella delle chiavi per i tier cifrati con
   altri lettori.
5. Compila `writing/voices.md` col rimando alla voce di scrittura che usi.
6. Sostituisci i placeholder: `<kb>`, `<tier-1>`, `<tier-2>`, `<orgs>` e quelli di `triage.json`.
7. La disposizione della kb sul nodo, le chiavi e i nodi **non** vanno nel `CLAUDE.md` né in un
   `CLAUDE.local.md` della radice: arrivano anche alle organizzazioni. Stanno nel
   `CLAUDE.local.md` di un tier, o nella configurazione di chi possiede la kb.
8. Clona i tier dentro la radice, ciascuno costruito o aggiornato da `../personal-tier/`.

Il controllo: `scripts/template-check <radice> --template personal-umbrella`, e per ogni tier
`scripts/template-check <tier> --template personal-tier`. Senza `--template` lo strumento prova a
dedurre il template, stampa quale ha dedotto, e dove gli indizi non bastano si ferma; la riga del
template dedotto va letta, e dove conta si passa `--template`.

## Da dove si lavora

Il lavoro su un repo si fa da una sessione aperta in quel repo. Dalla radice si lavora sui file
dell'umbrella, sul triage, che ha lo staging nella radice, e sull'aggiornamento della kb al kit.
Dalla radice a un tier o a un'organizzazione l'instradamento dice `/cd <cartella del repo>`, o una
sessione nuova là: dopo `/cd` arrivano il `CLAUDE.md`, gli hook e le skill della destinazione, e una
scrittura passa, che la destinazione registri il guard oppure no. Vale se la sessione non ha letto le
regole di un altro repo, che dopo `/cd` resterebbero in contesto, e vuole Claude Code 2.1.348 o
successivo. Con una versione prima della 2.1.345, dopo `/cd` in un repo che registra il guard la prima
scrittura è negata a torto (misurato con la CLI 2.1.341, e passa con la 2.1.355): lì si apre una
sessione nella sua cartella. Da un repo a uno che non sta dentro la sua cartella si apre sempre una
sessione nuova, perché dopo `/cd` il `CLAUDE.md` e le skill del repo di partenza restano in contesto.

Questi gesti li dà l'hook di avvio, alla sola sessione aperta nella radice. Il `CLAUDE.md` porta ciò
che serve a ogni sessione sotto la radice: dove si fa il lavoro su un repo, che cosa si fa dalla
radice, e la sessione nuova fra due repo. Dove l'hook non gira resta la regola di fondo, aprire una
sessione nel repo: misurato con la CLI 2.1.355, una sessione aperta in una sottocartella
dell'umbrella (`_triage/`, `writing/`) riceve il `CLAUDE.md` della radice e non il testo dell'hook.

## Audience dei riferimenti

Come per l'org-annex: ciò che viaggia dentro la kb cita solo documenti che chi la legge possiede.
Check meccanico: `scripts/refs-audit <repo>`. Un rimando a un tier si scrive fra backtick, la sua
cartella in questa radice e poi il percorso (`<tier>/docs/guida.md`): se il tier è clonato e `triage.json`
lo elenca, lo strumento guarda se il file c'è, non chi può leggerlo.
