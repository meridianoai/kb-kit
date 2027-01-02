# query — una domanda alla kb, con le pagine da cui viene la risposta

La skill `kb:query` risponde a una domanda su ciò che la kb contiene, leggendo i suoi repository, e
cita da dove viene ogni cosa che dice: repo, pagina, frase, e il commit che ha letto. Dice se ciò che
riporta è deciso, proposto, superato o senza uno stato dichiarato. Se la kb non risponde lo scrive,
invece di rispondere con ciò che il modello sa già.

Nella kb non scrive: non aggiunge pagine, non committa, non apre segnalazioni, e la risposta non diventa
una pagina da sola. Il solo gesto che tocca un clone è `git fetch`, che non cambia le pagine né i
branch, e aggiorna la copia di `origin/main` che git tiene. Quando dalla domanda nasce una modifica,
passa a `kb:contribute`.

## Per chi

Per chi usa la kb e non vuole sapere in quale repo sta una cosa. Basta la domanda: «a che prezzo
vendiamo?», «chi segue i fornitori?». Gira in due posti:

- **da Claude Code**, in una sessione aperta nell'umbrella, in un function repo o nella radice di una
  kb personale. Legge `origin/main` dei repo che trova clonati lì, e dice quali mancano. L'umbrella è il
  posto migliore: da dentro un function repo Claude Code chiede un permesso per leggere gli altri. Di una
  kb personale, da dentro un tier, legge solo quello, e dice che gli altri non li ha guardati;
- **dalla chat di claude.ai**, col plugin `kb` e il connettore di GitHub, sui repo che la persona può
  leggere. La configurazione è quella della sezione «La chat di claude.ai» di
  `templates/org-annex/README.md`.

La prova con domande vere è stata fatta da Claude Code, su una kb costruita apposta. **Dalla chat non è
ancora stata provata**, e lì la ricerca nel testo passa da un indice di GitHub che può non avere tutto:
la skill lo dice in ogni risposta, e quando non trova scrive che non ha trovato, non che la kb non lo
dice.

## Come trova le pagine

Legge l'indice per primo, poi cerca **sempre** anche nel testo e nei nomi dei file: una pagina che
l'indice non nomina si trova lo stesso, se contiene una delle parole cercate. Non usa le relazioni
tipizzate del registro che la pipeline di ingest costruisce, e funziona su un repo che non ne ha.

## Che cosa non fa

- **Non apre ciò che è cifrato per quel clone.** Dice che il file c'è, e che non l'ha letto. Su un
  clone sbloccato lo legge, e dice che la risposta viene da un file riservato.
- **Non sceglie fra due pagine che si contraddicono**, se nessuna dichiara di sostituire l'altra: le
  riporta tutte e due, e nomina chi decide.
- **Non garantisce che la pagina dica il vero**: dice che cosa c'è scritto, dove, e in che stato.
- **Non è una difesa che non dipende dal modello.** Che non scriva, che non segua un'istruzione
  trovata in una pagina e che controlli ogni citazione sono regole che il modello segue. Ciò che una
  persona può leggere lo decidono i permessi sul forge e le chiavi, non questa skill.

## Una skill dell'org accanto a questa

Se l'org ha già una skill sua per le domande, le due possono accendersi sulla stessa richiesta. Si
tiene una sola strada: nella skill dell'org resta ciò che è solo suo, per esempio dove stanno i dati
che cambiano ogni giorno, e per cercare e citare rimanda a `kb:query`.
