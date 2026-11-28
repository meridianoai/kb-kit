#!/usr/bin/env python3
"""session-routing: all'avvio di una sessione nella radice di una kb personale, dice dove si lavora.

Registrato su `SessionStart` in `.claude/settings.json` della radice. Claude Code legge quel file
solo dalla cartella in cui la sessione sta, senza risalire, quindi questo testo arriva soltanto a
una sessione aperta nella radice: non a una aperta in un tier o in un'organizzazione sotto, e
nemmeno dopo un `/cd`, che non fa scattare il `SessionStart` della destinazione. È il motivo per
cui qui, e non nel `CLAUDE.md` della radice, sta ciò che vale solo per chi è nella radice: il
`CLAUDE.md` lo carica anche ogni sessione aperta più in basso.

Stampa su stdout, che per `SessionStart` Claude Code aggiunge al contesto:

  - che cosa si fa da una sessione nella radice, e dove si fa il resto;
  - i tier, letti da `triage.json` della radice (`repos[].name` e `repos[].path`), con accanto
    quelli di cui non trova la cartella o il `CLAUDE.md`;
  - le istanze di organizzazione fino a due livelli sotto la radice, fuori dai tier elencati e dalle
    cartelle il cui nome comincia con un punto o con un trattino basso (lo staging, le cartelle di
    servizio): le cartelle che portano un `access-matrix.md` e un `.git` (l'umbrella di
    un'organizzazione ha l'uno e l'altro); e QUANTE cartelle o link non ha potuto guardare, senza
    nominarle, perché lì un'organizzazione mancherebbe dall'elenco senza che niente lo dica;
  - che cosa presidia il guard «leggi prima di scrivere» registrato accanto, e che cosa no;
  - che la skill operativa di un tier da qui non si invoca, e se ne legge il file: misurato con la CLI
    2.1.332, una sessione nella radice che ha letto un file del tier riceve «Unknown skill».

In un worktree della radice (`.git` è un file la cui riga `gitdir:` passa per `/worktrees/`) dice soltanto
questo, senza elenchi: lì tier e organizzazioni non ci sono, perché git li ignora.

Le istruzioni vengono prima degli elenchi, e il testo intero resta sotto i 10.000 caratteri che Claude
Code legge dell'output di un hook: oltre `BUDGET` gli elenchi si fermano e dicono quante righe hanno
lasciato fuori.

Non esce mai con un codice che fermi la sessione: un `triage.json` che manca o non si legge lo
dice nel testo, invece di stampare un elenco vuoto che si leggerebbe come «nessun tier».
"""
import errno
import json
import os
import stat
import sys

BUDGET = 9000  # caratteri: Claude Code legge al piu' 10.000 caratteri dell'output di un hook, e oltre ne mostra l'inizio


def radice():
    # `abspath` e non `realpath`: con `.claude/hooks` raggiunto da un symlink la radice resta la cartella del
    # `settings.json` che ha lanciato l'hook, la stessa che il guard legge da CLAUDE_PROJECT_DIR (rilettura prima del
    # giro 16 del gate)
    return os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def tier(base):
    """(voci, problema): le voci sono coppie (nome, path); problema è None o la frase che lo dice."""
    path = os.path.join(base, "triage.json")
    try:
        with open(path, encoding="utf-8") as fh:
            dati = json.load(fh)
    except FileNotFoundError:
        return [], "triage.json non c'è nella radice: l'elenco dei tier non si conosce"
    except (OSError, ValueError) as e:
        return [], "triage.json non si legge (%s): l'elenco dei tier non si conosce" % e.__class__.__name__
    repos = dati.get("repos") if isinstance(dati, dict) else None
    if not isinstance(repos, list):
        return [], "triage.json non ha un elenco «repos»: l'elenco dei tier non si conosce"
    # `path` e' la cartella del tier DENTRO la radice: una voce senza un path cosi' (assente, non una stringa,
    # assoluto, che esce con `..`) non si elenca, ma si conta, o l'elenco sembrerebbe completo (review prima del merge)
    # Le voci sono terne (nome, cartella, nota): la cura e il gate trovano la voce di un tier confrontando `path` col
    # nome della sua cartella carattere per carattere, quindi un `path` che non e' esattamente quel nome (`./work`,
    # `work/`, `a/b`) si elenca con la nota che quegli strumenti non lo troverebbero (seconda passata prima del merge)
    voci, scartate = [], 0
    for v in repos:
        grezzo = v.get("path") if isinstance(v, dict) else None
        rel = os.path.normpath(grezzo) if isinstance(grezzo, str) and grezzo.strip() else None
        if rel is None or os.path.isabs(rel) or rel in (".", "..") or rel.startswith(".." + os.sep):
            scartate += 1
            continue
        nota = "" if grezzo == rel and os.sep not in rel else (
            " («path» «%s» non è il nome esatto della cartella: la cura e il gate non trovano questa voce)" % grezzo)
        voci.append((str(v.get("name") or rel), rel, nota))
    problema = None
    if scartate:
        problema = ("voci di triage.json non elencate perché il loro «path» non è un path relativo dentro la "
                    "radice: %d" % scartate)
    elif not voci:
        problema = "triage.json non dichiara nessun tier"
    return voci, problema


