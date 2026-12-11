// The game's own file, unused by the campaign: its functions stay, the wave mode follows them.
_id_9707( var_0 )
{
    precachemodel( "test_sphere_silver" );
    precachemodel( "test_sphere_redchrome" );
    level._id_4F12 = 0;
}

_id_10AA0()
{

}

onplayerconnect()
{

}

_id_4F14()
{

}

_id_E07C()
{

}

_id_4946()
{

}

_id_4945()
{

}

_id_4F13()
{

}
// ---- the arenas on other missions ------------------------------------------------------------------------------
// A level's own script calls this first (its table of names says so); it runs on as always, but starts in the arena.
_id_116CB( name )
{
    scripts\sp\utility::_id_116CB( name );

    if ( getdvar( "start" ) != "survival" )
        return;

    level.arena_n = getdvarint( "sv_arena" );

    switch ( name )
    {
        case "moon_port":
            if ( level.arena_n == 8 )
                mission( "Hold the hangar", ( 16311, 17051, -54590 ), 45, "server_console_retractable", [ "moon_port_base_in_tr", "moon_port_base_tr", "moon_port_hangar_halls_tr", "moon_port_hangar_tr", "moon_port_hangar_end_tr" ], [ "barrier_concrete_modular_01", "sov_light_plasticcase_red_on" ], 1700 );
            else
                mission( "Hold the spaceport", ( 4680, 10898, -54420 ), 317, "server_console_retractable", [ "moon_port_base_in_tr", "moon_port_base_tr", "moon_port_periph_tr", "moon_port_concourse_tr", "moon_port_harass_tr" ], [ "barrier_concrete_modular_01", "sov_light_plasticcase_red_on" ] );

            break;
        case "phstreets":
            if ( level.arena_n == 10 )
                mission( "Hold the hill", ( 73787, 48956, -33710 ), 225, "spaceport_computer_terminal_01", [ "geneva_periph_lake_tr", "geneva_periph_south_tr", "phstreets_robots_tr", "phstreets_hill_tr", "phstreets_tower_ex_tr", "phstreets_fountain_tr", "phstreets_tower_tr" ], [ "barrier_concrete_modular_01", "com_trafficcone_01" ], 2600 );
            else
                mission( "Hold the streets of Geneva", ( 55762, 33118, -34807 ), 0, "spaceport_computer_terminal_01", [ "geneva_periph_lake_tr", "geneva_periph_south_tr", "phstreets_mall_tr", "phstreets_streets_tr", "phstreets_robots_tr" ], [ "barrier_concrete_modular_01", "com_trafficcone_01" ], 2600 );

            break;
        case "rogue":
            if ( level.arena_n == 11 )
                mission( "Hold the depot", ( 35983, 40889, -506 ), 180, "server_console_retractable", [ "rogue_depot_tr", "rogue_civilian_tr", "rogue_base_tr" ], [ "barrier_concrete_modular_01", "sov_light_plasticcase_red_on" ], 1500 );
            else if ( level.arena_n == 12 )
                mission( "Hold the evacuation bay", ( 33910, 46852, -119 ), 270, "server_console_retractable", [ "rogue_civilian_tr", "rogue_finale_tr", "rogue_base_tr" ], [ "barrier_concrete_modular_01", "sov_light_plasticcase_red_on" ], 1700 );
            else
                mission( "Hold the asteroid mine", ( 28393, 43200, -647 ), 230, "server_console_retractable", [ "rogue_shipping_tr", "rogue_base_tr" ], [ "barrier_concrete_modular_01", "sov_light_plasticcase_red_on" ] );

            break;
        case "titan":
            if ( level.arena_n == 9 )
                mission( "Hold the canyon", ( -46316, -41702, -64355 ), 0, "server_console_retractable", [ "titan_base_tr", "titan_canyon_a_tr", "titan_canyon_b_tr" ], [ "barrier_concrete_modular_01", "bi_industrial_light_02_on_red" ] );
            else
                mission( "Hold the refinery", ( -30919, -41935, -65122 ), 22, "server_console_retractable", [ "titan_base_tr", "titan_canyon_b_tr", "titan_refinery_tr", "titan_c12arena_tr" ], [ "barrier_concrete_modular_01", "bi_industrial_light_02_on_red" ] );

            break;
        case "prisoner":
            mission( "Hold the old town", ( -862, -14107, -1541 ), 90, "server_console_retractable", [ "prisoner_pre_church_tr", "prisoner_periph_ground_tr", "pnr_old_town_first_street_b_tr", "pnr_old_town_first_street_a_tr", "pnr_ground_courtyard_leftside_01_tr", "pnr_ground_courtyard_rightside_01_tr", "pnr_ground_courtyard_middle_01_tr", "pnr_cathedral_upper_sec_b_exterior_tr", "pnr_ground_courtyard_top_01_tr", "pnr_ground_courtyard_top_03_tr" ], [ "barrier_concrete_plain_01", "com_trafficcone_01" ], 2200 );
            break;
        case "yard":
            mission( "Hold the shipyard's control room", ( 337, 25407, 2002 ), 270, "equipment_sdf_kiosk_01_off", [ "yard_base_tr", "yard_base_capitalship_tr", "yard_vista_tr", "yard_vista_ring_tr", "yard_central_tr" ], [ "sdf_railings_set_metal_128", "traffic_cone_sml_01" ], 1700 );
            break;
    }
}

mission( title, spot, yaw, model, parts, mark, size )
{
    setup( title, spot, yaw, model );

    // the edge's wall, and a lamp or a cone on every few of its pieces
    if ( isdefined( mark ) )
    {
        if ( isarray( mark ) )
        {
            level.arena.lamp = mark[1];
            precachemodel( mark[1] );
            mark = mark[0];
        }

        level.arena.mark = mark;
        precachemodel( mark );
    }

    if ( isdefined( size ) )
        level.arena.wide = size;

    // the first gun comes with the arena's parts, as a mission's loadout does: a mission with a loading film starts
    // over once behind it, and a gun package still loading then is a fatal error (rogue)
    gun = "iw7_" + level.set["gun"];

    if ( level.set["gun"] == "random" )
    {
        guns = _id_0A2F::_id_DA17();
        gun = guns[randomint( guns.size )];
    }

    level.first_gun = gun;

    // only Vesta 3: elsewhere (Spaceport) either change leaves the mission's world half drawn
    if ( getdvar( "mapname" ) == "rogue" )   // level.script is set later, by the level's load
    {
        parts[parts.size] = "weapon_" + gun + "_tr";

        // the mission's own part loaders go: standing in one at the first frame loads a part then, a fatal error;
        // the arena's parts are all loaded with its start
        foreach ( e in getentarray( "trigger_multiple_transient", "classname" ) )
            e delete();
    }

    scripts\sp\utility::_id_1749( "survival", ::mission_start, "Survival", ::mission_logic, parts );
    scripts\sp\utility::_id_F343( "survival" );
}

mission_start()
{
    level.player setorigin( level.arena.spot );
    level.player setplayerangles( ( 0, level.arena.yaw, 0 ) );
    list = [ "trigger_multiple", "trigger_multiple_flag_set", "trigger_multiple_spawn", "trigger_multiple_autosave", "trigger_multiple_friendly", "trigger_multiple_transient", "trigger_once", "trigger_radius" ];

    foreach ( name in list )
        scripts\engine\utility::array_thread( getentarray( name, "classname" ), scripts\engine\utility::trigger_off );

    foreach ( guy in getaiarray() )
        guy delete();
}

mission_logic()
{
    wait 0.5;

    thread windows();

    if ( isdefined( level._effect["ra_flashlight"] ) )
        thread torch();

    logic();
}

// The asteroid's nights are dark: the mission's own lamp under the gun stays on.
torch()
{
    p = level.player;
    p endon( "death" );
    lamp = spawn( "script_model", ( 0, 0, 0 ) );
    lamp setmodel( "tag_origin" );
    lamp _meth_81E2( p, "tag_flash", ( 5, 0, -5 ), ( 0, 0, 0 ), 1 );

    for (;;)
    {
        wait 0.3;
        playfxontag( level._effect["ra_flashlight"], lamp, "tag_origin" );
        p waittill( "weapon_switch_started" );
        killfxontag( level._effect["ra_flashlight"], lamp, "tag_origin" );
        p waittill( "weapon_change" );
    }
}

// The spaceport's shot windows pull everyone out, and whoever is near dies whatever is left of armor and revives.
// They still take the soldiers; the player counts as one who steers a robot then, and stays.
windows()
{
    for (;;)
    {
        level waittill( "window_broken" );
        p = level.player;

        if ( isdefined( p._id_883D ) && p._id_883D != "none" && p._id_883D != "end" )
            continue;

        p._id_883D = "end";
        thread windows_over();
    }
}

windows_over()
{
    level notify( "windows_over" );
    level endon( "windows_over" );
    wait 8;

    if ( level.player._id_883D == "end" )
        level.player._id_883D = "none";
}

// ---- the wave mode, shared by every arena -----------------------------------------------------------------------
// An arena's own script sets level.arena (title, spot, yaw, crate model) and may fill points, crates and kinds first.
setup( title, spot, yaw, model )
{
    level.arena = spawnstruct();
    level.arena.title = title;
    level.arena.spot = spot;
    level.arena.yaw = yaw;
    level.arena.model = model;
    level.arena.wide = 2600;   // the ground scan pulls it in where the floor ends
    level.arena.low = 900;
    level.arena.mark = "barrier_concrete_modular_01";
    precachemodel( model );
    precachemodel( level.arena.mark );
    level.points = [];
    level.entrances = [];
    level.crates = [];
    level.pages = [];
    level.arena.turn = 180;
    level.kinds = [];
    level.role = "hero";
    settings();
}

// ---- the rules of this run, from the Survival menu (tools/settings.py has the rows, their choices in this order) ----
settings()
{
    level.set = [];
    level.custom = 0;
    level.rules = "survival rules";
    option( "arena", [ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 ], 1 );
    level.custom = 0;
    option( "preset", [ 0, 1, 2, 3, 4 ], 1 );
    option( "role", [ 0, 1 ], 1 );
    option( "wave", [ 1, 3, 5, 8, 10, 15, 20, 30 ], 1 );
    option( "ramp", [ 0.65, 1, 1.5, 2.2 ], 2 );
    option( "rest", [ 5, 15, 25, 45, 90, 9999, 35 ], 3 );
    option( "health", [ 1, 2, 3, 4, 6, 8, 12, 20 ], 7 );
    option( "regen", [ 0, 1, 2 ], 2 );
    option( "armor", [ 0, 100, 200, 400, 500 ], 5 );
    option( "revive", [ 0, 1, 2, 3, 5 ], 1 );
    option( "speed", [ 0.8, 1, 1.15, 1.3, 1.5 ], 2 );
    option( "gun", [ "g18", "emc", "nrg", "m4", "ake", "sdfar", "erad", "crb", "devastator", "sonic", "sdflmg", "mauler", "kbs", "m8", "steeldragon", "random" ], 1 );
    option( "cash", [ 0, 500, 1000, 2500, 5000, 10000, 50000 ], 2 );
    option( "pay", [ 0.5, 1, 1.5, 2, 4 ], 2 );
    option( "price", [ 0, 0.5, 1, 2 ], 3 );
    option( "ehealth", [ 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5 ], 4 );
    option( "edamage", [ 0.25, 0.5, 0.75, 1, 1.5, 2, 3 ], 4 );
    option( "eaim", [ 0.5, 0.75, 1, 1.5, 2 ], 3 );
    option( "espeed", [ 0.8, 1, 1.15, 1.3 ], 2 );
    option( "ecount", [ 0.5, 0.75, 1, 1.5, 2, 3 ], 3 );
    option( "ealive", [ 6, 10, 15, 20 ], 3 );
    option( "etype", [ "all", "soldiers", "robots", "rushers", "marksmen", "heavies", "plain" ], 1 );
    option( "boss", [ 0, 5, 3, 1 ], 2 );
    option( "god", [ "", "demigod", "god" ], 1 );
    option( "notarget", [ 0, 1 ], 1 );
    option( "ammo", [ "", "player_sustainAmmo", "sf_use_ignoreammo" ], 1 );
    setdvar( "sv_rules", level.rules );   // the plugin keeps them for the next time

    // Apply the preset after saving the original indices so Themed restores them.
    if ( level.set["preset"] )
    {
        level.set["cash"] = 0;
        level.set["ramp"] = 1;
        level.set["rest"] = 35;
        level.set["armor"] = 250;
        level.set["revive"] = level.set["preset"] < 4;
    }
}

option( name, values, first )
{
    i = getdvarint( "sv_" + name );

    if ( i < 1 || i > values.size )
        i = first;

    if ( i != first )
        level.custom = 1;

    level.set[name] = values[i - 1];
    zero = "";

    if ( i < 10 )
        zero = "0";

    level.rules = level.rules + " sv_" + name + "=" + zero + i;
}

// How hard a wave is: the wave itself, unless the run ramps up slower or faster.
rank( wave )
{
    return int( max( 1, 1 + ( wave - 1 ) * level.set["ramp"] ) );
}

first_gun()
{
    guns = _id_0A2F::_id_DA17();
    gun = "iw7_" + level.set["gun"];

    if ( isdefined( level.first_gun ) )
        gun = level.first_gun;
    else if ( level.set["gun"] == "random" )
        gun = guns[randomint( guns.size )];

    level.player takeallweapons();
    level.cheat_hold = gun;
    level.cheat_queue[level.cheat_queue.size] = gun;
}

pace()
{
    level.player setmovespeedscale( level.set["speed"] * ( 1 + 0.08 * level.extra["light"] ) );
}

logic()
{
    level._id_BFED = 1;
    level.score_you = 0;
    level.score_hero = 0;
    level.survival_line = ::typed;
    level.wave = level.set["wave"] - 1;
    level.cleared = level.wave;
    level.can_ready = undefined;
    level.rank = rank( level.set["wave"] );
    level.cash = level.set["cash"];
    level.armor = level.set["armor"];
    level.vital = level.set["health"];
    level.revives = level.set["revive"];
    level.low = level.player.health;
    level.h_cash = level.cash;

    if ( !isdefined( level.cheat ) )
    {
        level.cheat = [];
        level.cheat_queue = [];
        level.cheat_line = "";
    }

    if ( level.set["god"] != "" )
        level.cheat[level.set["god"]] = 1;

    if ( level.set["ammo"] != "" )
        level.cheat[level.set["ammo"]] = 1;

    level.cheat["notarget"] = level.set["notarget"];
    level.mods = [];
    level.extra = [];

    foreach ( name in [ "light", "power", "scavenger", "adrenaline", "fortune", "radar", "double" ] )
        level.extra[name] = 0;

    level.left = 0;
    level.allies = 0;
    level.bosses = 0;
    level.boss_due = 0;
    level.repeat_bonus = 0;
    level.last_kill = gettime();
    level.ui_keys = [];
    ui_mode( "off" );
    hud();
    roles();
    kinds();
    crates();
    level.player thread armor_think();
    level.player thread health_think();
    level.player thread death_think();
    thread hud_think();
    thread map_think();
    thread edge();
    thread use_think();
    first_gun();
    pace();
    chatter();
    intro();
    words = "Buy at the terminals, hold out against every wave";

    if ( level.custom )
        words = "Your own rules. " + words;

    line = "Terminals are marked on your map. Gear up before they hit you.";
    if ( level.set["preset"] )
    {
        words = "MW3 tier " + level.set["preset"] + " - Hold out against every wave";
        line = "Clear waves 1, 2 and 3 to unlock the terminals.";
    }
    banner( level.arena.title, words, 5 );
    level thread radio( "Ops", line, 5, 3 );

    if ( level.set["role"] )
        level thread enemy_on();

    if ( level.set["preset"] )
        rest( 5 );
    else if ( level.set["rest"] > 1000 )
        rest( level.set["rest"] );
    else
        rest( min( 20, level.set["rest"] ) );

    for (;;)
    {
        level.wave++;

        if ( isdefined( level.jump ) )
        {
            level.wave = level.jump;
            level.cleared = level.wave - 1;
            level.terminal_refresh = 1;
            level.jump = undefined;
        }

        level.won = undefined;

        if ( level.role == "enemy" && !isdefined( level.hero ) )
            hero_spawn();

        run_wave();
        level notify( "wave_done" );
        level.want = undefined;

        if ( isdefined( level.jump ) )
            continue;

        if ( level.role == "enemy" )
        {
            enemy_wave_over();
            continue;
        }

        level.cleared = level.wave;
        if ( isdefined( level.player ) )
            level.player playsound( "ui_pip_on_hud_right" );
        summary();
        level.terminal_refresh = 1;
        rest( level.set["rest"], 1 );
    }
}

point( origin, yaw )
{
    spot = spawnstruct();
    spot.origin = origin;
    spot.angles = ( 0, yaw, 0 );
    level.points[level.points.size] = spot;
}

// The kinds of enemy the map has, by the names of its spawners.
kinds()
{
    if ( isdefined( level.arena.kinds ) )
        list = [];
    else
        list = getspawnerarray();

    foreach ( from in list )
    {
        if ( !isdefined( from.classname ) )
            continue;

        name = from.classname;

        if ( issubstr( name, "actor_ally" ) || issubstr( name, "actor_friendly" ) )
        {
            if ( issubstr( name, "c6" ) && !issubstr( name, "seeker" ) )
                kind( "allyrobot", from );

            if ( !issubstr( name, "seeker" ) && !issubstr( name, "civ" ) && !issubstr( name, "c6" ) && ( !isdefined( level.kinds["ally"] ) || issubstr( name, "pilot" ) || issubstr( name, "soldier" ) ) )
                kind( "ally", from );

            continue;
        }

        if ( !issubstr( name, "actor_enemy" ) || issubstr( name, "villain" ) || issubstr( name, "seeker" ) || issubstr( name, "jackal" ) )
            continue;

        if ( issubstr( name, "c12" ) )
            kind( "c12", from );
        else if ( issubstr( name, "c8" ) )
            kind( "c8", from );
        else if ( issubstr( name, "c6" ) )
        {
            if ( issubstr( name, "sniper" ) )
                kind( "sniper", from );
            else if ( issubstr( name, "smg" ) || issubstr( name, "worker" ) )
                kind( "c6smg", from );
            else
                kind( "c6ar", from );
        }
        else if ( issubstr( name, "shotgun" ) )
            kind( "shotgun", from );
        else if ( issubstr( name, "lmg" ) )
            kind( "lmg", from );
        else if ( issubstr( name, "sniper" ) )
            kind( "sniper", from );
        else if ( issubstr( name, "smg" ) )
            kind( "smg", from );
        else if ( issubstr( name, "ar" ) )
            kind( "ar", from );
    }

    other( "smg", "ar" );
    other( "ar", "smg" );
    other( "ar", "c6ar" );
    other( "smg", "c6smg" );
    other( "shotgun", "smg" );
    other( "lmg", "ar" );
    other( "sniper", "ar" );
    other( "c6smg", "c6ar" );
    other( "c6ar", "c6smg" );
}

