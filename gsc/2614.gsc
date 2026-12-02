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
                mission( "Hold the hangar", ( 16311, 17051, -54590 ), 45, "server_console_retractable", [ "moon_port_base_in_tr", "moon_port_base_tr", "moon_port_hangar_halls_tr", "moon_port_hangar_tr", "moon_port_hangar_end_tr" ], "sov_light_plasticcase_red_on" );
            else
                mission( "Hold the spaceport", ( 4680, 10898, -54420 ), 317, "server_console_retractable", [ "moon_port_base_in_tr", "moon_port_base_tr", "moon_port_periph_tr", "moon_port_concourse_tr", "moon_port_harass_tr" ], "sov_light_plasticcase_red_on" );

            break;
        case "phstreets":
            if ( level.arena_n == 10 )
                mission( "Hold the hill", ( 73787, 48956, -33710 ), 225, "spaceport_computer_terminal_01", [ "geneva_periph_lake_tr", "geneva_periph_south_tr", "phstreets_hill_tr", "phstreets_tower_ex_tr", "phstreets_fountain_tr" ] );
            else
                mission( "Hold the streets of Geneva", ( 55762, 33118, -34807 ), 0, "spaceport_computer_terminal_01", [ "geneva_periph_lake_tr", "geneva_periph_south_tr", "phstreets_streets_tr", "phstreets_robots_tr" ] );

            break;
        case "rogue":
            if ( level.arena_n == 11 )
                mission( "Hold the depot", ( 35983, 40889, -506 ), 180, "server_console_retractable", [ "rogue_depot_tr", "rogue_civilian_tr", "rogue_base_tr" ], "ind_railing_02_128", 1500 );
            else if ( level.arena_n == 12 )
                mission( "Hold the evacuation bay", ( 33910, 46852, -119 ), 270, "server_console_retractable", [ "rogue_civilian_tr", "rogue_finale_tr", "rogue_base_tr" ], "ind_railing_02_128" );
            else
                mission( "Hold the asteroid mine", ( 28393, 43200, -647 ), 230, "server_console_retractable", [ "rogue_shipping_tr", "rogue_base_tr" ], "ind_railing_02_128" );

            break;
        case "titan":
            if ( level.arena_n == 9 )
                mission( "Hold the canyon", ( -46316, -41702, -64355 ), 0, "server_console_retractable", [ "titan_base_tr", "titan_canyon_a_tr", "titan_canyon_b_tr" ] );
            else
                mission( "Hold the refinery", ( -30919, -41935, -65122 ), 22, "server_console_retractable", [ "titan_base_tr", "titan_canyon_b_tr", "titan_refinery_tr", "titan_c12arena_tr" ] );

            break;
        case "prisoner":
            mission( "Hold the old town", ( -862, -14107, -1541 ), 90, "server_console_retractable", [ "prisoner_pre_church_tr", "prisoner_periph_ground_tr", "pnr_old_town_first_street_b_tr", "pnr_old_town_first_street_a_tr", "pnr_ground_courtyard_leftside_01_tr", "pnr_ground_courtyard_rightside_01_tr", "pnr_ground_courtyard_middle_01_tr", "pnr_cathedral_upper_sec_b_exterior_tr", "pnr_ground_courtyard_top_01_tr", "pnr_ground_courtyard_top_03_tr" ], "gnv_railing_ornate_01" );
            break;
        case "yard":
            mission( "Hold the shipyard's control room", ( 337, 25407, 2002 ), 270, "equipment_sdf_kiosk_01_off", [ "yard_base_tr", "yard_base_capitalship_tr", "yard_vista_tr", "yard_vista_ring_tr", "yard_central_tr" ], "barriers_clean_01" );
            break;
    }
}

