---
paths:
  - "clone-update.md"
  - "onboarding.md"
  - "**/hooks/**"
  - "**/.frontmatter-rules"
  - "**/.index-rules"
  - "**/.deixis-rules"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica la
procedura di aggiornamento del clone, `onboarding.md`, un hook del kit o un file di regole, e
**dopo** la prima scrittura, non prima: il divieto che serve prima di tutto, nessun foglio della
deriva, resta anche nel `CLAUDE.md`.
<!-- /kit:normativo -->

## La deriva dal kit non si annota: si rimisura

<!-- kit:normativo -->
Questi repo derivano da un template, e il template si muove. **Nessuno di questi repo tiene un
documento della propria deriva**: né un file dedicato, né una tabella dentro un altro documento,
né una voce di backlog che elenchi cosa è allineato e cosa no. Il record è l'output dello
strumento di confronto che il kit spedisce, e si **rifà** quando serve invece di essere
aggiornato.

**Non è una cosa che manca, è una decisione, e la ragione è misurata.** Un foglio del genere
decade **anche su un repo che nessuno tocca**, perché a muoversi è l'altro lato. Misurato fra il
2026-09-03 e il 2026-09-08 su due di questi repo, **entrambi a zero commit** in quella finestra:
il loro conteggio di file mancanti è cambiato lo stesso, da 4 a 5 e da 2 a 3, perché il 2026-09-05
il kit ha cominciato a spedire un file di regole che prima non spediva. Chi avesse scritto il
numero il 3 avrebbe avuto in mano un foglio falso il giorno 8 senza aver fatto niente. E non si
muove solo il testo confrontato: nella stessa finestra un terzo dei commit del kit ha toccato
**anche lo strumento che lo confronta**. Cambia ciò che ti viene chiesto e cambia il metro che te
lo dice.

**Quello che si annota invece è il comando**, con la data in cui è stato eseguito l'ultima volta
se serve, e chiunque abbia il clone del kit lo rilancia. Questa forma qui dentro è già nata da
sola, in un backlog che l'aveva scritta così: *«la fonte di questa voce non è un numero scritto
qui: è un comando che chiunque abbia il clone del kit può rieseguire, ed è l'unica forma di prova
che regge, perché il conteggio cambia a ogni modifica del template»*. Questa regola la generalizza,
non la impone dall'alto.

**Una divergenza che tieni apposta non si dichiara in prosa.** Scriverla non la toglie
dall'output dello strumento, quindi non porta a zero divergenze e in più diventa una seconda
affermazione da tenere allineata. Si segnala a monte come issue, dove può diventare uno stato che
lo strumento legge.

**Contro chi vale questa regola, per gradi**, perché una promessa non qualificata copre proprio i
casi che ha appena regalato:

- **piena** verso un repo che non ha editato a mano la propria copia dei file del kit: lì lo
  strumento calcola la deriva per intero, e nessun foglio scritto a mano batte un comando;
- **parziale** verso un repo che quella copia l'ha editata: su alcuni file lo strumento confronta
  la versione dichiarata nel footer e non il testo, quindi un testo cambiato a mano con il footer
  lasciato al valore giusto **non risulta**. È noto a monte, ed è aperto;
- **nulla** su due cose, e vanno sapute perché sono proprio quelle per cui verrebbe voglia di
  scrivere il foglio. La prima: le voci del changelog del kit marcate come azioni manuali, di cui lo
  strumento non può sapere se le hai fatte. Sa solo fin dove qualcuno dichiara di averle lette:
  una riga in `.changelog-seen`, scritta col comando che lui stesso stampa, e senza quella riga le
  ristampa **tutte a ogni giro**. È uno stato che lo strumento legge, non un foglio: non se ne
  scrive un altro accanto. La seconda: tutto ciò che vive nel clone e non è versionato — la configurazione
  per-clone dei controlli, il guard sul ramo principale — dove lo strumento è verde qualunque
  cosa ci sia, perché non ha un secondo file con cui confrontare. Per quella seconda metà l'unica
  risposta è **rieseguire la procedura di aggiornamento del clone**, e nessuno strumento segnala
  che non l'hai eseguita.
<!-- /kit:normativo -->

La procedura che esegue tutto questo dopo un `git pull` è `clone-update.md`, passo 9.
