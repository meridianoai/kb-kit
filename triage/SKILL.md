---
name: triage
description: >-
  La porta d'ingresso del materiale di un'istanza LLM-wiki multi-persona: staging unico a livello
  umbrella, tre decisioni in ordine (se il materiale debba entrare affatto, per quale audience,
  con quale sensibilità), deposito nello strato 0 del function repo giusto, una voce di journal,
  una PR. Engine multi-tenant installato per-utente, che non conosce nessuna istanza: i repo di
  destinazione, lo strato curato, i domini di scrittura e il journal li inietta un
  manifest `triage.json` scritto dall'host. Propose-first, con un umano che conferma prima di ogni
  scrittura.
when_to_use: Quando qualcuno ha un file in mano e non sa dove va; quando serve decidere se un materiale debba entrare affatto, prima ancora di dove; quando una cartella di staging va smaltita dentro i repo di un'istanza costruita su questo kit; quando serve decidere l'audience di un documento prima ancora della sua collocazione. NON per costruire relazioni tipizzate da materiale già entrato (quella è la pipeline di ingestion) né per misurare cosa non è ancora stato indicizzato.
---

# kb:triage

Il materiale entra da una porta sola e ne esce come PR. Sette passi, e le due decisioni che
questa skill non prende da sola sono l'ingresso e l'audience: le propone e le fa confermare.

Le regole di merito — cosa atterra dove, quale soglia di sensibilità vale, cosa dice la voce di
journal — vivono nel `CLAUDE.md` del function repo di destinazione e nel suo
`.claude/rules/intake.md`, che le portano per esteso perché il repo è self-contained (un repo che
non ha assorbito quel giro del kit le tiene ancora tutte nel `CLAUDE.md`). **Quei file sono la copia
che comanda**: quello che segue le ripete perché un motore che rimandasse soltanto sarebbe inutile a
chi lo esegue, ma dove le due divergono hanno ragione quelli del repo in cui stai per scrivere. È il motivo per cui il passo «Leggi la
destinazione» non è facoltativo, e la ragione per cui la **soglia** di sensibilità non è ripetuta
qui: quella non ha una forma generica, e riscriverla significherebbe inventarla.

## Prima di cominciare

Leggi `triage.json` dell'istanza (il contratto sta in `references/manifest.md`). Se non c'è,
fermati e chiedi: senza manifest non sai quali repo esistono né cosa ciascuno accetta, e
indovinarlo è esattamente la decisione costosa e irreversibile che il triage esiste per non
prendere a intuito.

Una sessione di triage gira **dalla root dell'umbrella** e scrive nei function repo in cui
atterra. È un'eccezione dichiarata alla regola per cui il lavoro su un repo si fa da una
sessione aperta in quel repo, e la merita per una proprietà, non per il mestiere: **sa quali
repo tocca prima di toccarne il primo**, perché sceglierli è ciò che fa. L'eccezione vale per
qualunque lavoro abbia quella proprietà, e non si estende a quello che si incontra per strada:
se in un function repo c'è dell'altro da fare, quello è lavoro suo e ricade nella regola
generale.

## 1. Discover

Elenca cosa c'è nello staging: `_triage/` nella root dell'umbrella, dove è gitignored.
Per ciascun file: nome, tipo, dimensione, e per i testuali le prime righe. Non aprire niente in
scrittura.

## 2. Deve entrare?

**Prima di decidere dove va, si decide se deve entrare.** Le decisioni del triage sono tre, e
questa viene per prima: un materiale di audience ovvia e non riservato passa gli altri due assi
senza che niente lo fermi, anche quando non dovrebbe entrare affatto.

Il passo non si chiama «ammissione» apposta. In questo kit quella parola è già la porta dello
**strato curato** — «chi lo aggiorna quando cambia?» — e le due imperniano entrambe sul fatto che
il materiale non cambi, quindi lo stesso nome le renderebbe illeggibili tutte e due.

