-- Planetary Events System
-- Events triggered by game state and metrics

events = {
    active = {},      -- Currently active events
    history = {},     -- Past events for reference
    next_id = 1,

    -- Unlock flags (set by tech tree)
    religion_enabled = false,
    tourism_enabled = false,
    colonization_enabled = false,

    -- Timing
    check_cooldown = 0,
    CHECK_INTERVAL = 300  -- Check for new events every 5 seconds
}

-- Event type definitions
EVENT_TYPES = {
    -- NATURAL EVENTS (always available)
    sandstorm = {
        name = "Sandstorm",
        desc = "Visibility reduced, operations slowed",
        category = "natural",
        duration = 900,  -- 15 seconds
        trigger = function()
            return rnd(1) < 0.02 and enemies.wave >= 2
        end,
        effects = {
            harvest_multiplier = 0.3,
            movement_multiplier = 0.5
        },
        on_start = function(e)
            notifications_spawn_alert("SANDSTORM INCOMING!", COL_ORANGE)
        end,
        on_end = function(e)
            notifications_spawn_alert("Storm passed", COL_GREEN)
        end
    },

    worm_sighting = {
        name = "Sandworm Alert",
        desc = "The great worm approaches!",
        category = "natural",
        duration = 600,  -- 10 seconds
        trigger = function()
            return resources.total_spice_mined > 5000 and
                   #harvesters.list >= 2 and
                   rnd(1) < 0.03
        end,
        effects = {},
        on_start = function(e)
            notifications_spawn_alert("SANDWORM DETECTED!", COL_RED)
            -- All harvesters flee to base
            for h in all(harvesters.list) do
                h.state = "moving"
                h.target_angle = 0.5
                h.returning = true
            end
        end,
        on_end = function(e)
            -- Random harvester destruction if still in field
            for h in all(harvesters.list) do
                if abs(h.angle - 0.5) > 0.15 and rnd(1) < 0.3 then
                    harvesters_destroy(h)
                    notifications_spawn_alert("Harvester devoured!", COL_RED)
                    break  -- Only one
                end
            end
            notifications_spawn_alert("Worm passes", COL_GREEN)
        end
    },

    -- ECONOMIC EVENTS (requires market_access tech)
    market_boom = {
        name = "Market Boom",
        desc = "Spice prices surge!",
        category = "economic",
        duration = 900,  -- 15 seconds
        trigger = function()
            return economy.market_unlocked and
                   resources.total_spice_mined > 10000 and
                   rnd(1) < 0.05
        end,
        effects = {
            credit_multiplier = 2.0
        },
        on_start = function(e)
            notifications_spawn_alert("Market BOOM! 2x credits!", COL_GREEN)
        end,
        on_end = function(e)
            notifications_spawn_alert("Market normalizes", COL_YELLOW)
        end
    },

    market_crash = {
        name = "Market Crash",
        desc = "Spice prices plummet",
        category = "economic",
        duration = 1200,  -- 20 seconds
        trigger = function()
            return economy.market_unlocked and
                   resources.credits > 5000 and
                   rnd(1) < 0.04
        end,
        effects = {
            credit_multiplier = 0.5
        },
        on_start = function(e)
            notifications_spawn_alert("Market CRASH! Prices halved!", COL_RED)
        end,
        on_end = function(e)
            notifications_spawn_alert("Market recovering", COL_YELLOW)
        end
    },

    -- CIVIL EVENTS
    workers_strike = {
        name = "Workers Strike",
        desc = "Harvesters demand better conditions",
        category = "civil",
        duration = 1200,  -- 20 seconds
        trigger = function()
            return metrics.stability < 35 and
                   #harvesters.list >= 2 and
                   rnd(1) < 0.08
        end,
        effects = {
            harvest_multiplier = 0.5
        },
        on_start = function(e)
            notifications_spawn_alert("Workers on strike!", COL_RED)
            -- Mark some harvesters as on strike
            for h in all(harvesters.list) do
                if rnd(1) < 0.5 then
                    h.on_strike = true
                end
            end
        end,
        on_end = function(e)
            -- Resume work
            for h in all(harvesters.list) do
                h.on_strike = false
            end
            metrics.stability += 5
            notifications_spawn_alert("Strike ended", COL_GREEN)
        end
    },

    -- FACTION EVENTS
    harkonnen_raid = {
        name = "Harkonnen Raid",
        desc = "Enemy faction attacks!",
        category = "faction",
        duration = 1800,  -- 30 seconds
        trigger = function()
            return enemies.wave >= 5 and
                   corruption.level >= 30 and
                   rnd(1) < 0.04
        end,
        effects = {
            enemy_spawn_bonus = 1.5
        },
        on_start = function(e)
            notifications_spawn_alert("HARKONNEN ATTACK!", COL_RED)
            -- Spawn elite enemies
            for i = 1, 3 do
                enemies_spawn("elite", 2.0)
            end
        end,
        on_end = function(e)
            -- Bonus for surviving
            resources.credits += 2000
            notifications_spawn_alert("Raid repelled! +$2000", COL_GREEN)
        end
    },

    -- TOURISM EVENTS (requires entertainment_hub tech)
    tourist_wave = {
        name = "Tourist Wave",
        desc = "Visitors flock to see the spice!",
        category = "tourism",
        duration = 1200,  -- 20 seconds
        trigger = function()
            return events.tourism_enabled and
                   metrics.stability >= 50 and
                   rnd(1) < 0.06
        end,
        effects = {
            credit_income = 10  -- Per second
        },
        on_start = function(e)
            notifications_spawn_alert("Tourists arriving!", COL_GREEN)
            if metrics.population_enabled then
                metrics.population += 50
            end
        end,
        on_end = function(e)
            local bonus = 1000
            resources.credits += bonus
            notifications_spawn_alert("Tourism revenue: $" .. bonus, COL_GREEN)
        end
    },

    -- RELIGION EVENTS (requires temple_district tech)
    new_religion = {
        name = "New Faith Emerges",
        desc = "A new religion spreads among workers",
        category = "religion",
        duration = 1800,  -- 30 seconds
        trigger = function()
            return events.religion_enabled and
                   metrics.population >= 200 and
                   rnd(1) < 0.05
        end,
        effects = {
            stability_change = -5,
            production_bonus = 0.1
        },
        on_start = function(e)
            notifications_spawn_alert("A new religion spreads!", COL_PURPLE)
            metrics.stability -= 5
        end,
        on_end = function(e)
            metrics.stability += 10
            notifications_spawn_alert("Religion established peacefully", COL_GREEN)
        end
    },

    religious_conflict = {
        name = "Religious Tensions",
        desc = "Faiths clash, affecting productivity",
        category = "religion",
        duration = 2400,  -- 40 seconds
        trigger = function()
            return events.religion_enabled and
                   metrics.stability < 40 and
                   rnd(1) < 0.06
        end,
        effects = {
            stability_change = -15,
            production_bonus = -0.2
        },
        on_start = function(e)
            notifications_spawn_alert("Religious conflict erupts!", COL_RED)
            metrics.stability -= 15
        end,
        on_end = function(e)
            if rnd(1) < 0.5 then
                metrics.stability += 5
                notifications_spawn_alert("Peace restored through dialogue", COL_GREEN)
            else
                notifications_spawn_alert("Conflict simmers down", COL_YELLOW)
            end
        end
    }
}

