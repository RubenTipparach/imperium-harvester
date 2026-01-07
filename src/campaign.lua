-- Campaign System
-- Multi-planet conquest with persistent progression

campaign = {
    -- Current state
    current_planet = 1,
    planets_conquered = {},

    -- Persistent resources (survive between planets)
    prestige_points = 0,       -- Earned by conquering planets
    total_spice_lifetime = 0,  -- Track total ever mined
    persistent_credits = 0,    -- Credits that carry between planets (for shop)

    -- Persistent research (continues on starmap)
    research = {
        researching = nil,      -- Current tech ID
        progress = 0,           -- Progress toward completion
        queue = {},             -- Research queue
        packs = 0,              -- Research packs (boost speed)
        unlocked = {},          -- Permanently unlocked techs
    },

    -- Passive income from conquered planets (accumulated on starmap)
    passive = {
        spice = 0,              -- Accumulated spice
        credits = 0,            -- Accumulated credits
        research_points = 0,    -- Accumulated research points
        last_update = 0,        -- Tick of last passive update
    },

    -- Persistent upgrades (bought with prestige points)
    upgrades = {
        -- Research retention
        retain_harvesting = 0,   -- 0-3: how many harvesting techs kept
        retain_military = 0,     -- 0-3: how many military techs kept
        retain_economy = 0,      -- 0-3: how many economy techs kept
        retain_orbital = 0,      -- 0-3: how many orbital techs kept

        -- Unit caps
        max_harvesters_bonus = 0,   -- +1 per level
        max_soldiers_bonus = 0,     -- +2 per level
        max_fighters_bonus = 0,     -- +1 per level
        max_bombers_bonus = 0,      -- +1 per level
        max_satellites_bonus = 0,   -- +1 per level
        max_anti_air_bonus = 0,     -- +1 per level

        -- Starting bonuses
        starting_credits = 0,       -- +500 per level
        starting_spice = 0,         -- +200 per level
        click_power_bonus = 0,      -- +25% per level

        -- Special unlocks
        carryall_start = false,     -- Start with carryall
        shield_start = false,       -- Start with base shields
        radar_start = false         -- Start with early warning
    },

    -- Campaign shop items (bought with persistent credits)
    shop_items = {
        starter_nukes = 3,          -- Start with 3 nukes
        starter_harvesters = 0,     -- Extra harvesters at start
        starter_soldiers = 0,       -- Soldiers at start
        starter_fighters = 0,       -- Fighters at start
        starter_anti_air = 0,       -- Anti-air at start
        base_armor_bonus = 0,       -- +50 base HP per level
    },

    -- Unlocked techs tracking (for UI tabs)
    unlocked_techs = {},

    -- Campaign state
    state = "map",  -- "map", "playing", "victory", "defeat"
    victory_condition = nil,
    defeat_timer = 0
}