> **Congelato, vale ancora?**

Un **documento** congelato continua a dire una cosa vera, e resta leggibile e verificabile per
anni: entra, e le sue revisioni le governa il rilevamento della deriva. Un **registro** il cui
valore è **essere corrente** — chi è stato contattato, a che stadio sta una trattativa, quale
richiesta è aperta — congelato non vale niente: il sistema che lo tiene ne è il proprietario, e
una copia qui sarebbe stantia il giorno dopo, con due fonti che divergono in silenzio.

**Il test che viene in mente da solo non funziona**: *qualcuno lo aggiorna là, e la sua modifica
non passa da una PR*. È vero di **ogni** sorgente, compresa quella da cui l'istanza importa per
decisione esplicita: come criterio escluderebbe tutto.

**Un secondo segnale, quando il primo lascia dubbi**: il materiale ha una **macchina a stati** che
un altro strumento possiede — fasi di una pipeline, stato di un ticket, avanzamento di una
pratica? Allora quello strumento ne è il proprietario.

**Non è lo strumento a decidere, è la specie del materiale**: nello stesso strumento convivono le
due specie. **E l'esclusione è del registro, non del contenitore**: sotto il ramo che tiene un
registro ci stanno documenti, e quelli entrano come qualunque altro. Chi esclude il ramo intero
li perde senza accorgersene, perché non li ha mai elencati.

**Al posto di un registro entrano due cose diverse**: uno **snapshot datato**, quando è l'evidenza
di una decisione che la kb tiene — conservato come ogni altro originale, non «tanto per
averlo»; e il **derivato** che afferma qualcosa su quel materiale — un caso, una lezione, una
metrica — e che lo **cita** invece di copiarlo. Mai il registro.

Un file che non passa questa domanda **resta nello staging** e non entra: finisce nella voce di
journal del passo «Log e commit» fra i considerati e non entrati, con il motivo, e lì il motivo
deve bastare da solo, perché non c'è nessun file da andare a leggere.

## 3. Classify

Per ogni file, **due assi separati che non si decidono insieme**:

- **audience** → quale function repo. Si sceglie fra i `repos` del manifest, e la scelta è
  vincolata dall'access matrix dell'istanza. È la decisione che può sbagliare in modo costoso e
  irreversibile: un file entrato nel repo sbagliato resta nella history di quel repo.
- **sensibilità** → in chiaro o sotto pattern cifrato. Si decide contro la soglia che il repo
  di destinazione dichiara nel proprio `CLAUDE.md`, mai contro una soglia che ti inventi qui.

**Un audio non ancora trascritto non si classifica: ci si ferma.** A fermare è il secondo asse,
non il primo: la **sensibilità** si decide contro il contenuto, e il contenuto di un audio non si
legge. L'audience invece di solito si sa dalla provenienza, ed è ciò che permette alla fermata di
dire a chi rivolgersi. **La classe non è un'estensione**: è il materiale il cui contenuto è
parlato e non si legge, quindi una registrazione di schermo narrata ci ricade come ci ricade un
file audio puro, e un video muto no.

**Cosa fare**: il file **resta nello staging**, non entra, e si produce una richiesta a chi
possiede il repo candidato — stesso protocollo del passo «Propose», e stessa cautela, la
richiesta nomina la destinazione e mai il contenuto. Trascrivere sta a monte e non è un mestiere
di questa skill; cosa deve essere vero del derivato perché entri lo portano per esteso le
regole del repo di destinazione, che sono la copia che comanda.

La richiesta è concreta perché il manifest porta tre decisioni che l'istanza ha già preso, in
`repos[].audio` (il contratto sta in `references/manifest.md`): se l'audio di quel repo può
uscire dal perimetro, quale harness lo trascrive e con quale account, e dove vive l'elenco dei
termini di dominio del repo. Se quell'oggetto nel manifest non c'è, la fermata resta e la domanda
va a chi possiede il repo: sono decisioni dell'istanza, non cose da indovinare adesso.

