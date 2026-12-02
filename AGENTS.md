# Working on Bad Reflex

Bad Reflex is a Lua 5.3 game for color-screen EdgeTX radios. The standalone game opens from **SYS → Tools → Bad Reflex** and contains three chapters. Arcade Cabinet Integration exports Chapter 1 and a separate Chapter 2 and 3 segment for a compatible Cabinet API v1 host. Keep gameplay rules in the shared Lua where both targets already use them.

## Start here

- Use [CONTRIBUTING.md](CONTRIBUTING.md) for dependencies, build and verification commands, and the Git workflow. Its [first playable extension](CONTRIBUTING.md#one-small-change) changes the Heron’s first attack telegraph in `fight.lua` and verifies it through the installed Tools launcher and the exported cabinet.
- The [standalone launcher](sd/SCRIPTS/TOOLS/Bad%20Reflex.lua) owns radio input, RF checks, the standalone lifecycle, and saves. Shared [fight rules](sd/SCRIPTS/BadReflex/fight.lua), [story](sd/SCRIPTS/BadReflex/story.lua), and [drawing](sd/SCRIPTS/BadReflex/view.lua) live beside the other runtime sources under `sd/SCRIPTS/BadReflex/`.
- The [cabinet exporter](tools/export-arcade.ps1) assembles those sources with the [session adapter](tools/arcade-session.lua) and [renderer](tools/arcade-renderer.lua). Make cabinet changes in those authored files. The host owns input mapping, storage, and lifecycle. Preserve the `bad-reflex` game ID and the Cabinet API version unless the task calls for a contract change.
- Use `-NoDeploy` on development builds and install only into the isolated fixture from the contributor guide. Leave radio deployment and ejection for explicitly requested hardware work. Report headless or Companion checks separately from physical radio testing.

## Keep the source reviewable

- Preserve the original DefyGravityFPV / Variable Gravity credit and the terms and provenance in [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md). Use the project’s synthesized voices when packaging.
- Review the exact change with the [Git workflow](CONTRIBUTING.md#git-workflow). Keep generated output, radio state, recordings, support logs, and local assistant settings outside source control.
