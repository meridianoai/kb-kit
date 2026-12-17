# setup — istanziare un'organizzazione, o una kb personale, sul kit

Come nasce un'istanza: un umbrella e i suoi function repo, o, per una kb personale, la radice e i
suoi tier (`kind: personal`), costruiti in locale da un manifest
che una persona ha letto e confermato, nel profilo d'uso semplice (il default) o rigoroso, i primi commit nell'ordine
giusto, i sei strumenti del kit nello stato atteso al primo giro, e il forge toccato solo
dopo, un comando alla volta. Conversazionale nella parte che una persona deve decidere (quanti
repo, con quali nomi, con quale perimetro) e deterministica in tutto il resto, che fa lo
strumento `scripts/setup-instance`.

La procedura a mano che questa skill esegue sta in `templates/org-annex/README.md`, la guida
di istanziazione (per una kb personale, le guide di `templates/personal-umbrella/` e di
`templates/personal-tier/`), che resta la specifica: questa skill la esegue e non la sostituisce, e il
passo 0 della guida dell'org dice di invocare questa.

## Non è

- **Non è la procedura di aggiornamento.** Un'istanza che esiste già la porta al kit nuovo la
  skill di aggiornamento, `kb:update` (`update/`), che confronta col template con
  `scripts/template-check` e legge il changelog del kit. Questa
  skill costruisce da zero: un'istanza in una cartella vuota, o un function repo in più dentro un
  umbrella che esiste (`--add-function`), senza toccare l'umbrella.
- **Non è il secondo stadio della cifratura.** Un'istanza nasce con i pattern dichiarati e la
  cifratura spenta, per decisione: accenderla è un gesto a sé, e la variante a overlay cifrato
  si adotta allora, non alla nascita.
- **Non è la skill di triage.** Quella fa entrare il materiale in un'istanza che esiste;
  questa fa esistere l'istanza.

## Che cosa c'è qui

- `SKILL.md` / `AGENTS.md` — gli entrypoint della skill `kb:setup` (frontmatter Claude
  Code e specchio per gli agenti generici; stesso corpo).
- Lo strumento sta in `scripts/setup-instance`, accanto agli altri, e il suo manifest è
  documentato nella sua intestazione.
