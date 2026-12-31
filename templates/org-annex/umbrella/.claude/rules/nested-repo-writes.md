---
paths:
  - "*/CLAUDE.md"
  - "*/CLAUDE.local.md"
  - "*/AGENTS.md"
  - "*/.claude/**"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica il
file di istruzioni o la cartella `.claude/` di un repo annidato, e **dopo** la prima scrittura, non
prima: il rifiuto del controllo manda a leggere proprio uno di quei file, e con quello arriva anche
questo testo.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Il controllo sulla lettura prima di scrivere

La condizione è quella del `CLAUDE.md` di questo repo, sezione «Da dove si lavora».

**La lettura prima di scrivere ha un controllo che scatta, con un perimetro preciso.** Questo
repo registra, nel `settings.json` sotto `.claude/`, un hook di Claude Code,
`read-before-write.py`, che nega una scrittura fatta con gli strumenti Write, Edit
o NotebookEdit dentro un repo annidato, cioè una cartella che porta un file di istruzioni proprio
(`CLAUDE.md`, un `CLAUDE.md` dentro `.claude/`, o `CLAUDE.local.md`) ed è la radice di un repo
git, finché quel file non è entrato in contesto per chi scrive: o perché ha letto un altro file
di quella cartella, che è il modo in cui Claude Code carica un `CLAUDE.md` annidato, o perché lo
strumento Read gli ha consegnato quel file intero, così com'è sul disco. Dopo una Read del
`CLAUDE.md` leggere un altro file della cartella non lo ricarica più (misurato con la CLI
2.1.332), quindi chi ha già letto con Read un file che Read non consegna intero, perché oltre il
tetto dei token arriva troncato, o che non è in UTF-8 e quindi il controllo non confronta, non lo
registra più in nessuno dei due modi: lì si lavora da una sessione aperta in quella cartella. Una copia di un repo depositata fra gli
originali porta il suo `CLAUDE.md` senza essere la radice di un repo, e il controllo non la
conta, e nemmeno un worktree della radice aperto da Claude Code sotto `.claude/worktrees/`, che si
presume porti le regole della radice. Il rifiuto dice quale file leggere, e conta per agente: un
subagente negato legge da sé.
Dopo una compattazione del contesto i file annidati escono e si ricaricano a richiesta, e il
controllo ricomincia da capo.
Se lo script non parte in una sessione che lo registra, la scrittura è negata lo stesso: un
controllo che non riesce a guardare non lascia passare. Nove cose che il controllo non vede, e
lì la condizione vale senza nessun controllo: le istruzioni di un worktree della radice su un altro
branch, che possono essere diverse da quelle della radice; una scrittura fatta da Bash (`sed -i`, un heredoc,
una redirezione), che passa senza che nessuno l'abbia guardata; un `AGENTS.md` letto attraverso
l'impostazione delle istruzioni di
progetto, che non produce l'evento su cui il controllo si appoggia, mentre un `CLAUDE.md` che è
un symlink a un `AGENTS.md` sì; la skill operativa del repo, che la condizione chiede di leggere
e che il controllo non guarda; i file di istruzioni accanto a quello letto con Read (un
`CLAUDE.local.md` vicino a un `CLAUDE.md`), che entrano solo leggendo un altro file della
cartella; le istruzioni di una cartella sopra la sessione escluse con `claudeMdExcludes`, che non sono in
contesto e che il controllo dà per caricate; una lettura e una scrittura composte nello stesso turno, dove il contenuto da scrivere
è nato prima che le regole entrassero; una cartella di cui chi apre la sessione non ha
accettato la fiducia, perché Claude Code non esegue gli hook di un repo finché non la accorda; e
una sessione che sta in una sottocartella che non sia a sua volta la radice di un repo
dell'istanza, aperta lì o portata lì da `/cd`, perché Claude Code legge il `settings.json` sotto
`.claude/` dalla cartella in cui la sessione sta e non da quelle sopra, quindi l'hook non è
registrato affatto (misurato con la CLI 2.1.322: aperta in una sottocartella di questo repo, una
sessione ha scritto in un function repo senza averne letto niente, e dalla radice la stessa
scrittura è stata negata; aperta nella radice e spostata con `/cd` in una sottocartella, la
scrittura è passata).
<!-- /kit:normativo -->