def leggibile(p):
    """Una cartella in cui si puo' guardare: elencarla e attraversarla. Senza, `isfile` dentro di lei risponde
    False come per un file che non c'e', e un'organizzazione li' dentro sparirebbe dall'elenco senza dirlo."""
    return os.access(p, os.R_OK | os.X_OK)


def cartella(p):
    """True se `p` e' una cartella, False se non c'e' o non lo e', None se non si puo' sapere: un symlink il cui
    bersaglio sta sotto una cartella che non si attraversa fa rispondere False a `isdir` in silenzio, e un'organizzazione
    li' sparirebbe senza essere contata (rilettura prima del giro 16 del gate)."""
    try:
        return stat.S_ISDIR(os.stat(p).st_mode)
    except (FileNotFoundError, NotADirectoryError):
        return False
    except OSError as e:
        return False if e.errno == errno.ELOOP else None


def organizzazioni(base, esclusi):
    """(trovate, non_lette): le cartelle d'organizzazione, e quelle in cui non si e' potuto guardare."""
    trovate, non_lette = [], []
    try:
        primo = sorted(os.listdir(base))
    except OSError:
        return [], ["."]  # la radice stessa: si attraversa ma non si elenca
    for livello1 in primo:
        p1 = os.path.join(base, livello1)
        if livello1.startswith((".", "_")) or livello1 in esclusi:
            continue
        c = cartella(p1)
        if c is None:
            non_lette.append(livello1)
        if not c:
            continue
        candidati = [livello1]
        try:
            figlie = sorted(os.listdir(p1)) if leggibile(p1) else []
        except OSError:
            # leggibile per i permessi e non elencabile: la cartella si conta, o un'organizzazione al secondo livello
            # sparirebbe con «nessuna trovata» (giro 14 del gate)
            figlie = []
            non_lette.append(livello1)
        for d in figlie:
            if d.startswith((".", "_")) or os.path.join(livello1, d) in esclusi:
                continue
            c = cartella(os.path.join(p1, d))
            if c is None:
                non_lette.append(os.path.join(livello1, d))
            elif c:
                candidati.append(os.path.join(livello1, d))
        for rel in candidati:
            if rel in esclusi:
                continue
            p = os.path.join(base, rel)
            if not leggibile(p):
                non_lette.append(rel)
            elif os.path.isfile(os.path.join(p, "access-matrix.md")) and os.path.exists(os.path.join(p, ".git")):
                trovate.append(rel)
    return trovate, non_lette


def corta(riga, massimo=300):
    """Una riga d'elenco non piu' lunga di `massimo` caratteri: un nome o un path lunghissimo non deve mangiarsi il
    budget di tutto il testo."""
    return riga if len(riga) <= massimo else riga[:massimo - 1] + "…"


def istruzioni(base):
    """Le frasi che devono arrivare sempre a una sessione nella radice, anche se l'elenco dei repo non si produce."""
    return [
        "Questa sessione è aperta nella radice della kb personale «%s». Da qui si lavora sui file "
        "dell'umbrella (CLAUDE.md, triage.json, access-matrix.md), sul triage del materiale in "
        "ingresso, che ha lo staging qui, e sull'aggiornamento della kb al kit; il lavoro dentro un "
        "tier o un'organizzazione si fa da una sessione aperta in quel repo, che ne carica le regole."
        % corta(os.path.basename(base), 100),
        "Per lavorare in un tier: /cd <cartella del tier>, che ne carica CLAUDE.md, skill e hook, se il "
        "tier non registra il guard read-before-write (il template del tier non lo registra); in uno che lo "
        "registra la prima scrittura dopo /cd viene negata a torto, e si apre una sessione nella sua "
        "cartella. Per un'organizzazione: si apre una sessione nella cartella del suo repo. Da quel repo a "
        "un altro si riapre la sessione: dopo /cd le regole del repo di partenza restano in contesto.",
        "In questa sessione una scrittura con Write, Edit o NotebookEdit dentro un repo annidato che porta "
        "un CLAUDE.md proprio passa solo dopo che quel CLAUDE.md è entrato in contesto (guard "
        "read-before-write); una cartella col solo AGENTS.md non è presidiata, e una scrittura da Bash non "
        "la guarda nessuno. La skill operativa di un tier (<tier>/.claude/skills/<tier>-ops/) da "
        "qui non si invoca, nemmeno dopo una lettura nel tier: chi la deve seguire, come il triage, ne legge "
        "il file SKILL.md.",
    ]


def stampabile(riga):
    """La riga come esce su stdout: un nome non UTF-8 si stampa come `\\udcXX`, sei caratteri e non uno, e va
    contato cosi' o il testo sfora il limite che dichiara (rilettura prima del giro 16); un a capo dentro un nome
    stamperebbe una riga finta nell'elenco."""
    return riga.encode("utf-8", "backslashreplace").decode("utf-8").replace("\n", "\\n").replace("\r", "\\r")


