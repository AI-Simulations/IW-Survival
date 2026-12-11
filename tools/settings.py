"""The rows of the Survival menu: dvar, title, words below, choices, the one it starts with (from 1).
gsc/2614.gsc, settings(), has the values behind the choices in the same order."""
PART = lambda *l: ["%d%%" % x for x in l]
ARENAS = [("EUROPA", "europa"), ("SPACEPORT", "moon_port"), ("GENEVA", "phstreets"), ("TITAN REFINERY", "titan"), ("VESTA 3 MINE", "rogue"), ("OLD TOWN", "prisoner"), ("MARS SHIPYARD", "yard"), ("SPACEPORT HANGAR", "moon_port"), ("TITAN CANYON", "titan"), ("GENEVA HILL", "phstreets"), ("VESTA 3 DEPOT", "rogue"), ("VESTA 3 EVACUATION", "rogue")]   # the name, the level; _id_116CB of gsc/2614.gsc has the place
SETTINGS = [
    ("sv_arena", "ARENA", "Where you hold out.", [name for name, _ in ARENAS], 1),
    ("sv_preset", "WAVE PRESET", "MW3 tiers use normal progression, $0, staged terminals and 35-second breaks. Themed keeps your settings.", ["THEMED", "MW3 TIER 1", "MW3 TIER 2", "MW3 TIER 3", "MW3 TIER 4"], 1),
    ("sv_role", "PLAY AS", "The survivor, or the soldiers who hunt them.", ["SURVIVOR", "ENEMY"], 1),
    ("sv_wave", "FIRST WAVE", "The wave the run begins with.", ["1", "3", "5", "8", "10", "15", "20", "30"], 1),
    ("sv_ramp", "DIFFICULTY RAMP", "How fast stronger enemies come.", ["SLOW", "NORMAL", "FAST", "VERY FAST"], 2),
    ("sv_rest", "TIME BETWEEN WAVES", "Press Jump to ready up. The last five seconds always count down.", ["5 SECONDS", "15 SECONDS", "25 SECONDS", "45 SECONDS", "90 SECONDS", "UNTIL I START IT", "35 SECONDS"], 3),
    ("sv_health", "YOUR HEALTH", "How much you can take.", PART(100, 200, 300, 400, 600, 800, 1200, 2000), 7),
    ("sv_regen", "HEALTH REGENERATION", "Fast: health also comes back during a fight. Off: only what you buy.", ["OFF", "NORMAL", "FAST"], 2),
    ("sv_armor", "STARTING ARMOR", "Armor takes the hits first.", ["NONE", "100", "200", "400", "500"], 5),
    ("sv_revive", "STARTING SELF-REVIVES", "Each one gets you up once.", ["0", "1", "2", "3", "5"], 1),
    ("sv_speed", "YOUR SPEED", "How fast you move.", PART(80, 100, 115, 130, 150), 2),
    ("sv_gun", "FIRST WEAPON", "The gun you begin with.", ["HAILSTORM PISTOL", "EMC PISTOL", "ONI PISTOL", "NV4", "VOLK", "R3K", "ERAD", "KARMA-45", "REAVER", "BANSHEE", "R.A.W.", "MAULER", "LONGBOW", "EBR-800", "STEEL DRAGON", "RANDOM"], 1),
    ("sv_cash", "STARTING CASH", "What you can spend before the first wave.", ["$0", "$500", "$1000", "$2500", "$5000", "$10000", "$50000"], 2),
    ("sv_pay", "CASH EARNED", "What kills and waves pay.", PART(50, 100, 150, 200, 400), 2),
    ("sv_price", "PRICES", "What the terminals ask.", ["FREE", "50%", "100%", "200%"], 3),
    ("sv_ehealth", "ENEMY HEALTH", "How much they can take.", PART(25, 50, 75, 100, 150, 200, 300, 500), 4),
    ("sv_edamage", "ENEMY DAMAGE", "How hard they hit.", PART(25, 50, 75, 100, 150, 200, 300), 4),
    ("sv_eaim", "ENEMY ACCURACY", "How well they shoot.", PART(50, 75, 100, 150, 200), 3),
    ("sv_espeed", "ENEMY SPEED", "How fast they move.", PART(80, 100, 115, 130), 2),
    ("sv_ecount", "ENEMIES PER WAVE", "How many come.", PART(50, 75, 100, 150, 200, 300), 3),
    ("sv_ealive", "ENEMIES AT ONCE", "The most on the field at a time.", ["6", "10", "15", "20"], 3),
    ("sv_etype", "ENEMY TYPES", "Who comes.", ["ALL", "SOLDIERS", "ROBOTS", "RUSHERS", "MARKSMEN", "HEAVY SOLDIERS", "NO SPECIALISTS"], 1),
    ("sv_boss", "HEAVY ROBOTS", "When the armored assaults come.", ["NEVER", "EVERY 5 WAVES", "EVERY 3 WAVES", "EVERY WAVE"], 2),
    ("sv_god", "CHEAT: GOD MODE", "Demigod: hurt, but never killed. God: never hurt.", ["OFF", "DEMIGOD", "GOD"], 1),
    ("sv_notarget", "CHEAT: NO TARGET", "Enemies do not see you.", ["OFF", "ON"], 1),
    ("sv_ammo", "CHEAT: AMMUNITION", "No reload: the magazine stays full. Endless reserves: you reload, but never run out.", ["NORMAL", "NO RELOAD", "ENDLESS RESERVES"], 1),
]
