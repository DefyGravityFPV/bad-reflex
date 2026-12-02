# EdgeTX radio profiles

[Bad Reflex](../README.md) · [Contributor checks](../CONTRIBUTING.md#baseline)

Bad Reflex uses the stock **SYS → Tools** launcher on color-screen EdgeTX radios. Use the firmware and SD contents for the exact transmitter target and a dedicated game model with **Internal RF** and **External RF** off.

## Firmware floors and stock confirm controls

The steering stick or wheel moves through menus. Enter, the wheel click, or the spring shortcut shown on-screen works as **OK**. RTN retains its stock back and exit behavior. The table lists the launcher’s minimum firmware and the preferred shortcut on a stock profile. Custom switch hardware and settings can affect shortcut availability.

The standalone launcher checks your EdgeTX version before loading the game. If the firmware is below your radio’s minimum or its release cannot be verified, the screen shows the required version. Press **RTN** to return to EdgeTX Tools.

| Radio | EdgeTX target | LCD | Firmware floor | Stock action shortcut |
| --- | --- | --- | --- | --- |
| RadioMaster TX15 / TX15 Max | `tx15` | 480 × 320 | 2.12.3 | SF |
| RadioMaster TX16S MK3 / MK3 Max | `tx16smk3` | 800 × 480 | 2.12.3 | SH |
| RadioMaster GX15 / GX15 Max | `gx15` | 480 × 320 | 2.12.4 | SH |
| RadioMaster GX10 / GX10 Max | `gx10` | 320 × 240 | 2.12.6 | SH |
| Jumper T15 Pro | `t15pro` | 480 × 320 | 2.12.3 | SF |
| Jumper T15-H7 | `t15h7` | 480 × 320 | 2.12.5 | SF |
| Jumper T18-H7 | `t18h7` | 480 × 272 | 2.12.5 | SH |
| Jumper T22 | `t22` | 480 × 320 | 2.12.3 | SH |
| FlySky PA01 | `pa01` | 320 × 240 | 2.12.3 | SF |
| FlySky ST16 | `st16` | 480 × 320 | 2.12.3 | SH |
| iFlight Commando 14 | `c14` | 480 × 272 | 2.12.3 | Stock OK / Enter |
| HelloRadioSky V12 | `v12` | 320 × 240 | 2.12.3 | SD |
| HelloRadioSky V15 | `v15` | 480 × 272 | 2.12.5 | SF |
| Senduwing H17 | `h17` | 480 × 272 | 2.12.5 | SH |

The 2.12.3 baseline incorporates the color Lua bitmap fixes. EdgeTX 2.12.4 restores support for production GX15 hardware. The 2.12.5 and 2.12.6 floors cover the additional transmitter targets. The original TX16S and TX16S Mark II, original Jumper T15 and T18, and monochrome radios are outside this target list. [Supported radios](https://edgetx.org/supportedradios/) · [EdgeTX 2.12.3](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.3) · [2.12.4](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.4) · [2.12.5](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.5) · [2.12.6](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.6)

## Radio safety

Choose a dedicated game model with both RF modules off. If the Quiet Warden blocks the door, press **RTN** to leave the game. In **Model Setup**, set **Internal RF** and **External RF** to **Off**. Then reopen Bad Reflex from **Tools**.

The standalone launcher requires confirmation that both modules are off before play. It rechecks during the session, including when you resume from pause. An unreadable status blocks play and leaves **RTN** available. Bad Reflex reads these settings. You change them in EdgeTX.

## Steering and calibration

On firmware that reports the stick mode, the default mapping follows the physical right stick. EdgeTX 2.12 has no `getStickMode()` API, so the launcher starts with the Mode 2 mapping. For the other modes use **Input Setup** to set **Steer X** and **Steer Y**. The game keeps your saved mapping.

| Physical mode | Right X | Right Y |
| --- | --- | --- |
| 1 | AIL | THR |
| 2 | AIL | ELE |
| 3 | RUD | THR |
| 4 | RUD | ELE |

Center the steering sticks for **Calibrate center**. The preview lets you confirm the axes and deadband before choosing **Start**. Use Enter and RTN for the entire menu, pause, resume, retry, and exit flow. [EdgeTX stick-mode API](https://luadoc.edgetx.org/dev/api-reference/radio-hardware/get-stick-mode/)

## Four signal lanes

Open **Chapters 2 + 3 → Signal Controls** to practice the Undertone Lock before the chapters unlock. Beat all nine bosses in Chapter 1 to unlock Chapter 2, then beat Chapter 2 to unlock Chapter 3. The lock appears under **Check the Signals** when you select an unlocked chapter, before rehearsal or the story resumes.

1. **Signal Controls**, Chapter 2, and Chapter 3 go straight to the four-switch check. For steering calibration, use **Input Setup → Calibrate center**.
2. Start with all four switches fully up. Play lanes **1–4** in the shown order. Flip the highlighted switch fully down to hear its note and light its lane, then return it fully up. The lock gives feedback if you move out of order so you can try that step again.
3. The chapter begins after the fourth switch returns fully up. At chapter entry, use the on-screen **Skip Tuning** control to move past the lock. **RTN** returns to chapter select. Chapter 2 uses the switches for every note. Chapter 3 adds steering while you play the same switches.

| Standalone radio | Lane 1 | Lane 2 | Lane 3 | Lane 4 |
| --- | --- | --- | --- | --- |
| RadioMaster TX15/Max, TX16S MK3/Max and GX15/Max with stock switches | **SA** | **SB** | **SC** | **SD** |
| RadioMaster GX10/Max with stock switches | **SB** | **SC** | **SE** | **SF** |
| HelloRadioSky V15 and Senduwing H17 with stock switches | **SA** | **SB** | **SC** | **SD** |
| Jumper T15 Pro, T15-H7, T18-H7 and T22 with stock switches | **SA** | **SB** | **SC** | **SD** |
| Other supported targets or custom layouts | First eligible | Second eligible | Third eligible | Fourth eligible |

Bad Reflex assigns the first four maintained two- or three-position switches in name order from **SA** through **SL**. The GX10's factory **SA** and **SD** controls spring back, so its lanes use **SB**, **SC**, **SE** and **SF**. On a three-position switch, go past the center to the physical down stop to play the note and to the physical up stop to rearm it. Keep the switches still during a rest. [EdgeTX switch positions](https://github.com/EdgeTX/edgetx/blob/v2.12.6/radio/src/mixer.cpp#L312-L320) · [TX15 manual](https://cdn.shopify.com/s/files/1/0701/8066/7584/files/TX15_manual_V1.5_bee3e99d-7e1e-4d5b-bbe6-d559712e03cd.pdf?v=1789608956) · [TX16S MK3 manual](https://cdn.shopify.com/s/files/1/0701/8066/7584/files/TX16SMK3_manual_1.8.pdf?v=1789608956) · [GX15 manual](https://cdn.shopify.com/s/files/1/0701/8066/7584/files/GX15_manual_1.1.pdf?v=1786431204) · [GX10 manual](https://cdn.shopify.com/s/files/1/0701/8066/7584/files/GX10_manual_1.0.pdf?v=1794282255)

EdgeTX lists **SA–SD** as three-position on the V15. On the H17, **SA** and **SD** are maintained two-position switches and **SB** and **SC** are three-position. On the T22, **SA** and **SB** are maintained two-position switches and **SC** and **SD** are three-position. Check **Signal Controls** to see the bank reported by your radio's configuration. [EdgeTX 2.12.5 V15 defaults](https://github.com/EdgeTX/edgetx/blob/v2.12.5/radio/util/hw_defs/switch_config.py#L158-L172) · [Jumper and H17 defaults](https://github.com/EdgeTX/edgetx/blob/v2.12.5/radio/util/hw_defs/switch_config.py#L419-L498)

Stock HelloRadioSky V12 and FlySky PA01 have three maintained switches each. **SA** has two positions, **SB** and **SC** have three, and **SD** springs back. These stock configurations play Chapter 1. Any supported radio with at least four eligible switches can play all three chapters. [EdgeTX 2.12.3 PA01 and V12 defaults](https://github.com/EdgeTX/edgetx/blob/v2.12.3/radio/util/hw_defs/switch_config.py#L114-L157) · [FlySky PA01 manual and quick start guide](https://www.flysky-cn.com/pa01downloads) · [EdgeTX switch metadata](https://luadoc.edgetx.org/latest/api-reference/switches/get-switch-info/)

## Checking a controller

Run the [packaged contributor checks](../CONTRIBUTING.md#baseline) with Lua 5.3. The radio fixtures exercise launch at each firmware floor, refusal below it or with unverifiable firmware, and RF blocking when either module is on or unreadable. They also check a live RF change, a refused resume, the stock exit control, and rendered bounds. The cabinet smoke drives neutral and full normalized axes, one action edge, a host-held pause, and a clean host re-entry.

The standalone game runs as an EdgeTX Tools script. Companion exercises a radio firmware simulator. A native radio cabinet host owns its firmware and RF checks. Cabinet hosts map XInput gamepads, configured USB/HID radios and joysticks, keyboards, and their own switches to the cabinet controls.

## Play with a USB transmitter on Windows

Grand Theft Drone’s campaign-capable cabinet plays all 27 bosses across three chapters. Earlier host builds play the nine Chapter 1 bosses. A Mode 2 RadioMaster TX15 or TX15 Max can use the host’s TX-15 preset.

1. The Bad Reflex ZIP includes the portfolio model, menu descriptions, license, and picture. Merge `TEMPLATES` and `IMAGES` into the SD card and create a fresh model from **Manage Models → New Model → EdgeTX Games**. An existing model keeps the mixes it had when it was created. [Shared EdgeTX setup](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md#play-over-usb-on-windows)
2. Select the new model, verify both RF modules are off, and set **Model Setup → USB Joystick** to **Classic**. Choose **USB Joystick** when plugging in the radio. In `joy.cpl`, check the sticks and the switch buttons below. Each three-position switch lights neither button at center. [EdgeTX USB Joystick mode](https://manual.edgetx.org/color-radios/model-settings/model-setup/usb-joystick)
3. Open PowerShell in the extracted Grand Theft Drone Windows folder and launch the matching TX-15 preset.

```powershell
.\GrandTheftDrone.exe --radio tx15
```

| TX15 switch | EdgeTX channels, up/down | Windows buttons, up/down |
| --- | --- | --- |
| SA | 9 / 10 | 1 / 2 |
| SB | 11 / 12 | 3 / 4 |
| SC | 13 / 14 | 5 / 6 |
| SD | 15 / 16 | 7 / 8 |
| SE | 17 / 18 | 9 / 10 |
| SF | 19 / 20 | 11 / 12 |

The first Windows joystick slot is `0`. Add `--joystick 1` if the radio is in the second slot. Open **Bad Reflex** from the arcade, steer the spark with the right stick, and tap **SF** to open, start, or retry. Hold **SF** or press **Esc** to return from the cabinet. If you use another transmitter or model, the host’s `--joystick`, `--axes`, and `--buttons` options map the outputs you see in `joy.cpl`. With a manual mapping, release the assigned action button before reconnecting the USB cable. The host can interpret a held button on reconnection as a new press. [Grand Theft Drone USB preset and manual mapping](https://github.com/DefyGravityFPV/grand-theft-drone/blob/main/docs/PLAY.md#use-a-real-edgetx-radio-over-usb) · [EdgeTX Windows joystick mapping](https://manual.edgetx.org/edgetx-how-to/joystick-mapping-information-for-game-developers#windows-multimedia)

The TX-15 preset opens Chapters 2 and 3 with the Undertone Lock switch check. For radio or USB cabinet play, calibrate or remap the stick through the host. **SA**, **SB**, **SC** and **SD** play lanes **1**, **2**, **3** and **4**. Flip a switch fully down once to play its note, then fully up to rearm it. The right stick steers in Chapter 3.

With an Xbox-compatible controller, use the **D-pad** or left stick for signals, and steer with the right stick in Chapter 3. Release the D-pad or center the left stick between notes. With a keyboard, use **J**, **I**, **K** and **L** for lanes **1**, **2**, **3** and **4**. **A** or **RT** opens, starts, or retries on an Xbox-compatible controller. **B**, **LT**, or **Menu** returns from the cabinet.

The full three-chapter game also runs on the radio or in EdgeTX Companion on Windows. Companion can map a USB transmitter in its simulator controls. [Check the full game in Companion](../CONTRIBUTING.md#check-normal-play-in-companion)

## Language and memory

Bad Reflex reads the EdgeTX menu language on launch. It loads one catalog and one glyph set on demand. If either is missing or the radio lacks free memory at launch, it uses English. When image bands cannot be loaded, the game still draws the scene or warning with live text and simpler graphics. [EdgeTX radio language API](https://luadoc.edgetx.org/dev/api-reference/system/get-general-settings/)

The packaged checks cover Simplified and Traditional Chinese, 320 × 240 layout, missing locale data, repeated draws, and a modeled 179 KiB low-memory launch. The offscreen Companion checks exercise the transmitter framebuffer and script behavior. Radio heap headroom and playability on physical handsets still require hardware verification.
