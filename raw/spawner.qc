// SPANWER. 17/08/25
// ID's reference: https://github.com/id-Software/quake-rerelease-qc/blob/main/quakec_mg1/horde.qc

/* ============================================================
NEXT    - SPAWN KEYS TO NEW AREAS -- DONE
        - MONSTERS DROPPING ITEMS. Already part of the game and seems to be the better way to play the game. I was not considering it:
                ~Will need to change random item spawns. Maybe the spawned weapons are the odd ones and the weapons on map are the base ones (shotgun, smg, g launcher)
        - BUFFED ENEMIES (SKINS?)
            ~grunts with burst fire
            ~enforcer that buffs attack speed of monsters around
        - POINTS/TIME ALIVE/WAVES DEFEATED
============================================================= */

//============ VARIABLES 
// Wave tracking
float wave_number;              // Used to select which enemies will spawn
float wave_budget;              // Max points a wave can spend 
float wave_budget_spent;        // Points spent on current wave 

// Spawn point iteration
entity spawn_cursor;           // Is used as a pointer for the current spawn point  

// Grid layout 
float grid_spacing    = 64;    // Grid size
float grid_size       = 2;     // 2 -> 2x2 grid
float grid_index;              // 

// Rewards
float reward_wave_internal;
entity next_spawn_point_item;
float should_rewards_spawn;
float was_reward_collected;

// Key
float key_wave_internal;
float max_keys_to_spawn;
float keys_spawned;
float should_key_spawn;
float was_key_collected;

// Extra details
float countdown_timer;

