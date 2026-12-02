# Build and contribute

[Bad Reflex](README.md) · [Baseline](#baseline) · [First playable extension](#one-small-change) · [Cabinet export](#export-the-arcade-cabinet) · [Git workflow](#git-workflow)

Start from the repository root, where `README.md` and `tools/` are visible. The build packages the supplied Lua, bitmaps, and audio. See the [project notices](NOTICE.md) for the terms that apply.

## Requirements

- Windows with Windows PowerShell 5.1 or PowerShell 7. Packaging uses the Windows/.NET tools already available to the scripts. It does not fetch dependencies.
- A [Lua 5.3](https://www.lua.org/versions.html#5.3) interpreter for the smoke and replay tests. The verified interpreter was Lua 5.3.6. Put `lua5.3.exe` or `lua.exe` on `PATH`, or set `$lua` to the full path of your 5.3 executable before running the baseline.
- [EdgeTX Companion](https://edgetx.org/getedgetx/) for an optional interactive check. The tested configuration is Companion 3.0 with the TX15 simulator.

Use Git for branch and pull request work. The build and verification commands also work from an archive of the source tree. Art and audio preparation tools are optional for ordinary Lua changes.

## Baseline

Run this before editing. Use **`-NoDeploy`** on every development build.

```powershell
if (!$lua) {
    $lua = (Get-Command lua5.3,lua -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1).Source
}
if (!$lua) { throw 'Set $lua to the full path of your Lua 5.3 executable.' }
.\tools\check-contribution.ps1 -LuaPath $lua
```

The runner calls `tools/build.ps1 -NoDeploy`, runs the Lua tests and strict README translation check, then installs the actual ZIP into a fresh local SD fixture and runs the launcher and replay from that install. The package build derives strips from the title, story panels, and Quiet Warden portrait so EdgeTX can paint and release one strip at a time. GitHub's **Contribution check** runs this same command on a clean Windows checkout.

| Output | What to expect |
| --- | --- |
| `dist/BadReflex-EdgeTX.zip` | Verified standalone Tools package with generated audio and the shared EdgeTX Games USB template, picture, and license |
| `dist/arcade-cabinet/bad-reflex/` | Cabinet API v1 with `arcade.lua`, `segments/encore.lua`, `LICENSE.txt`, and `media/` |
| `.build/sd-check-*/sd/` | A fresh SD fixture with the game installed through the stock installer |
| Headless tests | Launcher, radio profiles, ordered control tuning, display, replay, and cabinet smoke. Chapter fixtures exercise reaction-delayed runs using only the cues a player sees. |

## One small change

Add a more specific telegraph to the Black Glass Heron’s first attack. In [`sd/SCRIPTS/BadReflex/fight.lua`](sd/SCRIPTS/BadReflex/fight.lua), find the `stairs` room descriptor and change its `callout` from `FOLLOW THE OPEN STEPS` to `STAY BETWEEN THE BLUE LINES`. Leave the room and encounter IDs, ordering, and timings as they are. The shared [`view.lua`](sd/SCRIPTS/BadReflex/view.lua) draws the current callout and the blue borders of the safe strip. Check both the warning and the path it describes if you make a larger pattern change.

```powershell
.\tools\check-contribution.ps1 -LuaPath $lua -ExpectedTelegraph 'STAY BETWEEN THE BLUE LINES'
```

This rebuilds the standalone ZIP and cabinet from the shared rules. Look for `Installed launcher drew the expected Heron telegraph.` and `Exported cabinet drew the expected Heron telegraph.` The checks advance the installed **Tools** launcher and the cabinet host session into the real Heron fight, then check the displayed text. Try the same cue in [Companion](#check-normal-play-in-companion).

## Install and test the ZIP in isolation

Keep the same shell so `$lua` is set. This uses a new local SD fixture. The marker is local test data. The regular installer verifies the package, writes the game files, and checks their hashes.

```powershell
$project = (Get-Location).ProviderPath
$trial = Join-Path $project ('.build\sd-check-' + [guid]::NewGuid().ToString('N'))
$sd = Join-Path $trial 'sd'
[void](New-Item -ItemType Directory -Path $sd -Force)
Set-Content -LiteralPath (Join-Path $sd 'edgetx.sdcard.version') -Value '3.0.0' -Encoding Ascii
.\tools\install-edgetx.cmd -SdRoot $sd -NoEject
if ($LASTEXITCODE -ne 0) { throw 'Isolated install failed.' }

Push-Location -LiteralPath $trial
try {
    & $lua (Join-Path $project 'tools\launcher-smoke.lua')
    if ($LASTEXITCODE -ne 0) { throw 'Installed launcher smoke failed.' }
    & $lua (Join-Path $project 'tools\replay.lua')
    if ($LASTEXITCODE -ne 0) { throw 'Installed replay failed.' }
} finally {
    Pop-Location
}
```

Expect an install confirmation and the same launcher and replay results as the baseline. Those checks run against the files just installed from the ZIP.

The player build downloads the latest EdgeTX Games template ZIP from the portfolio main branch and includes its model, license, menu descriptions, and picture. The contributor baseline checks the installed files against the same archive and verifies the required stick and switch mixes. For an offline build or to test a portfolio change before publication, pass `-TemplateZip <path>` to `tools/build.ps1` or `tools/check-contribution.ps1`. Use a new model and check every endpoint in the radio's **Channel Monitor**, then check the USB buttons in `joy.cpl` during a hardware pass. [Shared template source](https://github.com/DefyGravityFPV/game-portfolio/tree/main/edgetx/TEMPLATES/EdgeTX%20Games) · [Expected USB channels and buttons](docs/RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

## Check normal play in Companion

With the Windows simulator installed, start a separate local TX15 model using the packaged ZIP.

```powershell
.\tools\simulate.ps1 -ZipPath '.\dist\BadReflex-EdgeTX.zip'
```

Use `-SimulatorPath` to specify your `simulator.exe` if it is outside the default Companion 3.0 install. Add `-PrepareOnly` to create the isolated SD image under `.build/tx15-simulator/` without opening Companion.

In the simulated radio, open **SYS → Tools → Bad Reflex**. On a fresh save, check that **Chapters 2 + 3** shows both chapters locked and that **Signal Controls** still lets you practice. Choose **Start Chapter 1**, let the two story cards advance, and hold in the lit circle during practice. Before the first row of diamonds starts, look for **STAY BETWEEN THE BLUE LINES** if you made the extension. Follow the marked strip through the wave. Press **RTN** and choose **Resume**.

To check persistence, clear a boss, quit, then reopen Bad Reflex. **Resume Chapter 1** should start the next boss from the beginning of its fight and keep earlier wins. A full Chapter 1 clear unlocks Chapter 2. A full Chapter 2 clear unlocks Chapter 3. Reopen an unfinished unlocked chapter to check its boss checkpoint.

In the TX15 simulator, open **Signal Controls**, Chapter 2, or Chapter 3. Each should go straight to the Undertone Lock switch check. To test steering calibration separately in the standalone game, choose **Calibrate center** in **Input Setup**. For the radio cabinet, configure the steering mapping through the host.

Start with **SA–SD** fully up. Play lanes **1–4** in order, flipping each switch fully down, then fully up before the next note. On chapter entry, verify the lock opens after the final switch returns fully up. Re-enter and try **Skip Tuning**.

In the Bellmouth's rehearsal, hold a switch down through a repeated note to verify it plays only once per throw. Then return it fully up and flip it down again on the next matching cue. In Chapter 3, steer and play a switch cue to verify movement and notes together. [Signal controls](docs/RADIO_COMPATIBILITY.md#four-signal-lanes)

## Export the arcade cabinet

From the repository root, run the default exporter and check the resulting package with Lua 5.3. A host can pin a producer source tag and its exact Git tree, then run these commands from an archive of that tree.

```powershell
pwsh -NoProfile -NonInteractive -File tools/export-arcade.ps1
if ($LASTEXITCODE -ne 0) { throw 'Cabinet export failed.' }
& $lua .\tools\arcade-smoke.lua
& $lua .\tools\arcade-encore-smoke.lua
if ($LASTEXITCODE -ne 0) { throw 'Cabinet smoke failed.' }
```

`dist/arcade-cabinet/bad-reflex/` contains `arcade.lua` for Chapter 1, `segments/encore.lua` for Chapters 2 and 3, `LICENSE.txt`, and `media/`. A host with the campaign extension loads one segment at a time and keeps the verified boss checkpoint. The base Cabinet API v1 entry still runs Chapter 1 on earlier hosts. Keep `LICENSE.txt` with the cabinet and credit **Bad Reflex** and **DefyGravityFPV / Variable Gravity** in the host’s About or Credits screen and accompanying documentation. See the [cabinet notice](NOTICE.md#arcade-cabinet-package).

## Where to edit

| Change | Source |
| --- | --- |
| Title, menus, and HUD | [`sd/SCRIPTS/BadReflex/view.lua`](sd/SCRIPTS/BadReflex/view.lua) |
| Boss patterns and circle rules | [`sd/SCRIPTS/BadReflex/fight.lua`](sd/SCRIPTS/BadReflex/fight.lua) |
| Story text and timing | [`sd/SCRIPTS/BadReflex/story.lua`](sd/SCRIPTS/BadReflex/story.lua) |
| Input, RF checks, and saves | [`sd/SCRIPTS/TOOLS/Bad Reflex.lua`](sd/SCRIPTS/TOOLS/Bad%20Reflex.lua) |
| Cabinet host adaptation | [`tools/arcade-session.lua`](tools/arcade-session.lua) and [`tools/arcade-renderer.lua`](tools/arcade-renderer.lua) |

### Rebuild changed assets

Run the tool for the assets you edited. Artwork inputs are under `art/` and runtime files are under `sd/SCRIPTS/BadReflex/`. The normal package uses the supplied bitmaps and audio. See the [asset notice](NOTICE.md#asset-provenance) for provenance.

| Asset | Command from the repository root | Dependencies |
| --- | --- | --- |
| Chapter 1 story panels and portraits | `.\tools\prepare-campaign-art.ps1` | FFmpeg |
| Full-screen chapter completion and signal art | `.\tools\prepare-backdrops.ps1` | FFmpeg |
| Chapter 1 arenas and header portraits | `.\tools\prepare-arena-art.ps1` | FFmpeg |
| Chapters 2 and 3 art | `.\tools\prepare-encore-art.ps1` | FFmpeg with WebP encoding |
| Title bitmap | `.\tools\prepare-title-art.ps1` | Windows System.Drawing, Franklin Gothic Medium Condensed and Segoe UI |
| Chapter menu illustration | `.\tools\prepare-menu-art.ps1` | FFmpeg |
| Chapter 1 voices | `python tools/prepare-callout-voices.py` | Python 3 |
| Chapter 1 story audio and fight effects | `python tools/prepare-scene-audio.py` and `python tools/prepare-scene-audio.py --fight` | Python 3 |
| Chapters 2 and 3 audio | `python tools/prepare-encore-audio.py` | Python 3 |

For Chapter 1 illustrations used in both commands, rebuild the campaign art before the arenas. Run the [baseline](#baseline) after regenerating assets.

## Git workflow

Start with a clean working tree. Use a branch for one change. The example assumes `origin` is the project repository. If you work from a fork, fetch from the parent remote (usually `upstream`) and push your branch to your fork.

```powershell
git status --short
git fetch --prune origin
git switch main
git merge --ff-only origin/main
git switch -c codex/heron-telegraph
```

Run the [baseline](#baseline) before editing. Follow the [Heron exercise](#one-small-change) or make your own scoped change. Check the exact paths and staged diff before committing.

```powershell
git status --short
git diff -- sd/SCRIPTS/BadReflex/fight.lua
git add -- sd/SCRIPTS/BadReflex/fight.lua
git diff --cached --check
git diff --cached
git commit -m "Clarify the Heron's first attack cue"
```

When the branch is ready to share, push it with an explicit upstream and open a pull request targeting `main`.

```powershell
git push --set-upstream origin codex/heron-telegraph
gh pr create --base main
```

Use an authenticated GitHub CLI for `gh pr create`, or open the pull request on GitHub. Include the checks you ran and any Companion or physical-radio evidence in the [pull request template](.github/pull_request_template.md).

## Check a live cabinet pilot

The [test-pilot adapter](tools/cabinet-pilot.lua) packages the same control policy used by [the replay](tools/replay.lua). The desktop test harness reads the current fight through Lua's debug inspection and returns a control sample. The host still advances the game, draws, and owns scores and saves.

From the repository root, with your Lua 5.3 executable in `$lua`, export the cabinet and verify three seeds through the first encounter.

```powershell
.\tools\export-arcade.ps1
.\tools\export-pilot.ps1
.\tools\check-pilot.ps1 -LuaPath $lua -Seed 13131,8119,17171
```

The export writes `.build/cabinet-pilots/current/bad-reflex/test/pilot.lua` beside the exact cabinet copy it was built for. The checker verifies the source SHA-256 and reports the finish time and score. For a different cabinet build, pass its directory with `-CabinetPath` and use the same fresh `-CandidatePath` under `.build/cabinet-pilots/` for export and verification.

## Keep translations current

Edit [English README.md](README.md) first. Update and review each localized edition against it, including alt text, commands, and links. The first-line source hash marks the English content the translation was reviewed against. Print the current hash with `.\tools\test-readme-translations.ps1 -SourceHash`, update the markers after review, and run `.\tools\test-readme-translations.ps1 -Strict`. The check flags stale translations and missing language links.

When adding a language, put its README in docs/readme/, register the filename and native language name in the translation check, list the README in the public source inventory, and update the language bar in every edition. The command `.\tools\test-readme-translations.ps1 -LanguageBar README.md` prints the bar for the English edition. Substitute the matching filename for each translation.

In-game text uses the English line as the key in the [standalone catalogs](sd/SCRIPTS/BadReflex/locales/). Keep button names such as `RTN` and numbered placeholders such as `{1}` legible. Check new copy at 320 × 240. Run `.\tools\prepare-locale-catalogs.ps1` after editing the copy. The [font notice](sd/SCRIPTS/BadReflex/locales/FONT-LICENSES.txt) identifies the exact Noto source releases. If translations add glyphs, put those fonts in a local folder and run `.\tools\prepare-locale-fonts.ps1 -FontDirectory <folder>`. Review the changed catalog and glyph files and run the [baseline](#baseline). Packaging uses the checked-in data offline. The radio only opens the selected catalog and font.
