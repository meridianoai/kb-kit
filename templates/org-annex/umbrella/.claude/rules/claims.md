---
paths:
  - "**/*.md"
---

<!-- kit:normativo -->
**Questo file si carica su innesco, non a ogni sessione**, ed è un declassamento dichiarato: la
regola vale come se stesse nel `CLAUDE.md`, ma è in contesto solo quando si legge o si modifica un
qualunque markdown di questi repo, e **dopo** la prima scrittura, non prima: chi scrive una frase in
un markdown non ancora aperto la scrive senza questo testo, e lo riceve al passo dopo.
<!-- /kit:normativo -->

## Come si afferma qualcosa in questi repo

<!-- kit:normativo -->
Queste regole valgono per chiunque scriva qui dentro, persona o agente. Non sono di stile:
ognuna nasce da un difetto vero, costa poco a chi la applica e molto a chi la eredita.

- **Si misura con lo strumento che misura lo stato reale**, non con quello che legge la
  dichiarazione. Un file valido può non essere caricato, un test può passare perché non ha
  testato niente, un comando può uscire 0 senza aver fatto nulla. Se il controllo non può
  fallire, non è un controllo.
- **Ogni misura porta una controprova che deve poter fallire.** Vale soprattutto per i
  controlli automatici: uno che lascia passare stampa lo stesso «tutto a posto» di uno che ha
  guardato davvero, quindi leggerne l'output conferma qualunque ipotesi. La controprova è il
  caso in cui lo strumento **deve** dire di no: se non c'è, non si è misurato niente.
- **I conteggi non si annotano, tranne quello che conclude.** Un numero preso da un repo che
  cresce è sbagliato alla riga dopo, e capita che a invalidarlo sia la stessa modifica che lo
  scrive. Si annota il valore che decide, con accanto il comando per rifarlo; i denominatori
  si rilanciano invece di scriverli.
- **Una procedura scritta e mai eseguita non è una misura.** Vale per ciò che si scrive perché
  qualcun altro lo esegua — un comando, una ricetta, un banco — compreso il «comando per
  rifarlo» che la riga sopra prescrive. Va eseguita **da chi non l'ha scritta, o da un driver
  ricostruito sul suo solo testo**: rieseguirla riusando lo script con cui è nata conferma
  qualunque cosa, ed è la controprova che non può fallire in un'altra forma. E del suo output
  si **conta** ciò che la frase afferma, invece di guardarlo: il difetto sta spesso nel
  **filtro**, cioè nella parte che scarta e non in quella che cerca, e un filtro che non filtra
  è invisibile a chi legge l'output aspettandosi che filtri.
- **Lo scope dichiarato e quello misurato devono coincidere.** «In questo repo» e «in questo
  file» non sono la stessa affermazione, e la seconda scritta sotto la prima è il modo più
  comune di sbagliare senza accorgersene.
- **La cronaca si marca, la norma si riscrive.** Un journal registra cosa è successo e
  invecchia sul posto: quando una sua riga non è più vera si scrive una voce nuova e datata che
  la corregge (`correction`), e non si riscrive la riga: il journal dice che cosa si sapeva, e
  quando, e una riga riscritta lo cancella.
  Un documento che prescrive dice invece cosa vale adesso, e lì la riga superata si riscrive:
  nessuno lo rilegge, lo si consulta.
- **Quando cambia una conclusione, si rilegge l'argomento che la sosteneva.** Il difetto più
  frequente non è l'errore: è la prova rimasta indietro, tesi nuova sotto prova vecchia. Non
  la trovano i test, che sono verdi perché presidiano il caso corretto, e non la trova chi
  rilegge il proprio testo sapendo già come va a finire.
<!-- /kit:normativo -->

Il posto dove si applicano per primo è il backlog e il journal di ogni function repo, che
sono i file dove si scrive che qualcosa è stato verificato.
