# La guida del kit: da dove si comincia

Alcuni riferimenti di questa pagina puntano a materiale del repository di sviluppo del kit
(decisioni di progettazione, registro completo delle modifiche, quaderno di lavorazione): non
viaggiano con questo repository, per una scelta di perimetro dichiarata, non per un rimando
rotto.

A chi serve: a chi ha appena ricevuto questo kit e non sa quale documento prendere in mano per
primo, e a chi ha un'istanza in piedi e cerca il documento che risponde alla domanda che ha in
mano. Questa pagina non contiene regole: è un indice per situazione, e rimanda al file che la
regola la tiene.

**Una convenzione che vale in tutta la guida.** Dove i comandi scrivono `<kit>`, quello è il
percorso di un **clone git di kb-kit**, il repository di distribuzione: quello della sezione
«Canale 2 — clone diretto» del suo README, oppure quello che il plugin del canale 1 tiene già sul disco,
`<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit`, che di solito è alla
versione del plugin installato (non sempre: un `git pull` o
`claude plugin marketplace update kb-kit` portano avanti il clone e lasciano il plugin dov'era, e
come si verifica lo dice `docs/updating.md`, passo 1). Quel clone si aggiorna con
`claude plugin update kb@kb-kit`, non con `git pull`. La copia
che una sessione carica dal plugin invece **non è un clone**, e lanciati da lì due cose cambiano:
gli strumenti di audit rifiutano di partire se il bersaglio è la copia installata, e funzionano lo
stesso **lanciati contro un proprio repository**; `template-check` funziona anche dalla copia
installata, e se non sa che cosa il kit spedisce in `hooks/` esce 3 invece di dare un verdetto
pulito. La sezione «Installazione» di quel README porta il dettaglio.

**E una sui nomi delle skill.** La guida le nomina nella forma intera, `kb:setup`,
`kb:update`, `kb:triage`, `kb:curate`, `kb:ingest`, `kb:access`, `kb:contribute`, `kb:query`: dal plugin di Claude Code compaiono col
prefisso del plugin, e si invocano con quel nome. Coi link per-utente del canale 2, su Claude Code, si
invocano col nome del link, `/kb-setup` e così via.

## Che cosa costruisce questo kit

Il kit istanzia una **LLM-wiki** e un **company brain**, e non è contenuto: è un toolkit, che si
applica a contesti diversi — una kb personale, il brain di una community, il company brain di
un'azienda.

Il risultato è un'organizzazione di repo: un **umbrella** che fa da handbook dell'org, più un
**function repo** per ogni funzione, con **tre strati** dentro ciascuno — gli originali immutabili,
il contenuto curato che un umano scrive, e l'overlay che linka i primi due. Chi vuole il modello
per esteso lo trova in `docs/model.md`; qui bastano quelle tre righe.

## Il percorso in ordine

Sette tappe, ciascuna con il documento che la esegue e con la condizione che dice quando è finita.
La quarta colonna è la parte che conta: un passo senza una condizione osservabile non si sa quando
chiuderlo, e si prosegue lasciandoselo dietro mezzo fatto.

