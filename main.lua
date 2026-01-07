-- Dune: Spice Imperium
-- An incremental game about mining spice on Arrakis
-- Now with multi-planet campaign!

include "src/config.lua"
include "src/button.lua"
include "src/resources.lua"
include "src/planet_render.lua"
include "src/planet.lua"
include "src/base.lua"
include "src/harvesters.lua"
include "src/enemies.lua"
include "src/combat.lua"
include "src/corruption.lua"
include "src/military.lua"
include "src/ships.lua"
include "src/techtree.lua"
include "src/economy.lua"
include "src/metrics.lua"
include "src/events.lua"
include "src/notifications.lua"
include "src/particles.lua"
include "src/ui.lua"
include "src/campaign.lua"
include "src/planet_types.lua"
include "src/campaign_ui.lua"
-- Expansion systems
include "src/colonization.lua"
include "src/terraforming.lua"
include "src/politics.lua"
include "src/market.lua"

-- Game state
game = {
    state = "campaign",  -- "campaign", "loading", "playing", "paused", "victory", "defeat"
    tick = 0,
    mouse_was_down = false,
    last_click_tick = 0,
    show_research = false,  -- Research panel overlay
    last_wheel = 0,  -- For scroll wheel tracking
    screen_shake = 0,  -- For hazard effects
    -- Loading state
    loading_progress = 0,
    loading_max = 100,
    loading_step = 0,
    loading_planet_id = nil
}

-- Stars background
stars = {}

function _init()
    -- Generate stars
    for i = 1, STAR_COUNT do
        add(stars, {
            x = rnd(SW),
            y = rnd(HORIZON_Y - 20),  -- Keep stars above horizon
            brightness = flr(rnd(3)) + 5,
            twinkle = rnd(100)
        })
    end

    -- Initialize campaign first
    campaign_init()
    campaign_ui_init()

    -- Initialize core systems
    notifications_init()
    particles_init()

    -- Start in campaign map mode
    game.state = "campaign"
end

-- Initialize all game systems for a new planet
function init_planet()
    resources_init()
    planet_init()
    base_init()
    harvesters_init()
    enemies_init()
    corruption_init()
    military_init()
    ships_init()
    techtree_init()
    economy_init()
    metrics_init()
    events_init()
    ui_init()

    -- Initialize expansion systems (if unlocked)
    colonization_init()
    terraforming_init()
    politics_init()
    market_init()

    -- Welcome message
    local planet = campaign_get_current_planet()
    if planet then
        notifications_spawn_alert("Conquering: " .. planet.name, COL_ORANGE)
    else
        notifications_spawn_alert("Welcome to Dune!", COL_ORANGE)
    end
    notifications_spawn_alert("Click the planet to mine spice!", COL_LIGHT_GRAY)
end

function _update()
    game.tick += 1

    -- Decrease screen shake
    if game.screen_shake > 0 then
        game.screen_shake -= 1
    end

    -- Campaign map mode
    if game.state == "campaign" then
        -- Handle input in campaign mode
        handle_input()
        -- Update starmap systems (research, passive income)
        campaign_starmap_update()
        -- Minimal updates in campaign screen
        notifications_update()
        particles_update()
        return
    end

    -- Loading screen mode
    if game.state == "loading" then
        update_loading()
        return
    end

    -- Always handle input during gameplay
    handle_input()

    -- Update game systems when playing
    if game.state == "playing" then
        resources_update()
        planet_update()
        base_update()
        harvesters_update()
        enemies_update()
        corruption_update()
        military_update()
        ships_update()
        techtree_update()
        economy_update()
        metrics_update()
        events_update()
        hazards_update()  -- Planet-specific hazards
        -- Expansion systems
        colonization_update()
        terraforming_update()
        politics_update()
        market_update()
        -- Campaign checks
        campaign_update()  -- Check victory/defeat
        notifications_update()
        particles_update()
    end

    -- Victory/defeat screens
    if game.state == "victory" or game.state == "defeat" then
        notifications_update()
        particles_update()
    end
end

