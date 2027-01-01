# Adottare il kit su un albero nato prima del kit

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha già una kb personale — uno o più repo, in genere uno per tier
(`personal`, `work`, `commons`, `wondhouse`...) — e vuole applicarle le convenzioni di questo
kit senza riscriverla. Non è la guida di istanziazione da zero (quella è
`templates/personal-tier/README.md`), e non è il caso multi-persona/org (quello è
`templates/org-annex/README.md`): è il terzo caso, che quei due non coprono — un albero che
esisteva prima, con la sua struttura già in uso.

Le decisioni che questa guida esegue stanno in `adr/0010-personal-kb-adoption.md` (ADR 0010,
nuovo) e in due addenda datati 2026-08-12 su `adr/0001-architettura-llm-wiki.md` e su
`adr/0009-layer-zero-placement.md`. Qui c'è solo il **come**; il perché sta in quei tre
record e non si ripete.

## Le cinque domande, con la risposta

1. **Qual è l'unità di istanza di una kb personale?** Il tier: un repo, un'istanza del
   template `personal-tier`. → ADR 0010, Decisione 1.
2. **Un tier mono-audience ha bisogno dell'overlay?** No: è opzionale anche per l'intero tier,
   non solo per singole aree dentro un tier. → ADR 0001, addendum 2026-08-12.
3. **Che forma ha `triage.json` per una kb personale?** Resta un file solo per il triage, nel
   formato di sempre (la cura, e il gate per la chiave `gate`, su un tier fuori da una sottocartella
   diretta della root vogliono un secondo file nello stesso formato: passo 7); `path` è relativo
   alla root del triage (non a un umbrella che qui non esiste), `branch` è opzionale, e quando
   manca le skill lo chiedono. → ADR 0017, Decisione 5.
4. **Cosa fa un albero già conforme senza saperlo?** Niente si sposta: si dichiara. → ADR 0009,
   addendum 2026-08-12.
5. **Cosa si fa dei conflitti di convenzione preesistenti?** Vince l'albero, dichiarato per
   sottoalbero con il motivo. → ADR 0010, Decisione 3.

## Passi

1. **Censisci i tier.** Ogni repo git sotto la root della kb è un tier candidato. Se la root
   della kb non è essa stessa un repo — il caso normale per una kb personale, senza un repo
   umbrella che li contenga tutti — annotalo: è la condizione che rende necessario il passo 2.

2. **Se manca un umbrella, dichiara un tier capofila.** Serve solo quando la kb ha più di un
   tier e nessun tier ha già un posto ovvio per gli artefatti che altrimenti andrebbero
   nell'umbrella (staging del triage, in primis). Una riga nel `CLAUDE.md` del tier scelto:

   ```
   Questo tier è capofila per <nome-kb>: ospita triage.json e lo staging del triage.
   ```

   Non serve un capofila se la kb ha un solo tier, o se ogni tier gestisce il proprio triage in
   autonomia senza uno staging condiviso.

3. **Harness minimo per tier, dove manca.** Segui i passi 1-3 e 6 di
   `templates/personal-tier/README.md`: il `CLAUDE.md` con le regole comuni ai tier, i dotfile
   `.gitattributes`/`.gitignore` e il symlink skill (passo 1), rinomina della cartella skill in `<tier>-ops` con l'allineamento del `name:` nel
   frontmatter (passo 2), compilazione dell'App registry (passo 3), sostituzione dei
   placeholder (passo 6) — senza il passo 6 l'harness arriva con i placeholder ancora dentro.
   Questo passo è indipendente dal resto: un tier può avere l'harness senza overlay e senza
   `triage.json`, e viceversa.

4. **Overlay: solo dove serve.** Aggiungi `index.md` e `log.md` (passo 5 dello stesso README)
   solo nei tier o nelle aree dove vuoi davvero un grafo linkato adesso. Non crearli per
   completezza: un tier senza overlay è una configurazione finita, non uno stato intermedio.

5. **Strato 0 preesistente: non spostarlo.** Se l'albero deposita già gli originali in
   `<area>/_raw/`, o in un'altra collocazione che rispetta il regime di ADR 0009 Decisione 1
   (riproduce e non afferma, conserva nome e forma con cui il materiale è arrivato, è escluso
   da graph/ricerca/indicizzazione, è dominio di scrittura degli agenti), non muovere niente
   alla radice del tier per farlo somigliare al default. **Dichiaralo**, una riga nel
   `CLAUDE.md` del tier o dell'area:

   ```
   Strato 0 di quest'area: <area>/_raw/ (non alla radice del tier).
   ```

   **Il limite, da sapere prima di fidarsi della dichiarazione**: oggi nessuno strumento del
   kit la legge. `scripts/review-gate` — con il prompt che spedisce al reviewer, che `_raw/`
   lo nomina per conto suo — e `scripts/ingest-audit` assumono ancora `_raw/` per nome o per
   collocazione, e `triage.json` non ha ancora il campo per portarla. La
   dichiarazione oggi è **documentazione**, non enforcement: la scrivi per chi legge il repo,
   non perché uno strumento la applichi.

   **Gli originali che sono già in git restano in git**, e nessun commit si ferma per loro. Da qui in avanti
   quelli nuovi vanno in un archivio, che dichiari in `.kit-archives` (`docs/organization.md`, «Gli archivi»): dal
   commit che porta quel file, e dove gli hook sono attivi, un binario aggiunto viene rifiutato. Come si portano fuori quelli
   vecchi, se lo vuoi, sta in `docs/updating.md`, «Portare fuori da git gli originali che ci sono già».

