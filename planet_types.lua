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
        prestige_reward = 1,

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

    -- Planet 2: Harsh desert
    {
        id = 2,
        name = "Caladan Minor",
        desc = "Frequent sandstorms reduce visibility.",
        color = COL_TAN,
        color_dark = COL_RUST,
        difficulty = 2,
        prestige_reward = 2,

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

        hazards = {"sandstorms"},
        hazard_config = {
            sandstorm_frequency = 0.03,  -- 3% chance per check
            sandstorm_duration = 600     -- 10 seconds
        },

        visuals = {
            seed = 23456,
            palette = {COL_RUST, COL_TAN, COL_PEACH, COL_LIGHT_GRAY},
            noise_scale = 0.04,
            octaves = 4,
            has_clouds = true,
            cloud_color = COL_TAN,
            cloud_speed = 0.8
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
        prestige_reward = 2,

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
            wildlife_spawn_rate = 0.02,
            wildlife_damage = 10,
            wildlife_health = 50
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

    -- Planet 4: Tectonic instability
    {
        id = 4,
        name = "Kaitain",
        desc = "Earthquakes damage structures.",
        color = COL_RUST,
        color_dark = COL_DARK_PLUM,
        difficulty = 3,
        prestige_reward = 3,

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

        hazards = {"earthquakes"},
        hazard_config = {
            quake_frequency = 0.01,
            quake_damage = 20,
            quake_harvester_stun = 120  -- 2 seconds stun
        },

        -- Requires building: Seismic Stabilizers
        required_building = "seismic_stabilizers",

        visuals = {
            seed = 45678,
            palette = {COL_DARK_PLUM, COL_RUST, COL_BROWN, COL_CRIMSON},
            noise_scale = 0.05,
            octaves = 4,
            has_clouds = false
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
        prestige_reward = 3,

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
        prestige_reward = 4,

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
        prestige_reward = 6,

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
        prestige_reward = 4,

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
        prestige_reward = 5,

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
        prestige_reward = 10,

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
    wildlife = {}
}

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

function hazards_update_wildlife(config)
    -- Spawn wildlife that attacks harvesters
    if rnd(1) < (config.wildlife_spawn_rate or 0.01) then
        -- Reduce spawn if fence built
        if planet.wildlife_reduction and rnd(1) < planet.wildlife_reduction then
            return
        end

        local w = {
            angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN),
            health = config.wildlife_health or 50,
            damage = config.wildlife_damage or 10,
            speed = 0.001,
            target = nil
        }
        w.x, w.y = planet_angle_to_screen(w.angle, 15)
        add(planet_hazards.wildlife, w)
    end

    -- Update wildlife
    for i = #planet_hazards.wildlife, 1, -1 do
        local w = planet_hazards.wildlife[i]

        -- Find nearest harvester
        local nearest_h = nil
        local nearest_dist = 999

        for h in all(harvesters.list) do
            local dist = abs(h.angle - w.angle)
            if dist < nearest_dist then
                nearest_dist = dist
                nearest_h = h
            end
        end

        if nearest_h and nearest_dist < 0.3 then
            -- Move toward harvester
            if nearest_h.angle > w.angle then
                w.angle += w.speed
            else
                w.angle -= w.speed
            end

            -- Attack if close
            if nearest_dist < 0.05 then
                if game.tick % 60 == 0 then
                    nearest_h.health -= w.damage
                    notifications_spawn_float(nearest_h.x, nearest_h.y - 15, "-" .. w.damage, COL_RED)
                end
            end
        end

        w.x, w.y = planet_angle_to_screen(w.angle, 15)

        -- Remove if killed
        if w.health <= 0 then
            deli(planet_hazards.wildlife, i)
            particles_spawn_explosion(w.x, w.y, {count = 5, colors = {COL_RED}, size = 10, life = 15})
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

    -- Wildlife
    for w in all(planet_hazards.wildlife) do
        -- Simple creature shape
        circfill(w.x, w.y, 4, COL_RUST)
        circfill(w.x - 3, w.y - 2, 2, COL_RUST)
        pset(w.x - 4, w.y - 3, COL_RED)  -- Eye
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

-- Get harvest multiplier (reduced during sandstorm)
function hazards_get_harvest_mult()
    if planet_hazards.sandstorm_active then
        return 0.3
    end
    return 1.0
end

-- Get movement multiplier (reduced during sandstorm)
function hazards_get_movement_mult()
    if planet_hazards.sandstorm_active then
        return 0.5
    end
    return 1.0
end
