# Access matrix — <org>

> I blocchi marcati `kit:normativo` (i commenti che li delimitano si vedono solo nel
> sorgente) vengono dal kit di architettura dell'org: non si riscrivono a mano, si
> riportano aggiornati da lì. Chi mantiene l'istanza ha un controllo che verifica che
> siano arrivati. Tutto il resto di questo file è vostro.

Ruoli × function repo × chiavi × servizi. Da compilare/aggiornare a ogni onboarding, **prima**
di collocare credenziali condivise. Dove va una credenziale lo decide il blocco «Dove va una
credenziale» qui sotto, su chi ha ciascuna chiave e non sul nome del repo.

Il root (`kb-meta`) è l'**handbook condiviso**: ogni onboardato lo clona (r), zero segreti.
Che cosa fa chi entra lo dice la sezione «Onboarding» del `README.md`, in questo stesso repo.

Legenda della tabella dei ruoli: rw = clone e chiave di default del repo; r = clone senza la
chiave di default; - = nessun clone. Una named key non sta in questa tabella: un ruolo che ne ha
una resta `r` (o `rw`), e la named key la dice la tabella «Chiavi». Un ruolo esterno all'org porta `(esterno)` nel nome.

| Ruolo | kb-meta (root) | kb-<function-1> | kb-<function-2> | Servizi usati |
|---|---|---|---|---|
| <owner> | rw | rw | rw | tutti |
| <ruolo> (TBD) | r | rw | - | <servizi> |

## Dove va una credenziale (obbligatoria prima della prima credenziale)

<!-- kit:normativo -->
**Una credenziale cifrata sotto una chiave è di chiunque abbia quella chiave**, storia compresa:
chi la ha legge ogni versione cifrata con quella chiave, anche le passate, e il potere che la credenziale dà sul servizio si
toglie solo ruotandola presso il servizio. Quindi per ogni credenziale custodita valgono due
condizioni, e la seconda è quella che si dimentica:

- **chi la usa ha la chiave** sotto cui sta, altrimenti non la trova: è la regola access-lattice,
  per cui una credenziale usata da più funzioni va sotto una chiave che hanno tutte;
- **chi ha la chiave ha titolo al potere che dà**: può fare sul servizio ciò che la credenziale
  permette, per il proprio ruolo e non per fiducia.

**Un host o un processo che ha un clone sbloccato è un key holder** (il nodo di un lavoro
programmato, un agente): in «Chiavi» compare fra chi ha la chiave, col titolo di chi ne risponde.

La casa è una **chiave**, non un repo: la chiave di default di un repo, o una named key, che nello
stesso repo cifra solo alcuni path e si dà solo ad alcune persone. Fra le chiavi che soddisfano le
due condizioni si sceglie quella del repo del tool che usa la credenziale, poi quella con meno key
holder. Se nessuna le soddisfa, la credenziale non si colloca «intanto» dove capita: se ne chiede
una più stretta, si sposta il lavoro dove la credenziale c'è già, si crea una named key, o ciascuno
usa il proprio account.

Prima di collocare, due domande che possono rispondere «non si custodisce»:

- **la piattaforma ha ruoli?** Allora ogni persona opera col proprio account e il ruolo che le
  serve, e qui si registra il ruolo, non una password. Vale per le persone: la credenziale di un
  tool che lavora sulla stessa piattaforma si colloca lo stesso;
- **basta il risultato?** (i post pubblicati, un export) Allora lo produce un lavoro che gira dove la
  credenziale c'è già, e chi ne ha bisogno riceve il contenuto, non la credenziale.

Quattro regole fisse:

- **l'umbrella non custodisce segreti**, nemmeno sotto una chiave dei soli owner: lo clona chiunque
  sia onboardato;
