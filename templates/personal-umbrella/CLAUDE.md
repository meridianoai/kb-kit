# CLAUDE.md (<kb>, radice della kb personale)

<!-- kit:normativo -->
## Che cos'è questa radice

Questa cartella è la radice di una kb personale: un repo umbrella che fa da handbook della kb, con
dentro i **tier**, un repo per audience clonato come cartella che l'umbrella ignora, e a volte
le istanze di qualche organizzazione, ciascuna col proprio umbrella. Una kb personale ha un solo
scrittore; un tier può avere altri lettori. I tier sono elencati in `triage.json`, chi legge che
cosa in `access-matrix.md`, entrambi in questa radice.

**Questo file lo carica ogni sessione di Claude Code aperta sotto questa radice**, anche in un tier
o in un'organizzazione, perché Claude Code carica il `CLAUDE.md` di ogni cartella che contiene
quella di lavoro. Per questo non porta regole di contenuto (dove va un file, come si nomina, che
cosa si cifra) né dati di nodo o di chiave: arriverebbero anche alle organizzazioni, che hanno
regole loro. Vale anche per un `CLAUDE.local.md` di questa radice e per ogni sua regola di Claude
Code: quelle senza `paths` arrivano all'avvio alle sessioni dei repo sotto, quelle con `paths` al
primo file di quei repo che corrisponde. Le regole di un tier stanno nel `CLAUDE.md` di quel tier;
quelle di un'organizzazione nei suoi repo.

## Da dove si lavora

**Il lavoro su un repo si fa da una sessione aperta in quel repo**, che ne carica le regole. Una
sessione aperta nella radice della kb lavora sui file dell'umbrella (questo file, `triage.json`,
`access-matrix.md`) e sui soli lavori che sanno prima di cominciare quali repo toccano e li
attraversano per costruzione: il triage del materiale in ingresso, che ha lo staging nella radice,
e l'aggiornamento della kb a una versione nuova del kit.

Come ci si arriva dipende da dove si parte e da dove si va:

- **dalla radice della kb a un tier**, `/cd <tier>`, che carica il `CLAUDE.md`, le skill e gli
  hook del tier; oppure una sessione nuova nella sua cartella. Vale per un tier che non registra
  il guard «leggi prima di scrivere», come il template del tier: in uno che lo registra, perché
  ospita repo annidati, la prima scrittura dopo `/cd` viene negata a torto, e allora si apre una
  sessione nella sua cartella;
- **dalla radice della kb a un'organizzazione**, si apre una sessione nella cartella del suo repo:
  i repo di un'organizzazione registrano quel guard;
- **fra due repo** (da un tier a un altro, da un tier a un'organizzazione) si riapre la sessione,
  anche quando `/cd` sembrerebbe bastare: dopo uno spostamento il `CLAUDE.md` e le skill del repo
  di partenza restano in contesto, e le regole di un tier finiscono così in una sessione di
  un'organizzazione, o in quella di un altro tier.

Una sessione già aperta dentro un tier o un'organizzazione è nel posto giusto per quel repo: le
sue regole sono nel `CLAUDE.md` di quel repo, e da questo file prende solo l'indicazione di dove
si fa il lavoro sugli altri.

Vale per Claude Code. Una scrittura fatta da Bash non passa dal controllo «leggi prima di
scrivere» che una sessione aperta nella radice registra, e un altro runtime può caricare le
direttive in un altro modo.
<!-- /kit:normativo -->
