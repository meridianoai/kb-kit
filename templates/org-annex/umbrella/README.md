# <org>/kb-meta

Umbrella del knowledge base di **<org>**: kb markdown-first co-gestito, organizzato
per audience/funzione (un meta repo + function repo separati).

## Repos (org `<github-org>`)

| Repo | Folder | Audience | Contiene | Encryption |
|------|--------|----------|----------|------------|
| `kb-meta` | `<path-umbrella>/` | everyone onboarded | handbook org: struttura, convenzioni, repo map, profilo org, access matrix — zero segreti | plaintext |
| `kb-<function>` | `<path-umbrella>/<function>/` | team <function> | contenuto di funzione + ops stack (tools + credentials + skill + MCP config) | git-crypt (domini + secrets) |

I function repo sono separati di proposito: persone diverse ricevono repo diversi.
Cross-repo link solo a seam espliciti (repo + path).

## Com'è fatto un function repo

Ogni function repo porta **tre strati**, con regole di scrittura diverse. Il `README.md` e il
`CLAUDE.md` di quel repo li descrivono per esteso; la mappa sta qui perché questo è l'unico
repo che chiunque sia onboardato possiede.

| Strato | Cos'è | Chi lo scrive |
|---|---|---|
| Contenuto curato | i domini dati della funzione | chi lo chiede, anche tramite un agente: chi non ne è content owner aggiunge, e ciò che cambia o toglie righe che c'erano lo unisce il content owner del repo |
| Overlay LLM-wiki | `index.md` (catalogo, si legge per primo), `log.md` (journal append-only), pagine entità | anche gli agenti, ed è l'unico strato dove lo fanno da soli |
| Harness | `tools/`, `credentials/`, hook, skill | chi mantiene la funzione |

Due regole che valgono ovunque e che spiegano perché gli strati sono separati. L'overlay
**linka e non duplica**: punta al contenuto curato invece di ricopiarlo, tiene solo aggregati
e riferimenti, e non contiene mai valori di credenziali né dati che vengono da un dominio
cifrato — per gli altri dati personali vale la soglia che ogni function repo dichiara nel
proprio `CLAUDE.md`, perché quale dato sia contenuto di lavoro dipende dall'audience di quel
repo. E l'harness non è
conoscenza: sta fuori dal grafo, perché è lo strumento con cui si lavora il contenuto, non
contenuto esso stesso.

Questo repo, l'umbrella, non ha overlay: è handbook e basta.

## Onboarding
Chi contribuisce chiede a Claude, da Claude Code o dalla chat di claude.ai, e Claude porta la
modifica fino a `main`: come, lo dice la sezione «Come si porta una modifica a main» del
`CLAUDE.md`. Non servono hook da attivare a mano né una firma dei commit. Chi entra fa tre passi:

1. accetta l'invito all'organizzazione `<github-org>` sul forge, con l'account con cui
   lavorerà;
2. se lavora dalla chat, collega il connettore di GitHub in claude.ai, con lo stesso account;
3. se lavora da Claude Code, clona questo repo e i function repo che il suo ruolo riceve,
   ciascuno nella cartella che la tabella «Repos» qui sopra gli assegna, imposta come email
   dei commit quella dell'org per la sola cartella di questi repo (un `includeIf` nel suo
   `~/.gitconfig`), e installa il plugin del kit, che chi possiede l'istanza gli indica.

Che cosa riceve ciascun ruolo, con i servizi e chi tiene le chiavi, lo dice
[`access-matrix.md`](access-matrix.md).

## La guida d'uso del kit

<!-- kit:normativo -->
Questi repo sono materializzati da un kit, e la **guida d'uso di quel kit** — il modello a tre
strati, come un file entra e diventa conoscenza, come si deriva una pagina curata, il glossario
dei termini — non vive qui dentro: vive nella cartella `docs/` del repository da cui il kit si
installa, e comincia da `docs/guide.md`. È uguale per ogni organizzazione, quindi il kit non ne
materializza una copia in questi repo: una copia divergerebbe al primo aggiornamento.

**Se hai installato il plugin di Claude Code** (passo 3 della sezione «Onboarding» qui sopra) ne hai già un
clone, in `~/.claude/plugins/marketplaces/kb-kit`, o sotto la cartella di configurazione di
Claude Code se l'hai spostata. **Se no, chiedilo a chi ti ha onboardato.** Non è una lettura
facoltativa e non è materiale per chi sviluppa il kit: è il documento che risponde a «ho un file
in mano, che cosa ne faccio?», che qui dentro nessun file risponde per intero.
<!-- /kit:normativo -->

## Placement rule
Prima ancora della collocazione: "quel materiale deve entrare?". Un registro il cui valore è
essere corrente — chi abbiamo contattato, a che stadio sta una trattativa — ha già il proprio
proprietario nel sistema che lo tiene, e qui dentro entra al più uno snapshot datato o un
derivato che lo cita. Il criterio per esteso sta in ogni function repo, nella regola `intake`
che il suo `CLAUDE.md` chiede di leggere, sezione "Ingresso di materiale".

Poi: "chi può vederlo?". L'audience sceglie il repo; il tipo di contenuto sceglie la
sottocartella. E che cosa un repo copra e che cosa no lo dichiara la sezione "Perimetro" del suo
`CLAUDE.md`, che è dove un confine contestato si va a citare.

## Operational tooling
Lo stack SaaS dell'org vive nel function repo che lo usa, indicizzato dalla skill
`<org>-<function>-ops` (`<function>/.claude/skills/`). Access matrix in
`access-matrix.md`: compilarla a ogni onboarding, prima di collocare credenziali
condivise.

## Licenza di ciò che viene dal kit

<!-- kit:normativo -->
Questi repo sono materializzati da un kit di template, e i file che ne provengono — gli hook,
gli script di verifica, le skill, i blocchi normativi dentro i documenti — restano soggetti alla
licenza del kit, una Business Source License 1.1 di cui è licenziante Talent Garden Cosenza
S.r.l. L'uso in produzione è concesso alle organizzazioni che aderiscono al programma MeridianoAI,
per la durata dell'adesione, alle condizioni del loro accordo e **per le sole proprie operazioni
interne**: non consente né di offrire a terzi prodotti o servizi costruiti col kit, né di offrire
prodotti o servizi che gli facciano concorrenza.

**Il contenuto che questa organizzazione produce è suo e non è coperto da quella licenza**: le
pagine, i documenti, i registri e i dati che vivono in questi repo appartengono
all'organizzazione, che ne dispone liberamente **anche dopo la fine dell'adesione**. Quello che
si ferma con l'adesione è il diritto di usare in produzione gli strumenti che il kit spedisce,
non il diritto al proprio materiale: le copie che restano sui vostri computer continuano a
esistere, e da quel momento valgono le sole condizioni base della licenza.
<!-- /kit:normativo -->
