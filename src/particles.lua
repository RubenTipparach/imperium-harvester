-- Particle effects system

particles = {
    list = {}
}

function particles_init()
    particles.list = {}
end

function particles_update()
    for i = #particles.list, 1, -1 do
        local p = particles.list[i]

        -- Update position
        p.x += p.vx
        p.y += p.vy

        -- Apply gravity
        p.vy += p.gravity

        -- Decrease life
        p.life -= 1

        -- Remove dead particles
        if p.life <= 0 then
            deli(particles.list, i)
        end
    end
end

function particles_draw()
    for p in all(particles.list) do
        -- Fade color based on life
        local col = p.color

        -- Draw particle
        if p.size <= 1 then
            pset(p.x, p.y, col)
        else
            circfill(p.x, p.y, p.size, col)
        end
    end
end

-- Spawn a burst of particles at a position
function particles_spawn_burst(x, y, opts)
    opts = opts or {}
    local count = opts.count or 5
    local color = opts.color or COL_WHITE
    local speed_min = opts.speed_min or 0.5
    local speed_max = opts.speed_max or 2
    local life = opts.life or 30
    local gravity = opts.gravity or 0
    local size = opts.size or 1

    for i = 1, count do
        local angle = rnd(1) * 6.28318  -- Random direction
        local speed = speed_min + rnd(speed_max - speed_min)

        add(particles.list, {
            x = x,
            y = y,
            vx = cos(angle) * speed,
            vy = sin(angle) * speed,
            color = color,
            life = life + flr(rnd(10)) - 5,  -- Slight variation
            gravity = gravity,
            size = size
        })
    end
end

-- Spawn an explosion effect (larger burst with multiple colors)
function particles_spawn_explosion(x, y, opts)
    opts = opts or {}
    local count = opts.count or 15
    local colors = opts.colors or {COL_RED, COL_ORANGE, COL_YELLOW}
    local size = opts.size or 20
    local life = opts.life or 45

    for i = 1, count do
        local angle = rnd(1) * 6.28318
        local speed = rnd(size / 10) + 1
        local col = colors[flr(rnd(#colors)) + 1]

        add(particles.list, {
            x = x + rnd(6) - 3,
            y = y + rnd(6) - 3,
            vx = cos(angle) * speed,
            vy = sin(angle) * speed,
            color = col,
            life = life + flr(rnd(20)) - 10,
            gravity = 0.02,
            size = flr(rnd(2)) + 1
        })
    end
end

-- Spawn a directional spray of particles
function particles_spawn_spray(x, y, direction, spread, opts)
    opts = opts or {}
    local count = opts.count or 5
    local color = opts.color or COL_WHITE
    local speed_min = opts.speed_min or 1
    local speed_max = opts.speed_max or 3
    local life = opts.life or 20

    for i = 1, count do
        local angle = direction + (rnd(spread) - spread / 2)
        local speed = speed_min + rnd(speed_max - speed_min)

        add(particles.list, {
            x = x,
            y = y,
            vx = cos(angle) * speed,
            vy = sin(angle) * speed,
            color = color,
            life = life,
            gravity = 0.05,
            size = 1
        })
    end
end