| tappa | cosa si fa | dove sta scritto | come sai che è finita |
|---|---|---|---|
| 1 | capire il modello prima di istanziare | `docs/model.md` | sai dire, di un file qualsiasi, in quale dei tre strati va e chi ci scrive |
| 2 | decidere quanti repo aprire, e istanziarli | `docs/organization.md` per il criterio, poi la skill `kb:setup`, che chiede e costruisce; `templates/org-annex/README.md`, sezioni «Quante case servono, e come si decide» e «Passi di istanziazione», resta la specifica | `python3 <kit>/scripts/template-check .` dalla radice di ogni repo, fino a `0 divergenze` e `0 controlli non eseguiti` |
| 3 | onboardare le persone: due documenti, perché sono due audience | `docs/onboarding-owner.md` per chi detiene le chiavi; per chi arriva, nel profilo rigoroso l'`onboarding.md` che l'istanza materializza, nel semplice la sezione «Onboarding» del `README.md` dell'umbrella; e `docs/encryption.md` per il meccanismo che i due eseguono | l'access matrix dell'umbrella compilata, con la tabella dei key holder che porta un fingerprint per ogni chiave concessa |
| 4 | capire come entra il materiale, e con quale strumento per ogni fase | `docs/flow.md` | sai dire quale delle quattro fasi stai eseguendo e quale gate la chiude |
| 5 | far entrare il primo materiale | `triage/README.md`, poi la skill di triage | dalla radice dell'umbrella, `git check-ignore -q _triage/prova.md` esce 0 (nel rigoroso la forma con il messaggio a schermo sta nel passo 12 dell'`onboarding.md` che l'istanza materializza), e il primo giro chiude con una voce `seed` nel journal del repo di destinazione |
| 6 | derivare le pagine curate da ciò che è entrato | `docs/curation.md`, e la skill `kb:curate` che propone il gesto | `python3 <kit>/scripts/index-audit .` non segnala né `NON IN INDICE` né `VOCE MORTA`, e la cartella delle tue pagine curate compare fra i prefissi dichiarati. Un `VUOTO` residuo sul prefisso `concepts/` che il template spedisce non è un difetto tuo: quella cartella nasce col primo ingest. |
| 7 | costruire il grafo di relazioni tipizzate | `ingestion/README.md`, sezione «Quick start» | il runner chiude con `WIKI-PIPELINE-OK` e stampa quanti archi ha promosso e quanti ne ha scartati ciascun gate; il registry esiste nel percorso che la configurazione dichiara |

**La tappa 1 viene prima della 2, e non è un ordine di comodo.** Quanti repo aprire si decide con
un criterio che dipende dal modello: delle tre condizioni che fanno esaminare un repo nuovo —
proprietario, audience, regime — soltanto l'**audience** obbliga ad aprirlo, perché git concede
il clone per repo (per i soli segreti basta una named key). Chi decide il numero prima di sapere questo partiziona per organigramma, e ogni
repo di troppo è un muro nel grafo.

**Le tappe 5 e 6 hanno un prerequisito che il kit non spedisce compilato.** La skill di triage
legge un manifest per-istanza, `triage.json`, che dice quali repo esistono e che cosa ciascuno
accetta: lo scrive l'istanza (il template dell'umbrella personale ne porta solo lo scheletro), e
senza quel file la skill si ferma e chiede. Lo stesso file serve alla tappa 6:
la skill di cura e `scripts/curate-page` ci leggono lo strato curato di ogni repo, e senza quel
file la skill si ferma e lo strumento esce 2 con `nessun manifest`. Il contratto sta in
`triage/references/manifest.md`, `docs/flow.md` lo colloca nella fase 2, e quando scriverlo lo
dice il passo 3 di `templates/org-annex/README.md`.

**La tappa 7 ha tre innesti che stai per scrivere tu.** Il quick start del motore si esegue con una
configurazione che nomina `linker_cmd` (il comando che legge la direttiva e propone gli archi),
`policy_cmd` (il gate che rilegge la tua fonte di verità) e `scrub_cmd` (il ripulitore delle
etichette). Senza `linker_cmd` il sottocomando `run` si ferma; senza gli altri due il motore
rifiuta di partire finché non dichiari `allow_no_policy` o `allow_no_scrub`, che sono le due uscite
di comodo esplicite. `docs/flow.md`, fase 4, le descrive tutte e cinque, e `docs/ingestion.md`
porta la configurazione per una kb costruita col template: la tappa 7 non è eseguibile copiando il
quick start e basta.

**Due tappe che non stanno in fila perché ricorrono.** Aggiornare un'istanza quando il kit cambia:
`docs/updating.md`, con il giro in sei passi che comincia dall'aggiornamento del kit, col
gesto del canale da cui l'hai, e dal changelog. Portare un branch a
`main`: nel profilo semplice come dice la sezione «Come si porta una modifica a main» del `CLAUDE.md`
del repo, nel rigoroso passando dal review gate, `docs/gate.md`.

## Quale strumento, e quando

Questa tabella è indicizzata **per situazione**, non per strumento, ed è voluto: non è l'inventario
di `scripts/`, quello lo tiene git, e una copia a mano sarebbe sbagliata al primo file aggiunto.
Uno strumento senza una situazione in cui lo si prende in mano non ha una riga qui. La terza colonna
è l'unica che vale: qui non c'è nessuna regola, solo il rimando al file che la tiene, e se una riga
e il file che cita dicono cose diverse ha ragione il file.

