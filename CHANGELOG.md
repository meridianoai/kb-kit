# CHANGELOG - kb-kit

A chi serve: a chi ha un'istanza costruita con questo kit e ha appena aggiornato la propria
copia. Questo file dice **cosa è cambiato** e **cosa devi rifare**.

Le voci marcate **ISTANZE** chiedono un'azione su un'istanza che esiste già; le altre riguardano
solo chi istanzia da zero. Il sottoinsieme **ISTANZE (manuale)** è quello che nessuno strumento
consegna, perché non tocca nessun file confrontabile: `scripts/template-check` lo elenca a parte,
in coda, sempre, perché non può sapere se l'hai già letto.

**Il giro di aggiornamento sta in `docs/updating.md`**, che dice in che ordine si fanno i passi e
come si verifica di essere arrivati.

**Questo file parte dal primo rilascio di questo repository**, e non è una perdita: quello che è
successo prima è già dentro i file che hai in mano. Le versioni sono quelle di `.kb-kit-source`,
non le date di lavorazione del kit.
## 2026-10-17 (centoventunesimo giro: un file dichiarato cifrato non entra più in chiaro)
### Un file dichiarato cifrato il cui blob staged è in chiaro non entra più: il commit lo rifiuta

**ISTANZE**, e sono quattro cose. La prima è `hooks/kit-precommit.sh`, che `template-check` ti
segnalerà `DIVERGE` finché non lo ricopi dal kit: porta un terzo controllo, accanto al lock del
gate e al privacy guard. Per ogni file staged che il `.gitattributes` **nell'index** dichiara
`filter=git-crypt` (o `git-crypt-<chiave>`) legge il blob che sta nell'index, cioè esattamente
ciò che il commit scriverebbe, e se i suoi primi dieci byte non sono l'intestazione che git-crypt
mette a ogni file cifrato **rifiuta**, nominando il file e la riga del `.gitattributes` alla
radice che lo ha preso. Vale sui cloni che hanno attivato gli hook: un clone senza
`core.hooksPath` non esegue nessun controllo, ed è il passo 8 dell'onboarding.

Perché serve: un'istanza nasce con i pattern dichiarati e la cifratura **spenta**, ed è una
decisione, non una dimenticanza, perché creare una chiave e configurarla all'installazione
scoraggia l'uso di tutto il resto. Prima di questo giro quello stato era un guasto silenzioso:
misurato su git-crypt 0.7.0 col `.gitattributes` del template e questi stessi hook attivi, un
file `nota.secret.md` committato senza `git-crypt init` usciva **0**, con sopra una riga `OK:
privacy-precheck (staged): clean`, e il blob in HEAD era il testo in chiaro. Chi segue la
convenzione del suffisso credeva di aver protetto il file. Adesso quel commit esce 1, e il
rifiuto distingue tre stati con tre rimedi, nessuno dei quali è `--no-verify`. Repo che non ha
mai cifrato: accendere la cifratura (`git-crypt init && git-crypt add-gpg-user <fingerprint>`,
con `-k <chiave>` per un filtro a chiave nominata, poi `git add --renormalize` sul file, perché
`git add` da solo può non riscrivere un blob già staged; e un `init` con un nome di chiave
nuovo non tocca le chiavi esistenti), oppure tenere il file fuori dal repo
o dargli un nome o una collocazione che nessun pattern prende, se quel repo per ora non cifra;
un file a nome fisso come `.mcp.json`, che i template dichiarano cifrato, non si rinomina e
quindi non si versiona finché il repo non cifra. Filtro già configurato e blob in chiaro, che
succede a chi ha fatto lo staging prima di accendere o ha rinominato un file dentro un
pattern: il solo `--renormalize`. Repo che cifra già con la chiave di quel filtro, versionata
in `.git-crypt/keys/<nome>/`, su un clone non sbloccato: `git-crypt unlock`, e **mai**
`git-crypt init`, che creerebbe una seconda chiave e renderebbe illeggibili i file cifrati con
la prima. Repo che ha già file cifrati in HEAD ma senza quella chiave versionata (una chiave
simmetrica senza titolari, o un dominio appena dichiarato con una chiave nominata nuova): da
lì non si vede quale chiave sia, e il rifiuto porta le due uscite, `unlock` se esiste altrove e
`init -k <nome>` se è nuova. Un symlink col suffisso e la cancellazione di un file dichiarato non si
rifiutano: il primo non passa mai per un filtro, la seconda non scrive niente. Se il controllo
non riesce a interrogare git o a creare la propria cartella temporanea rifiuta dicendolo,
invece di lasciar passare col verdetto di un commit pulito.

