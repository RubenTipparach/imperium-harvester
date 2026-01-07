-- Combat system - damage resolution

function combat_attack(attacker, defender)
    -- Calculate damage
    local damage = attacker.damage or 10

    -- Apply damage based on defender type
    if defender.health then
        -- It's a unit with health
        if attacker.type then
            -- Enemy attacking harvester
            harvesters_take_damage(defender, damage)
        else
            -- Military attacking enemy
            enemies_take_damage(defender, damage)
        end

        -- Visual feedback
        local x, y = defender.x, defender.y
        particles_spawn_burst(x, y, {
            count = 3,
            color = COL_RED,
            speed_max = 1.5,
            life = 15
        })
    end
end

function combat_deal_damage_at(x, y, radius, damage, source)
    -- Deal damage to all enemies in radius (for explosions, lasers)
    for e in all(enemies.list) do
        local dx = e.x - x
        local dy = e.y - y
        local dist = sqrt(dx * dx + dy * dy)

        if dist <= radius then
            -- Damage falls off with distance
            local falloff = 1 - (dist / radius) * 0.5
            enemies_take_damage(e, damage * falloff)
        end
    end
end
