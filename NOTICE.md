# Project and asset notices

**Bad Reflex** was created by DefyGravityFPV / Variable Gravity.

## Standalone game

The [Bad Reflex Free Distribution License 1.0](LICENSE) applies to the standalone project materials to the extent their rights holders can license them. The game includes an accessible **Credits** screen for the original credit. Preserve the license, attribution, and applicable third-party notices when sharing covered materials.

## Arcade cabinet package

The separately generated `dist/arcade-cabinet/bad-reflex/LICENSE.txt` records the source version, Cabinet API version, and generated Lua digest. The current cabinet package identifies Variable Gravity as copyright holder and carries this grant.

> Permission is granted to copy, adapt for cabinet compatibility, and redistribute this package as a free cabinet component of host distributions authorized by Variable Gravity. Include this notice and the Variable Gravity attribution with the package.

The generated notice retains this grant and includes the full Bad Reflex Free Distribution License 1.0. Cabinet hosts may provide the required original title and creator credit in their own accessible **About** or **Credits** screen and accompanying documentation.

## Asset provenance

- The game illustrations and the illustrated scenes in the READMEs use original ImageGen artwork made for Bad Reflex.
- The standalone RF safety screen uses an original ImageGen portrait of the Quiet Warden, cropped and converted to a 128 × 160 bitmap for the radio. [Source artwork](art/quiet-warden.png)
- The standalone chapter menu uses an original ImageGen illustration of the city, cropped to a 136 × 176 radio panel. [Source artwork](art/chapter-menu.png)
- The chapter endings, cabinet signal check, and Undertone Lock use original full-screen ImageGen illustrations, packaged as strips for EdgeTX. [Source artwork](art/backdrops/)
- The shared EdgeTX Games USB template uses the EdgeTX Games Template Free Distribution License 1.0 and credits DefyGravityFPV / Variable Gravity. [Template and license in the game portfolio](https://github.com/DefyGravityFPV/game-portfolio/tree/main/edgetx/TEMPLATES/EdgeTX%20Games)
- The 480 × 320 gameplay and RF safety screenshots were captured through the game's stock Tools launcher in the EdgeTX Companion 3.0 TX15 simulator. [Heron](docs/media/bad-reflex-heron.png) · [Bellmouth](docs/media/bad-reflex-bellmouth.png) · [Cartographer](docs/media/bad-reflex-cartographer.png) · [Quiet Warden](docs/media/bad-reflex-quiet-warden.png)
- The standalone title bitmap contains rendered Franklin Gothic Medium Condensed and Segoe UI lettering. Font files are separate inputs for contributors who regenerate the bitmap. [Microsoft font redistribution FAQ](https://learn.microsoft.com/en-us/typography/fonts/font-faq)
- The Bad Reflex radio glyph subsets are derived from Noto Sans under the SIL Open Font License 1.1. The standalone ZIP carries the same font notices as the source. [Font notices](sd/SCRIPTS/BadReflex/locales/FONT-LICENSES.txt)
- The included voices use original synthesized phoneme scores. The project also synthesizes its scene sounds and gameplay effects. Separately supplied speech files remain subject to their own terms. [Voice generation](tools/prepare-callout-voices.py) · [Sound generation](tools/prepare-scene-audio.py) · [Chapter 2 and 3 audio](tools/prepare-encore-audio.py)
