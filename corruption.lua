-- Corruption system - threat scaling based on wealth

corruption = {
    level = 0,  -- 0-100
    last_total = 0
}

function corruption_init()
    corruption.level = 0
    corruption.last_total = 0
end

function corruption_update()
    -- Increase corruption based on total wealth accumulated
    local total = resources.total_spice_mined + resources.credits

    local gained = total - corruption.last_total
    if gained > 0 then
        corruption.level += gained * CORRUPTION_PER_1000_SPICE / 1000
        corruption.level = min(MAX_CORRUPTION, corruption.level)
        corruption.last_total = total
    end
end

function corruption_get_enemy_health_bonus()
    return 1 + (corruption.level / 100) * 0.5
end

function corruption_get_enemy_damage_bonus()
    return 1 + (corruption.level / 100) * 0.3
end

function corruption_get_spawn_rate_bonus()
    return 1 + (corruption.level / 100) * 0.5
end