kind( name, from )
{
    if ( !isdefined( level.kinds[name] ) || name == "ally" )
        level.kinds[name] = from;
}

other( name, instead )
{
    if ( !isdefined( level.kinds[name] ) && isdefined( level.kinds[instead] ) )
        level.kinds[name] = level.kinds[instead];
}

// ---- who comes when -----------------------------------------------------------------------------------------------
role( name, kind, from, until, weight, health, aim, speed, pay )
{
    it = spawnstruct();
    it.name = name;
    it.kind = kind;
    it.from = from;
    it.until = until;
    it.weight = weight;
    it.health = health;
    it.aim = aim;
    it.speed = speed;
    it.pay = pay;
    level.roles[level.roles.size] = it;
}

roles()
{
    level.roles = [];
    // four tiers of riflemen, each taking over from the one before
    role( "recruit", "smg", 1, 5, 10, 115, 0.45, 1, 60 );
    role( "regular", "ar", 3, 10, 9, 180, 0.75, 1, 80 );
    role( "hardened", "ar", 7, 16, 9, 280, 1, 1.08, 110 );
    role( "elite", "lmg", 12, 999, 10, 420, 1.3, 1.12, 150 );
    // the specialists between them
    role( "c6", "c6ar", 3, 999, 4, 0, 0.8, 1, 90 );
    role( "rusher", "shotgun", 4, 999, 3, 210, 0.9, 1.22, 110 );
    role( "martyr", "smg", 6, 999, 2, 190, 0.8, 1.05, 110 );
    role( "bomb", "c6smg", 8, 999, 2, 0, 0.8, 1.2, 120 );
    role( "grenadier", "ar", 9, 999, 2, 260, 0.9, 1, 130 );
    role( "heavy", "lmg", 10, 999, 2, 1400, 1.1, 0.85, 300 );
    role( "marksman", "sniper", 11, 999, 1, 220, 1.8, 1, 180 );
}

pick()
{
    // a themed wave: most of it is of the theme's kinds
    if ( isdefined( level.theme ) && ( level.theme.names[0] == "c6" || randomfloat( 1 ) < 0.75 ) )
    {
        it = role_named( level.theme.names[randomint( level.theme.names.size )] );

        if ( isdefined( it ) && isdefined( level.kinds[it.kind] ) && wanted( it ) )
            return it;

        if ( level.theme.names[0] == "c6" )
            return role_named( "c6" );
    }

    list = [];
    total = 0;

    foreach ( it in level.roles )
    {
        if ( !isdefined( level.kinds[it.kind] ) || !wanted( it ) )
            continue;

        // a newcomer comes in small numbers first
        weight = it.weight * max( 0.4, min( 1, 0.4 + 0.2 * ( level.rank - it.from ) ) );
        list[list.size] = it;
        it.now = weight;
        total = total + weight;
    }

    if ( list.size == 0 )
        return level.roles[0];

    roll = randomfloat( total );

    foreach ( it in list )
    {
        roll = roll - it.now;

        if ( roll <= 0 )
            return it;
    }

    return list[0];
}

// Whether a kind of enemy comes in this wave, by the run's rules.
wanted( it )
{
    due = level.rank >= it.from && level.rank <= it.until;
    robot = it.name == "c6" || it.name == "bomb";

    switch ( level.set["etype"] )
    {
        case "soldiers":
            return due && !robot;
        case "robots":
            return it.name == "c6" || robot && due;
        case "rushers":
            return it.name == "rusher";
        case "marksmen":
            return it.name == "marksman";
        case "heavies":
            return it.name == "heavy";
        case "plain":
            return due && it.weight > 8;
    }

    return due;
}

news()
{
    if ( level.set["etype"] != "all" )
        return "";

    i = rank( level.wave - 1 ) + 1;

    if ( level.wave == 1 )
        i = 1;

    for ( words = ""; i <= level.rank && words == ""; i++ )
        words = newcomers( i );

    return words;
}

newcomers( rank )
{
    switch ( rank )
    {
        case 1:
            return "Recruits";
        case 3:
            return "Regulars and C6 robots";
        case 4:
            return "Rushers";
        case 6:
            return "Martyrs";
        case 7:
            return "Hardened soldiers";
        case 8:
            return "C6 bombs";
        case 9:
            return "Grenadiers";
        case 11:
            return "Marksmen";
        case 12:
            return "Elite soldiers";
    }

    return "";
}

// Columns: main role, infantry including reserve, rushers, martyrs, C6 bombs,
// grenadiers, marksmen, heavy soldiers, large robots and delayed boss flag.
classic_wave( tier, wave )
{
    rows = [];
    repeats = 1;
    switch ( tier )
    {
        case 1:
            repeats = 4;
            rows = [
            [ "recruit", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "recruit", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "recruit", 12, 2, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "heavy", 0, 0, 0, 0, 0, 0, 0, 2, 1 ],
            [ "regular", 11, 0, 4, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 13, 0, 4, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 11, 2, 4, 0, 0, 0, 0, 0, 1 ],
            [ "heavy", 0, 0, 0, 0, 0, 0, 1, 0, 1 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 4, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 2, 4, 0, 0, 0, 0, 0, 1 ],
            [ "heavy", 0, 0, 0, 0, 0, 0, 2, 0, 1 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 13, 0, 4, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 13, 3, 4, 0, 0, 0, 0, 0, 1 ],
            [ "heavy", 0, 0, 0, 0, 0, 0, 3, 0, 1 ],
            [ "elite", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 13, 0, 0, 0, 0, 4, 0, 0, 1 ],
            [ "elite", 11, 0, 3, 0, 0, 3, 0, 1, 1 ],
            [ "elite", 9, 0, 3, 3, 0, 3, 0, 1, 0 ],
            [ "elite", 13, 0, 3, 3, 0, 3, 0, 1, 0 ],
            [ "elite", 9, 0, 0, 4, 0, 0, 3, 0, 0 ]
            ];
            break;
        case 2:
            repeats = 6;
            rows = [
            [ "recruit", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "recruit", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "recruit", 13, 3, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 13, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 6, 0, 0, 0, 0, 0, 0, 2, 0 ],
            [ "regular", 11, 0, 3, 2, 0, 0, 0, 0, 1 ],
            [ "regular", 12, 0, 4, 2, 0, 0, 0, 0, 1 ],
            [ "regular", 6, 0, 0, 0, 0, 0, 1, 0, 0 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 0, 0, 0, 2, 0, 0 ],
            [ "hardened", 11, 0, 0, 0, 3, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 2, 3, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 2, 3, 0, 0, 2, 0 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 3, 0, 0, 2, 0, 0 ],
            [ "hardened", 11, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "hardened", 13, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 3, 0, 0, 3, 0, 0 ],
            [ "elite", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 14, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 0, 0, 0, 3, 0 ],
            [ "elite", 13, 0, 0, 0, 3, 4, 0, 0, 1 ],
            [ "elite", 15, 0, 0, 0, 3, 4, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 0, 4, 3, 0, 0 ]
            ];
            break;
        case 3:
            repeats = 4;
            rows = [
            [ "regular", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 12, 0, 0, 3, 0, 0, 0, 0, 1 ],
            [ "regular", 11, 0, 3, 3, 0, 0, 0, 0, 1 ],
            [ "heavy", 0, 0, 3, 3, 0, 0, 1, 1, 0 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 13, 0, 0, 3, 0, 0, 0, 0, 1 ],
            [ "hardened", 11, 0, 0, 3, 0, 3, 0, 0, 1 ],
            [ "heavy", 0, 0, 0, 3, 0, 3, 2, 1, 0 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 13, 0, 0, 3, 0, 0, 0, 0, 1 ],
            [ "hardened", 11, 0, 3, 3, 0, 3, 0, 0, 1 ],
            [ "heavy", 0, 0, 3, 3, 0, 3, 3, 1, 0 ],
            [ "elite", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 15, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 15, 0, 0, 0, 3, 0, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 3, 0, 0, 3, 0 ],
            [ "elite", 13, 0, 4, 0, 3, 3, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 3, 0, 3, 0, 0 ]
            ];
            break;
        case 4:
            repeats = 6;
            rows = [
            [ "regular", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "regular", 13, 0, 0, 3, 0, 0, 0, 0, 1 ],
            [ "hardened", 9, 0, 3, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 11, 0, 3, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 2, 0, 0, 1, 1, 0 ],
            [ "hardened", 10, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 12, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "hardened", 9, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "hardened", 11, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "hardened", 6, 0, 0, 2, 0, 0, 2, 1, 0 ],
            [ "elite", 11, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 13, 0, 0, 0, 0, 0, 0, 0, 1 ],
            [ "elite", 11, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "elite", 13, 0, 3, 0, 3, 0, 0, 0, 1 ],
            [ "elite", 6, 0, 0, 3, 0, 0, 2, 1, 0 ],
            [ "elite", 10, 0, 3, 0, 3, 3, 0, 0, 1 ],
            [ "elite", 11, 0, 3, 0, 3, 3, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 0, 0, 3, 2, 0 ],
            [ "elite", 12, 0, 3, 0, 3, 3, 0, 0, 1 ],
            [ "elite", 13, 0, 3, 0, 3, 3, 0, 0, 1 ],
            [ "elite", 9, 0, 0, 4, 0, 0, 3, 2, 0 ]
            ];
            break;
    }

    past = int( max( 0, wave - rows.size ) );
    index = wave - 1;
    if ( past )
        index = rows.size - repeats + ( past - 1 ) % repeats;

    row = rows[index];
    plan = spawnstruct();
    plan.extra = past;
    plan.bosses = row[8];
    plan.delayed = row[9];
    plan.units = [];
    kinds = [ row[0], "rusher", "martyr", "bomb", "grenadier", "marksman", "heavy" ];
    if ( !isdefined( big() ) || level.role == "enemy" )
    {
        row[7] = row[7] + plan.bosses;
        plan.bosses = 0;
    }

    for ( i = 0; i < kinds.size; i++ )
    {
        role = role_named( kinds[i] );
        if ( !isdefined( level.kinds[role.kind] ) )
            role = role_named( "rusher" );

        for ( j = 0; j < row[i + 1]; j++ )
            plan.units[plan.units.size] = role;
    }

    return plan;
}

run_wave()
{
    level endon( "over" );
    level.rank = rank( level.wave );
    plan = undefined;
    count = int( max( 1, min( 44, 5 + 2 * level.wave ) * level.set["ecount"] ) );
    crowd = int( min( level.set["ealive"], 4 + level.rank ) );
    bosses = 0;
    level.repeat_bonus = 0;
    if ( level.set["preset"] )
    {
        plan = classic_wave( level.set["preset"], level.wave );
        level.repeat_bonus = plan.extra;
        count = plan.units.size;
        bosses = plan.bosses;
        crowd = int( min( level.set["ealive"], 8 + int( level.wave / 3 ) + level.set["preset"] - 1 ) );
    }
    else if ( level.set["boss"] > 0 && level.wave % level.set["boss"] == 0 && isdefined( big() ) )
        bosses = 1 + ( level.rank >= 15 ) + ( level.rank >= 25 );

    level.left = count;
    level.kills = 0;
    level.heads = 0;
    level.began = gettime();
    level.whole = count;

    level.armored = bosses > 0;
    level.boss_due = 0;
    level.last_kill = gettime();
    level.told_last = undefined;
    level.theme = undefined;

    if ( level.armored )
    {
        level.left = level.left + bosses;
        level.whole = level.left;
        level.boss_due = bosses;

        banner_wave( "Armored assault: heavy robots inbound" );

        level thread radio( "Ops", "Heavy robot inbound. Hit it with everything you have.", 4, 1.5 );
        if ( !isdefined( plan ) || !plan.delayed )
            thread boss_wave( bosses );
    }
    else if ( isdefined( wave_theme() ) )
    {
        count = int( max( 1, count * level.theme.scale ) );
        level.left = count;
        level.whole = count;
        banner_wave( level.theme.words );
        level thread radio( "Ops", level.theme.line, 3.5, 1.5 );
    }
    else
    {
        if ( isdefined( plan ) )
            banner_wave( "Tier " + level.set["preset"] + " reinforcement wave" );
        else
            banner_wave( news() );
        level thread radio( "Ops", wave_line(), 3.5, 1.5 );
    }

    level thread taunts();
    level thread recover_stragglers();
    fails = 0;

    // MW3 style: the waves never end, they only grow; a soldier who finds no place to come from is left out
    while ( count > 0 && !stopped() )
    {
        if ( getaiarray( "axis" ).size < crowd )
        {
            chosen = undefined;
            if ( isdefined( plan ) )
                chosen = plan.units[plan.units.size - count];

            if ( one( chosen ) )
            {
                count--;
                fails = 0;
            }
            else
                fails++;

            if ( fails > 10 )
            {
                count--;
                level.left = int( max( 0, level.left - 1 ) );
                fails = 0;
            }
        }

        wait( randomfloatrange( 0.3, 1.2 ) * max( 0.4, 1 - 0.05 * level.rank ) );
    }

    // the wave is over when nobody of it is left, whatever the count says (a robot that blows up is not always "dead")
    while ( !stopped() )
    {
        wait 0.5;
        list = getaiarray( "axis" );

        if ( isdefined( plan ) && plan.delayed && bosses && list.size <= 4 )
        {
            plan.delayed = 0;
            thread boss_wave( bosses );
        }

        if ( list.size == 0 && !isdefined( level.mine ) && level.boss_due <= 0 )
            break;

        if ( level.role == "enemy" )
            continue;

        level.left = int( max( level.left, list.size ) );

        // the last of a wave do not hide
        if ( list.size <= 3 )
        {
            if ( !isdefined( level.told_last ) && list.size > 0 && level.boss_due <= 0 )
            {
                level.told_last = 1;
                level thread radio( "Ops", "Only a few left. Finish them.", 3 );
            }

            foreach ( guy in list )
            {
                guy.goalradius = 200;
                guy.favoriteenemy = level.player;
                guy getenemyinfo( level.player );
            }
        }

        if ( gettime() - level.last_kill > 20000 && list.size <= 4 )
            level.extra["radar"] = int( max( level.extra["radar"], gettime() + 1000 ) );
    }

    level.left = 0;
}

// One the player can get to: on the walkable ground, inside the arena, not under it.
reachable( guy )
{
    on = getclosestpointonnavmesh( guy.origin );
    return isdefined( on ) && distance2d( on, guy.origin ) < 90 && abs( on[2] - guy.origin[2] ) < 90 && inside( guy.origin, 200 );
}

// This runs even when the field is full and more units are waiting to enter.
// Progress belongs to each actor. Fighting one boss cannot mask a stranded unit.
recover_stragglers()
{
    level endon( "wave_done" );

    for (;;)
    {
        wait 2;
        if ( level.role == "enemy" || stopped() )
            continue;

        now = gettime();
        foreach ( guy in getaiarray( "axis" ) )
        {
            if ( !isalive( guy ) || isdefined( guy.m_gone ) )
                continue;

            if ( !isdefined( guy.m_progress ) )
            {
                guy.m_progress = now;
                guy.m_location = guy.origin;
                guy.m_hit = now;
                guy thread recent_damage();
                continue;
            }

            on = reachable( guy );
            if ( now - guy.m_hit < 15000 || ( on && ( guy cansee( level.player ) || distance( guy.origin, guy.m_location ) > 96 ) ) )
            {
                guy.m_progress = now;
                guy.m_location = guy.origin;
                guy.m_relocated = undefined;
                continue;
            }

            if ( now - guy.m_progress < 30000 )
                continue;

            if ( !isdefined( guy.m_relocated ) )
            {
                spot = place();
                if ( isdefined( spot ) && inside( spot.origin, 0 ) )
                {
                    guy _meth_80F1( spot.origin, spot.angles );
                    guy.m_location = spot.origin;
                }
                guy.m_relocated = now;
            }
            else if ( now - guy.m_relocated >= 30000 && !on )
                level thread gone( guy );
            else if ( now - guy.m_relocated >= 30000 )
            {
                // A reachable actor behind cover gets another path, never a free kill.
                guy.m_relocated = undefined;
                guy hunt();
            }
        }
    }
}

recent_damage()
{
    level endon( "wave_done" );
    self endon( "death" );
    for (;;)
    {
        self waittill( "damage" );
        self.m_hit = gettime();
    }
}

// Takes one out for good: killed, and if that does not take (a scripted or crawling one), removed.
gone( guy )
{
    guy.m_gone = 1;

    if ( isalive( guy ) )
        guy dodamage( guy.health + 100000, guy.origin );

    wait 0.5;

    if ( isdefined( guy ) && isalive( guy ) )
    {
        level.left = int( max( 0, level.left - 1 ) );
        guy delete();
    }
}

support_price( tier )
{
    switch ( tier )
    {
        case "veteran":
            return 3500;
        case "allyrobot":
            return 2500;
    }

    return 1500;
}

role_named( name )
{
    foreach ( it in level.roles )
    {
        if ( it.name == name )
            return it;
    }

    return undefined;
}