function _draw()
    -- Campaign map screen
    if game.state == "campaign" then
        campaign_ui_draw()
        notifications_draw()
        return
    end

    -- Loading screen
    if game.state == "loading" then
        draw_loading_screen()
        return
    end

    -- Apply screen shake offset
    local shake_x, shake_y = 0, 0
    if game.screen_shake > 0 then
        shake_x = rnd(game.screen_shake) - game.screen_shake / 2
        shake_y = rnd(game.screen_shake) - game.screen_shake / 2
        camera(shake_x, shake_y)
    end

    -- Clear screen to space black
    cls(COL_BLACK)

    -- Draw stars
    draw_stars()

    -- Draw ships (behind planet)
    ships_draw()

    -- Draw planet
    planet_draw()

    -- Draw base
    base_draw()

    -- Draw harvesters
    harvesters_draw()

    -- Draw mining drones
    resources_draw_drones()

    -- Draw enemies
    enemies_draw()

    -- Draw military
    military_draw()

    -- Draw planet hazards (sandstorms, wildlife, asteroids)
    hazards_draw()

    -- Draw particles
    particles_draw()

    -- Draw notifications (floating text)
    notifications_draw()

    -- Reset camera before UI
    if game.screen_shake > 0 then
        camera(0, 0)
    end

    -- Draw UI (always on top)
    ui_draw()

    -- Draw active events indicators
    events_draw()

    -- Draw research panel as overlay if open
    if game.show_research then
        techtree_draw_panel()
    end

    -- Draw expansion panels as overlays
    ui_draw_expansion_panels()

    -- Victory/defeat overlay
    if game.state == "victory" then
        draw_victory_screen()
    elseif game.state == "defeat" then
        draw_defeat_screen()
    end
end

function draw_victory_screen()
    -- Dim overlay
    for y = 0, SH - 1, 2 do
        for x = (y / 2) % 2, SW - 1, 2 do
            pset(x, y, COL_BLACK)
        end
    end

    -- Victory panel
    local px, py = 100, 80
    local pw, ph = 280, 110

    rrectfill(px, py, pw, ph, 4, COL_DARK_GREEN)
    rrect(px, py, pw, ph, 4, COL_GREEN)

    -- Text
    local title = "PLANET CONQUERED!"
    local tw = print(title, 0, -100)
    print(title, px + (pw - tw) / 2, py + 15, COL_WHITE)

    local planet = campaign_get_current_planet()
    if planet then
        local points = planet.prestige_reward or 1
        print("+" .. points .. " Prestige Points", px + 70, py + 40, COL_YELLOW)
    end

    print("Click to continue...", px + 80, py + 70, COL_LIGHT_GRAY)
end

function draw_defeat_screen()
    -- Dim overlay
    for y = 0, SH - 1, 2 do
        for x = (y / 2) % 2, SW - 1, 2 do
            pset(x, y, COL_BLACK)
        end
    end

    -- Defeat panel
    local px, py = 100, 80
    local pw, ph = 280, 110

    rrectfill(px, py, pw, ph, 4, COL_RUST)
    rrect(px, py, pw, ph, 4, COL_RED)

    -- Text
    local title = "DEFEAT"
    local tw = print(title, 0, -100)
    print(title, px + (pw - tw) / 2, py + 15, COL_WHITE)

    print("Your base was destroyed!", px + 60, py + 40, COL_SALMON)
    print("Click to return to map...", px + 70, py + 70, COL_LIGHT_GRAY)
end

function draw_stars()
    for star in all(stars) do
        -- Twinkle effect
        local twinkle_offset = sin((game.tick + star.twinkle) * 0.02)
        local col = star.brightness
        if twinkle_offset > 0.7 then
            col = min(7, col + 1)
        elseif twinkle_offset < -0.7 then
            col = max(5, col - 1)
        end
        pset(star.x, star.y, col)
    end
end