// ============ CACHING STUFF 
void() precache_monsters = 
{
    // enforcer
    precache_model2 ("progs/enforcer.mdl");
    precache_model2 ("progs/enforcer_headless.mdl");
    precache_model2 ("progs/h_enf.mdl");
    precache_sound ("soldier/sattck1.wav");
    precache_sound2 ("enforcer/death1.wav");
    precache_sound2 ("enforcer/idle1.wav");
    precache_sound2 ("enforcer/pain1.wav");
    precache_sound2 ("enforcer/pain2.wav");
    precache_sound2 ("enforcer/sight1.wav");
    precache_sound2 ("enforcer/sight2.wav");
    precache_sound2 ("enforcer/sight3.wav");
    precache_sound2 ("enforcer/sight4.wav");

    // fiend
    precache_model ("progs/demon.mdl");
    precache_model ("progs/h_demon.mdl");
    precache_model ("progs/demon_gib_claw.mdl");
    precache_model ("progs/demon_gib_leg.mdl");
    precache_model ("progs/demon_gib_ass.mdl");
    precache_sound ("demon/ddeath.wav");
    precache_sound ("demon/dhit2.wav");
    precache_sound ("demon/djump.wav");
    precache_sound ("demon/dpain1.wav");
    precache_sound ("demon/idle1.wav");
    precache_sound ("demon/sight2.wav");

    // grunt 
    precache_sound2 ("enforcer/enfire.wav");
    precache_sound2 ("enforcer/enfstop.wav");
    precache_model2 ("progs/laser.mdl");
    precache_model ("progs/soldier.mdl");
    precache_model ("progs/soldier_headless.mdl");
    precache_model ("progs/h_guard.mdl");
    precache_model ("progs/gib1.mdl");
    precache_model ("progs/gib2.mdl");
    precache_model ("progs/gib3.mdl");
    precache_sound ("soldier/death1.wav");
    precache_sound ("soldier/idle.wav");
    precache_sound ("soldier/pain1.wav");
    precache_sound ("soldier/pain2.wav");
    precache_sound ("soldier/sattck1.wav");
    precache_sound ("soldier/sight1.wav");
    precache_sound ("player/udeath.wav");       // gib death

    // hellknight
    precache_model2 ("progs/hknight.mdl");
    precache_model2 ("progs/hknight_trail.mdl");
    precache_model2 ("progs/hknight_headless.mdl"); 
    precache_model2 ("progs/h_hellkn.mdl");
    precache_sound2 ("hknight/attack1.wav");
    precache_sound2 ("hknight/death1.wav");
    precache_sound2 ("hknight/pain1.wav");
    precache_sound2 ("hknight/sight1.wav");
    precache_sound2 ("hknight/idle.wav");
    precache_sound2 ("hknight/grunt.wav");
    precache_sound ("hknight/hit.wav");     // used by C code, so don't sound2
    precache_sound ("knight/sword1.wav");
    precache_sound ("knight/sword2.wav");

    // knight
    precache_model ("progs/knight.mdl");
    precache_model ("progs/knight_trail.mdl");
    precache_model ("progs/knight_headless.mdl");
    precache_model ("progs/h_knight.mdl");
    precache_sound ("knight/kdeath.wav");
    precache_sound ("knight/khurt.wav");
    precache_sound ("knight/ksight.wav");
    precache_sound ("knight/sword1.wav");
    precache_sound ("knight/sword2.wav");
    precache_sound ("knight/idle.wav");
    
    // ogre
    precache_model ("progs/ogre.mdl");
    precache_model ("progs/h_ogre.mdl");
    precache_model ("progs/ogre_headless.mdl");
    precache_model ("progs/ogre_noweapon.mdl");
    precache_model ("progs/ogre_strip.mdl");
    precache_model ("progs/ogre_gib_hand.mdl");
    precache_model ("progs/ogre_gib_leg.mdl");
    precache_model ("progs/ogre_gib_plate.mdl");
    precache_model ("progs/grenade.mdl");
    precache_model ("progs/p_grenade.mdl");
    precache_sound ("weapons/pl_explode.wav");
    precache_sound ("ogre/ogdrag.wav");
    precache_sound ("ogre/ogdth.wav");
    precache_sound ("ogre/ogidle.wav");
    precache_sound ("ogre/ogidle2.wav");
    precache_sound ("ogre/ogpain1.wav");
    precache_sound ("ogre/ogsawatk.wav");
    precache_sound ("ogre/ogwake.wav");

    // scrag
    precache_model ("progs/wizard.mdl");
    precache_model ("progs/h_wizard.mdl");
    precache_sound ("wizard/hit.wav");      // used by c code
    precache_sound ("wizard/wattack.wav");
    precache_sound ("wizard/wdeath.wav");
    precache_sound ("wizard/widle1.wav");
    precache_sound ("wizard/widle2.wav");
    precache_sound ("wizard/wpain.wav");
    precache_sound ("wizard/wsight.wav");

    // shambler
    precache_model ("progs/shambler.mdl");
    precache_model ("progs/s_light.mdl");
    precache_model ("progs/h_shams.mdl");
    precache_model ("progs/shambler_gib_leg_up.mdl");
    precache_model ("progs/shambler_gib_leg_bottom.mdl");
    precache_model ("progs/shambler_gib_shield.mdl");
    precache_sound ("shambler/buildup.wav");
    precache_sound ("shambler/explosion.wav");
    precache_sound ("shambler/sattck1.wav");
    precache_sound ("shambler/sboom.wav");
    precache_sound ("shambler/sdeath.wav");
    precache_sound ("shambler/shurt2.wav");
    precache_sound ("shambler/sidle.wav");
    precache_sound ("shambler/ssight.wav");
    precache_sound ("shambler/melee1.wav");
    precache_sound ("shambler/melee2.wav");
    precache_sound ("shambler/smack.wav");
    precache_sound ("shambler/footsteps1.wav");
    precache_sound ("shambler/footsteps2.wav");
    precache_sound ("shambler/footsteps3.wav");

    // vore
    precache_model2 ("progs/shalrath.mdl");
    precache_model2 ("progs/shalrath_shield.mdl");
    precache_model2 ("progs/h_shal.mdl");
    precache_model ("progs/missle.mdl");
    precache_model ("progs/p_grenade.mdl");
    precache_model2 ("progs/missle_notrail.mdl");
    precache_model2 ("progs/shalrath_gib_leg.mdl");
    precache_sound2 ("shalrath/attack.wav");
    precache_sound2 ("shalrath/attack2.wav");
    precache_sound2 ("shalrath/death.wav");
    precache_sound2 ("shalrath/idle.wav");
    precache_sound2 ("shalrath/pain.wav");
    precache_sound2 ("shalrath/sight.wav");
    precache_sound ("weapons/pl_explode.wav");
    precache_sound ("weapons/f_grenade.wav");

    // dog
    precache_model ("progs/h_dog.mdl");
    precache_model ("progs/dog.mdl");
    precache_sound ("dog/dattack1.wav");
    precache_sound ("dog/ddeath.wav");
    precache_sound ("dog/dpain1.wav");
    precache_sound ("dog/dsight.wav");
    precache_sound ("dog/idle.wav");

    // items
    precache_model("progs/health_s.mdl");
    precache_sound("items/r_item1.wav");

    precache_model ("progs/armor.mdl");

    precache_model ("progs/g_shotgun.mdl");

    precache_model ("progs/g_smgs.mdl");

    precache_model ("progs/g_chaingun.mdl");

    precache_model ("progs/g_grenade.mdl");

    precache_model ("progs/g_gauss.mdl");

    precache_model ("progs/g_shock.mdl");

    precache_model ("progs/ammo/shells.mdl");

    precache_model ("progs/ammo/nails_big.mdl");
    precache_model ("progs/ammo/nails.mdl");

    precache_model ("progs/ammo/rockets.mdl");

    precache_model ("progs/ammo/cells.mdl");

    precache_model ("progs/ammo/bullets.mdl");

    precache_model ("progs/invulner.mdl");
    precache_sound ("items/protect.wav");
    precache_sound ("items/protect2.wav");
    precache_sound ("items/protect3.wav");

    precache_model ("progs/suit.mdl");
    precache_sound ("items/suit.wav");
    precache_sound ("items/suit2.wav");

    precache_model ("progs/invisibl.mdl");
    precache_sound ("items/inv1.wav");
    precache_sound ("items/inv2.wav");
    precache_sound ("items/inv3.wav");

    precache_model ("progs/quaddama.mdl");
    precache_sound ("items/damage.wav");
    precache_sound ("items/damage2.wav");
    precache_sound ("items/damage3.wav");

    precache_model ("progs/w_s_key.mdl");
    precache_sound("misc/medkey.wav");  // Medieval style
    precache_sound("misc/runekey.wav"); // Metal/Runic style  
    precache_sound("misc/basekey.wav"); // Base/Tech style
};