Il limite, dichiarato: il controllo presidia la **convenzione dichiarata**, cioè i file che un
pattern prende. Un segreto incollato in un file che nessun pattern copre non lo vede, e per
quello restano i layer del privacy guard. E guarda il solo `.gitattributes` alla radice per
nominare la riga: un file preso da un `.gitattributes` di sottocartella viene rifiutato lo
stesso, e il messaggio dice che la riga non sta alla radice invece di inventarne una.

Che cosa rifare, oltre a ricopiare il file: cercare nei tuoi repo i file dichiarati cifrati che
sono **già** entrati in chiaro prima di questo giro, perché il controllo guarda il commit che
stai facendo e non la storia, e un blob in chiaro già committato resta invisibile a tutti gli
strumenti. Da ogni clone, con la cifratura spenta o accesa:

```sh
git ls-tree -r -z --name-only HEAD | git check-attr --cached --stdin -z filter |
while IFS= read -r -d '' f && IFS= read -r -d '' _a && IFS= read -r -d '' v; do
  case "$v" in git-crypt|git-crypt-*) ;; *) continue ;; esac
  case "$(git cat-file blob "HEAD:$f" | head -c 10 | od -An -tx1 | tr -d ' \n')" in
    00474954435259505400) ;; *) echo "IN CHIARO: $f ($v)" ;;
  esac
done
```

Stampa i file **già committati** presi da un pattern, con la chiave senza nome o con una
nominata, il cui blob in HEAD non comincia con l'intestazione: legge i path da HEAD e gli
attributi dall'index, così un file staged e non ancora committato non dà un falso allarme. Per
ciascuno la cifratura accesa dopo non fa niente: quel contenuto va trattato come esposto (se è
una credenziale, si ruota) e il file si toglie dalla storia o si accetta che resti.

La seconda: `onboarding.md` passa alla versione **2026-10-17**, che ti uscirà `VECCHIO` finché
non lo rigeneri. L'onboarding è a due livelli: `gpg`, la chiave, il fingerprint e lo sblocco
riguardano solo chi riceve materiale cifrato, e se lo riceve lo dicono due cose: il repo, con
`git ls-files .git-crypt`, che risponde qualcosa solo in un repo che cifra e ha almeno un key
holder (con la sola chiave simmetrica lo dice chi onboarda), e l'access matrix, che dice se il
suo ruolo riceve la chiave. Chi riceve solo materiale in chiaro entra senza chiave. Il passo che attiva gli hook nomina i tre
controlli invece di due, e la sezione sui file cifrati dice che in un repo che non cifra ancora
il suffisso `.secret.` non si usa, e perché.

La terza: `clone-update.md` passa anch'esso alla versione **2026-10-17**. Il punto 7, quello
sui file cifrati, leggeva «pattern sì, chiave no» come un clone da sbloccare, e nel primo
stadio quello stato è invece un repo che non ha mai cifrato: adesso distingue i due, e dice che
da lì `git-crypt init` non si esegue in nessuno dei due casi. E il `CLAUDE.md` del function
repo cambia una riga **dentro** un blocco normativo, che `template-check` ti segnalerà: lo
stato normale di un repo appena nato ha il dominio dati «dichiarato cifrato», non «cifrato»;
fuori dal blocco, il paragrafo sul suffisso `.secret.` dice che vale nei repo che hanno acceso
la cifratura. E, dentro il blocco normativo della soglia, la «verifica che conclude» dopo un
deposito sotto un pattern cifrato confronta i dieci byte esatti dell'intestazione in
esadecimale, come il hook: la forma di prima (`head -c 9 | tr -d '\0'`) accettava un file in
chiaro che comincia con `GITCRYPT` seguito da un a capo. La stessa riga cambia nella skill di
triage che il plugin spedisce (`llm-wiki-triage`): arriva con il prossimo giro del repository
di distribuzione.

