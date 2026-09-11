# Template tier-personale (harness di un tier mono-audience)

> Questo README resta nel kit: e' la guida di istanziazione, non un file che viaggia
> dentro l'istanza. Solo i file elencati nei passi vengono copiati.

Scheletro dell'**harness** di un tier con una sola audience (il tier personale, ma vale per
qualunque tier che non abbia bisogno di governance multi-persona). Estratto da un tier reale
(2026-07). Architettura: ADR 0001 (tre strati) + ADR 0004 (tassonomia dell'harness).

Il caso **lavoro individuale/freelance** è fra i target: l'ontologia del kit lo prevede già
col tipo di nota `brief` («opportunity freelance», `ontology/ontology.md`).

Differenza rispetto a `../org-annex/`: qui non servono access matrix, branch per persona né
review gate multi-writer (un solo scrittore umano). Serve invece la parte che il caso company
non esercita: **capability ancorate al nodo** e **contratto di atterraggio** dei connettori.

## Passi di istanziazione

1. Copia nella radice del repo del tier: `.claude/`, `.agents/`, **`.gitattributes` e
   `.gitignore`**. I due dotfile non sono un accessorio: portano la cifratura armata, la
   normalizzazione dei fine riga, la carve-out sullo strato 0 e sui binari, e la regola
   "solo testo versionato". Un tier istanziato senza di loro e' un repo che promette
   integrita' e non la fa. `.agents/skills` e' un
   **symlink versionato** a `../.claude/skills`: serve perche' i runtime che seguono lo
   standard aperto trovino la skill senza duplicarla. Su Windows richiede
   `git config core.symlinks true` e i privilegi per crearli; senza, arriva come file di
   testo contenente il path e la skill non viene scoperta, in silenzio. Se il tier vive
   solo su nodi POSIX il caso non si pone.

   Il `.gitignore` di questo template **versiona per eccezione** (`*` piu' una whitelist),
   quindi un file nuovo alla radice nasce ignorato finche' non lo si dichiara. La riga
   `!.kit-tier` c'e' gia' e va tenuta: e' la dichiarazione di tier che il privacy guard
   legge, ed e' committata per costruzione. Senza quella riga `git add` la rifiuta e il
   guard rifiuta ogni commit dicendo che non e' tracciata, cioe' la dichiarazione e'
   inadottabile proprio nel template dove il tier E' l'unita' di istanza. Vale come
   precedente per qualunque artefatto per-repo che il kit aggiunga domani: qui si dichiara
   o non esiste.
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
   `<App>`, `<scopo>`, `<service>`, `<repo>`, `<script>`, `<tool>`, `<area>`, `<pkg>`.

## Audience dei riferimenti

Come per l'org-annex: cio' che viaggia dentro il tier cita solo documenti che chi legge
quel tier possiede. La skill `<tier>-ops` e' scritta self-contained per questo. Check
meccanico: `scripts/refs-audit <repo>`.

## Cosa NON copiare da qui

Se il tier è condiviso con altre persone o con un'org, non è questo il template: usa
`../org-annex/` (function repo, access matrix, branch per persona, review gate).
