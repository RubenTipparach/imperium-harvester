-- Enemy system with wave-based spawning

enemies = {
    list = {},
    next_id = 1,

    -- Wave system
    wave = 0,
    wave_state = "waiting",  -- "waiting", "warning", "active", "cleared"
    wave_timer = 0,
    enemies_to_spawn = 0,
    spawn_timer = 0,

    -- Aerial threats
    missiles = {},
    rebel_fighters = {},
    enemy_bombers = {},  -- NEW: Enemy bombers that target anti-air
    missile_timer = 0,
    fighter_timer = 0,
    bomber_timer = 0,

    -- Threat tracking
    threat_level = 0  -- Increases with waves and kills
}

-- Enemy types (slower initial speeds - upgrades make things faster)
ENEMY_TYPES = {
    rebel = {
        health = 30,
        damage = 5,
        speed = 0.0004,  -- Slowed from 0.001
        attack_speed = 90,  -- Slower attack (was 60)
        bounty = 10,
        color = COL_RED
    },
    raider = {
        health = 50,
        damage = 10,
        speed = 0.0006,  -- Slowed from 0.0015
        attack_speed = 75,  -- Slower attack (was 45)
        bounty = 25,
        color = COL_PINK
    },
    elite = {
        health = 100,
        damage = 20,
        speed = 0.0008,  -- Slowed from 0.002
        attack_speed = 60,  -- Slower attack (was 30)
        bounty = 50,
        color = COL_DARK_PURPLE
    }
}

function enemies_init()
    enemies.list = {}
    enemies.next_id = 1
    enemies.wave = 0
    enemies.wave_state = "waiting"
    enemies.wave_timer = FIRST_WAVE_DELAY
    enemies.enemies_to_spawn = 0
    enemies.spawn_timer = 0
    enemies.missiles = {}
    enemies.rebel_fighters = {}
    enemies.enemy_bombers = {}
    enemies.missile_timer = 600  -- 10 seconds before first missile
    enemies.fighter_timer = 1200  -- 20 seconds before first rebel fighter
    enemies.bomber_timer = 1800  -- 30 seconds before first enemy bomber check
    enemies.threat_level = 0
    enemies.total_kills = 0  -- Track total enemies killed for victory conditions
end

function enemies_update()
    -- Update wave state machine
    enemies_update_waves()

    -- Update individual enemies
    for e in all(enemies.list) do
        enemies_update_one(e)
    end

    -- Update aerial threats
    enemies_update_missiles()
    enemies_update_rebel_fighters()
    enemies_update_enemy_bombers()

    -- Spawn aerial threats based on wave
    enemies_spawn_aerial_threats()

    -- Update threat level (increases with waves)
    enemies.threat_level = enemies.wave * 10 + #enemies.list
end

function enemies_update_waves()
    if enemies.wave_state == "waiting" then
        enemies.wave_timer -= 1
        if enemies.wave_timer <= 0 then
            -- Start warning for next wave
            enemies.wave_state = "warning"
            enemies.wave_timer = WAVE_WARNING_TIME
            enemies.wave += 1
            notifications_spawn_alert("Wave " .. enemies.wave .. " incoming!", COL_RED)
        end

    elseif enemies.wave_state == "warning" then
        enemies.wave_timer -= 1
        if enemies.wave_timer <= 0 then
            -- Start spawning
            enemies.wave_state = "active"
            enemies.enemies_to_spawn = enemies_calc_wave_size(enemies.wave)
            enemies.spawn_timer = 0
        end

    elseif enemies.wave_state == "active" then
        -- Spawn enemies gradually
        if enemies.enemies_to_spawn > 0 then
            enemies.spawn_timer -= 1
            if enemies.spawn_timer <= 0 then
                enemies_spawn_wave_enemy()
                enemies.enemies_to_spawn -= 1
                enemies.spawn_timer = 30  -- Spawn every 0.5 seconds
            end
        end

        -- Check if wave cleared
        if enemies.enemies_to_spawn <= 0 and #enemies.list == 0 then
            enemies.wave_state = "cleared"
            enemies.wave_timer = 60
            notifications_spawn_alert("Wave " .. enemies.wave .. " cleared!", COL_GREEN)

            -- Bonus for clearing wave
            local bonus = enemies.wave * 20
            resources.credits += bonus
            notifications_spawn_float(SW / 2, 100, "+$" .. bonus .. " bonus!", COL_YELLOW)
        end

    elseif enemies.wave_state == "cleared" then
        enemies.wave_timer -= 1
        if enemies.wave_timer <= 0 then
            enemies.wave_state = "waiting"
            enemies.wave_timer = WAVE_BREAK_DURATION
        end
    end
