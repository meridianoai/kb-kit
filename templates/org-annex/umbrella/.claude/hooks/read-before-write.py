#!/usr/bin/env python3
"""read-before-write: una sessione non scrive in un repo di cui non ha caricato il CLAUDE.md.

Quattro hook di Claude Code in un file solo, registrati in `.claude/settings.json` di questo
repo e distinti dal primo argomento:

  record   su `InstructionsLoaded`: registra che un file di istruzioni è entrato in contesto,
           per questa sessione e per l'agente in cui è entrato; se la ragione è `compact`,
           prima azzera i marcatori di quell'agente, perché dopo una compattazione i
           `CLAUDE.md` annidati escono dal contesto e si ricaricano solo a richiesta;
  read     su `PostToolUse` per `Read`: registra la lettura diretta e intera di un `CLAUDE.md`
           con lo strumento Read, perché quella lettura non produce l'evento di sopra (misurato:
           il caricamento annidato scatta leggendo un ALTRO file della cartella, non il
           `CLAUDE.md` stesso), mentre è la forma più diretta in cui le regole entrano in
           contesto; vale solo se il testo che lo strumento ha consegnato, cioè il contenuto
           della sua risposta, è il file intero così com'è sul disco: una porzione (una lettura
           con `offset` o `limit` che non consegna tutto il file), un file troncato dallo strumento (oltre il tetto dei token, o in una forma
           che questo controllo non conosce) o una risposta senza contenuto non valgono, e il
           confronto vale per un file in UTF-8: uno in un'altra codifica non si registra con una
           lettura. Un file che lo strumento non consegna intero non si registra quindi con una lettura, e dopo
           una Read del `CLAUDE.md` nemmeno leggere un altro file della cartella fa scattare il
           caricamento annidato (misurato sulla CLI 2.1.332): resta una sessione aperta lì;
  check    su `PreToolUse` per `Write|Edit|NotebookEdit`: nega la scrittura dentro un repo
           annidato finché il suo `CLAUDE.md` non risulta registrato per lo stesso agente;
  forget   su `SessionEnd`: toglie il registro della sessione.

Il guasto che chiude. Il `CLAUDE.md` di un repo clonato come sottocartella entra in contesto
solo quando la sessione legge, scrive o modifica un file di quella cartella. Una sessione
aperta nella radice può quindi scrivere in un function repo senza aver mai caricato le regole di
quel repo, e niente lo dice: la scrittura riesce, e chi la fa crede di avere in contesto regole
che non ha. Qui non si deduce se la lettura è avvenuta da ciò che la sessione ha fatto: contano
l'evento che Claude Code emette quando un file di istruzioni entra, e la lettura intera di quel
file con lo strumento Read, e la scrittura passa solo dopo.

Che cosa conta come «repo annidato»: la cartella più vicina, dal file in su, che porta un
file di istruzioni proprio (`CLAUDE.md`, `.claude/CLAUDE.md` o `CLAUDE.local.md`) ED è la
radice di un repo git (ha `.git`). Le due
condizioni insieme, perché una copia di un repo depositata fra gli originali porta il suo
`CLAUDE.md` senza essere le regole di nessuno. Non chiedono niente: la radice della sessione e le
cartelle sopra di lei (le loro istruzioni entrano all'avvio o con `/cd`, salvo i file che
l'impostazione `claudeMdExcludes` toglie: quelli non sono in contesto, e la scrittura passa lo
stesso), un worktree del repo sotto `.claude/worktrees/` (si presume porti le regole della radice), e
la cartella `~/.claude` dell'utente (le sue istruzioni entrano
all'avvio in ogni sessione e in ogni subagent). Un worktree esente è una cartella direttamente
sotto `.claude/worktrees/`, dove Claude Code li apre, il cui `.git` è un file che rimanda a
`.git/worktrees/` della radice, la forma che git gli dà: un submodule o un clone lì sotto non lo
è, e nemmeno un repo annidato DENTRO un worktree o un worktree altrove, e chiedono la lettura
come ovunque. Che il worktree sia ancora registrato non si verifica. Se la radice non ha una
cartella `.git` (è a sua volta un worktree o un submodule), nessun worktree è esente.

La radice della sessione si legge da `CLAUDE_PROJECT_DIR`, e non dalla `cwd` che Claude Code manda
nel payload (che vale solo per chi lancia lo script a mano senza quella variabile). Dalla CLI
2.1.345 quella variabile segue `/cd`, che porta le regole della cartella nuova, e non segue un `cd`
dato dentro un comando Bash, che non ne porta nessuna; la `cwd` segue tutti e due allo stesso modo,
e con lei un `cd` basterebbe a scrivere senza regole (misurato con la 2.1.355). Prima della 2.1.345
la variabile resta la cartella di partenza anche dopo `/cd` (misurato con la 2.1.341): i due casi lì
non si distinguono, e la prima scrittura dopo `/cd` è negata finché il `CLAUDE.md` non è letto con
Read. Le note di rilascio dicono che solo dalla 2.1.348 le regole della cartella nuova arrivano
anche ai subagent dopo `/cd`: per questo i testi che lo consigliano chiedono quella versione.

Il registro è per agente, non per sessione, perché è così che si comporta il caricamento,
misurato: un subagent non eredita il `CLAUDE.md` annidato che il main ha caricato, e il main non
eredita quello caricato da un subagent. Ciascuno lo carica alla propria prima lettura in quella
cartella, e l'evento porta l'`agent_id` di chi l'ha caricato. Dentro un subagent la lettura la fa
il subagent stesso: il messaggio di rifiuto glielo dice.

Che cosa questo hook NON vede, e va saputo: le istruzioni di un worktree della radice, che è esente
perché si presume porti le regole della radice, mentre su un altro branch il suo `CLAUDE.md` può
essere diverso; una scrittura fatta da Bash (`sed -i`, un heredoc,
una redirezione) non passa da `Write|Edit`, quindi non passa da qui; un `AGENTS.md` letto
attraverso l'impostazione delle istruzioni di progetto non produce l'evento, mentre un
`CLAUDE.md` che è un symlink a un `AGENTS.md` sì, come un `CLAUDE.md` qualunque, quindi una
cartella che ha solo un `AGENTS.md` non è presidiata e non viene negata (negarla sarebbe un
rifiuto senza via d'uscita); la skill operativa del repo, che la regola chiede di leggere e che
qui non si guarda; i file di istruzioni ACCANTO a quello letto con Read (un `CLAUDE.local.md` o
un `.claude/CLAUDE.md` vicino a un `CLAUDE.md`), che entrano solo con il caricamento annidato,
cioè leggendo un altro file della cartella; le istruzioni di una cartella sopra la sessione tolte con
`claudeMdExcludes`, che qui sono esenti lo stesso; una lettura e una scrittura composte nello stesso
turno, dove il contenuto da scrivere è nato prima che le regole entrassero; un clone di cui chi
apre la sessione non ha accettato la fiducia, perché Claude Code non esegue gli hook di un repo
finché non la accorda; e una sessione che sta in una sottocartella che non sia a sua volta la
radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, perché Claude Code legge
`.claude/settings.json` dalla cartella in cui la sessione sta e non da quelle sopra, quindi lì
questo hook non è registrato affatto (misurato con la CLI 2.1.322: aperta in una sottocartella
dell'umbrella, una sessione ha scritto in un function repo senza averne letto niente).
Se questo script non parte o va in errore in una sessione che lo registra, la voce di
registrazione dice a Claude Code di negare la scrittura (`onFailure: block`): un controllo che
non riesce a guardare non lascia passare. Se lo script non c'è, a negare è il comando registrato
stesso, che dice perché e che cosa fare.

Il registro sta in `$XDG_STATE_HOME/read-before-write/` (o `~/.local/state/read-before-write/`),
un file per sessione, una riga JSON per evento: è stato di esecuzione, non del repo.
"""
import json
import os
import sys
from urllib.parse import quote