// ============ PLAYER START 
entity player_ref;
float has_initial_weapon;

void() give_player_initial_loadout =
{
    player_ref = find(world, classname, "player");

    // Player may not exist on the very first few frames
    if (!player_ref)
    {
        self.nextthink = time + 0.1;
        self.think = give_player_initial_loadout;
        return;
    }

    // Strip to katana only
    player_ref.items = IT_KATANA;

    player_ref.ammo_shells  = 0;
    player_ref.ammo_nails   = 0;
    player_ref.ammo_rockets = 0;
    player_ref.ammo_cells   = 0;

    player_ref.weapon       = IT_KATANA;
    player_ref.weaponmodel  = "progs/v_katana.mdl";
    player_ref.currentammo  = 0;
};

void() item_reaper_start =
{
    precache_monsters();    // would be nice to put this somewhere else.

    player_ref = find(world, classname, "player");

    setmodel (self, "progs/ammo/bullets.mdl");  // Need to change it to something else in the future

    self.solid = SOLID_TRIGGER;
    self.netname = "Megatech A8";
    setsize (self, '-16 -16 0', '16 16 56');
    StartItem();

    self.touch = item_reaper_start_touched;
};

void() item_reaper_start_touched =
{
    if (other.classname == "player")
    {
        has_initial_weapon = TRUE;

        // |= keeps existing items, just adds these flags
        other.items |= IT_KATANA | IT_PISTOL;
        other.weapon = IT_PISTOL;
        other.weaponmodel = "progs/v_pistol.mdl";
        other.ammo_nails = 50;

        dprint("'item_reaper_start' picked. Wave system can start.\n");

        remove(self);
    }
};

