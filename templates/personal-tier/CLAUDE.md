# CLAUDE.md (<tier>)

Tier **<tier>** della kb personale: <chi lo legge, e che cosa ci va, in una riga>.

> I blocchi marcati `kit:normativo` (i commenti che li delimitano si vedono solo nel sorgente)
> vengono dal kit di architettura e sono uguali in ogni tier: non si riscrivono a mano, si
> riportano aggiornati da lì, e un controllo verifica che siano arrivati. Tutto il resto di questo
> file è di questo tier.

<!-- kit:normativo -->
## Chi può vedere

Un materiale sta in questo tier solo se chi legge questo tier può vederlo: l'audience è il motivo
per cui il tier esiste, ed è l'unica domanda che decide il repo. Se il materiale non è per
l'audience di questo tier, non lo si deposita qui per comodità: si passa dal triage, che sceglie il
tier secondo l'access matrix della kb. In una kb con una radice che contiene i tier l'access matrix
sta nella radice; in una kb senza radice sta nel tier che fa da capofila; una kb di un tier solo non
ne ha, e un materiale che non è per questo tier non entra nella kb.
Un file entrato nel tier sbagliato si toglie dall'albero e si ricrea nel tier giusto, ma resta
nella storia del tier sbagliato: chi legge quel tier lo può ancora recuperare, e toglierlo anche
da lì vuol dire riscrivere la storia del repo e di ogni suo clone.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Dove stanno gli originali

**In git entra testo, e il resto sta in un archivio.** Un sì a una di queste tre domande tiene fuori
un file:

1. è un **binario**, cioè un documento, un foglio di calcolo, un'immagine, una registrazione, un
   database, un file compresso?
2. è un **originale**, cioè materiale così com'è arrivato da fuori? I dati di testo che uno strumento di
   questo tier raccoglie, come il JSON di un'API, non lo sono;
3. è un'**esportazione**, cioè si rigenera da ciò che questo tier contiene già? Il `.csv` che uno script ricava da
   quei dati non lo è.

Altrimenti entra, in qualunque formato di testo: una pagina, un `.csv`, un `.json`, uno script, una
configurazione e la sua piccola istantanea, che serve a confrontare il prima e il dopo. Gli archivi di
questo tier li dichiara `.kit-archives`, uno o più, con che cosa va in ciascuno. Finché
quel file manca, l'originale lo tiene chi ce l'ha, e si chiede a chi possiede la kb. Tre casi che si
sbagliano:

- **una credenziale non va mai in un archivio**: resta qui, cifrata, anche se il file è un binario
  (`certificato.secret.p12`). Se sta in un PDF, in un'immagine, in un archivio compresso o in un database, i suoi valori si scrivono in un `.secret.md`;
- **delle immagini resta solo l'identità**: un logo o una foto di profilo, fino a 1 MB, nella cartella
  che `.kit-archives` dichiara con `images:`. Ogni altra, `.svg` compreso, sta in un archivio, e la
  pagina dice a parole che cosa mostra;
- **un originale convertito per intero in testo resta un originale**: pesa quanto lui, e una ricerca
  che ci trova un termine lo carica tutto. Qui entra un estratto di ciò che serve, che dice da quale
  originale viene.

**Di ogni originale il tier tiene una riga**, in un `originals.md` per cartella, sotto `_raw/`:

| nome | che cosa contiene | quando serve aprirlo | archivio | posto | sha256 |
|---|---|---|---|---|---|

L'archivio è uno dei nomi di `.kit-archives`. Il posto è quello che ritrova chi ha già accesso, mai un
link che apre il file a chiunque. Di un originale riservato la riga sta in `originals.confidential.md` o
`originals.secret.md`, cifrata; dove la cifratura non è accesa sta in `originals.md`, e dice solo la
categoria, nella colonna del nome, l'archivio, a chi chiederlo, in quella del posto, e `riservato` in quella dello sha256. L'ordine conta: si copia il file nell'archivio, si apre la copia
scaricata da lì, si confronta il suo sha256 con quello del file in mano, si scrive la riga, e solo allora
l'altra copia si può cancellare. Un servizio può riscrivere un documento d'ufficio mentre lo riceve: se la
copia è giusta e lo sha256 no, nella riga va quello della copia. Chi quell'archivio non lo apre si ferma e lo chiede a chi possiede la kb: non deposita
il file qui «intanto».