La quarta è **ISTANZE (manuale)**, perché sta fuori dai blocchi normativi e `template-check` non
la confronta: nel `CLAUDE.md` dell'umbrella la riga delle convenzioni che diceva «`main`
protetto, merge dopo review» prometteva una cosa che su un'organizzazione sul piano gratuito con
repo privati il forge rifiuta (misurato: 403 su ogni repo). Il template adesso dice contro chi
vale, con un segnaposto che ogni istanza compila: protezione sul remote attiva o assente, e dove
è assente `main` lo protegge il pre-push `install-main-guard` di ogni clone, cioè una regola che
il clone applica a sé. Riporta quella riga nella tua copia e compila il segnaposto (nessuno
strumento te lo segnala: `template-check` riconosce i segnaposto per nome, e questo è nuovo);
nella stessa voce la convenzione sul materiale sensibile dice che la cifratura si accende repo
per repo, che il rifiuto vale sui cloni con gli hook attivi, e che il suffisso si usa solo nei
repo che cifrano. Stessa cosa nel `CLAUDE.md` del function repo, fuori dai blocchi normativi:
la riga «Privacy dell'overlay» dice che i domini dati sono «dichiarati» git-crypt e si cifrano
dal secondo stadio, e il paragrafo sul suffisso `.secret.` dice che vale nei repo che hanno
acceso la cifratura.

## 2026-09-12 (centodiciottesimo giro: la cura acquista una skill e uno strumento)
### La cura acquista una skill e uno strumento

**ISTANZE (manuale)**: una skill nuova, `llm-wiki-curate`, e lo strumento che invoca,
`scripts/curate-page`. Che cosa devi rifare: installare la terza skill accanto alle due che hai
già, con il gesto per-utente del README del repository di distribuzione. Niente altro nei tuoi
repo.

Che cosa scoprirai al primo giro, ed è la misura che vale la pena portare: una pagina curata in
un'area che il repo non ha dichiarato non è guardata da tre controlli su quattro
(`frontmatter-audit`, `index-audit`, `deixis-audit`), e nessuna cifra della riga di riepilogo lo
dice. La skill propone le righe che la presidiano come voce separata del piano, e dove la passata
sull'esistente manca propone un rinvio esplicito invece di bloccarti.

Lo strumento non scrive senza `--apply` e non committa: il commit sul branch di persona resta un
gesto tuo. Il merge resta di chi possiede il repo, perché un documento curato nuovo è classificato
tier human.

## 2026-09-12 (centodiciassettesimo giro: la guida del kit si completa)
### La guida del kit adesso copre anche l'impianto e la vita dell'istanza

**ISTANZE (manuale)**, e non c'è nessun file da copiare: un `git pull` basta. Il giro precedente
aveva portato in `docs/` l'uso quotidiano della kb — i tre strati, come un file entra e diventa
conoscenza, come si deriva una pagina curata, le parole del kit. Restava fuori tutto il resto:
come si organizzano i repo di un'organizzazione e perché, come funziona la cifratura dai due lati,
come si configura la pipeline che costruisce il grafo su una kb costruita col template, come si
ospita un'istanza su un server perché i giri partano da soli, e con che ritmo si rifà la
manutenzione. Da questo giro sta in cinque documenti nuovi: `docs/organization.md`,
`docs/encryption.md`, `docs/ingestion.md`, `docs/hosting.md` e `docs/maintenance.md`.

**Che cosa devi rifare nei tuoi repo: niente.** Nessun blocco normativo nuovo, nessun documento
derivato indietro, nessuna riga da aggiungere a mano: su un'istanza allineata
`scripts/template-check` continua a rispondere `0 divergenze`, e risponderebbe così anche se
questo giro non fosse mai esistito. È la ragione per cui la voce è marcata `(manuale)`: non c'è
nessun file su cui lo strumento possa dire MANCA o DIVERGE, quindi senza quella marcatura non ti
arriverebbe per nessuna strada.

**Che cosa conviene leggere, e in che ordine.** `docs/guide.md`, che è l'indice del resto: il suo
elenco porta dieci documenti invece di cinque, la tabella «Quale strumento, e quando» risponde a
quattro situazioni in più — decidere quanti repo aprire, concedere o togliere a qualcuno l'accesso
ai file cifrati, ogni quanto rifare i controlli, far partire i giri da soli su un server (tre righe
nuove, e la quarta è la riga dello scheduler riscritta) — e la sezione
«Che cosa questa versione del kit non copre» si è accorciata di due voci, perché quelle due
domande adesso hanno una risposta. Da lì si scende al documento che serve.

