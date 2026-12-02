<!-- Source README.md SHA256: 6edede6698b350ded23b33f6737f30757d38ff1ec82be7978b9e21c556302b7a -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <strong>Italiano</strong> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Scarica l’ultimo ZIP per EdgeTX](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Installa su EdgeTX](#install) · [Comandi del radiocomando](#controls) · [Storia](#story) · [Scontri con i boss](#fights) · [Integrazione nel cabinato](#arcade)

<a name="install"></a>

## Gioca su EdgeTX

1. [Scarica `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) ed estrai l’archivio.
2. Fai una copia di sicurezza della scheda SD del radiocomando. Copia la cartella **SCRIPTS** estratta nella **radice** della scheda. Unisci le cartelle se richiesto, poi espelli la scheda in modo sicuro.
3. Sul radiocomando, seleziona un modello dedicato al gioco. In **Impostazioni modello** (**Model Setup**), imposta **RF interna** (**Internal RF**) e **RF esterna** (**External RF**) su **Spenta** (**Off**).
4. Apri **SYS → Strumenti → Bad Reflex** e seleziona **Inizia il capitolo 1**.

[Radiocomandi e firmware supportati](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Configurazione comune di EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Comandi del radiocomando

- **Guida la scintilla.** Usa lo stick di direzione. In modalità 2, di norma è quello destro.
- **Usa i menu.** Gira la rotella o muovi leggermente lo stick di direzione. Seleziona con **Enter** o con l’interruttore a molla indicato sullo schermo.
- **Metti in pausa o torna indietro.** Premi **RTN**.
- **Suona le note nei capitoli 2 e 3.** Abbassa del tutto l’interruttore corrispondente per suonare, poi rialzalo completamente per riattivarlo. Su una TX15 di serie, **SA–SD** corrispondono alle corsie **1–4**.

Puoi fare pratica in **Capitoli 2 + 3 → Comandi dei segnali**. Con la Bocca della Campana, aziona l’interruttore quando il centro della nota raggiunge la linea di battuta. Nel capitolo 3, guida la scintilla nel cerchio e aziona l’interruttore al segnale **SUONA ORA** (**PLAY NOW**). [Trova gli interruttori del tuo radiocomando](../RADIO_COMPATIBILITY.md#four-signal-lanes)

### Aiuto per il radiocomando

- **Bad Reflex non compare in Strumenti.** Verifica che `SCRIPTS/TOOLS/Bad Reflex.lua` sia sulla scheda SD. Copia la cartella **SCRIPTS** intera per consentire al gioco di trovare i file.
- **La scintilla si sposta da sola o risponde allo stick sbagliato.** Apri **Configura comandi** (**Input Setup**). Usa **Calibra il centro** (**Calibrate center**) se si sposta da sola, oppure **Guida X** (**Steer X**) e **Guida Y** (**Steer Y**) per cambiare gli assi.
- **Il Guardiano del Silenzio segnala un problema RF.** Premi **RTN**, spegni entrambi i moduli RF in **Impostazioni modello** e riapri Bad Reflex.

![Il Guardiano del Silenzio blocca il gioco quando la RF esterna è attiva e mostra le due impostazioni che devono essere spente](../media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## L’ultima luce

![L’Airone di Vetro Nero porta un fusibile luminoso sopra i tetti intricati della città](../media/readme-cover.webp)

*In città si spensero tutte le luci. Solo un’insegna rimase accesa.*

**Bad Reflex** è un piccolo e strano gioco incentrato sugli scontri con i boss, per radiocomandi **EdgeTX** con schermo a colori. Sei una scintilla rossa in una città dove gli orologi mentono, i mobili ascoltano e una campana può chiederti di ripetere quello che ha appena suonato.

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

<a name="arcade"></a>

## Integrazione nel cabinato

Bad Reflex funziona in un’applicazione host compatibile con Cabinet API v1. L’esportazione include il capitolo 1 e un segmento separato per i capitoli 2 e 3. [Guida all’esportazione e all’integrazione](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Compila, amplia e contribuisci

Dai all’Airone di Vetro Nero un avvertimento più chiaro prima della sua prima ondata. Gioca la parte iniziale e guarda il tuo segnale apparire al momento giusto per la scintilla.

[Prova la tua prima estensione giocabile](../../CONTRIBUTING.md#one-small-change) · [Leggi la guida per contribuire](../../CONTRIBUTING.md)

Bad Reflex di **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Crediti](../../NOTICE.md) · [Altri giochi](https://github.com/DefyGravityFPV/game-portfolio)