/* ============ SPAWN POINT CYCLING
    Iterate through all entities with classname "spawn_point" in a loop.
    - Call with spawn_cursor = 0 (or not set) to start at the first one.
    - Returns the next "spawn_point"; if none, wraps to the first.*/

entity() get_next_spawn_point =
{
    entity next;

    if (!spawn_cursor)
    {
        spawn_cursor = find(world, classname, "spawn_point");
        grid_index = 0;
    }
    else
    {
        next = find(spawn_cursor, classname, "spawn_point");
        if (!next || next.spawnflags == 1)
        {
            next = find(world, classname, "spawn_point");
        }
        spawn_cursor = next;
        grid_index = 0;
    }

    return spawn_cursor;
};

/* ============ ENEMY PICK & GRID SPAWN
    Spawn ONE enemy at the current grid slot near the current spawn point.*/
float(entity monster) get_monster_cost =
{
    if(monster.classname == "monster_army") return 1;           // grunt
    if(monster.classname == "monster_enforcer") return 2;       // enforcer
    if(monster.classname == "monster_knight") return 4;         // knight
    if(monster.classname == "monster_wizard") return 3;         // scrag
    if(monster.classname == "monster_hell_knight") return 5;    // hellknight    
    if(monster.classname == "monster_demon1") return 5;         // fiend 
    if(monster.classname == "monster_ogre") return 5;           // ogre
    if(monster.classname == "monster_shambler") return 8;       // shambler
    if(monster.classname == "monster_shalrath") return 8;       // vore
    if(monster.classname == "monster_dog") return 2;            // dog
    return 1;
};

void() get_monster =
{
    local float r;
    r = random();

    if (wave_number <= 3)
    {
        if(r <= 0.6) monster_army_spawn();
        else if(r <= 0.8) monster_enforcer_spawn();
        else monster_dog_spawn();
    }
    else if(wave_number <= 4)
    {
        if(r <= 0.5) monster_army_spawn();
        else if(r <= 0.8) monster_enforcer_spawn();
        else if(r <= 0.9) monster_knight_spawn();
        else monster_wizard_spawn();
    }
    else if(wave_number <= 8)
    {
        if(r <= 0.3) monster_army_spawn();
        else if(r <= 0.6) monster_enforcer_spawn();
        else if(r <= 0.8) monster_knight_spawn();
        else if(r <= 0.9) monster_hell_knight_spawn();
        else monster_wizard_spawn();
    }
    else if(wave_number <= 12)
    {
        if(r <= 0.2) monster_army_spawn();
        else if(r <= 0.5) monster_enforcer_spawn();
        else if(r <= 0.7) monster_knight_spawn();
        else if(r <= 0.8) monster_hell_knight_spawn();
        else if(r <= 0.9) monster_wizard_spawn();
        else monster_ogre_spawn();
    }
    else 
    {
        if(r <= 0.1) monster_army_spawn();
        else if(r <= 0.2) monster_enforcer_spawn();
        else if(r <= 0.3) monster_knight_spawn();
        else if(r <= 0.4) monster_hell_knight_spawn();
        else if(r <= 0.5) monster_wizard_spawn();
        else if(r <= 0.6) monster_ogre_spawn();
        else if(r <= 0.7) monster_demon1_spawn();
        else if(r <= 0.8) monster_shambler_spawn();
        else monster_shalrath_spawn();
    }
};

