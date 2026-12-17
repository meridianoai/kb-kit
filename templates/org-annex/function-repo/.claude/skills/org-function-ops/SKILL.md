---
name: org-function-ops
description: Operational hub for the <org> <function> function repo and its SaaS tool stack. Use when working under the kb-<function> repo and you need to operate one of the function's apps or find where its credentials and playbooks live.
---

# <org>-<function>-ops

Hub operativo della funzione **<function>** di <org>. Questa skill è l'*indice* delle
app che la funzione usa e di come pilotarle: layer di orchestrazione, non duplica la
logica delle app, punta al transport giusto.

> Istanziazione: rinomina la cartella in `<org>-<function>-ops` e allinea `name:` nel
> frontmatter (deve coincidere col nome cartella; description su UNA riga). Poi elimina
> questo blocco.

## Three-layer model

1. **Credentials** — i segreti vivono git-crypt'd in questo repo. Una home per
   segreto, nessuna duplicazione (regola access-lattice per i servizi condivisi), e sotto
   una chiave i cui key holder, persone e host, hanno titolo al potere che il segreto dà:
   lo decide il blocco «Dove va una credenziale» di `access-matrix.md` nell'umbrella.
2. **Transport** — come si parla con un'app: MCP hosted, script API locale
   (`tools/<service>/`), o browser automation per i task UI-only.
3. **Orchestration** — questa skill: registry + playbook.

## App registry

| App | Purpose | Transport | Secret home | Reference |
|-----|---------|-----------|-------------|-----------|
| <App> | <scopo> | API script `tools/<service>/<script>.py` | `credentials/<service>.secret.md` (git-crypt) | `references/<service>.md` |

Quando una nuova app entra nello stack: aggiungi una riga qui, colloca il segreto
secondo il suo transport, aggiungi `references/<service>.md`. Tutto qui. (Le cartelle
`credentials/` e `references/` nascono col primo servizio: non esistono a vuoto.)

## Common playbooks

- <playbook ricorrente> → `references/<service>.md`.

## Dove si modifica

Skill, script, registry e segreti si modificano come ogni altro file di questo repo: lo
dice il `CLAUDE.md`, e questa skill non ne porta una regola propria. Eseguire i tool
(chiamate API, download) è possibile da ogni clone col repo git-crypt-unlocked.
