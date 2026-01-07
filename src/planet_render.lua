-- Planet Render System
-- Procedural planet texture generation using offscreen rendering
-- Uses userdata buffers and blit() for efficient drawing

planet_render = {
    texture = nil,          -- Main planet texture buffer
    cloud_layer = nil,      -- Scrolling cloud buffer
    texture_width = 512,    -- Width of planet texture (wider than screen for hemisphere)
    texture_height = 128,   -- Height of planet texture (visible portion)
    cloud_width = 480,
    cloud_height = 48,
    initialized = false,
    current_seed = 0
}

-- Initialize the rendering buffers
function planet_render_init()
    -- Create offscreen buffers
    planet_render.texture = userdata("u8", planet_render.texture_width, planet_render.texture_height)
    planet_render.cloud_layer = userdata("u8", planet_render.cloud_width, planet_render.cloud_height)
    planet_render.initialized = true
end

-- Simple hash-based noise function
-- Returns value 0-1 based on position and seed
function noise2d(x, y, seed)
    seed = seed or 0
    local n = sin(x * 12.9898 + y * 78.233 + seed * 0.1) * 43758.5453
    return n - flr(n)
end

-- Smooth noise with bilinear interpolation
function smooth_noise(x, y, seed)
    local x0 = flr(x)
    local y0 = flr(y)
    local x1 = x0 + 1
    local y1 = y0 + 1

    local fx = x - x0
    local fy = y - y0

    -- Sample four corners
    local n00 = noise2d(x0, y0, seed)
    local n10 = noise2d(x1, y0, seed)
    local n01 = noise2d(x0, y1, seed)
    local n11 = noise2d(x1, y1, seed)

    -- Bilinear interpolation
    local nx0 = n00 * (1 - fx) + n10 * fx
    local nx1 = n01 * (1 - fx) + n11 * fx

    return nx0 * (1 - fy) + nx1 * fy
end

-- Fractal Brownian Motion (fbm) for more natural noise
function fbm(x, y, seed, octaves)
    octaves = octaves or 3
    local val = 0
    local amp = 1
    local freq = 1
    local max_val = 0

    for i = 1, octaves do
        val += smooth_noise(x * freq, y * freq, seed + i * 100) * amp
        max_val += amp
        amp *= 0.5
        freq *= 2
    end

    return val / max_val
end

