-- Game Metrics System
-- Tracks stability, population, market maturity, faction relations

metrics = {
    -- Stability (0-100) - affects events, production, unit morale
    stability = 50,
    stability_target = 50,

    -- Population (enables certain events, scales some income)
    population = 0,
    max_population = 0,
    population_enabled = false,
    population_growth_rate = 0.1,  -- Per second when stable

    -- Market maturity (0-100) - affects economic events
    market_maturity = 0,

    -- Faction relations (-100 to 100)
    faction_relations = {
        fremen = 0,
        harkonnen = -50,  -- Start hostile
        spacing_guild = 0,
        emperor = 0
    },

    -- Territory count (from colonization)
    territories = 1
}

function metrics_init()
    metrics.stability = 50
    metrics.stability_target = 50
    metrics.population = 0
    metrics.max_population = 0
    metrics.population_enabled = false
    metrics.market_maturity = 0
    metrics.territories = 1
    metrics.faction_relations = {
        fremen = 0,
        harkonnen = -50,
        spacing_guild = 0,
        emperor = 0
    }
end

function metrics_update()
    -- Update stability
    metrics_update_stability()

    -- Update population
    metrics_update_population()

    -- Update market maturity
    metrics_update_market()

    -- Update faction relations
    metrics_update_factions()
end

function metrics_update_stability()
    -- Calculate target stability based on game state
    local target = 50  -- Base

    -- Military presence increases stability
    local military_count = #military.soldiers + #military.mercenaries
    target += min(20, military_count * 2)

    -- Active enemies decrease stability
    target -= min(30, #enemies.list * 3)

    -- High corruption decreases stability
    target -= corruption.level * 0.2

    -- Population demands
    if metrics.population_enabled and metrics.max_population > 0 then
        local pop_ratio = metrics.population / metrics.max_population
        if pop_ratio > 0.8 then
            target -= 10  -- Overcrowding
        end
    end

    -- Wave state affects stability
    if enemies.wave_state == "active" then
        target -= 10
    end

    -- Clamp target
    metrics.stability_target = mid(0, target, 100)

    -- Gradually move toward target
    local diff = metrics.stability_target - metrics.stability
    metrics.stability += diff * 0.001  -- Slow adjustment
    metrics.stability = mid(0, metrics.stability, 100)
end

function metrics_update_population()
    if not metrics.population_enabled then return end

    -- Population grows when stable and prosperous
    if metrics.stability >= 40 and metrics.population < metrics.max_population then
        local growth = metrics.population_growth_rate / 60

        -- Stability bonus
        if metrics.stability >= 70 then
            growth *= 2
        end

        -- Credit wealth bonus
        if resources.credits > 1000 then
            growth *= 1.5
        end

        metrics.population += growth
    end

    -- Population cap
    metrics.population = min(metrics.population, metrics.max_population)

    -- Population provides passive income (taxes)
    if game.tick % 60 == 0 then  -- Every second
        local tax_income = flr(metrics.population * 0.01)
        if tax_income > 0 then
            resources.credits += tax_income
        end
    end
end

function metrics_update_market()
    -- Market maturity increases with trade activity
    if economy and economy.market_unlocked then
        -- Increase based on credit transactions
        if resources.credits > 1000 then
            metrics.market_maturity += 0.001
        end
        metrics.market_maturity = min(100, metrics.market_maturity)
    end
end

function metrics_update_factions()
    -- Faction relations drift toward neutral over time
    for faction, value in pairs(metrics.faction_relations) do
        if value > 0 then
            metrics.faction_relations[faction] -= 0.0001
        elseif value < 0 and faction ~= "harkonnen" then
            metrics.faction_relations[faction] += 0.0001
        end
    end

    -- Harkonnen become more hostile with your success
    if resources.total_spice_mined > 10000 then
        metrics.faction_relations.harkonnen -= 0.001
    end
    metrics.faction_relations.harkonnen = max(-100, metrics.faction_relations.harkonnen)
end

-- Get stability effect on production
function metrics_get_stability_bonus()
    if metrics.stability >= 80 then
        return 1.2  -- 20% bonus
    elseif metrics.stability >= 60 then
        return 1.0  -- Normal
    elseif metrics.stability >= 40 then
        return 0.9  -- 10% penalty
    else
        return 0.7  -- 30% penalty
    end
end

-- Get stability color for UI
function metrics_get_stability_color()
    if metrics.stability >= 60 then
        return COL_GREEN
    elseif metrics.stability >= 30 then
        return COL_YELLOW
    else
        return COL_RED
    end
end
