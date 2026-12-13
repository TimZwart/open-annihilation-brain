# Timwaagh's Simple Attacker

An OABrain (a computer player for Open Annihilation) that builds an economy
and attacks in waves of tanks. It is laid out per the
[OABrain standard](https://github.com/open-annihilation/open-annihilation/blob/main/docs/brains/oabrain-standard.md)
and the [brain.lua chapter](https://mods.coreprime.net/en/packaging/brain-lua/).

## Layout

```text
timwaagh-simple-attacker/  the package: only these files may be in it
  oabrain.yaml             manifest: id, levels, options, entry
  brain.lua                entry: returns the table of hooks
  README.md                shown with the package, not loaded
  LICENSE                  MIT
types/oabrain.lua          editor type stubs for lua-language-server
.luarc.json                editor config (Lua 5.4, sandboxed libs off)
tools/                     pack, check, install and play scripts (PowerShell)
```

Anything else inside `timwaagh-simple-attacker/` makes `oa-tool brain pack`
refuse the package. Extra Lua goes in `timwaagh-simple-attacker/lua/<name>.lua` and loads with
`require("<name>")`. Data tables go under `data/`, and networks go under
`nets/`.

Rules from the standard to keep in mind:

- Orders take effect on the next tick. A refusal returns `false`; it does not raise.
- Budget: 2,000,000 instructions per tick, banked up to 30 ticks, and 250 ms of real time. An error stops the brain, and the built-in AI takes the seat.
- `save()` must return plain data. Store unit ids, never handles. Timers are not saved. `start` runs again on load.
- Use `brain.random`, not `os`/`io`, which aren't available. Every machine in a network game must make the same decisions.
- Don't name the hooks table `brain`. That shadows the API global.

## Workflow

```powershell
.\tools\check.ps1
```

This seats the brain against your `Games\totala` data on a stand-in map, without ticking.

```powershell
.\tools\pack.ps1
```

This writes `dist\<id>-<version>.oabrain` and checks it. The packed copy has
`local debugChat = false`, so the published brain prints to its log without
chatting; the folder keeps `true` for testing.

```powershell
.\tools\install.ps1
```

This copies the folder to `Documents\Open Annihilation\Brains\<id>`.

```powershell
.\tools\play.ps1 [-Map Fullmoon] [-Side arm] [-BrainSide core] [-Level hard]
```

This checks and installs the brain, then opens a hosted game room with you
against it. Press START. In VS Code it is the "Play against the brain" task.

```powershell
.\tools\lab.ps1 [-Mod ta-zero|taucp|base|game] [-Headless] [-Ticks 18000]
```

This checks the brain, then starts the Brain Lab match that `lab.yaml`
describes, with every seat a computer player, and you watch. The seat plays
`timwaagh-simple-attacker/` straight from this folder, so Reload brain
picks up your saves. The `# mod:` line in `lab.yaml` picks the mod, and
`-Mod` overrides it. `-Headless` plays without a window and prints each
seat's units, losses and status. In VS Code it is the default build task
(Ctrl+Shift+B), which saves your files first.

**Note:** Open Annihilation 0.8.5's `oa-tool` has no `brain` command yet.
`check.ps1` and `pack.ps1` stop with a message until you update the game.
