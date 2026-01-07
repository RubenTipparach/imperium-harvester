-- Planet Types & Challenges
-- Each planet has unique hazards and victory conditions

PLANET_TYPES = {
    -- Planet 1: Tutorial planet (Arrakis)
    {
        id = 1,
        name = "Arrakis Prime",
        desc = "The origin world. Rich in spice.",
        color = COL_ORANGE,
        color_dark = COL_BROWN,
        difficulty = 1,
        prestige_reward = 3,

        victory = {
            type = "waves",
            waves = 5,
            desc = "Survive 5 waves"
        },

        modifiers = {
            spice_multiplier = 1.0,
            enemy_health_mult = 1.0,
            enemy_damage_mult = 1.0,
            wave_speed_mult = 1.0
        },

        -- No special hazards on tutorial planet
        hazards = {},

        -- Visual definition for procedural rendering
        visuals = {
            seed = 12345,
            palette = {COL_BROWN, COL_RUST, COL_ORANGE, COL_TAN, COL_YELLOW},
            noise_scale = 0.035,
            octaves = 3,
            has_clouds = false
        }
    },

    -- Planet 2: Ocean world with tropical storms
    {
        id = 2,
        name = "Caladan Minor",
        desc = "Tropical storms flood the lowlands.",
        color = COL_TEAL,
        color_dark = COL_DARK_TEAL,
        difficulty = 2,
        prestige_reward = 4,

        victory = {
            type = "waves",
            waves = 8,
            desc = "Survive 8 waves"
        },

        modifiers = {
            spice_multiplier = 1.2,
            enemy_health_mult = 1.2,
            enemy_damage_mult = 1.0,
            wave_speed_mult = 1.0,
            storms = true
        },

        hazards = {"tropical_storms"},
        hazard_config = {
            storm_frequency = 0.025,  -- 2.5% chance per check
            storm_duration = 480,     -- 8 seconds
            storm_damage = 5          -- Lightning strike damage
        },

        visuals = {
            seed = 23456,
            palette = {COL_DARK_TEAL, COL_TEAL, COL_SKY, COL_BLUE},
            noise_scale = 0.04,
            octaves = 4,
            has_clouds = true,
            cloud_color = COL_DARK_GRAY,
            cloud_speed = 1.2
        }
    },

    -- Planet 3: Wildlife
    {
        id = 3,
        name = "Giedi Prime",
        desc = "Hostile wildlife attacks harvesters.",
        color = COL_DARK_GREEN,
        color_dark = COL_DARK_TEAL,
        difficulty = 2,
        prestige_reward = 4,

        victory = {
            type = "spice",
            amount = 10000,
            desc = "Mine 10,000 spice"
        },

        modifiers = {
            spice_multiplier = 0.8,
            enemy_health_mult = 1.0,
            enemy_damage_mult = 1.2,
            wildlife = true
        },

        hazards = {"wildlife"},
        hazard_config = {
            wildlife_population = 10,  -- Fixed population, doesn't respawn
            wildlife_damage = 10,
            wildlife_health = 60
        },

        visuals = {
            seed = 34567,
            palette = {COL_DARK_TEAL, COL_DARK_GREEN, COL_SEA_GREEN, COL_TEAL},
            noise_scale = 0.025,
            octaves = 3,
            has_clouds = true,
            cloud_color = COL_DARK_GRAY,
            cloud_speed = 0.3
        }
    },

    -- Planet 4: Volcanic world
    {
        id = 4,
        name = "Kaitain",
        desc = "Active volcanoes spew lava and ash.",
        color = COL_CRIMSON,
        color_dark = COL_RUST,
        difficulty = 3,
        prestige_reward = 5,

        victory = {
            type = "waves",
            waves = 10,
            desc = "Survive 10 waves"
        },

        modifiers = {
            spice_multiplier = 1.5,
            enemy_health_mult = 1.3,
            enemy_damage_mult = 1.2,
            tectonics = true
        },

        hazards = {"volcanoes"},
        hazard_config = {
            eruption_frequency = 0.008,
            lava_damage = 30,
            eruption_duration = 300,  -- 5 seconds of danger
            ash_slowdown = 0.6        -- 40% speed reduction
        },

        -- Requires building: Seismic Stabilizers
        required_building = "seismic_stabilizers",

        visuals = {
            seed = 45678,
            palette = {COL_DARK_PLUM, COL_RUST, COL_CRIMSON, COL_ORANGE, COL_YELLOW},
            noise_scale = 0.05,
            octaves = 4,
            has_clouds = true,
            cloud_color = COL_DARK_GRAY,
            cloud_speed = 0.4
        }
    },

    -- Planet 5: Asteroid belt
    {
        id = 5,
        name = "Ix Orbital",
        desc = "Asteroid impacts threaten all units.",
        color = COL_DARK_GRAY,
        color_dark = COL_BLACK,
        difficulty = 3,
        prestige_reward = 5,

        victory = {
            type = "time",
            ticks = 7200,  -- 2 minutes
            desc = "Survive 2 minutes"
        },

        modifiers = {
            spice_multiplier = 2.0,
            enemy_health_mult = 1.0,
            enemy_damage_mult = 1.5,
            asteroids = true
        },

        hazards = {"asteroids"},
        hazard_config = {
            asteroid_frequency = 0.015,
            asteroid_damage = 50,
            asteroid_warning = 90  -- 1.5 second warning
        },

        -- Requires: Point Defense System
        required_building = "point_defense",

        visuals = {
            seed = 56789,
            palette = {COL_BLACK, COL_DARK_GRAY, COL_LIGHT_GRAY, COL_LAVENDER},
            noise_scale = 0.03,
            octaves = 2,
            has_clouds = false
        }
    },

    -- Planet 6: Radiation
    {
        id = 6,
        name = "Tleilax",
        desc = "Radiation damages unshielded units.",
        color = COL_LIME,
        color_dark = COL_SEA_GREEN,
        difficulty = 4,
        prestige_reward = 6,

        victory = {
            type = "waves",
            waves = 12,
            desc = "Survive 12 waves"
        },

        modifiers = {
            spice_multiplier = 1.3,
            enemy_health_mult = 1.5,
            enemy_damage_mult = 1.3,
            radiation = true
        },

        hazards = {"radiation"},
        hazard_config = {
            radiation_damage = 1,  -- Per second to unshielded
            radiation_pulse_interval = 300  -- Intense pulse every 5 sec
        },

        -- Requires: Radiation Shielding
        required_building = "radiation_shielding",

        visuals = {
            seed = 67890,
            palette = {COL_SEA_GREEN, COL_LIME, COL_GREEN, COL_YELLOW},
            noise_scale = 0.06,
            octaves = 3,
            has_clouds = true,
            cloud_color = COL_LIME,
            cloud_speed = 0.2
        }
    },

    -- Planet 7: All hazards!
    {
        id = 7,
        name = "Salusa Secundus",
        desc = "The prison planet. All hazards active.",
        color = COL_CRIMSON,
        color_dark = COL_DARK_PURPLE,
        difficulty = 5,
        prestige_reward = 8,

        victory = {
            type = "waves",
            waves = 15,
            desc = "Survive 15 waves"
        },

        modifiers = {
            spice_multiplier = 3.0,
            enemy_health_mult = 2.0,
            enemy_damage_mult = 2.0,
            wave_speed_mult = 1.5,
            storms = true,
            wildlife = true,
            tectonics = true,
            asteroids = true
        },

        hazards = {"sandstorms", "wildlife", "earthquakes", "asteroids"},
        hazard_config = {
            sandstorm_frequency = 0.02,
            wildlife_spawn_rate = 0.015,
            quake_frequency = 0.008,
            asteroid_frequency = 0.01
        },

        visuals = {
            seed = 78901,
            palette = {COL_DARK_PURPLE, COL_CRIMSON, COL_RED, COL_MAGENTA, COL_PINK},
            noise_scale = 0.045,
            octaves = 5,
            has_clouds = true,
            cloud_color = COL_DARK_PLUM,
            cloud_speed = 1.2
        }
    },

    -- Planet 8: Speed run
    {
        id = 8,
        name = "Richese",
        desc = "Waves come fast. Build quickly!",
        color = COL_YELLOW,
        color_dark = COL_BURNT_ORANGE,
        difficulty = 4,
        prestige_reward = 6,

        victory = {
            type = "kills",
            count = 100,
            desc = "Kill 100 enemies"
        },

        modifiers = {
            spice_multiplier = 2.0,
            enemy_health_mult = 0.7,  -- Weaker enemies
            enemy_damage_mult = 1.5,
            wave_speed_mult = 3.0     -- Waves 3x faster!
        },

        hazards = {},

        visuals = {
            seed = 89012,
            palette = {COL_BURNT_ORANGE, COL_YELLOW, COL_PEACH, COL_WHITE},
            noise_scale = 0.03,
            octaves = 2,
            has_clouds = false
        }
    },

    -- Planet 9: Endurance
    {
        id = 9,
        name = "Wallach IX",
        desc = "Endless waves. How long can you last?",
        color = COL_LILAC,
        color_dark = COL_PURPLE,
        difficulty = 5,
        prestige_reward = 8,

        victory = {
            type = "waves",
            waves = 20,
            desc = "Survive 20 waves"
        },

        modifiers = {
            spice_multiplier = 1.0,
            enemy_health_mult = 1.0,
            enemy_damage_mult = 1.0,
            wave_speed_mult = 0.5  -- Slower waves, more buildup time
        },

        hazards = {"sandstorms"},
        hazard_config = {
            sandstorm_frequency = 0.01
        },

        visuals = {
            seed = 90123,
            palette = {COL_PURPLE, COL_LILAC, COL_LAVENDER, COL_LIGHT_PINK},
            noise_scale = 0.04,
            octaves = 3,
            has_clouds = true,
            cloud_color = COL_LAVENDER,
            cloud_speed = 0.4
        }
    },

    -- Planet 10: Final Boss
    {
        id = 10,
        name = "Corrino",
        desc = "The Emperor's throne. Final challenge.",
        color = COL_WHITE,
        color_dark = COL_LAVENDER,
        difficulty = 6,
        prestige_reward = 15,

        victory = {
            type = "waves",
            waves = 25,
            desc = "Conquer the Empire"
        },

        modifiers = {
            spice_multiplier = 2.5,
            enemy_health_mult = 2.5,
            enemy_damage_mult = 2.0,
            wave_speed_mult = 1.2,
            storms = true,
            radiation = true
        },

        hazards = {"sandstorms", "radiation", "boss_waves"},
        hazard_config = {
            sandstorm_frequency = 0.02,
            radiation_damage = 2,
            boss_wave_interval = 5  -- Boss every 5 waves
        },

        visuals = {
            seed = 101234,
            palette = {COL_LAVENDER, COL_WHITE, COL_LIGHT_GRAY, COL_SKY, COL_BLUE},
            noise_scale = 0.025,
            octaves = 4,
            has_clouds = true,
            cloud_color = COL_WHITE,
            cloud_speed = 0.15
        }
    }
}

