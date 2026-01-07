-- Planet rendering and surface interaction

planet = {
    rocks = {},
    spice_deposits = {},
    use_procedural = true  -- Use new procedural rendering when available
}

function planet_init()
    -- Initialize procedural planet texture
    local planet_def = campaign_get_current_planet()
    if planet_def and planet.use_procedural then
        planet_render_init()
        planet_render_generate(planet_def)
    end

    -- Reset hazards for new planet
    if hazards_reset then
        hazards_reset()
    end

    -- Clear existing entities
    planet.rocks = {}
    planet.spice_deposits = {}

    -- Generate procedural rocks
    local rock_count = ROCK_COUNT_MIN + flr(rnd(ROCK_COUNT_MAX - ROCK_COUNT_MIN + 1))

    for i = 1, rock_count do
        local angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN)  -- Keep rocks in visible range
        local depth = rnd(60) + 10     -- How far down from horizon
        local size = flr(rnd(3)) + 1   -- 1-3 size

        add(planet.rocks, {
            angle = angle,
            depth = depth,
            size = size,
            shade = flr(rnd(2))  -- Color variation
        })
    end

    -- Sort rocks by depth for proper layering (farther = drawn first)
    -- Using insertion sort since Picotron doesn't have table.sort
    for i = 2, #planet.rocks do
        local j = i
        while j > 1 and planet.rocks[j - 1].depth > planet.rocks[j].depth do
            planet.rocks[j], planet.rocks[j - 1] = planet.rocks[j - 1], planet.rocks[j]
            j = j - 1
        end
    end

    -- Generate spice deposits
    for i = 1, SPICE_DEPOSIT_COUNT do
        add(planet.spice_deposits, {
            angle = ANGLE_MIN + rnd(ANGLE_MAX - ANGLE_MIN),
            depth = rnd(50) + 20,
            richness = 100,
            pulse = rnd(100)  -- For animation offset
        })
    end
end

function planet_update()
    -- Animate spice deposits (pulsing glow)
    for deposit in all(planet.spice_deposits) do
        deposit.pulse += 1
    end
end

function planet_draw()
    -- Try procedural rendering first
    local planet_def = campaign_get_current_planet()
    if planet_def and planet.use_procedural and planet_render.initialized then
        -- Use new procedural planet texture
        planet_render_draw()
    else
        -- Fall back to simple gradient rendering
        planet_draw_surface()
    end

    -- Draw spice deposits (glowing spots) on top
    planet_draw_deposits()

    -- Draw rocks on top
    planet_draw_rocks()
end

function planet_draw_surface()
    -- Draw the planet as horizontal lines for gradient effect
    -- Planet center is BELOW screen, we see the TOP hemisphere
    -- Draw from horizon down to play area bottom (or edge of planet)
    local top_of_planet = PLANET_CENTER_Y - PLANET_RADIUS
    local start_y = max(HORIZON_Y, top_of_planet)
    local end_y = min(PLAY_AREA_BOTTOM - 1, PLANET_CENTER_Y)

    for y = start_y, end_y do
        local dy = y - PLANET_CENTER_Y

        -- Calculate horizontal extent at this y level
        local dist_sq = PLANET_RADIUS * PLANET_RADIUS - dy * dy
        if dist_sq > 0 then
            local half_width = sqrt(dist_sq)
            local x1 = PLANET_CENTER_X - half_width
            local x2 = PLANET_CENTER_X + half_width

            -- Color based on distance from horizon (lighter at top/horizon)
            local dist_from_horizon = y - HORIZON_Y
            local visible_height = end_y - HORIZON_Y
            local shade = dist_from_horizon / visible_height

            local color
            if shade < 0.15 then
                color = PLANET_COL_LIGHT  -- Bright horizon
            elseif shade < 0.5 then
                color = PLANET_COL_MID    -- Main orange
            else
                color = PLANET_COL_DARK   -- Darker at bottom
            end

            line(x1, y, x2, y, color)
        end
    end

    -- Draw horizon glow line
    local horizon_dy = HORIZON_Y - PLANET_CENTER_Y
    local horizon_dist_sq = PLANET_RADIUS * PLANET_RADIUS - horizon_dy * horizon_dy
    if horizon_dist_sq > 0 then
        local horizon_half = sqrt(horizon_dist_sq)
        line(PLANET_CENTER_X - horizon_half + 5, HORIZON_Y, PLANET_CENTER_X + horizon_half - 5, HORIZON_Y, PLANET_COL_LIGHT)
    end
end

