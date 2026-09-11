# tools/ — convenzioni per gli script di funzione

- **Risoluzione credenziali a 3 livelli** (obbligatoria, è il ponte tra agenti CLI e
  gateway): flag CLI → variabile d'ambiente → `credentials/<service>.secret.md`
  (formato `key: value`). Su un nodo col repo unlocked funziona il file; su un
  gateway/istanza agente funziona l'env, senza che il file esista.
- **Nessun token in file versionati**: i valori rotanti (access token, refresh
  ruotanti, cookie di sessione) si persistono nello store di nodo
  (`${XDG_STATE_HOME:-$HOME/.local/state}/<tool>/`, permessi 600), mai nel secret
  file del repo: un write-back sporca un blob git-crypt a ogni run e non è mergeabile.
- **Path relativi al repo**: `REPO_ROOT = Path(__file__).resolve().parents[2]` (per
  script in `tools/<service>/<script>.py`); i data lake si referenziano come
  `REPO_ROOT / "<domain>"`. Mai path assoluti.
- **Esecuzione**: ambienti effimeri con `uv run --with <pkg> python tools/...`; niente
  installazioni globali. Librerie DB via modulo Python (es. sqlite3 stdlib), nessuna
  dipendenza da CLI di sistema.
- **Scritture esterne**: default dry-run; le operazioni write verso i SaaS passano dai
  comandi espliciti documentati nella skill di funzione.
