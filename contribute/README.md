# contribute — dalla chat a `main`, con le regole del kit

La skill `kb:contribute` porta in una chat di claude.ai le regole con cui una modifica arriva a
`main` in un repository di un'istanza nel profilo semplice: il flusso, strumento per strumento,
del connettore di GitHub, i casi in cui ci si ferma, e ciò che dalla chat non si fa. In chat il
`CLAUDE.md` del repository non si carica da solo, e gli hook non girano: senza questa skill una
chat che scrive non riceve nessuna regola del kit. La skill fa leggere il `CLAUDE.md` del repo
prima di scrivere, e quello resta il testo che comanda.

## Per chi

Per chi lavora dalla chat su un'istanza dove la scrittura dalla chat è configurata: il connettore di
GitHub che scrive, e il permesso di scrittura sui repository della kb. La configurazione (il
connettore, quali strumenti sono permessi e quali bloccati, il plugin `kb`) non la fa questa skill.
Dipende dall'account: in un'org claude.ai (Team o Enterprise) la fa l'Owner dell'org, e il plugin lo
rende «Required» per tutti i membri; su un account individuale (Pro o Max) la fa chi usa l'account, e
il plugin `kb`, che porta questa skill, lo installa lui da una marketplace che aggiunge a mano, senza
che niente lo renda obbligatorio. Come si fa, e che cosa fare se qualcosa non va, lo dice la sezione
«La chat di claude.ai» di `templates/org-annex/README.md`, che questo testo non ricopia. Una chat in
sola lettura non ha bisogno di questa skill.

Da Claude Code la skill si carica allo stesso modo, ma lì il `CLAUDE.md` del repo si carica da
solo e la skill aggiunge poco: il flusso è lo stesso, con `git` al posto degli strumenti del
connettore.

## Che cosa porta, e che cosa rimanda

- **Porta per intero** il flusso, le fermate, ciò che dalla chat non si fa, triage e cura dalla
  chat, e dove si segnala un difetto del kit.
- **Porta in copia** il blocco «Come si porta una modifica a main» del `CLAUDE.md` semplice,
  perché serve prima di aver letto il `CLAUDE.md` del repo. La copia è dichiarata come tale nella
  skill, e un test del kit la confronta con l'originale.
- **Rimanda al repository** tutto il resto: il content owner, i domini di scrittura, il perimetro,
  il formato del journal, e le regole di `.claude/rules/` sullo strato curato e sull'ingresso del
  materiale, che la skill fa leggere dal branch quando servono.

## Non è

- **Non è la skill di triage né quella di cura**, `kb:triage` e `kb:curate`: quelle eseguono
  comandi su un clone, e in chat non girano. Dalla chat triage e cura si fanno a mano, con il flusso
  di questa skill e le regole del repo.
- **Non è una difesa che non dipende dal modello.** Una skill si carica quando il modello giudica
  che il compito la richiede, e il flusso lo segue il modello. Dove il connettore non può leggere i controlli della PR,
  che siano verdi lo dice chi ha chiesto la modifica, e la skill non lo verifica. Le difese che non dipendono da lui
  sono sul forge: il controllo «kit: controlli», che rileva e non previene un file in chiaro sotto
  un pattern cifrato, con un livello nel nome che niente cifra o in un'area `kit-sensitive`, e un
  `.secret.` sotto la chiave `confidential`; e sul piano gratuito di GitHub non ferma il merge di una persona dal
  sito.
