-- Orbital ships (decorative + carryalls)

ships = {
    list = {},
    carryalls = {},
    carryall_unlocked = false
}

function ships_init()
    ships.list = {}
    ships.carryalls = {}
    ships.carryall_unlocked = false

    -- Create some background ships for ambiance
    for i = 1, 3 do
        add(ships.list, {
            x = rnd(SW),
            y = 30 + rnd(60),
            speed = 0.08 + rnd(0.12),  -- Slowed from 0.2 + rnd(0.3)
            dir = rnd(1) < 0.5 and 1 or -1,
            size = flr(rnd(2)) + 1
        })
    end
end

function ships_update()
    -- Move background ships
    for ship in all(ships.list) do
        ship.x += ship.speed * ship.dir

        -- Wrap around
        if ship.x > SW + 20 then
            ship.x = -20
        elseif ship.x < -20 then
            ship.x = SW + 20
        end
    end

    -- Update carryalls
    for c in all(ships.carryalls) do
        ships_update_carryall(c)
    end
end

function ships_update_carryall(c)
    if c.state == "idle" then
        -- Orbit above planet
        c.orbit_angle += 0.0008  -- Slowed from 0.002
        if c.orbit_angle > 1 then c.orbit_angle -= 1 end
        -- Picotron cos/sin use 0-1 range (1 = full rotation)
        c.x = PLANET_CENTER_X + cos(c.orbit_angle) * 160
        c.y = 80

        -- Check if any harvester needs rescue
        if ships.carryall_unlocked then
            for h in all(harvesters.list) do
                if h.health < h.max_health * 0.3 then
                    c.target = h
                    c.state = "descending"
                    break
                end
            end
        end

    elseif c.state == "descending" then
        -- Move toward target harvester
        if c.target and c.target.health > 0 then
            local tx, ty = c.target.x, c.target.y - 20
            local dx, dy = tx - c.x, ty - c.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist > 5 then
                c.x += dx / dist * 0.8  -- Slowed from 2
                c.y += dy / dist * 0.8
            else
                -- Pick up harvester
                c.state = "carrying"
                c.cargo = c.target
            end
        else
            c.state = "idle"
            c.target = nil
        end

    elseif c.state == "carrying" then
        -- Carry harvester back to base
        local base_x, base_y = base.x, base.y - 30
        local dx, dy = base_x - c.x, base_y - c.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist > 5 then
            c.x += dx / dist * 0.8  -- Slowed from 2
            c.y += dy / dist * 0.8

            -- Move harvester with carryall
            if c.cargo then
                c.cargo.x = c.x
                c.cargo.y = c.y + 15
            end
        else
            -- Drop off and repair
            if c.cargo then
                c.cargo.angle = 0.5
                c.cargo.x, c.cargo.y = planet_angle_to_screen(0.5, 5)
                c.cargo.health = c.cargo.max_health
                c.cargo.state = "idle"
                notifications_spawn_alert("Harvester rescued!", COL_GREEN)
            end
            c.cargo = nil
            c.state = "ascending"
        end

    elseif c.state == "ascending" then
        -- Return to orbit
        if c.y > 80 then
            c.y -= 0.4  -- Slowed from 1
        else
            c.state = "idle"
        end
    end
end

function ships_draw()
    -- Draw background ships
    for ship in all(ships.list) do
        ships_draw_ship(ship)
    end

    -- Draw carryalls
    for c in all(ships.carryalls) do
        ships_draw_carryall(c)
    end
end

function ships_draw_ship(ship)
    local x, y = ship.x, ship.y
    local dir = ship.dir

    if ship.size == 1 then
        -- Small ship
        line(x - dir * 4, y, x + dir * 8, y, COL_LIGHT_GRAY)
        pset(x - dir * 5, y, COL_ORANGE)  -- Engine

    else
        -- Larger ship
        rectfill(x - 3, y - 2, x + 6 * dir, y + 2, COL_LIGHT_GRAY)
        rectfill(x - 8 * dir, y - 1, x - 3, y + 1, COL_DARK_GRAY)
        pset(x - 9 * dir, y, COL_ORANGE)
        pset(x + 5 * dir, y - 1, COL_BLUE)
    end
end

function ships_draw_carryall(c)
    local x, y = c.x, c.y

    -- Main body
    rectfill(x - 8, y - 3, x + 8, y + 3, COL_LIGHT_GRAY)

    -- Wings
    line(x - 15, y, x - 8, y - 2, COL_LIGHT_GRAY)
    line(x - 15, y, x - 8, y + 2, COL_LIGHT_GRAY)
    line(x + 15, y, x + 8, y - 2, COL_LIGHT_GRAY)
    line(x + 15, y, x + 8, y + 2, COL_LIGHT_GRAY)

    -- Cockpit
    rectfill(x - 2, y - 2, x + 2, y, COL_BLUE)

    -- Engines
    pset(x - 7, y + 4, COL_ORANGE)
    pset(x + 7, y + 4, COL_ORANGE)

    -- Carrying cables when carrying
    if c.state == "carrying" and c.cargo then
        line(x - 4, y + 3, c.cargo.x - 4, c.cargo.y - 5, COL_BROWN)
        line(x + 4, y + 3, c.cargo.x + 4, c.cargo.y - 5, COL_BROWN)
    end
end

function ships_add_carryall()
    local c = {
        x = PLANET_CENTER_X,
        y = 80,
        orbit_angle = rnd(1),
        state = "idle",
        target = nil,
        cargo = nil
    }
    add(ships.carryalls, c)
end