// MW3 style special waves: from wave 4, every third wave and now and then another, one kind of enemy leads.
wave_theme()
{
    level.theme = undefined;

    if ( level.set["preset"] || level.set["etype"] != "all" || level.role == "enemy" || level.wave < 4 || level.wave % 3 != 1 && randomint( 5 ) > 0 )
        return undefined;

    all = [];
    all[all.size] = theme( "Rush wave: shotgunners charging in", "Shotguns incoming, they're rushing you! Keep your distance.", [ "rusher" ], 1.2 );
    all[all.size] = theme( "Robot wave: C6 units only", "Only robots on this one. Aim for the core.", [ "c6", "bomb" ], 1 );
    all[all.size] = theme( "Sniper wave: marksmen on the high ground", "Marksmen setting up. Stay out of the open.", [ "marksman", "regular" ], 0.8 );
    all[all.size] = theme( "Heavy wave: armored soldiers", "Heavies inbound. They soak up a lot of fire.", [ "heavy", "hardened" ], 0.6 );
    all[all.size] = theme( "Suicide wave: martyrs and C6 bombs", "Bombers! Shoot them before they reach you.", [ "martyr", "bomb" ], 1 );
    all[all.size] = theme( "Grenade wave: keep moving", "Grenadiers. Don't stay in one place.", [ "grenadier", "regular" ], 1 );
    ok = [];

    foreach ( t in all )
    {
        it = role_named( t.names[0] );

        if ( isdefined( it ) && isdefined( level.kinds[it.kind] ) && wanted( it ) )
            ok[ok.size] = t;
    }

    if ( ok.size == 0 )
        return undefined;

    level.theme = ok[randomint( ok.size )];
    return level.theme;
}

theme( words, line, names, scale )
{
    t = spawnstruct();
    t.words = words;
    t.line = line;
    t.names = names;
    t.scale = scale;
    return t;
}

wave_line()
{
    if ( level.wave == 1 )
        return "Contacts inbound. Here they come.";

    if ( level.wave % 10 == 0 )
        return "They are throwing everything they have at you. Hold.";

    lines = [ "More SDF dropping in. Stay in cover.", "New contacts. They are coming from all sides.", "Here comes the next wave. Keep moving.", "Enemy squads closing on your position.", "SDF reinforcements inbound. Do not let them flank you." ];
    return lines[randomint( lines.size )];
}

stopped()
{
    return isdefined( level.jump ) || isdefined( level.won );
}

// Where one comes from: the arena's own places, or ground the player does not see.
// Like an assault: a few come the same way one after the other, and the next few from another side.
place()
{
    spot = place_try();

    if ( !isdefined( spot ) || !in_view( spot.origin ) )
        return spot;

    // never in sight of the way the player looks: the entrance or place most behind them, or none this time
    best = undefined;
    low = 0.34;

    foreach ( list in [ level.entrances, level.points ] )
    {
        foreach ( way in list )
        {
            d = view_dot( way.origin );

            if ( d < low )
            {
                low = d;
                best = way;
            }
        }
    }

    if ( isdefined( best ) )
        level.way = best;

    return best;
}

place_try()
{
    center = level.player.origin;

    if ( level.role == "enemy" && isdefined( level.hero ) )
        center = level.hero.origin;

    if ( isdefined( level.way ) && level.way_left > 0 && distance2d( level.way.origin, center ) > 600 && !in_view( level.way.origin ) )
    {
        level.way_left--;
        return beside( level.way, center );
    }

    level.way_left = randomintrange( 2, 5 );

    // MW3: the wave comes in through the arena's entrances, never one the player looks at
    ways = [];

    foreach ( way in level.entrances )
    {
        if ( !in_view( way.origin ) && distance2d( way.origin, center ) > 500 && !( isdefined( level.way ) && way == level.way ) )
            ways[ways.size] = way;
    }

    if ( ways.size > 0 )
    {
        level.way = ways[randomint( ways.size )];
        return level.way;
    }

    if ( level.points.size > 0 )
    {
        next = level.points[randomint( level.points.size )];

        for ( i = 0; i < 8 && in_view( next.origin ); i++ )
            next = level.points[randomint( level.points.size )];

        if ( isdefined( level.way ) && distance2d( next.origin, level.way.origin ) < 300 )
            next = level.points[randomint( level.points.size )];

        level.way = next;
        return next;
    }

    list = getnodesinradius( center, 2800, 900, 600 );

    if ( list.size < 6 )
        list = getnodesinradius( center, 4500, 500, 1200 );

    if ( list.size == 0 )
        return undefined;

    best = undefined;

    for ( i = 0; i < 30; i++ )
    {
        node = list[randomint( list.size )];

        loose = undefined;

        if ( i >= 25 )
            loose = 1;

        if ( !good_node( node, center, -150 + 450 * ( i >= 20 ), loose ) )
            continue;

        // another side than the last squad's, if there is one
        if ( isdefined( level.way ) && i < 20 && vectordot( vectornormalize( node.origin - center ), vectornormalize( level.way.origin - center ) ) > 0.5 )
            continue;

        best = at_node( node, center );
        break;
    }

    level.way = best;
    return best;
}

good_node( node, center, more, loose )
{
    if ( !isdefined( more ) )
        more = 300;

    if ( isdefined( node.type ) && ( node.type == "Begin" || node.type == "End" ) )
        return 0;

    if ( !inside( node.origin, more ) )
        return 0;

    // never from where the player looks (the last tries take what is left)
    if ( !isdefined( loose ) && in_view( node.origin ) )
        return 0;

    return distance2d( node.origin, center ) > 1600 || !sighttracepassed( level.player geteye(), node.origin + ( 0, 0, 50 ), 0, level.player );
}

at_node( node, center )
{
    spot = spawnstruct();
    spot.origin = node.origin + ( 0, 0, 4 );
    spot.angles = ( 0, vectortoangles( center - node.origin )[1], 0 );
    return spot;
}

beside( way, center )
{
    if ( level.points.size > 0 )
        return way;

    list = getnodesinradius( way.origin, 350, 0, 150 );

    for ( i = 0; i < 6 && list.size > 0; i++ )
    {
        node = list[randomint( list.size )];

        if ( good_node( node, center ) )
            return at_node( node, center );
    }

    return way;
}

one( it )
{
    if ( !isdefined( it ) )
        it = pick();

    if ( isdefined( level.want ) )
    {
        foreach ( other in level.roles )
        {
            if ( other.name == level.want )
                it = other;
        }
    }

    from = level.kinds[it.kind];

    if ( !isdefined( from ) )
        from = level.kinds["smg"];

    spot = place();

    if ( !isdefined( from ) || !isdefined( spot ) )
        return 0;

    from.origin = spot.origin;
    from.angles = spot.angles;
    from.count = 2;
    guy = from scripts\sp\utility::_id_10619( 1 );

    if ( !isdefined( guy ) )
        return 0;

    guy.role = it.name;

    // test count: how many came in where the player looked
    if ( !isdefined( level.came ) )
        level.came = [ 0, 0 ];

    level.came[0]++;

    if ( in_view( spot.origin ) )
        level.came[1]++;

    setdvar( "sv_came", level.came[0] + " in view " + level.came[1] );
    health = it.health;

    if ( health == 0 )
        health = int( guy.health * 1.6 );

    if ( level.set["preset"] )
        health = health * ( 1 + 0.1 * level.repeat_bonus );
    else if ( level.rank > 12 )
        health = health * ( 1 + 0.05 * ( level.rank - 12 ) );

    health = health * level.set["ehealth"];

    if ( level.role == "enemy" )
        health = health * 0.6;   // one man against many

    guy.maxhealth = int( max( 1, health ) );
    guy.health = guy.maxhealth;
    guy.moveplaybackrate = it.speed * level.set["espeed"] * min( 1.5, 1 + 0.05 * level.repeat_bonus );
    aim = it.aim * min( 1.5, 0.8 + 0.03 * level.rank ) * level.set["eaim"];
    aim = aim * ( 1 + 0.2 * level.repeat_bonus );

    if ( isdefined( guy._id_2894 ) )
    {
        guy._id_2894 = guy._id_2894 * aim;
        guy.accuracy = guy._id_2894;
    }

    guy.born = gettime();
    guy hunt();
    guy thread paid( it.pay );
    guy thread rounds();

    switch ( it.name )
    {
        case "rusher":
            guy.goalradius = 120;
            guy.grenadeammo = 0;
            break;
        case "martyr":
            guy thread martyr();
            break;
        case "bomb":
            guy.goalradius = 90;
            guy thread bomb();
            break;
        case "grenadier":
            guy.grenadeammo = 6;
            guy thread thrower();
            break;
        case "heavy":
            guy.minpaindamage = 200;
            guy.goalradius = 350;
            break;
        case "marksman":
            guy.goalradius = 1400;
            break;
    }

    return 1;
}

martyr()
{
    self endon( "taken" );
    self waittill( "death" );

    if ( isdefined( self ) )
        magicgrenademanual( "frag", self.origin + ( 0, 0, 24 ), ( randomintrange( -40, 40 ), randomintrange( -40, 40 ), 60 ), 1.6 );
}

// A robot that runs up and goes off; shot down before, it does no harm.
bomb()
{
    self endon( "death" );

    for (;;)
    {
        wait 0.2;
        target = prey();

        if ( !isdefined( target ) || distance( target.origin, self.origin ) > 130 )
            continue;

        playfxontag_safe( self );
        wait 0.5;
        magicgrenademanual( "frag", self.origin + ( 0, 0, 30 ), ( 0, 0, 10 ), 0.1 );
        self dodamage( self.health + 1000, self.origin );
        return;
    }
}

playfxontag_safe( guy )
{
    guy playsound( "weap_pickup_scan_plr" );
}

thrower()
{
    self endon( "death" );

    for (;;)
    {
        wait( randomfloatrange( 6, 11 ) );
        target = prey();

        if ( isdefined( target ) )
            throw_at( self, target );
    }
}

throw_at( guy, target )
{
    far = distance( target.origin, guy.origin );

    if ( far < 250 || far > 1200 || !sighttracepassed( guy geteye(), target geteye(), 0, guy ) )
        return;

    time = far / 700;
    way = ( target.origin - guy.origin ) / time + ( 0, 0, 400 * time );
    magicgrenademanual( "frag", guy geteye() + ( 0, 0, 12 ), way, time + 0.8 );
}

prey()
{
    if ( level.role != "enemy" )
        return level.player;

    if ( isdefined( level.hero ) && isalive( level.hero ) )
        return level.hero;

    return undefined;
}

hunt()
{
    self.ignoreall = 0;
    self.goalradius = 500;
    target = prey();

    if ( isdefined( target ) )
        self setgoalentity( target );
}

paid( pay )
{
    self endon( "taken" );
    self waittill( "death", by, how );
    level.left = int( max( 0, level.left - 1 ) );
    if ( isdefined( self ) && isdefined( self.m_gone ) )
        return;
    level.last_kill = gettime();

    if ( level.role == "enemy" )
        return;

    if ( isdefined( by ) && isplayer( by ) )
    {
        level.kills++;
        head = isdefined( how ) && how == "MOD_HEAD_SHOT";

        if ( head )
        {
            level.heads++;
            pay = pay + 50;
        }

        earn( pay, head );
        prize();
    }
    else if ( pay >= 1000 )
        earn( pay, 0 );
    else
        level.cash = int( level.cash + 25 * level.set["pay"] );
}

// What the player's own upgrades make of a kill.
prize()
{
    p = level.player;

    if ( level.extra["adrenaline"] && p.health > 1 )
        heal( min( 1, p.health / p.maxhealth + 0.2 ) );

    gun = p getcurrentprimaryweapon();

    if ( level.extra["scavenger"] && gun != "none" && randomint( 100 ) < 40 )
        p setweaponammostock( gun, p getweaponammostock( gun ) + weaponclipsize( gun ) );
}

// Stronger rounds: what a hit of the player's does, and some more.
rounds()
{
    self endon( "death" );

    for (;;)
    {
        self waittill( "damage", hurt, by, way, spot, how );

        if ( level.extra["power"] > 0 && isdefined( by ) && isplayer( by ) && isdefined( how ) && ( issubstr( how, "BULLET" ) || how == "MOD_HEAD_SHOT" ) )
            self dodamage( hurt * 0.25 * level.extra["power"], spot, by );
    }
}

// ---- the heavy robots ---------------------------------------------------------------------------------------------
big()
{
    if ( isdefined( level.kinds["c12"] ) )
        return "c12";

    if ( isdefined( level.kinds["c8"] ) )
        return "c8";

    return undefined;
}

boss_wave( count )
{
    level endon( "wave_done" );

    for ( i = 0; i < count; i++ )
    {
        wait 4;

        if ( stopped() )
            return;

        boss();
        level.boss_due--;
        wait 14;
    }
}

boss()
{
    name = big();

    if ( !isdefined( name ) )
    {
        level.left--;
        return;
    }

    if ( isdefined( level.arena.open ) )
        level thread [[ level.arena.open ]]();

    from = level.kinds[name];
    from.count = 2;

    if ( !isdefined( level.arena.bossplace ) )
    {
        spot = place();

        if ( isdefined( spot ) )
        {
            from.origin = spot.origin;
            from.angles = spot.angles;
        }
    }

    guy = from scripts\sp\utility::_id_10619( 1 );

    if ( !isdefined( guy ) )
    {
        level.left--;
        return;
    }

    guy.goalradius = 800;

    if ( name == "c12" )
    {
        guy._id_1FBB = "c12";
        guy _id_0A05::_id_3554();
        guy _id_0A05::_id_3540();
        guy scripts\engine\utility::delaythread( 4, _id_0A05::_id_3551, 1 );
        guy hunt();
        guy.goalradius = 800;
        guy thread boss_armor();
    }
    else
    {
        guy.maxhealth = int( guy.health * ( 1 + 0.1 * level.wave ) );
        guy.health = guy.maxhealth;
        guy hunt();
        guy thread boss_health();
    }

    guy thread paid( 1500 + 100 * level.wave );
    guy thread boss_said();
}

boss_said()
{
    self waittill( "death" );
    if ( isdefined( self ) && isdefined( self.m_gone ) )
        return;
    level thread radio( "Ops", "Heavy robot down. Good work.", 3 );
}

boss_health()
{
    level.bosses++;

    while ( isdefined( self ) && isalive( self ) )
    {
        level.bosspart = int( 100 * self.health / self.maxhealth );
        wait 0.1;
    }

    boss_done();
}

boss_done()
{
    level.bosses--;

    if ( level.bosses <= 0 )
    {
        level.bosses = 0;
        level.bosspart = undefined;
    }
}

boss_gone()
{
    level.bosses++;
    self waittill( "death" );
    boss_done();
}

boss_armor()
{
    self endon( "death" );
    thread boss_gone();
    most = 40 + 4 * level.wave;
    self.hits = 0;
    thread boss_hits();
    wait 0.2;
    self notify( "can_damage_rocket" );
    half = 0;

    while ( self.hits < most )
    {
        level.bosspart = 100 - int( 100 * self.hits / most );

        if ( !half && self.hits * 2 >= most )
        {
            half = 1;
            lose_part( "left_arm" );
        }

        wait 0.05;
    }

    level.bosspart = 0;
    lose_part( "right_arm" );
    wait 0.5;

    if ( !scripts\asm\asm_bb::bb_isselfdestruct() )
        lose_part( "left_leg" );

    // its armor is gone: it does not hold the wave up for long
    wait 8;
    self dodamage( self.health + 100000, self.origin, level.player );
}

boss_hits()
{
    self endon( "death" );

    for (;;)
    {
        self waittill( "bullethit", by );
        self.m_hit = gettime();

        if ( isdefined( by ) && isplayer( by ) )
            self.hits++;
    }
}

lose_part( part )
{
    if ( scripts\asm\asm_bb::ispartdismembered( part ) )
        return;

    self _meth_850B( 5000, part, "upper" );
    self _meth_850B( 5000, part, "lower" );
    self _meth_850B( 5000, part );
}

// ---- the screen. Numbers go through setvalue: every new text uses up a place in the game's table of texts. ---------
text( x, y, size, across, side )
{
    e = newhudelem();
    e.x = x;
    e.y = y;
    e.horzalign = across;
    e.alignx = side;
    e.vertalign = "top";
    e.aligny = "top";
    e.font = "default";
    e.fontscale = size;
    e.color = ( 1, 1, 1 );
    e.sort = 10;
    e.hidewheninmenu = 1;
    return e;
}

bar( x, y, wide, high, color, alpha, sort )
{
    e = newhudelem();
    e.x = x;
    e.y = y;
    e.horzalign = "left_adjustable";
    e.alignx = "left";
    e.vertalign = "top";
    e.aligny = "top";
    e setshader( "white", wide, high );
    e.color = color;
    e.alpha = alpha;
    e.sort = sort;
    e.hidewheninmenu = 1;
    return e;
}

info( name, label, x, y, offset, size, color )
{
    words = text( x, y, size, "left_adjustable", "left" );
    words settext( label );
    words.alpha = 0;
    words.color = ( 0.72, 0.76, 0.8 );
    number = text( x + offset, y, size, "left_adjustable", "left" );
    number.alpha = 0;
    number.color = color;
    level.h_info[name] = words;
    level.h_info[name + "#"] = number;
}

middle( name, y, size, color )
{
    e = text( 0, y, size, "center", "center" );
    e.color = color;
    e.alpha = 0;
    level.h_info[name] = e;
}

corner( name, label, x, y, offset, size, color )
{
    info( name, label, x, y, offset, size, color );

    foreach ( e in [ level.h_info[name], level.h_info[name + "#"] ] )
    {
        e.horzalign = "right_adjustable";
        e.vertalign = "bottom_adjustable";
        e.aligny = "bottom";
    }
}

// ---- the minimap: the plugin draws it over every frame from two values, so it turns and slides with the view ------
// "survival map: <count> <shown> <x> <y> <yaw>" and a word per thing on it: e<id> x y flags (an enemy; 1: other floor,
// 2: stays on the map's edge when out of reach), f<id> x y (a friend), d<n> x y (a terminal).
// "survival grid: <x> <y> <step> <reach> <edge> <cells>": the walkable ground, one hex digit per four cells.
map()
{
    level.m_on = 1;
    level.m_ids = 0;
    setdvar( "sv_mapgrid", "survival grid: none" );
    setdvar( "sv_map", "survival map: 0 0 0 0 0" );
}

map_show( on )
{
    level.m_on = on;
}