def in_worktree(base):
    """Vero se `base` e' un worktree: `.git` e' un file e la sua riga `gitdir:` passa per `/worktrees/`. La sola
    forma del file non basta: e' un file anche in una radice vera clonata con `--separate-git-dir` o in un submodule,
    dove i tier ci sono (primo giro di sweep prima del merge)."""
    try:
        with open(os.path.join(base, ".git"), encoding="utf-8", errors="replace") as fh:
            riga = fh.readline()
    except OSError:  # anche quando `.git` e' una cartella
        return False
    return riga.startswith("gitdir:") and "/worktrees/" in riga.replace("\\", "/")


def worktree(base):
    """Il testo per una sessione in un worktree della radice: li' tier e organizzazioni, che git ignora, non ci
    sono, e elencarli li darebbe per mancanti (rilettura prima del giro 16)."""
    return [
        "Questa sessione è aperta in «%s», un worktree dell'umbrella di una kb personale (la riga gitdir: di .git "
        "passa per /worktrees/): tier e organizzazioni stanno nella radice del clone, e questo hook qui non li "
        "cerca. Il lavoro dentro un tier o un'organizzazione si fa da una sessione aperta nella cartella di quel repo."
        % corta(os.path.basename(base), 100),
    ]


def main():
    base = radice()
    if in_worktree(base):
        sys.stdout.write("\n".join(stampabile(r) for r in worktree(base)) + "\n")
        return
    voci, problema = tier(base)
    # Le istruzioni stanno in testa e gli elenchi dopo: Claude Code legge al piu' 10.000 caratteri dell'output di un
    # hook (oltre, lo salva in un file e ne mostra l'inizio), quindi cio' che deve arrivare sempre non sta in fondo, e
    # gli elenchi si fermano dentro BUDGET dicendo quante righe hanno lasciato fuori (giro 8 del gate).
    testa = istruzioni(base)
    righe = ["", "Tier (da triage.json):"]
    if problema:
        righe.append("  - " + problema)
    for nome, rel, nota in voci:
        p = os.path.join(base, rel)
        # Ogni nota dice che cosa l'hook ha osservato, non una causa che non ha verificato: un CLAUDE.md puo' stare
        # anche in `.claude/`
        c = cartella(p)
        if c is False:
            nota += " (non trovo la cartella)"
        elif c is None or not leggibile(p):
            nota += " (la cartella non si legge: non so se porta un CLAUDE.md)"
        elif not os.path.isfile(os.path.join(p, "CLAUDE.md")):
            nota += " (non trovo CLAUDE.md nella cartella, dove il template del tier mette le regole comuni dei tier)"
        righe.append(corta("  - %s: %s/" % (nome, rel)) + nota)
    org, non_lette = organizzazioni(base, {rel for _, rel, _ in voci})
    righe += ["", "Organizzazioni fino a due livelli sotto questa radice, fuori dai tier elencati sopra e dalle cartelle "
              "il cui nome comincia con «.» o «_» (cartelle con access-matrix.md e .git):"]
    righe += [corta("  - %s/" % r) for r in org]
    # Le cartelle che non si leggono si contano e non si nominano: un elenco di nomi ha un caso limite per ogni modo in
    # cui puo' non stare nel testo, un numero no (giri 8, 9, 14 e 15 del gate)
    if non_lette:
        righe.append("  - %d %s: un'organizzazione lì dentro non comparirebbe qui"
                     % (len(non_lette), "cartella o link non si legge" if len(non_lette) == 1
                        else "cartelle o link non si leggono"))
    if not org:
        righe.append("  - nessuna trovata" + (" fra le cartelle lette" if non_lette else ""))
    out = [stampabile(r) for r in testa]
    usati = len("\n".join(out))
    for n, riga in enumerate(righe):
        riga = stampabile(riga)
        if usati + len(riga) + 1 > BUDGET:
            out.append("  - e altre %d righe, non stampate: il testo supererebbe il limite che Claude Code legge"
                       % (len(righe) - n))
            break
        out.append(riga)
        usati += len(riga) + 1
    sys.stdout.write("\n".join(out) + "\n")


if __name__ == "__main__":
    # un nome che non e' UTF-8 (una cartella creata da un altro sistema) non deve far morire la stampa, o con lei se ne
    # vanno anche le istruzioni (review prima del merge)
    sys.stdout.reconfigure(errors="backslashreplace")
    try:
        main()
    except Exception as e:  # un hook di avvio che muore toglierebbe anche le istruzioni: escono comunque (giro 9)
        try:
            testa = istruzioni(radice())
        except Exception:
            testa = []
        sys.stdout.write("\n".join(testa + ["", "session-routing: elenco dei repo non prodotto (%s)"
                                             % e.__class__.__name__]) + "\n")
    sys.exit(0)
