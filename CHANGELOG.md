# CHANGELOG - kb-kit

A chi serve: a chi ha un'istanza costruita con questo kit e ha appena aggiornato la propria
copia. Questo file dice **cosa è cambiato** e **cosa devi rifare**.

Le voci marcate **ISTANZE** chiedono un'azione su un'istanza che esiste già; le altre riguardano
solo chi istanzia da zero. Il sottoinsieme **ISTANZE (manuale)** è quello che nessuno strumento
consegna, perché non tocca nessun file confrontabile: `scripts/template-check` lo elenca a parte,
in coda, sempre, perché non può sapere se l'hai già letto.

**Il giro di aggiornamento sta in `docs/updating.md`**, che dice in che ordine si fanno i passi e
come si verifica di essere arrivati.

**Questo file parte dal primo rilascio di questo repository**, e non è una perdita: quello che è
successo prima è già dentro i file che hai in mano. Le versioni sono quelle di `.kb-kit-source`,
non le date di lavorazione del kit.
## 2026-09-11 (centosedicesimo giro: la guida d'uso del kit)
### La guida d'uso del kit vive in `docs/`, e i tuoi repo ne ricevono il rimando

**ISTANZE.** Fino a questo giro il kit ti consegnava l'impianto — come si istanzia, come si
onboarda una persona, come si aggiorna un'istanza, come gira il review gate — e non l'uso
quotidiano: che cosa siano i tre strati, come un file entra e diventa conoscenza, come si deriva
una pagina curata da un originale, che cosa vuol dire ciascuno dei termini che il kit usa. Quel
materiale non era scritto in nessun posto che tu ricevessi. Da questo giro sta in `docs/`, in
cinque documenti: `docs/guide.md` (da dove si comincia, e in che ordine si legge il resto),
`docs/model.md`, `docs/flow.md`, `docs/curation.md` e `docs/glossary.md`.

**Che cosa devi rifare sulla tua istanza**, e sono quattro cose.

1. **Il `README.md` del tuo repo umbrella ha un blocco normativo nuovo**, «La guida d'uso del
   kit», che manda chi lavora nei tuoi repo a quella cartella. `scripts/template-check` te lo
   segnala come `MANCA BLOCCO` finché non lo riporti.
2. **Il tuo `onboarding.md` è indietro.** La versione nuova, `2026-09-11`, porta due cose che
   prima il documento chiedeva senza dire come: l'installazione di `gpg` e `git-crypt` fra i
   prerequisiti di piattaforma, e al passo 4 il comando che genera una chiave **con** la
   sottochiave di cifratura, la trappola che la fa nascere senza, che cosa succede alla
   passphrase e come si esporta la chiave pubblica. È un documento derivato: si **rigenera** dal
   template, non si corregge a mano.
3. **Aggiungi a mano una riga al `.refs-allow` del tuo repo umbrella** — **ISTANZE (manuale)**,
   perché `.refs-allow` non è un blocco normativo e niente te lo consegna da solo:

       docs/guide.md  # la guida d'uso del kit, nel repository da cui il kit si installa: non e' un file di questo repo

   Senza quella riga, il blocco nuovo del `README.md` nomina un path che nel tuo repo non
   esiste, e `scripts/refs-audit` lo conta come avviso: il tuo giro di aggiornamento non arriva
   più a `0 avvisi`, che è la soglia che il kit ti ha insegnato a usare.
4. **Se rigeneri la skill `<org>-block` dal template**, ci trovi una sezione nuova su
   `ingest-audit` — lo strumento che dice che cosa di un repo non è ancora entrato nella kb — con
   i suoi esiti spiegati uno per uno. Non è un controllo pre-commit e non è obbligatoria: la
   stessa spiegazione viaggia in `docs/`, quindi se non rigeneri quella skill non perdi niente.

**Due righe che cambiano quello che leggi, e non chiedono nessuna azione.** Il `README.md` di
questo repository dichiara che l'**interrogazione con provenienza** — fare una domanda alla tua
base di conoscenza e ottenere una risposta che cita le note da cui viene — non è costruita, né
qui né altrove: chi la cercava sapeva di non trovarla, ma non sapeva se stesse cercando male. E
il `CLAUDE.md` del template di function repo non dice più che lo script che verifica il
watermark di copertura «non è distribuito con questo repo»: lo nomina, `ingest-audit`, e dice
che viaggia col kit. Quella riga arriva solo alle istanze nuove, perché non è normativa: se il
tuo `CLAUDE.md` porta ancora la frase vecchia, lo strumento ce l'hai lo stesso.