map_think()
{
    thread map_ground();
    count = 0;

    for (;;)
    {
        wait 0.05;
        p = level.player;
        count++;
        on = level.m_on && !isdefined( level.film );
        words = "survival map: " + count + " " + on + " " + int( p.origin[0] ) + " " + int( p.origin[1] ) + " " + int( p getplayerangles()[1] );

        if ( !on )
        {
            setdvar( "sv_map", words );
            continue;
        }

        near = level.extra["radar"] > gettime();
        now = gettime();
        n = 0;

        foreach ( guy in getaiarray( "axis" ) )
        {
            if ( n >= 24 )
                break;

            // who sees the player is looked up four times a second, not every frame
            if ( !isdefined( guy.m_look ) || now > guy.m_look )
            {
                guy.m_look = now + 250;
                guy.m_seen = distancesquared( guy.origin, p.origin ) < 810000 || guy cansee( p );
            }

            if ( !near && !guy.m_seen )
                continue;

            words = words + " e" + map_id( guy ) + " " + int( guy.origin[0] ) + " " + int( guy.origin[1] ) + " " + ( ( abs( guy.origin[2] - p.origin[2] ) > 120 ) + 2 * near );
            n++;
        }

        foreach ( guy in getaiarray( "allies" ) )
            words = words + " f" + map_id( guy ) + " " + int( guy.origin[0] ) + " " + int( guy.origin[1] );

        for ( i = 0; i < level.crates.size; i++ )
        {
            if ( isdefined( level.crates[i] ) )
                words = words + " d" + i + " " + int( level.crates[i].origin[0] ) + " " + int( level.crates[i].origin[1] );
        }

        setdvar( "sv_map", words );
    }
}

map_id( guy )
{
    if ( !isdefined( guy.m_id ) )
    {
        level.m_ids++;
        guy.m_id = level.m_ids;
    }

    return guy.m_id;
}

// The walkable ground of the whole arena on a grid fixed to the world, looked up once (a few points a frame). Where the
// navigation reaches but no floor is loaded (a part of the mission that is not there), the arena ends before it.
map_ground()
{
    step = 200;
    at = level.arena.spot;
    reach = int( ( level.arena.wide + 200 ) / step );
    cells = [];
    rings = [];
    holes = [];
    asked = 0;

    for ( k = 0; k <= reach + 1; k++ )
    {
        rings[k] = 0;
        holes[k] = 0;
    }

    for ( i = 0 - reach; i <= reach; i++ )
    {
        for ( j = 0 - reach; j <= reach; j++ )
        {
            spot = ( at[0] + i * step, at[1] + j * step, at[2] );
            cells[cells.size] = 0;

            if ( distance2d( spot, at ) > level.arena.wide + 150 )
                continue;

            on = getclosestpointonnavmesh( spot );
            asked++;

            if ( isdefined( on ) && distance2d( on, spot ) < 70 && abs( on[2] - at[2] ) < level.arena.low )
            {
                k = int( distance2d( on, at ) / step );
                rings[k]++;

                if ( bullettracepassed( on + ( 0, 0, 40 ), on - ( 0, 0, 60 ), 0, undefined ) )
                    holes[k]++;
                else
                    cells[cells.size - 1] = 1;
            }

            if ( asked % 12 == 0 )
                wait 0.05;
        }
    }

    // the first ring, past the middle, where a third of the ground has no floor is where the arena stops
    for ( k = 5; k <= reach; k++ )
    {
        if ( rings[k] >= 4 && holes[k] * 3 > rings[k] )
        {
            level.arena.wide = max( 1100, min( level.arena.wide, k * step - 60 ) );
            break;
        }
    }

    digits = "0123456789abcdef";
    words = "";

    for ( i = 0; i < cells.size; i += 4 )
    {
        v = 0;

        for ( b = 0; b < 4; b++ )
        {
            v = v * 2;

            if ( i + b < cells.size && cells[i + b] )
                v++;
        }

        words = words + digits[v];
    }

    setdvar( "sv_mapgrid", "survival grid: " + int( at[0] ) + " " + int( at[1] ) + " " + step + " " + reach + " " + int( level.arena.wide ) + " " + words );
    level.m_ground = 1;
    level notify( "m_ground" );
}

// ---- the edge of the arena: past it a mission has parts that are not there ------------------------------------------
// Near the edge the player is warned and slowed, at it pushed back in; past it, or fallen, put back where it was fine.
edge()
{
    thread edge_marks();
    thread edge_enemies();
    p = level.player;
    last = p.origin;
    said = 0;

    for (;;)
    {
        wait 0.05;

        if ( isdefined( level.cheat ) && isdefined( level.cheat["noclip"] ) && level.cheat["noclip"] || p islinked() || isdefined( level.film ) )
        {
            last = p.origin;
            continue;
        }

        gap = distance2d( p.origin, level.arena.spot ) - level.arena.wide;
        fallen = p.origin[2] < level.arena.spot[2] - level.arena.low;

        if ( gap < -80 && !fallen )
        {
            if ( p isonground() )
                last = p.origin;

            continue;
        }

        if ( gettime() > said )
        {
            said = gettime() + 4000;
            say( "The edge of the arena", 2 );
            p playsound( "helmet_critical_beep" );
        }

        to = level.arena.spot - p.origin;
        to = vectornormalize( ( to[0], to[1], 0 ) );

        if ( gap > 50 || fallen )
        {
            // past it: back to the last place inside, or the middle
            if ( !inside( last, -40 ) || last[2] < level.arena.spot[2] - level.arena.low )
                last = getclosestpointonnavmesh( level.arena.spot );

            p setorigin( last );
            p setvelocity( ( to[0] * 120, to[1] * 120, 0 ) );
            continue;
        }

        if ( gap > -20 )
        {
            // at it: whatever carries the player out is taken away, and a push brings them in
            v = p getvelocity();
            out = 0 - vectordot( v, to );
            push = max( 0, out ) + 90 + 4 * max( 0, gap );
            p setvelocity( v + to * push );
        }
    }
}

inside( origin, more )
{
    return distance2d( origin, level.arena.spot ) < level.arena.wide + more && origin[2] > level.arena.spot[2] - level.arena.low;
}

edge_marks()
{
    // the marks go where the edge ends up once the ground is known
    if ( !isdefined( level.m_ground ) )
        level waittill( "m_ground" );

    // one piece measured: its long side runs along the edge, pieces end to end
    probe = spawn( "script_model", level.arena.spot );
    probe setmodel( level.arena.mark );
    probe.angles = ( 0, 0, 0 );
    wait 0.05;
    x = abs( probe getpointinbounds( 1, 0, 0 )[0] - probe getpointinbounds( -1, 0, 0 )[0] );
    y = abs( probe getpointinbounds( 0, 1, 0 )[1] - probe getpointinbounds( 0, -1, 0 )[1] );
    tall = probe getpointinbounds( 0, 0, 1 )[2] - probe getpointinbounds( 0, 0, -1 )[2];
    probe delete();
    turn = 90;   // the long side is the model's forward: it faces along the edge
    long = x;

    if ( y > x )
    {
        turn = 0;
        long = y;
    }

    if ( long < 24 || long > 400 )
        long = 64;

    if ( tall < 8 || tall > 300 )
        tall = 40;

    wide = level.arena.wide + 30;
    count = int( 6.2832 * wide / ( long - 2 ) ) + 1;
    left = 300;   // never crowd the level's own entities
    walls = 0;
    run = 0;

    ground = [];

    for ( i = 0; i < count; i++ )
    {
        if ( i % 8 == 0 )
            wait 0.05;

        out = anglestoforward( ( 0, i * 360 / count, 0 ) );
        spot = level.arena.spot + out * wide;
        on = getclosestpointonnavmesh( spot );

        // only where walkable ground reaches the edge: elsewhere a wall or a drop is the border already
        if ( isdefined( on ) && distance2d( on, spot ) < 90 && abs( on[2] - level.arena.spot[2] ) < level.arena.low )
            ground[i] = on;
    }

    gate = edge_entrances( ground, count, wide, long );
    setdvar( "sv_edge", "piece " + int( long ) + " places " + count + " ground " + ground.size + " ways " + level.entrances.size );

    for ( i = 0; i < count && walls < left; i++ )
    {
        if ( i % 8 == 0 )
            wait 0.05;

        // no ground, or an entrance: a gap in the wall
        if ( !isdefined( ground[i] ) || isdefined( gate[i] ) )
        {
            run = 0;
            continue;
        }

        angles = ( 0, i * 360 / count, 0 );
        out = anglestoforward( angles );
        spot = level.arena.spot + out * wide;
        on = ground[i];
        at = scripts\engine\utility::drop_to_ground( ( spot[0], spot[1], on[2] + 40 ), 10, -200 );

        if ( abs( at[2] - on[2] ) > 60 )
            at = on;

        e = spawn( "script_model", at );
        e.angles = angles + ( 0, turn, 0 );
        e setmodel( level.arena.mark );
        walls++;

        if ( isdefined( level.arena.lamp ) && run % 4 == 0 )
        {
            lamp = spawn( "script_model", at + ( 0, 0, tall ) );

            // a cone stands on the ground before the wall, a light on top of it
            if ( issubstr( level.arena.lamp, "cone" ) )
                lamp.origin = at - out * 28;

            lamp.angles = angles + ( 0, 180, 0 );
            lamp setmodel( level.arena.lamp );
            lamp notsolid();
        }

        run++;
    }
}

// The ways in: up to six gaps in the edge's wall, spread round it, each about 220 units wide, where walkable ground
// crosses the edge. Enemies come in through them (place()), from behind the player when they can.
edge_entrances( ground, count, wide, long )
{
    gate = [];
    level.entrances = [];
    half = int( 110 / long ) + 1;
    seen = [];

    for ( i = 0; i < count; i++ )
    {
        if ( isdefined( ground[i] ) )
            seen[seen.size] = i;
    }

    if ( seen.size == 0 )
        return gate;

    // each stretch of walkable ground that crosses the edge (a street, a corridor) is a way in; a long one gets
    // one more every 40 degrees
    taken = [];
    first = seen[0];

    // start where the ground breaks, so a stretch across 0 degrees is one stretch
    for ( i = 0; i < count; i++ )
    {
        if ( isdefined( ground[i] ) && !isdefined( ground[( i + count - 1 ) % count] ) )
        {
            first = i;
            break;
        }
    }

    size = 0;
    step = int( 40 * count / 360 );

    for ( k = 0; k <= count; k++ )
    {
        i = ( first + k ) % count;

        if ( k < count && isdefined( ground[i] ) )
        {
            size++;
            continue;
        }

        if ( size > 0 )
        {
            ways = 1 + int( size / step );

            for ( w = 0; w < ways; w++ )
                taken[taken.size] = ( i - size + int( ( w + 0.5 ) * size / ways ) + count ) % count;
        }

        size = 0;
    }

    // at most eight, spread out
    if ( taken.size > 8 )
    {
        few = [];

        for ( w = 0; w < 8; w++ )
            few[w] = taken[int( w * taken.size / 8 )];

        taken = few;
    }

    foreach ( i in taken )
    {
        for ( k = 0 - half; k <= half; k++ )
            gate[( i + k + count ) % count] = 1;

        angles = ( 0, i * 360 / count, 0 );
        into = getclosestpointonnavmesh( level.arena.spot + anglestoforward( angles ) * ( wide - 160 ) );

        if ( !isdefined( into ) || !inside( into, 0 ) )
            into = ground[i];

        way = spawnstruct();
        way.origin = into + ( 0, 0, 4 );
        way.angles = ( 0, angles[1] + 180, 0 );
        level.entrances[level.entrances.size] = way;
    }

    return gate;
}

// Seen in the player's view: within 70 degrees of where they look.
in_view( origin )
{
    return view_dot( origin ) > 0.34;
}

view_dot( origin )
{
    p = level.player;
    to = origin - p.origin;
    to = vectornormalize( ( to[0], to[1], 0 ) );
    return vectordot( to, anglestoforward( ( 0, p getplayerangles()[1], 0 ) ) );
}

// Enemies stay in too: one who strays out is put back at a place in the arena.
edge_enemies()
{
    for (;;)
    {
        wait 1;

        foreach ( guy in getaiarray( "axis" ) )
        {
            if ( !isdefined( guy.born ) || gettime() - guy.born < 3000 || ( inside( guy.origin, 350 ) || isdefined( guy.unittype ) && guy.unittype == "c12" && inside( guy.origin, 900 ) ) && reachable_soon( guy ) )
                continue;

            spot = place();

            if ( isdefined( spot ) && inside( spot.origin, 0 ) )
                guy _meth_80F1( spot.origin, spot.angles );
        }
    }
}

// One off the walkable ground for a few seconds (in a wall, on a ledge, fallen through) counts as out.
reachable_soon( guy )
{
    if ( reachable( guy ) || isdefined( guy.unittype ) && guy.unittype == "c12" )
    {
        guy.m_off = undefined;
        return 1;
    }

    if ( !isdefined( guy.m_off ) )
        guy.m_off = gettime();

    return gettime() - guy.m_off < 6000;
}

// ---- voices: the game's own battle chatter, and what is said on the radio ----------------------------------------
chatter()
{
    if ( !isdefined( anim ) )
        return;

    scripts\sp\utility::_id_28D8( "axis" );
    scripts\sp\utility::_id_28D8( "allies" );
}

// A line on the radio: who says it and what, low in the middle; a later line waits for the one before.
radio( who, words, time, delay )
{
    if ( isdefined( delay ) )
        wait( delay );

    while ( isdefined( level.radio_until ) && gettime() < level.radio_until )
        wait 0.1;

    if ( !isalive( level.player ) && level.role != "enemy" )
        return;

    color = "^3";

    if ( who == "SDF" )
        color = "^1";
    else if ( who == "Ally" )
        color = "^2";

    level.radio_until = gettime() + int( time * 1000 ) + 300;
    e = level.h_info["radio"];
    e settext( color + who + ":^7 " + words );
    e.alpha = 0;
    e fadeovertime( 0.2 );
    e.alpha = 1;
    level.player playsound( "ges_plr_radio_on" );
    level notify( "radio" );
    level endon( "radio" );
    wait( time );
    e fadeovertime( 0.4 );
    e.alpha = 0;
}

// The enemy's own radio, overheard now and then while a wave lasts.
taunts()
{
    level endon( "wave_done" );
    level notify( "taunts" );
    level endon( "taunts" );
    wave = level.wave;
    lines = [ "Find him. Close in from every side.", "Flank left. Push, push!", "He cannot hold out forever.", "Squad two, move up. Cover them.", "Target spotted near the terminals.", "Bring the robots forward.", "Keep the pressure on him.", "Death before surrender!" ];

    for (;;)
    {
        wait( randomfloatrange( 14, 26 ) );

        if ( wave != level.wave || stopped() || level.role == "enemy" )
            return;

        if ( getaiarray( "axis" ).size >= 2 )
            level thread radio( "SDF", lines[randomint( lines.size )], 3 );
    }
}

// ---- the opening film: the arena from above, round to where the player stands -----------------------------------
intro()
{
    p = level.player;
    level.film = 1;
    map_show( 0 );
    ui_mode( "film" );
    level.ui_keys = [];
    p freezecontrols( 1 );
    p disableweapons();
    at = p.origin;
    angles = p getplayerangles();
    middle = level.arena.spot + ( 0, 0, 60 );
    // as high as the roof lets it, and as far out as the walls do
    up = bullettrace( middle, middle + ( 0, 0, 420 ), 0, undefined )["fraction"] * 420 - 40;
    up = max( 80, up );
    path = [];

    for ( i = 0; i < 3; i++ )
    {
        dir = anglestoforward( ( 0, level.arena.yaw + 160 + 55 * i, 0 ) );
        top = middle + ( 0, 0, up );
        far = bullettrace( top, top + dir * 700, 0, undefined )["fraction"] * 700 - 50;
        path[i] = top + dir * max( 120, far );
    }

    for ( i = 0; i < 2; i++ )
    {
        level.h_film[i] setshader( "white", 640, 1 );
        level.h_film[i].alpha = 1;
        level.h_film[i] scaleovertime( 0.6, 640, 56 );
    }

    cam = spawn( "script_model", path[0] - ( 0, 0, 60 ) );
    cam setmodel( "tag_origin" );
    cam.angles = vectortoangles( middle - path[0] );
    p playerlinktodelta( cam, "tag_origin", 1, 0, 0, 0, 0, 1 );
    level.h_info["radio"].y = 400;
    level thread radio( "Ops", level.arena.title + ". SDF forces are converging on you.", 3.5, 0.6 );
    level thread radio( "Ops", "Hold out as long as you can. We will keep the credits coming.", 3.5 );
    skip = 0;

    for ( i = 1; i < 4 && !skip; i++ )
    {
        if ( i < 3 )
        {
            to = path[i];
            look = vectortoangles( middle - to );
            time = 2.6;
        }
        else
        {
            to = at + ( 0, 0, 60 );
            look = angles;
            time = 1.8;
        }

        cam moveto( to - ( 0, 0, 60 ), time, time * 0.3, time * 0.3 );
        cam rotateto( look, time, time * 0.3, time * 0.3 );

        for ( t = 0; t < time && !skip; t = t + 0.05 )
        {
            wait 0.05;
            skip = film_skipped();
        }
    }

    p unlink();
    cam delete();
    p setorigin( at );
    p setplayerangles( angles );
    level notify( "radio" );
    level.radio_until = undefined;
    level.h_info["radio"].alpha = 0;
    level.h_info["radio"].y = 330;

    for ( i = 0; i < 2; i++ )
    {
        level.h_film[i] scaleovertime( 0.4, 640, 1 );
        level.h_film[i] fadeovertime( 0.4 );
        level.h_film[i].alpha = 0;
    }

    ui_mode( "off" );
    p freezecontrols( 0 );
    p enableweapons();
    level.film = undefined;
    map_show( 1 );
}

film_skipped()
{
    foreach ( key in level.ui_keys )
    {
        if ( key == "esc" || key == "enter" || key == "back" )
            return 1;
    }

    level.ui_keys = [];
    return level.player usebuttonpressed() || level.player meleebuttonpressed();
}

revived()
{
    setblur( 6, 0.1 );
    earthquake( 0.35, 0.8, self.origin, 600 );
    wait 0.4;
    setblur( 0, 0.8 );
}

