-- Military units - mercenaries, soldiers, satellites

military = {
    mercenaries = {},
    soldiers = {},
    satellites = {},
    fighters = {},
    bombers = {},
    space_laser = nil,  -- Single instance superweapon
    anti_air = {},      -- Anti-air defense turrets

    next_id = 1,

    -- Unlocks
    mercenaries_unlocked = true,  -- Start with this available
    soldiers_unlocked = false,
    satellites_unlocked = false,
    fighters_unlocked = false,
    bombers_unlocked = false,
    space_laser_unlocked = false,
    anti_air_unlocked = false,

    -- Unit caps (can be increased via campaign upgrades)
    max_soldiers = 10,
    max_fighters = 5,
    max_bombers = 3,
    max_satellites = 3,
    max_anti_air = 3,

    -- Armor bonus from research
    armor_bonus = 1.0,

    -- Nukes (bought via campaign shop)
    nukes = 0,
    nuke_cooldown = 0
}

function military_init()
    military.mercenaries = {}
    military.soldiers = {}
    military.satellites = {}
    military.fighters = {}
    military.bombers = {}
    military.space_laser = nil
    military.anti_air = {}
    military.next_id = 1
    military.mercenaries_unlocked = true
    military.soldiers_unlocked = false
    military.satellites_unlocked = false
    military.fighters_unlocked = false
    military.bombers_unlocked = false
    military.space_laser_unlocked = false
    military.anti_air_unlocked = false

    -- Reset unit caps to defaults
    military.max_soldiers = 10
    military.max_fighters = 5
    military.max_bombers = 3
    military.max_satellites = 3
    military.max_anti_air = 3
    military.armor_bonus = 1.0

    -- Apply starter nukes from campaign shop
    military.nukes = campaign.shop_items and campaign.shop_items.starter_nukes or 0
    military.nuke_cooldown = 0
end

-- Base center position for military units
local MILITARY_BASE_X = PLANET_CENTER_X
local MILITARY_BASE_Y = HORIZON_Y + 40