APP = "read-before-write"
INSTRUCTION_FILES = ("CLAUDE.md", os.path.join(".claude", "CLAUDE.md"), "CLAUDE.local.md")
INSTRUCTION_NAMES = ("CLAUDE.md", "CLAUDE.local.md")


def state_dir():
    base = os.environ.get("XDG_STATE_HOME") or os.path.join(os.path.expanduser("~"), ".local", "state")
    return os.path.join(base, APP)


def state_path(session_id):
    # `quote` è iniettiva (due id diversi non finiscono mai sullo stesso file) e il prefisso
    # tiene lontano da `.`/`..`; `safe=""` codifica anche la barra.
    return os.path.join(state_dir(), "s-" + quote(str(session_id), safe=""))


def agent_of(payload):
    agent = payload.get("agent_id")
    return "" if agent is None else str(agent)


def absolute(path, payload):
    path = str(path)
    if not os.path.isabs(path):
        path = os.path.join(str(payload.get("cwd") or os.getcwd()), path)
    return os.path.realpath(path)


def record(payload):
    fp = payload.get("file_path")
    sid = payload.get("session_id")
    if not fp or not sid:
        return
    os.makedirs(state_dir(), exist_ok=True)
    agent = agent_of(payload)
    if payload.get("load_reason") == "compact":
        # dopo una compattazione restano in contesto i soli file ricaricati, che sono quelli
        # della radice: i marcatori di prima di questo agente non valgono più
        rimasti = [e for e in loaded_entries(sid) if e.get("agent", "") != agent]
        with open(state_path(sid), "w", encoding="utf-8") as fh:
            for e in rimasti:
                fh.write(json.dumps(e) + "\n")
    with open(state_path(sid), "a", encoding="utf-8") as fh:
        fh.write(json.dumps({"agent": agent, "file": absolute(fp, payload)}) + "\n")