void() spawn_enemy_at_grid_slot =
{
    entity new_enemy, other_enemy_present;
    float col, row;
    vector pos, offset;

    // Compute grid coordinates (row/col) from a linear index
    col = grid_index % grid_size;          
    row = (grid_index - col) / grid_size;          

    // Build offset vector
    offset = '0 0 0';
    offset.x = col * grid_spacing - 32; // these magic 32 are to better center the spawn point
    offset.y = row * grid_spacing - 32;
    offset.z = 0;

    pos = spawn_cursor.origin + offset;

    // Create the entity and place it. spawn() is needed before assigning other values to new_enemy
    new_enemy = spawn();
    new_enemy.origin = pos;

    // Switch self to the new monster to call the proper spawn function
    entity oldself = self;
    self = new_enemy;

    other_enemy_present = findradius(self.origin, 64);  // MAYBE 64 will cause problems with larger monsters

    if(!other_enemy_present)
    {
        get_monster();

        wave_budget_spent = wave_budget_spent + get_monster_cost(new_enemy);

        // Make the monster angry at the player
        new_enemy.enemy = player_ref;
        monster_use();
        new_enemy.nextthink = time + 0.1;
    }

    // Restore self (always do this!)
    self = oldself;

    // Advance to next grid slot; when full, advance to next spawn point
    grid_index = grid_index + 1;
    if (grid_index >= grid_size * grid_size)
    {
        spawn_cursor = get_next_spawn_point();
        grid_index = 0;
    }
};

/* ============ WAVE SPAWNING LOOP
    Called repeatedly to spawn the current wave gradually.
    - Stops handing out new enemies once we reach the quota
    - Returns control to the main controller (which waits until enemies are dead)*/

void() wave_spawn_step =
{
    // Finished spawning this wave? Hand control back to controller.
    if (wave_budget_spent > wave_budget)    //(spawned_count >= wave_enemy_quota)
    {
        self.think = spawner_controller;
        self.nextthink = time + 0.5;
        return;
    }

    // Ensure we have a valid spawn point iterator
    if (!spawn_cursor)
    {
        spawn_cursor = get_next_spawn_point();
        grid_index = 0;

        self.think = wave_spawn_step;
        self.nextthink = time + 1;
        return;
    }

    // Spawn ONE enemy now
    spawn_enemy_at_grid_slot();

    // Schedule next enemy spawn
    self.think = wave_spawn_step;
    self.nextthink = time + 0.4;    // 0.4s between spawns; tweak to taste
};

void() wave_countdown 
{
    player_ref = find(world, classname, "player");

    dprint("Starting wave: ");
    dprint(ftos(wave_number));
    dprint("\n");

    if (countdown_timer > 0) {
        centerprint(player_ref, ftos(countdown_timer));
        countdown_timer = countdown_timer - 1;

        self.think = wave_countdown;
        self.nextthink = time + 1;
    } else {
        centerprint(player_ref, "NEW TEST STARTING.");

        self.think = wave_spawn_step;
        self.nextthink = time + 0.5;
    }
};

/* Start a new wave (called by the controller)
   - wave_number was already incremented by the controller
   - sets quota based on current wave
   - kicks off wave_spawn_step*/

void() start_new_wave =
{
    wave_budget = 20 + wave_number * 2;     //wave_enemy_quota = 5 + wave_number * 2;
    wave_budget_spent = 0;                  //spawned_count = 0;

    countdown_timer = 3;
    wave_number = wave_number + 1;

    // Reset per-wave state
    spawn_cursor = __NULL__;    // restart the spawn point cycle cleanly
    grid_index = 0;


    if (wave_number % reward_wave_internal == 0)
    {
        should_rewards_spawn = TRUE;
    }

    if (wave_number % key_wave_internal == 0)
    {
        should_key_spawn = TRUE;
    }

    self.think = wave_countdown;
    self.nextthink = time + 1;
};

/* ============ LIVING ENEMY CHECK
    Returns TRUE if any monster is still alive.*/
float() any_enemies_alive =
{
    entity e;

    for (e = nextent(world); e; e = nextent(e))
    {
        if (e.flags & FL_MONSTER)
            return TRUE;
    }

    return FALSE;
};

// ============ ITEMS SPAWNS
entity(entity ref_item) pick_random_weapon =
{
    local float r;
    r = random();

    if(r <= 0.4)
    {
        setmodel (ref_item, "progs/g_shotgun.mdl");
        ref_item.cnt = 1;
        ref_item.netname = "Megatech A8";
        ref_item.touch = item_reward_touched;
        setsize (ref_item, '-16 -16 0', '16 16 56');
        StartItem ();   
    }
    else if(r <= 0.8)
    {
        setmodel (ref_item, "progs/g_smgs.mdl");
        ref_item.cnt = 2;
        ref_item.netname = "Seburo-Sendai C390 x 2";
        ref_item.touch = item_reward_touched;
        setsize (ref_item, '-16 -16 0', '16 16 56');
        StartItem ();   
    }
    else
    {
        setmodel (ref_item, "progs/g_grenade.mdl");
        ref_item.cnt = 3;
        ref_item.netname = "Shogo-Kenbishi Auto-Load";
        ref_item.touch = item_reward_touched;
        setsize (ref_item, '-16 -16 0', '16 16 56');
        StartItem ();    
    }
};