end

function enemies_calc_wave_size(wave)
    local base = BASE_ENEMIES_PER_WAVE
    return flr(base * (ENEMIES_PER_WAVE_SCALING ^ (wave - 1)))
end

function enemies_spawn_wave_enemy()
    -- Determine enemy type based on wave
    local enemy_type = "rebel"
    if enemies.wave >= 5 and rnd(1) < 0.3 then
        enemy_type = "raider"
    end
    if enemies.wave >= 10 and rnd(1) < 0.2 then
        enemy_type = "elite"
    end

    -- Scale health with corruption
    local health_bonus = 1 + (corruption.level / 100) * 0.5

    enemies_spawn(enemy_type, health_bonus)
end

function enemies_spawn(enemy_type, health_multiplier)
    health_multiplier = health_multiplier or 1

    local template = ENEMY_TYPES[enemy_type]

    -- Spawn at random edge of planet (within visible range)
    local side = rnd(1) < 0.5 and ANGLE_MIN or ANGLE_MAX
    local angle = side

    local e = {
        id = enemies.next_id,
        type = enemy_type,
        angle = angle,
        x = 0,
        y = 0,
        target = nil,
        target_angle = 0.5,
        health = template.health * health_multiplier,
        max_health = template.health * health_multiplier,
        damage = template.damage,
        speed = template.speed,
        attack_speed = template.attack_speed,
        attack_timer = 0,
        bounty = template.bounty,
        color = template.color,
        state = "roaming"  -- "roaming", "attacking", "fleeing"
    }
    e.x, e.y = planet_angle_to_screen(e.angle, 8)

    add(enemies.list, e)
    enemies.next_id += 1
end

function enemies_update_one(e)
    if e.state == "roaming" then
        -- Look for harvester to attack
        local target = harvesters_find_nearest(e.angle, 0.3)
        if target then
            e.target = target
            e.state = "attacking"
        else
            -- Move toward center (where base/harvesters are)
            local diff = 0.5 - e.angle
            if abs(diff) > 0.1 then
                local dir = diff > 0 and 1 or -1
                e.angle += dir * e.speed * 0.5
            else
                -- Wander randomly
                e.angle += (rnd(1) - 0.5) * e.speed
            end
            e.angle = mid(ANGLE_MIN, e.angle, ANGLE_MAX)
        end

    elseif e.state == "attacking" then
        -- Check if target still valid
        if not e.target or e.target.health <= 0 then
            e.target = nil
            e.state = "roaming"
            return
        end

        -- Move toward target
        local diff = e.target.angle - e.angle
        if abs(diff) > 0.02 then
            local dir = diff > 0 and 1 or -1
            e.angle += dir * e.speed
            e.angle = mid(ANGLE_MIN, e.angle, ANGLE_MAX)
        else
            -- In range - attack!
            e.attack_timer -= 1
            if e.attack_timer <= 0 then
                combat_attack(e, e.target)
                e.attack_timer = e.attack_speed
            end
        end

    elseif e.state == "fleeing" then
        -- Run away from military
        local flee_dir = e.angle < 0.5 and -1 or 1
        e.angle += flee_dir * e.speed * 2
        e.angle = mid(ANGLE_MIN, e.angle, ANGLE_MAX)

        -- Stop fleeing at edge
        if e.angle <= ANGLE_MIN or e.angle >= ANGLE_MAX then
            e.state = "roaming"
        end
    end

    -- Update screen position
    e.x, e.y = planet_angle_to_screen(e.angle, 8)