hud()
{
    amber = ( 1, 0.82, 0.3 );
    white = ( 1, 1, 1 );
    level.h_info = [];
    // bottom right, above the ammunition: armor and money
    corner( "armor", "Armor", -132, -104, 46, 1.3, ( 0.55, 0.78, 1 ) );
    corner( "cash", "$", -132, -84, 14, 1.9, ( 0.6, 1, 0.6 ) );
    map();
    // under the map: the wave and who is left of it
    level.h_back1 = bar( 12, 129, 114, 36, ( 0.02, 0.04, 0.06 ), 0, 1 );
    info( "wave", "WAVE", 18, 131, 44, 1.5, amber );
    info( "left", "Enemies", 18, 151, 58, 1.05, ( 1, 0.55, 0.5 ) );
    // the score while the player is the enemy
    level.h_back2 = bar( 14, 172, 172, 26, ( 0, 0, 0 ), 0, 1 );
    level.h_boss = bar( 22, 192, 154, 3, ( 1, 0.35, 0.2 ), 0, 3 );
    info( "you", "You", 22, 175, 30, 1.1, white );
    info( "hero", "Hero", 66, 175, 36, 1.1, white );
    info( "health", "Health", 116, 175, 46, 1.1, ( 1, 0.6, 0.4 ) );
    // a heavy robot's armor, top middle
    level.h_bigback = bar( 0, 22, 244, 10, ( 0, 0, 0 ), 0, 1 );
    level.h_bigback.horzalign = "center";
    level.h_bigback.alignx = "center";
    level.h_big = bar( -120, 25, 240, 4, ( 1, 0.35, 0.2 ), 0, 3 );
    level.h_big.horzalign = "center";
    middle( "big", 8, 1, ( 1, 0.6, 0.5 ) );
    level.h_info["big"] settext( "HEAVY ROBOT" );
    // what is said on the radio, low in the middle
    middle( "radio", 330, 1.2, white );
    level.h_info["radio"].sort = 30;
    // the opening film's black bars
    level.h_film = [];

    for ( i = 0; i < 2; i++ )
    {
        e = newhudelem();
        e.x = 0;
        e.y = i * 480;
        e.horzalign = "fullscreen";
        e.vertalign = "fullscreen";
        e.alignx = "left";
        e.aligny = "top";

        if ( i )
            e.aligny = "bottom";

        e setshader( "white", 640, 1 );
        e.color = ( 0, 0, 0 );
        e.alpha = 0;
        e.sort = 40;
        e.foreground = 1;
        level.h_film[i] = e;
    }
    level.h_line = bar( 0, 108, 2, 2, amber, 0, 9 );
    level.h_line.horzalign = "center";
    level.h_line.alignx = "center";
    middle( "title", 84, 2.4, amber );
    middle( "under", 112, 1.4, white );
    middle( "use", 262, 1.35, white );
    middle( "next", 40, 1.3, white );
    level.h_info["next"] settext( "Next wave in" );
    middle( "nextn", 40, 1.3, amber );
    level.h_info["nextn"].x = 62;
    middle( "skip", 56, 1, ( 0.75, 0.8, 0.85 ) );
    level.h_info["skip"] settext( "Press [{+gostand}] to start the next wave" );
    middle( "earn", 206, 1.5, ( 0.6, 1, 0.6 ) );
    level.h_info["earn"] settext( "+$" );
    level.h_info["earn"].x = 22;
    middle( "earnn", 206, 1.5, ( 0.6, 1, 0.6 ) );
    level.h_info["earnn"].x = 34;
    level.h_info["earnn"].alignx = "left";
    middle( "head", 222, 1.1, amber );
    level.h_info["head"] settext( "Headshot" );
    level.h_info["head"].x = 38;
    names = [ "Kills", "Headshots", "Time bonus  $", "Wave bonus  $" ];

    for ( i = 0; i < 4; i++ )
    {
        middle( "s" + i, 150 + 18 * i, 1.3, ( 0.8, 0.84, 0.88 ) );
        level.h_info["s" + i] settext( names[i] );
        level.h_info["s" + i].alignx = "right";
        level.h_info["s" + i].x = 8;
        middle( "n" + i, 150 + 18 * i, 1.3, white );
        level.h_info["n" + i].alignx = "left";
        level.h_info["n" + i].x = 18;
    }
}

show_number( name, on, value )
{
    words = level.h_info[name];
    number = level.h_info[name + "#"];
    words.alpha = on;
    number.alpha = on;

    if ( on )
        number setvalue( int( value ) );
}

wide( e, share, most, high )
{
    share = max( 0, min( 1, share ) );
    e.alpha = 0.95 * ( share > 0 );
    e setshader( "white", int( max( 1, most * share ) ), high );
}

hud_think()
{
    for (;;)
    {
        p = level.player;
        enemy = level.role == "enemy";
        health = 0;

        if ( isdefined( level.hero ) && isalive( level.hero ) )
            health = 100 * level.hero.health / level.hero.maxhealth;

        waits = isdefined( level.next ) && level.next > 0;
        // the money runs up or down to what there is
        gap = level.cash - level.h_cash;

        if ( abs( gap ) < 5 )
            level.h_cash = level.cash;
        else
            level.h_cash = int( level.h_cash + gap * 0.4 );

        show_number( "cash", 1, level.h_cash );
        show_number( "armor", !enemy, level.armor );

        if ( level.armor < 100 )
            level.h_info["armor#"].color = ( 1, 0.35, 0.3 );
        else
            level.h_info["armor#"].color = ( 0.55, 0.78, 1 );

        film = isdefined( level.film );
        show_number( "wave", !film && level.wave + waits > 0, level.wave + ( waits && !enemy ) );
        show_number( "left", !film && !enemy && level.left > 0 && !waits, level.left );
        level.h_back1.alpha = 0.55 * ( !film && level.wave > 0 );
        big = !film && !enemy && isdefined( level.bosspart ) && level.bosses > 0;
        level.h_bigback.alpha = 0.5 * big;
        level.h_info["big"].alpha = big;

        if ( big )
            wide( level.h_big, level.bosspart / 100, 240, 4 );
        else
            level.h_big.alpha = 0;

        show_number( "you", enemy, level.score_you );
        show_number( "hero", enemy, level.score_hero );
        show_number( "health", enemy, health );
        level.h_back2.alpha = 0.5 * enemy;
        wide( level.h_boss, health * enemy / 100, 154, 3 );
        timed = waits && level.next < 1000;
        waits = waits && !isdefined( level.shop );
        timed = timed && waits;
        level.h_info["next"].alpha = timed;
        level.h_info["nextn"].alpha = timed;
        level.h_info["skip"].alpha = 0.9 * ( waits && isdefined( level.can_ready ) );

        if ( timed )
            level.h_info["nextn"] setvalue( int( level.next + 0.5 ) );

        wait 0.1;
    }
}

banner( title, under, time )
{
    // a terminal's screen is up: the news waits for the radio line and the map
    if ( isdefined( level.shop ) )
        return;

    e = level.h_info["title"];
    e settext( title );
    e.alpha = 0;
    e.fontscale = 3;
    e fadeovertime( 0.2 );
    e.alpha = 1;
    e changefontscaleovertime( 0.2 );
    e.fontscale = 2.2;
    level.h_info["under"] settext( under );
    level.h_info["under"].alpha = 0;
    level.h_info["under"] fadeovertime( 0.4 );
    level.h_info["under"].alpha = under != "";
    level.h_line.alpha = 0.9;
    level.h_line setshader( "white", 2, 2 );
    level.h_line scaleovertime( 0.3, 240, 2 );
    thread unsay( time );
}

banner_wave( under )
{
    if ( level.armored )
    {
        banner( "Armored wave " + level.wave, under, 5 );
        earthquake( 0.2, 1.5, level.player.origin, 2000 );
    }
    else
        banner( "Wave " + level.wave, under, 4 );

    level.player playsound( "ges_plr_radio_on" );
}

say( words, time )
{
    banner( words, "", time );
}

unsay( time )
{
    level notify( "said" );
    level endon( "said" );
    wait( time );
    level.h_info["title"] fadeovertime( 0.5 );
    level.h_info["title"].alpha = 0;
    level.h_info["under"] fadeovertime( 0.5 );
    level.h_info["under"].alpha = 0;
    level.h_line fadeovertime( 0.5 );
    level.h_line.alpha = 0;
}

earn( pay, head )
{
    pay = int( pay * level.set["pay"] * ( 1 + 0.25 * level.extra["fortune"] ) );

    if ( gettime() < level.extra["double"] )
        pay = pay * 2;

    level.cash = level.cash + pay;
    level thread earn_show( pay, head );
}

earn_show( pay, head )
{
    level notify( "earned" );
    level endon( "earned" );
    level.h_info["earnn"] setvalue( pay );
    level.h_info["earn"].alpha = 1;
    level.h_info["earnn"].alpha = 1;
    level.h_info["head"].alpha = head;
    level.h_info["earnn"].fontscale = 2.1;
    level.h_info["earnn"] changefontscaleovertime( 0.2 );
    level.h_info["earnn"].fontscale = 1.5;
    wait 1.2;

    foreach ( name in [ "earn", "earnn", "head" ] )
    {
        level.h_info[name] fadeovertime( 0.4 );
        level.h_info[name].alpha = 0;
    }
}

summary()
{
    time = ( gettime() - level.began ) / 1000;
    quick = int( max( 0, 30 + 5 * level.whole - time ) * 5 * level.set["pay"] );
    bonus = int( ( 200 + 50 * level.wave ) * level.set["pay"] );
    level.cash = level.cash + quick + bonus;
    banner( "Wave cleared", "", 6 );
    values = [ level.kills, level.heads, quick, bonus ];

    for ( i = 0; i < 4; i++ )
    {
        level.h_info["n" + i] setvalue( values[i] );
        level.h_info["s" + i].alpha = 1;
        level.h_info["n" + i].alpha = 1;
    }

    level thread summary_off();
}

summary_off()
{
    wait 5;

    for ( i = 0; i < 4; i++ )
    {
        level.h_info["s" + i].alpha = 0;
        level.h_info["n" + i].alpha = 0;
    }
}

// Between waves the next one starts on a press of jump, as in MW3 (A on a pad, Space by default).
rest( time, after_wave )
{
    level.next = time;
    level.can_ready = undefined;
    opens = gettime() + 1000;
    if ( isdefined( after_wave ) )
        opens = gettime() + 5000;
    level.ready = undefined;

    if ( !isdefined( level.ready_keyed ) )
    {
        level.ready_keyed = 1;
        notifyoncommand( "survival_ready", "+gostand" );
    }

    level thread ready_wait();
    last_beep = 0;

    while ( level.next > 0 && !isdefined( level.jump ) )
    {
        if ( gettime() >= opens && ( !isdefined( after_wave ) || level.next > 5 ) )
            level.can_ready = 1;
        else
            level.can_ready = undefined;

        if ( isdefined( level.ready ) )
        {
            if ( !isdefined( after_wave ) )
                break;
            level.next = 5;
            level.can_ready = undefined;
            level.ready = undefined;
        }

        if ( level.next > 0 && level.next <= 5 )
        {
            sec = int( level.next + 0.99 );
            if ( sec != last_beep && sec >= 1 && sec <= 5 )
            {
                last_beep = sec;
                if ( isdefined( level.player ) )
                    level.player playsound( "helmet_critical_beep" );
            }
        }

        wait 0.5;
        level.next = level.next - 0.5;
    }

    level.next = 0;
    level.can_ready = undefined;
    level notify( "rest_over" );
}

ready_wait()
{
    level endon( "rest_over" );
    wait 1;   // a jump that was going on when the wave ended does not count

    for (;;)
    {
        level.player waittill( "survival_ready" );

        if ( isdefined( level.can_ready ) && !isdefined( level.shop ) && !isdefined( level.film ) && isalive( level.player ) )
        {
            level.ready = 1;
            return;
        }
    }
}

// ---- what cash buys -----------------------------------------------------------------------------------------------
crates()
{
    foreach ( name in [ "guns", "heavy", "smith", "supplies", "upgrades", "body", "perks", "support" ] )
        page( name );

    if ( level.crates.size == 0 )
    {
        spots = apart( 3 );
        names = [ "weapons", "equipment", "support" ];

        for ( i = 0; i < 3; i++ )
            terminal( spots[i].origin, spots[i].angles[1], names[i], spots[i] );
    }

    shop_hud();
}

// Places for the terminals: cover the soldiers know, the first near the start, the others far from it and each other.
apart( count )
{
    nodes = [];

    foreach ( node in getnodesinradius( level.arena.spot, 1700, 250, 220 ) )
    {
        if ( !isdefined( node.type ) || node.type != "Begin" && node.type != "End" )
            nodes[nodes.size] = node;
    }

    list = [];

    tries = 80;

    while ( list.size < count )
    {
        best = undefined;
        most = -100000;

        foreach ( node in nodes )
        {
            if ( isdefined( node.unfit ) )
                continue;

            gap = distance2d( node.origin, level.arena.spot );
            score = 0 - abs( gap - 350 );

            if ( list.size > 0 )
                score = min( gap, 1100 );

            foreach ( other in list )
                score = min( score, distance2d( node.origin, other.origin ) );

            if ( score > most )
            {
                most = score;
                best = node;
            }
        }

        spot = spawnstruct();

        if ( isdefined( best ) && nodes.size >= 6 )
        {
            best.unfit = 1;
            spot.origin = best.origin + ( 0, 0, 20 );
            spot.angles = best.angles;
            fits = spot wall();
            tries--;

            // no free wall there: the next best place
            if ( !fits && tries > 0 )
            {
                wait 0.05;
                continue;
            }

            // none found: it stands where it is, its screen to the middle of the arena
            if ( !fits )
                spot.angles = ( 0, vectortoangles( spot.origin - level.arena.spot )[1], 0 );
        }
        else
        {
            spot.angles = ( 0, level.arena.yaw + 120 * list.size, 0 );
            spot.origin = getclosestpointonnavmesh( level.arena.spot + anglestoforward( spot.angles ) * 260 ) + ( 0, 0, 20 );
        }

        list[list.size] = spot;
        tries = 80;
    }

    return list;
}

// Against the nearest wall, its back to it.
wall()
{
    from = self.origin + ( 0, 0, 30 );
    least = 1;

    for ( i = 0; i < 16; i++ )
    {
        dir = anglestoforward( ( 0, i * 22.5, 0 ) );
        hit = bullettrace( from + ( 0, 0, 10 ), from + ( 0, 0, 10 ) + dir * 200, 0, undefined );

        if ( hit["fraction"] >= least || abs( hit["normal"][2] ) > 0.2 || vectordot( hit["normal"], dir ) > -0.8 )
            continue;

        low = bullettrace( from - ( 0, 0, 34 ), from - ( 0, 0, 34 ) + dir * 200, 0, undefined );

        // a low thing before the wall
        if ( abs( low["fraction"] - hit["fraction"] ) > 0.12 )
            continue;

        foot = scripts\engine\utility::drop_to_ground( hit["position"] + hit["normal"] * 22, 10, -300 );
        front = getclosestpointonnavmesh( foot + hit["normal"] * 75 );

        // a ledge or a post that hides it, or nowhere to stand before it
        if ( distance2d( front, foot + hit["normal"] * 75 ) > 30 || abs( front[2] - foot[2] ) > 30 || !clear_way( front, foot, 12 ) || !clear_way( front, foot, 35 ) || !clear_way( front, foot, 60 ) )
            continue;

        least = hit["fraction"];
        self.origin = hit["position"] + hit["normal"] * 22 - ( 0, 0, 30 );
        self.angles = vectortoangles( 0 - hit["normal"] );
        self.wall = hit["position"];
        self.normal = hit["normal"];
    }

    return least < 1;
}

clear_way( a, b, up )
{
    return bullettrace( a + ( 0, 0, up ), b + ( 0, 0, up ), 0, undefined )["fraction"] > 0.97;
}

terminal( spot, yaw, name, place )
{
    spot = scripts\engine\utility::drop_to_ground( spot, 10, -1000 );
    e = spawn( "script_model", spot );
    e.angles = ( 0, yaw + level.arena.turn, 0 );
    e setmodel( level.arena.model );
    e solid();
    e hudoutlineenable( 1, 0, 0 );
    fit_box( e, place );

    if ( isdefined( level.arena.top ) )
    {
        lid = spawn( "script_model", e.origin + ( 0, 0, level.arena.high ) );
        lid.angles = e.angles;
        lid setmodel( level.arena.top );
        lid hudoutlineenable( 1, 0, 0 );
    }

    e.name = name;
    e.at = 0;

    switch ( name )
    {
        case "weapons":
            e.label = "Weapon terminal";
            e.pages = [ "guns", "heavy", "smith" ];
            break;
        case "equipment":
            e.label = "Equipment terminal";
            e.pages = [ "supplies", "upgrades", "body", "perks" ];
            break;
        default:
            e.label = "Support terminal";
            e.pages = [ "support" ];
            break;
    }

    level.crates[level.crates.size] = e;
}

// The model's own box, in its own directions: its back goes against the wall, and the player is kept out of it.
fit_box( e, place )
{
    f = anglestoforward( ( 0, e.angles[1], 0 ) );
    r = anglestoright( ( 0, e.angles[1], 0 ) );
    low = ( 100000, 100000, 100000 );
    high = ( -100000, -100000, -100000 );

    foreach ( c in [ ( -1, -1, -1 ), ( 1, 1, 1 ), ( 1, -1, -1 ), ( -1, 1, 1 ) ] )
    {
        corner = e getpointinbounds( c[0], c[1], c[2] ) - e.origin;
        at = ( vectordot( corner, f ), vectordot( corner, r ), corner[2] );
        low = ( min( low[0], at[0] ), min( low[1], at[1] ), min( low[2], at[2] ) );
        high = ( max( high[0], at[0] ), max( high[1], at[1] ), max( high[2], at[2] ) );
    }

    // a model without a box: a desk's size
    if ( high[0] - low[0] < 4 || high[1] - low[1] < 4 || high[0] - low[0] > 200 || high[1] - low[1] > 200 )
    {
        low = ( -16, -24, 0 );
        high = ( 16, 24, 50 );
    }

    if ( isdefined( place ) && isdefined( place.wall ) )
    {
        // the side of the box that faces the wall stands 2 units off it
        into = 0 - place.normal;
        into = vectornormalize( ( into[0], into[1], 0 ) );
        along = vectordot( into, f );

        if ( along > 0 )
            deep = high[0] * along;
        else
            deep = 0 - low[0] * along;

        deep = deep + abs( vectordot( into, r ) ) * max( abs( low[1] ), abs( high[1] ) );
        back = ( place.wall[0], place.wall[1], e.origin[2] );
        e.origin = back - into * ( deep + 2 );
    }

    e.box_low = low;
    e.box_high = high;
    e.box_f = f;
    e.box_r = r;
}

