# contribute — dalla chat a `main`, con le regole del kit

La skill `kb:contribute` porta in una chat di claude.ai le regole con cui una modifica arriva a
`main` in un repository di un'istanza nel profilo semplice: il flusso, strumento per strumento,
del connettore di GitHub, i casi in cui ci si ferma, e ciò che dalla chat non si fa. In chat il
`CLAUDE.md` del repository non si carica da solo, e gli hook non girano: senza questa skill una
chat che scrive non riceve nessuna regola del kit. La skill fa leggere il `CLAUDE.md` del repo
prima di scrivere, e quello resta il testo che comanda.

## Per chi

Per chi lavora dalla chat su un'istanza la cui org ha abilitato la scrittura dalla chat: il
connettore di GitHub che scrive, e il permesso di scrittura sui repository della kb. La
configurazione dell'org (il connettore, quali strumenti sono permessi e quali bloccati, il plugin
richiesto a tutti i membri) non la fa questa skill, e una chat in sola lettura non ne ha bisogno.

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
  che il compito la richiede, e il flusso lo segue il modello. Le difese che non dipendono da lui
  sono sul forge: il controllo «kit: controlli», che rileva un file in chiaro sotto un pattern
  cifrato e non lo previene, e sul piano gratuito di GitHub non ferma il merge di una persona dal
  sito.