Sulla sensibilità, le due precisazioni che tengono la regola dalla parte giusta:

- il dubbio che fa fermare è quello che **resta dopo aver guardato il file**. «Non l'ho
  classificato» non è un dubbio, è il passo saltato;
- quando il dubbio resta non si cifra per prudenza: **si chiede a chi possiede il repo**. Un
  «nel dubbio cifra» applicato dopo aver classificato scarta il risultato della propria misura,
  e cifrare uno strato intero per proteggere un file su undici è successo davvero.

Il rimedio per-file è il livello nel nome: `.secret.` per la cerchia più
stretta, `.confidential.` per ciò che può leggere anche chi viene autorizzato, dove il
`.gitattributes` del repo porta quel pattern (`git check-attr filter -- <path>` lo dice). Se stai per proporre un
pattern di cartella, fermati: quello è il pattern largo, e costa a tutti quelli che quella
cartella devono leggerla.

## 4. Propose

Presenta il piano **prima di scrivere**: per ogni file, destinazione, che cosa entra (il file stesso se
è un testo che la kb mantiene, altrimenti la sua riga in `originals.md`, con l'archivio scelto fra
quelli di `.kit-archives` del repo), path finale, nome, e se va in chiaro o cifrato. Se le sue regole
parlano di archivi e il repo non ne dichiara nessuno, si chiede a chi lo possiede quale sia: non si indovina. Un umano conferma. Niente scritture prima della conferma.

**Il piano elenca anche i file che non entrano**, con il motivo, accanto a quelli che entrano.
Sono la parte del piano che l'umano è più in grado di smentire, perché sa cose sul materiale che
lo staging non dice; e se restano fuori dal piano non le vede finché non compaiono nel journal,
cioè dopo.

Se la destinazione giusta è un repo che non hai in clone, **ci si ferma**: si produce una
richiesta all'owner invece di depositare «intanto» altrove. La richiesta **nomina la
destinazione e mai il contenuto** — la root è l'handbook clonato da ogni onboardato, cioè
l'audience più larga.

## 5. Leggi la destinazione, e solo dopo scrivi

Per **ciascun** repo in cui atterri, prima di tutto il suo `.kit-profile`, quello di `main`: se la sua
dichiarazione, cioè la sola riga che non è vuota né un commento `#`, è `profile: simple` (gli spazi non
contano), il repo è nel **profilo semplice**, e la strada fino a
`main` è la sezione «Come si porta una modifica a main» del suo `CLAUDE.md`. Comincia qui, con un
branch nuovo da `main` di adesso, `u/<username>/<slug>`, aperto **prima** di leggere il resto. In ogni
altro caso, file assente compreso, il repo non è nel semplice: si lavora sul branch di persona, il cui
nome comincia col prefisso che `branch` del manifest dichiara, come dice la sezione «`branch`: come si
compone il nome» di `references/manifest.md`. Se la chiave manca, o il valore non finisce con `/` o ha un
carattere jolly, proponi un nome e chiedilo, prima di scrivere il primo file.

Poi, prima di scrivere: il suo `CLAUDE.md`, il suo
`.claude/rules/intake.md` se c'è, e la sua skill operativa. La regola con `paths:` si carica da sola
solo **dopo** la prima scrittura in `_raw/`, quindi qui si legge a mano. Non è cerimonia — è la condizione a cui l'eccezione di «Prima di cominciare» esiste.
Una sessione
che scrive in un repo senza averne caricato le direttive applica solo quelle che si ricorda di
andare a cercare, e dall'interno non ha modo di accorgersi di quali le mancano.

