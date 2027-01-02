---
name: setup
description: >-
  Istanzia un'organizzazione su questo kit, un umbrella e i suoi function repo, o una kb
  personale, la radice e i suoi tier: costruiti in locale da un manifest che una persona ha letto
  e confermato, nel profilo d'uso semplice (il default) o rigoroso, i
  primi commit nell'ordine giusto, i sei strumenti del kit nello stato atteso al primo giro,
  e il forge, dove serve, toccato solo dopo, un comando alla volta. È una delle otto skill del kit e la prima in
  ordine d'uso: le altre sette presuppongono un'istanza che esiste già, e nel momento in cui si
  istanzia l'unica cosa installata è questa. Non decide la partizione (la chiede), non accende
  la cifratura (è il secondo stadio), non invoca mai il forge da dentro uno script.
when_to_use: Quando un'organizzazione nuova deve avere i suoi repo costruiti su questo kit; quando qualcuno dice «crea i repo per questa azienda», «per questa community» o «crea la mia kb personale»; quando si vuole una prova a secco dell'istanziazione prima di farla sul serio. Anche quando un'istanza che esiste apre un function repo in più. NON per aggiornare un'istanza che esiste già (quella è la skill di aggiornamento, `kb:update`, che esegue la procedura con template-check e il changelog), NON per accendere la cifratura su un repo (secondo stadio), NON per far entrare materiale (quella è la skill di triage).
---

# kb:setup

Istanziare è una procedura in nove passi, da 0 a 8, che una persona esegue leggendo la guida
`templates/org-annex/README.md`. Questa skill la esegue al posto suo nella parte che una
persona sbaglia e uno script no, e si ferma nella parte in cui serve una persona. Il confine
fra le due è misurato su un'istanziazione reale: la partizione dei repo derivata dai soli
documenti disponibili era di tre repo, dopo il confronto con chi conosce l'organizzazione
sono diventati sette, e quattro dei sette nascevano da informazioni dette a voce. **La fase
delle domande non si automatizza**, ed è la ragione per cui questa skill esiste accanto allo
strumento invece di essere lo strumento.

Una **kb personale** (un solo scrittore, partizionata per audience in tier) si costruisce con lo
stesso strumento e un valore della chiave `kind`, con due guide diverse: la sezione «Una kb
personale», in fondo, dice che cosa cambia nei passi.

Le regole di merito stanno nella guida, che resta la specifica: quante case servono e come si
decide, le due specie di segnaposto, i tre file di regole, la cifratura a due stadi. Quello che
segue non le ricopia: dice in che ordine si eseguono, che cosa si chiede, e che cosa si legge.

## Da dove gira

**Da una sessione aperta nella cartella che conterrà l'umbrella, o nel suo genitore.** Non
esiste ancora nessun repo, quindi non c'è nessun `CLAUDE.md` di istanza da cui partire: è
l'unica fase in cui questo è inevitabile. Alla fine la sessione cambia cartella (passo 6), e
da lì in poi vale la regola che le istanze spediscono: il lavoro su un repo si fa da una
sessione aperta in quel repo.

### Come trova il kit, cioè lo strumento

Lo strumento si risolve dal path **reale** della directory di questa skill:

```
<realpath della directory di questa skill>/../scripts/setup-instance
```

Vale per tutti e due i canali di installazione, perché in tutti e due la directory della skill
è raggiunta attraverso un symlink che punta dentro l'albero del kit:

```
<copia installata come plugin>/skills/setup  ->  ../setup
~/.claude/skills/kb-setup                    ->  <clone del kit>/setup
```

**Lo strumento vuole un clone git del kit**: chiede a git quali file il template spedisce, e
la copia che una sessione carica dal plugin è una cache estratta, non un clone, quindi lanciato da
lì esce `NON HO GUARDATO` (uscita 3). Un clone c'è già sul disco di chi ha il plugin: è quello
della marketplace, `<cartella di configurazione di Claude Code>/plugins/marketplaces/kb-kit` (di
solito `~/.claude/plugins/marketplaces/kb-kit`), e si passa con `--kit`. Se nemmeno quello c'è,
fermati e chiedi il percorso di un clone del kit. È il solo caso in cui questa skill ha bisogno di
qualcosa oltre al plugin.

## Passo 0 — il forge, prima di ogni altra cosa

