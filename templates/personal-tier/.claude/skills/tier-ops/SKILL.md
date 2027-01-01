---
name: tier-ops
description: >-
  Operational hub for the <tier> kb tier and its capture/ingestion stack. Use when working
  under the <tier> tier and you need to run one of its connectors, know which node can run
  it, where its output lands, or where its credentials and playbooks live: exports, capture
  connectors, tier credentials, tool registry.
---

# <tier>-ops

Hub operativo del tier **<tier>**. Questa skill è l'*indice* delle app che alimentano il
tier e di come pilotarle: layer di orchestrazione, non duplica la logica dei motori, punta
al transport e al **nodo** giusto. Il modello che segue è self-contained: per operare
qui non serve altra documentazione.

> Istanziazione: rinomina la cartella in `<tier>-ops`, allinea `name:` nel frontmatter,
> compila il registry, poi elimina questo blocco.

## Modello a quattro livelli

1. **Credentials** — tre specie, tre case: *statiche* in
   `credentials/<service>.secret.md` o nella `secrets.md` dell'area (git-crypt); *rotanti*
   (access token, cookie di sessione) nello store di nodo
   `${XDG_STATE_HOME:-$HOME/.local/state}/<tool>/`, permessi 600, mai committate (nel secret
   file resta al più un valore seed, che nessuno script riscrive); *di identità* nel repo del
   tier più il confine di fiducia dell'host che le usa.
2. **Transport** — engine esterno (repo installabile), script locale in `tools/<service>/`,
   MCP hosted, o browser automation per i task UI-only.
3. **Node** — quale nodo *può* eseguire la capability. Alcune sono ancorate per costruzione:
   API locali di un OS desktop, browser già loggato, detenzione di una chiave.
4. **Landing** — dove atterra l'output: una directory raw di pipeline o un archivio di `.kit-archives`, fuori
   dalla kb, con la riga in `<area>/_raw/originals.md`. Il routing successivo è del flusso di triage: **un solo contratto di
   atterraggio**, nessun percorso per-connettore.

## App registry

| App | Scopo | Transport | Secret home | Nodo | Landing | Stato |
|-----|-------|-----------|-------------|------|---------|-------|
| **<App>** | <scopo> | engine `<repo>` / script `tools/<service>/` / MCP | `credentials/<service>.secret.md` | <nodo che può eseguirla> | <path di atterraggio> | attivo / da attivare |

Quando una nuova app entra nello stack: aggiungi una riga, colloca il segreto secondo la sua
**specie** (non secondo il transport), dichiara nodo e landing, aggiungi
`references/<service>.md`. Due casi che non chiedono codice nuovo:

- una capability nata dentro un'istanza agente si **promuove** nel repo del tier appena la kb ha
  bisogno di invocarla, invece di riscriverla: mai due implementazioni della stessa capability;
- se per un servizio esiste già un server MCP ospitato, non si riscrive il client: si aggiunge una
  riga al registry con transport `MCP`. Il server gira fuori dal tier, quindi la riga dice anche
  quale credenziale gli si dà, e la chiave di cifratura di default del tier non è fra queste.

## Candidati non ancora nel registry

Elenca qui ciò che manca, ognuno con la decisione aperta e la raccomandazione. Una capability
già coperta da un'istanza agente (canale di messaggistica, scheduling) resta all'istanza: la
kb possiede il contratto di atterraggio, non una seconda implementazione.

## Convenzioni per `tools/` (valgono dal primo script)

- **Risoluzione credenziali a 3 livelli**: flag CLI → variabile d'ambiente →
  `credentials/<service>.secret.md`. È il ponte fra agente CLI e host gateway.
- **Nessun token scritto in un file versionato**: i valori rotanti si persistono nello store
  di nodo.
- **Path relativi al repo**: `REPO_ROOT = Path(__file__).resolve().parents[2]` per uno script
  in `tools/<service>/<script>.py`. Mai path assoluti.
- **Esecuzione**: ambienti effimeri (`uv run --with <pkg> python tools/...`), niente
  installazioni globali.
- **Scritture esterne**: default dry-run; le operazioni write passano da comandi espliciti
  documentati in `references/<service>.md`.

## Domini di scrittura

Gli agenti scrivono solo `_raw/` e l'overlay (se esiste). Lo strato curato lo scrive l'umano.
Convenzioni dell'overlay: quelle dell'ontologia adottata dal tier (index-first, l'overlay
linka e non duplica, mai valori di credenziali né dati che vengono da un file cifrato
nelle pagine in chiaro — quello è il confine che la cifratura difende, e un digest che lo
attraversa non è un digest).

## Node ownership

- Primary: <nodo>. Modifiche a skill, script, registry e segreti avvengono lì; i mirror fanno
  pull.
- Un nodo secondario **esegue** i connettori che solo lui può eseguire, con dominio di
  scrittura limitato a staging e raw. Nessuna scrittura sullo strato curato da
  lì. Se il secondario ha hook read-only, il landing è la sua area di staging e la promozione
  passa dal primary.
