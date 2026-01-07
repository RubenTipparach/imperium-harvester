-- Harvester units that automatically collect spice

harvesters = {
    list = {},
    next_id = 1
}

function harvesters_init()
    harvesters.list = {}
    harvesters.next_id = 1
end

function harvesters_update()
    for h in all(harvesters.list) do
        harvesters_update_one(h)
    end
end

function harvesters_update_one(h)
    -- State machine
    if h.state == "idle" then
        -- Find a random spice deposit to harvest
        local deposit = planet_get_random_deposit()
        if deposit then
            h.target_angle = deposit.angle
            h.target_deposit = deposit
            h.state = "moving"
        end

    elseif h.state == "moving" then
        -- Move toward target
        local diff = h.target_angle - h.angle

        -- Move in shorter direction
        if abs(diff) < 0.01 then
            -- Arrived
            h.angle = h.target_angle
            if h.returning then
                h.state = "unloading"
                h.returning = false
                h.unload_timer = 0
            else
                h.state = "harvesting"
                h.harvest_timer = 0
            end
        else
            -- Move toward target
            local dir = diff > 0 and 1 or -1
            h.angle += dir * h.speed
            -- Clamp to valid range (keep on visible portion of planet)
            h.angle = mid(ANGLE_MIN, h.angle, ANGLE_MAX)
        end

    elseif h.state == "harvesting" then
        h.harvest_timer += 1

        -- Harvest spice periodically
        if h.harvest_timer % 30 == 0 then
            local amount = h.harvest_rate * resources.harvest_multiplier
            h.spice_held += amount

            -- Visual feedback
            local x, y = planet_angle_to_screen(h.angle, 5)
            particles_spawn_burst(x, y - 5, {
                count = 2,
                color = COL_ORANGE,
                speed_max = 1,
                life = 15,
                gravity = -0.02
            })
        end

        -- Check if full or deposit exhausted
        if h.spice_held >= h.capacity then
            h.state = "moving"
            h.target_angle = 0.5  -- Return to base
            h.returning = true
        end

    elseif h.state == "unloading" then
        h.unload_timer += 1

        -- Unload spice to base
        if h.unload_timer % 5 == 0 and h.spice_held > 0 then
            local unload = min(h.spice_held, 5)
            h.spice_held -= unload
            resources.spice += unload
            resources.total_spice_mined += unload
            resources.spice_per_second = #harvesters.list * h.harvest_rate * 2
        end

        -- Done unloading
        if h.spice_held <= 0 then
            h.state = "idle"
        end
    end

    -- Update screen position
    h.x, h.y = planet_angle_to_screen(h.angle, 5)
end

function harvesters_draw()
    for h in all(harvesters.list) do
        harvesters_draw_one(h)
    end
end

function harvesters_draw_one(h)
    local x, y = h.x, h.y

    -- Harvester body (tank-like)
    local flip = h.angle < 0.5 and 1 or -1

    -- Treads
    rectfill(x - 8, y + 2, x + 8, y + 5, COL_DARK_GRAY)
    -- Body
    rectfill(x - 6, y - 4, x + 6, y + 2, COL_BROWN)
    -- Cabin
    rectfill(x - 3 + flip * 2, y - 8, x + 3 + flip * 2, y - 4, COL_LIGHT_GRAY)
    -- Window
    pset(x + flip * 3, y - 6, COL_BLUE)

    -- Harvesting arm (when harvesting)
    if h.state == "harvesting" then
        local arm_offset = sin(game.tick * 0.2) * 2
        line(x - flip * 4, y, x - flip * 10, y + 5 + arm_offset, COL_ORANGE)
    end

    -- Cargo indicator
    if h.spice_held > 0 then
        local fill = h.spice_held / h.capacity
        local bar_w = 14
        local bar_x = x - bar_w / 2
        local bar_y = y - 12

        -- Background
        rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 3, COL_BLACK)
        -- Fill
        rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 3, COL_ORANGE)
        -- Border
        rect(bar_x, bar_y, bar_x + bar_w, bar_y + 3, COL_DARK_GRAY)
    end

    -- Health bar (if damaged)
    if h.health < h.max_health then
        local fill = h.health / h.max_health
        local bar_w = 14
        local bar_x = x - bar_w / 2
        local bar_y = y - 16

        rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 2, COL_BLACK)
        local health_col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
        rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 2, health_col)
    end

    -- State indicator
    local state_char = ""
    if h.state == "harvesting" then state_char = "H"
    elseif h.state == "moving" then state_char = ">"
    elseif h.state == "unloading" then state_char = "U"
    end
    -- print(state_char, x - 2, y - 20, COL_WHITE)
