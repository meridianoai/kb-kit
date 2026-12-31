# Log — kb-<function> overlay

Il journal di questo repo. Questo file tiene le voci scritte prima e non ne riceve altre: le voci nuove
stanno in `log/`, una per file, `log/YYYY-MM-DD-<username>--<slug>.md`, con la data della voce, lo username
di chi scrive e lo slug del suo branch (un branch senza slug ne prende uno dal titolo), con due trattini
fra username e slug: uno username non ne porta due di fila, e così due branch diversi non danno mai lo
stesso nome. Se quel path c'è già sul branch, si cambia slug. Il file comincia con il prefisso `## [YYYY-MM-DD] <op> | <titolo>` e porta
quella voce sola; un altro file di `log/`, con un altro nome, non è journal. Un link a un file del repo,
dentro una voce, parte da `log/`: `../<path>`. Una voce scritta non si riscrive: se diceva il falso, la
corregge una voce nuova (`correction`).

Si legge in ordine: questo file, poi le voci di `log/` nell'ordine in cui sono arrivate su `main`, che da
`main` dà `git log --first-parent --reverse --diff-filter=A --name-only --format= -- ':(glob)log/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md'`.
Il nome dice il giorno della voce, non l'ordine fra due voci dello stesso giorno. Le voci arrivate con lo stesso
commit, per esempio con una PR sola, escono in ordine di nome: fra due dello stesso giorno il comando non dice
quale viene dopo. Una voce rinominata può non uscire, e una tolta e rimessa esce due volte. Il comando prende anche un
file di dati col prefisso di data: voce è solo un file col nome intero.

## [<YYYY-MM-DD>] init | Overlay LLM-wiki inizializzato
Overlay per function repo: layout tier-root (index.md, log.md,
people/ orgs/ concepts/ on demand), log in merge=union, coverage watermark sugli ingest (nel profilo rigoroso).
