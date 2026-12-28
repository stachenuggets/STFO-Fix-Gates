# STFO Patch - Double Gates & Ammo Fix

An unofficial Project Zomboid (Build 42) patch for **STFO 3T: Traps, Turrets and Towers**.

[Steam Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3864099073)

## Fixes

- **Double wire gates:** the gate control box and remotes can now open them.
- **Spring guns:** a spring gun holding a 12 gauge shotgun accepts any 12 gauge shell, including vanilla shells and slugs.
- **Turrets:** a turret accepts any round of its gun's calibre, including vanilla and special rounds (for use with Guns of Marz).

## Requirements

- Project Zomboid Build 42
- STFO (mod ID `STFO`), which must load before this patch

This patch does not include or replace any STFO files. STFO belongs to its original author.

## Installation

Subscribe on the Steam Workshop, then enable **STFO Patch - Double Gates & Ammo Fix** (mod ID `STFOGateFix`) after STFO.

To install from source, copy `Workshop/STFOGateFix/Contents/mods/STFOGateFix` into `%UserProfile%\Zomboid\mods\`.

## Troubleshooting

If the console shows `[STFOGateFix] gate not found after toggle`, unlink the control box from the gate and link it again.

## Layout

All paths are under `Workshop/STFOGateFix/`.

| Path | Purpose |
| --- | --- |
| `Contents/mods/STFOGateFix/42/media/lua/server/STFOGateFix.lua` | Double gate fix |
| `Contents/mods/STFOGateFix/42/media/lua/shared/STFOShellFix.lua` | Spring gun shell fix |
| `Contents/mods/STFOGateFix/42/media/lua/shared/STFOTurretAmmo.lua` | Turret ammo fix |
| `Contents/mods/STFOGateFix/42/mod.info` | Mod metadata |
| `workshop.txt`, `preview.png` | Steam Workshop listing |