-- Prestige upgrade definitions
PRESTIGE_UPGRADES = {
    -- Research retention (expensive but powerful)
    retain_harvesting = {
        name = "Harvesting Archives",
        desc = "Keep harvesting research",
        max_level = 3,
        costs = {5, 15, 30},
        effect_desc = {"Keep 1 tech", "Keep 2 techs", "Keep all"}
    },
    retain_military = {
        name = "Military Doctrine",
        desc = "Keep military research",
        max_level = 3,
        costs = {5, 15, 30},
        effect_desc = {"Keep 1 tech", "Keep 2 techs", "Keep all"}
    },
    retain_economy = {
        name = "Economic Treaties",
        desc = "Keep economy research",
        max_level = 3,
        costs = {8, 20, 40},
        effect_desc = {"Keep 1 tech", "Keep 2 techs", "Keep all"}
    },
    retain_orbital = {
        name = "Orbital Database",
        desc = "Keep orbital research",
        max_level = 3,
        costs = {10, 25, 50},
        effect_desc = {"Keep 1 tech", "Keep 2 techs", "Keep all"}
    },

    -- Unit caps (moderate cost)
    max_harvesters_bonus = {
        name = "Harvester Fleet",
        desc = "+1 max harvester",
        max_level = 5,
        costs = {3, 6, 12, 24, 48},
        effect_desc = {"+1", "+2", "+3", "+4", "+5"}
    },
    max_soldiers_bonus = {
        name = "Garrison Expansion",
        desc = "+2 max soldiers",
        max_level = 5,
        costs = {2, 4, 8, 16, 32},
        effect_desc = {"+2", "+4", "+6", "+8", "+10"}
    },
    max_fighters_bonus = {
        name = "Fighter Wings",
        desc = "+1 max fighter",
        max_level = 5,
        costs = {4, 8, 16, 32, 64},
        effect_desc = {"+1", "+2", "+3", "+4", "+5"}
    },
    max_bombers_bonus = {
        name = "Bomber Squadron",
        desc = "+1 max bomber",
        max_level = 3,
        costs = {6, 18, 54},
        effect_desc = {"+1", "+2", "+3"}
    },
    max_satellites_bonus = {
        name = "Orbital Network",
        desc = "+1 max satellite",
        max_level = 3,
        costs = {5, 15, 45},
        effect_desc = {"+1", "+2", "+3"}
    },
    max_anti_air_bonus = {
        name = "AA Battery Network",
        desc = "+1 max anti-air",
        max_level = 3,
        costs = {4, 12, 36},
        effect_desc = {"+1", "+2", "+3"}
    },

    -- Starting bonuses (cheap)
    starting_credits = {
        name = "War Chest",
        desc = "+500 starting credits",
        max_level = 5,
        costs = {1, 2, 4, 8, 16},
        effect_desc = {"+500", "+1000", "+1500", "+2000", "+2500"}
    },
    starting_spice = {
        name = "Spice Reserves",
        desc = "+200 starting spice",
        max_level = 5,
        costs = {1, 2, 4, 8, 16},
        effect_desc = {"+200", "+400", "+600", "+800", "+1000"}
    },
    click_power_bonus = {
        name = "Mining Expertise",
        desc = "+25% click power",
        max_level = 4,
        costs = {2, 4, 8, 16},
        effect_desc = {"+25%", "+50%", "+75%", "+100%"}
    },

    -- Special unlocks (one-time)
    carryall_start = {
        name = "Emergency Carryall",
        desc = "Start with carryall",
        max_level = 1,
        costs = {10},
        effect_desc = {"Unlocked"}
    },
    shield_start = {
        name = "Prefab Shields",
        desc = "Start with base shields",
        max_level = 1,
        costs = {8},
        effect_desc = {"Unlocked"}
    },
    radar_start = {
        name = "Early Warning",
        desc = "Longer wave warnings",
        max_level = 1,
        costs = {5},
        effect_desc = {"Unlocked"}
    }
}

-- Campaign Shop Items (bought with persistent credits)
-- These provide one-time bonuses for the NEXT planet mission
CAMPAIGN_SHOP = {
    -- Nukes (consumable)
    buy_nukes = {
        name = "Nuclear Warheads",
        desc = "+3 nukes for next mission",
        cost = 5000,
        repeatable = true,
        effect = function()
            campaign.shop_items.starter_nukes += 3
        end
    },

    -- Starter vehicles
    starter_harvester = {
        name = "Pre-deployed Harvester",
        desc = "+1 harvester at mission start",
        cost = 2000,
        repeatable = true,
        max = 3,
        current_key = "starter_harvesters",
        effect = function()
            campaign.shop_items.starter_harvesters += 1
        end
    },
    starter_soldier = {
        name = "Garrison Soldiers",
        desc = "+2 soldiers at mission start",
        cost = 1500,
        repeatable = true,
        max = 5,
        current_key = "starter_soldiers",
        effect = function()
            campaign.shop_items.starter_soldiers += 2
        end
    },
    starter_fighter = {
        name = "Fighter Escort",
        desc = "+1 fighter at mission start",
        cost = 4000,
        repeatable = true,
        max = 3,
        current_key = "starter_fighters",
        effect = function()
            campaign.shop_items.starter_fighters += 1
        end
    },
    starter_anti_air = {
        name = "AA Battery",
        desc = "+1 anti-air at mission start",
        cost = 3000,
        repeatable = true,
        max = 2,
        current_key = "starter_anti_air",
        effect = function()
            campaign.shop_items.starter_anti_air += 1
        end
    },

    -- Base upgrades
    base_armor = {
        name = "Reinforced Base",
        desc = "+100 base HP permanently",
        cost = 8000,
        repeatable = true,
        max = 5,
        current_key = "base_armor_bonus",
        effect = function()
            campaign.shop_items.base_armor_bonus += 1
        end
    },

    -- Reset nukes (useful if you ran out)
    reset_nukes = {
        name = "Emergency Nuke Supply",
        desc = "Reset nukes to 3",
        cost = 2000,
        repeatable = true,
        effect = function()
            campaign.shop_items.starter_nukes = 3
        end,
        condition = function()
            return campaign.shop_items.starter_nukes < 3
        end
    }
}