6. **Conflitti di convenzione: vince l'albero.** Se una cartella o un file dell'albero
   preesistente ha già un nome diverso da quello che il kit userebbe come default per la
   stessa cosa, non rinominarlo. Dichiaralo per sottoalbero, con il motivo, nel `README.md` o
   `CLAUDE.md` più vicino a quel sottoalbero:

   ```
   Qui <nome-esistente> invece di <default-kit>: <motivo>.
   ```

   **È una regola sociale**: `scripts/template-check` non la verifica e nessuno strumento del
   kit la presidia. Scriverla è ciò che la rende una scelta invece di una svista.

7. **`triage.json`, se lo usi.** Un file solo per il triage, nella root del triage (il tier
   capofila del passo 2, o l'unico tier se non ne serve uno). Per ogni tier voce:
   - `path` relativo a quella root, non a un umbrella che qui non esiste;
   - `branch` è il prefisso del branch di lavoro, per esempio `u/`: il resto del nome lo sceglie chi
     lavora, e dove usi il review gate è lo username. Puoi ometterlo, e non c'è un default: triage e cura propongono un nome e lo chiedono
     prima di scrivere.

   Il resto dei campi (`name`, `curated`, `archetypes`, `agent_writable`, `journal`) si compila
   come per qualunque istanza: `triage/references/manifest.md` li descrive e non cambia per il
   caso personale.

   **Il limite, da sapere prima di aprire la cura o il gate su un tier.** La skill di cura e
   `scripts/curate-page` cercano il manifest nella cartella sopra il repo e
   riconoscono la voce del repo confrontando `path` col nome della sua cartella. Quindi trovano
   da soli la voce solo di un tier che sta in una sottocartella diretta della radice che tiene
   `triage.json`. Non la trovano per il tier che lo tiene nella propria radice con `path` `.`, cioè
   il capofila o l'unico tier, né per un tier che gli sta accanto, con `path` `../<tier>`, o più
   in profondità: `curate-page` esce 2 e la skill di cura si ferma, anche passando a mano lo stesso
   `triage.json` con `--manifest`. **Il review gate** arriva un po' più lontano: trova da solo anche la
   voce di un tier più in profondità, e quella di un tier accanto se gli passi il `triage.json` del
   capofila con `REVIEW_GATE_MANIFEST`. Senza la variabile, sul tier accanto usa il default del kit
   invece della chiave `gate`. Sul tier che tiene `triage.json` nella propria radice usa il default, e
   con la variabile esce 2, perché rifiuta un manifest che sta dentro il repo in review. **`refs-audit`**
   controlla i rimandi solo verso i tier che stanno sotto la cartella di `triage.json`: quelli verso un
   tier accanto non li guarda, e lo dice in una `NOTA`.

   La forma che regge è un secondo file nello stesso formato, **fuori dalla cartella di quel tier**,
   con la stessa voce che il tier ha in `triage.json` e un solo cambio: `path` è il nome della
   cartella del tier. Fuori dalla cartella, non solo da ciò che git versiona: il gate rifiuta anche
   un file ignorato da git che sta lì dentro. La voce va copiata intera, perché la cura legge anche
   le altre chiavi: senza `journal` `curate-page` scrive in `log/` se il tier versiona `log/.gitkeep` o una voce di `log/`, altrimenti in `log.md`, senza `archetypes` la skill
   propone nome e struttura senza vincoli, senza `branch` chiede il branch prima di scrivere. **Non cambiare
   invece `path` in `triage.json`**: la cura partirebbe, ma il triage risolve `path` dalla root e
   cercherebbe il tier in una cartella che non esiste. Il file lo passi a `curate-page` con
   `--manifest`, al gate con `REVIEW_GATE_MANIFEST`, entrambi lanciati dalla radice del tier, e alla
   skill di cura lo nomini in conversazione, chiedendole di passarlo a `curate-page` con
   `--manifest`, perché il comando che la skill scrive non lo porta:

   ```sh
   python3 <kit>/scripts/curate-page <piano> --manifest <file fuori dal tier>
   REVIEW_GATE_MANIFEST=<file fuori dal tier> <kit>/scripts/review-gate
   ```

   Il prezzo: la voce di quel tier vive in due file, e nessuno strumento li confronta. Quando
   cambi la voce in uno, che sia lo strato curato, `archetypes`, `branch`, `journal` o `gate`,
   cambiala nell'altro.

## Cosa NON fare

- **Non spostare file** per farli atterrare dove il kit li metterebbe di default. Se il regime
  è rispettato (passo 5), la posizione preesistente è già corretta.
- **Non rinominare** cartelle o file preesistenti per allinearli al vocabolario del kit (passo
  6). Eccezione dichiarata e non negoziabile: `index.md` e `log.md` restano quei nomi ovunque
  compaiano, perché sono file riservati che qualunque strumento del kit legge per nome, non
  una convenzione locale (`ontology/ontology.md`).
- **Non creare un overlay vuoto** "perché il template ce l'ha": vedi passo 4.
- **Non aspettare** che gli strumenti imparino a leggere le dichiarazioni del passo 5 prima di
  scriverle: la dichiarazione vale da subito per chi legge, anche se oggi nessuno script la
  applica.
- **Non inventare un secondo formato di manifest** per il caso personale: il formato resta quello
  di `triage.json`, anche nel secondo file che il passo 7 chiede per la cura e il gate.

## Cosa questa guida non è

- Non è la guida di istanziazione da zero: quella è `templates/personal-tier/README.md`.
- Non è la guida per il caso multi-persona/org: quella è `templates/org-annex/README.md`.
- Non decide se un tier debba adottare l'overlay, né quando: è una scelta di chi cura il tier,
  non del kit (ADR 0001, addendum 2026-08-12).