-- Planet-specific building requirements
PLANET_BUILDINGS = {
    seismic_stabilizers = {
        name = "Seismic Stabilizers",
        desc = "Reduces earthquake damage by 80%",
        cost = 2000,
        build_time = 600,
        effect = function()
            planet.quake_reduction = 0.8
        end
    },

    point_defense = {
        name = "Point Defense",
        desc = "Shoots down 50% of asteroids",
        cost = 3000,
        build_time = 900,
        effect = function()
            planet.asteroid_defense = 0.5
        end
    },

    radiation_shielding = {
        name = "Radiation Shielding",
        desc = "Protects base from radiation",
        cost = 2500,
        build_time = 750,
        effect = function()
            base.radiation_immune = true
        end
    },

    storm_shelter = {
        name = "Storm Shelter",
        desc = "Harvesters can take shelter",
        cost = 1500,
        build_time = 500,
        effect = function()
            harvesters.can_shelter = true
        end
    },

    wildlife_fence = {
        name = "Perimeter Fence",
        desc = "Reduces wildlife attacks by 60%",
        cost = 1000,
        build_time = 400,
        effect = function()
            planet.wildlife_reduction = 0.6
        end
    }
}

-- Hazard update functions
function hazards_update()
    local planet_def = campaign_get_current_planet()
    if not planet_def or not planet_def.hazards then return end

    local config = planet_def.hazard_config or {}

    for _, hazard in ipairs(planet_def.hazards) do
        if hazard == "sandstorms" then
            hazards_update_sandstorms(config)
        elseif hazard == "tropical_storms" then
            hazards_update_tropical_storms(config)
        elseif hazard == "volcanoes" then
            hazards_update_volcanoes(config)
        elseif hazard == "wildlife" then
            hazards_update_wildlife(config)
        elseif hazard == "earthquakes" then
            hazards_update_earthquakes(config)
        elseif hazard == "asteroids" then
            hazards_update_asteroids(config)
        elseif hazard == "radiation" then
            hazards_update_radiation(config)
        end
    end
