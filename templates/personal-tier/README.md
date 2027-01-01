# Template tier-personale (harness di un tier mono-audience)

> Questo README resta nel kit: è la guida di istanziazione, non un file che viaggia
> dentro l'istanza. Solo i file elencati nei passi vengono copiati.

Scheletro dell'**harness** di un tier con una sola audience (il tier personale, ma vale per
qualunque tier che non abbia bisogno di governance multi-persona). Estratto da un tier reale
(2026-07). Architettura: ADR 0001 (tre strati) + ADR 0004 (tassonomia dell'harness).

Il caso **lavoro individuale/freelance** è fra i target: l'ontologia del kit lo prevede già
col tipo di nota `brief` («opportunity freelance», `ontology/ontology.md`).

Differenza rispetto a `../org-annex/`: un tier non ha branch per persona né review gate
multi-writer (un solo scrittore umano). Serve invece la parte che il caso company non esercita:
**capability ancorate al nodo** e **contratto di atterraggio** dei connettori. Una kb personale
con più tier ha un'access matrix: nella radice della kb, che è l'umbrella personale
(`../personal-umbrella/`), o nel tier capofila se la kb non ha una radice. Una kb di un tier solo
non ne ha bisogno.

**Le regole comuni a ogni tier** stanno nel `CLAUDE.md` di questo template, dentro blocchi
normativi che si copiano uguali in ogni tier: chi può vedere, dove stanno gli originali, la
cifratura decisa dal path e il segnaposto dei segreti, la chiave del tier, la soglia, i nomi, il
README corto, il controllo periodico, il substrato dei dati. `scripts/template-check` dice a chi lo
esegue se un tier li porta. Il resto del `CLAUDE.md` è del tier: la riga che dice chi lo legge, la
soglia, le sue regole d'ingresso.

## Passi di istanziazione

In una kb personale costruita da zero, `scripts/setup-instance` con `"kind": "personal"` (la
skill `kb:setup`) esegue la parte meccanica di questi passi per ogni tier, insieme a quelli
della radice; il registro delle app (passo 3) e i segnaposto della skill restano a una persona, e
lo strumento lo stampa in coda. I passi restano la specifica, e servono a chi adotta un tier che
c'è già.

1. Copia nella radice del repo del tier: **`CLAUDE.md`**, `.claude/`, `.agents/`,
   **`.gitattributes`, `.gitignore` e `.kit-archives`**. Il `CLAUDE.md` porta le regole comuni ai tier: un tier
   senza riceve le regole solo dalla skill di triage, quando parte. I tre dotfile non sono un
   accessorio: portano la cifratura armata, la normalizzazione dei fine riga, ciò che non si versiona
   e l'archivio degli originali. Un tier istanziato senza di loro è
   un repo che promette integrità e non la fa. `.agents/skills` è un **symlink versionato** a
   `../.claude/skills`: serve perché i runtime che seguono lo standard aperto trovino la skill
   senza duplicarla. Su Windows richiede `git config core.symlinks true` e i privilegi per crearli;
   senza, arriva come file di testo contenente il path e la skill non viene scoperta, in silenzio.
   Se il tier vive solo su nodi POSIX il caso non si pone.

   In `.kit-archives` scrivi dove stanno documenti, immagini ed esportazioni, che in git non entrano: una
   riga `archive:` per archivio, e ne serve almeno uno. Da lì in poi il pre-commit, dove gli hook sono
   attivi, rifiuta un binario aggiunto e dice dove va. Il `.gitignore` non ignora nessun documento, apposta:
   uno ignorato resta su un disco solo, e nessun controllo lo dice.
2. Rinomina la cartella skill in `<tier>-ops` e allinea `name:` nel frontmatter (DEVE
   coincidere col nome cartella). Elimina il blocco-nota di istanziazione dentro `SKILL.md`.
3. Compila l'**App registry**: una riga per app, cinque campi obbligatori (transport, secret
   home, nodo di esecuzione, landing path, stato). Una riga con stato "da attivare" è
   legittima e utile: dice cosa manca.
4. `tools/`, `credentials/`, `references/`, `_raw/` si creano col primo connettore: non
   esistono a vuoto.
5. Se il tier ha un overlay LLM-wiki, aggiungi `index.md` e `log.md` seguendo l'ontologia del
   kit (`../../ontology/ontology.md`) e ADR 0001; l'harness resta fuori dal grafo.
6. Sostituisci i placeholder: `<tier>` (nome del tier e della skill), `<nodo>` (primary),
   `<App>`, `<scopo>`, `<service>`, `<repo>`, `<script>`, `<tool>`, `<area>`, `<pkg>`. Nel
   `CLAUDE.md` compila le parti fuori dai blocchi (chi legge il tier, la soglia, le regole
   d'ingresso) e lascia i blocchi come sono.
7. La disposizione del tier sul nodo, le chiavi e i nodi stanno nel `CLAUDE.local.md` del tier,
   che il `.gitignore` tiene fuori da git; mai nel `CLAUDE.md` della radice della kb, che arriva
   anche alle sessioni delle organizzazioni sotto di lei.

**Il guard «leggi prima di scrivere» questo template non lo registra**, perché un tier non ospita
repo annidati. Un tier che ne ospita lo copia dal template dell'umbrella personale
(`../personal-umbrella/.claude/hooks/read-before-write.py` e le sue voci in
`../personal-umbrella/.claude/settings.json`).

**La voce di scrittura del tier**, se il tier ne ha una sua, si dichiara in `writing/voices.md`
alla sua radice: è la convenzione di path che il kit fissa per il registro delle voci di un repo,
senza dipendere dallo strumento di scrittura che lo legge.

## Audience dei riferimenti

Come per l'org-annex: ciò che viaggia dentro il tier cita solo documenti che chi legge
quel tier possiede. La skill `<tier>-ops` è scritta self-contained per questo. Check
meccanico: `scripts/refs-audit <repo>`. Un rimando a un altro tier si scrive fra backtick, la cartella
del tier nella radice della kb e poi il percorso (`<tier>/docs/guida.md`): se quel tier è clonato e il
`triage.json` della radice lo elenca, lo strumento guarda se il file c'è, non chi può leggerlo.

## Cosa NON copiare da qui

Se nel tier scrivono altre persone, o è un repo di un'org, non è questo il template: usa
`../org-annex/` (function repo, access matrix, branch per persona, review gate). Altri lettori
non cambiano il template: un tier letto dalla famiglia resta un tier personale, finché scrive una
persona sola.
