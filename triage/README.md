# triage — la porta d'ingresso del materiale

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

Come un file che viene da fuori entra in un'istanza costruita con questo kit: staging unico, tre
decisioni in ordine — se quel materiale debba entrare affatto, per quale audience, con quale
sensibilità — deposito nello strato 0 del function repo giusto, voce di journal, PR.
Conversazionale e propose-first: un umano conferma prima di ogni scrittura.

Estratto il 2026-08-09 dal primo giro reale, fatto **a mano** su un'istanza pilota seguendo la
sezione «Ingresso di materiale» che quel giro ha scritto. È la sequenza che
`adr/0005-intake-triage.md` si dà nella Decisione 6, e discende da ADR 0002 D6.5: il kit si
estrae dal pilota, non si progetta a priori. Le decisioni stanno in quell'ADR, non qui.

**Gli ADR citati in questo componente sono quelli del kit**, e non viaggiano con la skill: se
non hai il clone del kit, i rimandi dicono da dove viene una regola e non sono un file che puoi
aprire. Quello che serve per eseguire il flusso è tutto qui e nelle regole del repo in cui
atterri (`CLAUDE.md` e `.claude/rules/intake.md`).

## Non è

- **Non è `ingestion/`.** Quello è il motore che trasforma materiale **già entrato** in
  relazioni tipizzate; questo è come il materiale entra. Il triage alimenta l'ingestion, non la
  sostituisce e non ne è una variante: chiude con `seed`, e `ingest` è un momento diverso che
  arriva dopo.
- **Non è un permesso di scrittura.** Produce commit su un branch e una PR, e a `main` si arriva per la
  strada che il repo ha già: nel profilo semplice quella della sezione «Come si porta una modifica
  a main» del suo `CLAUDE.md`, coi controlli del kit sul forge; nel rigoroso, e in un'organizzazione nata prima dei profili, il review gate
  (classificazione dei tier di rischio, riferimenti, fedeltà, ontologia, domini). Il triage non ne
  duplica nessun controllo.
- **Non è obbligatorio per lavorare.** Le regole viaggiano per esteso in ogni function repo
  (`CLAUDE.md` e `.claude/rules/`), che per la regola di audience è self-contained. Chi non ha installato la skill
  non è bloccato: la skill rende il lavoro comodo e uniforme, non possibile.

## I file

- `SKILL.md` / `AGENTS.md` — gli entrypoint della skill `kb:triage` (frontmatter Claude
  Code e mirror per agenti generici; stesso corpo).
- `references/manifest.md` — il contratto di `triage.json`, il file che ogni istanza scrive per
  sé e che il kit non spedisce compilato (il template dell'umbrella personale ne porta lo
  scheletro).

## Come si installa

La skill è un **engine multi-tenant**: opera su più istanze, quindi si installa per-utente
(`~/.claude/skills/`, `~/.agents/skills/`) e **non si copia dentro un function repo**. Un fork
per org sono N copie della stessa logica che divergono al primo caso particolare.

Le strade per installarla sono due, e il README di kb-kit, il repository di distribuzione, le
descrive nella sezione «Installazione»: il plugin di Claude Code `kb@kb-kit`, da cui compare
come `kb:triage`, e il clone diretto con un link per-utente, con cui su Claude Code
si invoca come `/kb-triage`.

L'engine non conosce nessuna istanza: tutto ciò che è specifico lo inietta il manifest, che
scrive l'host. Il kit spedisce il motore che lo legge, non il file — stessa forma di
`ingestion/`, e per lo stesso motivo.

## Cosa non c'è, ed è dichiarato invece che omesso

- **Nessuno script.** I due controlli deterministici del flusso — avere la chiave del pattern
  di destinazione **prima** di scrivere, e rileggere il blob nell'indice **dopo** — sono
  comandi, e stanno per esteso nella sezione che ogni function repo riceve. Non sono codice di
  questo kit e non hanno test: se un giorno lo diventano, il posto è qui e i test sono
  obbligatori.
- **L'idempotenza non è decisa**: su cosa si riconosce «lo stesso materiale» e cosa farne
  quando lo si riconosce. Il primo giro reale non l'ha esercitata — undici file entrati in un
  colpo solo, nessuno ridepositato — quindi non esiste la misura su cui deciderla, e deciderla
  senza sarebbe progettare a priori la parte non provata. L'ADR la nomina come punto aperto.
- **Quando un originale binario diventa un documento curato**: **deciso, e la risposta è che non
  lo diventa.** Un binario che congela una decisione non cambia più, quindi è una fonte e resta
  in `_raw/`. Quello che resta aperto è una domanda più stretta — se allo strato 0 vada
  affiancata una trascrizione diffabile di quel binario, e con quale fedeltà — ed è quella che
  la sezione spedita dichiara non coperta. **Per l'audio non è più aperta**: lì il derivato è la
  condizione d'ingresso e non una scelta, e i vincoli che deve soddisfare viaggiano per esteso
  dentro la sezione spedita, insieme al resto. La decisione sta in
  `adr/0011-audio-derivative-contract.md`, che come gli altri ADR non viaggia con la skill.
- **La porta d'ingresso per chi non ha il clone** — i *consumer* di ADR 0002 D1 — è nominata
  dall'ADR 0005 e non costruita.