end

-- Individual hazard systems
planet_hazards = {
    sandstorm_active = false,
    sandstorm_timer = 0,
    quake_timer = 0,
    radiation_timer = 0,
    asteroids = {},
    wildlife = {},
    wildlife_initialized = false,  -- Reset when loading new planet
    -- Tropical storms
    tropical_storm_active = false,
    tropical_storm_timer = 0,
    lightning_strikes = {},
    rain_intensity = 0,
    -- Volcanoes
    volcano_active = false,
    volcano_timer = 0,
    lava_pools = {},
    ash_cloud_active = false,
    ash_timer = 0
}

-- Reset hazards when loading a new planet
function hazards_reset()
    planet_hazards.sandstorm_active = false
    planet_hazards.sandstorm_timer = 0
    planet_hazards.quake_timer = 0
    planet_hazards.radiation_timer = 0
    planet_hazards.asteroids = {}
    planet_hazards.wildlife = {}
    planet_hazards.wildlife_initialized = false
    -- Tropical storms
    planet_hazards.tropical_storm_active = false
    planet_hazards.tropical_storm_timer = 0
    planet_hazards.lightning_strikes = {}
    planet_hazards.rain_intensity = 0
    -- Volcanoes
    planet_hazards.volcano_active = false
    planet_hazards.volcano_timer = 0
    planet_hazards.lava_pools = {}
    planet_hazards.ash_cloud_active = false
    planet_hazards.ash_timer = 0
end