Lo slug dell'organizzazione può essere già di qualcun altro, ed è successo. Si interroga
**prima** di scegliere nomi e di scrivere un solo file:

```sh
gh api users/<slug> --jq '"\(.login) \(.type)"'
```

Risponde `404` se lo slug è libero; altrimenti dice chi lo ha (`Organization` o `User`) e la
grafia esatta. **Non `gh api orgs/<slug>`**, che risponde `404` anche su uno slug occupato da
un utente, perché lo spazio dei nomi è uno solo (misurato). Da qui in poi tieni **due
valori**, anche quando coincidono: lo slug (`org`, usato per cartelle e skill) e il
nome sul forge (`github_org`, usato nelle URL di clone, nei comandi e nei titoli `…/kb-…`, che
sono nomi di repo). Se l'organizzazione sul
forge esiste già ed è della persona che istanzia, il nome è quello e si prende com'è.

## Passo 1 — le domande, con risposte candidate e una raccomandata

Il criterio è nella guida, sezione «Quante case servono, e come si decide», e non si
ricopia: **l'audience è l'unica delle tre condizioni che obbliga ad aprire un repo**,
proprietario e regime li regge anche una cartella, e il volume non conta. Si parte da ciò
che la persona ha dato (documenti, una trascrizione, una descrizione a voce), se ne deriva
una proposta, e si **chiede**, perché la proposta derivata dai soli documenti sarà sbagliata
per difetto: le informazioni che spostano la partizione stanno nella testa di chi conosce
l'organizzazione, non nei file.

Ogni domanda porta risposte candidate e una raccomandata, mai una domanda aperta. Le domande
che pagano, misurate:

- **c'è qualcuno dello staff che deve vedere una parte del lavoro e non il resto?** È la
  domanda che fa nascere un repo (audience diversa). Raccomandata: no, finché non emerge un
  gruppo con accesso asimmetrico;
- **chi prepara le offerte o le gare vede l'amministrazione?** Se no, è un repo a parte;
- **c'è un materiale esterno con una sua audience** (un fornitore, un programma con un
  partner) che non deve entrare altrove? Se sì, è un repo a parte;
- **due attività che sembrano una sono di natura diversa**, con persone diverse? Se sì, due
  repo; se le persone sono le stesse, una cartella.

**Non chiedere ciò che si può misurare**: se uno slug è libero lo dice il forge, se una label
esiste lo dice `gh label list`, se un primo commit è stato fatto lo dice `git log`.