**Un documento cita un originale dalla sua riga**: `sources: ["_raw/originals.md"]` nel frontmatter (o
l'elenco cifrato, se la riga è lì), e
nella frase il nome del file e il punto (la pagina, il foglio). Uno rimasto in git da prima si cita col suo
percorso, `sources: ["_raw/<file>"]`, finché non passa in un archivio. Che l'archivio abbia ancora quel file, e
che sia lui, lo verifica ogni tanto chi possiede la kb, dallo sha256.

Un originale si conserva com'è, col nome con cui è arrivato. `originals.md` sta di default in `_raw/`
alla radice del tier, insieme al solo testo arrivato da fuori che entra per intero, la trascrizione di una
registrazione. Un'area con un regime di cifratura suo tiene invece un `_raw/` dentro di lei, perché la
cifratura la decide il path. Un tier che tiene `_raw/` altrove lo dichiara in questo file, perché gli
strumenti del kit li cercano lì, e aggiunge a `.gitattributes`, con la conferma di chi possiede la kb,
una riga `<area>/_raw/** -text` per ciascuno che non sia già cifrato: senza, un testo arrivato con fine
riga CRLF viene riscritto al commit.

**Se la soglia di questo tier vuole cifrato un file che entra**, al nome si aggiunge il livello e
nient'altro (`visite.md` diventa `visite.confidential.md`). Il nome di un file cifrato si legge in
chiaro: se dice già ciò che si cifra (una diagnosi, un importo), si sostituisce con uno che dice la
categoria. In una cartella cifrata per intero il livello non si aggiunge: il
file è già cifrato, e il nome può spostarlo sotto un'altra chiave; fanno eccezione i file
di `credentials/`, che gli script cercano per nome, `.secret.` compreso: se quella cartella ha una
chiave sua, diversa da `confidential` (e da `confidential-2` e così via, dopo una revoca), nel
`.gitattributes` la sua riga va sotto quelle dei livelli. Con la chiave di default o con `confidential` va
sopra: in quel file vince l'ultima riga che combacia.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## La cifratura la decide il path

Se un file è cifrato lo decidono i pattern di `.gitattributes`, non il nome della cartella né
l'intenzione di chi scrive. Prima di scrivere un materiale sensibile si chiede a git:

    git check-attr filter -- <path>

Un file è cifrato davvero solo se valgono insieme tre condizioni. La prima: il `.gitattributes` porta
una riga che prende quel path. Lo dice il comando qui sopra: `git-crypt`, o `git-crypt-<nome>` per una
chiave con un nome, vuol dire di sì; ogni altra risposta vuol dire in chiaro. La seconda: il tier ha acceso
git-crypt, e lo ha acceso se `git ls-files .git-crypt` risponde qualcosa, o se lo dice chi l'ha
impostato (un tier cifrato con la sola chiave simmetrica quella cartella non ce l'ha). La terza:
il clone su cui scrivi è sbloccato, cioè ha la chiave e il filtro: la chiave, se
`ls "$(git rev-parse --git-dir)/git-crypt/keys/"` elenca `default`, o il `<nome>` per una chiave con un
nome (chi ha una chiave sola non scrive i file dell'altra); il filtro, se `git config --get
filter.git-crypt.clean`, o `filter.git-crypt-<nome>.clean`, risponde qualcosa. Il filtro senza la chiave
c'è anche in un clone che non cifra. Se ne manca una, quel file entra in
chiaro, salvo che i controlli del kit, dove sono attivi, lo rifiutino al commit.

**Dove valgono tutte e tre**, un file nuovo si mette sotto cifratura dal nome; la prima si chiede per il
path che il file avrà (`git check-attr filter -- health/visite.confidential.md`). Il nome conserva l'estensione
vera (`accessi.secret.md` è coperto, `accessi.secret` no) e dice uno di due livelli:

- **`.secret.`**, e il file `secrets.md` di un'area: la cerchia più stretta, chi ha la chiave di
  default del tier, di norma solo chi possiede la kb. Una credenziale sta qui, mai nell'altro;
- **`.confidential.`**: in più, chi viene autorizzato, agenti compresi, con una chiave separata di
  nome `confidential`. Finché quella chiave non esiste, il file sta sotto la chiave di default come
  un `.secret.`; da quando esiste, va data anche a chi ha già la default.

**Dove ne manca una, il nome non cifra niente**, e un materiale che la soglia vuole cifrato non entra.
`.gitattributes` non si modifica senza la conferma di chi possiede la kb.

**Un valore discreto non si scrive in un file in chiaro.** Una credenziale, un numero di serie, un
token, un identificativo che non deve uscire va, dove valgono le tre condizioni, nel
`secrets.md` dell'area (altrimenti non entra nel repo), e il testo in chiaro lo richiama con un
segnaposto `<SECRET:entità.attributo>`, per esempio `<SECRET:router.password-admin>`. Il segnaposto
non porta il nome dell'area: lo risolve il `secrets.md` più vicino. Anche in un testo citato alla
lettera il valore si sostituisce col segnaposto. I segnaposto del tier si elencano, dalla sua
radice, con:

    git grep -ohE '<SECRET:[^>]+>' -- ':!CLAUDE.md' | sort -u

dove l'esclusione toglie questo file, che porta gli esempi e il comando stesso, e che guarda i soli
file tracciati: un file nuovo entra nell'elenco dopo `git add`. Ognuno deve avere
una voce nel `secrets.md` più vicino, che in un tier cifrato si legge solo con la sua chiave.

**I valori che ruotano non stanno nel repo**: un token di accesso, un cookie di sessione, un
token che si rinnova vivono nello store di stato del nodo che li usa, e nessuno script li riscrive
in un file versionato. In un file cifrato resta al più un valore iniziale.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## La chiave di questo tier

**La chiave di cifratura di default di questo tier non si consegna a un'istanza ospitata**, come un
gateway agente, né a uno dei suoi agenti. Su un host del genere l'ambiente è comune a tutta l'istanza,
quindi il confine delle credenziali è l'istanza e non il singolo agente: consegnare la chiave a uno
dei suoi agenti la consegna all'istanza, e dichiara quell'host parte del tier. La sessione di chi
scrive, su un nodo che la chiave la detiene già, non riceve niente: sta già dentro il tier. Un'istanza
ospitata che gira su quel nodo non ci sta per questo: la chiave non le si passa nemmeno lì.

**Il divieto vale per la chiave di default**, e per una chiave che cifra una cartella intera.
L'eccezione è una sola, e la concede chi possiede la kb: la chiave `confidential`, che apre soltanto i
file `.confidential.`. Chi la concede sa tre cose: la riceve l'istanza intera e non un suo agente;
apre tutti i file di quel livello del repo, comprese le versioni passate cifrate con quella chiave; e
per toglierla si cambia la chiave e si ricifrano i file: da lì l'istanza non apre ciò che è cifrato con
quella nuova, ma tiene ciò che ha già letto e le versioni passate, quindi un valore che si può cambiare
si cambia.

Quando un'istanza ospitata deve usare tutto il resto di ciò che è cifrato, gli accessi sono tre,
in ordine di preferenza:
una vista derivata e depurata, prodotta dal nodo che ha la chiave; uno strumento eseguito su quel
nodo e invocato dall'istanza; un clone con la chiave solo su un host la cui superficie è accettata
consapevolmente come parte del tier.
<!-- /kit:normativo -->

## La soglia di questo tier

<!-- kit:normativo -->
Il triage decide se un materiale entra in chiaro o sotto un pattern cifrato contro la soglia che
questo tier dichiara qui sotto, non contro una soglia universale: quale materiale debba stare
cifrato dipende da chi legge il tier, e lo sa chi lo dichiara. La soglia sta in questo file perché
il tier si consegna anche da solo, senza la radice della kb. Dove non valgono le tre condizioni di «La
cifratura la decide il path», ciò che la soglia vuole cifrato non entra nel repo.
<!-- /kit:normativo -->

La soglia di questo tier (adattala quando istanzi; se la cambi, cambia questa lista e non il
blocco qui sopra):

- si cifra **sempre**, come `.secret.`: credenziali, chiavi, token, documenti d'identità. **In una nota in
  chiaro nessun controllo li riconosce**, salvo una chiave privata con l'intestazione: la regola la applica chi scrive;
- si cifra come `.confidential.`: <il materiale che chi legge il repo non deve vedere, ma chi viene
  autorizzato sì, per esempio le note di una visita o un riepilogo dei conti>;
- si cifra **per cartella intera**: <nessuna; è un'eccezione, e si scrive qui col motivo>;
- **non** si cifra: <il materiale che chi legge il tier tratta in chiaro>.

**Il default consigliato è cifrare il singolo file**, e lasciare in chiaro tutto il resto: chi aiuta
in questo tier senza avere la chiave, una persona o un agente, vede così il contesto e sa che cosa non
può aprire. Una cartella cifrata per intero nasconde anche ciò che riservato non è. Il prezzo: quello
che è in chiaro lo legge chiunque arrivi al repo, chi ospita il remote e il fornitore del modello
compresi, e un file sensibile senza il livello nel nome entra in chiaro. Dove il
`.gitattributes` dichiara l'area sensibile (`finance/** kit-sensitive`) il pre-commit lo rifiuta, sui cloni
con gli hook attivi, tranne i tipi di file che la dichiarazione lascia fuori, di solito
le pagine `.md`. Il file si divide quando solo
una parte è riservata.

**Ciò che è cifrato si dichiara in chiaro.** Una cosa che dura (una persona, una pratica, un
contratto) ha una scheda in chiaro che dice quale file riservato esiste, a che livello, che cosa
contiene per categoria e quando serve, mai il contenuto. Anche il nome di un file cifrato si legge in
chiaro: dice la categoria (`visita-specialistica.confidential.md`), mai il fatto. Chi ha bisogno di un
dato riservato che non può aprire lo chiede, non lo stima. Se la soglia qui sopra vieta quel nome nelle
pagine in chiaro, vale la soglia: la scheda dice la categoria, e il nome resta nel file cifrato.

<!-- kit:normativo -->
## Come si nomina ciò che nasce

Per un file o una cartella che nasce in questo tier:

- **cartelle in kebab-case minuscolo**, senza spazi, underscore o maiuscole, salvo le cartelle che
  il kit riserva col trattino basso in testa, come `_raw/`;
- **file con la data in testa**, `AAAA-MM-GG-descrizione.ext`, così la cartella si ordina da sola
  nel tempo. Non la portano i file il cui nome lo detta uno strumento (`README.md`, `SKILL.md`,
  `.gitattributes`), un documento che rappresenta la cosa e non una sua istantanea (un registro
  che cresce), e i meta-file;
- **i meta-file in maiuscolo sono un elenco chiuso**: `README.md`, `CLAUDE.md`, `BACKLOG.md`,
  `CHANGELOG.md`. Maiuscolo vuol dire che il file descrive la cartella o come ci si
  lavora, con lo stesso ruolo in qualunque cartella; un file il cui contenuto dipende dal tema
  della cartella è contenuto, e va in minuscolo. Un nome nuovo nell'elenco si aggiunge solo se
  passa quel test. `index.md` e `log.md` restano in minuscolo: sono file riservati che gli
  strumenti riconoscono per nome;
- **i nomi sono in inglese**, anche dentro testi in italiano. Un'eccezione di lingua si dichiara
  per un ramo intero e mai per un file, nel `CLAUDE.md` di quel ramo, col motivo: un nome in
  un'altra lingua fuori da un ramo dichiarato è un errore, non un precedente;
- **un artefatto esterno conserva il titolo dell'originale**, nella sua lingua: un preventivo, una
  fattura, un contratto ricevuto. Di uno cifrato dice «Dove stanno gli originali». Lo stesso vale per la cartella che li raccoglie quando il suo
  nome è un tipo di documento ricevuto; una cartella di struttura resta in inglese.

**Ciò che c'era già non si rinomina** per somigliare a queste regole. Dove l'albero usa un nome
diverso da quello che il kit userebbe, vince l'albero, e lo si dichiara una volta per il
sottoalbero in una riga del `README.md` o del `CLAUDE.md` più vicino: il nome che l'albero usa,
quello che il kit avrebbe usato, e il motivo. Senza motivo la riga è un'osservazione, non una
dichiarazione. Restano fuori `index.md` e `log.md`, file riservati che gli strumenti riconoscono
per nome: un albero che li chiamasse diversamente uscirebbe dal riconoscimento dell'overlay.
Nessuno strumento verifica questa regola.

**Sui tipi di nota e sulle chiavi del frontmatter si aggiunge, non si ridefinisce.** Un tipo o una
chiave che l'ontologia del kit non ha si aggiunge, dichiarandolo dove il tier dichiara il proprio
frontmatter. Un tipo o una chiave che l'ontologia definisce non si usa con un altro significato o
un'altra forma: una divergenza così non è una vittoria dell'albero da dichiarare, è una
divergenza da segnalare al kit.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Il README corto

Un `README.md` è l'ingresso della cartella: che cosa c'è, dove andare, una sintesi minima. Resta
sotto le 120 righe. Quando il contenuto cresce (un primer, un glossario, una tassonomia, più
sezioni dense) si sposta in `overview.md`, in minuscolo perché è contenuto, e il README ci rimanda.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Il controllo periodico

Ogni tanto, a mano, si rilegge il tier cercando contraddizioni fra pagine, pagine che nessuno
linka, affermazioni non più vere, rimandi mancanti o rotti. Quello che il controllo trova si
scrive in una nota datata, e si corregge con una decisione, non in automatico: una correzione
applicata senza rileggerla sposta l'errore invece di toglierlo.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Il substrato dei dati

Il tier decide chi vede un dato; come conservarlo lo decide la forma del dato. La verità sta dove
un motore fa rispettare i vincoli, e un foglio di calcolo è una presentazione, mai la fonte.

| forma del dato | dove sta la verità | come si verifica |
|---|---|---|
| prosa, decisioni, conoscenza operativa | markdown con frontmatter | il controllo periodico |
| dati relazionali con vincoli (più tabelle, centinaia di righe e oltre) | SQLite: il file in un archivio, e qui il suo dump testuale (`.sql`) | i vincoli del motore (`CHECK`, chiavi esterne, `UNIQUE`) |
| analisi su file voluminosi (CSV, Parquet) | in un archivio, e DuckDB li interroga dove sono | — |
| un foglio da consegnare a una persona | CSV versionato come sorgente; il foglio è un'esportazione, e in git non entra | il ricalcolo del foglio esportato |
| ricerca semantica su un corpus grande | un indice sopra le fonti, mai fonte lui stesso | — |

Un foglio ricevuto da qualcun altro è un originale e si conserva intatto in un archivio; un dato
che si scrive e si mantiene qui segue la tabella.
<!-- /kit:normativo -->

## I link fra pagine

Un link fra pagine è un link Markdown relativo al file: comincia con `./` o `../`, mai con `/` (in
`index.md` il `./` si può omettere). Sta nella frase che nomina l'altra pagina, una volta per sezione, mai
in un titolo né in un blocco di codice, e solo verso un file che esiste. Se il testo non ne parla va in
fondo alla pagina, in una sezione `## See also`, col motivo accanto; non in un campo `related` del
frontmatter. Il testo è il titolo della pagina a cui porta, se nella frase un altro non si legge meglio;
di una pagina cifrata, in un file in chiaro, è il nome del file, perché il titolo uscirebbe dalla cifratura.

```markdown
- [Registro delle dipendenze](./dependencies.md): dove si annota la licenza di ciascuna.
```

Una relazione tipizzata del frontmatter (`worksFor`, `knows`, `client`, `broader`) ha come valore il solo
link, fra virgolette; `sources` resta un elenco di percorsi. I wikilink già scritti restano validi.

Questa parte non è un blocco `kit:normativo`, perché ogni repo la può adattare: il nome della sezione si
cambia qui. Vincola chi scrive, e nessun controllo lo guarda.

## Le regole d'ingresso di questo tier

Le regole di questo tier che il triage del kit non conosce, e le sue divergenze dal triage, stanno
qui o in una regola `intake.md` fra le regole di Claude Code del tier: il triage le legge prima di
scrivere, e su questo tier hanno ragione loro. Per esempio: <la riga di un documento fiscale o
legale ricevuto sta sempre in `originals.confidential.md`>.
