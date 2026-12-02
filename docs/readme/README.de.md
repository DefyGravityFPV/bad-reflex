<!-- Source README.md SHA256: 6edede6698b350ded23b33f6737f30757d38ff1ec82be7978b9e21c556302b7a -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <strong>Deutsch</strong> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Neueste EdgeTX-ZIP herunterladen](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Auf EdgeTX installieren](#install) · [Steuerung](#controls) · [Geschichte](#story) · [Bosskämpfe](#fights) · [Arcade-Integration](#arcade)

<a name="install"></a>

## Auf EdgeTX spielen

1. [Lade `BadReflex-EdgeTX.zip` herunter](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) und entpacke die Datei.
2. Sichere die SD-Karte deiner Fernsteuerung. Kopiere den entpackten Ordner **SCRIPTS** direkt ins **Stammverzeichnis** der Karte. Führe vorhandene Ordner zusammen, wenn du danach gefragt wirst. Wirf die Karte anschließend sicher aus.
3. Wähle auf deiner Fernsteuerung ein eigenes Modell für das Spiel. Stelle in den **Modelleinstellungen** (**Model Setup**) die **interne HF** (**Internal RF**) und die **externe HF** (**External RF**) auf **Aus** (**Off**).
4. Öffne **SYS → Tools → Bad Reflex** und wähle **Kapitel 1 spielen**.

[Unterstützte Fernsteuerungen und Firmware](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Allgemeine EdgeTX-Einrichtung](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Steuerung

- **Lenke den Funken.** Verwende den Steuerknüppel. Bei einer Fernsteuerung im Modus 2 ist das standardmäßig der rechte Knüppel.
- **Bediene die Menüs.** Verwende das Drehrad oder lenke den Steuerknüppel leicht aus. Bestätige mit **Enter** oder dem angezeigten Federschalter.
- **Pausiere oder gehe zurück.** Drücke **RTN**.
- **Spiele Noten in Kapitel 2 und 3.** Lege den entsprechenden Schalter zum Spielen ganz nach unten und dann ganz nach oben, um ihn wieder zu aktivieren. Bei einer serienmäßigen TX15 entsprechen **SA–SD** den Spuren **1–4**.

Unter **Kapitel 2 und 3 → Signalsteuerung** kannst du üben. Beim Glockenmaul betätigst du den Schalter, wenn die Mitte der Note die Trefferlinie erreicht. Steuere in Kapitel 3 in den Ring und betätige den Schalter bei **JETZT** (**PLAY NOW**). [Schalterbelegung deiner Fernsteuerung](../RADIO_COMPATIBILITY.md#four-signal-lanes)

### Hilfe zur Fernsteuerung

- **Bad Reflex fehlt unter Tools.** Prüfe, ob `SCRIPTS/TOOLS/Bad Reflex.lua` auf der SD-Karte vorhanden ist. Kopiere den gesamten Ordner **SCRIPTS**, damit das Spiel seine Dateien findet.
- **Der Funke driftet oder reagiert auf den falschen Knüppel.** Öffne **Steuerung** (**Input Setup**). Wähle bei Drift **Mitte kalibrieren** (**Calibrate center**) oder ändere die Steuerachsen unter **Steuerung X** (**Steer X**) und **Steuerung Y** (**Steer Y**).
- **Der Stille Wächter meldet ein HF-Problem.** Drücke **RTN**, schalte beide HF-Module in den **Modelleinstellungen** aus und öffne Bad Reflex erneut.

![Der Stille Wächter sperrt das Spiel bei eingeschalteter externer HF und zeigt, welche beiden Einstellungen auf Aus stehen müssen](../media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## Das letzte Licht

![Der Reiher aus Schwarzglas trägt eine leuchtende Sicherung über die verwinkelten Dächer der Stadt](../media/readme-cover.webp)

*In der ganzen Stadt gingen die Lichter aus. Nur ein Schild leuchtete weiter.*

**Bad Reflex** ist ein sonderbares kleines Spiel voller Bosskämpfe für **EdgeTX**-Fernsteuerungen mit Farbdisplay. Du spielst einen roten Funken in einer Stadt, in der die Uhren lügen, die Möbel lauschen und eine Glocke dich auffordert, ihr etwas nachzuspielen.

Der Reiher aus Schwarzglas stiehlt die letzte Sicherung der Stadt. In das Messing ist eine Zimmernummer geritzt. Sobald du die Sicherung ablegst, tickt sie.

### Zimmer Null

Der Nachtportier schiebt einen Schlüssel über den Tresen. Unter dem Dielenboden erklingt ein einzelner Ton.

![Der Nachtportier mit seinem Schlüsselschild als Gesicht schiebt einem roten Funken einen Messingschlüssel über den Hoteltresen](../media/readme-room-zero.webp)

### Das überflutete Fundbüro

Jemand hat den Sonnenaufgang als vermisst abgelegt. Auf dem Abholschein steht Bahnsteig minus eins. Der letzte Zug fährt nach gestern.

![Ein überfluteter Gang im Fundbüro mit Treppen und herabhängenden Abholmarken](../media/readme-flood.webp)

### Amt für Morgenrot

Über der Stadt probt jemand einen Sonnenaufgang. Die Sonne auf der Bühne besteht aus Messing und Folie.

![Samtvorhänge und schiefes Gerüst umrahmen eine riesige goldene Bühnensonne](../media/readme-backstage.webp)

### Die Stunde ohne Ende

Der Morgen kehrt zurück. Jede Uhr wiederholt dieselbe Sekunde. Unter der Straße läutet eine gesprungene Glocke mit vier Stimmen und wartet auf Antwort.

![Ein gezackter, leuchtender Riss zieht sich über das bronzene Gesicht des Glockenmauls](../media/chapter2-bellmouth.webp)

### Die Stadt in der Sicherung

Der Portier bricht die Sicherung auf. Darin steckt eine Stadt, kleiner als ein Zimmer. Auf den Balkonen wissen die Leute schon, wann sie klatschen müssen.

![Eine verhüllte Gestalt wartet auf einer Bühne unter Balkonen voller kleiner leuchtender Augen](../media/chapter3-audience.webp)

<a name="fights"></a>

## Erkenne die Warnzeichen

Es gibt **27 unterschiedliche Bosskämpfe, neun pro Kapitel**. Ohne Wiederholungen dauert jedes Kapitel **etwa fünf Minuten**. Zu Beginn jedes Kampfs kannst du den Trick des Bosses kennenlernen. Drei Treffer beenden den Versuch. Beim Wiederholen bleibt das Muster gleich, und deine bisherigen Siege bleiben gespeichert.

Besiege alle neun Bosse in Kapitel 1, um Kapitel 2 freizuschalten. Schließe Kapitel 2 ab, um Kapitel 3 freizuschalten. Abgeschlossene Kapitel kannst du erneut spielen. Wenn du ein Kapitel vorzeitig verlässt, bleiben deine Siege gespeichert, und du kannst den zuletzt erreichten Bosskampf von vorn beginnen.

- **Das letzte Licht.** Folge den wandernden blauen Lücken, weiche den roten Angriffswellen aus und bleib in den leuchtenden Kreisen, bis der Funke zuschlägt. Die Ladung bleibt erhalten, wenn du aus dem Kreis treten musst. Ein Schloss zeigt an, dass eine rote Platte stillsteht. Wenn die Falsche Sonne aufgeht, zeigen dir der Pfeil am Rand und der Countdown, woher der Schatten kommt und wann er sich bewegt.
- **Die Stunde ohne Ende.** Vier Spuren spielen eine unheimliche Melodie. Manche Töne sind Rufe, andere spielst du selbst. Auch manche Pausen gehören dazu. Die Witwe verlangt ein Echo. Die Uhr will es manchmal rückwärts hören.
- **Die Stadt in der Sicherung.** Eine Hand steuert durch schiefe Durchgänge und bewegliche Ringe. Die andere gibt ein einzelnes Signal, sobald sich die Markierung öffnet. In manchen Räumen musst du stillhalten, während sich ringsum alles neu anordnet.

![Der Reiher über einem dunklen Dach mit herabfallenden Rauten, drei Ladekreisen und einem roten Funken](../media/bad-reflex-heron.png)

| Kapitel 2 · Das Glockenmaul | Kapitel 3 · Der Kartograf der Zähne |
| --- | --- |
| ![Eine Note liegt mittig auf der Trefferlinie einer von vier farbigen Spuren. Darunter stehen die festen Schalterbezeichnungen SA–SD.](../media/bad-reflex-bellmouth.png) | ![Der rote Funke in einer schiefen Gasse unter einem riesigen Kiefer mit der Aufforderung, durch die Lücke zu steuern](../media/bad-reflex-cartographer.png) |

*Spielaufnahmen aus dem TX15-Simulator.*

<a name="arcade"></a>

## Arcade-Integration

Bad Reflex läuft in einer kompatiblen Host-Anwendung mit Cabinet API v1. Der Export enthält Kapitel 1 und ein separates Segment für Kapitel 2 und 3. [Anleitung für Export und Integration](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Bauen, erweitern und beitragen

Gib dem Reiher aus Schwarzglas vor seiner ersten Angriffswelle ein deutlicheres Warnzeichen. Spiele den Anfang und sieh nach, wie dein Hinweis genau dann erscheint, wenn der Funke ihn braucht.

[Probiere deine erste spielbare Erweiterung aus](../../CONTRIBUTING.md#one-small-change) · [Lies den Leitfaden für Mitwirkende](../../CONTRIBUTING.md)

Bad Reflex von **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Mitwirkende und Hinweise](../../NOTICE.md) · [Weitere Spiele](https://github.com/DefyGravityFPV/game-portfolio)