def read(payload):
    tool_input = payload.get("tool_input")
    if not isinstance(tool_input, dict):
        return
    fp = tool_input.get("file_path")
    if not fp or os.path.basename(str(fp)) not in INSTRUCTION_NAMES:
        return
    if consegnato_intero(payload, absolute(fp, payload)):
        record(dict(payload, file_path=fp))


def consegnato_intero(payload, path):
    """Il contenuto della risposta di Read è il file intero, lo stesso testo che sta sul disco. Fa fede la risposta e
    non i parametri della chiamata, perché a troncare è lo strumento, con regole sue: misurato sulla CLI 2.1.332, un
    file di 2500 righe e una riga di 9586 caratteri arrivano interi, mentre un file oltre il tetto dei token arriva con
    meno righe del totale. Una risposta senza contenuto, un file che non si legge o un testo diverso, anche solo in
    una riga, non valgono: un controllo che non sa che cosa è arrivato non lo dà per arrivato. Il confronto è fra i
    due testi nella stessa forma: senza il BOM in testa, che lo strumento toglie, e con i CRLF ridotti a `\n` da
    tutte e due le parti, perché un CRLF lo strumento può consegnarlo in una forma che qui non si dà per scontata;
    un `\r` isolato lo consegna com'è (misurato), quindi il disco si legge senza tradurre i fine riga."""
    risposta = payload.get("tool_response")
    consegnato = risposta.get("file") if isinstance(risposta, dict) else None
    testo = consegnato.get("content") if isinstance(consegnato, dict) else None
    if not isinstance(testo, str):
        return False
    try:
        with open(path, encoding="utf-8", newline="") as fh:   # i byte come sono: la forma la decide `stessa_forma`
            sul_disco = fh.read()
    except (OSError, UnicodeDecodeError):
        return False
    return stessa_forma(testo) == stessa_forma(sul_disco)


def stessa_forma(testo):
    if testo.startswith("\ufeff"):
        testo = testo[1:]
    return testo.replace("\r\n", "\n")


def loaded_entries(session_id):
    out = []
    try:
        with open(state_path(session_id), encoding="utf-8") as fh:
            for line in fh:
                try:
                    e = json.loads(line)
                except ValueError:
                    continue
                if isinstance(e, dict):
                    out.append(e)
    except OSError:
        pass
    return out


def loaded(session_id):
    return {(str(e.get("agent", "")), e.get("file")) for e in loaded_entries(session_id)}


def registry_writable():
    try:
        os.makedirs(state_dir(), exist_ok=True)
    except OSError:
        return False
    return os.access(state_dir(), os.W_OK)


def is_repo_root(d):
    return os.path.exists(os.path.join(d, ".git"))


def instruction_home(path):
    """La cartella più vicina, da quella del file in su, che porta un file di istruzioni
    proprio ed è la radice di un repo git; e quel file. (None, None) se nessuna lo è."""
    d = os.path.dirname(path)
    while True:
        if is_repo_root(d):
            for name in INSTRUCTION_FILES:
                p = os.path.join(d, name)
                if os.path.exists(p):
                    return d, p
        parent = os.path.dirname(d)
        if parent == d:
            return None, None
        d = parent


def inside(ancestor, descendant):
    return descendant == ancestor or descendant.startswith(ancestor.rstrip(os.sep) + os.sep)


def exempt(home, root):
    if inside(home, root):
        # la radice e le cartelle sopra di lei entrano in contesto all'avvio o con `/cd`, salvo i file che
        # `claudeMdExcludes` toglie: un repo sopra la sessione escluso così resta esente lo
        # stesso, e il controllo non lo vede
        return True
    if worktree_della_radice(home, root):
        return True  # si presume che un worktree porti le regole della radice; un repo annidato dentro di lui no
    user_dir = os.path.realpath(os.path.join(os.path.expanduser("~"), ".claude"))
    return inside(user_dir, home)


