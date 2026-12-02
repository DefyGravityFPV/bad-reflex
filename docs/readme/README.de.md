<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <strong>Deutsch</strong> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![Der Reiher aus Schwarzglas trägt eine leuchtende Sicherung über die verwinkelten Dächer der Stadt](../media/readme-cover.webp)

*In der ganzen Stadt gingen die Lichter aus. Nur ein Schild leuchtete weiter.*

**Bad Reflex** ist ein sonderbares kleines Spiel voller Bosskämpfe für **EdgeTX**-Fernsteuerungen mit Farbdisplay. Du spielst einen roten Funken in einer Stadt, in der die Uhren lügen, die Möbel lauschen und eine Glocke dich auffordert, ihr etwas nachzuspielen.

[Folge der Sicherung](#story) · [Erkenne die Warnzeichen](#fights) · [Auf EdgeTX spielen](#install) · [Bauen, erweitern und beitragen](#contribute) · [Weitere Spiele](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## Das letzte Licht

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

### Deine ersten Töne

1. Das **Unterton-Schloss** beginnt in Kapitel 2 und 3 mit den vier Schaltern. Dasselbe gilt für die **Signalsteuerung**.
2. Spiele die vier Noten in der Reihenfolge ihrer Nummern. Auf der TX15 spielen **SA**, **SB**, **SC** und **SD** die Spuren **1–4**, auch mit dem TX-15-USB-Profil in Grand Theft Drone unter Windows. Lege jeden Schalter zum Spielen ganz nach unten und danach ganz nach oben. Unter **Kapitel 2 und 3 → Signalsteuerung** kannst du vor der Freischaltung üben. Beim Kapitelstart kommst du mit **Abstimmung überspringen** direkt am Schloss vorbei.
3. Bei der Probe mit dem Glockenmaul steht **BEOBACHTE** auf dem Display, während es vorspielt. Wenn du dran bist, betätige den Schalter für die Spur der Note, sobald ihre Mitte die Trefferlinie kreuzt. Ein etwas zu frühes oder zu spätes Schalten zählt ebenfalls.
4. Lass die Bedienelemente während einer Pause in Ruhe. Wenn du einen Ton verpasst, schau dir dieselbe Tonfolge noch einmal an. Die erste Tonfolge ist zum Üben da.

[Die Steuerung für deine Fernsteuerung finden](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## Auf EdgeTX spielen

1. Hol dir die [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases). Sichere die SD-Karte deiner Fernsteuerung und kopiere den Ordner **SCRIPTS** aus der ZIP-Datei auf die Karte. Wirf die Karte anschließend sicher aus.
2. Wähle auf deiner Fernsteuerung ein Spielmodell. Stelle in den **Modelleinstellungen** (**Model Setup**) die **interne HF** (**Internal RF**) und die **externe HF** (**External RF**) auf **Aus** (**Off**). [Allgemeine EdgeTX-Einrichtung](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. Öffne **SYS → Tools → Bad Reflex**. Wähle **Kapitel 1 spielen** oder **Kapitel 1 fortsetzen**. Unter **Kapitel 2 und 3** siehst du, wie du die Kapitel freischaltest, und kannst freigeschaltete Kapitel spielen. Die Szenen wechseln automatisch.

<details>
<summary>Hilfe zu Fernsteuerung und Bedienung</summary>

- Navigiere mit dem Steuerknüppel oder Drehrad durch die Menüs. Bestätige mit **Enter** oder dem angezeigten Federschalter. **RTN** pausiert den Kampf. Folge der Anzeige, um fortzusetzen, zurückzugehen oder den Kampf zu wiederholen.
- Wenn der Funke von selbst abdriftet, öffne **Steuerung** und bring den Steuerknüppel in die Mitte.
- Kann der Stille Wächter deinen Spielstand nicht prüfen, wähle **RESET PRÜFEN**, um zu sehen, was gelöscht würde. Drücke auf der folgenden Seite **Enter**, um zu bestätigen. Ist eine geprüfte Sicherung vorhanden, kannst du sie wiederherstellen, indem du **RTN** drückst und das Spiel erneut öffnest.
- Fehlt das Spiel unter **Tools**, prüfe, ob der Ordner **SCRIPTS** direkt im Stammverzeichnis der SD-Karte liegt. [Unterstützte EdgeTX-Fernsteuerungen](../RADIO_COMPATIBILITY.md)
- Der aktualisierte Arcade-Automat in Grand Theft Drone enthält alle drei Kapitel und speichert, welchen Boss du zuletzt erreicht hast. Unter Windows kannst du eine USB-Fernsteuerung verwenden. Ältere Automatenversionen enthalten Kapitel 1. [USB-Fernsteuerung einrichten](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![Der Stille Wächter sperrt das Spiel bei eingeschalteter externer HF und zeigt, welche beiden Einstellungen auf Aus stehen müssen](../media/bad-reflex-quiet-warden.png)

</details>

Das eigenständige Spiel übernimmt beim Start die Menüsprache der Fernsteuerung. Die Bildschirmtexte gibt es auf Englisch, Spanisch, Französisch, Deutsch, brasilianischem Portugiesisch, Italienisch, Polnisch, Russisch, Ukrainisch, Japanisch, Koreanisch, Chinesisch in Kurzzeichen und Chinesisch in Langzeichen. Wenn die eingestellte Sprache nicht unterstützt wird oder nicht genug Speicher für die Übersetzung vorhanden ist, verwendet das Spiel Englisch. Die geflüsterten Zurufe und der Arcade-Automat sind auf Englisch.

<a name="contribute"></a>

## Bauen, erweitern und beitragen

Gib dem Reiher aus Schwarzglas vor seiner ersten Angriffswelle ein deutlicheres Warnzeichen. Spiele den Anfang und sieh nach, wie dein Hinweis genau dann erscheint, wenn der Funke ihn braucht.

[Probiere deine erste spielbare Erweiterung aus](../../CONTRIBUTING.md#one-small-change) · [Lies den Leitfaden für Mitwirkende](../../CONTRIBUTING.md)

Bad Reflex von **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Mitwirkende und Hinweise](../../NOTICE.md)
