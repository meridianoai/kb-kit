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

Aggiunte opzionali quando servono: `log` (meeting/journal), `brief` (opportunity freelance), `area` (responsabilità continuativa).

## Link fra pagine

Come si scrive un link da una pagina a un'altra pagina, o a un originale, **dello stesso repo**. La regola intera sta qui, nome della sezione compreso; gli altri testi del kit ne dicono la parte che serve lì.

1. **Un link Markdown relativo al file che lo contiene.** Il percorso comincia con `./` o `../`, mai con `/`, che su GitHub si rompe; uno spazio si scrive `%20`. In una voce di `index.md` il `./` si può omettere. **Il testo è il titolo della pagina a cui porta**, se nella frase un altro non si legge meglio; di una pagina cifrata, in un file in chiaro, è il nome del file, perché il titolo uscirebbe dalla cifratura.
2. **Nella frase che nomina l'altra pagina**, una volta per sezione. Mai in un titolo né in un blocco di codice, e solo verso un file che esiste.
3. **Se il testo non ne parla, in fondo alla pagina, in una sezione `## See also`**: una voce per link, col motivo accanto. Un link che sta già nel testo lì non si ripete.
4. **Non nel frontmatter.** Un campo `related` non c'è: un rimando senza un tipo è un link nel testo o in quella sezione. Nel frontmatter stanno le relazioni tipizzate, più sotto, e `sources:`, che dice da dove viene una pagina e resta un elenco di percorsi semplici.
5. **Il nome della sezione vincola solo chi scrive.** Chi legge o controlla conta ogni link, ovunque stia e sotto qualunque titolo, scritto con o senza `./`, e continua a leggere i wikilink già scritti (`[[pagina]]`). Un'istanza può cambiare il nome, in un posto solo per repo: la sezione «I link fra pagine», in `.claude/rules/curated-layer.md` in un function repo e nel `CLAUDE.md` in un tier personale.
6. **Verso un altro repo non c'è un link**: si scrive il repo e il percorso, in testo semplice.

```markdown
Il pacchetto si può ridistribuire, perché è sotto [Licenza MIT](../licenses/mit.md).

## See also

- [Registro delle dipendenze](./dependencies.md): dove si annota la licenza di ciascuna.
```

Da dove viene: [Open Knowledge Format 0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md), §6, riconosce come link solo quelli Markdown e risolve dalla cartella del file ogni percorso che non comincia con `/`. Per OKF un percorso con `./` davanti e lo stesso senza sono uguali, e il kit sceglie il primo: senza, Obsidian può aprire il file con lo stesso nome che sta alla radice del vault, per esempio un altro `README.md`. `See also` è il nome che usa Wikipedia; OKF una sezione così non la prevede, e la ammette.

**Un vault Obsidian si imposta su questa forma**, in «Files and links»: «Use [[Wikilinks]]» spento, e «New link format» sul percorso relativo al file. Con le impostazioni di partenza, quando si rinomina una pagina Obsidian riscrive i link col solo nome del file, e fuori da Obsidian quei link sono rotti.

## Frontmatter per tipo (esempi)

person:
```
type: person
name: "Nome Cognome"
aliases: []
worksFor: "[Org](../orgs/org.md)"
jobTitle: ""
knows: ["[Nome Uno](./nome-uno.md)", "[Nome Due](./nome-due.md)"]
email: ""
tags: [person]
updated: 2026-06-17
```

project:
```
type: project
name: ""
status: active   # active | paused | done | dropped
client: "[Org](../orgs/org.md)"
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
broader: "[Concetto padre](./concetto-padre.md)"
narrower: []
definition: ""
tags: [concept]
updated: 2026-06-17
```

## Relazioni tipizzate (12 iniziali)

Stanno nel frontmatter e sono dati, non rimandi. **Il valore è un link Markdown e nient'altro**, nella forma della sezione «Link fra pagine» e **fra virgolette**: senza, per YAML una `[` apre una lista, e il frontmatter non si legge. Più valori sono una lista, con un link per voce, come `knows` nell'esempio di `person`. Un motivo accanto al link non ci va: Obsidian quel valore non lo conta come link. Se la pagina non c'è, il valore è il nome in testo semplice.

| Chiave | Significato | Direzione |
|---|---|---|
| `supports` | fornisce evidenza a favore | A -> B |
| `contradicts` | confligge con | simmetrica |
| `supersedes` | sostituisce (il target è obsoleto) | A -> B |
| `prerequisite_for` | il target richiede prima questo | A -> B |
| `part_of` | è componente del target | A -> B |
| `produces` | questo sforzo genera il target | A -> B |
| `implements` | istanza concreta del concetto target | A -> B |
| `references` | citazione generica (peso minimo): di norma basta il link nel testo | A -> B |
| `knows` | relazione persona-persona (FOAF) | simmetrica |
| `works_with` | collaborazione professionale | simmetrica |
| `broader` | il target è più generale (SKOS) | A -> B |
| `evolution_of` | sviluppo temporale da versione precedente | A -> B |

## Allineamento campi -> vocabolario (riferimento)

`type`->schema:@type, `name`->schema:name, `worksFor`->schema:worksFor, `jobTitle`->schema:jobTitle, `knows`->foaf:knows, `startDate`/`endDate`->schema, `status`->schema:status, `url`->schema:url, `author`->schema:author/dcterms:creator, `publishedDate`->schema:datePublished, `prefLabel`/`altLabel`->skos, `broader`/`narrower`->skos, `updated`->dcterms:modified.

**Non** scrivere i prefissi (`foaf:`, `skos:`, `dcterms:`) nelle chiavi YAML: i nomi nudi bastano.

## Regola `_raw/`

Lo strato 0 è **escluso** dal grafo. Gli originali stanno in un archivio, e `_raw/` ne tiene l'elenco (`originals.md`) e i testi che entrano per intero, come una trascrizione: i `.md` dentro `_raw/` si escludono via "Excluded files" del vault e dall'indicizzazione degli agenti.
