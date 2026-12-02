<p align="center">
  <strong>English</strong> · <a href="docs/readme/README.es.md">Español</a> · <a href="docs/readme/README.fr.md">Français</a> · <a href="docs/readme/README.de.md">Deutsch</a> · <a href="docs/readme/README.it.md">Italiano</a> · <a href="docs/readme/README.pt-BR.md">Português (Brasil)</a> · <a href="docs/readme/README.pl.md">Polski</a>
  <br>
  <a href="docs/readme/README.ru.md">Русский</a> · <a href="docs/readme/README.uk.md">Українська</a> · <a href="docs/readme/README.ja.md">日本語</a> · <a href="docs/readme/README.ko.md">한국어</a> · <a href="docs/readme/README.zh-Hans.md">简体中文</a> · <a href="docs/readme/README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Download the latest EdgeTX ZIP](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Install on EdgeTX](#install) · [Radio controls](#controls) · [Story](#story) · [Boss fights](#fights) · [Arcade Cabinet Integration](#arcade)

<a name="install"></a>

## Play on EdgeTX

1. [Download `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) and unzip it.
2. Back up your radio’s SD card. Copy the extracted **SCRIPTS** folder to the **root** of the card, merge folders if prompted, then eject the card safely.
3. On the radio, select a dedicated game model with **Internal RF** and **External RF** set to **Off** in **Model Setup**.
4. Open **SYS → Tools → Bad Reflex** and choose **Start Chapter 1**.

[Supported radios and firmware](docs/RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Shared EdgeTX setup](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Radio controls

- **Steer the spark.** Use the steering stick. On a Mode 2 radio, it defaults to the right stick.
- **Use menus.** Turn the wheel or nudge the steering stick. Press **Enter** or use the spring switch shown on screen to select.
- **Pause or go back.** Press **RTN**.
- **Play notes in Chapters 2 and 3.** Flip the indicated switch fully down to play and fully up to rearm. On a stock TX15, **SA–SD** play lanes **1–4**.

You can practice under **Chapters 2 + 3 → Signal Controls**. In the Bellmouth, flip when the note’s center reaches the strike line. In Chapter 3, steer into the ring and flip at **PLAY NOW**. [Find the switch bank for your radio](docs/RADIO_COMPATIBILITY.md#four-signal-lanes)

### Radio help

- **Bad Reflex is missing from Tools.** Check for `SCRIPTS/TOOLS/Bad Reflex.lua` on the SD card. Copy the whole **SCRIPTS** folder so the game can find its assets.
- **The spark drifts or moves with the wrong stick.** Open **Input Setup**. Use **Calibrate center** for drift or **Steer X** and **Steer Y** to change the steering axes.
- **The Quiet Warden reports an RF problem.** Press **RTN**, turn both RF modules off in **Model Setup**, then reopen Bad Reflex.

![The Quiet Warden blocks play while External RF is on and shows both settings that must be Off](docs/media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## The last light

![The Black Glass Heron carries a glowing fuse over the city's tangled rooftops](docs/media/readme-cover.webp)

*Every light in town went out. One sign stayed on.*

**Bad Reflex** is a strange little boss game for color **EdgeTX** radios. You play a red spark in a city where the clocks lie, the furniture listens, and a bell can ask you to play it back.

The Black Glass Heron steals the city’s last fuse. There’s a room number scratched into the brass. It ticks when you put it down.

### Room Zero

The Night Clerk slides a key across the counter. Something beneath the floor rings once.

![The key-faced Night Clerk slides a brass key across a hotel counter toward a red spark](docs/media/readme-room-zero.webp)

### Flooded Lost & Found

Someone has filed the sunrise under Missing. The claim ticket says Platform Minus One. The last train goes to yesterday.

![A flooded passage in the Lost & Found with stairways and hanging claim tags](docs/media/readme-flood.webp)

### Department of Dawn

Above the city, someone is rehearsing a sunrise. The one onstage is made of brass and foil.

![Velvet curtains and crooked scaffolding frame an enormous gold stage sun](docs/media/readme-backstage.webp)

### The hour that wouldn't end

Morning comes back. Every clock repeats the same second. Below the street, a split bell rings in four voices and waits for an answer.

![A jagged glowing split runs down the Bellmouth's bronze face](docs/media/chapter2-bellmouth.webp)

### The city inside the fuse

The Clerk cracks the fuse open. There’s a city inside it, smaller than a room. The people in its balconies already know when to applaud.

![A veiled figure waits onstage beneath balconies full of small glowing eyes](docs/media/chapter3-audience.webp)

<a name="fights"></a>

## Read the tells

There are **27 distinct boss encounters, nine per chapter**, paced for about **five minutes per chapter** on a clear run. Every boss opens with a chance to learn its trick. Three hits end the attempt. A retry gives you the same pattern and keeps earlier wins.

Beat all nine bosses in Chapter 1 to unlock Chapter 2. Clear Chapter 2 to unlock Chapter 3. You can replay a completed chapter. If you leave partway through a chapter, your wins are saved and you can restart the last boss you reached.

- **The Last Light.** Follow the blue openings as they move, dodge the red sweeps, and hold inside the lit circles until the spark strikes. You keep the charge if you need to step out. A padlock means a red plate stays put. When the False Sun rises, the edge arrow and countdown tell you where and when the shadow is coming.
- **The Hour That Wouldn’t End.** Four lanes make an uneasy tune. Some notes are calls, some are yours to play, and some silences are part of the score. The Widow asks for an echo. The clock sometimes wants it backward.
- **The City Inside the Fuse.** One hand steers through crooked openings and moving rings. The other sends one signal when the mark opens. Some rooms ask you to hold still while everything around you rearranges itself.

![The Heron above a dark rooftop, with descending diamond hazards, three charge circles, and a red spark](docs/media/bad-reflex-heron.png)

| Chapter 2 · The Bellmouth | Chapter 3 · The Cartographer of Teeth |
| --- | --- |
| ![A note centered on the strike line in one of four colored lanes, with fixed switch labels SA–SD below.](docs/media/bad-reflex-bellmouth.png) | ![The red spark in a crooked street beneath a giant jaw, with a prompt to steer through the gap](docs/media/bad-reflex-cartographer.png) |

*TX15 simulator captures.*

<a name="arcade"></a>

## Arcade Cabinet Integration

Bad Reflex runs inside a compatible Cabinet API v1 host. The export provides Chapter 1 and a separate segment for Chapters 2 and 3. [Export and integration guide](CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Build, extend, and contribute

Give the Black Glass Heron a clearer warning before its first wave. Play through the opening and see your new cue where the spark needs it.

[Try your first playable extension](CONTRIBUTING.md#one-small-change) · [Read the contributor guide](CONTRIBUTING.md)

Bad Reflex by **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](LICENSE) · [Credits](NOTICE.md) · [More games](https://github.com/DefyGravityFPV/game-portfolio)
