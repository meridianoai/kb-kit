# access — dare, provare e togliere l'accesso ai file riservati

La skill `kb:access` guida chi possiede una kb quando una persona o un agente deve aprire i file
`.confidential.` e non i `.secret.`: l'identità GPG di un agente, la concessione, la prova da un
clone che resta bloccato, e la revoca, che cambia la chiave e ricifra i file.

## Che cosa c'è qui

- `SKILL.md` / `AGENTS.md` — gli entrypoint della skill `kb:access` (frontmatter Claude Code e
  specchio per gli agenti generici; stesso corpo).
- Lo strumento sta in `scripts/crypt-access`, accanto agli altri. La sua intestazione dice che cosa
  promette, contro chi, e con quali uscite.

## Che cosa serve

Un repo col secondo livello acceso (`docs/encryption.md`, «Accendere il secondo livello»), un clone
sbloccato di chi possiede la kb, `gpg`, `git-crypt` e `python3`. Provato su Linux con git-crypt 0.6.0 e 0.7.0
e su macOS con git-crypt 0.8.0; su Windows no.

## Non è

- **Non è la guida alla chiave di default**, quella dei `.secret.`: concederla e ruotarla sta in
  `docs/onboarding-owner.md` e in `docs/encryption.md`, «Revocare».
- **Non accende il secondo livello**, che è un gesto di chi possiede il repo.
- **Non è l'offboarding di una persona**: la revoca è uno dei suoi passi, e la sequenza intera sta in
  `docs/onboarding-owner.md`.