function campaign_init()
    campaign.current_planet = 1
    campaign.planets_conquered = {}
    campaign.prestige_points = 0
    campaign.total_spice_lifetime = 0
    campaign.state = "map"

    -- Load saved campaign data if exists
    campaign_load()
end

function campaign_start_planet(planet_id)
    campaign.current_planet = planet_id
    campaign.state = "playing"

    local planet_def = PLANET_TYPES[planet_id]
    if not planet_def then
        planet_def = PLANET_TYPES[1]  -- Fallback to first planet
    end

    -- Set victory condition
    campaign.victory_condition = planet_def.victory
    campaign.defeat_timer = 0

    -- Initialize all game systems for new planet
    init_planet()

    -- Apply planet-specific modifiers AFTER init
    campaign_apply_planet_modifiers(planet_def)

    -- Apply persistent upgrades
    campaign_apply_persistent_upgrades()

    -- Apply retained research
    campaign_apply_retained_research()

    -- Apply persistent research (from starmap progression)
    campaign_apply_persistent_research()

    -- Sync current starmap research to in-game techtree
    campaign_sync_research_to_game()

    -- Switch game state to playing
    game.state = "playing"

    notifications_spawn_alert("Conquering: " .. planet_def.name, COL_ORANGE)
end

function campaign_apply_planet_modifiers(planet_def)
    -- Apply planet-specific modifiers
    if planet_def.modifiers then
        local m = planet_def.modifiers

        -- Resource modifiers
        if m.spice_multiplier then
            resources.planet_spice_mult = m.spice_multiplier
        end
        if m.credit_multiplier then
            economy.planet_credit_mult = m.credit_multiplier or 1.0
        end

        -- Enemy modifiers
        if m.enemy_health_mult then
            enemies.planet_health_mult = m.enemy_health_mult
        end
        if m.enemy_damage_mult then
            enemies.planet_damage_mult = m.enemy_damage_mult
        end
        if m.wave_speed_mult then
            enemies.planet_wave_mult = m.wave_speed_mult
        end

        -- Hazard flags
        planet.has_wildlife = m.wildlife or false
        planet.has_tectonics = m.tectonics or false
        planet.has_asteroids = m.asteroids or false
        planet.has_storms = m.storms or false
        planet.has_radiation = m.radiation or false
    end
end