function events_init()
    events.active = {}
    events.history = {}
    events.next_id = 1
    events.check_cooldown = 0
    events.religion_enabled = false
    events.tourism_enabled = false
    events.colonization_enabled = false
end

function events_update()
    -- Check for new events periodically
    events.check_cooldown -= 1
    if events.check_cooldown <= 0 then
        events.check_cooldown = events.CHECK_INTERVAL
        events_check_triggers()
    end

    -- Update active events
    for i = #events.active, 1, -1 do
        local e = events.active[i]
        e.timer -= 1

        -- Apply per-frame effects
        events_apply_effects(e)

        -- Check for completion
        if e.timer <= 0 then
            events_end_event(e)
            deli(events.active, i)
        end
    end
end

function events_check_triggers()
    -- Don't spawn too many events at once
    if #events.active >= 2 then return end

    for type_id, event_type in pairs(EVENT_TYPES) do
        -- Check if this event type can trigger
        if event_type.trigger and event_type.trigger() then
            -- Check if this event is already active
            local already_active = false
            for e in all(events.active) do
                if e.type_id == type_id then
                    already_active = true
                    break
                end
            end

            if not already_active then
                events_start_event(type_id, event_type)
                break  -- Only one new event per check
            end
        end
    end
end

function events_start_event(type_id, event_type)
    local e = {
        id = events.next_id,
        type_id = type_id,
        name = event_type.name,
        desc = event_type.desc,
        category = event_type.category,
        timer = event_type.duration,
        max_timer = event_type.duration,
        effects = event_type.effects or {}
    }

    events.next_id += 1
    add(events.active, e)

    -- Call on_start if exists
    if event_type.on_start then
        event_type.on_start(e)
    end