**I nomi delle funzioni si provano contro due vocabolari**, quello del mestiere e quello del
dominio dell'istanza, e il secondo può bocciare il candidato migliore del primo: la guida
porta il caso misurato e la forma in cui si scrive la provenienza. Un nome che nel dominio
dell'organizzazione significa già un'altra cosa (`ops` dove «operations» vuol dire cloud,
`bid` dove in edilizia è l'offerta in gara) non si adotta, e lo si dice.

**La prosa di perimetro la leggono le persone.** Per ogni function repo il manifest porta la
descrizione dei domini dati, il «Copre» e il «Non copre», con il repo che tiene ciascuna
cosa esclusa: sono affermazioni per conto del repo, e il reviewer del gate le giudicherà.
Proponile, e falle leggere prima di scriverle nel manifest.

**Chiedi dove stanno gli originali**, per un'org e per una kb personale, ed è una domanda che non si
indovina: in git entra testo, e documenti, immagini, registrazioni ed esportazioni stanno in un archivio.
Ne serve almeno uno, e possono essere più di uno. Raccomandata: il servizio di file che
l'organizzazione usa già, in uno spazio che appartiene a lei e non a una persona. Che cosa guardare, con due
esempi, sta in `docs/organization.md` del kit, «Gli archivi». Di ciascuno scrivi in `archives` il nome, il
servizio e il posto (`location`) e che cosa ci va (`covers`). Chi consulta un repo deve poter aprire i suoi
archivi: se un repo ha un'audience più stretta, chiedi se il suo è un altro, e in quel caso lo dichiara la sua
voce. Se la persona non lo sa ancora, ci si ferma qui: un archivio scritto per andare avanti manda gli
originali in un posto che nessuno ha scelto.

**Chiedi per ogni function repo chi ne possiede il contenuto**, cioè chi decide che cosa è vero
lì, e scrivilo in `content_owner`: un nome di persona, non un ruolo. Può essere l'owner
dell'istanza o un'altra persona, e lo dice chi risponde: la chiave è obbligatoria e non ha un
default, perché un default scriverebbe nel repo una dichiarazione che nessuno ha fatto.

## Passo 2 — il manifest, letto e confermato

Le risposte diventano un file JSON, e il file è l'unico modo in cui lo strumento riceve una
decisione: nessun argomento di riga di comando porta una scelta di merito. Lo schema, chiave
per chiave, sta nell'intestazione di `scripts/setup-instance` e non si ricopia qui; le chiavi
obbligatorie sono lo slug, il nome in prosa, il nome sul forge, il percorso dell'umbrella,
chi possiede l'istanza, gli archivi, e una voce per funzione con nome, descrizione, Copre, Non copre,
audience e content owner; nel profilo rigoroso anche il nodo primario. **Una chiave sconosciuta
viene rifiutata**, così un refuso non sparisce in silenzio.

Due chiavi che sembrano una: `tier` è il regime del privacy guard al commit (`.kit-tier`,
default `private`), `visibility` è la visibilità dei repo sul forge nei comandi che lo
strumento stampa (default `private`). Chi vuole i rilevatori di dati personali accesi sceglie
`tier: public` senza rendere pubblici i repo.

Il profilo d'uso (ADR 0018) lo sceglie la chiave opzionale `kit_profile`, `simple` (il default) o
`strict`: finisce in `.kit-profile` di ogni repo e decide quale dei due `CLAUDE.md` del template si
porta, il corto del semplice o il completo del rigoroso. Non è `profile`, che sono le righe del
profilo dell'org. Chiedila solo se la persona dice di volere il rigoroso: il default è il semplice.
**Nel semplice non chiedere nodi né firma**: `primary_node`, `mirror_nodes` e `commit_signature`
stanno solo nel `CLAUDE.md` del rigoroso, e con il semplice lo strumento li rifiuta, perché nessun
file li scriverebbe. Nel rigoroso `primary_node` è obbligatorio.

Quattro chiavi opzionali, per il forge, e si chiedono solo se servono:

- **`maintainers`**, nel solo semplice, i nomi sul forge (`@persona` o `@org/team`) di chi unisce
  la classe protetta. Lo strumento scrive `.github/CODEOWNERS` in ogni repo, ed è ciò che col ruleset fa chiedere la
  loro review su `.github/`, `.git-crypt/`, `hooks/`, i `CLAUDE.md` e le `.claude/` di ogni cartella, e gli altri file che il `CLAUDE.md`
  elenca. Provato con un code owner solo: la review ferma chi non è fra quei nomi, e una PR aperta da
  lui si è unita senza review, quindi un nome basta perché le PR degli altri chiedano la sua; con più
  nomi non è provato se la PR di un maintainer chieda la review di un altro, e dove non la chiede la
  ferma solo la regola del `CLAUDE.md`. Senza, il ruleset del passo 4 non protegge `.github/`, e una PR può registrare un controllo
  col nome di quello richiesto;
- **`kb_kit_repo`**, **`kb_kit_ref`** e **`kb_kit_private`**, solo per chi non prende il kit dal
  repository di distribuzione, che è pubblico e non chiede niente: il repository del kit,
  nella forma proprietario/nome, la versione da fissare, e `true` se quel repository è privato. Sono le variabili
  `KB_KIT_REPO` e `KB_KIT_REF` e il segreto `KB_KIT_TOKEN` del workflow dei controlli sul forge, e il
  comando del segreto esce solo con `kb_kit_private`. Chi usa il repository di distribuzione non le
  scrive, e non gli si chiede nessun accesso.

Scritto il manifest, **mostra il piano** e fallo confermare:

```sh
python3 <kit>/scripts/setup-instance manifest.json <cartella dell'umbrella>
```

Senza `--apply` non scrive niente: stampa quali repo, con quali valori, quanti file, e in coda
la lista di ciò che resterà a una persona, comandi del forge compresi. È quella lista che la
persona legge prima di dire sì.

**Che cosa il manifest non può chiedere, e perché.** La variante a overlay cifrato
(`encrypted_overlay`) non è una scelta del primo stadio: dichiara cifrati `index.md` e il
journal (`log.md`, le voci di `log/`), e il pre-commit del kit rifiuta di committarli in chiaro su un repo che non ha
acceso la cifratura, cioè rifiuta il primo commit (misurato). Un repo il cui overlay è esso
stesso sensibile la adotta al secondo stadio, insieme a `git-crypt init`. Se la persona la
chiede adesso, dillo così e procedi senza.

## Passo 3 — la costruzione, e come si legge l'esito

```sh
python3 <kit>/scripts/setup-instance manifest.json <cartella dell'umbrella> --apply
```

Costruisce l'umbrella e un function repo per voce, ciascuno `git init` sul branch principale
con i sei hook del kit in `hooks/`, due commit (prima `.kit-tier` da solo, poi il resto: è
l'ordine che la guida prescrive; nel resto c'è `.kit-profile` col profilo d'uso che il manifest
sceglie con `kit_profile`, `simple` se non lo dice), e poi esegue i sei strumenti su ogni repo e li
confronta con lo stato che un repo appena nato **deve** avere. **Nel rigoroso** gli hook si
attivano (`core.hooksPath hooks`) prima del primo commit, così i controlli governano già il
secondo, e su `main` si installa il guard. **Nel semplice** no: gli hook restano nel repo per chi
li attiva, i controlli girano sul forge, e a `main` si arriva da una PR.

| strumento | umbrella | function repo |
|---|---|---|
| `template-check` | 0 divergenze, 0 controlli non eseguiti | idem |
| `refs-audit` | 0 errori, 0 avvisi, 0 voci inutili | idem |
| `frontmatter-audit` | 0 rilievi, 1 file in perimetro (la `SKILL.md`); nel profilo semplice 0 file e 1 regola inutile, la riga del kit `**/SKILL.md`, perché l'umbrella del semplice non ha skill | 0 rilievi, 2 file (`index.md` e la `SKILL.md`) |
| `index-audit` | 3: non ha overlay, quindi non ha `.index-rules` | `VUOTO`, uscita 0 |
| `deixis-audit` | 0 rilievi sui due documenti curati | 3, «non dichiara nessuna voce» |
| `rules-audit` | 0 rilievi, con l'asse `.index-rules` dichiarato assente | 0 rilievi |

Il 3 di `deixis-audit` su un function repo **è lo stato dichiarato**, non un difetto: una
pagina curata alla nascita non c'è, e la prima area si dichiara dopo la passata
sull'esistente. Le cifre «non leggibili» si pretendono a zero come le altre, e `link rotti`
non deve comparire. Il perimetro di `frontmatter-audit` si pretende **esatto** e non solo non
vuoto, perché se una riga attiva del template sparisse lo strumento continuerebbe a uscire 0
e a cambiare sarebbe il perimetro, che nessun exit code distingue da un repo pulito.

Lo strumento **si ferma e stampa** in quattro condizioni, e in nessuna decide: un segnaposto
di prima specie sopravvissuto (niente scritto), una riga di prosa prodotta dalla sostituzione
ancora oltre misura dopo la ricomposizione del suo paragrafo (niente scritto), un commit
rifiutato (l'albero resta sul disco con l'uscita del hook: si riparte cancellando la
destinazione, dopo aver tolto la causa), uno strumento che risponde diversamente dalla tabella
(l'albero resta committato, la divergenza è stampata con lo stato atteso accanto, e i comandi
per il forge non escono). Si ferma anche per un guasto suo (una riga del template che non trova
più, perché il template è cambiato sotto di lui; git, o nel rigoroso il guard su `main`, che falliscono), con
la stessa uscita 1 e lo stato scritto accanto. In tutti i casi riporta l'uscita così com'è, e
non aggirarla. I valori del manifest hanno vincoli di forma, e lo strumento li rifiuta con il
perché: niente `|` (atterra in tabelle), niente ` #` né `: ` nel nome dell'organizzazione e
delle funzioni (atterrano nel frontmatter YAML delle skill), niente segnaposto `<...>`, e i
nomi `meta` e `hooks` sono riservati.

**Un rifiuto che nomina il licenziante del kit non è un errore di chi istanzia.** Il blocco
di licenza dell'umbrella lo nomina, come i documenti di licenza devono, e un controllo di
riservatezza sul nodo può tenerlo fra i propri termini: lo strumento lo riconosce e lo dice.
Se il controllo nasconde la riga bloccata, lo strumento non può leggerla e dice solo che la
causa può essere quella: chiedi al controllo di mostrarla prima di concludere. Il rimedio è
dichiarare quel termine nell'allowlist del controllo, non spegnerlo né togliere il nome dal
testo.

## Passo 4 — il forge, un comando alla volta, dopo una conferma esplicita

Lo strumento non invoca mai `gh`: **un comando lanciato da dentro uno script passa sotto i
controlli che chi esegue ha sul proprio canale** (misurato: un hook locale che scansiona
prima di inviare non vede un comando lanciato da uno script, e un ciclo `for` con una
variabile dentro `-R` non passa quel hook). Quindi i comandi li stampa in coda, uno per riga,
e li esegui tu, **uno alla volta e solo dopo che la persona ha riletto l'albero e ha detto
sì**: da qui in poi le cose sono irreversibili.

Che cosa stampa dipende dal profilo, e l'ordine per ogni repo è quello in cui la stampa.

**Nel semplice**: `gh repo create` (crea il remoto e imposta `origin`); solo se il manifest porta
`kb_kit_repo` o `kb_kit_ref`, le variabili dei controlli sul forge, e il segreto `KB_KIT_TOKEN`
solo con `kb_kit_private`, perché il workflow `.github/workflows/kit-checks.yml` parte già alla
prima spinta (`gh secret set` chiede il token e non lo stampa); la prima spinta di `main`, `git -C
<repo> push -u origin main`, senza bypass, perché nel semplice su `main` non c'è guard; e `gh repo
edit --delete-branch-on-merge`, perché i branch `u/<username>/<slug>` li cancella il forge al merge:
dalla chat un branch non si cancella. Poi le quattro label di stato su ogni repo e la verifica
filtrata sui quattro nomi, che deve stampare `4` per ogni repo. Poi, **con GitHub Team o con repo
pubblici**, il ruleset su `main` di ogni repo: PR obbligatoria, «kit: controlli» verde, review dei
code owner, niente cancellazione né force-push. Il kit l'ha provato su un repo pubblico: il forge
accetta il corpo, una PR fuori dalla classe protetta si unisce col solo «kit: controlli» verde, una
PR sulla classe aperta da chi non è code owner resta ferma anche per un admin; su GitHub Team con repo
privati non è provato. Su un repo pubblico la coda stampa anche, prima della spinta, la policy degli
eventi di Actions: dal 2 dicembre 2026 GitHub blocca per default `pull_request_target`, l'evento con
cui il workflow gira sulle PR, e senza la policy nessuna PR riceve i controlli. Il piano dell'org lo misuri prima, `gh api
orgs/<github_org> --jq .plan.name`: sul piano gratuito con repo privati il forge risponde `403`, e
allora lo dici e non lo aggiri. I controlli restano consultivi: segnalano e non fermano il merge.
Senza `maintainers` nel manifest la coda lo dice, perché senza `CODEOWNERS` il ruleset non
protegge `.github/`.

**Nel rigoroso**: `gh repo create`; le stesse variabili, se il manifest le porta; e subito dopo la
prima spinta di `main`, `REVIEW_GATE_OK=1 git -C <repo> push -u origin main`. Il bypass dichiarato
non è un'eccezione da evitare: lo strumento ha già installato su ogni repo il guard che rifiuta
`main`, anche su un remoto dove non esiste ancora, e senza bypass la spinta esce con `blocked: push
senza review-gate su refs/heads/main.` Per questo la creazione non porta `--push`. Le spinte
successive di `main` passano dal review gate, salvo i bypass che il kit dichiara caso per caso. Su
un repo pubblico esce anche qui la policy degli eventi di Actions, perché il workflow dei controlli è
lo stesso nei due profili. Poi le quattro label e la loro verifica. La protezione di `main` sul forge si tenta e può essere
rifiutata: su un'organizzazione sul piano gratuito con repo privati il forge risponde `403`, e
allora vale il solo guard per-clone che lo strumento ha già installato. Si dice, non si aggira.

In tutti e due, da te e non dalla coda, `git -C <repo> remote -v` su ciascuno e un `gh repo view`,
che confermano remoto e visibilità. Per una prova a secco, al posto di `gh repo create` un
repository nudo per repo, nella forma del passo 1 della guida di istanziazione, e i comandi `gh` non
si eseguono.

## Passo 5 — ciò che resta a una persona, detto per intero

Lo strumento lo stampa in coda, e tu lo ripeti alla persona con i nomi dei suoi repo:

- **l'access matrix per persone**, a ogni onboarding: il manifest ha scritto i ruoli, le
  righe con nome e cognome le scrive chi onboarda;
- **la cifratura non è accesa**, per decisione: si accende repo per repo quando esiste
  qualcosa da proteggere (passo 4 della guida, secondo stadio), e fino ad allora un file che un
  pattern prende non si scrive. Sui cloni con gli hook attivati il pre-commit lo rifiuta; nel
  semplice, dove non lo sono, lo segnala dopo il controllo sul forge. Non è un passo di questa skill;
- **`triage.json`**, se l'istanza farà triage o curerà le pagine con la skill di cura: serve a
  tutte e due, e senza di lui la skill di cura e `scripts/curate-page` si fermano, e `refs-audit` dice in
  una `NOTA` che non sa quali siano gli altri repo. Non si crea alla
  nascita, perché dichiara lo strato curato e alla nascita non ce n'è: lo scrive l'owner prima
  del primo giro di triage o di cura, nella radice dell'umbrella. Come lo dice la guida di
  istanziazione, `templates/org-annex/README.md` al passo 3, che dà lo stesso momento, e forma e
  chiavi stanno in `triage/references/manifest.md`. Nel rigoroso il passo «Il materiale in
  ingresso» dell'`onboarding.md` manda chi si onboarda a **chiedere** all'owner se l'istanza fa
  triage e dove sta il manifest: non è un posto da cui l'owner possa imparare a scriverlo. Nel
  semplice quel passo non c'è, e se l'istanza fa triage lo dici tu a chi entra;
- **le tabelle delle chiavi e dei servizi dell'access matrix**, prima della prima credenziale:
  le domande per servizio stanno al passo 6 della guida e non si ricopiano qui;
- **la configurazione MCP** non si versiona finché il repo non cifra;
- **l'onboarding delle persone**: nel rigoroso due documenti per due audience (passo 8 della
  guida); nel semplice i tre passi della sezione «Onboarding» del `README.md` dell'umbrella, che
  dice anche come riceve materiale cifrato chi deve riceverlo e a che cosa servono le quattro
  label, e per chi detiene le chiavi il passo 8;
- **l'aggiornamento automatico del catalogo `kb-kit`**, per chi ha il plugin di Claude Code: nasce spento, e lo si accende
  una volta per macchina, in una sessione, da `/plugin`, scheda Marketplaces, `kb-kit`, «Enable auto-update». Senza, il kit installato resta quello di
  oggi finché non lo si aggiorna a mano, e l'avviso «questa kb è indietro», che il plugin dà all'avvio, confronta la kb con quello;
- **nel semplice, la chat di claude.ai**, se la si usa. La configura l'Owner dell'org claude.ai per tutta
  l'org, o chi usa l'account se è individuale (Pro o Max), e lo strumento ne stampa in coda una sintesi. In
  sintesi: il plugin `kb` (per l'org «Required», da un catalogo in un repository **privato** dell'org che rimanda a `meridianoai/kb-kit`, perché «Sync from GitHub» non ne accetta uno pubblico; per un account individuale dalla marketplace `meridianoai/kb-kit`,
  senza nessuno che lo imponga); il connettore di GitHub dal plugin `github` del catalogo
  `anthropics/claude-plugins-official`, con i passi e le voci dell'interfaccia che dipendono dal ramo (org Team o Enterprise, o account
  individuale; su un account individuale l'elenco mostra tre voci «github» ed è giusto, in un'org le voci sono altre); la GitHub App
  `claude-github-mcp-connector` installata da un owner dell'org GitHub sui repo della kb (il Connect autorizza e non
  installa); la GitHub App `claude`, della sandbox, installata anch'essa (il gate a due modelli non gira lì); i permessi del connettore, che nell'org sono solo limiti dell'Owner («No restriction», «Restrict to always ask», «Restrict to blocked») con la scelta fra «Always allow» e «Needs approval» di ogni membro, e che su un account individuale sono la scheda Tools per sezione; valgono solo per il connettore e non per la sandbox, dove i confini sono la selezione dei repo, il ruolo dell'utente collegato, il forge e la skill, e la app ha `workflows` in scrittura; nell'org, il passo di ogni membro, che collega il
  proprio account al connettore, e lo ripete se l'Owner lo ricrea; il
  permesso di scrittura sul forge ai soli repo dove si scrive, e su un account condiviso chi scrive è sempre
  l'account collegato. **Il testo per esteso, e che fare se qualcosa non va, stanno nella sezione «La chat di
  claude.ai» di `templates/org-annex/README.md`, e non si ricopiano qui.**

## Passo 6 — la sessione cambia cartella

Da qui in poi il lavoro su questi repo si fa da una sessione aperta nell'umbrella appena
costruito, come le regole spedite prescrivono, o nel semplice anche dalla chat, come dice il
`CLAUDE.md` di ogni repo. Dillo, e chiudi: il prossimo gesto (il primo
materiale, con la skill di triage; o l'onboarding) parte da là, non da qui.

## Un function repo in più, su un'istanza che esiste

Il passo 0 non serve, e il passo 1 si riduce alle domande su quella funzione: prima di tutto se
serve un repo, con il criterio della guida, e solo l'audience obbliga. Il manifest ha la forma di
sempre, con **una** voce in `functions` e i valori dell'istanza; `roles`, `profile`, `kind` e `kit_profile` si
rifiutano, perché descrivono l'umbrella. La sessione gira dall'umbrella. Il repo nuovo prende il
profilo d'uso che l'umbrella dichiara in `.kit-profile`, e il piano lo dice. Gli hook attivati e il
guard su `main` li prende come l'umbrella sul clone da cui lanci, ciascuno per conto suo, così nasce
come i fratelli anche in un'istanza semplice costruita prima che l'istanziazione smettesse di
attivarli; la cancellazione del branch al merge e il ruleset escono solo se l'umbrella dichiara il
semplice; e se il manifest
non porta `maintainers`, il `.github/CODEOWNERS` che l'umbrella versiona, ricopiato com'è. Nel semplice, anche
quando il manifest porta `maintainers`, la coda dice se il `CODEOWNERS` dell'umbrella manca o non finisce col
blocco della classe protetta, e lo stampa, coi nomi da scrivere, da aggiungere in coda.

```sh
python3 <kit>/scripts/setup-instance manifest.json <umbrella> --add-function
python3 <kit>/scripts/setup-instance manifest.json <umbrella> --add-function --apply
```

Lo stato atteso è quello della colonna «function repo» della tabella al passo 3. **Lo strumento
non tocca l'umbrella né i repo accanto**: la coda dice che cosa manca lì, e quelle righe vanno su un
branch dell'umbrella, con il suo gate. Finché la riga del `.gitignore` non è committata l'umbrella
resta sporco, e il suo gate non parte. Poi il forge, un comando alla volta, come al passo 4: le label
escono senza `-f`, che sovrascriverebbe le glosse di quelle che esistono già.

## Una kb personale

Con **`kind: personal`** nel manifest lo strumento costruisce una kb personale invece di un'org:
la radice dal template `templates/personal-umbrella/` e un tier da `templates/personal-tier/`
per ogni voce di `repos`, nell'ordine e coi file che le due guide di istanziazione di quei
template elencano. Le guide restano la specifica, come quella dell'org per un'org. Il nome del
valore è quello che il kit dà già a questo caso, «kb personale», e ai due template; il mestiere
fa la stessa distinzione fra un account o uno spazio personale e uno di un'organizzazione (gli
account di GitHub, gli spazi di Confluence). Non `consumer`, che nel kit è il ruolo di chi legge
senza clone; e i tier stanno in `repos`, il nome che `triage.json` dà agli stessi tier, non in
`tiers`, che un refuso confonderebbe con `tier`, il regime del privacy guard.

Che cosa cambia nei passi:

- **passo 0**: il forge non è obbligatorio, e lo strumento non stampa comandi del forge: non c'è
  uno slug da verificare;
- **passo 1**: le domande sono sui tier, e decide la stessa condizione, l'audience. Per ogni tier:
  chi lo legge (`audience`, che completa «lo legge …»), che cosa ci va (`covers`, «ci va …»), i
  segni da cui si riconosce un suo materiale (`signs`, facoltativo: senza, l'access matrix dice «da
  compilare»), se ha un overlay LLM-wiki (`overlay`, `true` o `false`: con l'overlay il tier nasce
  con `index.md`), e i suoi archivi, se non sono quelli di tutta la kb (`archives`), e il prefisso del branch su cui triage e cura lavorano (`branch`, che finisce con
  `/`, per esempio `u/`; facoltativo: senza, lo chiedono a ogni giro). Chi scrive è uno
  solo: niente content owner, ruoli né profilo della società, e un tier in cui scrivono più persone
  è un function repo di un'org;
- **passo 2**: le chiavi sono `kind`, `kb_name` (il nome della kb, nei titoli), `primary_node`, `archives` e
  `repos`, più `date`, `tier`, `orgs_dir` (la cartella sotto la radice che contiene le istanze di
  organizzazioni, ignorata dalla radice; senza, la riga del `.gitignore` si toglie) e `voice` (il
  rimando alla voce di scrittura in `writing/voices.md`), facoltative. Le chiavi di un'org si
  rifiutano dicendo perché non si applicano, e lo schema intero sta nell'intestazione dello
  strumento;
- **passo 3**: gli hook del kit attivi e versionati in ogni repo, anche nei tier; nessun guard su `main` e nessun review gate, perché scrive una persona sola. Su
  una kb personale `template-check` gli hook li confronta come per un'org, salvo che un repo senza
  la cartella `hooks/` non lo segnala: quella che lo strumento crea non va tolta. Lo stato
  atteso:

  | strumento | radice | tier |
  |---|---|---|
  | `template-check` | 0 divergenze, 0 controlli non eseguiti (`--template personal-umbrella`) | idem (`--template personal-tier`) |
  | `refs-audit` | 0 errori, 0 avvisi, 0 voci inutili | idem |
  | `frontmatter-audit`, `index-audit`, `deixis-audit`, `rules-audit` | 3, «NON HO GUARDATO: nessun» file di regole | idem |

  Il 3 dei quattro controlli è lo stato dichiarato: i template personali non spediscono file di
  regole, e la skill di cura li scrive quando promuove la prima pagina curata. Un tier con
  l'overlay nasce con `index.md` e `log.md`, uno senza con il solo `log.md`, che `triage.json`
  dichiara come journal di ogni tier;
- **passi 4 e 5**: niente comandi del forge. La coda dice come aggiungere un remoto a un repo, se
  la persona lo vuole, e che cosa resta: i segni nell'access matrix, la cifratura spenta, la prima
  area curata in `triage.json`, la soglia e le regole d'ingresso di ogni tier;
- **passo 6**: dalla radice si lavora sui suoi file, sul triage e sull'aggiornamento; il lavoro
  dentro un tier si fa da una sessione nel tier: `/cd <tier>` dalla radice (Claude Code 2.1.348 o
  successivo), se la sessione non ha letto le regole di un altro repo, o una sessione nuova nella sua
  cartella.

`--add-function` non vale per una kb personale, e non fa nascere un function repo dentro una
cartella che non porta i file da cui si riconosce l'umbrella di un'org (`onboarding.md` o
`clone-update.md`, o nel profilo semplice `.kit-profile` accanto ad `access-matrix.md`), quindi nemmeno dentro una radice personale, vecchia o nuova: lo strumento
esce 2 in tutti i casi.

## Che cosa questa skill non fa

- **Non decide la partizione**: la propone, e la persona la corregge. Il numero di repo che
  esce dai documenti è sbagliato per difetto, misurato;
- **non accende la cifratura** e non esegue `git-crypt init`: secondo stadio, a sé;
- **non adotta la variante a overlay cifrato**: stessa ragione, stesso stadio;
- **non invoca il forge da dentro uno strumento**, e non crea niente di irreversibile prima
  di una conferma esplicita sull'albero già costruito;
- **non aggiorna un'istanza che esiste**: costruisce da zero, un'istanza in una cartella vuota
  o un function repo in più dentro un umbrella, e per il resto c'è la skill di aggiornamento,
  `kb:update`, che porta un'istanza al kit nuovo con `template-check` e il changelog;
- **non riscrive il testo del template**: ricompone solo i paragrafi in cui una sostituzione
  è atterrata, e le righe oltre misura che il template già porta restano sue.