function planet_draw_deposits()
    for deposit in all(planet.spice_deposits) do
        local x, y = planet_angle_to_screen(deposit.angle, deposit.depth)

        -- Only draw if on screen
        if y >= HORIZON_Y and y < SH then
            -- Pulsing glow effect
            local pulse = sin(deposit.pulse * 0.05) * 0.5 + 0.5
            local radius = 3 + pulse * 2

            -- Draw glow layers
            circfill(x, y, radius + 2, PLANET_COL_DARK)
            circfill(x, y, radius, COL_ORANGE)
            circfill(x, y, radius - 1, COL_YELLOW)
        end
    end
end

function planet_draw_rocks()
    for rock in all(planet.rocks) do
        local x, y = planet_angle_to_screen(rock.angle, rock.depth)

        -- Only draw if on screen
        if y >= HORIZON_Y - 5 and y < SH then
            local size = rock.size
            local col = rock.shade == 0 and PLANET_COL_ROCK or COL_DARK_GRAY

            -- Draw rock as simple shapes based on size
            if size == 1 then
                -- Small rock: single oval
                circfill(x, y, 2, col)
                pset(x, y - 1, COL_LIGHT_GRAY)  -- Highlight
            elseif size == 2 then
                -- Medium rock: larger oval with detail
                circfill(x, y, 4, col)
                circfill(x - 1, y - 1, 2, COL_LIGHT_GRAY)  -- Highlight
                pset(x + 2, y + 1, COL_BLACK)  -- Shadow detail
            else
                -- Large rock: irregular shape
                circfill(x, y, 5, col)
                circfill(x + 3, y + 1, 3, col)
                circfill(x - 2, y - 2, 3, COL_LIGHT_GRAY)  -- Highlight
                line(x + 1, y + 3, x + 4, y + 2, COL_BLACK)  -- Shadow
            end
        end
    end
end

-- Convert angle (0-1) to screen coordinates
-- angle: 0 = left edge, 0.5 = center top, 1 = right edge
-- depth: pixels into the planet from surface
function planet_angle_to_screen(angle, depth)
    depth = depth or 0

    -- Planet center is BELOW screen, we see the TOP hemisphere
    -- angle 0 = left edge, 0.5 = top center (closest to us), 1 = right edge
    -- Map angle to the top arc of the circle
    -- Picotron: cos(0)=1 (right), sin(0)=0; cos(0.25)=0, sin(0.25)=1 (down)
    -- cos(0.5)=-1 (left), sin(0.5)=0; cos(0.75)=0, sin(0.75)=-1 (up)
    -- We want: angle 0 -> left, 0.5 -> up (toward horizon), 1 -> right
    -- Map: 0 -> turn 0.5 (left), 0.5 -> turn 0.75 (up), 1 -> turn 0 (right)
    local turn = 0.5 - angle * 0.5

    local surface_radius = PLANET_RADIUS - depth
    local x = PLANET_CENTER_X + cos(turn) * surface_radius
    -- Use NEGATIVE sin to go UP from center (toward visible top hemisphere)
    local y = PLANET_CENTER_Y - abs(sin(turn)) * surface_radius

    return x, y
end

-- Convert screen coordinates to angle (for click detection)
function planet_screen_to_angle(screen_x, screen_y)
    local dx = screen_x - PLANET_CENTER_X
    local dy = screen_y - PLANET_CENTER_Y
    local dist = sqrt(dx * dx + dy * dy)

    -- Check if on planet surface (must be below horizon and within radius)
    if dist > PLANET_RADIUS or screen_y < HORIZON_Y then
        return nil
    end

    -- Convert back from screen to angle
    -- turn = 0.5 - angle * 0.5, so angle = (0.5 - turn) * 2 = 1 - turn * 2
    local turn = atan2(dy, dx)
    local angle = (0.5 - turn) * 2

    -- Clamp to valid range
    angle = mid(0, angle, 1)

    return angle, PLANET_RADIUS - dist
end

-- Check if screen coordinates are on the planet surface
function planet_is_on_surface(screen_x, screen_y)
    -- Must be below horizon (in the visible hemisphere)
    if screen_y < HORIZON_Y then
        return false
    end

    -- Calculate distance from planet center
    local dx = screen_x - PLANET_CENTER_X
    local dy = screen_y - PLANET_CENTER_Y
    local dist = sqrt(dx * dx + dy * dy)

    -- On surface if within planet radius (with small margin for edge clicks)
    return dist <= PLANET_RADIUS + 5
end

-- Find nearest spice deposit to a given angle
function planet_find_nearest_deposit(angle)
    local nearest = nil
    local nearest_dist = 999

    for deposit in all(planet.spice_deposits) do
        local dist = abs(deposit.angle - angle)
        if dist < nearest_dist then
            nearest_dist = dist
            nearest = deposit
        end
    end

    return nearest
end

-- Get a random spice deposit
function planet_get_random_deposit()
    if #planet.spice_deposits == 0 then return nil end
    local idx = flr(rnd(#planet.spice_deposits)) + 1
    return planet.spice_deposits[idx]
end
