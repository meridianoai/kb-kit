# Aggiornare un'istanza quando il kit cambia

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto. **Lo stesso vale per un numero nella forma `#NNN`**: è una segnalazione sul registro di
quel repository, e sta qui per dire che il punto è aperto e ha una casa, non per mandarti a
leggerla.

Il kit cambia; le istanze non si aggiornano da sole. Il giro è sempre lo stesso:

1. **Aggiorna il kit col gesto del canale da cui l'hai**: `claude plugin update kb@kb-kit` se
   l'hai installato come plugin di Claude Code, `git pull` se è un clone tuo. Il clone che il
   plugin tiene in `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit` non
   si aggiorna con `git pull`: porterebbe avanti il clone e non la copia che le sessioni
   caricano, e lanceresti gli strumenti di una versione e le skill di un'altra senza che niente
   lo segnali; lo stesso fa `claude plugin marketplace update kb-kit`. Se i due sono allineati lo
   dice un confronto: la versione che `claude plugin list` mostra per `kb@kb-kit` deve essere
   quella nell'oggetto dell'ultimo commit del clone, `kb-kit <versione> - generato da <commit>`,
   che stampa questo comando, dove `<config>` è la cartella di configurazione di Claude Code, di
   solito `~/.claude`:

   ```sh
   git -C <config>/plugins/marketplaces/kb-kit log -1 --format=%s
   ```

   `claude plugin update` porta avanti tutti e due, e una sessione già aperta vede le
   skill nuove solo dopo `/reload-plugins` o alla prossima sessione: è ciò che la CLI chiede
   stampando `Restart to apply changes`. Poi **`CHANGELOG.md`**: dice cosa è cambiato e quali voci
   richiedono un'azione (marcate ISTANZE).
2. `scripts/template-check`, **su ogni repo dell'istanza**: lanciato sulla radice guarda solo
   l'umbrella e non dice di non aver guardato i function repo, che vivono sotto. Quindi:

   ```sh
   scripts/template-check <istanza> --template umbrella
   for d in <istanza>/*/; do
     [ -f "$d/index.md" ] && scripts/template-check "$d" --template function-repo
   done
   ```

   File mancanti, righe normative dei dotfile assenti, documento derivato da una versione
   precedente, copia di `hooks/` o di `.claude/hooks/` indietro, voce di `.claude/settings.json`
   che registra un hook assente, `paths:` di una regola di `.claude/rules/` ristretto, blocco
   normativo residuo in un file da cui il kit lo ha spostato o riscritto, o in una skill.
   Residuo è anche un blocco scritto da te fra i marcatori del kit: lì si tolgono i marcatori e
   il testo resta. **Confronta ciò che un clone riceve al prossimo commit, non il disco**: lo
   chiede a git (`git add -A` su una copia dell'indice, che resta com'è) e usa il disco solo per
   spiegare una riga. Un file sistemato sul disco che il prossimo commit non consegna (un bit
   skip-worktree, un pattern della sparse checkout, un lucchetto lasciato da un git ucciso)
   resta una divergenza, con una riga che dice la differenza; uno sbagliato solo sul disco, che
   un clone riceve giusto, non esce (salvo due casi: un markdown di una skill che sul disco Claude Code carica e nessun clone riceve, e un `.gitignore` tolto dal disco col bit assume-unchanged, o cambiato sul disco con un bit sulla sua voce, che esce perché il prossimo commit ne ignorerebbe le regole). Fino a `0 divergenze` e `0 controlli non eseguiti`, su ciascuno: un'uscita
   **3** vuol dire che non ha trovato divergenze ma non ha guardato tutto, e che cosa lo dicono
   le `Nota` sopra il riepilogo che dicono di non aver confrontato, cercato o eseguito qualcosa.
   Non tutte le `Nota` contano: tre restano fuori ed escono anche con uscita 0, cioè una cartella
   `hooks/` assente anche dall'indice di git, una skill che è un link a una cartella fuori dal repo che si legge e un markdown cifrato
   su un clone senza la chiave, e nessuna di loro è la causa di un 3, anche quando è la più
   vicina al riepilogo.
3. Rigenera i file derivati che il changelog indica e risostituisci i placeholder. Quali
   siano non è scritto qui: sono i markdown del template che portano un footer di versione,
   e si chiedono con `grep -rlE '[Vv]ersione[^*]*\*\*[0-9]{4}-[0-9]{2}-[0-9]{2}' templates/`.
4. `scripts/refs-audit <istanza>`: fino a `0 avvisi` e `0 voci inutili`.
5. Se il repo ha un workflow a branch, passa dal gate prima di mergiare (`docs/gate.md`).

I passi 2 e 4 sono deterministici e gratuiti: falli anche quando pensi di non aver toccato
niente, perché è così che ci si accorge di aver toccato qualcosa.

**Un'istanza non tiene nessun documento della propria deriva**, ed è una decisione dichiarata
(ADR 0002, addendum 2026-09-08): il record è l'output del passo 2, che si rifà invece di essere
aggiornato. Un foglio scritto a mano decadrebbe **anche su un repo fermo**, perché a muoversi è
il lato kit: misurato su due repo con **zero commit** fra il 2026-09-03 e il 2026-09-08, il cui
conteggio è cambiato lo stesso perché il 2026-09-05 il kit ha cominciato a spedire
`.deixis-rules` nel template del function repo. Ciò che quel passo NON sa dire è se le voci
`ISTANZE (manuale)` del changelog le hai lette: quello lo dichiari tu, in `.changelog-seen` nella
radice del repo, col comando che lo strumento stampa sotto l'elenco. È una riga che lo strumento
legge, non il foglio che qui si scarta. Dice «lette» e non «fatte», e una voce aggiunta dopo sotto
quella riga non esce più.