**Tre cose che scoprirai se cabli la pipeline sotto uno scheduler**, e che stanno con la loro
meccanica in `docs/hosting.md` e `docs/ingestion.md`:

1. **Il clone su cui gira il job va sbloccato.** Su un clone bloccato il primo file di un dominio
   cifrato è un blob binario, e il giro non si ferma con un messaggio: muore con un traceback.
2. **La cartella di stato della pipeline va aggiunta al `.gitignore` del function repo.** Il
   `.gitignore` che il template spedisce non la contiene, quindi dopo il primo giro il working
   tree risulta sporco e il review gate si rifiuta di partire.
3. **Il job scrive su un branch suo**, e il merge in `main` lo fa una persona passando dal gate.
   Spingere diritto su `main` chiederebbe di saltare il gate proprio sui commit che il gate
   classifica come human.

## 2026-09-11 (centosedicesimo giro: la guida d'uso del kit)
### La guida d'uso del kit vive in `docs/`, e i tuoi repo ne ricevono il rimando

**ISTANZE.** Fino a questo giro il kit ti consegnava l'impianto — come si istanzia, come si
onboarda una persona, come si aggiorna un'istanza, come gira il review gate — e non l'uso
quotidiano: che cosa siano i tre strati, come un file entra e diventa conoscenza, come si deriva
una pagina curata da un originale, che cosa vuol dire ciascuno dei termini che il kit usa. Quel
materiale non era scritto in nessun posto che tu ricevessi. Da questo giro sta in `docs/`, in
cinque documenti: `docs/guide.md` (da dove si comincia, e in che ordine si legge il resto),
`docs/model.md`, `docs/flow.md`, `docs/curation.md` e `docs/glossary.md`.

**Che cosa devi rifare sulla tua istanza**, e sono quattro cose.

1. **Il `README.md` del tuo repo umbrella ha un blocco normativo nuovo**, «La guida d'uso del
   kit», che manda chi lavora nei tuoi repo a quella cartella. `scripts/template-check` te lo
   segnala come `MANCA BLOCCO` finché non lo riporti.
2. **Il tuo `onboarding.md` è indietro.** La versione nuova, `2026-09-11`, porta due cose che
   prima il documento chiedeva senza dire come: l'installazione di `gpg` e `git-crypt` fra i
   prerequisiti di piattaforma, e al passo 4 il comando che genera una chiave **con** la
   sottochiave di cifratura, la trappola che la fa nascere senza, che cosa succede alla
   passphrase e come si esporta la chiave pubblica. È un documento derivato: si **rigenera** dal
   template, non si corregge a mano.
3. **Aggiungi a mano una riga al `.refs-allow` del tuo repo umbrella** — **ISTANZE (manuale)**,
   perché `.refs-allow` non è un blocco normativo e niente te lo consegna da solo:

       docs/guide.md  # la guida d'uso del kit, nel repository da cui il kit si installa: non e' un file di questo repo

   Senza quella riga, il blocco nuovo del `README.md` nomina un path che nel tuo repo non
   esiste, e `scripts/refs-audit` lo conta come avviso: il tuo giro di aggiornamento non arriva
   più a `0 avvisi`, che è la soglia che il kit ti ha insegnato a usare.
4. **Se rigeneri la skill `<org>-block` dal template**, ci trovi una sezione nuova su
   `ingest-audit` — lo strumento che dice che cosa di un repo non è ancora entrato nella kb — con
   i suoi esiti spiegati uno per uno. Non è un controllo pre-commit e non è obbligatoria: la
   stessa spiegazione viaggia in `docs/`, quindi se non rigeneri quella skill non perdi niente.

**Due righe che cambiano quello che leggi, e non chiedono nessuna azione.** Il `README.md` di
questo repository dichiara che l'**interrogazione con provenienza** — fare una domanda alla tua
base di conoscenza e ottenere una risposta che cita le note da cui viene — non è costruita, né
qui né altrove: chi la cercava sapeva di non trovarla, ma non sapeva se stesse cercando male. E
il `CLAUDE.md` del template di function repo non dice più che lo script che verifica il
watermark di copertura «non è distribuito con questo repo»: lo nomina, `ingest-audit`, e dice
che viaggia col kit. Quella riga arriva solo alle istanze nuove, perché non è normativa: se il
tuo `CLAUDE.md` porta ancora la frase vecchia, lo strumento ce l'hai lo stesso.