// How far a point is from the model's box on the ground (0 inside).
box_gap( e, origin )
{
    d = origin - e.origin;
    x = vectordot( d, e.box_f );
    y = vectordot( d, e.box_r );
    gx = max( e.box_low[0] - x, max( 0, x - e.box_high[0] ) );
    gy = max( e.box_low[1] - y, max( 0, y - e.box_high[1] ) );
    return sqrt( gx * gx + gy * gy );
}

// Walking into a terminal stops at its box, even where the model has no collision of its own.
keep_out( e )
{
    p = level.player;

    if ( p islinked() || isdefined( level.cheat ) && isdefined( level.cheat["noclip"] ) && level.cheat["noclip"] )
        return;

    d = p.origin - e.origin;

    if ( d[2] < e.box_low[2] - 50 || d[2] > e.box_high[2] - 8 )
        return;

    x = vectordot( d, e.box_f );
    y = vectordot( d, e.box_r );
    room = 17;
    inx = min( x - ( e.box_low[0] - room ), e.box_high[0] + room - x );
    iny = min( y - ( e.box_low[1] - room ), e.box_high[1] + room - y );

    if ( inx <= 0 || iny <= 0 )
        return;

    if ( inx < iny )
    {
        if ( x > ( e.box_low[0] + e.box_high[0] ) / 2 )
            x = e.box_high[0] + room;
        else
            x = e.box_low[0] - room;
    }
    else if ( y > ( e.box_low[1] + e.box_high[1] ) / 2 )
        y = e.box_high[1] + room;
    else
        y = e.box_low[1] - room;

    p setorigin( e.origin + e.box_f * x + e.box_r * y + ( 0, 0, d[2] ) );
    v = p getvelocity();
    p setvelocity( ( v[0] * 0.3, v[1] * 0.3, v[2] ) );
}

page( name )
{
    e = spawnstruct();
    e.name = name;
    e.at = 0;
    e.goods = [];
    level.pages[name] = e;

    switch ( name )
    {
        case "guns":
            e good( "fhr", 900, "FHR-40 submachine gun" );
            e good( "crb", 1000, "Karma-45 submachine gun" );
            e good( "erad", 1100, "Erad submachine gun" );
            e good( "ripper", 1100, "RPR Evo submachine gun" );
            e good( "ump45", 1000, "Trencher submachine gun" );
            e good( "fmg", 1300, "VPR machine pistols" );
            e good( "m4", 1200, "NV4 assault rifle" );
            e good( "ar57", 1300, "KBAR-32 assault rifle" );
            e good( "ake", 1500, "Volk assault rifle" );
            e good( "sdfar", 1300, "R3K assault rifle" );
            e good( "m1", 1500, "M1 classic rifle" );
            e good( "m8", 1800, "EBR-800 rifle" );
            e good( "emc", 600, "EMC pistol" );
            e good( "nrg", 600, "Oni pistol" );
            e good( "g18", 600, "Hailstorm pistol" );
            e good( "ake_gold", 3000, "golden Volk" );
            break;
        case "heavy":
            e good( "sdfshotty", 1100, "S-Ravage shotgun" );
            e good( "sonic", 1500, "Banshee shotgun" );
            e good( "devastator", 1400, "Reaver shotgun" );
            e good( "sdflmg", 2200, "R.A.W. machine gun" );
            e good( "mauler", 2400, "Mauler machine gun" );
            e good( "lmg03", 2200, "Titan machine gun" );
            e good( "kbs", 2000, "KBS Longbow sniper rifle" );
            e good( "penetrationrail", 3200, "penetrating rail rifle" );
            e good( "lockon", 3500, "Spartan launcher" );
            e good( "chargeshot", 3500, "P-LAW launcher" );
            e good( "atomizer", 4500, "Atomizer" );
            e good( "steeldragon", 5000, "Steel Dragon beam" );
            break;
        case "smith":
            e smith();
            break;
        case "supplies":
            e good( "ammo", 250, "ammunition" );
            e good( "frag", 300, "frag grenades" );
            e good( "seeker", 400, "seeker grenades" );
            e good( "antigrav", 400, "anti-gravity grenades" );
            e good( "emp", 400, "shock grenades" );
            e good( "offhandshield", 500, "a retractable shield" );
            e good( "coverwall", 500, "a cover wall" );
            e good( "hackingdevice", 700, "a hacking device" );
            e good( "supportdrone", 900, "a support drone" );
            e good( "specialty_extraequipment", 800, "room for more equipment" );
            break;
        case "upgrades":
            e good( "upgrade_frag_2", 1200, "better frag grenades" );
            e good( "upgrade_seeker_2", 1200, "better seeker grenades" );
            e good( "upgrade_antigrav_2", 1200, "better anti-gravity grenades" );
            e good( "upgrade_shock_2", 1200, "better shock grenades" );
            e good( "upgrade_shield_1", 1200, "a better shield" );
            e good( "upgrade_cover_1", 1200, "a better cover wall" );
            e good( "upgrade_hack_1", 1200, "better hacking" );
            e good( "upgrade_drone_1", 1500, "a better support drone" );
            break;
        case "body":
            e good( "armor", 500, "armor" );
            e good( "vital", 1500, "more health" );
            e good( "revive", 3000, "a self-revive" );
            break;
        case "perks":
            e good( "specialty_fastreload", 1500, "perk: faster reloading" );
            e good( "specialty_quickdraw", 1200, "perk: faster aiming" );
            e good( "specialty_quickswap", 900, "perk: faster weapon change" );
            e good( "specialty_steadyaim", 1200, "perk: steadier hip fire" );
            e good( "specialty_focus", 1200, "perk: less sway and kick" );
            e good( "specialty_agility", 1500, "perk: fire while sprinting" );
            e good( "specialty_blastshield", 1500, "perk: blast shield" );
            e good( "specialty_fastregen", 1800, "perk: faster healing" );
            e good( "specialty_slasher", 1500, "perk: combat knife" );
            e good( "light", 1200, "perk: lighter feet (3 levels)" );
            e good( "scavenger", 1500, "perk: ammunition from kills" );
            e good( "adrenaline", 2000, "perk: health from kills" );
            e good( "fortune", 2500, "perk: a quarter more cash" );
            break;
        case "support":
            e good( "ally", 1500, "an ally (up to five)" );
            e good( "veteran", 3500, "a veteran ally: tougher, sharper aim" );

            if ( isdefined( level.kinds["allyrobot"] ) )
                e good( "allyrobot", 2500, "a C6 robot ally" );

            e good( "strike", 2500, "a mortar strike on every enemy" );
            e good( "radar", 1000, "a minute of radar" );
            e good( "stun", 1500, "a shock wave: enemies stand dazed" );
            e good( "slow", 1200, "slow motion" );
            e good( "double", 1000, "double cash for a minute" );
            break;
    }
}

good( name, cost, label )
{
    it = spawnstruct();
    it.name = name;
    it.cost = int( cost * level.set["price"] );
    it.label = label;
    self.goods[self.goods.size] = it;
}

terminal_unlock( name )
{
    if ( !level.set["preset"] )
        return 0;
    if ( name == "weapons" )
        return 1;
    if ( name == "equipment" )
        return 2;
    return 3;
}

use_think()
{
    shown = undefined;

    for (;;)
    {
        wait 0.05;
        p = level.player;
        if ( isdefined( level.terminal_refresh ) )
        {
            level.terminal_refresh = undefined;
            shown = undefined;
        }
        desk = undefined;
        best = 100000;
        look = anglestoforward( p getplayerangles() );
        look = vectornormalize( ( look[0], look[1], 0 ) );

        foreach ( e in level.crates )
        {
            keep_out( e );
            gap = box_gap( e, p.origin );

            if ( gap > 75 || abs( p.origin[2] - e.origin[2] ) > 90 )
                continue;

            mid = e.origin + e.box_f * ( ( e.box_low[0] + e.box_high[0] ) / 2 ) + e.box_r * ( ( e.box_low[1] + e.box_high[1] ) / 2 );
            to = mid - p.origin;
            to = vectornormalize( ( to[0], to[1], 0 ) );

            // the one looked at; right beside one, any way
            if ( vectordot( look, to ) < 0.3 && gap > 15 )
                continue;

            if ( gap < best )
            {
                best = gap;
                desk = e;
            }
        }

        on = isdefined( desk ) && level.role != "enemy" && isalive( p ) && !isdefined( level.film );
        level.h_info["use"].alpha = on;

        if ( !on )
            continue;

        required = terminal_unlock( desk.name );
        if ( level.cleared < required )
        {
            if ( !isdefined( shown ) || shown != desk )
                level.h_info["use"] settext( desk.label + " opens after wave " + required );
            shown = desk;
            continue;
        }

        if ( !isdefined( shown ) || shown != desk )
        {
            shown = desk;
            level.h_info["use"] settext( "Press [{+activate}] to use the " + desk.label );
        }

        if ( p usebuttonpressed() && !p meleebuttonpressed() )
        {
            level.h_info["use"].alpha = 0;
            shop( desk );
        }
    }
}

// ---- a terminal's screen: mouse, keyboard or the movement keys ------------------------------------------------------
// The plugin sends the keys and the cursor while sv_ui says "menu"; the game keeps WASD, use and melee.
ui_mode( name )
{
    setdvar( "sv_ui", "survival ui: " + name );
}

// From the console's loop: no waits here.
ui_input( words )
{
    for ( i = 2; i < words.size; i++ )
    {
        if ( words[i] == "at" && isdefined( words[i + 2] ) )
        {
            level.ui_x = int( words[i + 1] );
            level.ui_y = int( words[i + 2] );
            level.ui_moved = 1;
            level.ui_mouse = 1;
        }
    }

    for ( i = 2; i < words.size; i++ )
    {
        if ( words[i] == "at" )
        {
            i = i + 2;
            continue;
        }

        level.ui_keys[level.ui_keys.size] = words[i];
    }
}

shop_hud()
{
    level.s_all = [];
    amber = ( 1, 0.82, 0.3 );
    grey = ( 0.72, 0.76, 0.8 );
    shop_bar( 0, 78, 460, 314, ( 0.02, 0.04, 0.07 ), 0.88, 20 );
    shop_bar( 0, 78, 460, 2, amber, 0.95, 21 );
    shop_bar( 0, 390, 460, 2, amber, 0.95, 21 );
    level.s_name = shop_text( -220, 85, 1.5, "left", amber );
    level.s_money = shop_text( 220, 85, 1.5, "right", ( 0.6, 1, 0.6 ) );
    level.s_tabs = [];
    level.s_tabt = [];

    for ( i = 0; i < 4; i++ )
    {
        level.s_tabs[i] = shop_bar( 0, 110, 106, 20, amber, 0.15, 21 );
        level.s_tabt[i] = shop_text( 0, 113, 1, "center", ( 1, 1, 1 ) );
    }

    level.s_page = shop_text( -220, 137, 1.1, "left", grey );
    level.s_count = shop_text( 214, 138, 0.95, "right", grey );
    level.s_mark = shop_bar( -6, 156, 428, 20, amber, 0.3, 21 );
    level.s_track = shop_bar( 216, 156, 4, 180, grey, 0.2, 21 );
    level.s_thumb = shop_bar( 216, 156, 4, 180, amber, 0.9, 22 );
    level.s_note = shop_text( 0, 341, 1.1, "center", ( 1, 0.5, 0.4 ) );
    level.s_keys = shop_text( 0, 358, 0.95, "center", grey );
    level.s_keys settext( "Click, Enter or [{+activate}]: buy      Wheel, arrows or [{+forward}] [{+back}]: choose" );
    level.s_keys2 = shop_text( 0, 372, 0.95, "center", grey );
    level.s_keys2 settext( "Tab, arrows or [{+moveleft}] [{+moveright}]: page      Esc, right click or [{+melee_zoom}]: leave" );
    level.s_rows = [];
    level.s_cost = [];

    for ( i = 0; i < 9; i++ )
    {
        level.s_rows[i] = shop_text( -214, 158 + 20 * i, 1.1, "left", ( 1, 1, 1 ) );
        level.s_cost[i] = shop_text( 206, 158 + 20 * i, 1.1, "right", ( 0.6, 1, 0.6 ) );
    }
}

shop_bar( x, y, wide, high, color, alpha, sort )
{
    e = bar( x, y, wide, high, color, 0, sort );
    e.horzalign = "center";
    e.alignx = "center";
    e.full = alpha;
    level.s_all[level.s_all.size] = e;
    return e;
}

shop_text( x, y, size, side, color )
{
    e = text( x, y, size, "center", side );
    e.color = color;
    e.alpha = 0;
    e.sort = 24;
    e.full = 1;
    level.s_all[level.s_all.size] = e;
    return e;
}

shop_show( on )
{
    foreach ( e in level.s_all )
    {
        e fadeovertime( 0.15 );
        e.alpha = e.full * on;
    }
}

tab_x( i, count )
{
    return ( i - ( count - 1 ) / 2 ) * 110;
}

shop( desk )
{
    p = level.player;
    level.shop = desk;
    hold = spawn( "script_model", p.origin );
    hold setmodel( "tag_origin" );
    hold.angles = p getplayerangles();
    p playerlinktodelta( hold, "tag_origin", 1, 0, 0, 0, 0, 1 );
    p scripts\engine\utility::allow_fire( 0 );
    p scripts\engine\utility::allow_melee( 0 );
    p scripts\engine\utility::allow_offhand_weapons( 0 );
    p disableweaponswitch();
    level.ui_keys = [];
    level.ui_moved = undefined;
    ui_mode( "menu" );
    level notify( "said" );

    foreach ( e in [ level.h_info["title"], level.h_info["under"], level.h_line ] )
    {
        e fadeovertime( 0.15 );
        e.alpha = 0;
    }

    level.h_info["radio"].y = 404;
    p playsound( "ui_pip_on_hud_right" );
    level.s_name settext( desk.label );
    level.s_note settext( "" );
    shop_show( 1 );
    level.s_top = 0;
    level.s_bought = 0;
    shop_draw( desk );
    moved = gettime() + 250;
    used = 1;
    fired = 1;
    leave = 0;

    while ( isalive( p ) && level.role != "enemy" && !leave && !( p meleebuttonpressed() ) )
    {
        wait 0.05;
        e = level.pages[desk.pages[desk.at]];
        keys = level.ui_keys;
        level.ui_keys = [];
        redraw = 0;
        buy = 0;

        foreach ( key in keys )
        {
            step = 0;
            side = 0;

            switch ( key )
            {
                case "esc":
                case "back":
                    leave = 1;
                    break;
                case "up":
                case "wheelup":
                    step = -1;
                    break;
                case "down":
                case "wheeldown":
                    step = 1;
                    break;
                case "pgup":
                    step = 0 - min( 9, e.at );
                    break;
                case "pgdn":
                    step = min( 9, e.goods.size - 1 - e.at );
                    break;
                case "home":
                    step = 0 - e.at;
                    break;
                case "end":
                    step = e.goods.size - 1 - e.at;
                    break;
                case "left":
                    side = -1;
                    break;
                case "right":
                case "tab":
                    side = 1;
                    break;
                case "enter":
                    buy = 1;
                    break;
                case "click":
                    hit = shop_click( desk, level.ui_x, level.ui_y );

                    if ( hit == "buy" )
                        buy = 1;
                    else if ( hit != "" )
                        redraw = 1;

                    break;
            }

            if ( step != 0 && e.goods.size > 0 )
            {
                if ( key == "up" || key == "down" || key == "wheelup" || key == "wheeldown" )
                    e.at = ( e.at + step + e.goods.size ) % e.goods.size;
                else
                    e.at = int( e.at + step );

                redraw = 1;
            }

            if ( side != 0 )
            {
                desk.at = ( desk.at + side + desk.pages.size ) % desk.pages.size;
                e = level.pages[desk.pages[desk.at]];
                redraw = 1;
            }
        }

        if ( leave )
            break;

        // the cursor over a row chooses it
        if ( isdefined( level.ui_moved ) )
        {
            level.ui_moved = undefined;
            row = shop_row( level.ui_x, level.ui_y );

            if ( row >= 0 && level.s_top + row < e.goods.size && level.s_top + row != e.at )
            {
                e.at = level.s_top + row;
                redraw = 1;
            }
        }

        // the movement keys
        move = p getnormalizedmovement();
        step = ( move[0] < -0.4 ) - ( move[0] > 0.4 );
        side = ( move[1] > 0.4 ) - ( move[1] < -0.4 );

        if ( step == 0 && side == 0 )
            moved = 0;
        else if ( gettime() >= moved )
        {
            if ( moved == 0 )
                moved = gettime() + 350;
            else
                moved = gettime() + 120;

            if ( step != 0 )
                e.at = ( e.at + step + e.goods.size ) % e.goods.size;
            else
            {
                desk.at = ( desk.at + side + desk.pages.size ) % desk.pages.size;
                e = level.pages[desk.pages[desk.at]];
                moved = gettime() + 350;
            }

            redraw = 1;
        }

        if ( redraw )
        {
            level.s_note settext( "" );
            p playsound( "armory_terminal_tick" );
            shop_draw( desk );
            e = level.pages[desk.pages[desk.at]];
        }
        else if ( e.name == "smith" && p getcurrentweapon() != level.s_gun )
            shop_draw( desk );

        if ( p usebuttonpressed() )
        {
            if ( !used )
                buy = 1;

            used = 1;
        }
        else
            used = 0;

        // without the plugin's mouse, the fire button buys
        if ( !isdefined( level.ui_mouse ) && p attackbuttonpressed() )
        {
            if ( !fired )
                buy = 1;

            fired = 1;
        }
        else
            fired = 0;

        if ( buy && e.goods.size > 0 )
        {
            shop_buy( e.goods[e.at] );
            shop_draw( desk );
        }
    }

    ui_mode( "off" );
    level.h_info["radio"].y = 330;
    shop_show( 0 );
    p playsound( "ui_pip_off_hud_right" );
    p unlink();
    hold delete();

    while ( p meleebuttonpressed() || p usebuttonpressed() )
        wait 0.05;

    p scripts\engine\utility::allow_fire( 1 );
    p scripts\engine\utility::allow_melee( 1 );
    p scripts\engine\utility::allow_offhand_weapons( 1 );
    p enableweaponswitch();
    level.shop = undefined;
    wait 0.3;
}