- **il login che una persona usa a mano su un servizio di livello owner** (il registrar, il pannello
  del DNS, l'amministrazione della posta, un portale fiscale) **non entra in questi repo**: sta nel
  password manager degli owner, e qui si scrive chi lo tiene e dove. I segreti di quel livello che un
  tool usa (l'identità di un'app, il token API del DNS) stanno nel repo admin, o nel suo equivalente,
  sotto una chiave dei soli owner: la chiave di default finché i suoi key holder sono solo owner, una
  named key, `owner`, appena la chiave di default ha un key holder che non è owner. Un account solo
  che più persone usano in comune si scioglie in utenti per persona, coi ruoli che la piattaforma
  offre;
- **un esterno non ha chiavi**, di default. Un fornitore che opera ha un'identità sua presso il
  servizio, dove la piattaforma la offre, e una named key sua per ciò che deve leggere;
- **la credenziale di una persona** (un token che agisce a suo nome) sta in un repo condiviso solo
  sotto una chiave i cui key holder sono lei, gli owner o una parte di loro, più l'host che la
  usa, e qui si dichiara delegata, con il nome di chi l'ha data. Se il token dà potere anche fuori
  dall'org, la chiave la hanno lei sola e l'host.

**Una credenziale che una persona senza titolo ha potuto leggere si ruota**, e non basta spostarla:
la storia la conserva sotto la chiave di prima, quindi vale anche se lo spostamento precede la
concessione della chiave. È lo scatto da un'organizzazione snella a una più strutturata, e lo
segna il primo key holder senza titolo, a qualunque taglia. Quando una persona esce si ruota ciò che
la colonna «All'uscita si ruota» elenca per le chiavi che aveva, e se teneva un login di «Owner e
break-glass» quei login si cambiano, insieme al suo accesso al password manager; una credenziale delegata
di cui era il delegante (la tabella dei servizi lo nomina) si riautorizza da un'altra persona, e dove la
piattaforma non documenta che cosa succede al token si pianifica come se smettesse di funzionare. Ogni key holder può dare la chiave
ad altri, e nessuno strumento confronta queste tabelle con le chiavi registrate nei repo: valgono
quanto sono tenute aggiornate.
<!-- /kit:normativo -->

## Chiavi

Una riga per chiave: la chiave di default di ogni repo che cifra, e ogni named key. `confidential` è
la named key del secondo livello: cifra i file `*.confidential.*` di quel repo, si crea quando serve a
qualcuno, e va data anche a chi ha già la chiave di default, che altrimenti quei file non li legge più.
Dopo una revoca al suo posto c'è `confidential-2`, e così via: la riga si aggiorna col nome nuovo.

| Chiave | Repo | Che cosa cifra | Chi la ha (ruoli e host; le persone nella tabella dei key holder) | All'uscita si ruota |
|---|---|---|---|---|
| nessuna ancora: la cifratura non è accesa | — | — | — | — |

## Servizi e credenziali

Una riga per servizio. «Account per persona» dice chi opera col proprio account e con quale ruolo
sulla piattaforma; «Credenziale custodita» resta vuota quando non se ne custodisce nessuna.
«Specie»: statica (una API key, un client secret: il valore sta nel repo) o rotante (un token che
cambia da sé: il valore vivo sta nello store del nodo che lo usa, nel repo al più il seme).

| Servizio | Account per persona (ruolo) | Credenziale custodita | Scope | Specie | Dell'org o delegata (da chi) | Chiave |
|---|---|---|---|---|---|---|
| nessuno ancora | — | — | — | — | — | — |

## Owner e break-glass

| Che cosa | Chi | Dove | All'uscita di chi lo tiene si cambia |
|---|---|---|---|
| Login degli owner sui servizi | da compilare | password manager degli owner: da compilare | da compilare |
| Accesso d'emergenza (break-glass), se nessun owner risponde | da compilare | da compilare | da compilare |

## Key holder (obbligatoria)

<!-- kit:normativo -->
git-crypt registra **fingerprint, non persone**: in `.git-crypt/keys/` ci sono file
nominati con il fingerprint, e l'associazione con la persona esiste solo nella keyring di
chi ha eseguito `add-gpg-user`. Senza questa tabella, a un offboarding non sai quale
fingerprint rimuovere. Si aggiorna nello stesso momento in cui si aggiunge o si toglie una
chiave, non dopo.
<!-- /kit:normativo -->

| Fingerprint (40 char) | Persona | UID della chiave | Repo e chiave (`default` o il nome) | Aggiunta il |
|---|---|---|---|---|
| `<FPR>` | <persona> | <uid, può essere diverso dall'email dell'org> | <repo> | <YYYY-MM-DD> |

<!-- kit:normativo -->
Lo UID è solo un'etichetta: git-crypt identifica per fingerprint, quindi una chiave
generata con un indirizzo personale va bene. L'email che finisce nella history è quella
del committer, che si configura per-path sul nodo (vedi il doc di onboarding).
<!-- /kit:normativo -->

<!-- kit:normativo -->
La procedura che l'owner esegue per concedere e revocare l'accesso (verifica della chiave,
`add-gpg-user`, registrazione qui, offboarding) **non è distribuita con questi repo**: vive
nella documentazione di architettura interna. È un'assenza voluta, non una dimenticanza:
sono passi che esegue solo chi detiene le chiavi. Se la stai cercando e non ce l'hai,
chiedila a chi te le ha date.
<!-- /kit:normativo -->