| Ti trovi a | Strumento | La verità sta in |
|---|---|---|
| Dover decidere quanti repo aprire, o se una funzione nuova ne merita uno | niente da eseguire | `docs/organization.md` |
| Scegliere dove stanno documenti, immagini ed esportazioni, che in git non entrano | una riga in `.kit-archives` | `docs/organization.md`, «Gli archivi» |
| Avere un file in mano e non sapere in quale repo va | la skill di triage `kb:triage` | `triage/README.md` per partire, `triage/references/manifest.md` per il manifest dell'istanza |
| Avere materiale che cambia e volerne relazioni tipizzate | `ingestion/scripts/wiki-pipeline.py` | `docs/ingestion.md` per configurarla su una kb costruita col template, `ingestion/README.md` per il quick start generico, e `ingestion/references/pipeline-contract.md` per le regole |
| Voler interrogare le relazioni già promosse, o ritirarne una | `ingestion/scripts/wiki-links.py`, sottocomandi `list` e `retire` | il `--help` dello script per i sottocomandi, `ingestion/references/pipeline-contract.md` per la semantica del fold e del retire |
| Voler far partire i giri da soli su un server | `cron`, e lo script del job | `docs/hosting.md` |
| Chiederti se un'istanza è indietro rispetto al kit | `scripts/template-check`; dal plugin di Claude Code lo dice anche un avviso all'avvio di una sessione | `docs/updating.md`, e il changelog di questo repository per il perché |
| Avere aggiornato il kit e dover portare un'istanza che esiste, di org, kb personale o tier da solo, alla versione nuova, e un'istanza di org al profilo semplice o rigoroso | la skill di aggiornamento `kb:update`, che esegue `docs/updating.md`, per un'istanza di org fonde con `scripts/update-instance`, e chiude con `template-check` a zero | `docs/updating.md` per la procedura, `update/README.md` per partire |
| Stare per committare in un'istanza | `scripts/refs-audit` e il privacy guard | `templates/org-annex/README.md` per `refs-audit`, e, nel profilo rigoroso, il passo 8 dell'`onboarding.md` che l'istanza ha materializzato per il guard; nel semplice i controlli girano sul forge, e gli hook li ha solo chi li attiva |
| Stare per mergiare un branch `u/**` o `agent/**` | nel profilo rigoroso `scripts/review-gate`; nel semplice niente da eseguire, i controlli girano sul forge | `docs/gate.md` nel rigoroso; nel semplice la sezione «Come si porta una modifica a main» del `CLAUDE.md` del repo |
| Dover lavorare in un clone senza la chiave di git-crypt, per esempio in una seconda sessione, senza scrivere per sbaglio in chiaro dove il repo cifra | `scripts/install-crypt-clean`, e gli hook del kit | `docs/gate.md`, al capoverso «Due sessioni sullo stesso repository con file cifrati» |
| Avere un clone nuovo di un repo con `main` protetto, nel profilo rigoroso | `scripts/install-main-guard` | `templates/org-annex/umbrella/onboarding.md`, passo 9 (nel semplice `main` lo protegge il forge, dove il piano lo regge, e il guard non si installa) |
| Chiederti cosa di un function repo non è mai entrato nella kb, o quali originali sono fuori posto | `scripts/ingest-audit` | `docs/curation.md`, passo 6, e l'intestazione dello script |
| Avere un originale, in `_raw/` o in un archivio, e dover scrivere la pagina curata che lo cita | la skill di cura `kb:curate`, e `scripts/curate-page` | `docs/curation.md` per il gesto, `curation/README.md` per partire |
| Chiederti se il frontmatter di un repo dice il vero (un `source:` che risolve, una chiave che c'è) | `scripts/frontmatter-audit` | l'intestazione dello script, e il `.frontmatter-rules` del repo audito |
| Chiederti se l'indice di un overlay è indietro rispetto alle sue pagine | `scripts/index-audit` | l'intestazione dello script, e il `.index-rules` del repo audito |
| Chiederti se un documento curato porta un deittico che ha bisogno del momento in cui è stato scritto | `scripts/deixis-audit` | l'intestazione dello script, e il `.deixis-rules` del repo audito |
| Chiederti se i tre file di regole di un repo dichiarano la stessa pagina su tutti gli assi che la riguardano | `scripts/rules-audit` | l'intestazione dello script |
| Chiederti se un file riservato è finito in chiaro in qualche commit, per esempio scritto dal sito o dall'API: sotto un pattern cifrato, col livello nel nome e nessun pattern, o in un'area che il repo dichiara sensibile | `scripts/crypt-audit`, che il workflow dei controlli sul forge lancia su ogni PR e dopo ogni push su `main` (tranne quelli fatti col `GITHUB_TOKEN` di un workflow) | l'intestazione dello script |
| Chiederti se in qualche commit è finita in chiaro una credenziale: un token, una chiave API, una chiave privata, una password dentro un indirizzo | `scripts/secret-audit`, che il workflow dei controlli sul forge lancia su ogni PR e dopo ogni push su `main` (tranne quelli fatti col `GITHUB_TOKEN` di un workflow); a mano vuole il programma betterleaks, nella versione che il workflow nomina | `docs/hosting.md`, «Quali segreti riconosce», e l'intestazione dello script |
| Rendere pubblico un documento che era cifrato | `git mv`, e una riga `kit-declassified` nel `.gitattributes` | `docs/encryption.md`, «Togliere il livello a un file» |
| Chiederti se in un'area che il repo dichiara sensibile c'è un documento senza il livello nel nome, e in tutto il repo se c'è un nome che dice un livello e che niente cifra, un file cifrato con la chiave sbagliata, un testo che era cifrato e sta per entrare in chiaro, un `.gitattributes` cifrato, o un file cifrato, col livello nel nome, che nessuna pagina sembra nominare (un indizio, non una prova) | `scripts/crypt-audit <repo> --index`; tutti tranne gli ultimi due li rifiuta anche il pre-commit, sui file del commit, e quello con la chiave sbagliata solo dove il clone ha la chiave | `docs/encryption.md`, «Dichiarare un'area sensibile» |
| Dover dare a una persona o a un agente i soli file `.confidential.`, provarlo, o toglierlo | la skill `kb:access`, e `scripts/crypt-access` | `access/README.md` per partire, e `docs/encryption.md`, «Dare, provare e togliere la chiave `confidential`» |
| Dover portare a `main` una modifica chiesta nella chat di claude.ai, su un'istanza nel profilo semplice | la skill di contributo `kb:contribute`, che la chat carica dal plugin | `contribute/README.md` per partire, e il `CLAUDE.md` del repo in cui si scrive |
| Avere una domanda a cui la kb dovrebbe rispondere, e volere la risposta con le pagine da cui viene | la skill di lettura `kb:query`, da una sessione nell'umbrella o in un suo repo, o dalla chat | `query/README.md` |
| Dover aprire un function repo in più su un'istanza che esiste | la skill `kb:setup`, e `scripts/setup-instance --add-function` | `templates/org-annex/README.md`, sezione «Un function repo in più, su un'istanza che esiste» |
| Dover costruire da zero i repo di un'organizzazione | la skill di istanziazione `kb:setup`, e `scripts/setup-instance` | `templates/org-annex/README.md` per la specifica, `setup/README.md` per partire |
| Dover costruire da zero una kb personale, la radice e i suoi tier | la skill `kb:setup` con `kind: personal`, e `scripts/setup-instance` | le guide di `templates/personal-umbrella/` e di `templates/personal-tier/` per la specifica, `setup/README.md` per partire |
| Onboardare una persona, o farti onboardare | niente da eseguire | `docs/onboarding-owner.md` per chi detiene le chiavi; per chi arriva, `templates/org-annex/umbrella/onboarding.md` nel rigoroso, la sezione «Onboarding» del `README.md` dell'umbrella nel semplice |
| Dover concedere o togliere a qualcuno l'accesso ai file cifrati | `git-crypt`, `gpg` | `docs/encryption.md` |
| Avere davanti un messaggio di uno strumento del kit, o di Claude Code mentre lo usi, e non sapere che cosa voglia dire | niente da eseguire | `docs/troubleshooting.md`, che dal messaggio porta alla causa e a un rimedio, e dove serve al documento che tiene il contratto dello strumento |
| Chiederti ogni quanto rifare i controlli, e che cosa vuol dire che una pagina è vecchia | niente da eseguire | `docs/maintenance.md` |

**Due nomi che si somigliano e non c'entrano niente.** `scripts/ingest-audit` guarda `index.md` e
il journal di un repo con overlay e dice quali fonti nessuno ha indicizzato; `ingestion/` è il motore
che trasforma materiale già entrato in relazioni tipizzate. Nessuno dei due sa dell'altro, e
`docs/glossary.md` porta le due voci separate.

## I documenti di questa guida, e gli altri che il kit porta

**I dieci documenti di questa guida**, tutti in `docs/`, raggruppati per la domanda a cui
rispondono. Questa pagina è l'indice. Quattro servono a **usare** la kb: `docs/model.md` (i tre
strati, i confini del grafo, che cosa vede una sessione), `docs/flow.md` (le quattro fasi con cui
un file diventa conoscenza), `docs/curation.md` (come si deriva una pagina curata da un originale)
e `docs/glossary.md` (le parole del kit). Cinque servono a **impiantarla e tenerla viva**:
`docs/organization.md` (quanti repo aprire, e con quale criterio), `docs/encryption.md` (la
cifratura dai due lati, da chi concede l'accesso e da chi lo riceve), `docs/ingestion.md` (la
pipeline che costruisce il grafo, configurata su una kb costruita col template),
`docs/hosting.md` (come si ospita un'istanza su un server, perché i giri partano da soli) e
`docs/maintenance.md` (con che ritmo si rifà la manutenzione, e che cosa vuol dire che una pagina
è vecchia).

**Gli altri quattro documenti di `docs/`** sono procedure — si aprono quando il loro momento
arriva e si eseguono con un terminale accanto, che è quello che i dieci qui sopra non sono:
`docs/updating.md` (aggiornare un'istanza), `docs/gate.md` (il review gate), `docs/adoption.md`
(applicare le convenzioni del kit a un albero che esisteva prima) e `docs/onboarding-owner.md`
(onboardare qualcuno, dal lato di chi detiene le chiavi).

**E una tabella di ricerca**, `docs/troubleshooting.md`: si apre con un messaggio in mano, e dal
messaggio porta alla causa, a un rimedio e a che cosa si vede quando ha funzionato.

**I documenti che vivono dentro i componenti, e non in `docs/`**: `setup/README.md` per la
skill di istanziazione; `triage/README.md` e
`triage/references/manifest.md` per la porta d'ingresso; `curation/README.md` e
`curation/references/plan.md` per la skill di cura; `ingestion/README.md` e
`ingestion/references/pipeline-contract.md` per il motore del grafo;
`ingestion/references/integration-openclaw.md` per il cablaggio dentro un host che ha già un agente
residente, in inglese; `ontology/ontology.md` per i tipi di nota, i link fra pagine, le relazioni e i file
riservati;
`templates/org-annex/README.md`, `templates/personal-tier/README.md` e
`templates/personal-umbrella/README.md` per istanziare.

**Quali sono in inglese, e perché.** La cartella `ingestion/` — il motore, il suo contratto, le
note di cablaggio — è scritta in inglese, perché è stata estratta da un repository che lo era già,
e tradurla produrrebbe una copia che diverge dall'originale a ogni correzione. Tutto il resto è in
italiano; gli identificatori (nomi di file, chiavi, flag) sono in inglese ovunque.

## Che cosa questa versione del kit non copre

Una cosa che qualcuno cercherà e non troverà. È un confine dichiarato, non un rimando rotto: dove
la capacità manca, il kit non finge di averla.

1. **Un indice di ricerca**, cioè un servizio che tenga le pagine indicizzate e risponda a un
   programma. A una domanda risponde la skill `kb:query`, che legge i repo e cita le pagine;
   `docs/model.md` dice come nella sua ultima sezione.

## Dove sta il perché

Il perché di queste scelte sta nelle decisioni di progettazione del repository di sviluppo del kit,
che non viaggiano con questo repository. I record che governano questa pagina sono
`adr/0001-architettura-llm-wiki.md` (il modello a tre strati),
`adr/0002-multi-person-distribution.md` (l'organizzazione in umbrella più function repo) e
`adr/0013-distribution-repo.md` (perché questo repository è generato da un altro).