function handle_input()
    local mx, my, mb, wheel = mouse()
    local mouse_down = (mb & 1) > 0

    -- Campaign map input
    if game.state == "campaign" then
        -- Handle scroll wheel for shop
        if wheel then
            local wheel_delta = wheel - game.last_wheel
            if wheel_delta ~= 0 then
                campaign_ui_handle_shop_scroll(wheel_delta)
            end
            game.last_wheel = wheel
        end

        -- Handle drag scrolling for shop (must be called every frame)
        local is_dragging = campaign_ui_handle_shop_drag(mx, my, mouse_down)

        -- Only process clicks if not dragging
        if mouse_down and not game.mouse_was_down then
            game.mouse_was_down = true
            if not is_dragging then
                campaign_ui_handle_click(mx, my)
            end
        elseif not mouse_down then
            game.mouse_was_down = false
        end
        return
    end

    -- Victory/defeat click to return to map
    if game.state == "victory" or game.state == "defeat" then
        if mouse_down and not game.mouse_was_down then
            game.mouse_was_down = true
            game.state = "campaign"
            campaign.state = "map"
        elseif not mouse_down then
            game.mouse_was_down = false
        end
        return
    end

    -- Handle research panel scrolling (drag + wheel)
    if game.show_research then
        -- Handle scroll wheel
        if wheel then
            local wheel_delta = wheel - game.last_wheel
            if wheel_delta ~= 0 then
                techtree_handle_scroll(wheel_delta)
            end
            game.last_wheel = wheel
        end

        -- Handle drag scrolling
        techtree_handle_drag(mx, my, mouse_down)

        -- If dragging, don't process clicks as button presses
        if techtree.dragging then
            game.mouse_was_down = mouse_down
            return
        end
    end

    -- Left click
    if mouse_down then
        if not game.mouse_was_down then
            game.mouse_was_down = true
            process_click(mx, my)
        end
    else
        game.mouse_was_down = false
    end
end

function process_click(x, y)
    -- Check UI first (works in any state)
    if ui_handle_click(x, y) then
        return
    end

    -- Only process game clicks when playing
    if game.state ~= "playing" then
        return
    end

    -- Check aerial targets first (fighters, bombers, missiles, wildlife)
    local aerial = find_aerial_target_at(x, y)
    if aerial then
        attack_aerial_target(aerial, x, y)
        return
    end

    -- Check if clicking on a ground enemy
    local enemy = find_enemy_at(x, y)
    if enemy then
        attack_enemy(enemy.target, x, y)
        return
    end

    -- Check if clicking on planet surface
    if planet_is_on_surface(x, y) then
        mine_spice(x, y)
        return
    end
end

-- Find enemy near click position (ground enemies)
function find_enemy_at(x, y)
    local click_radius = 15  -- How close click needs to be

    for e in all(enemies.list) do
        local dx = e.x - x
        local dy = e.y - y
        local dist = sqrt(dx * dx + dy * dy)

        if dist < click_radius then
            return {type = "enemy", target = e}
        end
    end

    return nil
end

-- Find aerial target near click position (fighters, bombers, missiles, wildlife, capital ships)
function find_aerial_target_at(x, y)
    local click_radius = 20  -- Slightly larger for aerial targets

    -- Check capital ship first (big target)
    local ship = enemies.capital_ship
    if ship and ship.active then
        local ship_type = CAPITAL_SHIP_TYPES[ship.type]
        local size = ship_type and ship_type.size or 20
        if x >= ship.x - size and x <= ship.x + size and
           y >= ship.y - size / 2 and y <= ship.y + size / 2 then
            return {type = "capital_ship", target = ship}
        end
    end

    -- Check enemy fighters
    for f in all(enemies.rebel_fighters) do
        local dx = f.x - x
        local dy = f.y - y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < click_radius then
            return {type = "fighter", target = f}
        end
    end

    -- Check enemy bombers
    for b in all(enemies.enemy_bombers) do
        local dx = b.x - x
        local dy = b.y - y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < click_radius then
            return {type = "bomber", target = b}
        end
    end

    -- Check missiles (easy to hit now!)
    for m in all(enemies.missiles) do
        local dx = m.x - x
        local dy = m.y - y
        local dist = sqrt(dx * dx + dy * dy)
        if dist < click_radius then
            return {type = "missile", target = m}
        end
    end

    -- Check wildlife
    if planet_hazards then
        for w in all(planet_hazards.wildlife) do
            local dx = w.x - x
            local dy = w.y - y
            local dist = sqrt(dx * dx + dy * dy)
            if dist < click_radius then
                return {type = "wildlife", target = w}
            end
        end
    end

    return nil
