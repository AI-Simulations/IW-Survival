main()
{
    level._id_4A3A = 1;
    setsaveddvar( "sm_sunsamplesizenear", 0.5 );
    setsaveddvar( "sm_spotdistcull", 900 );
    setsaveddvar( "r_umbraMinObjectContribution", 0 );
    setomnvar( "ui_chyron", 0 );
    scripts\sp\utility::_id_116CB( "europa" );
    scripts\sp\maps\europa\gen\europa_art::main();
    scripts\sp\maps\europa\europa_fx::main();
    scripts\sp\maps\europa\europa_precache::main();
    scripts\sp\maps\europa\europa_anim::main();
    level.primary = "iw7_m4+acogm4+fastaim+silencer";
    scripts\sp\utility::_id_F343( "survival" );
    scripts\sp\utility::_id_1749( "survival", ::arena_start, "Survival", ::arena_logic, [ "europa_fatty_tr" ] );
    _id_D7FB();
    precachemodel( "container_equipment_crate_lid" );
    precachemodel( "container_equipment_crate_no_lid" );
    precachemodel( "sdf_console_control_panel_08_rig" );
    precachemodel( "europa_armory_plr_self_destruct_console" );
    precachemodel( "p7_desk_metal_military_03_tablet" );
    precachemodel( "lab_desk_02_drawers" );
    precachemodel( "moving_lab_desk" );
    precachemodel( "electrical_airlock_cycle_button" );
    _id_6E3A();
    _id_0F1E::main();
    _id_0F1F::main();
    scripts\sp\utility::_id_1263F( "europa_fatty_tr" );
    scripts\sp\load::main();
    _id_0F21::main();
    scripts\sp\maps\europa\europa_armory::_id_220C();
    _id_0B11::_id_37A9();
    scripts\engine\pipes::main();
    level.pipesdamage = 0;
    level thread _id_0A2F::_id_3D61();
    scripts\engine\utility::array_call( getentarray( "notsolid_on_load", "script_noteworthy" ), ::notsolid );
    scripts\engine\utility::array_thread( getentarray( "hide_on_load", "script_noteworthy" ), scripts\sp\utility::_id_8E7E );
    scripts\sp\utility::_id_28D7( "axis" );
    array_off( "trigger_multiple_autosave", "classname" );
    array_off( "self_destruct_triggers", "script_noteworthy" );
    array_off( "c12_trigger", "targetname" );
    array_off( "player_exposed_trig", "targetname" );
    array_off( "steeldragon_pickup", "targetname" );
    footsteps();
    setsaveddvar( "r_mbenable", 0 );
}

footsteps()
{
    var_0 = "soldier";
    scripts\anim\utility::_id_F715( var_0, "snow", loadfx( "vfx/iw7/core/footstep/vfx_footstep_snow_medium.vfx" ) );
    scripts\anim\utility::_id_F715( var_0, "ice", loadfx( "vfx/iw7/core/footstep/vfx_footstep_snow_medium.vfx" ) );
    scripts\anim\utility::_id_F716( var_0, "snow", loadfx( "vfx/iw7/core/footstep/vfx_footstep_snow_medium.vfx" ) );
    scripts\anim\utility::_id_F716( var_0, "ice", loadfx( "vfx/iw7/core/footstep/vfx_footstep_snow_medium.vfx" ) );
}

