---
paths:
  - "**/*.md"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica un
qualunque markdown di questo repo, perché quali cartelle siano strato curato lo decide ogni repo, e
**dopo** la prima scrittura, non prima: un documento curato nuovo in una sessione che non ha ancora
aperto nessun markdown si scriverebbe senza questo testo, e per questo il `CLAUDE.md` chiede di
leggerlo prima.
<!-- /kit:normativo -->

<!-- kit:normativo -->
## Cosa può stare nello strato curato, e come si scrive

Lo strato curato è l'unico dei tre in cui un documento **afferma** qualcosa per conto di
questo repo: lo strato 0 riproduce e non afferma, l'overlay linka e non duplica. Un
documento curato sbagliato non è un file di troppo, è una fonte di affermazioni false che
sembra autorevole.

### Ammissione

Una domanda decide, e può rifiutare:

> **Chi lo aggiorna quando cambia?** La risposta è un nome, non un ruolo. Se non c'è, il
> documento non entra nel curato.

**Il nome non ha bisogno di stare in ogni documento.** Un documento aggiornato dal content owner
dichiarato nel `CLAUDE.md` di questo repo non deve ripeterne il nome. Un documento aggiornato da un'altra persona
dichiara quel nome nella chiave `owner:` del frontmatter, e vale il suo. Se quel file non
dichiara nessun content owner, il default non c'è: il documento dichiara un nome suo, o non entra.
**La domanda resta da porre per ogni documento**: il default risponde solo se la risposta è
davvero quella.

Ne contiene una prima, e va posta per prima perché smista la classe più numerosa: **cambia?**
Un documento che non cambia mai non è un curato senza manutentore, è una **fonte**, e di una
fonte il repo tiene la riga in `originals.md`, sotto `_raw/`, o la trascrizione. Un verbale, una
trascrizione, il recap di una riunione, un contratto firmato, un report consegnato: nessuno di questi
si aggiorna, per definizione.

**L'artefatto resta grezzo, la decisione che ha prodotto gradua.** L'artefatto è strato 0;
ciò che vincola il seguito diventa una voce di journal o un documento curato che cita
l'originale. Dare a questa classe una cartella dentro il curato non è la via d'uscita:
sarebbe un terzo strato senza audience dichiarata né ciclo di vita.

Restano tre domande, **di giudizio** e dichiarate come tali, che nessuno strumento può
verificare al posto di chi decide:

- **serve all'audience dichiarata di questo repo?** Non «a tutti»: qui la kb è partizionata
  per audience, e «utile a tutti» spinge il materiale verso il minimo comune denominatore,
  cioè contro l'asse su cui è costruita;
- **servirà ancora fra qualche tempo?**
- **è in scope con ciò che questo repo ospita?**

### Nome

**Un file curato porta il nome di ciò di cui parla, non quello dell'artefatto da cui è stato
derivato.** L'artefatto ha un nome perché è arrivato con quello; il file curato è nuovo, e il
suo nome è la prima cosa che qualcuno legge per decidere se aprirlo. Il nome dell'originale
non si perde: resta nell'archivio e nella riga di `originals.md` (di un file cifrato dice
`intake.md`), e il legame lo porta `sources`, che dal curato rimanda a quell'elenco.

**Adottare questa convenzione richiede una scelta esplicita fra due**, perché una convenzione
senza passata governa solo il futuro e lascia sbagliata la parte già sbagliata, con
l'aggravante che adesso sembra conforme:

1. **una passata sull'esistente**, che chiude con una voce di journal `fix`; oppure
2. **una dichiarazione** che la convenzione vale dai file nati dopo una certa data, scritta nel
   `CLAUDE.md` di questo repo **fuori da un blocco normativo** — come la soglia di questa org, che per la
   stessa ragione sta fuori dal suo. Dentro no: un blocco si copia verbatim.

Le due case sono diverse apposta: la passata è un fatto e va nel journal, la dichiarazione
governa il seguito ed è norma, quindi va dove si consulta. La seconda è legittima. Quello che
non è ammesso è non scegliere: in quel caso il repo si comporta come la seconda e si racconta
la prima.

### Registro

Un documento curato è letto da chi non era presente quando è stato scritto, e da agenti che
non hanno nessun contesto oltre al file. Tre vincoli, e nient'altro:

1. **Nessun destinatario.** Non è indirizzato a qualcuno: niente saluti, niente «come
   concordato con te», niente seconda persona rivolta a una persona.
2. **Nessuna prima persona come autore.** Il documento non dice chi lo ha scritto nella
   propria voce: la provenienza la portano git e il journal, e non si duplica.
3. **Nessun deittico che abbia bisogno del momento in cui è stato scritto.** «Adesso»,
   «ieri», «il file allegato», «come dicevo sopra» riferito a fuori dal documento. Le date
   si scrivono come date.

**Il confine, e senza rompe il journal.** I tre vincoli valgono dove l'affermazione **non
porta con sé la propria data**. Dove la porta, «adesso», «da oggi» e la prima persona sono
corretti e spesso necessari: una cronaca senza il momento in cui è stata scritta non registra
niente. Le classi sono tre:

- una voce di journal, in `log/` o in `log.md`, che il suo prefisso data per costruzione;
- il materiale in `_raw/`, che è congelato;
- **un documento che porta la data nel proprio nome** — un audit, un verbale, uno snapshot: chi
  legge `2026-07-29-audit.md` la data ce l'ha prima di aprire il file, quindi «oggi» dentro quel
  testo si legge e vuol dire il 29 luglio. La clausola la implicava già e l'elenco non la
  nominava, e la differenza non è teorica: su un'istanza, sette deittici su nove stavano in un
  audit datato nel nome, e una passata alla lettera avrebbe peggiorato sette testi per
  sistemarne due.

I tre vincoli sono un elenco chiuso. Un registro che cresce diventa gusto, e una regola di
gusto si smette di applicare senza che nessuno lo dichiari.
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