function campaign_apply_persistent_upgrades()
    local u = campaign.upgrades
    local s = campaign.shop_items

    -- Unit cap bonuses (from prestige upgrades)
    base.max_harvesters += u.max_harvesters_bonus
    military.max_soldiers = (military.max_soldiers or 10) + u.max_soldiers_bonus * 2
    military.max_fighters = (military.max_fighters or 5) + u.max_fighters_bonus
    military.max_bombers = (military.max_bombers or 3) + u.max_bombers_bonus
    military.max_satellites = (military.max_satellites or 3) + u.max_satellites_bonus
    military.max_anti_air = (military.max_anti_air or 3) + (u.max_anti_air_bonus or 0)

    -- Starting resources
    resources.credits += u.starting_credits * 500
    resources.spice += u.starting_spice * 200

    -- Click power bonus
    resources.click_multiplier *= (1 + u.click_power_bonus * 0.25)

    -- Special unlocks
    if u.carryall_start then
        ships.carryall_unlocked = true
        ships_add_carryall()
    end
    if u.shield_start then
        base.shield_max = 100
        base.shields = 100
    end
    if u.radar_start then
        WAVE_WARNING_TIME = 360  -- 6 seconds instead of 3
    end

    -- ======================================
    -- CAMPAIGN SHOP STARTER ITEMS
    -- ======================================

    -- Apply nukes from shop
    military.nukes = s.starter_nukes or 0

    -- Apply base armor bonus
    if s.base_armor_bonus and s.base_armor_bonus > 0 then
        base.max_health += s.base_armor_bonus * 100
        base.health = base.max_health
    end

    -- Spawn starter harvesters (delayed slightly to let systems initialize)
    if s.starter_harvesters and s.starter_harvesters > 0 then
        for i = 1, s.starter_harvesters do
            harvesters_add_free()
        end
    end

    -- Spawn starter soldiers (need soldiers unlocked first)
    if s.starter_soldiers and s.starter_soldiers > 0 then
        military.soldiers_unlocked = true
        for i = 1, s.starter_soldiers do
            military_add_soldier_free()
        end
    end

    -- Spawn starter fighters (need fighters unlocked first)
    if s.starter_fighters and s.starter_fighters > 0 then
        military.fighters_unlocked = true
        for i = 1, s.starter_fighters do
            military_add_fighter_free()
        end
    end

    -- Spawn starter anti-air (need anti-air unlocked first)
    if s.starter_anti_air and s.starter_anti_air > 0 then
        military.anti_air_unlocked = true
        for i = 1, s.starter_anti_air do
            military_add_anti_air_free()
        end
    end
end

function campaign_apply_retained_research()
    -- Get lists of techs by category
    local tech_by_category = {
        harvesting = {},
        military = {},
        economy = {},
        orbital = {}
    }

    for id, tech in pairs(TECHS) do
        local cat = tech.category
        if cat == "harvesting" then
            add(tech_by_category.harvesting, id)
        elseif cat == "military" or cat == "defense" then
            add(tech_by_category.military, id)
        elseif cat == "economy" or cat == "refining" then
            add(tech_by_category.economy, id)
        elseif cat == "orbital" then
            add(tech_by_category.orbital, id)
        end
    end

    -- Apply retained research based on upgrade levels
    local retain_map = {
        {category = "harvesting", level = campaign.upgrades.retain_harvesting},
        {category = "military", level = campaign.upgrades.retain_military},
        {category = "economy", level = campaign.upgrades.retain_economy},
        {category = "orbital", level = campaign.upgrades.retain_orbital}
    }

    for _, r in ipairs(retain_map) do
        if r.level > 0 then
            local techs = tech_by_category[r.category]
            local count = r.level == 3 and #techs or r.level

            -- Sort by cost (cheapest first) and unlock that many
            -- Simple approach: just unlock first N techs with no requirements
            local unlocked = 0
            for _, tech_id in ipairs(techs) do
                local tech = TECHS[tech_id]
                if #tech.requires == 0 and unlocked < count then
                    techtree.unlocked[tech_id] = true
                    if tech.effect then tech.effect() end
                    unlocked += 1
                end
            end
        end
    end
end

-- Apply persistent research unlocked on starmap
function campaign_apply_persistent_research()
    local research = campaign.research
    if not research or not research.unlocked then return end

    -- Apply all persistently unlocked techs
    for tech_id, unlocked in pairs(research.unlocked) do
        if unlocked and TECHS[tech_id] then
            if not techtree.unlocked[tech_id] then
                techtree.unlocked[tech_id] = true
                local tech = TECHS[tech_id]
                if tech.effect then
                    tech.effect()
                end
            end
        end
    end
end

-- Sync starmap research state to in-game techtree
function campaign_sync_research_to_game()
    local research = campaign.research

    -- If researching something on starmap, continue it in-game
    if research.researching then
        techtree.researching = research.researching
        techtree.research_progress = research.progress
    end

    -- Copy queue
    techtree.queue = {}
    for _, tech_id in ipairs(research.queue) do
        add(techtree.queue, tech_id)
    end
end