def worktree_della_radice(home, root):
    """`home` è un worktree di `root` dove Claude Code li apre: direttamente sotto `<root>/.claude/worktrees/`, col
    `.git` che è un file `gitdir:` e rimanda a `<root>/.git/worktrees/`. Un submodule ha la stessa forma e rimanda a
    `.git/modules/`, un clone ha una cartella `.git`, e un worktree altrove resta fuori. Un `gitdir` relativo si
    risolve dalla cartella del worktree."""
    if os.path.dirname(home) != os.path.join(root, ".claude", "worktrees"):
        return False
    try:
        with open(os.path.join(home, ".git"), encoding="utf-8") as fh:
            riga = fh.readline().strip()
    except (OSError, UnicodeDecodeError):
        return False  # una cartella `.git`, un link a una cartella, un file che non si legge: non è la forma del worktree
    chiave, _, valore = riga.partition("gitdir:")
    if chiave:
        return False  # la forma che git legge comincia con `gitdir:`
    gitdir = os.path.realpath(os.path.join(home, valore.strip()))
    return os.path.dirname(gitdir) == os.path.realpath(os.path.join(root, ".git", "worktrees"))


def deny(reason):
    json.dump({"hookSpecificOutput": {"hookEventName": "PreToolUse",
                                      "permissionDecision": "deny",
                                      "permissionDecisionReason": reason}},
              sys.stdout, ensure_ascii=False)
    sys.stdout.write("\n")


def check(payload):
    tool_input = payload.get("tool_input")
    if not isinstance(tool_input, dict):
        return
    target = tool_input.get("file_path") or tool_input.get("notebook_path")
    if not target:
        return
    # la variabile, non la `cwd` del payload, che segue anche un `cd` dato da Bash: vedi il docstring
    root = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or payload.get("cwd") or os.getcwd())
    target = absolute(target, payload)
    home, instructions = instruction_home(target)
    if home is None or exempt(home, root):
        return
    agent = agent_of(payload)
    if (agent, os.path.realpath(instructions)) in loaded(payload.get("session_id")):
        return
    rel = os.path.relpath(home, root) if inside(root, home) else home
    if not registry_writable():
        deny("read-before-write: scrittura in %s negata, e la causa non è una lettura mancante: "
             "il registro dei caricamenti in %s non si può scrivere, quindi questo controllo non "
             "può sapere quali regole sono entrate. Ripara i permessi di quella cartella (o "
             "XDG_STATE_HOME) e riprova." % (target, state_dir()))
        return
    quale = os.path.join(rel, os.path.relpath(instructions, home))
    if agent:
        via = ""
    elif inside(root, home):
        # questa cartella contiene il repo, e una sessione aperta là caricherebbe anche il CLAUDE.md di qui (salvo
        # `claudeMdExcludes`): le regole che `/cd` lascia in contesto non sono quelle di un repo estraneo
        via = (" Se il lavoro vive tutto là, chiedi alla persona di spostare la sessione con /cd %s, che carica "
               "CLAUDE.md, settings, hook e skill di quella cartella, o di aprirne una nuova là. /cd va bene se la "
               "sessione non ha letto le regole di un altro repo, che resterebbero in contesto, e con Claude Code "
               "2.1.348 o successivo: altrimenti, una sessione nuova." % home)
    else:
        via = (" Se il lavoro vive tutto là, chiedi alla persona di aprire una sessione nuova in quella cartella, "
               "non di spostare questa con /cd: quel repo non sta dentro la cartella di questa sessione, e dopo "
               "/cd le regole di qui resterebbero in contesto insieme alle sue. --add-dir non carica il suo CLAUDE.md "
               "senza la variabile CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1.")
    deny("read-before-write: scrittura in %s negata. Quel percorso sta nel repo %s, che porta un "
         "file di istruzioni proprio, e in questa sessione quel file non è entrato in contesto%s: "
         "le regole con cui scriveresti lì non sono quelle che hai. Prima leggi con lo strumento "
         "Read, per intero, il file %s (lo strumento Read, non cat), poi riprova la scrittura. Se Read "
         "non lo consegna intero (oltre il tetto dei token arriva troncato), o il file non è in UTF-8, una "
         "lettura non lo registra, e "
         "nemmeno leggere un altro file della cartella dopo averlo letto: lavora da una sessione aperta in quella "
         "cartella.%s "
         "Una scrittura fatta da Bash non passa da questo hook: non è una via d'uscita, è una "
         "scrittura senza regole."
         % (target, rel, " per questo subagent" if agent else "", quale, via))


def forget(payload):
    sid = payload.get("session_id")
    if not sid:
        return
    try:
        os.remove(state_path(sid))
    except OSError:
        pass


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        payload = json.load(sys.stdin)
    except ValueError:
        payload = {}
    if not isinstance(payload, dict):
        payload = {}
    if action == "record":
        record(payload)
    elif action == "read":
        read(payload)
    elif action == "check":
        check(payload)
    elif action == "forget":
        forget(payload)
    else:
        sys.stderr.write("read-before-write: uso: read-before-write.py record|read|check|forget\n")
        sys.exit(2)


if __name__ == "__main__":
    main()