end

-- Attack an enemy by clicking on them
function attack_enemy(enemy, x, y)
    -- Base click damage
    local damage = 5 + resources.click_multiplier * 2

    -- Deal damage
    enemies_take_damage(enemy, damage)

    -- Visual feedback
    notifications_spawn_float(x, y - 15, "-" .. flr(damage), COL_RED)

    particles_spawn_burst(x, y, {
        count = 8,
        color = COL_RED,
        speed_min = 1,
        speed_max = 3,
        life = 20,
        gravity = 0.1
    })
end

-- Attack aerial target (fighter, bomber, missile, wildlife, capital ship)
function attack_aerial_target(target_info, x, y)
    local damage = 10 + resources.click_multiplier * 3  -- More damage for aerial

    local target = target_info.target
    local target_type = target_info.type

    -- Deal damage based on type
    if target_type == "capital_ship" then
        -- Capital ships take click damage
        target.health -= damage
        if target.health <= 0 then
            enemies_capital_ship_destroyed(target)
        end
    elseif target_type == "fighter" then
        target.health -= damage
        if target.health <= 0 then
            enemies_rebel_fighter_destroyed(target)
            del(enemies.rebel_fighters, target)
        end
    elseif target_type == "bomber" then
        target.health -= damage
        if target.health <= 0 then
            enemies_enemy_bomber_destroyed(target)
            del(enemies.enemy_bombers, target)
        end
    elseif target_type == "missile" then
        -- Missiles are one-click kills now!
        enemies_missile_destroyed(target)
        del(enemies.missiles, target)
        return  -- No additional feedback needed
    elseif target_type == "wildlife" then
        target.health -= damage
        if target.health <= 0 then
            -- Wildlife death explosion
            particles_spawn_explosion(target.x, target.y, {
                count = 8,
                colors = {COL_PURPLE, COL_RED, COL_DARK_PURPLE},
                size = 15,
                life = 20
            })
            del(planet_hazards.wildlife, target)
            -- Bonus for killing wildlife
            resources.credits += 15
            notifications_spawn_float(x, y - 25, "+$15", COL_GREEN)
        end
    end

    -- Visual feedback
    notifications_spawn_float(x, y - 15, "-" .. flr(damage), COL_WHITE)

    particles_spawn_burst(x, y, {
        count = 6,
        color = COL_YELLOW,
        speed_min = 1,
        speed_max = 2,
        life = 15,
        gravity = 0
    })
end

function mine_spice(x, y)
    -- Check click cooldown
    if CLICK_COOLDOWN > 0 and game.tick - game.last_click_tick < CLICK_COOLDOWN then
        return
    end
    game.last_click_tick = game.tick

    -- Calculate spice gained
    local amount = resources_get_click_value()
    resources_add_spice(amount)

    -- Spawn floating text
    notifications_spawn_float(x, y - 10, "+" .. format_number(amount), COL_ORANGE)

    -- Spawn particle burst
    particles_spawn_burst(x, y, {
        count = 5,
        color = COL_ORANGE,
        speed_min = 0.5,
        speed_max = 2,
        life = 30,
        gravity = 0.05
    })
end

-- Utility function: format large numbers
function format_number(n)
    n = flr(n)
    if n >= 1000000000 then
        return string.format("%.1fB", n / 1000000000)
    elseif n >= 1000000 then
        return string.format("%.1fM", n / 1000000)
    elseif n >= 1000 then
        return string.format("%.1fK", n / 1000)
    else
        return tostring(n)
    end
end

-- ==========================================
-- LOADING SCREEN
-- ==========================================

-- Start loading a planet (called instead of direct campaign_start_planet)
function start_planet_loading(planet_id)
    game.state = "loading"
    game.loading_progress = 0
    game.loading_max = 100
    game.loading_step = 0
    game.loading_planet_id = planet_id
end

