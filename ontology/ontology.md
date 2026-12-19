# Ontologia — tipi, relazioni, frontmatter

Ontologia minimale-ma-estensibile per un vault navigabile da umano (Obsidian) e da LLM. Principio: **nomi di campo allineati a schema.org, senza prefissi namespace e senza `@context`**. Gli LLM li riconoscono nativamente; Obsidian (Properties, Dataview, Bases) li tratta come YAML semplice. Niente YAML-LD/OWL: costo alto, beneficio nullo a questa scala.

Doppio uso di questo file: documentazione umana **e** blocco da iniettare nello schema (CLAUDE.md/AGENTS.md) di ogni istanza.

## File riservati (gli unici token davvero standard: Karpathy + OKF)

- `index.md` — catalogo dell'overlay: una riga per pagina (link + sintesi). Letto per primo dall'agente, aggiornato a ogni ingest.
- `log.md` — append-only. Prefisso parseabile: `## [YYYY-MM-DD] <op> | <titolo>` (`grep "^## \[" log.md | tail`).
- `log/` — il journal a una voce per file del function repo: `log/YYYY-MM-DD-<username>--<slug>.md`, che comincia con lo stesso prefisso. Si legge dopo `log.md`, che tiene le voci di prima, nell'ordine di arrivo su `main` (`{ echo log.md; git log --first-parent --reverse --diff-filter=A --name-only --format= -- ':(glob)log/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md'; } | while IFS= read -r f; do [ -f "$f" ] && grep -h '^## \[' "$f"; done | tail`, da `main`; il pattern prende anche un file di dati col prefisso di data: voce è solo il nome intero).
- `CLAUDE.md` / `AGENTS.md` — lo schema operativo (come ingerire/interrogare/lintare).

## Tipi di nota (7 iniziali)

| `type` | Allineamento | Cartella (livello tier) |
|---|---|---|
| `person` | schema:Person | `people/` |
| `org` | schema:Organization | `orgs/` |
| `project` | schema:Project | area di lavoro |
| `concept` | schema:DefinedTerm + SKOS | `concepts/` |
| `source` | schema:CreativeWork | `wiki/sources/` (summary) |
| `event` | schema:Event | inline nel progetto / `events/` |
| `moc` | schema:CollectionPage | radice del cluster |

Aggiunte opzionali quando servono: `log` (meeting/journal), `brief` (opportunity freelance), `area` (responsabilita' continuativa).

## Frontmatter per tipo (esempi)

person:
```
type: person
name: "Nome Cognome"
aliases: []
worksFor: "[[Org]]"
jobTitle: ""
knows: []
email: ""
tags: [person]
updated: 2026-06-17
```

project:
```
type: project
name: ""
status: active   # active | paused | done | dropped
client: "[[Org]]"
startDate: 2026-01
endDate: ""
produces: []
tags: [project]
updated: 2026-06-17
```

source:
```
type: source
title: ""
author: ""
url: ""
publishedDate: ""
sourceType: article  # article | book | video | paper | email | talk
summary: ""
sources: ["_raw/..."]   # originale di provenienza
tags: [source]
updated: 2026-06-17
```

concept:
```
type: concept
prefLabel: ""
altLabel: []
broader: "[[Concetto padre]]"
narrower: []
related: []
definition: ""
tags: [concept]
updated: 2026-06-17
```

## Relazioni tipizzate (12 iniziali)

Via wikilink (eventualmente plugin `penfieldlabs/obsidian-wikilink-types`, che le sincronizza in frontmatter):

| Chiave | Significato | Direzione |
|---|---|---|
| `supports` | fornisce evidenza a favore | A -> B |
| `contradicts` | confligge con | simmetrica |
| `supersedes` | sostituisce (il target e' obsoleto) | A -> B |
| `prerequisite_for` | il target richiede prima questo | A -> B |
| `part_of` | e' componente del target | A -> B |
| `produces` | questo sforzo genera il target | A -> B |
| `implements` | istanza concreta del concetto target | A -> B |
| `references` | citazione generica (peso minimo) | A -> B |
| `knows` | relazione persona-persona (FOAF) | simmetrica |
| `works_with` | collaborazione professionale | simmetrica |
| `broader` | il target e' piu' generale (SKOS) | A -> B |
| `evolution_of` | sviluppo temporale da versione precedente | A -> B |

## Allineamento campi -> vocabolario (riferimento)

`type`->schema:@type, `name`->schema:name, `worksFor`->schema:worksFor, `jobTitle`->schema:jobTitle, `knows`->foaf:knows, `startDate`/`endDate`->schema, `status`->schema:status, `url`->schema:url, `author`->schema:author/dcterms:creator, `publishedDate`->schema:datePublished, `prefLabel`/`altLabel`->skos, `broader`/`narrower`/`related`->skos, `updated`->dcterms:modified.

**Non** scrivere i prefissi (`foaf:`, `skos:`, `dcterms:`) nelle chiavi YAML: i nomi nudi bastano.

## Regola `_raw/`

Lo strato 0 (`_raw/`, originali immutabili) e' **escluso** dal grafo: i binari non vengono grafati da Obsidian; eventuali `.md` dentro `_raw/` si escludono via "Excluded files" del vault e dall'indicizzazione degli agenti.