-- Assign patrol positions to spread units evenly among harvesters
function military_assign_patrol_positions()
    -- Gather all ground units
    local all_units = {}
    for m in all(military.mercenaries) do add(all_units, m) end
    for s in all(military.soldiers) do add(all_units, s) end

    if #all_units == 0 then return end

    -- Get all harvester positions (or use base + default positions if no harvesters)
    local protect_points = {}

    -- Always include base (screen coordinates)
    add(protect_points, {x = MILITARY_BASE_X, y = MILITARY_BASE_Y})

    -- Add harvester positions (now in screen coordinates)
    for h in all(harvesters.list) do
        add(protect_points, {x = h.x, y = h.y})
    end

    -- Assign units to protect points, distributing evenly
    for i, unit in ipairs(all_units) do
        -- Cycle through protect points
        local point_idx = ((i - 1) % #protect_points) + 1
        local target = protect_points[point_idx]

        -- Add small offset so units don't stack exactly on harvester
        local units_at_point = flr((i - 1) / #protect_points)
        local offset_x = (units_at_point + 1) * 15 * (i % 2 == 0 and 1 or -1)

        unit.patrol_x = target.x + offset_x
        unit.patrol_y = target.y
    end
end

function military_update()
    -- Reassign patrol positions periodically (every 2 seconds)
    if game.tick % 120 == 0 then
        military_assign_patrol_positions()
    end

    -- Update mercenaries
    for i = #military.mercenaries, 1, -1 do
        local m = military.mercenaries[i]
        military_update_ground_unit(m)

        -- Mercenary duration
        m.duration -= 1
        if m.duration <= 0 then
            notifications_spawn_float(m.x, m.y - 10, "Contract ended", COL_LIGHT_GRAY)
            deli(military.mercenaries, i)
        end
    end

    -- Update soldiers
    for i = #military.soldiers, 1, -1 do
        local s = military.soldiers[i]
        military_update_ground_unit(s)

        -- Upkeep cost (every second)
        if game.tick % 60 == 0 then
            if resources.credits >= s.upkeep then
                resources.credits -= s.upkeep
            else
                -- Can't pay - soldier leaves
                s.morale = (s.morale or 100) - 20
                if s.morale <= 0 then
                    notifications_spawn_alert("Soldier deserted!", COL_RED)
                    deli(military.soldiers, i)
                end
            end
        end
    end

    -- Update satellites
    for sat in all(military.satellites) do
        military_update_satellite(sat)
    end

    -- Update fighters
    for f in all(military.fighters) do
        military_update_fighter(f)
    end

    -- Update bombers
    for i = #military.bombers, 1, -1 do
        local b = military.bombers[i]
        military_update_bomber(b)
        -- Remove destroyed bombers
        if b.destroyed then
            deli(military.bombers, i)
        end
    end

    -- Update space laser
    if military.space_laser then
        military_update_space_laser(military.space_laser)
    end

    -- Update anti-air defenses
    for i = #military.anti_air, 1, -1 do
        local aa = military.anti_air[i]
        military_update_anti_air(aa)
        if aa.health <= 0 then
            notifications_spawn_alert("Anti-Air destroyed!", COL_RED)
            particles_spawn_explosion(aa.x, aa.y, {
                count = 15,
                colors = {COL_ORANGE, COL_YELLOW, COL_RED},
                size = 20,
                life = 30
            })
            deli(military.anti_air, i)
        end
    end

    -- Update nuke cooldown
    if military.nuke_cooldown > 0 then
        military.nuke_cooldown -= 1
    end
end

function military_update_anti_air(aa)
    -- Anti-air automatically targets missiles and enemy fighters
    aa.attack_timer -= 1

    if aa.attack_timer <= 0 then
        -- Priority 1: Missiles
        local target_missile = nil
        local closest_dist = 200

        for m in all(enemies.missiles) do
            local dx = m.x - aa.x
            local dy = m.y - aa.y
            local dist = sqrt(dx * dx + dy * dy)
            if dist < closest_dist then
                closest_dist = dist
                target_missile = m
            end
        end

        if target_missile then
            -- Shoot at missile
            target_missile.health -= aa.damage
            aa.attack_timer = aa.attack_speed
            aa.target_x = target_missile.x
            aa.target_y = target_missile.y
            aa.firing = true
            aa.fire_timer = 10

            if target_missile.health <= 0 then
                enemies_missile_destroyed(target_missile)
                del(enemies.missiles, target_missile)
            end
            return
        end

        -- Priority 2: Enemy rebel fighters
        for f in all(enemies.rebel_fighters) do
            local dx = f.x - aa.x
            local dy = f.y - aa.y
            local dist = sqrt(dx * dx + dy * dy)
            if dist < 150 then
                f.health -= aa.damage
                aa.attack_timer = aa.attack_speed
                aa.target_x = f.x
                aa.target_y = f.y
                aa.firing = true
                aa.fire_timer = 10
                notifications_spawn_float(f.x, f.y - 10, "-" .. aa.damage, COL_WHITE)
                return
            end
        end

        -- Priority 3: Enemy bombers (if they exist)
        if enemies.enemy_bombers then
            for b in all(enemies.enemy_bombers) do
                local dx = b.x - aa.x
                local dy = b.y - aa.y
                local dist = sqrt(dx * dx + dy * dy)
                if dist < 180 then
                    b.health -= aa.damage
                    aa.attack_timer = aa.attack_speed
                    aa.target_x = b.x
                    aa.target_y = b.y
                    aa.firing = true
                    aa.fire_timer = 10
                    notifications_spawn_float(b.x, b.y - 10, "-" .. aa.damage, COL_WHITE)
                    return
                end
            end
        end
    end

    -- Update firing animation
    if aa.firing then
        aa.fire_timer -= 1
        if aa.fire_timer <= 0 then
            aa.firing = false
        end
    end
end

function military_update_ground_unit(unit)
    -- Find nearby enemy (now using screen coordinates)
    local enemy = enemies_find_nearest_xy(unit.x, unit.y, unit.patrol_radius or 100)

    if enemy then
        unit.target = enemy

        -- Move toward enemy using screen coordinates
        local dx = enemy.x - unit.x
        local dy = enemy.y - unit.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist > 15 then
            -- Move toward enemy
            local move_speed = unit.speed
            unit.vx = (dx / dist) * move_speed
            unit.vy = (dy / dist) * move_speed

            local new_x = unit.x + unit.vx
            local new_y = unit.y + unit.vy

            -- Stay on planet surface
            if planet_is_on_surface(new_x, new_y) then
                unit.x = new_x
                unit.y = new_y
            end
        else
            -- In range - attack
            unit.attack_timer -= 1
            if unit.attack_timer <= 0 then
                enemies_take_damage(enemy, unit.damage)
                unit.attack_timer = unit.attack_speed

                -- Visual
                particles_spawn_burst(enemy.x, enemy.y, {
                    count = 2,
                    color = COL_YELLOW,
                    speed_max = 2,
                    life = 10
                })
            end
        end
    else
        -- Patrol near assigned position using screen coordinates
        local dx = (unit.patrol_x or unit.x) - unit.x
        local dy = (unit.patrol_y or unit.y) - unit.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist > 20 then
            local move_speed = unit.speed * 0.5
            unit.vx = (dx / dist) * move_speed
            unit.vy = (dy / dist) * move_speed

            local new_x = unit.x + unit.vx
            local new_y = unit.y + unit.vy

            if planet_is_on_surface(new_x, new_y) then
                unit.x = new_x
                unit.y = new_y
            end
        end
    end

    -- Keep within play area
    unit.y = min(unit.y, PLAY_AREA_BOTTOM - 10)

    -- Update facing direction
    if unit.vx and abs(unit.vx) > 0.1 then
        unit.facing = unit.vx > 0 and 1 or -1
    end
end

function military_update_satellite(sat)
    -- Orbit movement
    sat.orbit_angle += sat.orbit_speed
    if sat.orbit_angle > 1 then sat.orbit_angle -= 1 end

    -- Update position (in space, above planet)
    -- Picotron cos/sin use 0-1 range (1 = full rotation)
    sat.x = PLANET_CENTER_X + cos(sat.orbit_angle) * 180
    sat.y = 60 + sin(sat.orbit_angle) * 20

    -- Charge up when not firing
    if not sat.firing and sat.charge < sat.charge_max then
        sat.charge += sat.charge_rate
        if sat.charge >= sat.charge_max then
            sat.charge = sat.charge_max
            sat.ready = true
        end
    end

    -- Firing sequence
    if sat.firing then
        sat.fire_timer -= 1

        if sat.fire_timer <= 0 then
            -- Deal massive damage at target
            combat_deal_damage_at(sat.target_x, sat.target_y, 40, sat.damage, sat)

            -- Big explosion
            particles_spawn_explosion(sat.target_x, sat.target_y, {
                count = 30,
                colors = {COL_WHITE, COL_YELLOW, COL_ORANGE, COL_RED},
                size = 40,
                life = 60
            })

            -- Reset
            sat.firing = false
            sat.beam_active = false
            sat.charge = 0
            sat.ready = false
        end
    end
end

function military_update_fighter(f)
    -- Orbit and attack
    f.orbit_angle += f.orbit_speed
    if f.orbit_angle > 1 then f.orbit_angle -= 1 end
    if f.orbit_angle < 0 then f.orbit_angle += 1 end

    -- Update position
    -- Picotron cos/sin use 0-1 range (1 = full rotation)
    f.x = PLANET_CENTER_X + cos(f.orbit_angle) * 150
    f.y = 40 + sin(f.orbit_angle) * 30

    -- Look for enemies to strafe
    f.attack_timer -= 1
    if f.attack_timer <= 0 and #enemies.list > 0 then
        -- Pick random enemy
        local target = enemies.list[flr(rnd(#enemies.list)) + 1]
        if target then
            enemies_take_damage(target, f.damage)

            -- Strafe visual
            line(f.x, f.y, target.x, target.y, COL_YELLOW)
            f.attack_timer = f.attack_speed
        end
    end
end

function military_update_bomber(b)
    -- State machine: orbiting -> diving -> bombing -> climbing
    if b.state == "orbiting" then
        -- Orbit at high altitude
        b.orbit_angle += b.orbit_speed
        if b.orbit_angle > 1 then b.orbit_angle -= 1 end
        if b.orbit_angle < 0 then b.orbit_angle += 1 end

        b.x = PLANET_CENTER_X + cos(b.orbit_angle) * 200
        b.y = 50 + sin(b.orbit_angle) * 25

        -- Check for bombing run
        b.run_cooldown -= 1
        if b.run_cooldown <= 0 and #enemies.list > 0 then
            -- Find enemy cluster to bomb
            local target_angle, count = enemies_find_cluster()
            if target_angle and count >= 1 then
                b.target_angle = target_angle
                b.target_x, b.target_y = planet_angle_to_screen(target_angle, 30)
                b.state = "diving"
                b.bombs_remaining = b.bombs_per_run
            end
        end

    elseif b.state == "diving" then
        -- Dive toward target
        local dx = b.target_x - b.x
        local dy = b.target_y - b.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist < 20 then
            b.state = "bombing"
            b.bomb_timer = 15  -- Time between bombs
        else
            -- Move toward target
            b.x += (dx / dist) * b.dive_speed
            b.y += (dy / dist) * b.dive_speed
        end

    elseif b.state == "bombing" then
        -- Drop bombs
        b.bomb_timer -= 1
        if b.bomb_timer <= 0 and b.bombs_remaining > 0 then
            -- Drop a bomb
            local bomb_x = b.x + rnd(20) - 10
            local bomb_y = b.y + 10

            -- Deal AoE damage
            combat_deal_damage_at(bomb_x, bomb_y, 30, b.damage, b)

            -- Visual explosion
            particles_spawn_explosion(bomb_x, bomb_y, {
                count = 15,
                colors = {COL_ORANGE, COL_YELLOW, COL_RED},
                size = 25,
                life = 30
            })

            notifications_spawn_float(bomb_x, bomb_y - 20, "BOOM!", COL_ORANGE)

            b.bombs_remaining -= 1
            b.bomb_timer = 15
        end

        if b.bombs_remaining <= 0 then
            b.state = "climbing"
        end

    elseif b.state == "climbing" then
        -- Climb back to orbit altitude
        local target_y = 50 + sin(b.orbit_angle) * 25
        local target_x = PLANET_CENTER_X + cos(b.orbit_angle) * 200

        local dx = target_x - b.x
        local dy = target_y - b.y
        local dist = sqrt(dx * dx + dy * dy)

        if dist < 10 then
            b.state = "orbiting"
            b.run_cooldown = b.run_cooldown_max
        else
            b.x += (dx / dist) * b.climb_speed
            b.y += (dy / dist) * b.climb_speed
        end
    end
end

function military_update_space_laser(laser)
    -- State machine: charging -> ready -> targeting -> firing -> cooldown
    if laser.state == "charging" then
        laser.charge += laser.charge_rate
        if laser.charge >= laser.charge_max then
            laser.charge = laser.charge_max
            laser.state = "ready"
            notifications_spawn_alert("ORBITAL LASER READY!", COL_YELLOW)
        end

    elseif laser.state == "ready" then
        -- Wait for player to fire (via button) or auto-fire if many enemies
        if #enemies.list >= 8 then
            -- Auto-target largest cluster
            local target_angle, count = enemies_find_cluster()
            if target_angle and count >= 4 then
                laser.target_x, laser.target_y = planet_angle_to_screen(target_angle, 30)
                laser.state = "targeting"
                laser.target_timer = 60  -- 1 second targeting lock
                notifications_spawn_alert("TARGETING...", COL_RED)
            end
        end

    elseif laser.state == "targeting" then
        -- Targeting countdown
        laser.target_timer -= 1
        if laser.target_timer <= 0 then
            laser.state = "firing"
            laser.beam_timer = laser.beam_duration
            notifications_spawn_alert("FIRING ORBITAL LASER!", COL_WHITE)
        end

    elseif laser.state == "firing" then
        -- Active beam - deal continuous damage
        laser.beam_timer -= 1

        -- Deal damage every few frames
        if laser.beam_timer % 5 == 0 then
            combat_deal_damage_at(laser.target_x, laser.target_y, laser.radius, laser.damage_per_tick, laser)
        end

        -- Visual effects
        if laser.beam_timer % 10 == 0 then
            particles_spawn_explosion(laser.target_x + rnd(40) - 20, laser.target_y + rnd(20) - 10, {
                count = 8,
                colors = {COL_WHITE, COL_SKY, COL_BLUE},
                size = 20,
                life = 20
            })
        end

        if laser.beam_timer <= 0 then
            laser.state = "cooldown"
            laser.cooldown_timer = laser.cooldown_max
            laser.charge = 0
        end

    elseif laser.state == "cooldown" then
        laser.cooldown_timer -= 1
        if laser.cooldown_timer <= 0 then
            laser.state = "charging"
        end
    end

    -- Update orbital position
    laser.orbit_angle += laser.orbit_speed
    if laser.orbit_angle > 1 then laser.orbit_angle -= 1 end
    laser.x = PLANET_CENTER_X + cos(laser.orbit_angle) * 220
    laser.y = 30 + sin(laser.orbit_angle) * 15
end

function military_draw()
    -- Draw mercenaries
    for m in all(military.mercenaries) do
        military_draw_ground_unit(m, COL_GREEN)
    end

    -- Draw soldiers
    for s in all(military.soldiers) do
        military_draw_ground_unit(s, COL_BLUE)
    end

    -- Draw satellites
    for sat in all(military.satellites) do
        military_draw_satellite(sat)
    end

    -- Draw fighters
    for f in all(military.fighters) do
        military_draw_fighter(f)
    end

    -- Draw bombers
    for b in all(military.bombers) do
        military_draw_bomber(b)
    end

    -- Draw space laser
    if military.space_laser then
        military_draw_space_laser(military.space_laser)
    end

    -- Draw anti-air defenses
    for aa in all(military.anti_air) do
        military_draw_anti_air(aa)
    end
end

function military_draw_anti_air(aa)
    local x, y = aa.x, aa.y

    -- Base platform
    rectfill(x - 8, y, x + 8, y + 6, COL_DARK_GRAY)

    -- Turret body
    rectfill(x - 4, y - 6, x + 4, y, COL_LIGHT_GRAY)

    -- Gun barrels (twin barrels)
    rectfill(x - 6, y - 10, x - 3, y - 4, COL_DARK_GRAY)
    rectfill(x + 3, y - 10, x + 6, y - 4, COL_DARK_GRAY)

    -- Radar dish
    circfill(x, y - 4, 2, COL_GREEN)

    -- Firing effect
    if aa.firing then
        -- Tracer lines to target
        line(x - 4, y - 10, aa.target_x, aa.target_y, COL_YELLOW)
        line(x + 4, y - 10, aa.target_x, aa.target_y, COL_YELLOW)

        -- Muzzle flash
        circfill(x - 4, y - 11, 2, COL_ORANGE)
        circfill(x + 4, y - 11, 2, COL_ORANGE)
    end

    -- Health bar
    local fill = aa.health / aa.max_health
    local bar_w = 16
    local bar_x = x - bar_w / 2
    local bar_y = y + 8
    rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 2, COL_BLACK)
    local health_col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
    rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 2, health_col)
end

function military_draw_ground_unit(unit, color)
    local x, y = unit.x, unit.y

    -- Body
    circfill(x, y - 4, 3, color)
    rectfill(x - 2, y - 1, x + 2, y + 4, color)

    -- Weapon (use facing direction)
    local weapon_dir = unit.facing or 1
    line(x, y, x + weapon_dir * 6, y - 2, COL_LIGHT_GRAY)

    -- Health bar (always show)
    local fill = unit.health / unit.max_health
    local bar_w = 10
    local bar_x = x - bar_w / 2
    local bar_y = y - 10

    rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 2, COL_BLACK)
    local health_col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
    rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 2, health_col)

    -- Duration bar for mercenaries
    if unit.duration then
        local dur_fill = unit.duration / MERCENARY_DURATION
        local dur_bar_y = y - 13

        rectfill(bar_x, dur_bar_y, bar_x + bar_w, dur_bar_y + 2, COL_BLACK)
        rectfill(bar_x, dur_bar_y, bar_x + bar_w * dur_fill, dur_bar_y + 2, COL_YELLOW)
    end
end

function military_draw_satellite(sat)
    local x, y = sat.x, sat.y

    -- Satellite body
    rectfill(x - 4, y - 2, x + 4, y + 2, COL_LIGHT_GRAY)

    -- Solar panels
    rectfill(x - 12, y - 1, x - 5, y + 1, COL_BLUE)
    rectfill(x + 5, y - 1, x + 12, y + 1, COL_BLUE)

    -- Charge indicator
    local charge_fill = sat.charge / sat.charge_max
    rectfill(x - 3, y + 4, x + 3, y + 6, COL_BLACK)
    local charge_col = sat.ready and COL_GREEN or COL_ORANGE
    rectfill(x - 3, y + 4, x - 3 + 6 * charge_fill, y + 6, charge_col)

    -- Ready indicator
    if sat.ready then
        circfill(x, y - 5, 2, COL_GREEN)
    end

    -- Beam when firing
    if sat.beam_active then
        -- Draw beam from satellite to target
        line(x, y + 2, sat.target_x, sat.target_y, COL_WHITE)
        line(x - 1, y + 2, sat.target_x - 1, sat.target_y, COL_YELLOW)
        line(x + 1, y + 2, sat.target_x + 1, sat.target_y, COL_YELLOW)

        -- Impact glow
        circfill(sat.target_x, sat.target_y, 10 + rnd(5), COL_YELLOW)
        circfill(sat.target_x, sat.target_y, 5 + rnd(3), COL_WHITE)
    end
end

function military_draw_fighter(f)
    local x, y = f.x, f.y

    -- Determine facing direction based on orbit speed sign
    -- Positive orbit_speed = moving counter-clockwise (right side moving up, left moving down)
    -- At angles 0-0.5 (right half), positive speed means moving up (face left-ish)
    -- At angles 0.5-1 (left half), positive speed means moving down (face right-ish)
    -- Simpler: just use the sign of orbit_speed directly
    -- Positive = counter-clockwise, so on right side of orbit face "up/left"
    -- The x velocity is: dx/dt = -sin(angle) * speed * radius
    -- For Picotron sin(0-1), at angle 0.25 (right), sin=1, so vx = -speed*150
    -- If speed > 0, vx < 0 (moving left). If speed < 0, vx > 0 (moving right)
    local dir = f.orbit_speed < 0 and 1 or -1

    -- Body (triangle pointing in movement direction)
    line(x + dir * 8, y, x - dir * 4, y - 3, COL_LIGHT_GRAY)
    line(x + dir * 8, y, x - dir * 4, y + 3, COL_LIGHT_GRAY)
    line(x - dir * 4, y - 3, x - dir * 4, y + 3, COL_LIGHT_GRAY)

    -- Cockpit
    pset(x + dir * 4, y, COL_BLUE)

    -- Engine glow
    pset(x - dir * 5, y, COL_ORANGE)
end

function military_draw_bomber(b)
    local x, y = b.x, b.y

    -- Calculate facing direction based on state
    local dir = 1
    if b.state == "diving" or b.state == "bombing" then
        -- Face toward target
        dir = b.target_x > x and 1 or -1
    elseif b.state == "climbing" then
        -- Face toward orbit position
        local target_x = PLANET_CENTER_X + cos(b.orbit_angle) * 200
        dir = target_x > x and 1 or -1
    else
        -- Orbiting: use orbit speed sign (same logic as fighter)
        dir = b.orbit_speed < 0 and 1 or -1
    end

    -- Larger body than fighter (bomber is heavier)
    -- Main fuselage
    rectfill(x - dir * 6, y - 2, x + dir * 10, y + 2, COL_DARK_GRAY)

    -- Wings
    rectfill(x - 4, y - 6, x + 4, y - 2, COL_LIGHT_GRAY)
    rectfill(x - 4, y + 2, x + 4, y + 6, COL_LIGHT_GRAY)

    -- Cockpit
    pset(x + dir * 8, y, COL_BLUE)
    pset(x + dir * 9, y, COL_SKY)

    -- Engine glow
    pset(x - dir * 7, y - 1, COL_ORANGE)
    pset(x - dir * 7, y + 1, COL_ORANGE)

    -- Bomb bay indicator when diving/bombing
    if b.state == "diving" or b.state == "bombing" then
        pset(x, y + 3, COL_RED)
        if b.state == "bombing" and game.tick % 10 < 5 then
            -- Flashing bomb bay
            rectfill(x - 2, y + 2, x + 2, y + 4, COL_YELLOW)
        end
    end

    -- Health bar
    local fill = b.health / b.max_health
    local bar_w = 14
    local bar_x = x - bar_w / 2
    local bar_y = y - 10
    rectfill(bar_x, bar_y, bar_x + bar_w, bar_y + 2, COL_BLACK)
    local health_col = fill > 0.5 and COL_GREEN or (fill > 0.25 and COL_YELLOW or COL_RED)
    rectfill(bar_x, bar_y, bar_x + bar_w * fill, bar_y + 2, health_col)
end

function military_draw_space_laser(laser)
    local x, y = laser.x, laser.y

    -- Large orbital platform
    -- Main body
    rectfill(x - 8, y - 3, x + 8, y + 3, COL_DARK_GRAY)

    -- Solar arrays (larger than satellites)
    rectfill(x - 20, y - 2, x - 9, y + 2, COL_BLUE)
    rectfill(x + 9, y - 2, x + 20, y + 2, COL_BLUE)

    -- Central weapon
    rectfill(x - 2, y + 3, x + 2, y + 8, COL_LIGHT_GRAY)

    -- Charge indicator (larger)
    local charge_fill = laser.charge / laser.charge_max
    rectfill(x - 6, y + 10, x + 6, y + 13, COL_BLACK)

    local charge_col = COL_DARK_GRAY
    if laser.state == "ready" then
        charge_col = COL_GREEN
    elseif laser.state == "targeting" then
        charge_col = COL_YELLOW
    elseif laser.state == "firing" then
        charge_col = COL_RED
    elseif laser.state == "charging" then
        charge_col = COL_ORANGE
    end
    rectfill(x - 6, y + 10, x - 6 + 12 * charge_fill, y + 13, charge_col)

    -- State indicators
    if laser.state == "ready" then
        -- Pulsing ready indicator
        if game.tick % 30 < 15 then
            circfill(x, y - 6, 3, COL_GREEN)
        end
    elseif laser.state == "targeting" then
        -- Targeting reticle on ground
        local tx, ty = laser.target_x, laser.target_y
        circ(tx, ty, 15 + sin(game.tick * 0.1) * 5, COL_RED)
        line(tx - 20, ty, tx + 20, ty, COL_RED)
        line(tx, ty - 20, tx, ty + 20, COL_RED)
    elseif laser.state == "firing" then
        -- MASSIVE beam effect
        local tx, ty = laser.target_x, laser.target_y

        -- Multiple beam lines for thickness
        for i = -3, 3 do
            line(x + i, y + 8, tx + i, ty, COL_WHITE)
        end
        for i = -2, 2 do
            line(x + i, y + 8, tx + i, ty, COL_SKY)
        end
        line(x, y + 8, tx, ty, COL_BLUE)

        -- Impact zone
        local radius = 20 + rnd(10)
        circfill(tx, ty, radius, COL_WHITE)
        circfill(tx, ty, radius * 0.7, COL_SKY)
        circfill(tx, ty, radius * 0.4, COL_BLUE)

        -- Screen shake effect (simulated with random offset drawing)
        -- The actual shake would need to be in the main draw loop
    elseif laser.state == "cooldown" then
        -- Cooling indicator
        local cool_fill = 1 - (laser.cooldown_timer / laser.cooldown_max)
        rectfill(x - 6, y - 8, x + 6, y - 6, COL_BLACK)
        rectfill(x - 6, y - 8, x - 6 + 12 * cool_fill, y - 6, COL_TEAL)
    end
end

-- PURCHASE FUNCTIONS

function military_hire_mercenary()
    if #military.mercenaries >= base.max_mercenaries then
        notifications_spawn_alert("Max mercenaries!", COL_RED)
        return false
    end

    if not resources_spend_credits(MERCENARY_COST) then
        notifications_spawn_alert("Need $" .. MERCENARY_COST, COL_RED)
        return false
    end

    -- Spawn near base with slight random offset
    local spawn_x = MILITARY_BASE_X + rnd(40) - 20
    local spawn_y = MILITARY_BASE_Y + rnd(20) - 10

    local m = {
        id = military.next_id,
        x = spawn_x,
        y = spawn_y,
        vx = 0,
        vy = 0,
        patrol_x = spawn_x,
        patrol_y = spawn_y,
        patrol_radius = 100,  -- Pixels now, not angle
        speed = 1.2,  -- Pixels per frame
        damage = 15,
        attack_speed = 60,
        attack_timer = 0,
        health = 50,
        max_health = 50,
        duration = MERCENARY_DURATION,
        target = nil,
        facing = 1
    }

    add(military.mercenaries, m)
    military.next_id += 1

    -- Reassign patrol positions to include new unit
    military_assign_patrol_positions()

    notifications_spawn_alert("Mercenary hired!", COL_GREEN)
    return true
end

function military_train_soldier()
    if not military.soldiers_unlocked then
        notifications_spawn_alert("Research Barracks first!", COL_RED)
        return false
    end

    if #military.soldiers >= base.max_soldiers then
        notifications_spawn_alert("Max soldiers!", COL_RED)
        return false
    end

    if not resources_spend_credits(SOLDIER_COST) then
        notifications_spawn_alert("Need $" .. SOLDIER_COST, COL_RED)
        return false
    end

    -- Spawn near base with slight random offset
    local spawn_x = MILITARY_BASE_X + rnd(40) - 20
    local spawn_y = MILITARY_BASE_Y + rnd(20) - 10

    local s = {
        id = military.next_id,
        x = spawn_x,
        y = spawn_y,
        vx = 0,
        vy = 0,
        patrol_x = spawn_x,
        patrol_y = spawn_y,
        patrol_radius = 120,  -- Pixels now, not angle
        speed = 1.5,  -- Pixels per frame (faster than mercs)
        damage = 25,
        attack_speed = 45,
        attack_timer = 0,
        health = 100,
        max_health = 100,
        upkeep = SOLDIER_UPKEEP,
        morale = 100,
        target = nil,
        facing = 1
    }

    add(military.soldiers, s)
    military.next_id += 1

    -- Reassign patrol positions to include new unit
    military_assign_patrol_positions()

    notifications_spawn_alert("Soldier trained!", COL_GREEN)
    return true
end

function military_get_satellite_cost()
    return SATELLITE_COST  -- No scaling, just base cost
end

function military_build_satellite()
    if not military.satellites_unlocked then
        notifications_spawn_alert("Research Orbital Platform first!", COL_RED)
        return false
    end

    if #military.satellites >= military.max_satellites then
        notifications_spawn_alert("Max satellites! (" .. military.max_satellites .. ")", COL_RED)
        return false
    end

    local cost = military_get_satellite_cost()

    if not resources_spend_credits(cost) then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    local sat = {
        id = military.next_id,
        orbit_angle = rnd(1),
        orbit_speed = 0.0004,  -- Slowed from 0.001
        x = 0, y = 0,
        charge = 0,
        charge_max = 100,
        charge_rate = 0.15,  -- Slower charge (was 0.2)
        damage = 500,
        ready = false,
        firing = false,
        beam_active = false,
        fire_timer = 0,
        target_x = 0,
        target_y = 0
    }

    add(military.satellites, sat)
    military.next_id += 1

    notifications_spawn_alert("Satellite deployed!", COL_GREEN)
    return true
end

function military_fire_satellite()
    -- Find ready satellite
    for sat in all(military.satellites) do
        if sat.ready and not sat.firing then
            -- Auto-target enemy cluster
            local target_angle, count = enemies_find_cluster()
            if target_angle then
                sat.target_x, sat.target_y = planet_angle_to_screen(target_angle, 20)
                sat.firing = true
                sat.beam_active = true
                sat.fire_timer = 30  -- 0.5 second beam
                sat.ready = false

                notifications_spawn_alert("ORBITAL STRIKE!", COL_YELLOW)
                return true
            else
                notifications_spawn_alert("No targets!", COL_RED)
                return false
            end
        end
    end

    notifications_spawn_alert("No satellite ready!", COL_RED)
    return false
end

function military_get_fighter_cost()
    return flr(FIGHTER_COST * (FIGHTER_COST_SCALING ^ #military.fighters))
end

function military_build_fighter()
    if not military.fighters_unlocked then
        notifications_spawn_alert("Research Hangar first!", COL_RED)
        return false
    end

    if #military.fighters >= military.max_fighters then
        notifications_spawn_alert("Max fighters! (" .. military.max_fighters .. ")", COL_RED)
        return false
    end

    local cost = military_get_fighter_cost()

    if not resources_spend_credits(cost) then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    local f = {
        id = military.next_id,
        orbit_angle = rnd(1),
        orbit_speed = 0.002 * (rnd(1) < 0.5 and 1 or -1),  -- Slowed from 0.005
        x = 0, y = 0,
        damage = 20,
        attack_speed = 120,  -- Slower attack (was 90)
        attack_timer = flr(rnd(120))
    }

    add(military.fighters, f)
    military.next_id += 1

    notifications_spawn_alert("Fighter launched!", COL_GREEN)
    return true
end

function military_get_bomber_cost()
    return flr(BOMBER_COST * (BOMBER_COST_SCALING ^ #military.bombers))
end

function military_build_bomber()
    if not military.bombers_unlocked then
        notifications_spawn_alert("Research Bomber Hangar first!", COL_RED)
        return false
    end

    if #military.bombers >= military.max_bombers then
        notifications_spawn_alert("Max bombers! (" .. military.max_bombers .. ")", COL_RED)
        return false
    end

    local cost = military_get_bomber_cost()

    if not resources_spend_credits(cost) then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    local b = {
        id = military.next_id,
        orbit_angle = rnd(1),
        orbit_speed = 0.0015 * (rnd(1) < 0.5 and 1 or -1),
        x = 0, y = 0,
        state = "orbiting",
        health = 150,
        max_health = 150,
        damage = 100,
        bombs_per_run = 3,
        bombs_remaining = 0,
        bomb_timer = 0,
        dive_speed = 3,
        climb_speed = 2,
        run_cooldown = 300,  -- 5 seconds before first run
        run_cooldown_max = 600,  -- 10 seconds between runs
        target_angle = 0,
        target_x = 0,
        target_y = 0,
        destroyed = false
    }

    -- Set initial position
    b.x = PLANET_CENTER_X + cos(b.orbit_angle) * 200
    b.y = 50 + sin(b.orbit_angle) * 25

    add(military.bombers, b)
    military.next_id += 1

    notifications_spawn_alert("Bomber deployed!", COL_GREEN)
    return true
end

function military_build_space_laser()
    if not military.space_laser_unlocked then
        notifications_spawn_alert("Research Orbital Laser first!", COL_RED)
        return false
    end

    if military.space_laser then
        notifications_spawn_alert("Already have orbital laser!", COL_YELLOW)
        return false
    end

    local cost = SPACE_LASER_COST

    if not resources_spend_credits(cost) then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    military.space_laser = {
        id = military.next_id,
        orbit_angle = 0.25,
        orbit_speed = 0.0003,
        x = 0, y = 0,
        state = "charging",
        charge = 0,
        charge_max = 100,
        charge_rate = 0.05,  -- ~33 seconds to charge
        damage_per_tick = 150,  -- Damage per hit during beam
        radius = 80,  -- Large AoE
        beam_duration = 90,  -- 1.5 seconds of beam
        beam_timer = 0,
        cooldown_max = 3600,  -- 60 seconds cooldown
        cooldown_timer = 0,
        target_x = 0,
        target_y = 0,
        target_timer = 0
    }

    -- Set initial position
    military.space_laser.x = PLANET_CENTER_X + cos(military.space_laser.orbit_angle) * 220
    military.space_laser.y = 30 + sin(military.space_laser.orbit_angle) * 15

    military.next_id += 1

    notifications_spawn_alert("ORBITAL LASER DEPLOYED!", COL_YELLOW)
    return true
end

function military_fire_space_laser()
    local laser = military.space_laser
    if not laser then
        notifications_spawn_alert("No orbital laser!", COL_RED)
        return false
    end

    if laser.state ~= "ready" then
        if laser.state == "charging" then
            local pct = flr(laser.charge / laser.charge_max * 100)
            notifications_spawn_alert("Charging: " .. pct .. "%", COL_YELLOW)
        elseif laser.state == "cooldown" then
            local secs = flr(laser.cooldown_timer / 60)
            notifications_spawn_alert("Cooldown: " .. secs .. "s", COL_YELLOW)
        else
            notifications_spawn_alert("Laser busy!", COL_RED)
        end
        return false
    end

    -- Find best target
    local target_angle, count = enemies_find_cluster()
    if not target_angle or count < 1 then
        notifications_spawn_alert("No targets!", COL_RED)
        return false
    end

    laser.target_x, laser.target_y = planet_angle_to_screen(target_angle, 30)
    laser.state = "targeting"
    laser.target_timer = 60

    notifications_spawn_alert("TARGETING ACQUIRED!", COL_RED)
    return true
end

-- ==========================================
-- ANTI-AIR DEFENSE SYSTEM
-- ==========================================

ANTI_AIR_COST = 3000

function military_get_anti_air_cost()
    return flr(ANTI_AIR_COST * (1.4 ^ #military.anti_air))
end

function military_build_anti_air()
    if not military.anti_air_unlocked then
        notifications_spawn_alert("Research Anti-Air first!", COL_RED)
        return false
    end

    if #military.anti_air >= military.max_anti_air then
        notifications_spawn_alert("Max anti-air! (" .. military.max_anti_air .. ")", COL_RED)
        return false
    end

    local cost = military_get_anti_air_cost()

    if not resources_spend_credits(cost) then
        notifications_spawn_alert("Need $" .. cost, COL_RED)
        return false
    end

    -- Place anti-air at strategic positions along the horizon
    local positions = {0.25, 0.5, 0.75}  -- Left, center, right
    local pos_idx = (#military.anti_air % 3) + 1
    local angle = positions[pos_idx]

    local x, y = planet_angle_to_screen(angle, 0)

    local aa = {
        id = military.next_id,
        x = x,
        y = y - 5,  -- Slightly above surface
        angle = angle,
        health = 200,
        max_health = 200,
        damage = 15,
        attack_speed = 30,  -- Fast attack rate
        attack_timer = 0,
        firing = false,
        fire_timer = 0,
        target_x = 0,
        target_y = 0
    }

    add(military.anti_air, aa)
    military.next_id += 1

    notifications_spawn_alert("Anti-Air deployed!", COL_GREEN)
    return true
end

-- ==========================================
-- NUKE SYSTEM
-- ==========================================

NUKE_COOLDOWN = 600  -- 10 seconds between nukes
NUKE_DAMAGE = 500
NUKE_RADIUS = 100

function military_fire_nuke()
    if military.nukes <= 0 then
        notifications_spawn_alert("No nukes available!", COL_RED)
        return false
    end

    if military.nuke_cooldown > 0 then
        local secs = flr(military.nuke_cooldown / 60)
        notifications_spawn_alert("Nuke cooldown: " .. secs .. "s", COL_YELLOW)
        return false
    end

    -- Find best target cluster
    local target_angle, count = enemies_find_cluster()
    if not target_angle then
        -- No enemies? Target center anyway
        target_angle = 0.5
    end

    local target_x, target_y = planet_angle_to_screen(target_angle, 30)

    -- Launch nuke!
    military.nukes -= 1
    military.nuke_cooldown = NUKE_COOLDOWN

    -- Massive AoE damage
    combat_deal_damage_at(target_x, target_y, NUKE_RADIUS, NUKE_DAMAGE, nil)

    -- Epic explosion effect
    particles_spawn_explosion(target_x, target_y, {
        count = 60,
        colors = {COL_WHITE, COL_YELLOW, COL_ORANGE, COL_RED},
        size = 80,
        life = 90
    })

    -- Secondary explosions
    for i = 1, 5 do
        local ox = target_x + rnd(60) - 30
        local oy = target_y + rnd(40) - 20
        particles_spawn_explosion(ox, oy, {
            count = 20,
            colors = {COL_ORANGE, COL_YELLOW, COL_RED},
            size = 40,
            life = 60
        })
    end

    -- Screen shake
    game.screen_shake = 20

    notifications_spawn_alert("NUCLEAR STRIKE!", COL_WHITE)
    notifications_spawn_float(target_x, target_y - 40, "BOOM!", COL_YELLOW)

    return true
end

function military_get_nuke_count()
    return military.nukes
end

function military_add_nukes(count)
    military.nukes += count
end

-- ==========================================
-- FREE SPAWN FUNCTIONS (for campaign shop)
-- ==========================================

function military_add_soldier_free()
    local spawn_x = MILITARY_BASE_X + rnd(40) - 20
    local spawn_y = MILITARY_BASE_Y + rnd(20) - 10

    local s = {
        id = military.next_id,
        x = spawn_x,
        y = spawn_y,
        vx = 0,
        vy = 0,
        patrol_x = spawn_x,
        patrol_y = spawn_y,
        patrol_radius = 120,
        speed = 1.5,
        damage = 25,
        attack_speed = 45,
        attack_timer = 0,
        health = 100,
        max_health = 100,
        upkeep = SOLDIER_UPKEEP,
        morale = 100,
        target = nil,
        facing = 1
    }
    add(military.soldiers, s)
    military.next_id += 1
end

function military_add_fighter_free()
    local f = {
        id = military.next_id,
        orbit_angle = rnd(1),
        orbit_speed = 0.002 * (rnd(1) < 0.5 and 1 or -1),
        x = 0, y = 0,
        damage = 20,
        attack_speed = 120,
        attack_timer = flr(rnd(120))
    }
    add(military.fighters, f)
    military.next_id += 1
end

function military_add_anti_air_free()
    local positions = {0.25, 0.5, 0.75}
    local pos_idx = (#military.anti_air % 3) + 1
    local angle = positions[pos_idx]
    local x, y = planet_angle_to_screen(angle, 0)

    local aa = {
        id = military.next_id,
        x = x,
        y = y - 5,
        angle = angle,
        health = 200,
        max_health = 200,
        damage = 15,
        attack_speed = 30,
        attack_timer = 0,
        firing = false,
        fire_timer = 0,
        target_x = 0,
        target_y = 0
    }
    add(military.anti_air, aa)
    military.next_id += 1
end