end

function harvesters_get_cost()
    -- Each harvester costs more
    local count = #harvesters.list
    return flr(HARVESTER_BASE_COST * (HARVESTER_COST_MULTIPLIER ^ count))
end

function harvesters_purchase()
    if #harvesters.list >= base.max_harvesters then
        notifications_spawn_alert("Max harvesters reached!", COL_RED)
        return false
    end

    local cost = harvesters_get_cost()
    if not resources_spend(cost) then
        notifications_spawn_alert("Not enough spice!", COL_RED)
        return false
    end

    -- Create new harvester - scatter them around the planet surface
    -- Start near base (0.5) but offset a bit based on how many we have
    local offset = (#harvesters.list * 0.12) - 0.12  -- Spread them out
    local start_angle = 0.5 + offset
    start_angle = mid(ANGLE_MIN, start_angle, ANGLE_MAX)  -- Keep within visible arc

    local h = {
        id = harvesters.next_id,
        angle = start_angle,
        x = 0,
        y = 0,
        target_angle = start_angle,
        target_deposit = nil,
        speed = HARVESTER_SPEED,
        capacity = HARVESTER_CAPACITY,
        harvest_rate = HARVESTER_HARVEST_RATE,
        spice_held = 0,
        state = "idle",
        harvest_timer = 0,
        unload_timer = 0,
        returning = false,
        health = 100,
        max_health = 100
    }
    h.x, h.y = planet_angle_to_screen(h.angle, 5)

    add(harvesters.list, h)
    harvesters.next_id += 1

    notifications_spawn_alert("Harvester deployed!", COL_GREEN)
    return true
end

-- Free harvester (for campaign shop starter)
function harvesters_add_free()
    if #harvesters.list >= base.max_harvesters then
        return false
    end

    local offset = (#harvesters.list * 0.12) - 0.12
    local start_angle = 0.5 + offset
    start_angle = mid(ANGLE_MIN, start_angle, ANGLE_MAX)

    local h = {
        id = harvesters.next_id,
        angle = start_angle,
        x = 0,
        y = 0,
        target_angle = start_angle,
        target_deposit = nil,
        speed = HARVESTER_SPEED,
        capacity = HARVESTER_CAPACITY,
        harvest_rate = HARVESTER_HARVEST_RATE,
        spice_held = 0,
        state = "idle",
        harvest_timer = 0,
        unload_timer = 0,
        returning = false,
        health = 100,
        max_health = 100
    }
    h.x, h.y = planet_angle_to_screen(h.angle, 5)

    add(harvesters.list, h)
    harvesters.next_id += 1
    return true
end

function harvesters_take_damage(h, amount)
    h.health -= amount
    if h.health <= 0 then
        harvesters_destroy(h)
    end
end

function harvesters_destroy(h)
    -- Explosion effect
    particles_spawn_explosion(h.x, h.y, {
        count = 20,
        colors = {COL_RED, COL_ORANGE, COL_YELLOW},
        life = 45
    })

    -- Drop any carried spice
    if h.spice_held > 0 then
        -- Lost spice
        notifications_spawn_float(h.x, h.y - 20, "-" .. flr(h.spice_held), COL_RED)
    end

    del(harvesters.list, h)
    notifications_spawn_alert("Harvester destroyed!", COL_RED)

    -- Update production rate
    resources.spice_per_second = #harvesters.list * HARVESTER_HARVEST_RATE * 2
end

function harvesters_find_nearest(angle, max_dist)
    local nearest = nil
    local nearest_dist = max_dist or 999

    for h in all(harvesters.list) do
        local dist = abs(h.angle - angle)
        if dist < nearest_dist then
            nearest_dist = dist
            nearest = h
        end
    end

    return nearest
end
