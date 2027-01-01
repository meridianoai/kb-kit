# CLAUDE.md (<org>/kb-meta)

Umbrella del company kb dell'org **<org>**. Organizzato per audience/funzione: ogni
funzione è un repo (`kb-<function>`) clonato come sottocartella di questo umbrella.
Vedi README.md per la mappa repo.

<!-- kit:normativo -->
## Come si porta una modifica a main

Chi lavora chiede a Claude, da Claude Code o dalla chat (nell'umbrella solo da Claude Code), e
Claude porta la modifica fino a `main`: non si ferma alla PR.

1. Branch nuovo da `main` di adesso, `u/<username>/<slug>`; mai un commit su `main`.
2. Da quel branch legge il `CLAUDE.md` e i file da modificare; la voce di journal, se c'è, è un file nuovo.
3. Tutte le modifiche in un commit solo, con la voce di journal per ultima.
4. PR; merge quando il controllo del kit è verde, il diff tocca solo ciò che è stato chiesto e,
   sullo strato curato, chi ha chiesto ha approvato quel diff.
5. PR in conflitto: branch nuovo da `main`, file riletti da lì, stesse modifiche, PR nuova.
6. Un rosso di `template-check` è una issue per il maintainer, e non ferma il merge. Un altro rosso
   su ciò che la modifica non ha toccato (il file che segnala non sta nel diff, o `main` è rosso
   allo stesso modo) si corregge **prima**, in una PR a parte, se quel file è nell'overlay,
   nell'indice o nel journal; unita quella, la PR della modifica si rifà come al punto 5. Fuori da
   quei file, o se non sai correggerlo, ti fermi: una PR con un controllo rosso diverso da
   `template-check` non si unisce mai.

La PR resta aperta, assegnata a chi decide, se: il file sta sotto un pattern cifrato (dalla chat mai); tocca `.git-crypt/`,
`.github/`, `hooks/`, `tools/`, `credentials/`, `.kit-tier`, `.kit-profile`, `.kit-archives`, i file di regole, `.refs-allow`,
`.refs-ignore`, `.refs-external`, un blocco del kit o, in ogni cartella, `.gitattributes`, `.claude/`, `.agents/`,
`.codex/`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `AGENTS.override.md` (la unisce un maintainer); cambia
o toglie righe di un curato di cui chi chiede non è content owner, o le chiede dalla chat (la unisce il content owner); un
altro controllo resta rosso e non si sa correggerlo. I commit di Claude portano il trailer `Co-Authored-By`. Un difetto del
kit non si corregge qui: va nelle issue del suo repository, per meccanica e senza nominare l'istanza.
<!-- /kit:normativo -->

## Conventions

- Nuovo function repo: `<github-org>/kb-<function>`, clonato in `<path-umbrella>/<function>/`.
- **In git entra testo**: documenti, immagini, registrazioni ed esportazioni stanno negli archivi che
  `.kit-archives` dichiara, e la regola intera è in `intake.md`, fra le regole di ogni function repo.
- Materiale sensibile: git-crypt nel repo pertinente (pattern `.gitattributes`:
  `*.secret.*` e `secrets.md` per chi ha la chiave di default del repo, `*.confidential.*` per chi
  riceve la chiave `confidential`, dove il repo l'ha creata). Il suffisso conserva l'estensione vera; cifrare una
  cartella intera è un'eccezione, che il function repo dichiara nella propria soglia. La cifratura si
  accende repo per repo, in un secondo stadio: finché un repo non l'ha accesa, un file che un
  pattern prende viene **rifiutato** al commit sui cloni che hanno attivato gli hook del kit
  (un clone senza hook non esegue nessun controllo), perché entrerebbe in chiaro. Quindi i due
  suffissi si usano solo nei repo che cifrano, e che nel `.gitattributes` portano quel pattern: uno
  nato prima può non averlo (`git check-attr filter -- x.confidential.pdf` risponde `unspecified`).
  Un repo cifra se `git ls-files .git-crypt`
  risponde qualcosa; un repo cifrato con la sola chiave simmetrica quella cartella non ce
  l'ha, e lo dice chi lo ha impostato. Che il tuo ruolo riceva la chiave lo dice
  `access-matrix.md`, non il repo.
- Harness (tools, credentials, skills, MCP config) vive **dentro il function repo**
  che lo usa. Secrets di back-office: dove li mette il blocco «Dove va una credenziale» di `access-matrix.md`.
  **Root = handbook condiviso con tutti gli onboardati, zero segreti** (i pattern
  git-crypt restano dichiarati: finché la root non cifra, la rete è il controllo sul forge, e il
  rifiuto al commit sui cloni che hanno attivato gli hook, non la cifratura); tiene convenzioni, repo map, profilo org e `access-matrix.md`.
- LLM-wiki overlay: **per function repo** (`index.md` + il journal in `log/` + entity page nel
  repo che li possiede); mai un grafo cross-repo (i riferimenti tra repo sono seam
  espliciti `repo + path`: fra backtick, la cartella del repo, una barra, il percorso, che è la forma
  che `refs-audit` controlla).