mission( title, spot, yaw, model, parts, mark, size )
{
    setup( title, spot, yaw, model );

    if ( isdefined( mark ) )
    {
        level.arena.mark = mark;
        precachemodel( mark );
    }

    if ( isdefined( size ) )
        level.arena.wide = size;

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
    level.arena.wide = 1700;
    level.arena.low = 900;
    level.arena.mark = "barrier_concrete_modular_01";
    precachemodel( model );
    precachemodel( level.arena.mark );
    level.points = [];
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
    option( "role", [ 0, 1 ], 1 );
    option( "wave", [ 1, 3, 5, 8, 10, 15, 20, 30 ], 1 );
    option( "ramp", [ 0.65, 1, 1.5, 2.2 ], 2 );
    option( "rest", [ 5, 15, 25, 45, 90, 9999 ], 3 );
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

    if ( level.set["gun"] == "random" )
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
    wait 2;
    words = "Buy at the terminals, hold out against every wave";

    if ( level.custom )
        words = "Your own rules. " + words;

    banner( level.arena.title, words, 5 );

    if ( level.set["role"] )
        level thread enemy_on();

    if ( level.set["rest"] > 1000 )
        rest( level.set["rest"] );
    else
        rest( min( 20, level.set["rest"] ) );

    for (;;)
    {
        level.wave++;

        if ( isdefined( level.jump ) )
        {
            level.wave = level.jump;
            level.jump = undefined;
        }

        level.won = undefined;

        if ( level.role == "enemy" && !isdefined( level.hero ) )
            hero_spawn();

        run_wave();

        if ( isdefined( level.jump ) )
            continue;

        if ( level.role == "enemy" )
        {
            enemy_wave_over();
            continue;
        }

        summary();
        rest( level.set["rest"] );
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
    role( "recruit", "smg", 1, 5, 10, 70, 0.45, 1, 60 );
    role( "regular", "ar", 3, 10, 9, 110, 0.75, 1, 80 );
    role( "hardened", "ar", 7, 16, 9, 170, 1, 1.08, 110 );
    role( "elite", "lmg", 12, 999, 10, 260, 1.3, 1.12, 150 );
    // the specialists between them
    role( "c6", "c6ar", 3, 999, 4, 0, 0.8, 1, 90 );
    role( "rusher", "shotgun", 4, 999, 3, 130, 0.9, 1.22, 110 );
    role( "martyr", "smg", 6, 999, 2, 120, 0.8, 1.05, 110 );
    role( "bomb", "c6smg", 8, 999, 2, 0, 0.8, 1.2, 120 );
    role( "grenadier", "ar", 9, 999, 2, 160, 0.9, 1, 130 );
    role( "heavy", "lmg", 10, 999, 2, 650, 1.1, 0.85, 300 );
    role( "marksman", "sniper", 11, 999, 1, 140, 1.8, 1, 180 );
}

pick()
{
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

run_wave()
{
    level endon( "over" );
    level.rank = rank( level.wave );
    count = int( max( 1, min( 44, 5 + 2 * level.wave ) * level.set["ecount"] ) );
    crowd = int( min( level.set["ealive"], 4 + level.rank ) );
    level.left = count;
    level.kills = 0;
    level.heads = 0;
    level.began = gettime();
    level.whole = count;

    level.armored = level.set["boss"] > 0 && level.wave % level.set["boss"] == 0 && isdefined( big() );

    if ( level.armored )
    {
        bosses = 1 + ( level.rank >= 15 ) + ( level.rank >= 25 );
        level.left = level.left + bosses;
        level.whole = level.left;

        if ( level.wave == 10 )
            banner_wave( "Armored assault: a heavy robot and heavy soldiers" );
        else
            banner_wave( "Armored assault: a heavy robot is coming" );

        thread boss_wave( bosses );
    }
    else
        banner_wave( news() );

    while ( count > 0 && !stopped() )
    {
        if ( getaiarray( "axis" ).size < crowd )
        {
            if ( one() )
                count--;
        }

        wait( randomfloatrange( 0.3, 1.2 ) * max( 0.4, 1 - 0.05 * level.rank ) );
    }

    while ( level.left > 0 && !stopped() )
    {
        wait 0.5;
        list = getaiarray( "axis" );

        // the last of a wave do not hide
        if ( list.size <= 3 && level.role != "enemy" )
        {
            foreach ( guy in list )
            {
                guy.goalradius = 200;
                guy.favoriteenemy = level.player;
                guy getenemyinfo( level.player );
            }
        }

        if ( list.size == 0 && !isdefined( level.mine ) )
            level.left = 0;
    }
}

stopped()
{
    return isdefined( level.jump ) || isdefined( level.won );
}

// Where one comes from: the arena's own places, or ground the player does not see.
// Like an assault: a few come the same way one after the other, and the next few from another side.
place()
{
    center = level.player.origin;

    if ( level.role == "enemy" && isdefined( level.hero ) )
        center = level.hero.origin;

    if ( isdefined( level.way ) && level.way_left > 0 && distance2d( level.way.origin, center ) > 600 )
    {
        level.way_left--;
        return beside( level.way, center );
    }

    level.way_left = randomintrange( 2, 5 );

    if ( level.points.size > 0 )
    {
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

        if ( !good_node( node, center ) )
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

good_node( node, center )
{
    if ( isdefined( node.type ) && ( node.type == "Begin" || node.type == "End" ) )
        return 0;

    if ( !inside( node.origin, 700 ) )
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

one()
{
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
    health = it.health;

    if ( health == 0 )
        health = guy.health;

    if ( level.rank > 12 )
        health = health * ( 1 + 0.05 * ( level.rank - 12 ) );

    health = health * level.set["ehealth"];

    if ( level.role == "enemy" )
        health = health * 0.6;   // one man against many

    guy.maxhealth = int( max( 1, health ) );
    guy.health = guy.maxhealth;
    guy.moveplaybackrate = it.speed * level.set["espeed"];
    aim = it.aim * min( 1.5, 0.8 + 0.03 * level.rank ) * level.set["eaim"];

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
    wave = level.wave;

    for ( i = 0; i < count; i++ )
    {
        wait 4;

        if ( wave != level.wave || stopped() )
            return;

        boss();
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
}

boss_hits()
{
    self endon( "death" );

    for (;;)
    {
        self waittill( "bullethit", by );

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

// ---- the map in the corner: what can be walked on, terminals, allies, enemies who are near or see the player --------
map()
{
    level.m_mid = 69;
    bar( 12, 12, 114, 114, ( 0.02, 0.04, 0.06 ), 0.55, 1 );
    edge = ( 0.6, 0.7, 0.8 );
    bar( 12, 12, 114, 1, edge, 0.4, 2 );
    bar( 12, 125, 114, 1, edge, 0.4, 2 );
    bar( 12, 12, 1, 114, edge, 0.4, 2 );
    bar( 125, 12, 1, 114, edge, 0.4, 2 );
    level.m_cells = dots( 100, 8, ( 0.62, 0.76, 0.86 ), 2 );
    level.m_desks = dots( 3, 6, ( 1, 0.82, 0.3 ), 4 );
    level.m_edge = [];
    level.m_ends = dots( 24, 4, ( 1, 0.55, 0.2 ), 3 );
    level.m_friends = dots( 3, 5, ( 0.4, 1, 0.5 ), 5 );
    level.m_foes = dots( 24, 5, ( 1, 0.25, 0.2 ), 6 );
    bar( 68, 63, 3, 10, ( 1, 1, 1 ), 0.95, 7 );
    bar( 66, 68, 7, 2, ( 1, 1, 1 ), 0.95, 7 );
}

dots( count, size, color, sort )
{
    list = [];

    for ( i = 0; i < count; i++ )
    {
        list[i] = bar( 0, 0, size, size, color, 0, sort );
        list[i].half = size / 2;
    }

    return list;
}

// Puts a dot at a place's spot on the map; off the map, it stays on the edge or does not show.
dot( e, origin, alpha, stay )
{
    d = origin - level.player.origin;
    x = ( d[0] * level.m_sin - d[1] * level.m_cos ) * 0.036;
    y = ( d[0] * level.m_cos + d[1] * level.m_sin ) * 0.036;
    most = 56 - e.half;

    if ( abs( x ) > most || abs( y ) > most )
    {
        if ( !stay )
        {
            e.alpha = 0;
            return;
        }

        x = max( 0 - most, min( most, x ) );
        y = max( 0 - most, min( most, y ) );
    }

    e.x = level.m_mid + x - e.half;
    e.y = level.m_mid - y - e.half;
    e.alpha = alpha;
}

map_think()
{
    level.m_ground = [];
    thread map_ground();

    for (;;)
    {
        wait 0.1;
        p = level.player;
        yaw = p.angles[1];
        level.m_cos = cos( yaw );
        level.m_sin = sin( yaw );
        near = level.extra["radar"] > gettime();
        n = 0;

        foreach ( guy in getaiarray( "axis" ) )
        {
            if ( n >= level.m_foes.size )
                break;

            if ( !near && distancesquared( guy.origin, p.origin ) > 810000 && !( guy cansee( p ) ) )
                continue;

            dot( level.m_foes[n], guy.origin, 1 - 0.5 * ( abs( guy.origin[2] - p.origin[2] ) > 120 ), near );
            n++;
        }

        for ( i = n; i < level.m_foes.size; i++ )
            level.m_foes[i].alpha = 0;

        n = 0;

        foreach ( guy in getaiarray( "allies" ) )
        {
            if ( n >= level.m_friends.size )
                break;

            dot( level.m_friends[n], guy.origin, 1, 0 );
            n++;
        }

        for ( i = n; i < level.m_friends.size; i++ )
            level.m_friends[i].alpha = 0;

        for ( i = 0; i < level.m_desks.size; i++ )
        {
            if ( isdefined( level.crates[i] ) )
                dot( level.m_desks[i], level.crates[i].origin, 1, 1 );
        }

        for ( i = 0; i < level.m_ends.size; i++ )
        {
            if ( isdefined( level.m_edge[i] ) )
                dot( level.m_ends[i], level.m_edge[i], 0.7, 0 );
        }

        for ( i = 0; i < level.m_cells.size; i++ )
        {
            if ( isdefined( level.m_ground[i] ) )
                dot( level.m_cells[i], level.m_ground[i], 0.4, 0 );
            else
                level.m_cells[i].alpha = 0;
        }
    }
}

map_ground()
{
    for (;;)
    {
        at = level.player.origin;
        new = [];

        for ( i = 0; i < 225; i++ )
        {
            spot = ( int( at[0] / 220 ) * 220 + ( i % 15 - 7 ) * 220, int( at[1] / 220 ) * 220 + ( int( i / 15 ) - 7 ) * 220, at[2] );
            on = getclosestpointonnavmesh( spot );

            if ( isdefined( on ) && distance2d( on, spot ) < 70 && abs( on[2] - at[2] ) < 260 && new.size < 100 )
                new[new.size] = spot;

            if ( i % 15 == 14 )
                wait 0.05;
        }

        level.m_ground = new;
    }
}

// ---- the edge of the arena: past it a mission has parts that are not there ------------------------------------------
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

        if ( inside( p.origin, 0 ) || isdefined( level.cheat ) && isdefined( level.cheat["noclip"] ) && level.cheat["noclip"] )
        {
            last = p.origin;
            continue;
        }

        if ( p islinked() )
            continue;

        to = vectornormalize( level.arena.spot - p.origin );

        // fallen: back to where there is ground
        if ( p.origin[2] < level.arena.spot[2] - level.arena.low || !inside( last, 30 ) )
            last = getclosestpointonnavmesh( level.arena.spot );

        p setvelocity( ( to[0] * 160, to[1] * 160, 0 ) );
        p setorigin( last );

        if ( gettime() > said )
        {
            said = gettime() + 4000;
            say( "The edge of the arena", 2 );
        }
    }
}

inside( origin, more )
{
    return distance2d( origin, level.arena.spot ) < level.arena.wide + more && origin[2] > level.arena.spot[2] - level.arena.low;
}

edge_marks()
{
    old = ( 0, 0, 0 );

    for ( i = 0; i < 48; i++ )
    {
        wait 0.05;
        angles = ( 0, i * 7.5, 0 );
        spot = level.arena.spot + anglestoforward( angles ) * ( level.arena.wide + 20 );
        on = getclosestpointonnavmesh( spot );

        if ( !isdefined( on ) || distance2d( on, spot ) > 60 || abs( on[2] - spot[2] ) > 700 )
            continue;

        e = spawn( "script_model", scripts\engine\utility::drop_to_ground( on + ( 0, 0, 20 ), 10, -300 ) );
        e.angles = angles + ( 0, 90, 0 );
        e setmodel( level.arena.mark );
        e notsolid();

        if ( i % 2 == 0 )
            level.m_edge[level.m_edge.size] = e.origin;
    }
}

edge_enemies()
{
    for (;;)
    {
        wait 2;

        foreach ( guy in getaiarray( "axis" ) )
        {
            if ( !isdefined( guy.born ) || gettime() - guy.born < 3000 || inside( guy.origin, 1100 ) )
                continue;

            spot = place();

            if ( isdefined( spot ) )
                guy _meth_80F1( spot.origin, spot.angles );
        }
    }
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
    // the score while the player is the enemy
    level.h_back2 = bar( 14, 140, 172, 26, ( 0, 0, 0 ), 0, 1 );
    level.h_boss = bar( 22, 160, 154, 3, ( 1, 0.35, 0.2 ), 0, 3 );
    info( "you", "You", 22, 143, 30, 1.1, white );
    info( "hero", "Hero", 66, 143, 36, 1.1, white );
    info( "health", "Health", 116, 143, 46, 1.1, ( 1, 0.6, 0.4 ) );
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
    level.h_info["skip"] settext( "Hold [{+activate}] and [{+melee_zoom}] to start now" );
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
        level.h_info["skip"].alpha = 0.9 * waits;

        if ( timed )
            level.h_info["nextn"] setvalue( int( level.next + 0.5 ) );

        wait 0.1;
    }
}

banner( title, under, time )
{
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
    wait 6;

    for ( i = 0; i < 4; i++ )
    {
        level.h_info["s" + i].alpha = 0;
        level.h_info["n" + i].alpha = 0;
    }
}

rest( time )
{
    level.next = time;

    while ( level.next > 0 && !isdefined( level.jump ) )
    {
        if ( !isdefined( level.shop ) && level.player meleebuttonpressed() && level.player usebuttonpressed() )
            break;

        wait 0.5;
        level.next = level.next - 0.5;
    }

    level.next = 0;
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
            terminal( spots[i].origin, spots[i].angles[1], names[i] );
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
    }

    return least < 1;
}

clear_way( a, b, up )
{
    return bullettrace( a + ( 0, 0, up ), b + ( 0, 0, up ), 0, undefined )["fraction"] > 0.97;
}

terminal( spot, yaw, name )
{
    spot = scripts\engine\utility::drop_to_ground( spot, 10, -1000 );
    e = spawn( "script_model", spot );
    e.angles = ( 0, yaw + level.arena.turn, 0 );
    e setmodel( level.arena.model );
    e hudoutlineenable( 1, 0, 0 );

    if ( isdefined( level.arena.top ) )
    {
        lid = spawn( "script_model", spot + ( 0, 0, level.arena.high ) );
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
            e good( "ally", 1500, "an ally" );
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

use_think()
{
    for (;;)
    {
        wait 0.05;
        desk = undefined;

        foreach ( e in level.crates )
        {
            if ( distancesquared( e.origin, level.player.origin ) < 8100 )
                desk = e;
        }

        on = isdefined( desk ) && level.role != "enemy" && isalive( level.player );
        level.h_info["use"].alpha = on;

        if ( !on )
            continue;

        level.h_info["use"] settext( "Press [{+activate}] to use the " + desk.label );

        if ( level.player usebuttonpressed() && !level.player meleebuttonpressed() )
        {
            level.h_info["use"].alpha = 0;
            shop( desk );
        }
    }
}

// ---- a terminal's screen ------------------------------------------------------------------------------------------
shop_hud()
{
    level.s_all = [];
    shop_bar( 0, 92, 330, 292, ( 0.02, 0.04, 0.07 ), 0.82, 20 );
    shop_bar( 0, 92, 330, 2, ( 1, 0.82, 0.3 ), 0.95, 21 );
    shop_bar( 0, 384, 330, 2, ( 1, 0.82, 0.3 ), 0.95, 21 );
    level.s_mark = shop_bar( 0, 160, 318, 20, ( 1, 0.82, 0.3 ), 0.3, 21 );
    level.s_name = shop_text( -155, 98, 1.6, "left", ( 1, 0.82, 0.3 ) );
    level.s_money = shop_text( 155, 98, 1.6, "right", ( 0.6, 1, 0.6 ) );
    level.s_page = shop_text( 0, 126, 1.25, "center", ( 1, 1, 1 ) );
    level.s_note = shop_text( 0, 344, 1.1, "center", ( 1, 0.5, 0.4 ) );
    level.s_keys = shop_text( 0, 364, 1, "center", ( 0.72, 0.76, 0.8 ) );
    level.s_keys settext( "[{+forward}] [{+back}] choose    [{+moveleft}] [{+moveright}] page    [{+activate}] buy    [{+melee_zoom}] leave" );
    level.s_rows = [];
    level.s_cost = [];

    for ( i = 0; i < 9; i++ )
    {
        level.s_rows[i] = shop_text( -150, 152 + 21 * i, 1.15, "left", ( 1, 1, 1 ) );
        level.s_cost[i] = shop_text( 150, 152 + 21 * i, 1.15, "right", ( 0.6, 1, 0.6 ) );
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

shop( desk )
{
    p = level.player;
    level.shop = desk;
    hold = spawn( "script_origin", p.origin );
    p playerlinkto( hold );
    p scripts\engine\utility::allow_fire( 0 );
    p scripts\engine\utility::allow_melee( 0 );
    p scripts\engine\utility::allow_offhand_weapons( 0 );
    p playsound( "ui_pip_on_hud_right" );
    level.s_name settext( desk.label );
    level.s_note settext( "" );
    shop_show( 1 );
    level.s_top = 0;
    level.s_bought = 0;
    shop_draw( desk );
    moved = gettime() + 250;
    used = 1;

    while ( isalive( p ) && level.role != "enemy" && !( p meleebuttonpressed() ) )
    {
        wait 0.05;
        move = p getnormalizedmovement();
        e = level.pages[desk.pages[desk.at]];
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
                moved = gettime() + 350;
            }

            level.s_note settext( "" );
            p playsound( "armory_terminal_tick" );
            shop_draw( desk );
        }

        if ( e.name == "smith" && p getcurrentweapon() != level.s_gun )
            shop_draw( desk );

        if ( p usebuttonpressed() )
        {
            if ( !used )
            {
                used = 1;
                shop_buy( e.goods[e.at] );
                shop_draw( desk );
            }
        }
        else
            used = 0;
    }

    shop_show( 0 );
    p playsound( "ui_pip_off_hud_right" );
    p unlink();
    hold delete();

    while ( p meleebuttonpressed() || p usebuttonpressed() )
        wait 0.05;

    p scripts\engine\utility::allow_fire( 1 );
    p scripts\engine\utility::allow_melee( 1 );
    p scripts\engine\utility::allow_offhand_weapons( 1 );
    level.shop = undefined;
    wait 0.3;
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

    if ( e.at >= e.goods.size )
        e.at = 0;

    level.s_top = int( max( 0, min( e.goods.size - 9, e.at - 4 ) ) );
    level.s_money settext( "$" + level.cash );
    level.s_page settext( page_name( e.name ) );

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
    level.s_mark.y = 150 + 21 * ( e.at - level.s_top );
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
            if ( !isdefined( level.kinds["ally"] ) )
                return "No allies here";

            if ( level.allies >= 2 )
                return "You already have two allies";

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
            thread ally();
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

ally()
{
    from = level.kinds["ally"];
    from.origin = level.player.origin - anglestoforward( level.player.angles ) * 60;
    from.count = 2;
    guy = from scripts\sp\utility::_id_10619( 1 );

    if ( !isdefined( guy ) )
    {
        level.cash = int( level.cash + 1500 * level.set["price"] );
        say( "No room for an ally here", 2 );
        return;
    }

    level.allies++;
    guy.maxhealth = guy.maxhealth * 4;
    guy.health = guy.maxhealth;
    guy.goalradius = 300;
    guy setgoalentity( level.player );
    guy waittill( "death" );
    level.allies--;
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

            if ( shield != ( level.revives > 0 ) )
            {
                shield = level.revives > 0;
                self _meth_80CB( shield );
            }

            if ( shield && self.health <= 1 )
            {
                level.revives--;
                level.armor = int( max( level.armor, 150 ) );
                heal( 1 );
                say( "Revived", 2 );
                level.player thread revived();
                level thread protect();
            }
        }
        else
            shield = 0;

        wait 0.05;
    }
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