void() delete_other_rewards =
{
    entity item, next;
    for (item = find(world, classname, "reward_item"); item; item = next)
    {
        next = find(item, classname, "reward_item");
        remove(item);
    }
}

entity() pick_random_reward = 
{
    entity random_item;
    float random_item_picked;

    player_ref = find(world, classname, "player");

    random_item = spawn();
    random_item_picked = random();

    if(random_item_picked <= 0.6)
    {   
        pick_random_weapon(random_item);
        dprint("Item 3 spawned.\n");
    
    }
    else if (random_item_picked <= 0.8)
    {
        setmodel (random_item, "progs/ammo/bullets.mdl");
        random_item.skin = 0;
        random_item.cnt = 5;    //bullets

        dprint("Item 2 spawned.\n");
        random_item.touch = item_reward_touched;
    }
    else
    {
        setmodel (random_item, "progs/armor.mdl");
        random_item.skin = 0;
        random_item.cnt = 4;    //armor_hp

        dprint("Item 1 spawned.\n");
        random_item.touch = item_reward_touched;
    }

    random_item.solid = SOLID_TRIGGER;
    setorigin(random_item, self.origin);
    setsize (random_item, '-16 -16 0', '16 16 56');
    //random_item.touch = item_reward_touched;
    StartItem ();

    return random_item;
};

/* ITEM INDEX.  1 = shotgun     | 2 = smg       | 3 = g_launcher
                4 = armor/hp    | 5 = bullets   | 6 = ?                 */

void() item_reward_touched = 
{
    if(other.classname != "player")
        return;

    if (self.cnt == 1)
    {
        other.items |= IT_SUPER_SHOTGUN;
        other.weapon = IT_SUPER_SHOTGUN;
        other.weaponmodel = "progs/v_shotgun.mdl";

        other.ammo_shells = other.ammo_shells + 10;
        sound (other, CHAN_ITEM, "weapons/pkup.wav", 1, ATTN_NORM);
    }
    else if(self.cnt == 2)
    {
        other.items |= IT_SMGS;
        other.weapon = IT_SMGS;
        other.weaponmodel = "progs/v_smgs.mdl";

        other.ammo_nails = other.ammo_nails + 100;
        sound (other, CHAN_ITEM, "weapons/pkup.wav", 1, ATTN_NORM);
    }
    else if (self.cnt == 3)
    {
        other.items |= IT_GRENADE_LAUNCHER;
        other.weapon = IT_GRENADE_LAUNCHER;
        other.weaponmodel = "progs/v_grenade.mdl";

        other.ammo_rockets = other.ammo_rockets + 6;
        sound (other, CHAN_ITEM, "weapons/pkup.wav", 1, ATTN_NORM);
    }
    else if (self.cnt == 4)
    {
        other.armorvalue = other.armorvalue + 50;
        other.health = other.health + 50;
    }
    else if (self.cnt == 5)
    {
        other.ammo_nails = other.ammo_nails + 50;
        other.ammo_rockets = other.ammo_rockets + 6;
        other.ammo_shells = other.ammo_shells + 25;
        other.ammo_cells = other.ammo_cells + 6;
        other.ammo_bullets = other.ammo_bullets + 48;
    }
    else if (self.cnt == 6)
    {
        other.max_health = other.max_health + 25;
    }
    else if (self.cnt == 7)
    {
        // TO DO. Max armor? May not be needed
    }
    else dprint("Item is not working. Why?");

    // Remove other items
    delete_other_rewards();

    dprint("Reward collected!");
    was_reward_collected = TRUE;

    self = find(world, classname, "spawner_controller");
    if (self) {
        self.think = start_new_wave;
        self.nextthink = 0.1;
    }
};