// Which row of the list a point of the screen is on, or -1.
shop_row( x, y )
{
    if ( x < -222 || x > 208 || y < 156 || y >= 336 )
        return -1;

    return int( ( y - 156 ) / 20 );
}

// A click: a page's tab, a place on the scroll bar, or a row (which buys it).
shop_click( desk, x, y )
{
    e = level.pages[desk.pages[desk.at]];

    if ( y >= 108 && y <= 132 )
    {
        for ( i = 0; i < desk.pages.size; i++ )
        {
            if ( abs( x - tab_x( i, desk.pages.size ) ) <= 54 )
            {
                if ( desk.at == i )
                    return "";

                desk.at = i;
                return "page";
            }
        }

        return "";
    }

    if ( x >= 208 && x <= 226 && y >= 156 && y <= 336 && e.goods.size > 9 )
    {
        e.at = int( max( 0, min( e.goods.size - 1, ( y - 156 ) / 180 * e.goods.size ) ) );
        return "scroll";
    }

    row = shop_row( x, y );

    if ( row < 0 || level.s_top + row >= e.goods.size )
        return "";

    e.at = level.s_top + row;
    return "buy";
}

shop_buy( it )
{
    no = refuse( it );

    if ( no != "" )
    {
        level.s_note settext( no );
        level.player playsound( "helmet_critical_beep" );
        return;
    }

    level.s_note settext( "" );
    buy( it );
    wait 0.1;
}

shop_draw( desk )
{
    e = level.pages[desk.pages[desk.at]];

    level.s_gun = level.player getcurrentweapon();

    if ( e.name == "smith" )
        e smith();

    if ( e.at >= e.goods.size || e.at < 0 )
        e.at = 0;

    // the list follows the choice, a row before its end
    if ( e.at < level.s_top + 1 )
        level.s_top = e.at - 1;
    else if ( e.at > level.s_top + 7 )
        level.s_top = e.at - 7;

    level.s_top = int( max( 0, min( e.goods.size - 9, level.s_top ) ) );
    level.s_money settext( "$" + level.cash );
    level.s_page settext( page_name( e.name ) );
    count = desk.pages.size;

    for ( i = 0; i < 4; i++ )
    {
        level.s_tabs[i].x = tab_x( i, count );
        level.s_tabt[i].x = tab_x( i, count );
        level.s_tabs[i].full = ( i < count ) * ( 0.12 + 0.45 * ( i == desk.at ) );
        level.s_tabt[i].full = i < count;
        level.s_tabs[i].alpha = level.s_tabs[i].full;
        level.s_tabt[i].alpha = level.s_tabt[i].full;

        if ( i < count )
        {
            level.s_tabt[i] settext( page_short( desk.pages[i] ) );

            if ( i == desk.at )
                level.s_tabt[i].color = ( 1, 1, 1 );
            else
                level.s_tabt[i].color = ( 0.72, 0.76, 0.8 );
        }
    }

    // the scroll bar, when the page has more than its rows show
    more = e.goods.size > 9;

    if ( more )
        level.s_count settext( ( level.s_top + 1 ) + "-" + ( level.s_top + 9 ) + " of " + e.goods.size );
    else
        level.s_count settext( "" );

    level.s_track.full = 0.2 * more;
    level.s_thumb.full = 0.9 * more;
    level.s_track.alpha = level.s_track.full;
    level.s_thumb.alpha = level.s_thumb.full;

    if ( more )
    {
        high = int( max( 14, 180 * 9 / e.goods.size ) );
        level.s_thumb setshader( "white", 4, high );
        level.s_thumb moveovertime( 0.08 );
        level.s_thumb.y = 156 + int( ( 180 - high ) * level.s_top / ( e.goods.size - 9 ) );
    }

    for ( i = 0; i < 9; i++ )
    {
        it = e.goods[level.s_top + i];

        if ( !isdefined( it ) )
        {
            level.s_rows[i] settext( "" );
            level.s_cost[i] settext( "" );
            continue;
        }

        level.s_rows[i] settext( it.label );
        level.s_cost[i] settext( "$" + it.cost );
        level.s_rows[i].color = ( 1, 1, 1 );
        level.s_cost[i].color = ( 0.6, 1, 0.6 );

        if ( level.cash < it.cost )
            level.s_cost[i].color = ( 1, 0.4, 0.35 );
        else if ( refuse( it ) != "" )
        {
            level.s_rows[i].color = ( 0.5, 0.55, 0.6 );
            level.s_cost[i].color = ( 0.5, 0.55, 0.6 );
        }
    }

    level.s_mark moveovertime( 0.08 );
    level.s_mark.y = 156 + 20 * ( e.at - level.s_top );
}

page_short( name )
{
    switch ( name )
    {
        case "guns":
            return "Guns";
        case "heavy":
            return "Heavy";
        case "smith":
            return "Gunsmith";
        case "supplies":
            return "Equipment";
        case "upgrades":
            return "Upgrades";
        case "body":
            return "Armor";
        case "perks":
            return "Perks";
    }

    return "Support";
}


page_name( name )
{
    switch ( name )
    {
        case "guns":
            return "Rifles, submachine guns, pistols";
        case "heavy":
            return "Heavy weapons";
        case "smith":
            return "Gunsmith: the gun in hand";
        case "supplies":
            return "Equipment";
        case "upgrades":
            return "Equipment upgrades";
        case "body":
            return "Armor and health";
        case "perks":
            return "Perks";
    }

    return "Support";
}

refuse( it )
{
    if ( level.cash < it.cost )
        return "Not enough cash";

    if ( ( issubstr( it.name, "specialty_" ) || issubstr( it.name, "upgrade_" ) ) && level.player _id_0E42::_hasperk( it.name ) )
        return "You have that already";

    switch ( it.name )
    {
        case "ally":
        case "veteran":
        case "allyrobot":
            if ( !isdefined( level.kinds[it.name] ) && !( it.name == "veteran" && isdefined( level.kinds["ally"] ) ) )
                return "No allies of that kind here";

            if ( level.allies >= 5 )
                return "You already have five allies";

            break;
        case "armor":
            if ( level.armor >= 500 )
                return "Your armor is full";

            break;
        case "vital":
            if ( level.vital >= level.set["health"] + 8 )
                return "You have the most health there is";

            break;
        case "revive":
            if ( level.revives >= max( 2, level.set["revive"] ) )
                return "You carry enough of them";

            break;
        case "strike":
        case "stun":
        case "radar":
            if ( getaiarray( "axis" ).size == 0 )
                return "No enemies in sight";

            break;
        case "scavenger":
        case "adrenaline":
        case "fortune":
            if ( level.extra[it.name] )
                return "You have that already";

            break;
        case "light":
            if ( level.extra["light"] >= 3 )
                return "You have all of it";

            break;
        case "power":
            if ( level.extra["power"] >= 6 )
                return "Your rounds are as strong as they get";

            break;
        case "slow":
            if ( isdefined( level.slow ) )
                return "It is slow already";

            break;
        case "none":
            return it.label;
    }

    return "";
}

buy( it )
{
    no = refuse( it );

    if ( no != "" )
    {
        say( no, 1.5 );
        return;
    }

    p = level.player;
    level.cash = level.cash - it.cost;
    p playsound( "weap_pickup_scan_plr" );

    switch ( it.name )
    {
        case "ammo":
            foreach ( gun in p getweaponslistall() )
                p givemaxammo( gun );

            break;
        case "frag":
        case "seeker":
        case "antigrav":
        case "emp":
            foreach ( gun in p getweaponslist( "offhand" ) )
            {
                if ( gun == "frag" || gun == "frag_up1" || gun == "seeker" || gun == "antigrav" || gun == "emp" )
                    p takeweapon( gun );
            }

            p giveweapon( it.name );
            p assignweaponoffhandprimary( it.name );
            p givemaxammo( it.name );
            p notify( "primary_equipment_change", it.name );
            p notify( "equipment_change" );
            break;
        case "offhandshield":
        case "coverwall":
        case "hackingdevice":
        case "supportdrone":
            foreach ( gun in p getweaponslist( "offhand" ) )
            {
                if ( issubstr( gun, "offhandshield" ) || gun == "coverwall" || gun == "hackingdevice" || issubstr( gun, "supportdrone" ) )
                    p takeweapon( gun );
            }

            p setoffhandsecondaryclass( "flash" );
            p giveweapon( it.name );
            p assignweaponoffhandsecondary( it.name );
            p givemaxammo( it.name );
            p notify( "secondary_equipment_change", it.name );
            p notify( "equipment_change" );
            break;
        case "light":
            level.extra["light"]++;
            pace();
            break;
        case "power":
            level.extra["power"]++;
            level.h_info["title"].alpha = 0;
            break;
        case "scavenger":
        case "adrenaline":
        case "fortune":
            level.extra[it.name] = 1;
            break;
        case "double":
            level.extra["double"] = gettime() + 60000;
            say( "Double cash", 2 );
            break;
        case "radar":
            thread radar();
            break;
        case "slow":
            thread slow();
            break;
        case "stun":
            foreach ( guy in getaiarray( "axis" ) )
                guy thread dazed();

            break;
        case "armor":
            level.armor = int( min( 500, level.armor + 250 ) );
            break;
        case "vital":
            level.vital++;
            heal( 1 );
            say( "Health raised", 1.5 );
            break;
        case "revive":
            level.revives++;
            break;
        case "ally":
        case "veteran":
        case "allyrobot":
            thread ally( it.name );
            break;
        case "strike":
            thread strike();
            break;
        default:
            if ( issubstr( it.name, "specialty_" ) || issubstr( it.name, "upgrade_" ) )
            {
                p _id_0E42::_id_83B6( it.name );
                break;
            }

            if ( isdefined( it.part ) )
            {
                fit( it.part );
                break;
            }

            gun = "iw7_" + it.name;
            held = p getweaponslistprimaries();

            if ( held.size >= 2 )
                p takeweapon( p getcurrentweapon() );

            level.cheat_hold = gun;
            level.cheat_queue[level.cheat_queue.size] = gun;
            break;
    }
}

radar()
{
    level notify( "radar" );
    level endon( "radar" );
    end = gettime() + 60000;
    level.extra["radar"] = end;

    while ( gettime() < end )
    {
        foreach ( guy in getaiarray( "axis" ) )
            guy hudoutlineenable( 1, 0, 0 );

        wait 0.5;
    }

    foreach ( guy in getaiarray( "axis" ) )
        guy hudoutlinedisable();
}

slow()
{
    level.slow = 1;
    setslowmotion( 1, 0.4, 0.3 );
    wait 5;
    setslowmotion( 0.4, 1, 0.5 );
    level.slow = undefined;
}

dazed()
{
    self endon( "death" );
    speed = self.moveplaybackrate;
    self.ignoreall = 1;
    self.moveplaybackrate = 0.4;
    playfxontag_safe( self );
    wait 8;
    self.ignoreall = 0;
    self.moveplaybackrate = speed;
    self hunt();
}

// ---- the gunsmith: what the game's own table has for the gun in hand --------------------------------------------
smith()
{
    gun = level.player getcurrentprimaryweapon();

    if ( isdefined( self.gun ) && self.gun == gun )
        return;

    if ( !isdefined( self.gun ) || getweaponbasename( self.gun ) != getweaponbasename( gun ) )
        self.at = 0;

    self.gun = gun;
    self.goods = [];
    base = getweaponbasename( gun );

    if ( !isdefined( base ) || base == "" || base == "none" || issubstr( base, "gunless" ) )
    {
        self good( "none", 0, "nothing without a gun in hand" );
        return;
    }

    short = getsubstr( base, 4 );
    self good( "power", 1500, "stronger rounds (6 levels)" );
    all = parts();
    class = scripts\engine\utility::weaponclass( base );

    if ( isdefined( all[class] ) )
    {
        foreach ( type, by in all[class] )
        {
            part = undefined;

            if ( isdefined( by[short] ) )
                part = by[short][0];
            else if ( isdefined( by[""] ) )
            {
                part = by[""][0];

                if ( weaponusesenergybullets( base ) && isdefined( by[""][1] ) )
                    part = by[""][1];
            }

            if ( !isdefined( part ) || type == "zerog" || issubstr( type, "epic" ) )
                continue;

            cost = 700;

            if ( part.location == "rail" )
                cost = 400;

            self good( "part", cost, part_name( type ) );
            self.goods[self.goods.size - 1].part = type;
        }

        if ( isdefined( all[class]["epic" + short] ) )
        {
            self good( "part", 4000, "the epic version of this gun" );
            self.goods[self.goods.size - 1].part = "epic";
        }
    }

    if ( self.at >= self.goods.size )
        self.at = 0;
}

parts()
{
    if ( isdefined( level._id_D9E5 ) && isdefined( level._id_D9E5["attachments"] ) )
        return level._id_D9E5["attachments"];

    if ( !isdefined( level.partlist ) )
    {
        level.partlist = _id_0A2F::_id_DA52();

        // with a table of its own in place it only fills that one
        if ( !isdefined( level.partlist ) )
            return level._id_D9E5["attachments"];
    }

    return level.partlist;
}

part_name( type )
{
    switch ( type )
    {
        case "reflex":
            return "a reflex sight";
        case "acog":
            return "a telescopic sight";
        case "elo":
            return "an ELO sight";
        case "phase":
            return "a phase sight";
        case "hybrid":
            return "a hybrid sight";
        case "thermal":
            return "a thermal sight";
        case "smart":
            return "a tracking sight";
        case "silencer":
            return "a suppressor";
        case "grip":
            return "a foregrip";
        case "xmags":
            return "larger magazines";
        case "akimbo":
            return "a second gun";
        case "vzscope":
            return "a variable zoom sight";
        case "oscope":
            return "a marksman sight";
        case "fastaim":
            return "faster aiming";
        case "barrelrange":
            return "a longer barrel";
        case "rof":
            return "a faster action";
        case "reflect":
            return "rounds that bounce";
        case "shotgun":
            return "a shotgun below the barrel";
        case "fmj":
            return "armor-piercing rounds";
        case "highcal":
            return "heavier rounds";
        case "hipaim":
            return "a laser for hip fire";
        case "stock":
            return "a lighter stock";
        case "cpu":
            return "a steadying computer";
    }

    return "attachment: " + type;
}

fit( type )
{
    p = level.player;
    gun = p getcurrentprimaryweapon();
    base = getweaponbasename( gun );
    class = scripts\engine\utility::weaponclass( base );
    all = parts();

    if ( !isdefined( level.mods[base] ) )
    {
        level.mods[base] = spawnstruct();
        level.mods[base].list = [];
        level.mods[base].epic = 0;
    }

    mods = level.mods[base];

    if ( type == "epic" )
        mods.epic = 1;
    else
    {
        // one part in each place, three in all
        keep = [];

        foreach ( other in mods.list )
        {
            if ( other != type && place_of( all[class][other] ) != place_of( all[class][type] ) )
                keep[keep.size] = other;
        }

        if ( keep.size >= 3 )
            keep = [ keep[1], keep[2] ];

        keep[keep.size] = type;
        mods.list = keep;
    }

    parts = undefined;

    if ( mods.list.size > 0 )
        parts = _id_0A2F::build_attach_models( base, "array", undefined, 0, 0, mods.list.size, mods.epic, mods.list );
    else
        parts = _id_0A2F::build_attach_models( base, "default", undefined, 0, 0, 1, mods.epic );

    new = base;

    if ( isdefined( parts ) )
        new = base + "+" + parts;

    clip = p getweaponammoclip( gun );
    stock = p getweaponammostock( gun );
    p takeweapon( gun );
    p giveweapon( new );
    p setweaponammoclip( new, clip );
    p setweaponammostock( new, stock );
    p switchtoweaponimmediate( new );
}

place_of( by )
{
    foreach ( list in by )
    {
        foreach ( part in list )
            return part.location;
    }

    return "";
}

strike()
{
    foreach ( guy in getaiarray( "axis" ) )
    {
        if ( !isalive( guy ) || isdefined( guy.unittype ) && guy.unittype == "c12" )
            continue;

        magicgrenademanual( "frag", guy.origin + ( 0, 0, 70 ), ( 0, 0, -100 ), 0.4 );
        wait 0.25;

        if ( isalive( guy ) )
            guy dodamage( guy.health + 500, guy.origin, level.player );
    }
}

// Three tiers: a soldier, a veteran (twice as tough, better aim, more grenades), a C6 robot where the mission has them.
ally( tier )
{
    if ( !isdefined( tier ) )
        tier = "ally";

    from = level.kinds["ally"];

    if ( tier == "allyrobot" )
        from = level.kinds["allyrobot"];
    from.origin = level.player.origin - anglestoforward( level.player.angles ) * 60;
    from.count = 2;
    guy = from scripts\sp\utility::_id_10619( 1 );

    if ( !isdefined( guy ) )
    {
        level.cash = int( level.cash + support_price( tier ) * level.set["price"] );
        say( "No room for an ally here", 2 );
        return;
    }

    level.allies++;
    tough = 4;
    lines = [ "On you. Let's hold this place.", "Reporting in. Point me at them.", "I've got your back. Moving with you." ];

    if ( tier == "veteran" )
    {
        tough = 8;
        guy.grenadeammo = 6;

        if ( isdefined( guy._id_2894 ) )
        {
            guy._id_2894 = guy._id_2894 * 2;
            guy.accuracy = guy._id_2894;
        }

        lines = [ "Veteran on station. They won't get past me.", "Been through worse than this. Let's work.", "Veteran here. Call the targets." ];
    }
    else if ( tier == "allyrobot" )
    {
        tough = 6;
        lines = [ "C6 unit online. Escort protocol active.", "Combat unit assigned. Engaging hostiles." ];
    }

    guy.maxhealth = guy.maxhealth * tough;
    guy.health = guy.maxhealth;
    guy.goalradius = 300;
    guy setgoalentity( level.player );

    if ( tier != "allyrobot" )
        guy scripts\sp\utility::_id_F2DA( 1 );

    level thread radio( "Ally", lines[randomint( lines.size )], 3.5 );
    guy waittill( "death" );
    level.allies--;

    if ( level.role != "enemy" )
        level thread radio( "Ops", "Your ally is down.", 3 );
}

