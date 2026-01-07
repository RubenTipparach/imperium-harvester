-- Campaign UI - Planet Map & Prestige Upgrades

campaign_ui = {
    selected_planet = 1,
    tab = "map",  -- "map", "upgrades", "shop", "info"
    scroll_offset = 0,
    shop_scroll = 0,      -- Shop scroll position
    shop_scroll_max = 0,  -- Max scroll value
    -- Drag scroll state
    shop_dragging = false,
    shop_drag_start_y = 0,
    shop_drag_start_scroll = 0,
    shop_scroll_thumb = nil,  -- {x, y, w, h} for drag detection
}

-- Tab definitions - expansion tabs (colony, terraform, politics, market) moved to planet UI
CAMPAIGN_TABS = {
    {id = "map", name = "Map", always = true},
    {id = "upgrades", name = "Upgrades", always = true},
    {id = "shop", name = "Shop", always = true},
    {id = "info", name = "Info", always = true},
}

function campaign_ui_init()
    campaign_ui.selected_planet = 1
    campaign_ui.tab = "map"
    campaign_ui.scroll_offset = 0
    campaign_ui.shop_scroll = 0
    campaign_ui.shop_scroll_max = 0
    campaign_ui.shop_dragging = false
    campaign_ui.shop_drag_start_y = 0
    campaign_ui.shop_drag_start_scroll = 0
    campaign_ui.shop_scroll_thumb = nil
end

function campaign_ui_is_tab_unlocked(tab_def)
    if tab_def.always then return true end
    if tab_def.requires_tech then
        return campaign.unlocked_techs and campaign.unlocked_techs[tab_def.requires_tech]
    end
    return false
end

-- Campaign map stars (generated once)
campaign_ui.stars = nil

function campaign_ui_generate_stars()
    if campaign_ui.stars then return end

    campaign_ui.stars = {}
    -- Use seeded random for consistent star field
    local seed = 12345
    for i = 1, 120 do
        seed = (seed * 1103515245 + 12345) % 2147483648
        local x = (seed % SW)
        seed = (seed * 1103515245 + 12345) % 2147483648
        local y = (seed % SH)
        seed = (seed * 1103515245 + 12345) % 2147483648
        local brightness = (seed % 3)  -- 0, 1, or 2
        local twinkle = (seed % 100)

        add(campaign_ui.stars, {
            x = x,
            y = y,
            brightness = brightness,
            twinkle = twinkle
        })
    end
end

function campaign_ui_draw()
    -- Background
    cls(COL_BLACK)

    -- Generate stars if not done yet
    campaign_ui_generate_stars()

    -- Draw stars with twinkling
    for _, star in ipairs(campaign_ui.stars) do
        local twinkle_offset = sin((game.tick + star.twinkle) * 0.02)
        local col = COL_DARK_GRAY
        if star.brightness == 0 then
            col = twinkle_offset > 0.5 and COL_WHITE or COL_LIGHT_GRAY
        elseif star.brightness == 1 then
            col = twinkle_offset > 0.3 and COL_LIGHT_GRAY or COL_DARK_GRAY
        else
            col = twinkle_offset > 0.7 and COL_LIGHT_GRAY or COL_DARK_GRAY
        end
        pset(star.x, star.y, col)
    end

    -- Title
    local title = "DUNE: SPICE IMPERIUM"
    local tw = print(title, 0, -100)
    print(title, (SW - tw) / 2, 10, COL_ORANGE)

    -- Prestige points
    local pp_text = "Prestige: " .. campaign.prestige_points
    print(pp_text, SW - 100, 10, COL_YELLOW)

    -- Credits
    print("$" .. format_number(campaign.persistent_credits), 10, 10, COL_GREEN)

    -- Research progress (right side)
    campaign_ui_draw_research_status()

    -- Tab buttons
    campaign_ui_draw_tabs()

    -- Content based on tab
    if campaign_ui.tab == "map" then
        campaign_ui_draw_map()
    elseif campaign_ui.tab == "upgrades" then
        campaign_ui_draw_upgrades()
    elseif campaign_ui.tab == "shop" then
        campaign_ui_draw_shop()
    elseif campaign_ui.tab == "info" then
        campaign_ui_draw_info()
    end

    -- Bottom bar with selected planet info
    campaign_ui_draw_bottom_bar()

    -- Passive income panel (if any conquered planets)
    campaign_ui_draw_passive_panel()