-- Sync in-game research back to starmap (called on victory/exit)
function campaign_sync_research_from_game()
    local research = campaign.research

    -- Copy current research state
    research.researching = techtree.researching
    research.progress = techtree.research_progress

    -- Copy queue
    research.queue = {}
    for _, tech_id in ipairs(techtree.queue) do
        add(research.queue, tech_id)
    end

    -- Copy all unlocked techs to persistent unlocks
    for tech_id, unlocked in pairs(techtree.unlocked) do
        if unlocked then
            research.unlocked[tech_id] = true
        end
    end

    campaign_save()
end

function campaign_update()
    if campaign.state ~= "playing" then return end

    -- Check victory condition
    if campaign_check_victory() then
        campaign_planet_victory()
    end

    -- Check defeat (base destroyed)
    -- Guard against base not being initialized
    if base and base.health and base.health <= 0 then
        campaign.defeat_timer += 1
        if campaign.defeat_timer > 180 then  -- 3 second delay
            campaign_planet_defeat()
        end
    end
end

function campaign_check_victory()
    local v = campaign.victory_condition
    if not v then return false end

    if v.type == "waves" then
        return enemies.wave > v.waves and enemies.wave_state == "cleared"
    elseif v.type == "spice" then
        return resources.total_spice_mined >= v.amount
    elseif v.type == "time" then
        return game.tick >= v.ticks
    elseif v.type == "kills" then
        return enemies.total_kills >= v.count
    end

    return false
end