end

function enemies_draw()
    for e in all(enemies.list) do
        enemies_draw_one(e)
    end

    -- Draw aerial threats
    enemies_draw_missiles()
    enemies_draw_rebel_fighters()
    enemies_draw_enemy_bombers()
end

function enemies_draw_one(e)
    local x, y = e.x, e.y

    -- Draw enemy based on type
    if e.type == "rebel" then
        -- Small rebel figure
        circfill(x, y - 4, 3, e.color)  -- Head
        line(x, y - 1, x, y + 4, e.color)  -- Body
        line(x - 3, y + 2, x + 3, y + 2, e.color)  -- Arms
        line(x, y + 4, x - 2, y + 8, e.color)  -- Legs
        line(x, y + 4, x + 2, y + 8, e.color)

    elseif e.type == "raider" then
        -- Larger raider with weapon
        circfill(x, y - 5, 4, e.color)
        rectfill(x - 3, y - 1, x + 3, y + 5, e.color)
        -- Weapon
        line(x + 3, y, x + 8, y - 3, COL_LIGHT_GRAY)

    elseif e.type == "elite" then
        -- Elite with armor
        circfill(x, y - 6, 5, e.color)
        rectfill(x - 4, y - 1, x + 4, y + 6, e.color)
        -- Armor plates
        rect(x - 4, y - 1, x + 4, y + 6, COL_LIGHT_GRAY)
        -- Glowing eyes
        pset(x - 2, y - 6, COL_YELLOW)
        pset(x + 2, y - 6, COL_YELLOW)
    end

    -- Health bar
    if e.health < e.max_health then
        local fill = e.health / e.max_health
        local bar_w = 12
        local bar_x = x - bar_w / 2
        local bar_y = y - 14

        rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 2, COL_BLACK)
        local col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
        rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 2, col)
    end
end

function enemies_take_damage(e, amount)
    e.health -= amount

    -- Floating damage number
    notifications_spawn_float(e.x, e.y - 15, "-" .. flr(amount), COL_WHITE)

    if e.health <= 0 then
        enemies_kill(e)
    end
end

function enemies_kill(e)
    -- Explosion
    particles_spawn_explosion(e.x, e.y, {
        count = 10,
        colors = {e.color, COL_ORANGE, COL_YELLOW},
        life = 30
    })

    -- Bounty
    resources.credits += e.bounty
    notifications_spawn_float(e.x, e.y - 25, "+$" .. e.bounty, COL_GREEN)

    -- Track kills for victory conditions
    enemies.total_kills += 1

    del(enemies.list, e)
end

function enemies_find_nearest(angle, max_dist)
    local nearest = nil
    local nearest_dist = max_dist or 999

    for e in all(enemies.list) do
        local dist = abs(e.angle - angle)
        if dist < nearest_dist then
            nearest_dist = dist
            nearest = e
        end
    end

    return nearest
end

function enemies_find_cluster()
    -- Find the position with most enemies nearby (for space laser)
    if #enemies.list == 0 then return nil end

    local best_angle = 0
    local best_count = 0

    for e in all(enemies.list) do
        local count = 0
        for other in all(enemies.list) do
            if abs(e.angle - other.angle) < 0.1 then
                count += 1
            end
        end
        if count > best_count then
            best_count = count
            best_angle = e.angle
        end
    end

    return best_angle, best_count
end

-- ==========================================
-- AERIAL THREATS - Missiles & Rebel Fighters
-- ==========================================

