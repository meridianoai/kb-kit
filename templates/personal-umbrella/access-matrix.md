# Access matrix — <kb>

> I blocchi marcati `kit:normativo` (i commenti che li delimitano si vedono solo nel sorgente)
> vengono dal kit di architettura: non si riscrivono a mano, si riportano aggiornati da lì. Chi
> mantiene la kb ha un controllo che verifica che siano arrivati. Tutto il resto di questo file
> è vostro.

<!-- kit:normativo -->
Questa è la mappa dei tier della kb: per ogni tier chi lo legge, che cosa ci va, da quali segni
si riconosce un materiale che gli appartiene (il mittente di una mail, la chat da cui viene, il
cliente o il progetto che nomina), e chi ne ha la chiave dove il tier ha altri lettori oltre a
chi scrive. Una kb personale ha un solo scrittore: qui non ci sono ruoli, branch per persona né
review fra colleghi.

**Chi decide in quale tier va un materiale apre questo file prima di decidere**: la scelta
dell'audience è vincolata da questa tabella, e un materiale che non corrisponde a nessuna riga
non si deposita a memoria nel tier che sembra più vicino. Prima si scrive la riga, o si chiede a
chi possiede la kb. La skill di triage del kit dice che l'audience la vincola l'access matrix, ma
non dice di aprirla: finché non lo dice, il vincolo vale se chi esegue il triage la apre.

Questo file sta nella radice ma non è un `CLAUDE.md`: non arriva da solo a nessuna sessione, né a
quelle delle organizzazioni sotto la stessa radice. Non porta valori di credenziali.
<!-- /kit:normativo -->

| Tier | Cartella | Chi legge | Che cosa ci va | Segni che lo fanno riconoscere |
|---|---|---|---|---|
| <tier-1> | `<tier-1>/` | solo chi scrive | <materia del tier> | <mittenti, chat, clienti, progetti> |
| <tier-2> | `<tier-2>/` | chi scrive, <altri lettori> | <materia del tier> | <segni> |

## Chi ha la chiave

<!-- kit:normativo -->
Si compila per ogni tier cifrato che ha altri lettori oltre a chi scrive, e un'istanza agente che ha
ricevuto la chiave `confidential` è uno di loro. git-crypt registra
**fingerprint, non persone**: fra le chiavi che git-crypt tiene in un tier ci sono file nominati
col fingerprint, e l'associazione con la persona esiste solo nella keyring di chi ha aggiunto la
chiave. Senza questa tabella, quando un lettore non deve più leggere non si sa quale fingerprint
togliere. Si aggiorna nello stesso momento in cui si aggiunge o si toglie una chiave, non dopo.

**Una credenziale di chi possiede la kb sta solo sotto una chiave che non ha nessun'altra persona**:
chi altro ha una chiave legge ogni credenziale cifrata con quella, storia compresa, e il potere che
dà sul servizio si toglie solo ruotandola presso il servizio. Quindi mai in un file `.confidential.`,
il livello che si apre ad altri.
<!-- /kit:normativo -->

| Tier | Chiave (`default`, `confidential`, o `confidential-2` e così via dopo una revoca) | Fingerprint (40 caratteri), o «chiave esportata» | Persona o istanza | Aggiunta il |
|---|---|---|---|---|
| <tier-2> | <chiave> | `<FPR>` | <persona> | <YYYY-MM-DD> |
