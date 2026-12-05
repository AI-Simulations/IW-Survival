# Infinite Warfare survival

An original wave mode for the campaign game (launch build, `iw7_ship.exe` 2016-11-18, single player only), with the cheat console of the MW3 mod in every single-player mode.

Play: the usual shortcut, then Campaign > Survival. The Survival menu sets up the run (arena with its picture, role, waves, health, armor, first weapon, cash, enemies, heavy robots, cheats) and remembers it in `survival\rules.txt`. The campaign is unchanged.

## Rules (defaults)
- Twelve arenas in campaign places: Europa hangar, Spaceport, Geneva streets, Titan refinery, Vesta 3 mine, Old town, Mars shipyard, Spaceport hangar, Titan canyon, Geneva hill, Vesta 3 depot, Vesta 3 evacuation. The multiplayer maps are not on this disk (only the official Multiplayer download has them), Europa (the whole base is loaded) reaches 3000 units from its middle; Geneva (streets and hill, with more of the city loaded), Spaceport, Titan and Vesta 3 mine 2600, Old town 2200, Spaceport hangar, Mars and Vesta 3 evacuation 1700 (past that their worlds are not loaded); a mission's gun package must not join the start parts outside Vesta 3 (it leaves the world half drawn); at start the ground is sampled, and where the floor ends the edge comes in before it.
- 500 armor, 1200% health, a Hailstorm pistol and $500 at the start. SDF soldiers, rushers, marksmen and C6 robots ramp up with the wave; a C12 every fifth wave.
- Three terminals (weapon, equipment, support) stand with their backs against walls near the arena's cover and block the way like furniture; look at one and press use. On the screen: the mouse (a cursor; the wheel scrolls, a click buys or changes the tab), the arrow keys, Page Up/Down, Home/End, Tab, Enter or Space, or W/S/A/D and use. Esc, Backspace, right click or melee leave. A long page has a scroll bar and shows which rows are on screen.
- A short flight over the arena opens the run (Esc, Enter, use or melee skip it).
- Allies at the support terminal, up to five at once: a soldier ($1500), a veteran ($3500: twice as tough, sharper aim, more grenades) and, where the mission has them, a C6 robot ally ($2500).
- Themed waves (MW3 style), from wave 4 on every third wave and now and then another: rush (shotguns), robots, snipers, heavies, suicide (martyrs and C6 bombs) or grenadiers; most of the wave is of that kind, with its own banner and radio call. Only with "Enemy types: all".
- Waves never end (MW3 style): every fifth is an armored wave with a C12 (when the mission has one). A wave ends when none of its enemies is alive; a soldier who finds no place to come in is left out, a heavy robot whose armor is shot off falls soon after, and when nobody fell for 20 s the last ones show on the map; after 30 s the ones the player cannot reach (off the walkable ground, outside the arena, or off it for 6 s) are taken out, after 60 s all that are left (killed, or removed if they do not die).
- The arena's edge is walled where walkable ground reaches it: the level's own concrete barriers (railings on Mars, crates on Europa), end to end and solid, with a red lamp on top or a traffic cone before every fourth piece. Each street or corridor that crosses the edge keeps a gap as an entrance (a long one every 40 degrees, at most eight).
- Enemies come in through those entrances (MW3 style), a few the same way, then another; never from where the player looks (within 70 degrees of the view): if every way in is in sight, the one most behind the player is taken. Without entrances (Mars) they come from ground out of view.
- Near the edge: a warning, at it a push back in, past it (or fallen) back to the last place inside. Enemies spawn inside the arena first and are put back when they stray out.
- Soldiers and allies use the game's own battle chatter; Ops, allies and overheard SDF radio speak in subtitles low in the middle.
- The top-left map is drawn by the plugin over every frame (the campaign has no minimap of its own: only the heading compass, and no map pictures for its levels). The script sends the positions twenty times a second in the value `sv_map` and the arena's ground once in `sv_mapgrid`; the map turns with the view and everything slides between updates; it shows the ground of the whole arena, its edge, the terminals (amber), allies (green) and enemies who are near or see you (red; all of them while a radar is bought). Under it: the wave and the enemies left. A heavy robot's armor shows top middle.
- HUD: armor and money above the ammunition; the wave banner and the earnings pop up.
- Between waves, press Jump (Space by default; A on a pad) to start the next wave, as in MW3.

## Cheats
Console: the key left of 1, F1, or Shift+Enter; `help` lists the commands (god, demigod, notarget, noclip, ufo, give, take, give all, give ammo, player_sustainAmmo, sf_use_ignoreammo, timescale, jump_height, cg_fov, cg_drawGun, cg_laserForceOn, kill, killall, wave, money, enemy, hero, support, map, unlockall). `r_fullbright` does not exist in this game.

## How it works
`d3d11.dll` forwards to the system one. It puts `survival\ui~frontend~sp~campaignmenubuttons.lua` (the game's own compiled menu file with one more row, made by `tools/build_ui.py`) in place of the original when the menu loads. The row sets the game's value `start` to "survival"; the DLL reads it (by its hash) and only then puts `survival\*.gscbin` in place of the level's script while the level loads. The other rows empty `start`, which switches the mode off. While a terminal's screen or the opening film is up (the script's value `sv_ui` says so), the plugin takes Esc, the arrow keys, Enter, Space, Backspace, Tab, Page Up/Down, Home/End and the mouse from the game's window and hands them to the script with the cheat lines; it draws the cursor itself. Should the script stop answering, the keys go back to the game. Data only: no game code is read, hooked or changed, and the protection and the emulator are left alone. A different build is recognised by its timestamp and left alone.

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
- Missions with a loadout screen (moon_port) end it with a map_restart; a weapon package still loading then, or asked for in the first frame after it, stops the game with "Loading transients during the first frame after a map_restart is forbidden" (behind the game window it looks like a hang). The cheat script's `deliver()` waits until the level has settled. Missions with a loading film (rogue, Vesta 3) also start over once behind it, right after the Survival script begins: the first gun's package is therefore in the arena's start list (as a mission's loadout is), so nothing is loading then.
- `test/arena_test.py <arena>[:sv_key=NN]...` runs arenas hidden one after the other, with the lock taken per arena.
- The level changes `start` to "** no_game" and a death restart saves even with level._id_4A3A set, hence the copy of the save.
