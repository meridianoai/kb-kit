# Access matrix — <org>

> I blocchi marcati `kit:normativo` (i commenti che li delimitano si vedono solo nel
> sorgente) vengono dal kit di architettura dell'org: non si riscrivono a mano, si
> riportano aggiornati da lì. Chi mantiene l'istanza ha un controllo che verifica che
> siano arrivati. Tutto il resto di questo file è vostro.

Ruoli × function repo × servizi. Da compilare/aggiornare a ogni onboarding, **prima**
di collocare credenziali condivise. Regola access-lattice: una
credenziale usata da più funzioni va nel repo **meno privilegiato** tra quelli la cui
audience la usa.

Il root (`kb-meta`) è l'**handbook condiviso**: ogni onboardato lo clona (r), zero segreti.
La procedura di onboarding e' [`onboarding.md`](onboarding.md), in questo stesso repo.

Legenda: rw = clone + git-crypt key; r = clone senza key (o key parziale); - = nessun accesso.

| Ruolo | kb-meta (root) | kb-<function-1> | kb-<function-2> | Servizi usati |
|---|---|---|---|---|
| <owner> | rw | rw | rw | tutti |
| <ruolo> (TBD) | r | rw | - | <servizi> |

## Key holder (obbligatoria)

<!-- kit:normativo -->
git-crypt registra **fingerprint, non persone**: in `.git-crypt/keys/` ci sono file
nominati con il fingerprint, e l'associazione con la persona esiste solo nella keyring di
chi ha eseguito `add-gpg-user`. Senza questa tabella, a un offboarding non sai quale
fingerprint rimuovere. Si aggiorna nello stesso momento in cui si aggiunge o si toglie una
chiave, non dopo.
<!-- /kit:normativo -->

| Fingerprint (40 char) | Persona | UID della chiave | Repo | Aggiunta il |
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

## Collocazioni credenziali derivate

- `<service>.secret.md` → `<function>/credentials/`: usato solo da ruoli <function>.
- Secrets org-wide di back-office (DNS/infra, email) → `secrets.md` del repo admin
  (o equivalente): il root non tiene alcun segreto.
- Caveat: se un repo con segreti avrà key-holder esterni, spostare le credenziali
  sotto una **named key** git-crypt.