function hazards_update_sandstorms(config)
    if planet_hazards.sandstorm_active then
        planet_hazards.sandstorm_timer -= 1
        if planet_hazards.sandstorm_timer <= 0 then
            planet_hazards.sandstorm_active = false
            notifications_spawn_alert("Storm passed", COL_GREEN)
        end
    else
        -- Chance to spawn sandstorm
        if rnd(1) < (config.sandstorm_frequency or 0.02) then
            planet_hazards.sandstorm_active = true
            planet_hazards.sandstorm_timer = config.sandstorm_duration or 600
            notifications_spawn_alert("SANDSTORM!", COL_ORANGE)
        end
    end
end

-- Tropical storms with lightning strikes and flooding
function hazards_update_tropical_storms(config)
    if planet_hazards.tropical_storm_active then
        planet_hazards.tropical_storm_timer -= 1
        planet_hazards.rain_intensity = min(1, planet_hazards.rain_intensity + 0.02)

        -- Random lightning strikes during storm
        if rnd(1) < 0.03 then
            local strike_x = PLANET_CENTER_X + (rnd(1) - 0.5) * PLANET_RADIUS * 1.4
            local strike_y = HORIZON_Y + 20 + rnd(80)

            add(planet_hazards.lightning_strikes, {
                x = strike_x,
                y = strike_y,
                timer = 15,  -- Flash duration
                damage = config.storm_damage or 5
            })

            -- Deal damage to units near lightning strike
            local damage = config.storm_damage or 5
            for h in all(harvesters.list) do
                local dx = h.x - strike_x
                local dy = h.y - strike_y
                if sqrt(dx * dx + dy * dy) < 25 then
                    h.health -= damage
                    notifications_spawn_float(h.x, h.y - 15, "-" .. damage, COL_SKY)
                end
            end
            for s in all(military.soldiers) do
                local dx = s.x - strike_x
                local dy = s.y - strike_y
                if sqrt(dx * dx + dy * dy) < 25 then
                    s.health -= damage
                    notifications_spawn_float(s.x, s.y - 15, "-" .. damage, COL_SKY)
                end
            end
        end

        -- Update lightning strikes
        for i = #planet_hazards.lightning_strikes, 1, -1 do
            local strike = planet_hazards.lightning_strikes[i]
            strike.timer -= 1
            if strike.timer <= 0 then
                deli(planet_hazards.lightning_strikes, i)
            end
        end

        -- Storm ends
        if planet_hazards.tropical_storm_timer <= 0 then
            planet_hazards.tropical_storm_active = false
            planet_hazards.rain_intensity = 0
            planet_hazards.lightning_strikes = {}
            notifications_spawn_alert("Storm cleared", COL_SKY)
        end
    else
        planet_hazards.rain_intensity = max(0, planet_hazards.rain_intensity - 0.01)

        -- Chance to spawn tropical storm
        if rnd(1) < (config.storm_frequency or 0.025) then
            planet_hazards.tropical_storm_active = true
            planet_hazards.tropical_storm_timer = config.storm_duration or 480
            notifications_spawn_alert("TROPICAL STORM!", COL_TEAL)
        end
    end
end

-- Volcanic eruptions with lava pools and ash clouds
function hazards_update_volcanoes(config)
    -- Volcanic eruption event
    if planet_hazards.volcano_active then
        planet_hazards.volcano_timer -= 1

        -- Spawn lava pools during eruption
        if game.tick % 30 == 0 and #planet_hazards.lava_pools < 8 then
            local pool_x = PLANET_CENTER_X + (rnd(1) - 0.5) * PLANET_RADIUS * 1.2
            local pool_y = HORIZON_Y + 30 + rnd(70)

            if planet_is_on_surface(pool_x, pool_y) then
                add(planet_hazards.lava_pools, {
                    x = pool_x,
                    y = pool_y,
                    radius = 10 + rnd(10),
                    timer = 180 + rnd(120),  -- 3-5 seconds
                    damage = config.lava_damage or 30
                })

                particles_spawn_burst(pool_x, pool_y, {
                    count = 8,
                    color = COL_ORANGE,
                    speed_max = 2,
                    life = 30,
                    gravity = 0.1
                })
            end
        end

        -- Ash cloud slows everything
        if not planet_hazards.ash_cloud_active and planet_hazards.volcano_timer < (config.eruption_duration or 300) * 0.7 then
            planet_hazards.ash_cloud_active = true
            planet_hazards.ash_timer = 300
            notifications_spawn_alert("ASH CLOUD!", COL_DARK_GRAY)
        end

        -- Eruption ends
        if planet_hazards.volcano_timer <= 0 then
            planet_hazards.volcano_active = false
            notifications_spawn_alert("Eruption subsiding", COL_ORANGE)
        end
    else
        -- Chance to trigger eruption
        if rnd(1) < (config.eruption_frequency or 0.008) then
            planet_hazards.volcano_active = true
            planet_hazards.volcano_timer = config.eruption_duration or 300
            notifications_spawn_alert("VOLCANIC ERUPTION!", COL_RED)
            game.screen_shake = 25
        end
    end

    -- Update lava pools
    for i = #planet_hazards.lava_pools, 1, -1 do
        local pool = planet_hazards.lava_pools[i]
        pool.timer -= 1

        -- Damage units in lava
        if game.tick % 15 == 0 then
            local damage = pool.damage
            for h in all(harvesters.list) do
                local dx = h.x - pool.x
                local dy = h.y - pool.y
                if sqrt(dx * dx + dy * dy) < pool.radius then
                    h.health -= damage
                    notifications_spawn_float(h.x, h.y - 15, "-" .. damage, COL_ORANGE)
                end
            end
            for s in all(military.soldiers) do
                local dx = s.x - pool.x
                local dy = s.y - pool.y
                if sqrt(dx * dx + dy * dy) < pool.radius then
                    s.health -= damage
                    notifications_spawn_float(s.x, s.y - 15, "-" .. damage, COL_ORANGE)
                end
            end
            -- Enemies also take lava damage
            for e in all(enemies.list) do
                local dx = e.x - pool.x
                local dy = e.y - pool.y
                if sqrt(dx * dx + dy * dy) < pool.radius then
                    e.health -= damage
                end
            end
        end

        -- Pool cools down
        if pool.timer <= 0 then
            deli(planet_hazards.lava_pools, i)
        end
    end

    -- Ash cloud timer
    if planet_hazards.ash_cloud_active then
        planet_hazards.ash_timer -= 1
        if planet_hazards.ash_timer <= 0 then
            planet_hazards.ash_cloud_active = false
        end
    end
