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
3. **Che forma ha `triage.json` per una kb personale?** Resta un file solo; `path` è relativo
   alla root del triage (non a un umbrella che qui non esiste), `branch` è opzionale con un
   default esplicito. → ADR 0010, Decisione 2.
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
   `templates/personal-tier/README.md`: dotfile `.gitattributes`/`.gitignore` e symlink skill
   (passo 1), rinomina della cartella skill in `<tier>-ops` con l'allineamento del `name:` nel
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

6. **Conflitti di convenzione: vince l'albero.** Se una cartella o un file dell'albero
   preesistente ha già un nome diverso da quello che il kit userebbe come default per la
   stessa cosa, non rinominarlo. Dichiaralo per sottoalbero, con il motivo, nel `README.md` o
   `CLAUDE.md` più vicino a quel sottoalbero:

   ```
   Qui <nome-esistente> invece di <default-kit>: <motivo>.
   ```

   **È una regola sociale**: `scripts/template-check` non la verifica e nessuno strumento del
   kit la presidia. Scriverla è ciò che la rende una scelta invece di una svista.

7. **`triage.json`, se lo usi.** Un file solo, nella root del triage (il tier capofila del
   passo 2, o l'unico tier se non ne serve uno). Per ogni tier voce:
   - `path` relativo a quella root, non a un umbrella che qui non esiste;
   - `branch` puoi ometterlo: il default è `u/<username>`, con lo username della piattaforma
     derivato come già fa `docs/gate.md` per gli agenti — un solo scrittore non ha bisogno del
     prefisso per persona.

   Il resto dei campi (`name`, `curated`, `archetypes`, `agent_writable`, `journal`) si compila
   come per qualunque istanza: `triage/references/manifest.md` li descrive e non cambia per il
   caso personale. `gate` invece, senza `REVIEW_GATE_MANIFEST`, vale solo per un tier che sta in una sottocartella diretta della radice
   che tiene `triage.json`: il review gate cerca il manifest nella cartella sopra il repo, quindi
   per il tier capofila, che lo tiene nella propria radice, non lo legge.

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
- **Non inventare un secondo formato di manifest** per il caso personale: `triage.json` resta
  uno (passo 7).

## Cosa questa guida non è

- Non è la guida di istanziazione da zero: quella è `templates/personal-tier/README.md`.
- Non è la guida per il caso multi-persona/org: quella è `templates/org-annex/README.md`.
- Non decide se un tier debba adottare l'overlay, né quando: è una scelta di chi cura il tier,
  non del kit (ADR 0001, addendum 2026-08-12).