Poi, **prima di ogni scrittura sotto un path che potrebbe essere cifrato**, i due passi che
verificano di avere la chiave **di quel pattern** — non «di questo repo»: la chiave è per
pattern, e un clone sbloccato con la sola chiave root deposita in chiaro sotto il pattern di
una chiave con nome. Funzionano su un path che non esiste ancora, ed è la proprietà che ne fa
una porta invece che un rilevatore a cose fatte:

```sh
f=$(git check-attr filter -- "$dest" | sed 's/.*: //'); k=${f#git-crypt}; k=${k#-}
case "$f" in
  unspecified|unset) ;;
  git-crypt|git-crypt-*) [ -f "$(git rev-parse --git-dir)/git-crypt/keys/${k:-default}" ] &&
    git config --get "filter.$f.clean" | grep -q . ;;
  *) git config --get "filter.$f.clean" | grep -q . ;;
esac
```

Se il secondo passo fallisce, **non depositare**: il rifiuto è sul deposito, non sulla
sessione. Chi ha la chiave di un'area e non quella di un'altra dello stesso repo può triaggiare
la prima.

## 6. Apply

**In git entra testo, e il resto sta in un archivio.** Un binario, un originale così com'è arrivato e
un'esportazione si copiano nell'archivio che il piano ha scelto, si apre la copia, se ne confronta lo
sha256 (un servizio può riscrivere un documento d'ufficio: se la copia è giusta, vale il suo), e nel repo entra una riga in `originals.md`, sotto `_raw/`. Le tre domande che decidono, la forma
della riga e i casi particolari (una credenziale, un logo, un testo grande) stanno nelle regole del repo di
destinazione, che hai letto al passo «Leggi la destinazione»: in un function repo `intake.md`, in un tier
personale il `CLAUDE.md`. Se quelle regole sono di prima e dicono altro, vale ciò che dicono, e lo dici a chi
possiede il repo. Entra per intero, e accanto, solo ciò che quelle regole nominano, come la trascrizione di
una registrazione.

Il materiale che viene da fuori non entra mai direttamente nello strato curato. La cura (estratto,
sintesi, scheda) è un file **nuovo** che cita l'originale: il confronto con lo strato 0 è il criterio
principale di ogni review di fedeltà, e senza quella riga non c'è contro cosa verificare. Una cartella `_raw/` dentro un'area curata,
`<area>/_raw/`, è strato 0 e non curato: fra `curated` e `agent_writable` del manifest decide la voce
che si incontra per prima risalendo dal file (`references/manifest.md`, «Chi vince fra `curated` e
`agent_writable`»).

**Se l'archivio non lo puoi scrivere da qui**, prepari la riga con lo sha256 del file e chiedi a chi te
l'ha dato, o a chi possiede il repo se quell'archivio non lo apre, di copiarlo, controllare che la copia scaricata da lì abbia quello sha256 (o, se il servizio l'ha riscritta ed è giusta, di dirti il suo), e dirti il posto: la riga entra dopo, e il file resta nello staging.

Dopo aver depositato sotto un pattern cifrato, la verifica che conclude, sul blob nell'indice e
non sul file:

```bash
while IFS= read -r -d '' f; do
  git check-attr --cached filter -- "$f" | grep -q 'filter: git-crypt' || continue
  [ "$(git cat-file -p ":0:$f" | head -c 10 | od -An -tx1 | tr -d ' \n')" = 00474954435259505400 ] || echo "IN CHIARO: $f"
done < <(git diff --cached --name-only --diff-filter=d -z)
```

Vuole `bash`, e nessuno dei cinque accorgimenti è cosmetico. `check-attr --cached` in testa
restringe ai path che dichiarano un filtro git-crypt nel `.gitattributes` dell'index, cioè
quello che il commit scrive (per sottostringa, così prende anche le chiavi con nome): senza, il
comando urla su ogni file legittimamente in chiaro, che con una soglia stretta sono quasi tutti,
e senza `--cached` una modifica non staged a `.gitattributes` farebbe saltare un blob staged. `--diff-filter=d` toglie le cancellazioni, su cui `git cat-file` esce `fatal:`
e il file finirebbe fra quelli in chiaro. Senza `-z`, git cita i path non-ASCII, il loop non li
vede e il controllo esce «zero file in chiaro» avendone esaminati zero, cioè un verde vuoto.
`:0:` davanti al path legge l'entry dell'index allo stadio 0: con il solo `:` un path che comincia
con una cifra e due punti (`2:z.md`) viene letto come lo stadio 2 di `z.md`, e `cat-file` fallisce
segnalando in chiaro un file che non lo è. Il confronto è sui dieci byte esatti del magic (`\0GITCRYPT\0`) letti in esadecimale con `od`,
perché una sostituzione di comando non tiene i byte nulli né gli a capo in coda, e un confronto
sul testo che resta accettava un file in chiaro che comincia con `GITCRYPT` seguito da un a capo;
è la stessa misura del pre-commit del kit. Il primo passo riduce il rumore e non garantisce
niente: a decidere è il secondo.

## 7. Log e commit

Una voce nel journal del repo di destinazione (`journal` del manifest), `op` `seed`, **una per
sessione e per repo**, con l'elenco dei file. Col journal in `log/` la voce è un file nuovo,
`log/YYYY-MM-DD-<username>--<slug>.md`, e se quel path c'è già sul branch cambia slug (la regola per
intero, link compresi, sta in testa a `log.md`, e vale su questa); col journal in `log.md` va in coda. Sono le due
sole forme: un `journal` che nomina un'altra cartella o un altro file non è un journal che il gate e `ingest-audit` leggano, e la voce
lì non la vedrebbe nessuno, quindi ti fermi e lo dici, invece di scriverla. Non una per file: il dettaglio per file sta nel
diff del commit, e git è la fonte della provenienza, che non si duplica. Se un giro atterra in
due repo, sono due voci, una per repo.

**La stessa voce porta anche i file dello staging che non sono entrati**, uno per riga, con il
motivo, e con il path in `_raw/` quando il file è entrato lì e si è deliberatamente deciso di
non promuoverlo a curato — una decisione presa, non l'assenza di una decisione: la cura è un
momento separato dal deposito, e la maggior parte dello strato 0 sta legittimamente lì senza un
curato che la riassuma. Qui non c'è duplicazione da temere, è il caso opposto: git registra ciò
che è entrato e non può registrare ciò che non è entrato, quindi senza questa riga il triage
successivo ridecide da capo senza sapere che quel file era già stato valutato.

La voce dice anche di aver letto le regole di quel repo (passo «Leggi la destinazione»). È
una **dichiarazione, non una misura** — la scrive la stessa sessione che doveva leggere — e vale
perché lascia una traccia dove non ce n'era nessuna.

Commit sul branch del passo «Leggi la destinazione», e PR. Su `main` non si committa. **Nel profilo
semplice il giro non finisce alla PR**: chi la unisce, e quando resta aperta a qualcuno, lo dice la
sezione «Come si porta una modifica a main» del `CLAUDE.md` di quel repo, e si segue da lì. **In
un'organizzazione che non è nel semplice** la PR passa dal review gate, che questa skill non lancia.
**Un tier di una kb personale**, che il suo `CLAUDE.md` dichiara in apertura, di norma non ha né PR né gate: se è così, il branch lo porta su
`main` chi possiede la kb, com'è sua abitudine.

## Cosa fare quando il flusso incontra un caso non deciso

Uno è noto: **rilanciare sullo stesso file**, cioè su cosa si riconosce lo stesso materiale, e cosa
farne. Non inventare
una regola sul momento: fai la cosa che ti sembra giusta, **scrivi nella voce di journal cosa hai fatto e
perché**, e segnalalo a chi mantiene l'istanza. Una risposta improvvisata che resta nei file
diventa una seconda casa della decisione, ed è peggio del buco.