_id_D7FB()
{
    precachemodel( "weapon_steeldragon_vm" );
    precachemodel( "robot_c12" );
    precachemodel( "veh_mil_air_un_pocketdrone" );
    precachemodel( "crr_light_overhead_01_off" );
    precachemodel( "robot_c6" );
    precacherumble( "light_2s" );
    precacherumble( "heavy_1s" );
    precacherumble( "heavy_3s" );
    precacherumble( "sniper_fire" );
    precacherumble( "damage_heavy" );
    precacherumble( "damage_light" );
    precacheitem( "jackal_mg_projectile" );
    precacheitem( "antigrav" );
    precacheitem( "iw7_m4_snow" );
    precacheitem( "iw7_fhr_snow" );
    precachemodel( "tactical_knife_iw7_vm" );
    precachemodel( "veh_mil_air_un_dropship_hero_interior_snow" );
    precachemodel( "body_hero_t_frost" );
    precachemodel( "body_hero_sipes_frost" );
    precachemodel( "head_hero_t_helmet_frost" );
    precachemodel( "helmet_head_hero_sipes_frost" );
    precachemodel( "pack_un_jackal_pilots_frost" );
    precachemodel( "viewmodel_un_jackal_pilots_frost" );
    precachemodel( "viewmodel_un_jackal_pilots" );
    precachemodel( "head_hero_t_hqss" );
    precachemodel( "head_hero_sipes_cine_hqss" );
    precachestring( &"EUROPA_OBJECTIVE_ACCESS" );
    precachestring( &"EUROPA_OBJECTIVE_FSPAR" );
    precachestring( &"EUROPA_OBJECTIVE_ESCAPE" );
}

_id_6E3A()
{
    scripts\engine\utility::flag_init( "entering_labs" );
    scripts\engine\utility::flag_init( "breach_det_complete" );
    scripts\engine\utility::flag_init( "lab_walk_c12_scene_salter" );
    scripts\engine\utility::flag_init( "lab_walk_c12_scene_done" );
    scripts\engine\utility::flag_init( "flashlights_off" );
    scripts\engine\utility::flag_init( "airlock_robot_scene_done" );
    scripts\engine\utility::flag_init( "player_in_combat" );
    scripts\engine\utility::flag_init( "engineer_scene_start" );
    scripts\engine\utility::flag_init( "mccallum_rummage_idle" );
    scripts\engine\utility::flag_init( "salter_rummage_idle" );
    scripts\engine\utility::flag_init( "mccallum_office_scene_done" );
    scripts\engine\utility::flag_init( "salter_office_scene_done" );
    scripts\engine\utility::flag_init( "player_grabbed_drone" );
    scripts\engine\utility::flag_init( "exit_engineer_office" );
    scripts\engine\utility::flag_init( "engineer_office_exit_door_open" );
    scripts\engine\utility::flag_init( "engineer_scene_complete" );
    scripts\engine\utility::flag_init( "armory_lights_on" );
    scripts\engine\utility::flag_init( "armory_c6_combat_complete" );
    scripts\engine\utility::flag_init( "player_opened_vault_door" );
    scripts\engine\utility::flag_init( "c12_event_player_ready" );
    scripts\engine\utility::flag_init( "c12_event_salter_ready" );
    scripts\engine\utility::flag_init( "c12_event_begin" );
    scripts\engine\utility::flag_init( "c12_fight_begin" );
    scripts\engine\utility::flag_init( "mccallum_turned_on_maglift" );
    scripts\engine\utility::flag_init( "mccallum_enters_c12_fight" );
    scripts\engine\utility::flag_init( "c12_fight_end" );
    scripts\engine\utility::flag_init( "steal_dragon_handoff" );
    scripts\engine\utility::flag_init( "player_used_heavy_weapon" );
    scripts\engine\utility::flag_init( "open_armory_exit_door" );
    scripts\engine\utility::flag_init( "combat_emp_breach_start" );
    scripts\engine\utility::flag_init( "combat_emp_breach_done" );
    scripts\engine\utility::flag_init( "jammed_door_unjammed" );
    scripts\engine\utility::flag_init( "player_at_broken_door" );
    scripts\engine\utility::flag_init( "engineer_at_broken_door" );
    scripts\engine\utility::flag_init( "broken_door_scene_done" );
    scripts\engine\utility::flag_init( "open_lab_exit_door" );
    scripts\engine\utility::flag_init( "sd_in_position_for_package" );
    scripts\engine\utility::flag_init( "sd_package_is_loaded" );
    scripts\engine\utility::flag_init( "sd_moveto_armory" );
    scripts\engine\utility::flag_init( "sd_moveto_broken_room" );
    scripts\engine\utility::flag_init( "sd_allow_jumpoff" );
    scripts\engine\utility::flag_init( "sd_moveto_lab_combat" );
    scripts\engine\utility::flag_init( "sd_allow_jumpon" );
    scripts\engine\utility::flag_init( "sd_moveto_airlock_position" );
    scripts\engine\utility::flag_init( "sd_moveto_lab_exit" );
    scripts\engine\utility::flag_init( "sd_reached_broken_door" );
    scripts\engine\utility::flag_init( "sd_waiting_for_allies" );
    scripts\engine\utility::flag_init( "sd_reached_defend" );
}