void() check_for_reward_wave = 
{
    was_reward_collected = FALSE;
    was_key_collected = FALSE;

    entity oldself;
    oldself = self;

    next_spawn_point_item = find(world, classname, "spawn_point_item");

    if(wave_number % reward_wave_internal == 0)
    {
        while(next_spawn_point_item)
        {
            self = next_spawn_point_item;

            entity new_item = pick_random_reward();
            new_item.classname = "reward_item";

            next_spawn_point_item = find(next_spawn_point_item, classname, "spawn_point_item");
        }
    }
    self = oldself;
};

void() key_touch_horde =
{
    if (!CheckValidTouch()) return;

    float gave = FALSE;
    
    if (self.items == IT_KEY1)
    {
        gave = key_give_silver(other);
    }
    else if (self.items == IT_KEY2)
    {
        gave = key_give_gold(other);
    }
    
    if (!gave) return;
    
    sound (other, CHAN_ITEM, self.noise, 1, ATTN_NORM);
    stuffcmd (other, "bf\n");

    self.solid = SOLID_NOT;
    self.model = string_null;

    activator = other;

    was_key_collected = TRUE;

    SUB_UseTargets();               // fire all targets / killtargets

    self = find(world, classname, "spawner_controller");
    if (self) {
        self.think = start_new_wave;
        self.nextthink = 0.1;
    }
}

void() spawn_key =
{
    was_key_collected = FALSE;

    entity new_key, key_spawn_point;

    key_spawn_point = find(world, classname, "spawn_point_key");

    if(!key_spawn_point)
    {
        dprint("No key_spawn_point found!.\n");
    }

    new_key = spawn();
    setmodel(new_key, "progs/w_s_key.mdl");
    new_key.netname = "silver key";
    new_key.touch = key_touch_horde;
    new_key.items = IT_KEY1;
    new_key.solid = SOLID_TRIGGER;
    
    setsize(new_key, '-16 -16 -24', '16 16 32');
    setorigin(new_key, key_spawn_point.origin);
    
    StartItem();

    keys_spawned = keys_spawned + 1;
}

// ============ MAP-FACING SPAWNS
void() spawn_point =
{
    self.classname = "spawn_point";
};

void() spawn_point_item = 
{
    self.classname = "spawn_point_item";
};

void() spawn_point_key =
{
    self.classname = "spawn_point_key";
}

void() activate_spawners =
{
    local entity e;

    e = find(world, targetname, self.target);

    while(e != world)
    {
        e.spawnflags = 0;

        e = find(e, targetname, self.target);
    }

    remove(self);
};

// Relay for doors/spawns. Targeting a spawn_point changes its flag to 0. Those start spawning.
void() spawner_relay_activate = 
{
    self.use = activate_spawners;
};

/* Main controller entity placed in the map
   - Waits for the player to get the initial weapon (item_reaper_start)
   - Waits until the map has no living enemies
   - Then increments wave number and starts a new wave*/

void() spawner_controller =
{
    reward_wave_internal = 2;   // spawn items each 3 waves
    key_wave_internal = 5;      // spawn a key each 5 waves
    max_keys_to_spawn = 3;      // max keys that will spawn on the map

    if (!has_initial_weapon)
    {
        give_player_initial_loadout();

        self.think = spawner_controller;
        self.nextthink = time + 0.2;
    }
    else if (!any_enemies_alive())
    {
        if (should_rewards_spawn == TRUE)
        {
            check_for_reward_wave();
            should_rewards_spawn = FALSE;
        }
        else if (should_key_spawn == TRUE && keys_spawned <= 3)
        {
            spawn_key();
            should_key_spawn = FALSE;
        }
        else
        {
            // Kick off the new wave
            self.think = start_new_wave;
            self.nextthink = time + 0.1;  
        }  
    }
    else
    {
        // Enemies still alive? check again later
        self.nextthink = time + 0.2;
    }
};