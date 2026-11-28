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
           contesto; una lettura parziale non vale: con `offset` o `limit`, o senza limite su un
           file più lungo delle righe che lo strumento Read consegna per default, perché il
           contenuto arrivato era troncato;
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
cartelle sopra di lei (entrano all'avvio), un worktree del repo sotto `.claude/worktrees/` (porta
le stesse regole della radice), e la cartella `~/.claude` dell'utente (le sue istruzioni entrano
all'avvio in ogni sessione e in ogni subagent).

Il registro è per agente, non per sessione, perché è così che si comporta il caricamento,
misurato: un subagent non eredita il `CLAUDE.md` annidato che il main ha caricato, e il main non
eredita quello caricato da un subagent. Ciascuno lo carica alla propria prima lettura in quella
cartella, e l'evento porta l'`agent_id` di chi l'ha caricato. Dentro un subagent la lettura la fa
il subagent stesso: il messaggio di rifiuto glielo dice.

Che cosa questo hook NON vede, e va saputo: una scrittura fatta da Bash (`sed -i`, un heredoc,
una redirezione) non passa da `Write|Edit`, quindi non passa da qui; un `AGENTS.md` letto
attraverso l'impostazione delle istruzioni di progetto non produce l'evento, mentre un
`CLAUDE.md` che è un symlink a un `AGENTS.md` sì, come un `CLAUDE.md` qualunque, quindi una
cartella che ha solo un `AGENTS.md` non è presidiata e non viene negata (negarla sarebbe un
rifiuto senza via d'uscita); la skill operativa del repo, che la regola chiede di leggere e che
qui non si guarda; i file di istruzioni ACCANTO a quello letto con Read (un `CLAUDE.local.md` o
un `.claude/CLAUDE.md` vicino a un `CLAUDE.md`), che entrano solo con il caricamento annidato,
cioè leggendo un altro file della cartella; una lettura e una scrittura composte nello stesso
turno, dove il contenuto da scrivere è nato prima che le regole entrassero; un clone di cui chi
apre la sessione non ha accettato la fiducia, perché Claude Code non esegue gli hook di un repo
finché non la accorda; e una sessione che sta in una sottocartella che non sia a sua volta la
radice di un repo dell'istanza, aperta lì o portata lì da `/cd`, perché Claude Code legge
`.claude/settings.json` dalla cartella in cui la sessione sta e non da quelle sopra, quindi lì
questo hook non è registrato affatto (misurato con la CLI 2.1.322: aperta in una sottocartella
dell'umbrella, una sessione ha scritto in un function repo senza averne letto niente).
Se questo script non parte o va in errore in una sessione che lo registra, la voce di
registrazione dice a Claude Code di negare la scrittura (`onFailure: block`): un controllo che
non riesce a guardare non lascia passare.

Il registro sta in `$XDG_STATE_HOME/read-before-write/` (o `~/.local/state/read-before-write/`),
un file per sessione, una riga JSON per evento: è stato di esecuzione, non del repo.
"""
import json
import os
import sys
from urllib.parse import quote

APP = "read-before-write"
READ_DEFAULT_LINES = 2000  # quante righe lo strumento Read consegna quando non gli si passa un limite
INSTRUCTION_FILES = ("CLAUDE.md", os.path.join(".claude", "CLAUDE.md"), "CLAUDE.local.md")
INSTRUCTION_NAMES = ("CLAUDE.md", "CLAUDE.local.md")


def state_dir():
    base = os.environ.get("XDG_STATE_HOME") or os.path.join(os.path.expanduser("~"), ".local", "state")
    return os.path.join(base, APP)


def state_path(session_id):
    # `quote` è iniettiva (due id diversi non finiscono mai sullo stesso file) e il prefisso
    # tiene lontano da `.`/`..`; `safe=""` codifica anche la barra.
    return os.path.join(state_dir(), "s-" + quote(str(session_id), safe=""))


def registers_guard(repo):
    """Il repo registra questo stesso controllo: un comando di hook che nomina questo script, in `.claude/settings.json`
    o in `.claude/settings.local.json`, che dopo `/cd` valgono tutti e due. Un file che non si legge vale come «sì»: il
    consiglio che ne segue (aprire una sessione là) funziona in tutti e due i casi, e il messaggio lo dice."""
    def comandi(nodo):
        if isinstance(nodo, dict):
            for k, v in nodo.items():
                if k == "command" and isinstance(v, str):
                    yield v
                else:
                    yield from comandi(v)
        elif isinstance(nodo, list):
            for v in nodo:
                yield from comandi(v)
    for nome in ("settings.json", "settings.local.json"):
        try:
            with open(os.path.join(repo, ".claude", nome), encoding="utf-8") as fh:
                dati = json.load(fh)
        except FileNotFoundError:
            continue
        except (OSError, ValueError):
            return True
        if any(os.path.basename(t.strip("\"'")) == "read-before-write.py"
               for c in comandi(dati.get("hooks", {}) if isinstance(dati, dict) else {}) for t in c.split()):
            return True
    return False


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
    if tool_input.get("offset") or tool_input.get("limit"):
        return  # una porzione del file non è il file: le regole non sono entrate tutte
    try:
        with open(absolute(fp, payload), "rb") as fh:
            troppo_lungo = sum(1 for _ in fh) > READ_DEFAULT_LINES
    except OSError:
        return  # un file che non si legge non è entrato in contesto
    if troppo_lungo:
        return  # senza limite lo strumento tronca: il contenuto consegnato non era il file intero
    record(dict(payload, file_path=fp))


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
        return True  # la radice e le cartelle sopra di lei entrano in contesto all'avvio
    if inside(os.path.join(root, ".claude", "worktrees"), home):
        return True  # un worktree del repo porta le stesse regole della radice
    user_dir = os.path.realpath(os.path.join(os.path.expanduser("~"), ".claude"))
    return inside(user_dir, home)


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
    elif registers_guard(home):
        # dopo /cd la prima scrittura in un repo che registra questo controllo viene negata a torto, perché il
        # controllo calcola la radice da CLAUDE_PROJECT_DIR, che resta la cartella di partenza: lì il consiglio è
        # di aprire una sessione nel repo, non di spostarsi (gate del blocco della kb personale)
        via = (" Se il lavoro vive tutto là, apri una sessione nella cartella %s: quel repo registra questo "
               "stesso controllo (o ha un settings che non si legge), e dopo /cd la prima scrittura lì verrebbe "
               "negata anche dopo il caricamento." % rel)
    else:
        # «non risulta» e non «non registra»: il riconoscimento cerca il nome di questo script nei comandi di hook, e
        # una registrazione che lo invoca per variabile non la vede (giro 13 del gate)
        via = (" Se il lavoro vive tutto là, spostati con /cd %s, che carica anche settings, hook e skill di "
               "quella cartella: nei suoi settings non risulta registrato questo stesso controllo, e se lo "
               "registra in un'altra forma apri invece una sessione lì. --add-dir non carica il CLAUDE.md senza "
               "la variabile CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1." % rel)
    deny("read-before-write: scrittura in %s negata. Quel percorso sta nel repo %s, che porta un "
         "file di istruzioni proprio, e in questa sessione quel file non è entrato in contesto%s: "
         "le regole con cui scriveresti lì non sono quelle che hai. Prima leggi con lo strumento "
         "Read, per intero, il file %s (lo strumento Read, non cat), poi riprova la scrittura.%s "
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
