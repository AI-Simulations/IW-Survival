# Infinite Warfare survival

An original wave mode for the campaign game (launch build, `iw7_ship.exe` 2016-11-18, single player only), with the cheat console of the MW3 mod in every single-player mode.

Play: the usual shortcut, then Campaign > Survival. The Survival menu sets up the run (arena with its picture, role, waves, health, armor, first weapon, cash, enemies, heavy robots, cheats) and remembers it in `survival\rules.txt`. The campaign is unchanged.

## Rules (defaults)
- Twelve arenas in campaign places: Europa hangar, Spaceport, Geneva streets, Titan refinery, Vesta 3 mine, Old town, Mars shipyard, Spaceport hangar, Titan canyon, Geneva hill, Vesta 3 depot, Vesta 3 evacuation. The multiplayer maps are not on this disk (only the official Multiplayer download has them), and the arenas are kept small by an edge: you are pushed back and enemies outside it are put back in.
- 500 armor, 1200% health, a Hailstorm pistol and $500 at the start. SDF soldiers, rushers, marksmen and C6 robots ramp up with the wave; a C12 every fifth wave.
- Three terminals (weapon, equipment, support) stand against walls near the arena's cover; walk up and press use. Up/down choose, left/right change the page, use buys, melee leaves.
- The top-left map shows the ground, the terminals (amber), allies (green) and enemies who are near or see you (red; all of them while a radar is bought).
- HUD: armor and money above the ammunition; the wave banner and the earnings pop up.
- Hold F and V together to start the next wave early.

## Cheats
Console: the key left of 1, F1, or Shift+Enter; `help` lists the commands (god, demigod, notarget, noclip, ufo, give, take, give all, give ammo, player_sustainAmmo, sf_use_ignoreammo, timescale, jump_height, cg_fov, cg_drawGun, cg_laserForceOn, kill, killall, wave, money, enemy, hero, support, map, unlockall). `r_fullbright` does not exist in this game.

## How it works
`d3d11.dll` forwards to the system one. It puts `survival\ui~frontend~sp~campaignmenubuttons.lua` (the game's own compiled menu file with one more row, made by `tools/build_ui.py`) in place of the original when the menu loads. The row sets the game's value `start` to "survival"; the DLL reads it (by its hash) and only then puts `survival\*.gscbin` in place of the level's script while the level loads. The other rows empty `start`, which switches the mode off. Data only: no game code is read, hooked or changed, and the protection and the emulator are left alone. A different build is recognised by its timestamp and left alone.

When Survival starts, `savegame.svg` is copied to `survival\` and `europa_load.bik` (the two-minute film) is moved there. Both go back when the mission is left, when the game ends, or at the next start if it was killed. The run's own save stays in `survival\savegame.last.svg`. The profile (`settings.zip.iw7`) is left to the game.

Remove: start the game once (puts everything back), close it, delete `d3d11.dll` and `survival\`.

## Build and test
`gsc/2613.gsc` is the release script; `test/2613.debug.gsc` adds the test commands `model`, `near <terminal> [x]` and `state` (copy it over for a test build, back for release).
`build.bat` (release), `build.bat test` (frame pictures and a log), `tools/build_gsc.py` (script), `test/link_game.py` (copy of the game), `test/run.py` (hidden, muted run of the copy).

- gsc-tool's table has `playlocalsound`, `getweaponslistall`, `isreloading` and `orientmode` twice. `playlocalsound` compiled to a call that crashes the game; use `playsound`. `tools/dups.py` lists them.
- These guns have no model in the level (empty hands): sonic, ump45, fmg, sdfar, kbs, ripper, lmg03.
- The test copy renders at 1920x1080: neither the config value nor safe mode changes it.
- HUD text: no `%`.
- Menu files must be compiled HavokScript; text stops the menu system. A global is read with GETGLOBAL_MEM and two cache constants after its name; plain GETGLOBAL ended in a menu error.
- The value's current text is at +0x10 of its entry; +0x30 is the reset text and does not follow the menus.
- Missions with a loadout screen (moon_port) end it with a map_restart; a weapon package still loading then, or asked for in the first frame after it, stops the game with "Loading transients during the first frame after a map_restart is forbidden" (behind the game window it looks like a hang). The cheat script's `deliver()` waits until the level has settled.
- `test/arena_test.py <arena>[:sv_key=NN]...` runs arenas hidden one after the other, with the lock taken per arena.
- The level changes `start` to "** no_game" and a death restart saves even with level._id_4A3A set, hence the copy of the save.