end

-- Draw research status in top-right area
function campaign_ui_draw_research_status()
    local rx = SW - 200
    local ry = 52

    -- Research box
    rrectfill(rx, ry, 190, 42, 3, COL_DARK_PURPLE)
    rrect(rx, ry, 190, 42, 3, COL_PURPLE)

    local research = campaign.research
    if research.researching then
        local tech = TECHS and TECHS[research.researching]
        if tech then
            -- Tech name
            print("Researching:", rx + 5, ry + 5, COL_LIGHT_GRAY)
            print(tech.name, rx + 75, ry + 5, COL_WHITE)

            -- Progress bar
            local progress = research.progress / tech.time
            local bar_w = 180
            rectfill(rx + 5, ry + 18, rx + 5 + bar_w, ry + 24, COL_DARK_GRAY)
            rectfill(rx + 5, ry + 18, rx + 5 + bar_w * progress, ry + 24, COL_BLUE)
            rect(rx + 5, ry + 18, rx + 5 + bar_w, ry + 24, COL_NAVY)

            -- Percentage
            local pct = flr(progress * 100)
            print(pct .. "%", rx + 85, ry + 28, COL_WHITE)

            -- Research packs
            if research.packs > 0 then
                print("Packs: " .. research.packs, rx + 130, ry + 28, COL_LIME)
            end
        end
    else
        print("No active research", rx + 40, ry + 12, COL_DARK_GRAY)
        if #research.queue > 0 then
            print("Queue: " .. #research.queue .. " techs", rx + 50, ry + 24, COL_YELLOW)
        end
    end
end

-- Draw passive income panel
function campaign_ui_draw_passive_panel()
    -- Count conquered planets
    local conquered_count = 0
    for _ in pairs(campaign.planets_conquered) do
        conquered_count += 1
    end

    if conquered_count == 0 then return end

    local px = 10
    local py = 52
    local pw = 140
    local ph = 62

    rrectfill(px, py, pw, ph, 3, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 3, COL_NAVY)

    print("Passive Income", px + 5, py + 5, COL_LIGHT_GRAY)

    local passive = campaign.passive
    print("Spice: " .. flr(passive.spice), px + 5, py + 18, COL_ORANGE)
    print("Credits: $" .. flr(passive.credits), px + 5, py + 28, COL_GREEN)
    print("Research: " .. flr(passive.research_points), px + 5, py + 38, COL_BLUE)

    -- Collect button (only if something to collect)
    local total = flr(passive.spice) + flr(passive.credits)
    if total > 0 then
        local btn_x = px + 5
        local btn_y = py + 48
        local btn_w = 60
        local btn_h = 12

        rrectfill(btn_x, btn_y, btn_w, btn_h, 2, COL_DARK_GREEN)
        rrect(btn_x, btn_y, btn_w, btn_h, 2, COL_GREEN)
        print("Collect", btn_x + 10, btn_y + 2, COL_WHITE)

        -- Store button bounds for click detection
        campaign_ui.collect_btn = {x = btn_x, y = btn_y, w = btn_w, h = btn_h}
    else
        campaign_ui.collect_btn = nil
    end

    -- Research pack buy button
    local pack_x = px + 75
    local pack_y = py + 48
    rrectfill(pack_x, pack_y, 60, 12, 2, COL_DARK_PURPLE)
    rrect(pack_x, pack_y, 60, 12, 2, COL_PURPLE)
    print("Pack $500", pack_x + 5, pack_y + 2, COL_WHITE)
    campaign_ui.pack_btn = {x = pack_x, y = pack_y, w = 60, h = 12}
end

function campaign_ui_draw_tabs()
    local tab_w = 80  -- 4 tabs now, more room
    local start_x = 60
    local tx = start_x
    local ty = 30

    for _, tab_def in ipairs(CAMPAIGN_TABS) do
        local unlocked = campaign_ui_is_tab_unlocked(tab_def)
        local selected = (campaign_ui.tab == tab_def.id)

        if unlocked then
            local col = selected and COL_NAVY or COL_DARK_GRAY
            rrectfill(tx, ty, tab_w, 18, 2, col)
            if selected then
                rrect(tx, ty, tab_w, 18, 2, COL_BLUE)
            end

            local tw = print(tab_def.name, 0, -100)
            print(tab_def.name, tx + (tab_w - tw) / 2, ty + 5, COL_WHITE)
        else
            -- Locked tab (dimmed)
            rrectfill(tx, ty, tab_w, 18, 2, COL_BLACK)
            rrect(tx, ty, tab_w, 18, 2, COL_DARK_GRAY)

            local tw = print(tab_def.name, 0, -100)
            print(tab_def.name, tx + (tab_w - tw) / 2, ty + 5, COL_DARK_GRAY)
        end

        tx += tab_w + 4
    end
end

function campaign_ui_draw_map()
    -- Draw planet graph (connected nodes)
    local planets = PLANET_TYPES
    local map_y = 70
    local map_h = 130

    -- Planet positions (arranged in a graph pattern)
    local positions = {
        {x = 60, y = map_y + 60},           -- 1: Tutorial
        {x = 140, y = map_y + 30},          -- 2: Sandstorms
        {x = 140, y = map_y + 90},          -- 3: Wildlife
        {x = 220, y = map_y + 20},          -- 4: Tectonics
        {x = 220, y = map_y + 60},          -- 5: Asteroids
        {x = 220, y = map_y + 100},         -- 6: Radiation
        {x = 300, y = map_y + 40},          -- 7: All hazards
        {x = 300, y = map_y + 80},          -- 8: Speed run
        {x = 380, y = map_y + 60},          -- 9: Endurance
        {x = 440, y = map_y + 60}           -- 10: Final
    }

    -- Connections (unlocking paths)
    local connections = {
        {1, 2}, {1, 3},           -- Tutorial unlocks 2 and 3
        {2, 4}, {2, 5},           -- 2 unlocks 4 and 5
        {3, 5}, {3, 6},           -- 3 unlocks 5 and 6
        {4, 7}, {5, 7}, {5, 8},   -- Converge paths
        {6, 8},
        {7, 9}, {8, 9},           -- Paths to endurance
        {9, 10}                   -- Final planet
    }

    -- Draw connections first
    for _, conn in ipairs(connections) do
        local p1 = positions[conn[1]]
        local p2 = positions[conn[2]]
        local conquered1 = campaign.planets_conquered[conn[1]]
        local conquered2 = campaign.planets_conquered[conn[2]]

        local col = COL_DARK_GRAY
        if conquered1 then
            col = conquered2 and COL_DARK_GREEN or COL_NAVY
        end
        line(p1.x, p1.y, p2.x, p2.y, col)
    end

    -- Draw planets
    for i, pos in ipairs(positions) do
        local planet = planets[i]
        if planet then
            campaign_ui_draw_planet_node(pos.x, pos.y, i, planet)
        end
    end
end

function campaign_ui_draw_planet_node(x, y, id, planet)
    local conquered = campaign.planets_conquered[id]
    local available = campaign_ui_is_planet_available(id)
    local selected = campaign_ui.selected_planet == id

    -- Planet circle
    local radius = selected and 16 or 12
    local col = planet.color or COL_ORANGE

    if conquered then
        -- Green ring for conquered
        circfill(x, y, radius, COL_DARK_GREEN)
        circfill(x, y, radius - 3, col)
    elseif available then
        -- Pulsing only when selected
        if selected then
            local pulse = sin(game.tick * 0.05) * 2
            circfill(x, y, radius + pulse, col)
        else
            circfill(x, y, radius, col)
        end
    else
        -- Locked (dark)
        circfill(x, y, radius, COL_DARK_GRAY)
        circfill(x, y, radius - 3, COL_BLACK)
    end

    -- Selection highlight
    if selected then
        circ(x, y, radius + 3, COL_WHITE)
    end

    -- Difficulty stars
    local diff = planet.difficulty or 1
    for d = 1, min(diff, 5) do
        local sx = x - 8 + (d - 1) * 4
        local sy = y + radius + 4
        pset(sx, sy, COL_YELLOW)
    end

    -- Planet number
    print(id, x - 2, y - 3, COL_WHITE)
end

function campaign_ui_is_planet_available(id)
    -- Debug mode: unlock all planets
    if DEBUG_UNLOCK_ALL_PLANETS then return true end

    -- Planet 1 always available
    if id == 1 then return true end

    -- Check prerequisites based on connections
    local prereqs = {
        [2] = {1}, [3] = {1},
        [4] = {2}, [5] = {2, 3},
        [6] = {3}, [7] = {4, 5},
        [8] = {5, 6}, [9] = {7, 8},
        [10] = {9}
    }

    local reqs = prereqs[id]
    if not reqs then return false end

    -- Need at least one prereq conquered
    for _, req in ipairs(reqs) do
        if campaign.planets_conquered[req] then
            return true
        end
    end

    return false
end

function campaign_ui_draw_upgrades()
    local uy = 55
    local ux = 20
    local col_w = 150
    local row_h = 45

    -- Categories
    local categories = {
        {name = "Research Retention", upgrades = {"retain_harvesting", "retain_military", "retain_economy", "retain_orbital"}},
        {name = "Unit Caps", upgrades = {"max_harvesters_bonus", "max_soldiers_bonus", "max_fighters_bonus", "max_bombers_bonus", "max_satellites_bonus"}},
        {name = "Starting Bonuses", upgrades = {"starting_credits", "starting_spice", "click_power_bonus", "carryall_start", "shield_start", "radar_start"}}
    }

    local idx = 0
    for _, cat in ipairs(categories) do
        -- Category header
        print(cat.name, ux, uy + idx * 16, COL_YELLOW)
        idx += 1

        for _, upg_id in ipairs(cat.upgrades) do
            local upg = PRESTIGE_UPGRADES[upg_id]
            if upg then
                local current = campaign.upgrades[upg_id]
                if type(current) == "boolean" then
                    current = current and 1 or 0
                end
                current = current or 0

                local px = ux
                local py = uy + idx * 16

                -- Check if visible
                if py > 50 and py < 200 then
                    -- Name and level
                    local level_text = current .. "/" .. upg.max_level
                    print(upg.name, px, py, current >= upg.max_level and COL_GREEN or COL_WHITE)
                    print(level_text, px + 110, py, COL_LIGHT_GRAY)

                    -- Cost for next level
                    if current < upg.max_level then
                        local cost = upg.costs[current + 1]
                        local can_afford = campaign.prestige_points >= cost
                        local cost_col = can_afford and COL_YELLOW or COL_RED
                        print(cost .. "P", px + 135, py, cost_col)
                    else
                        print("MAX", px + 135, py, COL_GREEN)
                    end
                end

                idx += 1
            end
        end
        idx += 0.5  -- Gap between categories
    end
end

function campaign_ui_draw_info()
    local planet = PLANET_TYPES[campaign_ui.selected_planet]
    if not planet then return end

    local iy = 55
    local ix = 20

    -- Planet name
    print(planet.name, ix, iy, planet.color or COL_ORANGE)
    iy += 15

    -- Description
    print(planet.desc, ix, iy, COL_LIGHT_GRAY)
    iy += 15

    -- Difficulty
    print("Difficulty: " .. string.rep("*", planet.difficulty or 1), ix, iy, COL_YELLOW)
    iy += 12

    -- Victory condition
    if planet.victory then
        print("Objective: " .. planet.victory.desc, ix, iy, COL_GREEN)
        iy += 12
    end

    -- Prestige reward
    print("Reward: " .. (planet.prestige_reward or 1) .. " Prestige", ix, iy, COL_LIME)
    iy += 15

    -- Hazards
    if planet.hazards and #planet.hazards > 0 then
        print("Hazards:", ix, iy, COL_RED)
        iy += 10
        for _, h in ipairs(planet.hazards) do
            print("  - " .. h, ix, iy, COL_SALMON)
            iy += 10
        end
    end

    -- Modifiers
    if planet.modifiers then
        iy += 5
        print("Modifiers:", ix, iy, COL_BLUE)
        iy += 10
        if planet.modifiers.spice_multiplier then
            local mult = planet.modifiers.spice_multiplier
            local col = mult >= 1 and COL_GREEN or COL_RED
            print("  Spice: " .. flr(mult * 100) .. "%", ix, iy, col)
            iy += 10
        end
        if planet.modifiers.enemy_health_mult then
            local mult = planet.modifiers.enemy_health_mult
            local col = mult <= 1 and COL_GREEN or COL_RED
            print("  Enemy HP: " .. flr(mult * 100) .. "%", ix, iy, col)
            iy += 10
        end
    end
end

function campaign_ui_draw_bottom_bar()
    -- Bottom panel
    rectfill(0, SH - 50, SW, SH, COL_DARK_BLUE)
    rect(0, SH - 50, SW - 1, SH - 1, COL_NAVY)

    local planet = PLANET_TYPES[campaign_ui.selected_planet]
    if not planet then return end

    -- Planet name
    print(planet.name, 20, SH - 45, planet.color or COL_ORANGE)

    -- Status
    local status = ""
    local status_col = COL_WHITE
    if campaign.planets_conquered[campaign_ui.selected_planet] then
        status = "CONQUERED"
        status_col = COL_GREEN
    elseif campaign_ui_is_planet_available(campaign_ui.selected_planet) then
        status = "AVAILABLE"
        status_col = COL_YELLOW
    else
        status = "LOCKED"
        status_col = COL_RED
    end
    print(status, 20, SH - 32, status_col)

    -- Launch button
    if campaign_ui_is_planet_available(campaign_ui.selected_planet) then
        local btn_x = SW - 120
        local btn_y = SH - 40
        local btn_w = 100
        local btn_h = 30

        rrectfill(btn_x, btn_y, btn_w, btn_h, 4, COL_DARK_GREEN)
        rrect(btn_x, btn_y, btn_w, btn_h, 4, COL_GREEN)

        local txt = "LAUNCH"
        local tw = print(txt, 0, -100)
        print(txt, btn_x + (btn_w - tw) / 2, btn_y + 10, COL_WHITE)
    end

    -- Stats
    local conquered_count = 0
    for _ in pairs(campaign.planets_conquered) do
        conquered_count += 1
    end
    print("Planets: " .. conquered_count .. "/" .. #PLANET_TYPES, SW - 200, SH - 45, COL_LIGHT_GRAY)
    print("Prestige: " .. campaign.prestige_points, SW - 200, SH - 32, COL_YELLOW)
end

function campaign_ui_handle_click(mx, my)
    -- Check tab clicks
    local tab_w = 80  -- Must match campaign_ui_draw_tabs
    local start_x = 60
    local tx = start_x

    for _, tab_def in ipairs(CAMPAIGN_TABS) do
        if mx >= tx and mx <= tx + tab_w and my >= 30 and my <= 48 then
            if campaign_ui_is_tab_unlocked(tab_def) then
                campaign_ui.tab = tab_def.id
                return true
            end
        end
        tx += tab_w + 4
    end

    -- Check planet clicks (on map tab)
    if campaign_ui.tab == "map" then
        local positions = {
            {x = 60, y = 130}, {x = 140, y = 100}, {x = 140, y = 160},
            {x = 220, y = 90}, {x = 220, y = 130}, {x = 220, y = 170},
            {x = 300, y = 110}, {x = 300, y = 150},
            {x = 380, y = 130}, {x = 440, y = 130}
        }

        for i, pos in ipairs(positions) do
            local dx = mx - pos.x
            local dy = my - pos.y
            if sqrt(dx * dx + dy * dy) < 20 then
                campaign_ui.selected_planet = i
                return true
            end
        end
    end

    -- Check upgrade clicks
    if campaign_ui.tab == "upgrades" then
        -- Simplified: clicking anywhere in upgrade area tries to buy selected
        if my > 55 and my < 200 then
            -- Would need more sophisticated hit detection here
            -- For now, let's just detect rows
            local row = flr((my - 55) / 16)
            -- This is simplified - in a real implementation we'd track each upgrade's position
        end
    end

    -- Tab click handlers
    if campaign_ui.tab == "shop" then
        if campaign_ui_handle_shop_click(mx, my) then return true end
    end

    -- Check passive income panel buttons (on map tab)
    if campaign_ui.tab == "map" then
        -- Collect button
        if campaign_ui.collect_btn then
            local btn = campaign_ui.collect_btn
            if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
                campaign_collect_passive()
                return true
            end
        end
        -- Research pack button
        if campaign_ui.pack_btn then
            local btn = campaign_ui.pack_btn
            if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
                campaign_buy_research_pack()
                return true
            end
        end
    end

    -- Check launch button
    if campaign_ui_is_planet_available(campaign_ui.selected_planet) then
        local btn_x = SW - 120
        local btn_y = SH - 40
        if mx >= btn_x and mx <= btn_x + 100 and my >= btn_y and my <= btn_y + 30 then
            start_planet_loading(campaign_ui.selected_planet)
            return true
        end
    end

    return false
end

function campaign_ui_handle_key(key)
    -- Arrow keys to select planets
    if key == "left" then
        campaign_ui.selected_planet = max(1, campaign_ui.selected_planet - 1)
    elseif key == "right" then
        campaign_ui.selected_planet = min(#PLANET_TYPES, campaign_ui.selected_planet + 1)
    elseif key == "x" or key == "enter" then
        if campaign_ui_is_planet_available(campaign_ui.selected_planet) then
            start_planet_loading(campaign_ui.selected_planet)
        end
    end
end

-- ============================================
-- SHOP TAB
-- ============================================

function campaign_ui_draw_shop()
    local sx = 20
    local content_top = 55
    local content_bottom = 210  -- Leave room for bottom bar
    local content_height = content_bottom - content_top
    local scroll_bar_x = SW - 25
    local scroll_bar_w = 8

    -- Header (fixed, not scrolled)
    print("CAMPAIGN SHOP", sx, content_top, COL_YELLOW)
    print("Credits: $" .. format_number(campaign.persistent_credits), sx + 120, content_top, COL_GREEN)

    -- Scrollable content area
    local scroll_area_top = content_top + 15
    local scroll_area_height = content_height - 15

    -- Calculate total content height
    local total_content_height = 0
    local inv_col = COL_WHITE

    -- Inventory section: ~40 pixels
    total_content_height += 50

    -- Shop items section
    local shop_order = {"buy_nukes", "starter_harvester", "starter_soldier", "starter_fighter", "starter_anti_air", "base_armor", "reset_nukes"}
    local available_items = 0
    for _, item_id in ipairs(shop_order) do
        local item = CAMPAIGN_SHOP[item_id]
        if item then
            local available = true
            if item.condition and not item.condition() then
                available = false
            end
            if available then
                available_items += 1
            end
        end
    end
    total_content_height += 15 + (available_items * 24)  -- Header + items
    total_content_height += 40  -- Hint text at bottom

    -- Calculate max scroll
    campaign_ui.shop_scroll_max = max(0, total_content_height - scroll_area_height)

    -- Clamp scroll position
    campaign_ui.shop_scroll = mid(0, campaign_ui.shop_scroll, campaign_ui.shop_scroll_max)

    -- Set clip region for scrollable content
    clip(sx - 5, scroll_area_top, SW - sx - scroll_bar_w - 10, scroll_area_height)

    -- Draw content with scroll offset
    local sy = scroll_area_top - campaign_ui.shop_scroll

    -- Current inventory display
    print("Current Inventory:", sx, sy, COL_LIGHT_GRAY)
    sy += 10
    print("  Nukes: " .. (campaign.shop_items.starter_nukes or 0), sx, sy, inv_col)
    print("  Harvesters: " .. (campaign.shop_items.starter_harvesters or 0), sx + 100, sy, inv_col)
    sy += 10
    print("  Soldiers: " .. (campaign.shop_items.starter_soldiers or 0), sx, sy, inv_col)
    print("  Fighters: " .. (campaign.shop_items.starter_fighters or 0), sx + 100, sy, inv_col)
    sy += 10
    print("  Anti-Air: " .. (campaign.shop_items.starter_anti_air or 0), sx, sy, inv_col)
    print("  Base Armor: +" .. ((campaign.shop_items.base_armor_bonus or 0) * 100) .. " HP", sx + 100, sy, inv_col)
    sy += 20

    -- Shop items
    print("Items for Sale:", sx, sy, COL_ORANGE)
    sy += 12

    campaign_ui.shop_buttons = {}

    for _, item_id in ipairs(shop_order) do
        local item = CAMPAIGN_SHOP[item_id]
        if item then
            -- Check if item is available
            local available = true
            if item.condition and not item.condition() then
                available = false
            end

            -- Check max limit
            local at_max = false
            local current_count = 0
            if item.max and item.current_key then
                current_count = campaign.shop_items[item.current_key] or 0
                if current_count >= item.max then
                    at_max = true
                end
            end

            local can_afford = campaign.persistent_credits >= item.cost

            -- Draw item (only if within visible range)
            if available then
                local visible = sy >= scroll_area_top - 20 and sy <= content_bottom + 10

                if visible then
                    local name_col = at_max and COL_DARK_GRAY or COL_WHITE
                    local cost_col = at_max and COL_DARK_GRAY or (can_afford and COL_GREEN or COL_RED)

                    print(item.name, sx, sy, name_col)

                    -- Show current/max if applicable
                    if item.max then
                        print("(" .. current_count .. "/" .. item.max .. ")", sx + 150, sy, COL_LIGHT_GRAY)
                    end

                    print("$" .. format_number(item.cost), sx + 200, sy, cost_col)

                    -- Buy button
                    if not at_max and can_afford then
                        add(campaign_ui.shop_buttons, {
                            id = item_id,
                            x = sx + 260,
                            y = sy - 2,
                            w = 50,
                            h = 12
                        })
                        rrectfill(sx + 260, sy - 2, 50, 12, 2, COL_DARK_GREEN)
                        print("Buy", sx + 275, sy, COL_WHITE)
                    elseif at_max then
                        print("MAX", sx + 270, sy, COL_YELLOW)
                    end

                    -- Description on next line
                    print("  " .. item.desc, sx, sy + 10, COL_DARK_GRAY)
                end
                sy += 24
            end
        end
    end

    -- Earning credits hint
    sy += 10
    if sy >= scroll_area_top - 10 and sy <= content_bottom + 10 then
        print("Earn credits by conquering planets!", sx, sy, COL_LIGHT_GRAY)
    end
    sy += 10
    if sy >= scroll_area_top - 10 and sy <= content_bottom + 10 then
        print("Each planet awards bonus credits based on performance.", sx, sy, COL_DARK_GRAY)
    end

    -- Reset clip
    clip()

    -- Draw scroll bar if content overflows
    if campaign_ui.shop_scroll_max > 0 then
        local bar_height = scroll_area_height
        local thumb_height = max(20, bar_height * (scroll_area_height / total_content_height))
        local thumb_y = scroll_area_top + (campaign_ui.shop_scroll / campaign_ui.shop_scroll_max) * (bar_height - thumb_height)

        -- Scroll bar track
        rectfill(scroll_bar_x, scroll_area_top, scroll_bar_x + scroll_bar_w, scroll_area_top + bar_height, COL_DARK_GRAY)

        -- Scroll bar thumb (highlight if dragging)
        local thumb_col = campaign_ui.shop_dragging and COL_WHITE or COL_LIGHT_GRAY
        rectfill(scroll_bar_x, thumb_y, scroll_bar_x + scroll_bar_w, thumb_y + thumb_height, thumb_col)

        -- Store scroll bar thumb info for drag handling
        campaign_ui.shop_scroll_thumb = {
            x = scroll_bar_x,
            y = thumb_y,
            w = scroll_bar_w,
            h = thumb_height,
            track_top = scroll_area_top,
            track_height = bar_height
        }

        -- Store scroll bar button info for click handling
        campaign_ui.shop_scroll_up = {x = scroll_bar_x, y = scroll_area_top, w = scroll_bar_w, h = bar_height / 2}
        campaign_ui.shop_scroll_down = {x = scroll_bar_x, y = scroll_area_top + bar_height / 2, w = scroll_bar_w, h = bar_height / 2}
    else
        campaign_ui.shop_scroll_thumb = nil
    end
end

function campaign_ui_handle_shop_click(mx, my)
    if not campaign_ui.shop_buttons then return false end

    -- Check scroll bar clicks
    if campaign_ui.shop_scroll_max > 0 then
        if campaign_ui.shop_scroll_up then
            local btn = campaign_ui.shop_scroll_up
            if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
                campaign_ui.shop_scroll = max(0, campaign_ui.shop_scroll - 30)
                return true
            end
        end
        if campaign_ui.shop_scroll_down then
            local btn = campaign_ui.shop_scroll_down
            if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
                campaign_ui.shop_scroll = min(campaign_ui.shop_scroll_max, campaign_ui.shop_scroll + 30)
                return true
            end
        end
    end

    -- Check buy buttons
    for _, btn in ipairs(campaign_ui.shop_buttons) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            campaign_shop_buy(btn.id)
            return true
        end
    end
    return false
end

-- Handle scroll wheel in shop
function campaign_ui_handle_shop_scroll(wheel_delta)
    if campaign_ui.tab == "shop" and campaign_ui.shop_scroll_max > 0 then
        campaign_ui.shop_scroll = mid(0, campaign_ui.shop_scroll - wheel_delta * 20, campaign_ui.shop_scroll_max)
    end
end

-- Handle drag scrolling in shop
-- Supports both scroll thumb dragging and content area dragging
function campaign_ui_handle_shop_drag(mx, my, mouse_down)
    if campaign_ui.tab ~= "shop" then
        campaign_ui.shop_dragging = false
        return false
    end

    -- Shop content area bounds (must match campaign_ui_draw_shop)
    local content_top = 70  -- scroll_area_top (55 + 15)
    local content_bottom = 210
    local content_left = 15
    local content_right = 440  -- Before scroll bar

    if mouse_down then
        if campaign_ui.shop_dragging then
            -- Continue dragging - update scroll based on mouse movement
            local delta_y = my - campaign_ui.shop_drag_start_y

            if campaign_ui.shop_drag_mode == "thumb" then
                -- Thumb drag: move scroll in same direction as mouse
                local thumb = campaign_ui.shop_scroll_thumb
                if thumb and thumb.track_height > thumb.h then
                    local scroll_range = campaign_ui.shop_scroll_max
                    local track_range = thumb.track_height - thumb.h
                    local scroll_delta = (delta_y / track_range) * scroll_range
                    campaign_ui.shop_scroll = mid(0, campaign_ui.shop_drag_start_scroll + scroll_delta, campaign_ui.shop_scroll_max)
                end
            else
                -- Content drag: scroll opposite to mouse (natural scrolling)
                local scroll_delta = -delta_y
                campaign_ui.shop_scroll = mid(0, campaign_ui.shop_drag_start_scroll + scroll_delta, campaign_ui.shop_scroll_max)
            end
            return true
        else
            -- Check if starting a drag on the thumb
            local thumb = campaign_ui.shop_scroll_thumb
            if thumb and mx >= thumb.x and mx <= thumb.x + thumb.w and
               my >= thumb.y and my <= thumb.y + thumb.h then
                campaign_ui.shop_dragging = true
                campaign_ui.shop_drag_mode = "thumb"
                campaign_ui.shop_drag_start_y = my
                campaign_ui.shop_drag_start_scroll = campaign_ui.shop_scroll
                return true
            end

            -- Check if starting a drag in content area
            if mx >= content_left and mx <= content_right and
               my >= content_top and my <= content_bottom and
               campaign_ui.shop_scroll_max > 0 then
                campaign_ui.shop_dragging = true
                campaign_ui.shop_drag_mode = "content"
                campaign_ui.shop_drag_start_y = my
                campaign_ui.shop_drag_start_scroll = campaign_ui.shop_scroll
                return true
            end
        end
    else
        -- Mouse released - stop dragging
        campaign_ui.shop_dragging = false
    end

    return campaign_ui.shop_dragging
end