function campaign_planet_victory()
    campaign.state = "victory"
    game.state = "victory"  -- Set game state too

    -- Mark planet as conquered
    campaign.planets_conquered[campaign.current_planet] = true

    -- Award prestige points
    local planet_def = PLANET_TYPES[campaign.current_planet]
    local points = planet_def.prestige_reward or 1
    campaign.prestige_points += points

    -- Award persistent credits based on planet difficulty and performance
    local credit_bonus = (planet_def.difficulty or 1) * 1000
    -- Bonus for remaining base health
    if base and base.health and base.max_health then
        local health_bonus = flr((base.health / base.max_health) * 500)
        credit_bonus += health_bonus
    end
    -- Bonus for spice mined
    if resources and resources.total_spice_mined then
        credit_bonus += flr(resources.total_spice_mined * 0.1)
    end
    campaign.persistent_credits += credit_bonus

    notifications_spawn_alert("PLANET CONQUERED!", COL_GREEN)
    notifications_spawn_alert("+" .. points .. " Prestige Points", COL_YELLOW)
    notifications_spawn_alert("+$" .. format_number(credit_bonus) .. " Credits", COL_GREEN)

    -- Sync research back to starmap
    campaign_sync_research_from_game()

    -- Save progress (already called by sync function, but ensure it's saved)
    campaign_save()
end

function campaign_planet_defeat()
    campaign.state = "defeat"
    game.state = "defeat"  -- Set game state too
    notifications_spawn_alert("DEFEAT!", COL_RED)
    -- Don't lose prestige points, just have to retry

    -- Still sync research (preserve progress even on defeat)
    campaign_sync_research_from_game()
end

-- Campaign Shop - Buy items with persistent credits
function campaign_shop_buy(item_id)
    local item = CAMPAIGN_SHOP[item_id]
    if not item then return false end

    -- Check condition (some items have conditions)
    if item.condition and not item.condition() then
        notifications_spawn_alert("Not available!", COL_RED)
        return false
    end

    -- Check max limit
    if item.max and item.current_key then
        local current = campaign.shop_items[item.current_key] or 0
        if current >= item.max then
            notifications_spawn_alert("Already at max!", COL_YELLOW)
            return false
        end
    end

    -- Check cost
    if campaign.persistent_credits < item.cost then
        notifications_spawn_alert("Need $" .. item.cost .. " credits", COL_RED)
        return false
    end

    -- Purchase!
    campaign.persistent_credits -= item.cost

    -- Apply effect
    if item.effect then
        item.effect()
    end

    notifications_spawn_alert(item.name .. " purchased!", COL_GREEN)
    campaign_save()
    return true
end

-- Add persistent credits (called when harvesting/selling on planets)
function campaign_add_persistent_credits(amount)
    campaign.persistent_credits += amount
end

function campaign_buy_upgrade(upgrade_id)
    local upgrade = PRESTIGE_UPGRADES[upgrade_id]
    if not upgrade then return false end

    local current_level = campaign.upgrades[upgrade_id]
    if type(current_level) == "boolean" then
        current_level = current_level and 1 or 0
    end

    if current_level >= upgrade.max_level then
        notifications_spawn_alert("Already maxed!", COL_RED)
        return false
    end

    local cost = upgrade.costs[current_level + 1]
    if campaign.prestige_points < cost then
        notifications_spawn_alert("Need " .. cost .. " prestige", COL_RED)
        return false
    end

    campaign.prestige_points -= cost

    if upgrade.max_level == 1 then
        campaign.upgrades[upgrade_id] = true
    else
        campaign.upgrades[upgrade_id] = current_level + 1
    end

    notifications_spawn_alert(upgrade.name .. " upgraded!", COL_GREEN)
    campaign_save()
    return true
end

function campaign_save()
    -- Save campaign state to pod file
    local data = {
        planets_conquered = campaign.planets_conquered,
        prestige_points = campaign.prestige_points,
        total_spice_lifetime = campaign.total_spice_lifetime,
        upgrades = campaign.upgrades,
        persistent_credits = campaign.persistent_credits,
        shop_items = campaign.shop_items,
        unlocked_techs = campaign.unlocked_techs,
        -- Persistent research
        research = campaign.research,
        passive = campaign.passive
    }

    store("/appdata/dune/campaign.pod", data)
end

function campaign_load()
    local data = fetch("/appdata/dune/campaign.pod")
    if data then
        campaign.planets_conquered = data.planets_conquered or {}
        campaign.prestige_points = data.prestige_points or 0
        campaign.total_spice_lifetime = data.total_spice_lifetime or 0
        campaign.upgrades = data.upgrades or campaign.upgrades
        campaign.persistent_credits = data.persistent_credits or 0
        campaign.shop_items = data.shop_items or campaign.shop_items
        campaign.unlocked_techs = data.unlocked_techs or {}
        -- Persistent research
        campaign.research = data.research or campaign.research
        campaign.passive = data.passive or campaign.passive
    end
end

-- Get current planet definition
function campaign_get_current_planet()
    return PLANET_TYPES[campaign.current_planet]
end

-- ==========================================
-- STARMAP UPDATE - Research & Passive Income
-- ==========================================

-- Planet passive income rates (per minute on starmap)
PLANET_PASSIVE_RATES = {
    [1] = {spice = 5, credits = 50, research = 1},    -- Arrakis Prime
    [2] = {spice = 3, credits = 80, research = 2},    -- Caladan Minor
    [3] = {spice = 4, credits = 60, research = 1},    -- Giedi Prime
    [4] = {spice = 6, credits = 40, research = 2},    -- Kaitain
    [5] = {spice = 2, credits = 100, research = 3},   -- Ix Orbital (tech world)
    [6] = {spice = 5, credits = 70, research = 2},    -- Tleilax
    [7] = {spice = 8, credits = 50, research = 1},    -- Salusa Secundus
    [8] = {spice = 4, credits = 120, research = 2},   -- Richese
    [9] = {spice = 6, credits = 80, research = 3},    -- Wallach IX
    [10] = {spice = 10, credits = 200, research = 5}, -- Corrino (capital)
}

-- Update function for starmap (called when game.state == "campaign")
function campaign_starmap_update()
    -- Update passive income every 60 ticks (1 second)
    if game.tick % 60 == 0 then
        campaign_update_passive_income()
    end

    -- Update persistent research every tick
    campaign_update_persistent_research()
end

-- Calculate passive income from all conquered planets
function campaign_update_passive_income()
    local conquered_count = 0
    for planet_id, conquered in pairs(campaign.planets_conquered) do
        if conquered then
            conquered_count += 1
            local rates = PLANET_PASSIVE_RATES[planet_id]
            if rates then
                -- Income per second (rates are per minute, so divide by 60)
                campaign.passive.spice += rates.spice / 60
                campaign.passive.credits += rates.credits / 60
                campaign.passive.research_points += rates.research / 60
            end
        end
    end
    campaign.passive.last_update = game.tick
end

-- Research continues on starmap (slower than in-game)
function campaign_update_persistent_research()
    local research = campaign.research
    if not research.researching then
        -- Check queue for next research
        if #research.queue > 0 then
            research.researching = research.queue[1]
            del(research.queue, research.queue[1])
            research.progress = 0
        end
        return
    end

    -- Get tech info
    local tech = TECHS and TECHS[research.researching]
    if not tech then
        research.researching = nil
        return
    end

    -- Base starmap research speed: 10% of normal
    local base_speed = 0.1

    -- Research packs boost speed (+20% per pack, consumed over time)
    local pack_bonus = 0
    if research.packs > 0 then
        pack_bonus = 0.2
        -- Consume packs slowly (1 pack per 10 minutes of research)
        if game.tick % 36000 == 0 then
            research.packs = max(0, research.packs - 1)
        end
    end

    -- Accumulated research points boost speed
    local research_point_bonus = campaign.passive.research_points * 0.01

    -- Total speed
    local speed = base_speed + pack_bonus + research_point_bonus

    -- Progress research
    research.progress += speed

    -- Check completion
    if research.progress >= tech.time then
        -- Research complete!
        research.unlocked[research.researching] = true
        campaign.unlocked_techs[research.researching] = true

        notifications_spawn_alert(tech.name .. " researched!", COL_GREEN)

        research.researching = nil
        research.progress = 0

        -- Start next from queue
        if #research.queue > 0 then
            research.researching = research.queue[1]
            del(research.queue, research.queue[1])
        end

        campaign_save()
    end
end

-- Get research progress percentage
function campaign_get_research_progress()
    local research = campaign.research
    if not research.researching then return 0 end

    local tech = TECHS and TECHS[research.researching]
    if not tech then return 0 end

    return research.progress / tech.time
end

-- Collect passive resources (convert to usable form)
function campaign_collect_passive()
    local spice = flr(campaign.passive.spice)
    local credits = flr(campaign.passive.credits)

    campaign.passive.spice -= spice
    campaign.passive.credits -= credits

    campaign.persistent_credits += credits

    notifications_spawn_alert("Collected: " .. spice .. " spice, $" .. credits, COL_GREEN)
    campaign_save()

    return spice, credits
end

-- Convert research points to prestige (10 research = 1 prestige)
function campaign_convert_research_to_prestige()
    local research_pts = flr(campaign.passive.research_points)
    if research_pts < 10 then
        notifications_spawn_alert("Need 10+ research points", COL_RED)
        return false
    end

    local prestige_earned = flr(research_pts / 10)
    campaign.passive.research_points -= prestige_earned * 10
    campaign.prestige_points += prestige_earned

    notifications_spawn_alert("+" .. prestige_earned .. " Prestige!", COL_YELLOW)
    campaign_save()
    return true
end

-- Buy research packs with persistent credits
function campaign_buy_research_pack()
    local cost = 500
    if campaign.persistent_credits < cost then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    campaign.persistent_credits -= cost
    campaign.research.packs += 1

    notifications_spawn_alert("Research Pack purchased!", COL_GREEN)
    campaign_save()
    return true
end

-- Queue research from starmap
function campaign_queue_research(tech_id)
    local tech = TECHS and TECHS[tech_id]
    if not tech then return false end

    -- Check if already researched
    if campaign.research.unlocked[tech_id] then
        notifications_spawn_alert("Already researched!", COL_YELLOW)
        return false
    end

    -- Check if already in queue
    for _, queued in ipairs(campaign.research.queue) do
        if queued == tech_id then
            notifications_spawn_alert("Already in queue!", COL_YELLOW)
            return false
        end
    end

    -- Check if currently researching
    if campaign.research.researching == tech_id then
        notifications_spawn_alert("Already researching!", COL_YELLOW)
        return false
    end

    -- Add to queue (or start if nothing researching)
    if not campaign.research.researching then
        campaign.research.researching = tech_id
        campaign.research.progress = 0
        notifications_spawn_alert("Researching: " .. tech.name, COL_BLUE)
    else
        add(campaign.research.queue, tech_id)
        notifications_spawn_alert("Queued: " .. tech.name, COL_BLUE)
    end

    campaign_save()
    return true
end
