# update — portare un'istanza che esiste al kit nuovo

Come si aggiorna un'istanza costruita con una versione vecchia del kit, dopo aver aggiornato il
kit: un'istanza di org (umbrella e function repo, da `templates/org-annex/`), una kb personale
(la radice da `templates/personal-umbrella/` e i tier da `templates/personal-tier/`) o un tier da
solo (da `templates/personal-tier/`, o adottato con `docs/adoption.md`). Chi la usa aggiorna il plugin,
apre una sessione nella radice dell'istanza e dice «aggiorna questa kb al kit nuovo»; la skill
porta ogni repo a zero divergenze con `scripts/template-check`, salvo la riga attesa di un function repo che cifra `log.md`, e si ferma dove serve una persona.

La procedura che questa skill esegue sta in `docs/updating.md`, per chi possiede l'istanza, e,
in un'istanza di org rigorosa, nel `clone-update.md` dell'umbrella, per ogni clone (un'istanza
semplice quel file non lo riceve): quelle restano la specifica, e la skill le esegue e le cita
invece di ricopiarle. Per un'istanza di org fa scegliere il profilo d'uso prima di toccare
qualcosa: il semplice è il default, e un'istanza nata prima dei profili ci passa al primo
aggiornamento, salvo che dichiari il rigoroso.

## Non è

- **Non è l'istanziazione.** Un'istanza nuova, o un function repo in più dentro un umbrella che
  esiste, li costruisce la skill `kb:setup` (`setup/`).
- **Non è il secondo stadio della cifratura.** Aggiornare non accende la cifratura, e non tocca
  `.gitattributes`, credenziali o chiavi senza la conferma di chi aggiorna.
- **Non è un foglio della deriva.** Il record di quanto un'istanza è indietro è l'output di
  `template-check`, che si rifà; gli unici stati che l'istanza tiene sono `.changelog-seen` e
  l'oggetto del commit di allineamento, che dice da quale kit vengono i file.

## Che cosa c'è qui

- `SKILL.md` / `AGENTS.md` — gli entrypoint della skill `kb:update` (frontmatter Claude
  Code e specchio per gli agenti generici; stesso corpo).
- Gli strumenti che esegue sono quelli di `scripts/`, accanto agli altri: `update-instance`, che
  per un'istanza di org fa la fusione e il passaggio di profilo (col manifest se è nata da
  `setup-instance`, senza se è nata a mano, e `--status` dice quale delle due),
  `template-check`, `refs-audit` e gli altri controlli, e il review gate dove l'istanza ne ha uno.