-- Update loading progress (called each frame during loading)
function update_loading()
    local step = game.loading_step

    -- Each step does part of the initialization
    if step == 0 then
        -- Step 0: Start campaign
        campaign.current_planet = game.loading_planet_id
        campaign.state = "playing"
        local planet_def = PLANET_TYPES[game.loading_planet_id]
        if planet_def then
            campaign.victory_condition = planet_def.victory
        end
        campaign.defeat_timer = 0
        game.loading_progress = 10
    elseif step == 1 then
        -- Step 1: Core resources
        resources_init()
        game.loading_progress = 20
    elseif step == 2 then
        -- Step 2: Planet render (this is the heavy one)
        planet_init()
        game.loading_progress = 50
    elseif step == 3 then
        -- Step 3: Base and harvesters
        base_init()
        harvesters_init()
        game.loading_progress = 60
    elseif step == 4 then
        -- Step 4: Combat systems
        enemies_init()
        corruption_init()
        military_init()
        game.loading_progress = 70
    elseif step == 5 then
        -- Step 5: Other systems
        ships_init()
        techtree_init()
        economy_init()
        metrics_init()
        events_init()
        game.loading_progress = 85
    elseif step == 6 then
        -- Step 6: UI and expansion systems
        ui_init()
        colonization_init()
        terraforming_init()
        politics_init()
        market_init()
        game.loading_progress = 95
    elseif step == 7 then
        -- Step 7: Apply modifiers and finalize
        local planet_def = PLANET_TYPES[game.loading_planet_id]
        if planet_def then
            campaign_apply_planet_modifiers(planet_def)
        end
        campaign_apply_persistent_upgrades()
        campaign_apply_retained_research()
        game.loading_progress = 100
    elseif step >= 8 then
        -- Done loading!
        game.state = "playing"
        local planet = campaign_get_current_planet()
        if planet then
            notifications_spawn_alert("Conquering: " .. planet.name, COL_ORANGE)
        end
        notifications_spawn_alert("Click the planet to mine spice!", COL_LIGHT_GRAY)
        return
    end

    game.loading_step += 1
end

-- Draw loading screen
function draw_loading_screen()
    cls(COL_BLACK)

    -- Draw some stars for atmosphere
    for star in all(stars) do
        pset(star.x, star.y, star.brightness)
    end

    -- Get planet info
    local planet_def = PLANET_TYPES[game.loading_planet_id]
    local planet_name = planet_def and planet_def.name or "Unknown Planet"

    -- Panel
    local px, py = 100, 90
    local pw, ph = 280, 90

    rrectfill(px, py, pw, ph, 4, UI_COL_BG)
    rrect(px, py, pw, ph, 4, COL_ORANGE)

    -- Title
    local title = "LOADING..."
    local tw = print(title, 0, -100)
    print(title, px + (pw - tw) / 2, py + 12, COL_WHITE)

    -- Planet name
    local nw = print(planet_name, 0, -100)
    print(planet_name, px + (pw - nw) / 2, py + 28, COL_ORANGE)

    -- Loading bar background
    local bar_x = px + 20
    local bar_y = py + 50
    local bar_w = pw - 40
    local bar_h = 16

    rrectfill(bar_x, bar_y, bar_w, bar_h, 3, COL_DARK_GRAY)

    -- Loading bar fill
    local fill_w = flr((game.loading_progress / game.loading_max) * (bar_w - 4))
    if fill_w > 0 then
        rrectfill(bar_x + 2, bar_y + 2, fill_w, bar_h - 4, 2, COL_ORANGE)
    end

    -- Percentage text
    local pct = flr(game.loading_progress) .. "%"
    local pct_w = print(pct, 0, -100)
    print(pct, bar_x + (bar_w - pct_w) / 2, bar_y + 4, COL_WHITE)

    -- Loading step description
    local step_text = get_loading_step_text(game.loading_step)
    local st_w = print(step_text, 0, -100)
    print(step_text, px + (pw - st_w) / 2, py + 72, COL_LIGHT_GRAY)
end

-- Get text description for current loading step
function get_loading_step_text(step)
    local texts = {
        [0] = "Initializing campaign...",
        [1] = "Loading resources...",
        [2] = "Generating planet surface...",
        [3] = "Building base...",
        [4] = "Deploying defenses...",
        [5] = "Calibrating systems...",
        [6] = "Preparing interface...",
        [7] = "Applying modifiers..."
    }
    return texts[step] or "Finalizing..."
end