function enemies_spawn_aerial_threats()
    -- Only spawn aerial threats after wave 3
    if enemies.wave < 3 then return end

    -- Missile spawning (starts wave 3)
    enemies.missile_timer -= 1
    if enemies.missile_timer <= 0 then
        -- Spawn chance increases with wave
        if rnd(1) < 0.3 + enemies.wave * 0.05 then
            enemies_spawn_missile()
        end
        -- Cooldown between missiles (shorter as waves progress)
        enemies.missile_timer = max(180, 600 - enemies.wave * 30)
    end

    -- Rebel fighter spawning (starts wave 5)
    if enemies.wave >= 5 then
        enemies.fighter_timer -= 1
        if enemies.fighter_timer <= 0 then
            if rnd(1) < 0.2 + enemies.wave * 0.03 then
                enemies_spawn_rebel_fighter()
            end
            enemies.fighter_timer = max(300, 900 - enemies.wave * 40)
        end
    end

    -- Enemy bomber spawning (requires high instability + threat)
    -- Bombers specifically target anti-air defenses!
    enemies.bomber_timer -= 1
    if enemies.bomber_timer <= 0 then
        -- Calculate combined threat threshold
        local instability = politics and (100 - politics.stability) or 0
        local combined_threat = enemies.threat_level + instability

        -- Spawn bombers when threat+instability exceeds threshold (50+)
        -- AND player has anti-air defenses to target
        if combined_threat >= 50 and #military.anti_air > 0 then
            if rnd(1) < 0.15 + (combined_threat - 50) * 0.005 then
                enemies_spawn_enemy_bomber()
            end
        end
        enemies.bomber_timer = max(600, 1200 - enemies.wave * 30)
    end
end

