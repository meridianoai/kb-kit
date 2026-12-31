# kb-<function> — <org>

Function repo **<function>** dell'org <org>: <descrizione dei domini dati>. Controparte
umana del `CLAUDE.md`, che è la direttiva operativa per gli agenti.

## Contenuto

Tre strati, con regole di scrittura diverse: il contenuto curato, l'overlay che lo indicizza,
e l'harness con cui ci si lavora. La colonna «strato» dice quale, perché è quella che decide
chi può scrivere cosa.

| Cartella | Strato | Cosa contiene |
|---|---|---|
| `<domain>/` | curato | <descrizione del dominio dati> |
| `index.md`, `log/`, `log.md` | overlay | catalogo, journal (una voce per file in `log/`; `log.md` tiene le voci di prima) |
| `tools/` | harness | script della funzione (convenzioni in `tools/README.md`) |
| `credentials/` | harness | segreti **statici** dei servizi della funzione (git-crypt) |

L'overlay **linka e non duplica**: punta al contenuto curato invece di ricopiarlo, e tiene
solo aggregati e riferimenti. L'harness sta fuori dal grafo: è strumento, non conoscenza.

Le cartelle `tools/`, `credentials/`, `references/`, `_raw/` e le entity dir nascono on
demand: non esistono a vuoto. Unica eccezione, `tools/README.md`: le convenzioni degli
script viaggiano col repo perché servono a chi scrive il primo script, non dopo.

## Accesso

- Clone: <ruoli> (team <team> dell'organizzazione sul forge); chiave git-crypt: <chi la ha>.
- Ruoli × repo × servizi: `access-matrix.md` nell'umbrella.

## Come si lavora qui

- Branch `u/<github-username>` (nel profilo semplice `u/<username>/<slug>`), mai commit diretti su `main`;
  merge dopo review gate, o nel semplice come dice il `CLAUDE.md` nella sezione «Come si porta una
  modifica a main», che dice anche quando la PR resta aperta a un maintainer o al content owner.
- Gli agenti scrivono `_raw/` e l'overlay; lo strato curato lo scrive l'umano, o nel profilo semplice
  chi non ne è content owner vi aggiunge e il resto lo unisce il content owner.
- I valori rotanti (token OAuth, cookie) non vivono qui: stanno nello store di nodo.
- Regole complete: `CLAUDE.md` e `.claude/rules/` di questo repo.