-- Generate planet texture based on planet definition
function planet_render_generate(planet_def)
    if not planet_render.initialized then
        planet_render_init()
    end

    local visuals = planet_def.visuals
    if not visuals then
        -- Default visuals if not specified
        visuals = {
            seed = planet_def.id * 12345,
            palette = {planet_def.color_dark or COL_BROWN, planet_def.color or COL_ORANGE, COL_TAN, COL_YELLOW},
            noise_scale = 0.04,
            octaves = 3,
            has_clouds = false
        }
    end

    planet_render.current_seed = visuals.seed

    -- Draw to offscreen texture
    set_draw_target(planet_render.texture)
    cls(0)

    local palette = visuals.palette
    local scale = visuals.noise_scale or 0.03
    local octaves = visuals.octaves or 3

    -- Generate noise-based terrain
    for y = 0, planet_render.texture_height - 1 do
        for x = 0, planet_render.texture_width - 1 do
            -- Calculate noise value
            local n = fbm(x * scale, y * scale, visuals.seed, octaves)

            -- Add vertical gradient for depth effect
            -- y=0 is at horizon (should be brighter), y=max is at bottom (darker)
            -- So INVERT: high y = low depth_factor = darker palette colors
            local depth_factor = 1 - (y / planet_render.texture_height)
            n = n * 0.7 + depth_factor * 0.3

            -- Map noise to palette color
            local col_idx = flr(n * #palette) + 1
            col_idx = mid(1, col_idx, #palette)
            local col = palette[col_idx]

            pset(x, y, col)
        end
    end

    -- Add surface details - rocks and craters
    planet_render_add_details(visuals)

    -- Generate clouds if enabled
    if visuals.has_clouds then
        planet_render_generate_clouds(visuals)
    end

    -- Reset draw target
    set_draw_target()
end

-- Add procedural details to the planet surface
function planet_render_add_details(visuals)
    local seed = visuals.seed

    -- Add rocky outcrops
    for i = 1, 30 do
        local rx = noise2d(i, 0, seed + 1000) * planet_render.texture_width
        local ry = noise2d(i, 1, seed + 1000) * planet_render.texture_height
        local size = flr(noise2d(i, 2, seed + 1000) * 4) + 2

        -- Draw rock as darker spot
        local base_col = visuals.palette[1] or COL_BROWN
        circfill(rx, ry, size, base_col)

        -- Highlight
        if size > 2 then
            pset(rx - 1, ry - 1, COL_LIGHT_GRAY)
        end
    end

    -- Add spice veins (bright streaks)
    for i = 1, 15 do
        local sx = noise2d(i, 10, seed + 2000) * planet_render.texture_width
        local sy = noise2d(i, 11, seed + 2000) * planet_render.texture_height
        local len = flr(noise2d(i, 12, seed + 2000) * 20) + 5
        local angle = noise2d(i, 13, seed + 2000)

        -- Draw spice vein
        local ex = sx + cos(angle) * len
        local ey = sy + sin(angle) * len * 0.3
        line(sx, sy, ex, ey, COL_ORANGE)
        line(sx, sy + 1, ex, ey + 1, COL_YELLOW)
    end

    -- Add horizon glow
    for x = 0, planet_render.texture_width - 1 do
        local glow = noise2d(x * 0.1, 0, seed + 500) * 0.3 + 0.7
        if glow > 0.8 then
            pset(x, 0, COL_YELLOW)
            if rnd(1) > 0.5 then
                pset(x, 1, COL_TAN)
            end
        end
    end
end

-- Generate cloud layer texture with noise pattern
function planet_render_generate_clouds(visuals)
    local w = 480 * 2  -- Double width for seamless wrap
    local h = 106      -- Match visible planet height

    planet_render.cloud_layer = userdata("u8", w, h)

    set_draw_target(planet_render.cloud_layer)
    cls(0)  -- Color 0 = transparent

    local seed = visuals.seed + 5000

    -- Generate noise-based cloud texture
    -- White for main cloud, grey for shadow/edges
    for y = 0, h - 1 do
        for x = 0, 479 do
            local n = fbm(x * 0.03, y * 0.05, seed, 2)

            if n > 0.6 then
                -- Core of cloud - white
                pset(x, y, COL_WHITE)
                pset(x + 480, y, COL_WHITE)
            elseif n > 0.55 then
                -- Cloud body - light gray
                pset(x, y, COL_LIGHT_GRAY)
                pset(x + 480, y, COL_LIGHT_GRAY)
            elseif n > 0.5 then
                -- Cloud shadow/edge - darker gray, dithered
                if (x + y) % 2 == 0 then
                    pset(x, y, COL_DARK_GRAY)
                    pset(x + 480, y, COL_DARK_GRAY)
                end
            end
        end
    end

    set_draw_target()
end

-- Draw the planet texture to screen
function planet_render_draw()
    if not planet_render.initialized or not planet_render.texture then
        return false
    end

    local planet_def = campaign_get_current_planet()
    local visuals = planet_def and planet_def.visuals

    -- Planet center is BELOW screen, we see the TOP hemisphere
    -- Draw from horizon down to play area bottom
    local start_y = HORIZON_Y
    local end_y = min(PLAY_AREA_BOTTOM - 1, PLANET_CENTER_Y)
    local visible_height = max(1, end_y - start_y)

    -- Draw horizontal lines from the texture, clipped to hemisphere
    for screen_y = start_y, end_y do
        -- Calculate hemisphere bounds at this Y (top hemisphere, center below)
        local dy = screen_y - PLANET_CENTER_Y  -- This will be negative (above center)
        local dist_sq = PLANET_RADIUS * PLANET_RADIUS - dy * dy

        if dist_sq > 0 then
            local half_width = sqrt(dist_sq)
            local left_edge = PLANET_CENTER_X - half_width
            local draw_width = flr(half_width * 2)

            -- Map screen Y to texture Y (0 to texture_height-1)
            local tex_y = flr((screen_y - start_y) / visible_height * (planet_render.texture_height - 1))

            -- Source X: center the texture horizontally, take the portion matching screen width
            local tex_center = planet_render.texture_width / 2
            local src_x = flr(tex_center - half_width)
            src_x = max(0, src_x)

            -- Blit this scanline
            blit(planet_render.texture, get_draw_target(),
                 src_x, tex_y,              -- source x, y
                 left_edge, screen_y,       -- dest x, y
                 draw_width, 1)             -- width, height
        end
    end

    -- Draw scrolling clouds if planet has them
    if visuals and visuals.has_clouds then
        planet_render_draw_clouds(visuals)
    end

    return true
end

-- Draw scrolling cloud layer with transparency using sspr()
function planet_render_draw_clouds(visuals)
    if not planet_render.cloud_layer then return end

    local cloud_speed = visuals.cloud_speed or 0.3
    local scroll = flr(game.tick * cloud_speed) % 480
    local cloud_h = 106

    -- Planet visible area
    local start_y = HORIZON_Y
    local end_y = min(PLAY_AREA_BOTTOM - 1, PLANET_CENTER_Y)
    local visible_height = max(1, end_y - start_y)

    -- Draw cloud scanlines clipped to hemisphere using sspr for transparency
    -- sspr() respects palt() so color 0 will be transparent by default
    for screen_y = start_y, end_y do
        local dy = screen_y - PLANET_CENTER_Y
        local dist_sq = PLANET_RADIUS * PLANET_RADIUS - dy * dy

        if dist_sq > 0 then
            local half_width = sqrt(dist_sq)
            local left_edge = flr(PLANET_CENTER_X - half_width)
            local draw_width = flr(half_width * 2)

            -- Map screen Y to cloud texture Y
            local tex_y = flr((screen_y - start_y) / visible_height * (cloud_h - 1))

            -- Use sspr to draw this scanline with transparency
            -- sspr(src, sx, sy, sw, sh, dx, dy, [dw, dh])
            sspr(planet_render.cloud_layer, scroll, tex_y, draw_width, 1, left_edge, screen_y)
        end
    end
end

-- Regenerate texture when switching planets
function planet_render_switch_planet(planet_def)
    if planet_def then
        planet_render_generate(planet_def)
    end
end