function enemies_spawn_missile()
    -- Target: base or a harvester
    local target_angle = 0.5  -- Default to base
    local target_type = "base"

    if #harvesters.list > 0 and rnd(1) < 0.6 then
        local h = harvesters.list[flr(rnd(#harvesters.list)) + 1]
        target_angle = h.angle
        target_type = "harvester"
    end

    local target_x, target_y = planet_angle_to_screen(target_angle, 20)

    -- Spawn from edge of screen
    local spawn_side = rnd(1) < 0.5 and -1 or 1
    local m = {
        id = enemies.next_id,
        x = spawn_side < 0 and -20 or SW + 20,
        y = 60 + rnd(40),
        target_x = target_x,
        target_y = target_y,
        target_angle = target_angle,
        target_type = target_type,
        speed = 2 + enemies.wave * 0.1,
        damage = 50 + enemies.wave * 5,
        health = 20,
        max_health = 20,
        trail = {}  -- Smoke trail positions
    }

    add(enemies.missiles, m)
    enemies.next_id += 1

    notifications_spawn_alert("MISSILE INCOMING!", COL_RED)
end

function enemies_spawn_rebel_fighter()
    -- Spawn from edge
    local spawn_side = rnd(1) < 0.5 and -1 or 1
    local f = {
        id = enemies.next_id,
        x = spawn_side < 0 and -30 or SW + 30,
        y = 30 + rnd(50),
        orbit_angle = spawn_side < 0 and 0 or 0.5,
        orbit_speed = 0.002 * spawn_side,  -- Opposite of spawn side
        state = "entering",  -- "entering", "attacking", "fleeing"
        health = 40 + enemies.wave * 3,
        max_health = 40 + enemies.wave * 3,
        damage = 15,
        attack_timer = 60,
        attack_cooldown = 90,
        target = nil,
        flee_timer = 0
    }

    add(enemies.rebel_fighters, f)
    enemies.next_id += 1

    notifications_spawn_alert("ENEMY FIGHTER!", COL_RED)
end

function enemies_update_missiles()
    for i = #enemies.missiles, 1, -1 do
        local m = enemies.missiles[i]

        -- Add to smoke trail
        if game.tick % 3 == 0 then
            add(m.trail, {x = m.x, y = m.y, life = 20})
        end

        -- Update trail
        for j = #m.trail, 1, -1 do
            m.trail[j].life -= 1
            if m.trail[j].life <= 0 then
                deli(m.trail, j)
            end
        end

        -- Move toward target
        local dx = m.target_x - m.x
        local dy = m.target_y - m.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist > 5 then
            m.x += (dx / dist) * m.speed
            m.y += (dy / dist) * m.speed
        else
            -- Hit target!
            enemies_missile_impact(m)
            deli(enemies.missiles, i)
        end

        -- Check if intercepted by player fighters
        if enemies_check_fighter_intercept(m) then
            enemies_missile_destroyed(m)
            deli(enemies.missiles, i)
        end
    end
end

function enemies_missile_impact(m)
    -- Deal damage to target
    if m.target_type == "base" then
        base_take_damage(m.damage)
        notifications_spawn_alert("BASE HIT! -" .. m.damage, COL_RED)
    else
        -- Find harvester near target
        local h = harvesters_find_nearest(m.target_angle, 0.1)
        if h then
            h.health -= m.damage
            if h.health <= 0 then
                harvesters_destroy(h)
                notifications_spawn_alert("Harvester destroyed!", COL_RED)
            else
                notifications_spawn_float(h.x, h.y - 20, "-" .. m.damage, COL_RED)
            end
        end
    end

    -- Impact explosion
    particles_spawn_explosion(m.target_x, m.target_y, {
        count = 20,
        colors = {COL_RED, COL_ORANGE, COL_YELLOW},
        size = 30,
        life = 40
    })
end

function enemies_missile_destroyed(m)
    -- Explosion in air
    particles_spawn_explosion(m.x, m.y, {
        count = 12,
        colors = {COL_ORANGE, COL_YELLOW, COL_WHITE},
        size = 20,
        life = 25
    })
    notifications_spawn_float(m.x, m.y - 15, "INTERCEPTED!", COL_GREEN)

    -- Bonus for interception
    resources.credits += 25
end

function enemies_check_fighter_intercept(m)
    -- Check if any player fighter is close enough to intercept
    for f in all(military.fighters) do
        local dx = f.x - m.x
        local dy = f.y - m.y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < 30 then
            -- Fighter intercepts!
            return true
        end
    end

    -- Bombers can also intercept (less effective range)
    for b in all(military.bombers) do
        local dx = b.x - m.x
        local dy = b.y - m.y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < 20 then
            return true
        end
    end

    return false
end

function enemies_update_rebel_fighters()
    for i = #enemies.rebel_fighters, 1, -1 do
        local f = enemies.rebel_fighters[i]

        if f.state == "entering" then
            -- Fly toward combat zone
            f.orbit_angle += f.orbit_speed
            f.x = PLANET_CENTER_X + cos(f.orbit_angle) * 180
            f.y = 50 + sin(f.orbit_angle) * 30

            -- Once in zone, start attacking
            if f.x > 50 and f.x < SW - 50 then
                f.state = "attacking"
            end

        elseif f.state == "attacking" then
            -- Orbit and attack player aircraft
            f.orbit_angle += f.orbit_speed
            if f.orbit_angle > 1 then f.orbit_angle -= 1 end
            if f.orbit_angle < 0 then f.orbit_angle += 1 end

            f.x = PLANET_CENTER_X + cos(f.orbit_angle) * 160
            f.y = 45 + sin(f.orbit_angle) * 25

            -- Attack timer
            f.attack_timer -= 1
            if f.attack_timer <= 0 then
                -- Find target: player fighter or bomber
                local target = enemies_find_player_aircraft(f)
                if target then
                    enemies_rebel_fighter_attack(f, target)
                end
                f.attack_timer = f.attack_cooldown
            end

            -- Flee after taking damage or being alone for too long
            f.flee_timer += 1
            if f.health < f.max_health * 0.3 or f.flee_timer > 1200 then
                f.state = "fleeing"
            end

        elseif f.state == "fleeing" then
            -- Fly off screen
            local flee_x = f.orbit_speed > 0 and SW + 50 or -50
            local dx = flee_x - f.x
            local dy = -20 - f.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist > 5 then
                f.x += (dx / dist) * 3
                f.y += (dy / dist) * 1
            else
                -- Escaped
                deli(enemies.rebel_fighters, i)
            end
        end

        -- Check if destroyed
        if f.health <= 0 then
            enemies_rebel_fighter_destroyed(f)
            deli(enemies.rebel_fighters, i)
        end
    end

    -- Player fighters attack rebel fighters
    enemies_player_fighters_attack_rebels()
end

function enemies_find_player_aircraft(rebel)
    -- Find closest player fighter or bomber
    local closest = nil
    local closest_dist = 100

    for f in all(military.fighters) do
        local dx = f.x - rebel.x
        local dy = f.y - rebel.y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < closest_dist then
            closest_dist = dist
            closest = {type = "fighter", unit = f}
        end
    end

    for b in all(military.bombers) do
        local dx = b.x - rebel.x
        local dy = b.y - rebel.y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < closest_dist then
            closest_dist = dist
            closest = {type = "bomber", unit = b}
        end
    end

    return closest
end

function enemies_rebel_fighter_attack(rebel, target)
    -- Visual: laser from rebel to target
    line(rebel.x, rebel.y, target.unit.x, target.unit.y, COL_RED)

    -- Deal damage
    if target.type == "fighter" then
        -- Fighters are fragile - instant kill on hit
        notifications_spawn_float(target.unit.x, target.unit.y - 10, "SHOT DOWN!", COL_RED)
        particles_spawn_explosion(target.unit.x, target.unit.y, {
            count = 10,
            colors = {COL_ORANGE, COL_YELLOW, COL_RED},
            size = 15,
            life = 20
        })
        del(military.fighters, target.unit)
    else
        -- Bombers take damage
        target.unit.health -= rebel.damage
        notifications_spawn_float(target.unit.x, target.unit.y - 10, "-" .. rebel.damage, COL_RED)
        if target.unit.health <= 0 then
            target.unit.destroyed = true
            notifications_spawn_alert("Bomber destroyed!", COL_RED)
            particles_spawn_explosion(target.unit.x, target.unit.y, {
                count = 15,
                colors = {COL_ORANGE, COL_YELLOW, COL_RED},
                size = 25,
                life = 30
            })
        end
    end
end

function enemies_player_fighters_attack_rebels()
    -- Player fighters automatically engage rebel fighters
    for f in all(military.fighters) do
        -- Check if close to a rebel fighter
        for rebel in all(enemies.rebel_fighters) do
            local dx = f.x - rebel.x
            local dy = f.y - rebel.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist < 50 then
                -- Attack (use existing attack timer from military.lua)
                -- Just draw line when attacking
                if game.tick % 60 == 0 then
                    rebel.health -= 10
                    line(f.x, f.y, rebel.x, rebel.y, COL_YELLOW)
                    notifications_spawn_float(rebel.x, rebel.y - 10, "-10", COL_WHITE)
                end
            end
        end
    end
end

function enemies_rebel_fighter_destroyed(f)
    particles_spawn_explosion(f.x, f.y, {
        count = 15,
        colors = {COL_RED, COL_ORANGE, COL_YELLOW},
        size = 20,
        life = 30
    })
    notifications_spawn_float(f.x, f.y - 15, "+$50", COL_GREEN)
    resources.credits += 50
end

-- Draw aerial threats
function enemies_draw_missiles()
    for m in all(enemies.missiles) do
        -- Draw smoke trail
        for t in all(m.trail) do
            local alpha = t.life / 20
            pset(t.x, t.y, COL_DARK_GRAY)
        end

        -- Draw missile body
        local dx = m.target_x - m.x
        local dy = m.target_y - m.y
        local dist = sqrt(dx * dx + dy * dy)
        local nx, ny = dx / dist, dy / dist

        -- Missile shape pointing toward target
        line(m.x - nx * 6, m.y - ny * 6, m.x + nx * 4, m.y + ny * 4, COL_LIGHT_GRAY)
        pset(m.x + nx * 4, m.y + ny * 4, COL_RED)  -- Nose
        pset(m.x - nx * 6, m.y - ny * 6, COL_ORANGE)  -- Exhaust

        -- Health bar if damaged
        if m.health < m.max_health then
            local fill = m.health / m.max_health
            rectfill(m.x - 5, m.y - 8, m.x + 5, m.y - 6, COL_BLACK)
            rectfill(m.x - 5, m.y - 8, m.x - 5 + 10 * fill, m.y - 6, COL_RED)
        end
    end
end

function enemies_draw_rebel_fighters()
    for f in all(enemies.rebel_fighters) do
        local x, y = f.x, f.y

        -- Determine facing direction
        local dir = f.orbit_speed > 0 and -1 or 1
        if f.state == "fleeing" then
            dir = f.x < PLANET_CENTER_X and -1 or 1
        end

        -- Body (similar to player fighter but red)
        line(x + dir * 8, y, x - dir * 4, y - 3, COL_RED)
        line(x + dir * 8, y, x - dir * 4, y + 3, COL_RED)
        line(x - dir * 4, y - 3, x - dir * 4, y + 3, COL_RED)

        -- Cockpit (menacing)
        pset(x + dir * 4, y, COL_YELLOW)

        -- Engine
        pset(x - dir * 5, y, COL_ORANGE)

        -- Health bar
        local fill = f.health / f.max_health
        local bar_w = 12
        rectfill(x - bar_w / 2, y - 10, x + bar_w / 2, y - 8, COL_BLACK)
        local col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
        rectfill(x - bar_w / 2, y - 10, x - bar_w / 2 + bar_w * fill, y - 8, col)
    end
end

-- ==========================================
-- ENEMY BOMBERS - Target Anti-Air Defenses
-- ==========================================

function enemies_spawn_enemy_bomber()
    -- Spawn from edge
    local spawn_side = rnd(1) < 0.5 and -1 or 1
    local b = {
        id = enemies.next_id,
        x = spawn_side < 0 and -40 or SW + 40,
        y = 40 + rnd(30),
        state = "approaching",  -- "approaching", "bombing", "fleeing"
        health = 80 + enemies.wave * 5,
        max_health = 80 + enemies.wave * 5,
        damage = 40,  -- Damage per bomb
        target = nil,  -- Anti-air target
        bomb_timer = 0,
        bombs_remaining = 2,
        speed = 1.5
    }

    -- Find anti-air target
    if #military.anti_air > 0 then
        b.target = military.anti_air[flr(rnd(#military.anti_air)) + 1]
    end

    add(enemies.enemy_bombers, b)
    enemies.next_id += 1

    notifications_spawn_alert("ENEMY BOMBER INCOMING!", COL_RED)
end

function enemies_update_enemy_bombers()
    for i = #enemies.enemy_bombers, 1, -1 do
        local b = enemies.enemy_bombers[i]

        if b.state == "approaching" then
            -- Move toward target anti-air
            if b.target and b.target.health > 0 then
                local dx = b.target.x - b.x
                local dy = b.target.y - 30 - b.y  -- Fly above target
                local dist = sqrt(dx * dx + dy * dy)

                if dist > 40 then
                    b.x += (dx / dist) * b.speed
                    b.y += (dy / dist) * b.speed
                else
                    -- In bombing range
                    b.state = "bombing"
                    b.bomb_timer = 30
                end
            else
                -- No target, flee
                b.state = "fleeing"
            end

        elseif b.state == "bombing" then
            -- Drop bombs on anti-air
            b.bomb_timer -= 1
            if b.bomb_timer <= 0 and b.bombs_remaining > 0 then
                -- Drop bomb
                if b.target and b.target.health > 0 then
                    b.target.health -= b.damage
                    notifications_spawn_float(b.target.x, b.target.y - 15, "-" .. b.damage, COL_RED)

                    -- Bomb explosion
                    particles_spawn_explosion(b.target.x, b.target.y, {
                        count = 12,
                        colors = {COL_ORANGE, COL_YELLOW, COL_RED},
                        size = 20,
                        life = 25
                    })
                end

                b.bombs_remaining -= 1
                b.bomb_timer = 45
            end

            if b.bombs_remaining <= 0 then
                b.state = "fleeing"
            end

        elseif b.state == "fleeing" then
            -- Fly off screen
            local flee_x = b.x < PLANET_CENTER_X and -50 or SW + 50
            local dx = flee_x - b.x
            local dy = -30 - b.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist > 5 then
                b.x += (dx / dist) * b.speed * 1.5
                b.y += (dy / dist) * b.speed * 0.5
            else
                -- Escaped
                deli(enemies.enemy_bombers, i)
            end
        end

        -- Check if destroyed (only if not already removed)
        if b.health <= 0 and b.state ~= nil then
            enemies_enemy_bomber_destroyed(b)
            del(enemies.enemy_bombers, b)
        end
    end

    -- Anti-air attacks enemy bombers (handled in military_update_anti_air)
    -- Player fighters can also attack
    enemies_player_fighters_attack_bombers()
end

function enemies_player_fighters_attack_bombers()
    for f in all(military.fighters) do
        for b in all(enemies.enemy_bombers) do
            local dx = f.x - b.x
            local dy = f.y - b.y
            local dist = sqrt(dx * dx + dy * dy)

            if dist < 60 then
                if game.tick % 45 == 0 then
                    b.health -= 15
                    line(f.x, f.y, b.x, b.y, COL_YELLOW)
                    notifications_spawn_float(b.x, b.y - 10, "-15", COL_WHITE)
                end
            end
        end
    end
end

function enemies_enemy_bomber_destroyed(b)
    particles_spawn_explosion(b.x, b.y, {
        count = 20,
        colors = {COL_RED, COL_ORANGE, COL_YELLOW},
        size = 30,
        life = 40
    })
    notifications_spawn_float(b.x, b.y - 20, "+$75", COL_GREEN)
    resources.credits += 75
end

function enemies_draw_enemy_bombers()
    for b in all(enemies.enemy_bombers) do
        local x, y = b.x, b.y

        -- Facing direction based on movement
        local dir = 1
        if b.target then
            dir = b.target.x > x and 1 or -1
        elseif b.state == "fleeing" then
            dir = b.x < PLANET_CENTER_X and -1 or 1
        end

        -- Large bomber body (dark red/maroon)
        rectfill(x - dir * 8, y - 3, x + dir * 12, y + 3, COL_RUST)

        -- Wings
        rectfill(x - 6, y - 8, x + 6, y - 3, COL_RED)
        rectfill(x - 6, y + 3, x + 6, y + 8, COL_RED)

        -- Cockpit
        pset(x + dir * 10, y, COL_YELLOW)
        pset(x + dir * 11, y, COL_ORANGE)

        -- Engine exhaust
        pset(x - dir * 9, y - 1, COL_ORANGE)
        pset(x - dir * 9, y + 1, COL_ORANGE)

        -- Bomb bay indicator when bombing
        if b.state == "bombing" and game.tick % 15 < 8 then
            rectfill(x - 2, y + 3, x + 2, y + 6, COL_YELLOW)
        end

        -- Health bar
        local fill = b.health / b.max_health
        local bar_w = 16
        rectfill(x - bar_w / 2, y - 12, x + bar_w / 2, y - 10, COL_BLACK)
        local col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
        rectfill(x - bar_w / 2, y - 12, x - bar_w / 2 + bar_w * fill, y - 10, col)
    end
end
