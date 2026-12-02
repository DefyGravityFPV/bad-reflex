<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <strong>Italiano</strong> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![L’Airone di Vetro Nero porta un fusibile luminoso sopra i tetti intricati della città](../media/readme-cover.webp)

*In città si spensero tutte le luci. Solo un’insegna rimase accesa.*

**Bad Reflex** è un piccolo e strano gioco incentrato sugli scontri con i boss, per radiocomandi **EdgeTX** con schermo a colori. Sei una scintilla rossa in una città dove gli orologi mentono, i mobili ascoltano e una campana può chiederti di ripetere quello che ha appena suonato.

[Segui il fusibile](#story) · [Impara a leggere i segnali](#fights) · [Gioca su EdgeTX](#install) · [Compila, amplia e contribuisci](#contribute) · [Altri giochi](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## L’ultima luce

L’Airone di Vetro Nero ruba l’ultimo fusibile della città. Nell’ottone è inciso il numero di una stanza. Quando lo posi, si mette a ticchettare.

### Camera Zero

Il Portiere di notte fa scivolare una chiave sul bancone. Sotto il pavimento risuona un rintocco.

![Il Portiere di notte, con il volto a forma di chiave, fa scivolare una chiave d’ottone verso una scintilla rossa sul bancone dell’albergo](../media/readme-room-zero.webp)

### L’ufficio oggetti smarriti allagato

Qualcuno ha archiviato l’alba tra le cose smarrite. Sul biglietto di ritiro c’è scritto Binario Meno Uno. L’ultimo treno va a ieri.

![Un passaggio allagato dell’ufficio oggetti smarriti, con scale e cartellini appesi](../media/readme-flood.webp)

### Dipartimento dell’Alba

Sopra la città, qualcuno sta provando un’alba. Il sole in scena è fatto di ottone e carta metallizzata.

![Tende di velluto e impalcature storte incorniciano un enorme sole di scena dorato](../media/readme-backstage.webp)

### L’ora che non finiva più

Il mattino ritorna. Ogni orologio ripete lo stesso secondo. Sotto la strada, una campana spaccata suona con quattro voci e aspetta una risposta.

![Una fenditura frastagliata e luminosa attraversa il volto di bronzo della Bocca della Campana](../media/chapter2-bellmouth.webp)

### La città dentro il fusibile

Il Portiere spacca il fusibile. Dentro c’è una città più piccola di una stanza. Sui balconi, gli spettatori sanno già quando applaudire.

![Una figura velata aspetta sul palco sotto balconi pieni di piccoli occhi luminosi](../media/chapter3-audience.webp)

<a name="fights"></a>

## Impara a leggere i segnali

Ci sono **27 scontri contro boss diversi, nove per capitolo**. Se li superi al primo tentativo, ciascun capitolo dura **circa cinque minuti**. All’inizio di ogni scontro hai il tempo di capire il trucco del boss. Il terzo colpo mette fine al tentativo. Se riprovi, ritrovi lo stesso schema e conservi le vittorie precedenti.

Batti tutti e nove i boss del capitolo 1 per sbloccare il capitolo 2. Completa il capitolo 2 per sbloccare il capitolo 3. Puoi rigiocare un capitolo già completato. Se lasci un capitolo a metà, le vittorie vengono salvate e puoi ricominciare lo scontro con l’ultimo boss raggiunto.

- **L’ultima luce.** Segui i varchi blu in movimento, schiva le spazzate rosse e resta nei cerchi illuminati finché la scintilla non colpisce. Se devi uscire, mantieni la carica. Il lucchetto indica che una piastra rossa resta ferma. Quando sorge il Sole falso, la freccia sul bordo e il conto alla rovescia ti dicono da dove arriverà l’ombra e quando si muoverà.
- **L’ora che non finiva più.** Quattro corsie compongono una melodia inquieta. Alcune note ti chiamano, altre tocca a te suonarle, e anche certi silenzi fanno parte della partitura. La Vedova chiede un’eco. A volte l’orologio la vuole al contrario.
- **La città dentro il fusibile.** Una mano guida la scintilla attraverso varchi storti e anelli in movimento. L’altra manda un solo segnale quando si apre l’indicatore. In alcune stanze devi restare immobile mentre tutto attorno a te si riassesta.

![L’Airone sopra un tetto buio, con rombi che scendono, tre cerchi di carica e una scintilla rossa](../media/bad-reflex-heron.png)

| Capitolo 2 · La Bocca della Campana | Capitolo 3 · Il Cartografo dei Denti |
| --- | --- |
| ![Una nota centrata sulla linea di battuta in una delle quattro corsie colorate, con le etichette fisse SA–SD sotto.](../media/bad-reflex-bellmouth.png) | ![La scintilla rossa in una strada storta sotto una mascella gigantesca, con un invito a passare per il varco](../media/bad-reflex-cartographer.png) |

*Immagini di gioco catturate nel simulatore TX15.*

### Le tue prime note

1. La **Serratura dei bassi** dei capitoli 2 e 3 e i **Comandi dei segnali** iniziano con la verifica dei quattro interruttori.
2. Suona le quattro note in ordine numerico. Sulla TX15, **SA**, **SB**, **SC** e **SD** corrispondono alle corsie **1–4**, anche col profilo USB TX-15 di Grand Theft Drone su Windows. Abbassa ogni interruttore fino in fondo per suonare, poi riportalo del tutto in alto per prepararlo. Sul radiocomando, apri **Capitoli 2 + 3 → Comandi dei segnali** per esercitarti prima di sbloccare i capitoli. All’ingresso di un capitolo, scegli **Salta l’accordatura** per oltrepassare la serratura.
3. Durante la prova della Bocca della Campana, quando compare **GUARDA**, osserva la sequenza. Quando tocca a te, aziona l’interruttore della corsia della nota nel momento in cui il suo centro attraversa la linea di battuta. Il colpo vale anche con un piccolo anticipo o ritardo.
4. Durante una pausa lascia fermi i comandi. Se sbagli, guarda di nuovo la stessa frase musicale. La prima serve per fare pratica.

[Trova i comandi per il tuo radiocomando](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## Gioca su EdgeTX

1. Procurati lo [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases). Fai una copia di sicurezza della scheda SD e copia sulla scheda la cartella **SCRIPTS** contenuta nello ZIP. Espelli la scheda in modo sicuro.
2. Sul radiocomando, seleziona un modello per il gioco. In **Impostazioni modello** (**Model Setup**), imposta **RF interna** (**Internal RF**) e **RF esterna** (**External RF**) su **Spenta** (**Off**). [Configurazione comune di EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. Apri **SYS → Strumenti → Bad Reflex**. Seleziona **Inizia il capitolo 1** oppure **Continua il capitolo 1**. Apri **Capitoli 2 + 3** per vedere come sbloccarli o per giocare a un capitolo già sbloccato. Le scene scorrono da sole.

<details>
<summary>Aiuto per il radiocomando e i comandi</summary>

- Scorri i menu con la levetta di direzione o la rotella. Seleziona con **Enter** o con l’interruttore a molla indicato sullo schermo. **RTN** mette in pausa lo scontro. Segui l’indicazione per riprendere, tornare indietro o riprovare.
- Se la scintilla si sposta da sola, apri **Configura comandi** e porta al centro la levetta di direzione.
- Se il Guardiano del Silenzio non riesce a verificare i tuoi progressi, scegli **RIVEDI IL RIPRISTINO** per vedere quali dati verranno cancellati. Premi **Enter** nella schermata successiva per confermare. Se c’è una copia di sicurezza verificata, premi **RTN** e riapri il gioco per recuperarla.
- Se il gioco non compare in **Strumenti** (**Tools**), verifica che la cartella **SCRIPTS** sia nella radice della scheda SD. [Radiocomandi EdgeTX supportati](../RADIO_COMPATIBILITY.md)
- Il cabinato aggiornato in Grand Theft Drone include tutti e tre i capitoli e salva l’ultimo boss raggiunto. Su Windows puoi usare un radiocomando USB. Le versioni precedenti del cabinato includono il capitolo 1. [Come collegare un radiocomando via USB](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![Il Guardiano del Silenzio blocca il gioco quando la RF esterna è attiva e mostra le due impostazioni che devono essere spente](../media/bad-reflex-quiet-warden.png)

</details>

All’avvio, la versione autonoma usa la lingua dei menu del radiocomando. I testi a schermo sono disponibili in inglese, spagnolo, francese, tedesco, portoghese brasiliano, italiano, polacco, russo, ucraino, giapponese, coreano, cinese semplificato e cinese tradizionale. Se la lingua non è supportata o manca la memoria per caricare la traduzione, il gioco usa l’inglese. I richiami sussurrati e il cabinato arcade sono in inglese.

<a name="contribute"></a>

## Compila, amplia e contribuisci

Dai all’Airone di Vetro Nero un avvertimento più chiaro prima della sua prima ondata. Gioca la parte iniziale e guarda il tuo segnale apparire al momento giusto per la scintilla.

[Prova la tua prima estensione giocabile](../../CONTRIBUTING.md#one-small-change) · [Leggi la guida per contribuire](../../CONTRIBUTING.md)

Bad Reflex di **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Crediti](../../NOTICE.md)