// ---- the player's body --------------------------------------------------------------------------------------------
armor_think()
{
    self endon( "death" );

    for (;;)
    {
        self waittill( "damage", hurt );

        if ( level.armor <= 0 || !isdefined( hurt ) )
            continue;

        hurt = min( hurt, level.armor );
        level.armor = int( level.armor - hurt );
        heal( min( 1, ( self.health + hurt ) / self.maxhealth ) );
    }
}

heal( share )
{
    level.low = int( level.player.maxhealth * share );
    level.player _meth_8319( share );
}

// More health is less damage taken: the game counts in its own hundred. A self-revive keeps the last point of it.
health_think()
{
    self endon( "death" );
    was = 0;
    base = self.damagemultiplier;
    shield = 0;
    tick = 0;

    for (;;)
    {
        if ( self.damagemultiplier != was )
            base = self.damagemultiplier;

        share = level.vital;
        part = min( base, 0.36 ) * level.set["edamage"];   // the same on every difficulty

        if ( level.role == "enemy" )
        {
            share = 1;
            part = base;
        }

        was = part / share;
        self.damagemultiplier = was;
        was = self.damagemultiplier;

        if ( level.role != "enemy" )
        {
            tick++;

            if ( level.set["regen"] == 0 && self.health > level.low && level.low > 0 )
                heal( level.low / self.maxhealth );
            else if ( level.set["regen"] == 2 && tick % 4 == 0 && self.health > 1 && self.health < self.maxhealth )
                heal( min( 1, ( self.health + 3 ) / self.maxhealth ) );

            level.low = self.health;

            // a robot's grab kills outright, whatever health, armor and revives are left: they shoot and strike instead
            if ( tick % 10 == 0 )
            {
                foreach ( guy in getaiarray( "axis" ) )
                {
                    if ( isdefined( guy.bt ) )
                    {
                        guy.bt._id_55CE = 1;
                        guy.bt._id_55CF = 1;
                    }
                }
            }

            if ( shield != ( level.revives > 0 && !isdefined( level.downed ) ) )
            {
                shield = level.revives > 0 && !isdefined( level.downed );
                self _meth_80CB( shield );
            }

            if ( shield && self.health <= 1 && !isdefined( level.downed ) )
            {
                level.revives--;
                level.downed = 1;
                self thread self_revive();
            }
        }
        else
            shield = 0;

        wait 0.05;
    }
}

self_revive()
{
    self endon( "death" );
    self allowstand( 0 );
    self allowcrouch( 0 );
    self setstance( "prone" );
    self.ignoreme = 1;
    heal( 0.5 );
    say( "SELF-REVIVE: Stay alive or get a kill!", 3 );
    start_kills = level.kills;
    wait 0.8;
    self.ignoreme = 0;
    self _meth_80CB( 0 );

    for ( t = 0; t < 5; t = t + 0.1 )
    {
        if ( level.kills > start_kills )
            break;
        wait 0.1;
    }

    self allowstand( 1 );
    self allowcrouch( 1 );
    level.armor = int( max( level.armor, 100 ) );
    heal( 1 );
    level.downed = undefined;
    self playsound( "weap_pickup_scan_plr" );
    say( "Revived", 2 );
    self thread revived();
}

death_think()
{
    self waittill( "death" );

    if ( level.role == "enemy" )
        return;

    level notify( "said" );
    level.h_info["title"].alpha = 1;
    level.h_info["title"] settext( "You fell on wave " + level.wave );
    level.h_info["under"].alpha = 0;
}

// ---- lines from the console. Called from the game's own loop: nothing here may wait, so the rest runs as threads.
answer( words, text )
{
    setdvar( "cheat_out", words[0] + " " + text );
}

typed( words )
{
    switch ( words[1] )
    {
        case "wave":
            if ( !isdefined( words[2] ) || int( words[2] ) < 1 || int( words[2] ) > 200 )
            {
                answer( words, "wave 1 to 200" );
                return;
            }

            level.jump = int( words[2] );
            level thread clear_enemies();
            answer( words, "wave " + level.jump );
            return;
        case "money":
            amount = 10000;

            if ( isdefined( words[2] ) )
                amount = int( words[2] );

            level.cash = int( max( 0, min( 1000000, level.cash + amount ) ) );
            answer( words, "cash " + level.cash );
            return;
        case "enemy":
            if ( level.role == "enemy" )
                answer( words, "you are the enemy; hero goes back" );
            else if ( !isalive( level.player ) || isdefined( level.cheat_fly ) || level.player islinked() )
                answer( words, "not now" );
            else
            {
                level thread enemy_on();
                answer( words, "you are the enemy: kill the hero. support lists what cash buys; hero goes back" );
            }

            return;
        case "hero":
            if ( level.role == "hero" )
            {
                answer( words, "you are the hero; enemy changes sides" );
                return;
            }

            level thread enemy_off();
            answer( words, "you are the hero" );
            return;
        case "support":
            support( words );
            return;
        case "ui":
            ui_input( words );
            answer( words, "ok" );
            return;
    }
}

clear_enemies()
{
    foreach ( guy in getaiarray( "axis" ) )
    {
        guy notify( "taken" );
        guy delete();
    }

    level.bosspart = undefined;
    level.bosses = 0;
    level.left = 0;

    if ( isdefined( level.mine ) )
        level notify( "soldier over" );
}

// ---- playing as the enemy: a hero fights in the player's place, and the player is one soldier after the other.
enemy_on()
{
    level.role = "enemy";
    level.score_you = 0;
    level.score_hero = 0;
    level.armor = 0;
    p = level.player;
    level.kept_guns = p getweaponslistall();
    level.kept_gun = p getcurrentweapon();
    side( "axis" );
    hero_spawn();

    foreach ( guy in getaiarray( "axis" ) )
        guy hunt();

    level thread enemy_soldiers();
    level thread enemy_loss();
    level thread enemy_goals();
    level thread enemy_income();
    level thread support_keys();
    say( "You are the enemy. Kill the hero", 4 );
}

enemy_off()
{
    level notify( "enemy off" );
    level.role = "hero";
    p = level.player;
    spot = p.origin;

    if ( isdefined( level.hero ) && isalive( level.hero ) )
    {
        spot = level.hero.origin;
        level.hero notify( "taken" );
        level.hero delete();
    }

    level.hero = undefined;

    if ( isdefined( level.mine ) )
        level.left--;

    level.mine = undefined;
    watch_off();
    side( "allies" );
    p takeallweapons();

    foreach ( gun in level.kept_guns )
        p giveweapon( gun );

    if ( isdefined( level.kept_gun ) && level.kept_gun != "none" )
        p switchtoweapon( level.kept_gun );

    p setorigin( spot + ( 0, 0, 4 ) );
    p _meth_80CB( 0 );
    p _meth_8319( 1 );
    level.mine = undefined;
    level thread protect();

    foreach ( guy in getaiarray( "axis" ) )
        guy hunt();
}

side( team )
{
    level.player.team = team;
    level.player setthreatbiasgroup( team );
}

hero_spawn()
{
    from = level.kinds["ally"];

    if ( !isdefined( from ) )
        return;

    guy = undefined;

    for ( i = 0; i < 20 && !isdefined( guy ); i++ )
    {
        from.origin = level.player.origin;

        if ( isdefined( level.camera ) || i > 4 )
            from.origin = level.arena.spot;

        from.angles = ( 0, level.player.angles[1], 0 );
        from.count = 1;
        guy = from scripts\sp\utility::_id_10619( 1 );

        if ( !isdefined( guy ) )
            wait 0.1;
    }

    if ( !isdefined( guy ) )
        return;

    level.hero = guy;
    guy.maxhealth = 3000 + 400 * level.wave;
    guy.health = guy.maxhealth;
    guy.attackeraccuracy = 0.35;
    guy.fixednode = 0;
    guy.combatmode = "cover";
    guy.moveplaybackrate = 1.15;
    guy.grenadeawareness = 1;
    guy.ignoresuppression = 1;
    guy.dropweapon = 0;
    guy.minpaindamage = 400;
    guy scripts\sp\utility::_id_5550();
    accuracy = 2.2 + 0.1 * level.wave;

    if ( isdefined( guy._id_2894 ) )
        guy._id_2894 = guy._id_2894 * accuracy;

    guy.accuracy = guy.accuracy * accuracy;
    guns = [ "iw7_m4", "iw7_ar57", "iw7_sdflmg", "iw7_devastator", "iw7_mauler" ];
    gun = guns[int( min( guns.size - 1, level.wave / 4 ) )];
    guy scripts\sp\utility::_id_72EC( gun, "primary" );
    guy thread hero_moves();
    guy thread hero_heals();
    guy thread hero_grenades();
    level thread hero_dies( guy );
}

hero_target()
{
    best = undefined;
    far = 100000000;

    foreach ( guy in getaiarray( "axis" ) )
    {
        if ( isalive( guy ) && distancesquared( guy.origin, self.origin ) < far )
        {
            best = guy;
            far = distancesquared( guy.origin, self.origin );
        }
    }

    // The player is the one to beat: he counts as nearer than he is.
    if ( isdefined( level.mine ) && distancesquared( level.player.origin, self.origin ) * 0.5 < far )
        best = level.player;

    return best;
}

hero_moves()
{
    self endon( "death" );
    self.goalheight = 256;

    for (;;)
    {
        target = hero_target();

        if ( isdefined( target ) )
        {
            self.favoriteenemy = target;
            self.goalradius = 450;

            if ( self.health * 3 < self.maxhealth )
                self.goalradius = 1400;

            spot = target.origin + ( randomintrange( -350, 350 ), randomintrange( -350, 350 ), 0 );

            if ( self.health * 3 < self.maxhealth )
                spot = self.origin + vectornormalize( self.origin - target.origin ) * 700;

            self setgoalpos( getclosestpointonnavmesh( spot ) );
        }

        wait( randomfloatrange( 1.5, 3 ) );
    }
}

hero_heals()
{
    self endon( "death" );
    last = self.health;
    calm = 0;

    for (;;)
    {
        wait 0.5;

        if ( self.health < last )
            calm = 0;
        else
            calm = calm + 0.5;

        if ( calm >= 4 && self.health < self.maxhealth )
            self.health = int( min( self.maxhealth, self.health + self.maxhealth * 0.03 ) );

        last = self.health;
    }
}

hero_grenades()
{
    self endon( "death" );

    for (;;)
    {
        wait( randomfloatrange( 8, 14 ) );
        target = hero_target();

        if ( !isdefined( target ) )
            continue;

        throw_at( self, target );
    }
}

hero_dies( guy )
{
    level endon( "enemy off" );
    guy endon( "taken" );
    guy waittill( "death" );
    level.hero = undefined;
    level.won = 1;
    level.score_you++;
    level.cash = level.cash + 500;
    say( "The hero is down", 4 );
}

enemy_wave_over()
{
    if ( !isdefined( level.won ) )
    {
        level.score_hero++;
        say( "The hero held wave " + level.wave, 4 );
    }

    wait 2;
    clear_enemies();
    rest( 6 );
}

random_soldier()
{
    list = [];

    foreach ( guy in getaiarray( "axis" ) )
    {
        if ( isdefined( guy.born ) && gettime() - guy.born < 3000 )
            continue;

        if ( isalive( guy ) && guy.weapon != "none" && ( !isdefined( guy.unittype ) || guy.unittype != "c12" ) )
            list[list.size] = guy;
    }

    if ( list.size == 0 )
        return undefined;

    return list[randomint( list.size )];
}

enemy_soldiers()
{
    level endon( "enemy off" );

    for (;;)
    {
        guy = random_soldier();

        if ( !isdefined( guy ) || !isdefined( level.hero ) || isdefined( level.won ) || isdefined( level.jump ) )
        {
            watch_on();
            wait 0.25;
            continue;
        }

        watch_off();
        become( guy );
        level waittill( "soldier over" );
        level.mine = undefined;
        wait 0.5;
    }
}

become( guy )
{
    p = level.player;
    spot = guy.origin;
    angles = guy.angles;
    gun = guy.weapon;
    guy notify( "taken" );
    guy delete();
    level.mine = 1;
    p setorigin( getclosestpointonnavmesh( spot ) + ( 0, 0, 4 ) );
    p setplayerangles( ( 0, angles[1], 0 ) );
    p takeallweapons();
    p giveweapon( gun );
    p givemaxammo( gun );
    p giveweapon( "frag" );
    p assignweaponoffhandprimary( "frag" );
    p switchtoweapon( gun );
    p _meth_8319( 1 );
    p _meth_80CB( 1 );
    p _meth_80D1();
    p.ignoreme = 1;
    say( "You are the next soldier", 2 );
    level thread protect();
}

protect()
{
    level notify( "protect" );
    level endon( "protect" );
    level endon( "soldier over" );
    level.player _meth_80D1();
    level.player.ignoreme = 1;
    wait 1.5;

    if ( level.role == "hero" )
        wait 1.5;

    level.player _meth_80A1();
    level.player.ignoreme = 0;
}

// The death shield holds at one point of health: here it costs the soldier instead of the mission.
enemy_loss()
{
    level endon( "enemy off" );
    p = level.player;

    for (;;)
    {
        wait 0.05;
        p _meth_80CB( 1 );

        if ( !isdefined( level.mine ) || p.health > 1 )
            continue;

        p _meth_80D1();
        p.ignoreme = 1;

        if ( isdefined( level.martyr ) )
        {
            level.martyr = undefined;

            for ( i = 0; i < 3; i++ )
                magicgrenademanual( "frag", p.origin + ( 0, 0, 20 ), ( randomintrange( -60, 60 ), randomintrange( -60, 60 ), 80 ), 0.2 );
        }

        level.left--;
        p _meth_8319( 1 );
        say( "Soldier lost", 2 );
        level notify( "soldier over" );
        wait 0.5;
    }
}

enemy_goals()
{
    level endon( "enemy off" );

    for (;;)
    {
        wait 1;

        if ( !isdefined( level.hero ) || !isalive( level.hero ) )
            continue;

        foreach ( guy in getaiarray( "axis" ) )
        {
            guy.favoriteenemy = level.hero;
            guy setgoalentity( level.hero );
        }
    }
}

enemy_income()
{
    level endon( "enemy off" );

    for (;;)
    {
        wait 5;

        if ( isdefined( level.mine ) )
            level.cash = level.cash + 50;
    }
}

watch_on()
{
    if ( isdefined( level.camera ) )
        return;

    p = level.player;
    p.ignoreme = 1;
    p _meth_80D1();
    p takeallweapons();
    level.camera = spawn( "script_origin", p.origin + ( 0, 0, 40 ) );
    p playerlinkto( level.camera );
    level.camera thread watch_hero();
}

watch_hero()
{
    self endon( "death" );

    for (;;)
    {
        if ( isdefined( level.hero ) )
        {
            spot = level.hero.origin + ( 0, 0, 70 ) - anglestoforward( ( 0, level.player getplayerangles()[1], 0 ) ) * 110;
            self moveto( spot - ( 0, 0, 40 ), 0.15 );
        }

        wait 0.1;
    }
}

watch_off()
{
    if ( !isdefined( level.camera ) )
        return;

    level.player unlink();
    level.camera delete();
    level.camera = undefined;
}

support_cost( name )
{
    switch ( name )
    {
        case "squad":
            return 500;
        case "c6":
            return 400;
        case "mortar":
            return 800;
        case "c12":
            return 2000;
        case "antigrav":
            return 100;
        case "armor":
            return 600;
        case "martyr":
            return 200;
    }

    return 0;
}

support( words )
{
    if ( level.role != "enemy" )
    {
        answer( words, "support works while you play as the enemy" );
        return;
    }

    if ( !isdefined( words[2] ) || support_cost( words[2] ) == 0 )
    {
        answer( words, "support squad 500 | c6 400 | mortar 800 | c12 2000 | antigrav 100 | armor 600 | martyr 200" );
        return;
    }

    answer( words, call_support( words[2] ) );
}

call_support( name )
{
    if ( level.cash < support_cost( name ) )
        return name + " costs $" + support_cost( name );

    if ( !isdefined( level.hero ) || !isdefined( level.mine ) )
        return "wait for the next wave";

    level.cash = level.cash - support_cost( name );

    switch ( name )
    {
        case "squad":
            level thread support_men( 4, 0 );
            break;
        case "c6":
            level thread support_men( 3, 1 );
            break;
        case "mortar":
            level thread support_mortar();
            break;
        case "c12":
            level.left++;
            level thread boss();
            break;
        case "antigrav":
            magicgrenademanual( "antigrav", level.hero.origin + ( 0, 0, 60 ), ( 0, 0, -10 ), 0.3 );
            break;
        case "armor":
            level.armor = level.armor + 250;
            break;
        case "martyr":
            level.martyr = 1;
            break;
    }

    say( "Support on the way", 2 );
    return "support: " + name;
}

support_men( count, robots )
{
    level endon( "wave_done" );
    level.left = level.left + count;
    level.want = undefined;

    if ( robots )
        level.want = "c6";

    for ( i = 0; i < count; i++ )
    {
        for ( k = 0; k < 10 && !one(); k++ )
            wait 0.3;

        wait 0.3;
    }

    level.want = undefined;
}

support_mortar()
{
    for ( i = 0; i < 6; i++ )
    {
        if ( !isdefined( level.hero ) )
            return;

        magicgrenademanual( "frag", level.hero.origin + ( randomintrange( -140, 140 ), randomintrange( -140, 140 ), 90 ), ( 0, 0, -200 ), 0.6 );
        wait( randomfloatrange( 0.4, 0.8 ) );
    }
}

support_keys()
{
    names = [ "squad", "c6", "mortar", "c12" ];

    for ( i = 0; i < names.size; i++ )
    {
        if ( !isdefined( level.keyed ) )
            notifyoncommand( "support_" + names[i], "+actionslot " + ( i + 1 ) );

        level thread support_key( names[i] );
    }

    level.keyed = 1;
}

support_key( name )
{
    level endon( "enemy off" );

    for (;;)
    {
        level.player waittill( "support_" + name );
        say( call_support( name ), 2 );
    }
}