array_off( var_0, var_1 )
{
    foreach ( var_3 in getentarray( var_0, var_1 ) )
        var_3 delete();
}

arena_start()
{
    stopcinematicingame();
    level.player setorigin( ( 33560, -11660, -620 ) );
    level.player setplayerangles( ( 0, 180, 0 ) );
}

arena_logic()
{
    scripts\common\debug_reflection::setup( "Hold the hangar", ( 33560, -11660, -620 ), 180, "lab_desk_02_drawers" );
    level.arena.open = ::open_doors;
    level.arena.bossplace = 1;
    level.arena.wide = 3000;   // the whole base is loaded here; the ground scan brings the edge in where it ends
    level.arena.mark = "container_equipment_crate_lid";
    point( ( 33694, -11126, -620 ), 270 );
    point( ( 33752, -11168, -612 ), 270 );
    point( ( 33136, -12352, -620 ), 90 );
    point( ( 33184, -12344, -620 ), 90 );
    point( ( 33104, -11249, -468 ), 270 );
    point( ( 33144, -11249, -468 ), 270 );
    point( ( 33928, -11248, -460 ), 270 );
    point( ( 33902, -11198, -460 ), 270 );
    kind( "smg", "tram_initial_enemies", "targetname" );
    kind( "ar", "engineer_office_enemy3", "targetname" );
    kind( "lmg", "actor_enemy_sdf_snow_ar", "classname" );
    kind( "c12", "c12_spawner", "targetname" );
    kind( "c6ar", "actor_enemy_c6_ar", "classname" );
    kind( "c6smg", "actor_enemy_c6_smg", "classname" );
    kind( "ally", "actor_ally_pilot_t", "classname" );
    stand( ( 33390, -12055, -600 ), "weapons" );
    stand( ( 33576, -11225, -600 ), "equipment" );
    stand( ( 33720, -11975, -600 ), "support" );
    level.arena.kinds = 1;
    scripts\common\debug_reflection::logic();
}

stand( origin, name )
{
    spot = spawnstruct();
    spot.origin = origin;
    spot.angles = ( 0, 0, 0 );
    spot scripts\common\debug_reflection::wall();
    scripts\common\debug_reflection::terminal( spot.origin, spot.angles[1], name );
}

point( origin, yaw )
{
    scripts\common\debug_reflection::point( origin, yaw );
}

kind( name, value, key )
{
    foreach ( from in getspawnerarray() )
    {
        if ( key == "targetname" && isdefined( from.targetname ) && from.targetname == value || key == "classname" && isdefined( from.classname ) && from.classname == value )
        {
            level.kinds[name] = from;
            return;
        }
    }
}

open_doors()
{
    if ( isdefined( level.opened ) )
        return;

    level.opened = 1;

    foreach ( door in getentarray( "armory_doors", "targetname" ) )
    {
        if ( !isdefined( door.script_parameters ) || door.script_parameters != "room2_doors" )
            continue;

        to = scripts\engine\utility::getstruct( door.target, "targetname" );
        clip = getent( door.target, "targetname" );

        if ( isdefined( clip ) )
            clip linkto( door );

        if ( isdefined( door._id_EE88 ) )
            setumbraportalstate( door._id_EE88, 1 );

        door moveto( to.origin, 3, 0.3, 0.3 );
        door thread door_paths( clip );
    }

    playworldsound( "scn_europa_fspar_door_open", ( 33007, -11736, -560 ) );
}

door_paths( var_0 )
{
    self waittill( "movedone" );

    if ( isdefined( var_0 ) )
        var_0 connectpaths();
}