end

-- Initialize wildlife population for planet (called once when planet loads)
function hazards_init_wildlife(config)
    planet_hazards.wildlife = {}
    planet_hazards.wildlife_initialized = true

    -- Spawn initial population (limited, doesn't respawn)
    local population = config.wildlife_population or 8
    local health = config.wildlife_health or 50

    for i = 1, population do
        -- Spawn at random position on planet surface using screen coordinates
        local w = hazards_spawn_wildlife_at_random(config)
        if w then
            add(planet_hazards.wildlife, w)
        end
    end

    if #planet_hazards.wildlife > 0 then
        notifications_spawn_alert("WARNING: " .. #planet_hazards.wildlife .. " hostile creatures detected!", COL_RED)
    end
end

-- Spawn a single wildlife creature at a random valid position on planet
function hazards_spawn_wildlife_at_random(config)
    local health = config.wildlife_health or 50

    -- Try to find a valid position on the planet surface
    for attempt = 1, 10 do
        -- Random screen position within planet bounds
        local x = PLANET_CENTER_X + (rnd(1) - 0.5) * PLANET_RADIUS * 1.6
        local y = HORIZON_Y + 20 + rnd(80)  -- Stay in visible planet area

        -- Check if position is on planet surface
        if planet_is_on_surface(x, y) then
            return {
                x = x,
                y = y,
                vx = 0,  -- Velocity for smooth movement
                vy = 0,
                health = health,
                max_health = health,
                damage = config.wildlife_damage or 10,
                speed = 0.3 + rnd(0.2),  -- Pixels per frame
                state = "roaming",  -- "roaming", "chasing", "attacking"
                target = nil,
                roam_timer = flr(rnd(120)) + 60,  -- Time until direction change
                roam_dir_x = rnd(1) - 0.5,
                roam_dir_y = rnd(1) - 0.5,
                attack_cooldown = 0
            }
        end
    end
    return nil
end

function hazards_update_wildlife(config)
    -- Initialize wildlife population once per planet
    if not planet_hazards.wildlife_initialized then
        hazards_init_wildlife(config)
    end

    -- Update each wildlife creature
    for i = #planet_hazards.wildlife, 1, -1 do
        local w = planet_hazards.wildlife[i]

        -- Decrease attack cooldown
        if w.attack_cooldown > 0 then
            w.attack_cooldown -= 1
        end

        -- Find nearest target (harvester or soldier)
        local nearest_target = nil
        local nearest_dist = 150  -- Detection range in pixels

        -- Check harvesters
        for h in all(harvesters.list) do
            local dx = h.x - w.x
            local dy = h.y - w.y
            local dist = sqrt(dx * dx + dy * dy)
            if dist < nearest_dist then
                nearest_dist = dist
                nearest_target = {unit = h, type = "harvester"}
            end
        end

        -- Check soldiers (wildlife will fight back!)
        for s in all(military.soldiers) do
            local dx = s.x - w.x
            local dy = s.y - w.y
            local dist = sqrt(dx * dx + dy * dy)
            if dist < nearest_dist then
                nearest_dist = dist
                nearest_target = {unit = s, type = "soldier"}
            end
        end

        -- Behavior based on state
        if nearest_target and nearest_dist < 150 then
            -- Chase target
            w.state = "chasing"
            w.target = nearest_target

            local dx = nearest_target.unit.x - w.x
            local dy = nearest_target.unit.y - w.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist > 15 then
                -- Move toward target
                w.vx = (dx / dist) * w.speed
                w.vy = (dy / dist) * w.speed
            else
                -- In attack range
                w.state = "attacking"
                w.vx = 0
                w.vy = 0

                if w.attack_cooldown <= 0 then
                    -- Attack!
                    if nearest_target.type == "harvester" then
                        nearest_target.unit.health -= w.damage
                        notifications_spawn_float(nearest_target.unit.x, nearest_target.unit.y - 15, "-" .. w.damage, COL_RED)
                    elseif nearest_target.type == "soldier" then
                        nearest_target.unit.health -= w.damage
                        notifications_spawn_float(nearest_target.unit.x, nearest_target.unit.y - 15, "-" .. w.damage, COL_RED)
                    end
                    w.attack_cooldown = 60  -- 1 second between attacks
                end
            end
        else
            -- Roam freely
            w.state = "roaming"
            w.target = nil

            -- Change direction periodically
            w.roam_timer -= 1
            if w.roam_timer <= 0 then
                w.roam_timer = flr(rnd(180)) + 60
                w.roam_dir_x = rnd(1) - 0.5
                w.roam_dir_y = rnd(1) - 0.5
                -- Normalize
                local len = sqrt(w.roam_dir_x * w.roam_dir_x + w.roam_dir_y * w.roam_dir_y)
                if len > 0 then
                    w.roam_dir_x /= len
                    w.roam_dir_y /= len
                end
            end

            w.vx = w.roam_dir_x * w.speed * 0.5
            w.vy = w.roam_dir_y * w.speed * 0.5
        end

        -- Apply velocity
        local new_x = w.x + w.vx
        local new_y = w.y + w.vy

        -- Keep on planet surface
        if planet_is_on_surface(new_x, new_y) then
            w.x = new_x
            w.y = new_y
        else
            -- Bounce off edge - reverse direction
            w.roam_dir_x = -w.roam_dir_x
            w.roam_dir_y = -w.roam_dir_y
            w.vx = -w.vx
            w.vy = -w.vy
        end

        -- Remove if killed
        if w.health <= 0 then
            deli(planet_hazards.wildlife, i)
            particles_spawn_explosion(w.x, w.y, {
                count = 10,
                colors = {COL_PURPLE, COL_RED, COL_DARK_PURPLE},
                size = 20,
                life = 25
            })
            resources.credits += 15
            notifications_spawn_float(w.x, w.y - 20, "+$15", COL_GREEN)
        end
    end
end

function hazards_update_earthquakes(config)
    if rnd(1) < (config.quake_frequency or 0.005) then
        -- Earthquake!
        local damage = config.quake_damage or 20
        local reduction = planet.quake_reduction or 0

        damage = flr(damage * (1 - reduction))

        if damage > 0 then
            -- Damage base
            base_take_damage(damage)
            notifications_spawn_alert("EARTHQUAKE! -" .. damage, COL_ORANGE)

            -- Stun harvesters
            local stun_time = config.quake_harvester_stun or 120
            for h in all(harvesters.list) do
                h.stunned = stun_time
            end

            -- Screen shake effect
            game.screen_shake = 20
        end
    end
end

function hazards_update_asteroids(config)
    -- Spawn warning asteroids
    if rnd(1) < (config.asteroid_frequency or 0.01) then
        -- Point defense intercepts some
        if planet.asteroid_defense and rnd(1) < planet.asteroid_defense then
            notifications_spawn_float(rnd(SW), 20, "INTERCEPTED", COL_GREEN)
            return
        end

        local a = {
            target_angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN),
            warning_timer = config.asteroid_warning or 90,
            damage = config.asteroid_damage or 50
        }
        a.target_x, a.target_y = planet_angle_to_screen(a.target_angle, 20)
        a.x = a.target_x + rnd(40) - 20
        a.y = -20
        add(planet_hazards.asteroids, a)

        notifications_spawn_alert("INCOMING ASTEROID!", COL_RED)
    end

    -- Update asteroids
    for i = #planet_hazards.asteroids, 1, -1 do
        local a = planet_hazards.asteroids[i]

        if a.warning_timer > 0 then
            a.warning_timer -= 1
        else
            -- Fall!
            local dx = a.target_x - a.x
            local dy = a.target_y - a.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist > 5 then
                a.x += (dx / dist) * 4
                a.y += (dy / dist) * 4
            else
                -- Impact!
                hazards_asteroid_impact(a)
                deli(planet_hazards.asteroids, i)
            end
        end
    end
end

function hazards_asteroid_impact(a)
    -- Damage anything nearby
    combat_deal_damage_at(a.target_x, a.target_y, 40, a.damage, {type = "asteroid"})

    -- Big explosion
    particles_spawn_explosion(a.target_x, a.target_y, {
        count = 25,
        colors = {COL_WHITE, COL_ORANGE, COL_RED, COL_BROWN},
        size = 40,
        life = 50
    })

    notifications_spawn_float(a.target_x, a.target_y - 30, "IMPACT!", COL_RED)
    game.screen_shake = 30
end

function hazards_update_radiation(config)
    -- Continuous radiation damage to unshielded units
    if game.tick % 60 == 0 then  -- Every second
        local damage = config.radiation_damage or 1

        -- Damage harvesters (unless shielded)
        for h in all(harvesters.list) do
            if not h.radiation_shield then
                h.health -= damage
            end
        end

        -- Damage soldiers
        for s in all(military.soldiers) do
            if not s.radiation_shield then
                s.health -= damage
            end
        end
    end

    -- Intense radiation pulses
    planet_hazards.radiation_timer -= 1
    if planet_hazards.radiation_timer <= 0 then
        planet_hazards.radiation_timer = config.radiation_pulse_interval or 300

        -- Pulse deals 10x damage
        local pulse_damage = (config.radiation_damage or 1) * 10

        for h in all(harvesters.list) do
            if not h.radiation_shield then
                h.health -= pulse_damage
                notifications_spawn_float(h.x, h.y - 15, "-" .. pulse_damage, COL_LIME)
            end
        end

        notifications_spawn_alert("RADIATION PULSE!", COL_LIME)
    end
end

-- Draw hazards
function hazards_draw()
    -- Sandstorm overlay
    if planet_hazards.sandstorm_active then
        -- Draw sand particles
        for i = 1, 50 do
            local x = (game.tick * 3 + i * 37) % SW
            local y = (game.tick * 0.5 + i * 17) % (SH - 50) + 20
            pset(x, y, COL_TAN)
        end
    end

    -- Tropical storm effects - thick storm clouds on planet surface, NO RAIN
    if planet_hazards.tropical_storm_active or planet_hazards.rain_intensity > 0 then
        -- Thick dark storm clouds on planet surface (instead of rain)
        local cloud_intensity = planet_hazards.rain_intensity
        local cloud_count = flr(60 * cloud_intensity)

        for i = 1, cloud_count do
            -- Swirling cloud pattern on planet surface
            local base_x = PLANET_CENTER_X + sin(game.tick * 0.01 + i * 0.3) * PLANET_RADIUS * 0.6
            local base_y = HORIZON_Y + 20 + (i * 17) % 80

            if planet_is_on_surface(base_x, base_y) then
                -- Draw cloud puff (dark gray clusters)
                local cloud_col = (i + flr(game.tick * 0.1)) % 3 == 0 and COL_DARK_GRAY or COL_DARK_BLUE
                circfill(base_x, base_y, 3 + (i % 3), cloud_col)
                -- Secondary puffs for thickness
                circfill(base_x + 4, base_y - 2, 2, cloud_col)
                circfill(base_x - 3, base_y + 1, 2, cloud_col)
            end
        end

        -- Storm swirl effect during active storm
        if planet_hazards.tropical_storm_active then
            -- Dense cloud cover with movement
            for i = 1, 40 do
                local angle = game.tick * 0.005 + i * 0.15
                local dist = 30 + (i * 7) % 100
                local x = PLANET_CENTER_X + cos(angle) * dist
                local y = HORIZON_Y + 40 + sin(angle) * dist * 0.4

                if planet_is_on_surface(x, y) then
                    local col = i % 2 == 0 and COL_DARK_GRAY or COL_DARK_PLUM
                    circfill(x, y, 2 + (i % 2), col)
                end
            end
        end
    end

    -- Lightning strikes - short bolts just above planet surface
    for strike in all(planet_hazards.lightning_strikes) do
        if strike.timer > 10 then
            -- Bright flash
            local x, y = strike.x, strike.y
            -- Very short bolt from just above strike point
            local bolt_start_y = max(HORIZON_Y + 10, y - 25)
            local bolt_x = x + (rnd(1) - 0.5) * 6
            local bolt_y = bolt_start_y
            for seg = 1, 2 do  -- Just 2 segments for short bolt
                local next_y = bolt_y + (y - bolt_start_y) / 2
                local next_x = bolt_x + (rnd(1) - 0.5) * 5
                if seg == 2 then next_x = x end
                line(bolt_x, bolt_y, next_x, next_y, COL_WHITE)
                line(bolt_x + 1, bolt_y, next_x + 1, next_y, COL_SKY)
                bolt_x = next_x
                bolt_y = next_y
            end
            -- Impact glow
            circfill(x, y, 5, COL_WHITE)
            circ(x, y, 8, COL_SKY)
        elseif strike.timer > 0 then
            -- Fading glow
            circfill(strike.x, strike.y, 3, COL_SKY)
        end
    end

    -- Volcanic effects
    if planet_hazards.volcano_active then
        -- Ember particles rising from edges
        for i = 1, 15 do
            local x = PLANET_CENTER_X + sin(game.tick * 0.01 + i * 0.5) * PLANET_RADIUS * 0.8
            local y = HORIZON_Y + 80 - (game.tick * 0.5 + i * 20) % 60
            local col = (i + game.tick) % 3 == 0 and COL_YELLOW or COL_ORANGE
            pset(x, y, col)
        end
    end

    -- Lava pools
    for pool in all(planet_hazards.lava_pools) do
        local x, y = pool.x, pool.y
        local r = pool.radius
        local pulse = sin(game.tick * 0.1) * 2

        -- Outer glow (dark red)
        circfill(x, y, r + 3, COL_CRIMSON)
        -- Main lava pool (orange/yellow)
        circfill(x, y, r + pulse, COL_ORANGE)
        -- Hot center
        circfill(x, y, r * 0.5 + pulse * 0.5, COL_YELLOW)
        -- Surface bubbles
        if game.tick % 20 < 10 then
            local bx = x + sin(game.tick * 0.2) * r * 0.3
            local by = y + cos(game.tick * 0.15) * r * 0.3
            circfill(bx, by, 2, COL_WHITE)
        end
    end

    -- Ash cloud overlay
    if planet_hazards.ash_cloud_active then
        -- Gray ash particles drifting
        for i = 1, 30 do
            local x = (game.tick * 0.5 + i * 41) % SW
            local y = (game.tick * 0.2 + i * 23) % (SH - 50) + 20
            local col = i % 2 == 0 and COL_DARK_GRAY or COL_GRAY
            pset(x, y, col)
        end
    end

    -- Wildlife - draw as spider-like creatures
    for w in all(planet_hazards.wildlife) do
        local x, y = w.x, w.y

        -- Animation based on movement
        local anim = sin(game.tick * 0.15) * 2
        if w.state == "chasing" or w.state == "attacking" then
            anim = sin(game.tick * 0.25) * 3  -- Faster animation when aggressive
        end

        -- Body (oval shape) - red tint when attacking
        local body_col = w.state == "attacking" and COL_DARK_PLUM or COL_DARK_PURPLE
        circfill(x, y, 5, body_col)
        circfill(x, y - 2, 3, body_col)

        -- Legs (4 on each side, animated)
        local leg_col = w.state == "attacking" and COL_MAGENTA or COL_PURPLE
        for i = -1, 1, 2 do  -- Left and right sides
            local leg_x = x + i * 4
            -- Front legs
            line(x + i * 3, y - 1, leg_x + i * 3, y - 4 + anim, leg_col)
            line(leg_x + i * 3, y - 4 + anim, leg_x + i * 5, y - 2, leg_col)
            -- Back legs
            line(x + i * 3, y + 2, leg_x + i * 3, y + 5 - anim, leg_col)
            line(leg_x + i * 3, y + 5 - anim, leg_x + i * 5, y + 3, leg_col)
        end

        -- Eyes (menacing red, brighter when attacking)
        local eye_col = w.state == "attacking" and COL_YELLOW or COL_RED
        pset(x - 2, y - 3, eye_col)
        pset(x + 2, y - 3, eye_col)

        -- Mandibles
        line(x - 1, y - 5, x - 3, y - 7, COL_RUST)
        line(x + 1, y - 5, x + 3, y - 7, COL_RUST)

        -- Always show health bar
        if w.max_health then
            local fill = w.health / (w.max_health or 50)
            local bar_w = 12
            rectfill(x - bar_w / 2, y - 12, x + bar_w / 2, y - 10, COL_BLACK)
            local col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
            rectfill(x - bar_w / 2, y - 12, x - bar_w / 2 + bar_w * fill, y - 10, col)
        end
    end

    -- Asteroid warnings
    for a in all(planet_hazards.asteroids) do
        if a.warning_timer > 0 then
            -- Targeting reticle
            local flash = a.warning_timer % 20 < 10
            if flash then
                circ(a.target_x, a.target_y, 15, COL_RED)
                line(a.target_x - 20, a.target_y, a.target_x + 20, a.target_y, COL_RED)
                line(a.target_x, a.target_y - 20, a.target_x, a.target_y + 20, COL_RED)
            end
        else
            -- Falling asteroid
            circfill(a.x, a.y, 6, COL_DARK_GRAY)
            circfill(a.x - 2, a.y - 2, 2, COL_LIGHT_GRAY)
            -- Trail
            line(a.x, a.y, a.x - 3, a.y - 10, COL_ORANGE)
        end
    end
end

-- Get harvest multiplier (reduced during hazards)
function hazards_get_harvest_mult()
    local mult = 1.0

    if planet_hazards.sandstorm_active then
        mult *= 0.3
    end

    if planet_hazards.tropical_storm_active then
        mult *= 0.5  -- Hard to harvest in rain
    end

    if planet_hazards.ash_cloud_active then
        mult *= 0.6  -- Ash reduces visibility
    end

    return mult
end

-- Get movement multiplier (reduced during hazards)
function hazards_get_movement_mult()
    local mult = 1.0

    if planet_hazards.sandstorm_active then
        mult *= 0.5
    end

    if planet_hazards.tropical_storm_active then
        mult *= 0.7  -- Slippery terrain
    end

    if planet_hazards.ash_cloud_active then
        -- Use config ash_slowdown if available
        local planet_def = campaign_get_current_planet()
        local slowdown = 0.6
        if planet_def and planet_def.hazard_config and planet_def.hazard_config.ash_slowdown then
            slowdown = planet_def.hazard_config.ash_slowdown
        end
        mult *= slowdown
    end

    return mult
end