end

function events_end_event(e)
    local event_type = EVENT_TYPES[e.type_id]

    -- Call on_end if exists
    if event_type and event_type.on_end then
        event_type.on_end(e)
    end

    -- Add to history
    add(events.history, {
        name = e.name,
        wave = enemies.wave,
        time = game.tick
    })
end

function events_apply_effects(e)
    local fx = e.effects

    -- Credit income effect
    if fx.credit_income then
        resources.credits += fx.credit_income / 60
    end

    -- Population loss effect
    if fx.population_loss_rate and metrics.population_enabled then
        metrics.population -= fx.population_loss_rate / 60
        metrics.population = max(0, metrics.population)
    end
end

-- Get current harvest multiplier from events
function events_get_harvest_multiplier()
    local mult = 1.0
    for e in all(events.active) do
        if e.effects.harvest_multiplier then
            mult *= e.effects.harvest_multiplier
        end
    end
    return mult
end

-- Get current credit multiplier from events
function events_get_credit_multiplier()
    local mult = 1.0
    for e in all(events.active) do
        if e.effects.credit_multiplier then
            mult *= e.effects.credit_multiplier
        end
    end
    return mult
end

-- Get current production bonus from events
function events_get_production_bonus()
    local bonus = 0
    for e in all(events.active) do
        if e.effects.production_bonus then
            bonus += e.effects.production_bonus
        end
    end
    return bonus
end

-- Draw active events in UI
function events_draw()
    if #events.active == 0 then return end

    -- Draw active events indicator in top right
    local icon_x = 340
    local icon_y = 4

    for i, e in ipairs(events.active) do
        if i > 3 then break end  -- Max 3 icons

        -- Event category color
        local col = COL_YELLOW
        if e.category == "civil" or e.category == "faction" then
            col = COL_RED
        elseif e.category == "economic" then
            col = COL_GREEN
        elseif e.category == "religion" then
            col = COL_PURPLE
        elseif e.category == "natural" then
            col = COL_ORANGE
        elseif e.category == "tourism" then
            col = COL_SKY
        end

        -- Draw icon
        circfill(icon_x, icon_y, 4, col)

        -- Timer bar below
        local fill = e.timer / e.max_timer
        rectfill(icon_x - 4, icon_y + 6, icon_x + 4, icon_y + 8, COL_BLACK)
        rectfill(icon_x - 4, icon_y + 6, icon_x - 4 + 8 * fill, icon_y + 8, col)

        icon_x += 14
    end
end
