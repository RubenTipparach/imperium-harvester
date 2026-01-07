-- Resource management system

resources = {
    spice = 0,              -- Raw spice mined (never consumed!)
    spice_refined = 0,      -- Processed spice
    credits = 0,            -- Money

    -- Production rates
    spice_per_click = SPICE_PER_CLICK,
    spice_per_second = 0,   -- From harvesters

    -- Multipliers (from upgrades)
    click_multiplier = 1,
    harvest_multiplier = 1,
    refine_multiplier = 1,

    -- Planet-specific multiplier
    planet_spice_mult = 1.0,

    -- Lifetime stats
    total_spice_mined = 0,
    total_clicks = 0,

    -- Mining drones
    auto_click_rate = 0,
    mining_drones = {}
}

function resources_init()
    resources.spice = 0
    resources.spice_refined = 0
    resources.credits = 0
    resources.spice_per_click = SPICE_PER_CLICK
    resources.spice_per_second = 0
    resources.click_multiplier = 1
    resources.harvest_multiplier = 1
    resources.refine_multiplier = 1
    resources.planet_spice_mult = 1.0
    resources.total_spice_mined = 0
    resources.total_clicks = 0
    resources.auto_click_rate = 0
    resources.mining_drones = {}
end

function resources_update()
    -- Auto-generation from harvesters (to be implemented)
    if resources.spice_per_second > 0 then
        local amount = resources.spice_per_second / 60  -- Per frame at 60fps
        resources.spice += amount
        resources.total_spice_mined += amount
    end

    -- Update mining drones
    resources_update_drones()
end

-- Mining drone system
function resources_update_drones()
    -- Spawn new drones if we have auto-click rate
    if resources.auto_click_rate > 0 then
        -- Keep 3 drones flying around per auto-click rate
        local target_drones = resources.auto_click_rate * 3
        while #resources.mining_drones < target_drones do
            resources_spawn_drone()
        end
    end

    -- Update each drone
    for i = #resources.mining_drones, 1, -1 do
        local d = resources.mining_drones[i]
        resources_update_drone(d)

        -- Remove dead drones
        if d.state == "done" then
            deli(resources.mining_drones, i)
        end
    end
end

function resources_spawn_drone()
    local d = {
        -- Start from base area
        x = PLANET_CENTER_X + rnd(40) - 20,
        y = HORIZON_Y + 10,
        -- Target a random spot on planet (within visible range)
        target_angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN),
        target_depth = 20 + rnd(40),
        state = "flying_to",  -- flying_to, mining, returning, done
        mine_timer = 0,
        speed = 1.5 + rnd(1)
    }
    -- Calculate target position
    d.target_x, d.target_y = planet_angle_to_screen(d.target_angle, d.target_depth)
    add(resources.mining_drones, d)
end

function resources_update_drone(d)
    if d.state == "flying_to" then
        -- Move toward target
        local dx = d.target_x - d.x
        local dy = d.target_y - d.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist < 5 then
            d.state = "mining"
            d.mine_timer = 30 + flr(rnd(30))  -- Mine for 0.5-1 seconds
        else
            d.x += (dx / dist) * d.speed
            d.y += (dy / dist) * d.speed
        end

    elseif d.state == "mining" then
        d.mine_timer -= 1

        -- Wiggle while mining
        d.x += rnd(2) - 1
        d.y += rnd(2) - 1

        if d.mine_timer <= 0 then
            -- Collect spice
            local amount = resources_get_click_value()
            resources.spice += amount
            resources.total_spice_mined += amount

            -- Visual feedback
            notifications_spawn_float(d.x, d.y - 10, "+" .. format_number(amount), COL_ORANGE)
            particles_spawn_burst(d.x, d.y, {
                count = 3,
                color = COL_ORANGE,
                speed_max = 1.5,
                life = 20
            })

            -- Return to base
            d.state = "returning"
            d.target_x = PLANET_CENTER_X + rnd(20) - 10
            d.target_y = HORIZON_Y + 5
        end

    elseif d.state == "returning" then
        -- Move back to base
        local dx = d.target_x - d.x
        local dy = d.target_y - d.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist < 10 then
            -- Pick new target and go again
            d.target_angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN)
            d.target_depth = 20 + rnd(40)
            d.target_x, d.target_y = planet_angle_to_screen(d.target_angle, d.target_depth)
            d.state = "flying_to"
        else
            d.x += (dx / dist) * d.speed * 1.5  -- Return faster
            d.y += (dy / dist) * d.speed * 1.5
        end
    end
end

function resources_draw_drones()
    for d in all(resources.mining_drones) do
        local x, y = d.x, d.y

        -- Drone body (small)
        circfill(x, y, 2, COL_LIGHT_GRAY)

        -- Rotor animation
        local rotor_offset = (game.tick * 0.3) % 1
        local r1 = rotor_offset * 6.28
        pset(x + cos(r1) * 3, y + sin(r1) * 2, COL_WHITE)
        pset(x - cos(r1) * 3, y - sin(r1) * 2, COL_WHITE)

        -- Mining laser when mining
        if d.state == "mining" then
            local laser_y = y + 3 + rnd(2)
            line(x, y + 2, x, laser_y, COL_ORANGE)
            pset(x, laser_y, COL_YELLOW)
        end

        -- Cargo glow when returning
        if d.state == "returning" then
            pset(x, y + 1, COL_ORANGE)
        end
    end
end

function resources_add_spice(amount)
    resources.spice += amount
    resources.total_spice_mined += amount
    resources.total_clicks += 1
end

function resources_get_click_value()
    return resources.spice_per_click * resources.click_multiplier
end

function resources_can_afford(cost)
    return resources.spice >= cost
end

-- Spice is infinite - we check threshold but don't consume
-- This represents "unlocking" with enough spice production
function resources_spend(amount)
    if resources.spice >= amount then
        -- Spice NOT consumed! Just acts as a threshold check
        -- The idea: you need to have produced enough spice to "unlock" things
        return true
    end
    return false
end

-- Legacy function for things that should actually consume spice
function resources_consume_spice(amount)
    if resources.spice >= amount then
        resources.spice -= amount
        return true
    end
    return false
end

function resources_can_afford_credits(cost)
    return resources.credits >= cost
end

function resources_spend_credits(amount)
    if resources.credits >= amount then
        resources.credits -= amount
        return true
    end
    return false
end
