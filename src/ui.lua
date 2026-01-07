-- User Interface system using Button class

ui = {
    buttons = nil,
    -- Expansion panel state
    show_colony = false,  -- Combined colony + terraform
    show_politics = false,
    show_market = false,
    show_military = false,  -- Military info popup
    -- Menu state
    show_menu = false,
    -- Market tab state
    market_selected = 1,
    market_quantity = 1,
    -- Button click tracking for expansion panels
    expansion_buttons = {},
}

function ui_init()
    ui.buttons = ButtonGroup.new()
    ui_create_buttons()
end

function ui_create_buttons()
    ui.buttons:clear()

    -- Bottom bar layout: y = 226 to 269 (44px)
    -- Row 1 at y=228, Row 2 at y=246
    -- Buttons: 54x16, gap=2

    local row1 = 228
    local row2 = 246
    local bw, bh = 54, 16

    -- Row 1: Purchase buttons (all use consistent UI_BTN_PRIMARY)
    ui.btn_harv = ui.buttons:add(Button.new({
        x=2, y=row1, w=bw, h=bh,
        text="Harv 50", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER,
        on_click=function() harvesters_purchase() end
    }))

    ui.btn_merc = ui.buttons:add(Button.new({
        x=58, y=row1, w=bw, h=bh,
        text="Merc $30", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER,
        on_click=function() military_hire_mercenary() end
    }))

    ui.btn_soldier = ui.buttons:add(Button.new({
        x=114, y=row1, w=bw, h=bh,
        text="Sold $200", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function() military_train_soldier() end
    }))

    ui.btn_fighter = ui.buttons:add(Button.new({
        x=170, y=row1, w=bw, h=bh,
        text="Fight 1K", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function() military_build_fighter() end
    }))

    ui.btn_sat = ui.buttons:add(Button.new({
        x=226, y=row1, w=46, h=bh,
        text="Sat 5K", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function() military_build_satellite() end
    }))

    ui.btn_bomber = ui.buttons:add(Button.new({
        x=274, y=row1, w=48, h=bh,
        text="Bomb 3K", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function() military_build_bomber() end
    }))

    ui.btn_anti_air = ui.buttons:add(Button.new({
        x=324, y=row1, w=44, h=bh,
        text="AA 3K", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function() military_build_anti_air() end
    }))

    -- Row 2: Actions
    ui.btn_research = ui.buttons:add(Button.new({
        x=2, y=row2, w=bw, h=bh,
        text="Research", color=UI_COL_RESEARCH_AVAILABLE,
        hover_color=COL_TEAL,
        on_click=function() game.show_research = not game.show_research end
    }))

    ui.btn_fire = ui.buttons:add(Button.new({
        x=58, y=row2, w=40, h=bh,
        text="FIRE!", color=UI_BTN_DANGER,
        hover_color=UI_BTN_DANGER_HOVER, visible=false,
        on_click=function() military_fire_satellite() end
    }))

    ui.btn_laser = ui.buttons:add(Button.new({
        x=100, y=row2, w=54, h=bh,
        text="Laser 15K", color=UI_BTN_DANGER,
        hover_color=UI_BTN_DANGER_HOVER, visible=false,
        on_click=function() military_build_space_laser() end
    }))

    ui.btn_fire_laser = ui.buttons:add(Button.new({
        x=156, y=row2, w=46, h=bh,
        text="LASER!", color=COL_CRIMSON,
        hover_color=COL_RED, visible=false,
        on_click=function() military_fire_space_laser() end
    }))

    ui.btn_nuke = ui.buttons:add(Button.new({
        x=204, y=row2, w=50, h=bh,
        text="NUKE!", color=COL_CRIMSON,
        hover_color=COL_RED, visible=false,
        on_click=function() military_fire_nuke() end
    }))

    -- Expansion system buttons (right side of bottom bar)
    ui.btn_colony = ui.buttons:add(Button.new({
        x=370, y=row2, w=50, h=bh,
        text="Colony", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function()
            ui_close_all_panels()
            ui.show_colony = true
        end
    }))

    ui.btn_politics = ui.buttons:add(Button.new({
        x=370, y=row2, w=36, h=bh,
        text="Gov", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function()
            ui_close_all_panels()
            ui.show_politics = true
        end
    }))

    ui.btn_market = ui.buttons:add(Button.new({
        x=370, y=row2, w=44, h=bh,
        text="Market", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function()
            ui_close_all_panels()
            ui.show_market = true
        end
    }))

    ui.btn_religion = ui.buttons:add(Button.new({
        x=370, y=row2, w=50, h=bh,
        text="Religion", color=UI_BTN_PRIMARY,
        hover_color=UI_BTN_PRIMARY_HOVER, visible=false,
        on_click=function()
            ui_close_all_panels()
            ui.show_religion = true
        end
    }))
end

-- Close all expansion panels
function ui_close_all_panels()
    ui.show_colony = false
    ui.show_politics = false
    ui.show_market = false
    ui.show_religion = false
    ui.show_military = false
    ui.show_menu = false
    game.show_research = false
end

function ui_update_buttons()
    -- Harvester (always visible)
    local h_cost = harvesters_get_cost()
    ui.btn_harv:set_text("Harv " .. h_cost)
    ui.btn_harv:set_visible(true)  -- Always show harvester button
    ui.btn_harv:set_enabled(resources.spice >= h_cost and #harvesters.list < base.max_harvesters)

    -- Mercenary (always visible)
    ui.btn_merc:set_visible(true)
    ui.btn_merc:set_enabled(resources.credits >= MERCENARY_COST and #military.mercenaries < base.max_mercenaries)

    -- Soldier
    ui.btn_soldier:set_visible(military.soldiers_unlocked)
    ui.btn_soldier:set_enabled(resources.credits >= SOLDIER_COST and #military.soldiers < base.max_soldiers)

    -- Fighter
    ui.btn_fighter:set_visible(military.fighters_unlocked)
    ui.btn_fighter:set_enabled(resources.credits >= 1000)

    -- Satellite
    ui.btn_sat:set_visible(military.satellites_unlocked)
    ui.btn_sat:set_enabled(resources.credits >= 5000)

    -- Fire button (satellites)
    local has_sat = #military.satellites > 0
    ui.btn_fire:set_visible(has_sat)
    if has_sat then
        local ready = false
        for sat in all(military.satellites) do
            if sat.ready then ready = true break end
        end
        ui.btn_fire:set_enabled(ready)
    end

    -- Bomber
    ui.btn_bomber:set_visible(military.bombers_unlocked)
    ui.btn_bomber:set_enabled(resources.credits >= 3000)

    -- Anti-Air
    local aa_cost = military_get_anti_air_cost()
    ui.btn_anti_air:set_visible(military.anti_air_unlocked)
    ui.btn_anti_air:set_text("AA " .. format_number(aa_cost))
    ui.btn_anti_air:set_enabled(resources.credits >= aa_cost and #military.anti_air < military.max_anti_air)

    -- Space Laser build button
    ui.btn_laser:set_visible(military.space_laser_unlocked and not military.space_laser)
    ui.btn_laser:set_enabled(resources.credits >= 15000)

    -- Space Laser fire button
    local has_laser = military.space_laser ~= nil
    ui.btn_fire_laser:set_visible(has_laser)
    if has_laser then
        ui.btn_fire_laser:set_enabled(military.space_laser.state == "ready")
    end

    -- Nuke button (always visible if we have nukes)
    local nuke_count = military.nukes or 0
    ui.btn_nuke:set_visible(nuke_count > 0)
    ui.btn_nuke:set_text("NUKE x" .. nuke_count)
    ui.btn_nuke:set_enabled(nuke_count > 0 and military.nuke_cooldown <= 0)

    -- Expansion system buttons - always visible, locked until tech researched
    local colony_unlocked = (colonization and colonization.unlocked) or (terraforming and terraforming.unlocked)
    local politics_unlocked = politics and politics.unlocked
    local market_unlocked = market and market.unlocked

    -- Position expansion buttons - always show all three (left side of bottom bar)
    local exp_x = 300
    local exp_y = 246

    -- Colony button (combined with terraform) - always visible
    ui.btn_colony:set_visible(true)
    ui.btn_colony:set_pos(exp_x, exp_y)
    ui.btn_colony:set_enabled(colony_unlocked)
    ui.btn_colony:set_text("Colony")
    exp_x += 52

    -- Politics/Government button - always visible
    ui.btn_politics:set_visible(true)
    ui.btn_politics:set_pos(exp_x, exp_y)
    ui.btn_politics:set_enabled(politics_unlocked)
    ui.btn_politics:set_text("Gov")
    exp_x += 38

    -- Market button - always visible
    ui.btn_market:set_visible(true)
    ui.btn_market:set_pos(exp_x, exp_y)
    ui.btn_market:set_enabled(market_unlocked)
    ui.btn_market:set_text("Market")
    exp_x += 50

    -- Religion button - always visible
    local religion_unlocked = events and events.religion_enabled
    ui.btn_religion:set_visible(true)
    ui.btn_religion:set_pos(exp_x, exp_y)
    ui.btn_religion:set_enabled(religion_unlocked)
    ui.btn_religion:set_text("Faith")

    ui.buttons:update()
end

function ui_draw()
    ui_update_buttons()
    ui_draw_top_bar()
    ui_draw_bottom_bar()
end

function ui_draw_top_bar()
    rectfill(0, 0, 479, 15, UI_COL_BG)
    line(0, 15, 479, 15, UI_COL_BORDER)

    local mx, my = mouse()

    -- Menu button (hamburger icon with background)
    local menu_x = 3
    local menu_w = 16
    local menu_h = 12
    local menu_hovered = mx >= menu_x and mx <= menu_x + menu_w and my >= 2 and my <= 2 + menu_h

    -- Draw button background
    local bg_col = menu_hovered and COL_DARK_BLUE or COL_DARK_GRAY
    local border_col = menu_hovered and COL_BLUE or COL_GRAY
    local line_col = menu_hovered and COL_WHITE or COL_LIGHT_GRAY

    rrectfill(menu_x, 2, menu_w, menu_h, 2, bg_col)
    rrect(menu_x, 2, menu_w, menu_h, 2, border_col)

    -- Draw three horizontal lines (hamburger)
    local line_x = menu_x + 3
    local line_w = 10
    line(line_x, 5, line_x + line_w - 1, 5, line_col)
    line(line_x, 8, line_x + line_w - 1, 8, line_col)
    line(line_x, 11, line_x + line_w - 1, 11, line_col)

    print("Spice:" .. format_number(resources.spice), 20, 5, UI_COL_SPICE)
    print("$" .. format_number(resources.credits), 100, 5, UI_COL_CREDITS)

    if resources.spice_per_second > 0 then
        print("+" .. format_number(resources.spice_per_second) .. "/s", 155, 5, UI_COL_WARNING)
    end

    -- Planet name centered in top bar
    local planet_def = campaign_get_current_planet and campaign_get_current_planet()
    if planet_def then
        local planet_name = planet_def.name
        local name_w = print(planet_name, 0, -1000)
        print(planet_name, (480 - name_w) / 2, 5, planet_def.color or COL_WHITE)
    end

    -- Show wave info or countdown to first wave
    local txt = nil
    local col = UI_COL_TEXT_DIM

    if enemies.wave == 0 then
        -- Before first wave, show countdown
        local secs = flr(enemies.wave_timer / 60)
        if secs < 30 then
            txt = "First wave: " .. secs .. "s"
            col = UI_COL_WARNING
        end
    elseif enemies.wave_state == "warning" and game.tick % 30 < 15 then
        txt = "!! INCOMING !!"
        col = UI_COL_DAMAGE
    elseif enemies.wave_state == "waiting" then
        txt = "Next: " .. flr(enemies.wave_timer / 60) .. "s"
    elseif enemies.wave_state == "active" then
        txt = "Wave " .. enemies.wave
        col = UI_COL_DAMAGE
    elseif enemies.wave_state == "cleared" then
        txt = "Wave " .. enemies.wave .. " cleared!"
        col = UI_COL_HEALTH
    end

    if txt then
        print(txt, 215, 5, col)
    end

    -- Military tab button
    local mil_x = 310
    local mil_hovered = mx >= mil_x and mx <= mil_x + 50 and my >= 1 and my <= 14
    local mil_col = mil_hovered and COL_WHITE or COL_LIGHT_GRAY

    -- Count total military units
    local total_ground = #military.mercenaries + #military.soldiers
    local total_air = #military.fighters + #military.bombers
    local total_orbital = #military.satellites + (military.space_laser and 1 or 0)

    -- Military button with summary
    local mil_txt = "Army:" .. total_ground .. "/" .. total_air
    if ui.show_military then
        rectfill(mil_x - 2, 1, mil_x + 52, 14, COL_NAVY)
    end
    print(mil_txt, mil_x, 5, mil_col)

    -- Harvesters and threat
    print("H:" .. #harvesters.list .. "/" .. base.max_harvesters, 380, 5, UI_COL_HARVESTER)
    print("Th:" .. flr(corruption.level) .. "%", 435, 5, corruption.level > 50 and UI_COL_DAMAGE or UI_COL_TEXT_DISABLED)

    if techtree.researching then
        local tech = TECHS[techtree.researching]
        local pct = techtree.research_progress / tech.time
        rectfill(0, 14, 479 * pct, 15, UI_COL_RESEARCH_AVAILABLE)
    end
end

function ui_draw_bottom_bar()
    rectfill(0, 226, 479, 269, UI_COL_BG)
    line(0, 226, 479, 226, UI_COL_BORDER)

    ui.buttons:draw()

    -- Show enemy count if there are any (right side info)
    if #enemies.list > 0 then
        print("Enemies: " .. #enemies.list, 280, 252, UI_COL_DAMAGE)
    end
end

function ui_handle_click(mx, my)
    -- Check menu button in top bar (hamburger icon)
    if mx >= 3 and mx <= 19 and my >= 2 and my <= 14 then
        ui_close_all_panels()
        ui.show_menu = not ui.show_menu
        return true
    end

    -- Check Military tab in top bar
    if mx >= 308 and mx <= 362 and my >= 1 and my <= 14 then
        ui_close_all_panels()
        ui.show_military = not ui.show_military
        return true
    end

    -- If military panel is open, handle clicks
    if ui.show_military then
        local mil_x, mil_y = 260, 20
        local mil_w, mil_h = 210, 130

        -- Click outside to close
        if mx < mil_x or mx > mil_x + mil_w or my < mil_y or my > mil_y + mil_h then
            ui.show_military = false
            return true
        end
        return true
    end

    -- If menu is open, handle menu clicks
    if ui.show_menu then
        local menu_x, menu_y = 10, 20
        local menu_w, menu_h = 140, 100

        -- Click outside menu to close
        if mx < menu_x or mx > menu_x + menu_w or my < menu_y or my > menu_y + menu_h then
            ui.show_menu = false
            return true
        end

        -- Quit to Map button
        local btn_x = menu_x + 10
        local btn_y = menu_y + 45
        local btn_w = 110
        local btn_h = 18

        if mx >= btn_x and mx <= btn_x + btn_w and my >= btn_y and my <= btn_y + btn_h then
            -- Quit to campaign map
            ui.show_menu = false
            game.state = "campaign"
            campaign.state = "map"
            return true
        end

        return true
    end

    -- If research panel is open, clicks are handled by panel (except close button handled by ui_draw_button)
    if game.show_research then
        -- Check if click is outside panel to close it
        local px, py = 40, 20
        local pw, ph = 400, 230
        if mx < px or mx > px + pw or my < py or my > py + ph then
            game.show_research = false
            return true
        end
        -- Click is inside panel, let panel buttons handle it
        return true
    end

    -- Expansion panels click handling
    local panel_x, panel_y = 40, 20
    local panel_w, panel_h = 400, 200

    if ui.show_colony then
        if mx < panel_x or mx > panel_x + panel_w or my < panel_y or my > panel_y + panel_h then
            ui.show_colony = false
            return true
        end
        -- Handle clicks on both colony and terraform buttons (combined panel)
        if ui_handle_colony_click(mx, my) then return true end
        if ui_handle_terraform_click(mx, my) then return true end
        return true
    end

    if ui.show_politics then
        if mx < panel_x or mx > panel_x + panel_w or my < panel_y or my > panel_y + panel_h then
            ui.show_politics = false
            return true
        end
        if ui_handle_politics_click(mx, my) then return true end
        return true
    end

    if ui.show_market then
        if mx < panel_x or mx > panel_x + panel_w or my < panel_y or my > panel_y + panel_h then
            ui.show_market = false
            return true
        end
        if ui_handle_market_click(mx, my) then return true end
        return true
    end

    return ui.buttons:handle_click(mx, my)
end

-- Simple button drawing function for techtree panel
function ui_draw_button(text, x, y, w, h, on_click, color, enabled)
    local mx, my, mb = mouse()
    local hovered = mx >= x and mx <= x + w and my >= y and my <= y + h
    local pressed = hovered and (mb & 1) > 0

    -- Determine colors
    local bg_color = enabled and color or COL_DARK_GRAY
    local text_color = enabled and COL_WHITE or COL_LIGHT_GRAY

    if enabled and pressed then
        bg_color = min(color + 2, 15)
    elseif enabled and hovered then
        bg_color = min(color + 1, 15)
    end

    -- Draw shadow (rrectfill takes x, y, width, height, radius, color)
    rrectfill(x + 1, y + 1, w, h, 2, COL_BLACK)

    -- Draw button body
    rrectfill(x, y, w, h, 2, bg_color)

    -- Draw border when hovered
    if hovered and enabled then
        rrect(x, y, w, h, 2, COL_WHITE)
    end

    -- Draw text centered (measure properly using print)
    local text_w = print(text, 0, -1000)
    local text_x = x + (w - text_w) / 2
    local text_y = y + (h - 5) / 2
    print(text, text_x, text_y, text_color)

    -- Handle click
    if hovered and enabled and pressed and not ui.tech_button_clicked then
        ui.tech_button_clicked = true
        on_click()
    end

    -- Reset click state when mouse released
    if (mb & 1) == 0 then
        ui.tech_button_clicked = false
    end
end

-- ============================================
-- EXPANSION PANEL DRAWING
-- ============================================

function ui_draw_expansion_panels()
    if ui.show_menu then
        ui_draw_menu_panel()
    elseif ui.show_military then
        ui_draw_military_panel()
    elseif ui.show_colony then
        ui_draw_colony_panel()
    elseif ui.show_politics then
        ui_draw_politics_panel()
    elseif ui.show_market then
        ui_draw_market_panel()
    elseif ui.show_religion then
        ui_draw_religion_panel()
    end
end

-- Military Info Panel
function ui_draw_military_panel()
    local px, py = 260, 20
    local pw, ph = 210, 130

    -- Panel background
    rrectfill(px, py, pw, ph, 4, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 4, COL_BLUE)

    local cx = px + 10
    local cy = py + 8

    print("MILITARY", cx, cy, COL_YELLOW)
    cy += 14

    -- Ground forces
    local merc_count = #military.mercenaries
    local sold_count = #military.soldiers
    print("Mercenaries: " .. merc_count .. "/" .. base.max_mercenaries, cx, cy, UI_COL_MERCENARY)
    cy += 10
    print("Soldiers: " .. sold_count .. "/" .. military.max_soldiers, cx, cy, UI_COL_SOLDIER)
    cy += 14

    -- Air forces
    local fight_count = #military.fighters
    local bomb_count = #military.bombers
    print("Fighters: " .. fight_count .. "/" .. military.max_fighters, cx, cy, UI_COL_FIGHTER)
    cy += 10
    print("Bombers: " .. bomb_count .. "/" .. military.max_bombers, cx, cy, COL_RUST)
    cy += 14

    -- Orbital
    local sat_count = #military.satellites
    local aa_count = #military.anti_air
    print("Satellites: " .. sat_count .. "/" .. military.max_satellites, cx, cy, UI_COL_SATELLITE)
    cy += 10
    print("Anti-Air: " .. aa_count .. "/" .. military.max_anti_air, cx, cy, COL_SKY)

    if military.space_laser then
        cy += 10
        local laser_col = military.space_laser.state == "ready" and COL_GREEN or COL_YELLOW
        print("Space Laser: " .. military.space_laser.state, cx, cy, laser_col)
    end
end

-- Game Menu Panel
function ui_draw_menu_panel()
    local px, py = 10, 20
    local pw, ph = 140, 100

    -- Panel background
    rrectfill(px, py, pw, ph, 4, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 4, COL_BLUE)

    local cx = px + 10
    local cy = py + 10

    print("MENU", cx, cy, COL_YELLOW)
    cy += 20

    -- Get planet name
    local planet = campaign_get_current_planet()
    local planet_name = planet and planet.name or "Unknown"
    print(planet_name, cx, cy, COL_ORANGE)
    cy += 15

    -- Quit to Map button
    local btn_x = cx
    local btn_y = cy
    local btn_w = 110
    local btn_h = 18

    local mx, my = mouse()
    local hovered = mx >= btn_x and mx <= btn_x + btn_w and my >= btn_y and my <= btn_y + btn_h

    local btn_col = hovered and COL_RUST or COL_DARK_GRAY
    rrectfill(btn_x, btn_y, btn_w, btn_h, 3, btn_col)
    if hovered then
        rrect(btn_x, btn_y, btn_w, btn_h, 3, COL_RED)
    end

    local txt = "Quit to Map"
    local tw = print(txt, 0, -100)
    print(txt, btn_x + (btn_w - tw) / 2, btn_y + 5, COL_WHITE)

    cy += 25

    -- Close hint
    print("[ESC to close]", cx, cy, COL_DARK_GRAY)
end

-- Colony Panel (Combined Colony + Terraform)
function ui_draw_colony_panel()
    local px, py = 40, 20
    local pw, ph = 400, 200

    -- Panel background
    rrectfill(px, py, pw, ph, 4, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 4, COL_BLUE)

    print("[Click outside to close]", px + pw - 130, py + 5, COL_DARK_GRAY)

    -- Left column: Colonization
    local cx = px + 10
    local cy = py + 10

    print("COLONIZATION", cx, cy, COL_YELLOW)
    cy += 12

    local colony_unlocked = colonization and colonization.unlocked

    if not colony_unlocked then
        print("Research to unlock", cx, cy, COL_DARK_GRAY)
        cy += 60
    else
        -- Total income from settlements
        local total_income = colonization_get_total_income and colonization_get_total_income() or 0
        print("Income: $" .. total_income .. "/s", cx, cy, COL_GREEN)
        cy += 12

        -- Building progress
        if colonization.building then
            local st = SETTLEMENT_TYPES[colonization.building]
            local progress = colonization.build_progress / st.build_time
            print("Building: " .. st.name, cx, cy, COL_YELLOW)
            cy += 8
            rectfill(cx, cy, cx + 150, cy + 6, COL_DARK_GRAY)
            rectfill(cx, cy, cx + 150 * progress, cy + 6, COL_GREEN)
            cy += 10
        end

        -- Settlement types (compact)
        ui.expansion_buttons.colony = {}
        local btn_idx = 0

        for id, st in pairs(SETTLEMENT_TYPES) do
            local can_build = colonization_can_build and colonization_can_build(id) or false
            local count = colonization_count_type and colonization_count_type(id) or 0

            local col = can_build and COL_WHITE or COL_DARK_GRAY
            print(st.name:sub(1, 12) .. " " .. count .. "/" .. st.max_per_planet, cx, cy, col)

            if can_build then
                ui.expansion_buttons.colony[btn_idx] = {
                    id = id, x = cx + 130, y = cy - 2, w = 40, h = 12
                }
                rrectfill(cx + 130, cy - 2, 40, 12, 2, COL_DARK_GREEN)
                print("$" .. format_number(st.cost), cx + 133, cy, COL_WHITE)
            end
            cy += 12
            btn_idx += 1
        end
    end

    -- Right column: Terraforming
    local tx = px + 210
    local ty = py + 10

    print("TERRAFORMING", tx, ty, COL_LIME)
    ty += 12

    local terraform_unlocked = terraforming and terraforming.unlocked

    if not terraform_unlocked then
        print("Research to unlock", tx, ty, COL_DARK_GRAY)
    else
        -- Active projects
        if terraforming.projects and #terraforming.projects > 0 then
            for _, proj in ipairs(terraforming.projects) do
                local pdef = TERRAFORM_PROJECTS[proj.id]
                if pdef then
                    local progress = proj.progress / proj.duration
                    print(pdef.name:sub(1, 14), tx, ty, COL_YELLOW)
                    ty += 8
                    rectfill(tx, ty, tx + 150, ty + 5, COL_DARK_GRAY)
                    rectfill(tx, ty, tx + 150 * progress, ty + 5, COL_GREEN)
                    ty += 8
                end
            end
        end

        -- Available projects
        ui.expansion_buttons.terraform = {}
        local btn_idx = 0

        for id, proj in pairs(TERRAFORM_PROJECTS) do
            if btn_idx >= 4 then break end

            local can_start = terraforming_can_start and terraforming_can_start(id) or false
            local is_active = terraforming_is_project_active and terraforming_is_project_active(id) or false
            local is_completed = terraforming_is_project_completed and terraforming_is_project_completed(id) or false

        local col = COL_DARK_GRAY
        local status = ""

        if is_completed then
            col = COL_GREEN
            status = "[DONE]"
        elseif is_active then
            col = COL_YELLOW
            status = "[...]"
        elseif can_start then
            col = COL_WHITE
        end

        print(proj.name, tx, ty, col)
        print("$" .. proj.cost, tx + 130, ty, can_start and COL_YELLOW or COL_DARK_GRAY)

        if status ~= "" then
            print(status, tx + 200, ty, col)
        elseif can_start then
            ui.expansion_buttons.terraform[btn_idx] = {
                id = id,
                x = tx + 200,
                y = ty - 2,
                w = 50,
                h = 12
            }
            rrectfill(tx + 200, ty - 2, 50, 12, 2, COL_DARK_GREEN)
            print("Start", tx + 208, ty, COL_WHITE)
        end

        ty += 14
        btn_idx += 1
        end
    end
end

-- Politics Panel
function ui_draw_politics_panel()
    local px, py = 40, 20
    local pw, ph = 400, 200

    rrectfill(px, py, pw, ph, 4, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 4, COL_BLUE)

    local cx = px + 10
    local cy = py + 10

    print("POLITICS", cx, cy, COL_YELLOW)
    print("[Click outside to close]", px + pw - 130, py + 5, COL_DARK_GRAY)
    cy += 15

    if not politics or not politics.unlocked then
        print("Research Imperial Politics to unlock!", cx, cy, COL_RED)
        return
    end

    -- Stability meter
    print("Stability: " .. flr(politics.stability) .. "%", cx, cy, COL_WHITE)
    cy += 10

    -- Stability bar
    rectfill(cx, cy, cx + 200, cy + 10, COL_DARK_GRAY)

    local stab_col = COL_RED
    if politics.stability >= 80 then stab_col = COL_LIME
    elseif politics.stability >= 60 then stab_col = COL_GREEN
    elseif politics.stability >= 40 then stab_col = COL_YELLOW
    elseif politics.stability >= 20 then stab_col = COL_ORANGE
    end

    rectfill(cx, cy, cx + politics.stability * 2, cy + 10, stab_col)
    rect(cx, cy, cx + 200, cy + 10, COL_WHITE)
    cy += 15

    -- Current stability effect
    local effect = politics_get_stability_effect and politics_get_stability_effect() or {name = "Unknown"}
    print("Status: " .. effect.name, cx, cy, effect.color or COL_WHITE)
    cy += 15

    -- Active policies
    print("Policies (" .. #politics.active_policies .. "/" .. MAX_ACTIVE_POLICIES .. "):", cx, cy, COL_LIGHT_GRAY)
    cy += 12

    ui.expansion_buttons.politics = {}
    local btn_idx = 0

    for id, policy in pairs(POLICIES) do
        local is_active = politics_is_policy_active and politics_is_policy_active(id) or false

        local col = is_active and COL_GREEN or COL_WHITE
        print(policy.name, cx, cy, col)

        -- Toggle button
        ui.expansion_buttons.politics[btn_idx] = {
            id = id,
            x = cx + 130,
            y = cy - 2,
            w = 60,
            h = 12
        }

        if is_active then
            rrectfill(cx + 130, cy - 2, 60, 12, 2, COL_DARK_GREEN)
            print("Active", cx + 138, cy, COL_WHITE)
        else
            local can_activate = #politics.active_policies < MAX_ACTIVE_POLICIES
            local btn_col = can_activate and COL_DARK_BLUE or COL_DARK_GRAY
            rrectfill(cx + 130, cy - 2, 60, 12, 2, btn_col)
            print("Enable", cx + 138, cy, can_activate and COL_WHITE or COL_DARK_GRAY)
        end

        cy += 14
        btn_idx += 1
    end
end

-- Market Panel
function ui_draw_market_panel()
    local px, py = 40, 20
    local pw, ph = 400, 200

    rrectfill(px, py, pw, ph, 4, COL_DARK_BLUE)
    rrect(px, py, pw, ph, 4, COL_BLUE)

    local mx = px + 10
    local my = py + 10

    print("MARKET", mx, my, COL_YELLOW)
    print("[Click outside to close]", px + pw - 130, py + 5, COL_DARK_GRAY)
    my += 15

    if not market or not market.unlocked then
        print("Research Market Access to unlock!", mx, my, COL_RED)
        return
    end

    -- Portfolio value and credits
    local portfolio_val = market_get_portfolio_value and market_get_portfolio_value() or 0
    print("Portfolio: $" .. format_number(portfolio_val), mx, my, COL_GREEN)
    print("Credits: $" .. format_number(resources.credits or 0), mx + 150, my, COL_YELLOW)
    my += 15

    -- Commodity list
    print("Commodities:", mx, my, COL_LIGHT_GRAY)
    my += 12

    ui.expansion_buttons.market = {}
    local btn_idx = 0

    for id, commodity in pairs(COMMODITIES) do
        local unlocked = market.commodities and market.commodities[id]
        local selected = ui.market_selected == btn_idx + 1

        if unlocked then
            local price = market.prices[id] or commodity.base_price
            local shares = market.portfolio[id] or 0
            local change = market_get_price_change and market_get_price_change(id) or 0
            local trend_col = change > 0 and COL_GREEN or (change < 0 and COL_RED or COL_WHITE)
            local trend_sym = change > 0 and "+" or ""

            -- Selection highlight
            if selected then
                rectfill(mx - 2, my - 2, mx + 350, my + 12, COL_NAVY)
            end

            print(commodity.name, mx, my, commodity.color or COL_WHITE)
            print("$" .. flr(price), mx + 100, my, COL_WHITE)
            print(trend_sym .. flr(change), mx + 140, my, trend_col)
            print("Own: " .. shares, mx + 180, my, COL_LIGHT_GRAY)

            -- Select button
            ui.expansion_buttons.market[btn_idx] = {
                type = "select",
                idx = btn_idx + 1,
                x = mx - 2,
                y = my - 2,
                w = 220,
                h = 14
            }

            -- Buy/Sell if selected
            if selected then
                ui.expansion_buttons.market["buy_" .. id] = {
                    type = "buy",
                    id = id,
                    x = mx + 240,
                    y = my - 2,
                    w = 40,
                    h = 12
                }
                rrectfill(mx + 240, my - 2, 40, 12, 2, COL_DARK_GREEN)
                print("Buy", mx + 250, my, COL_WHITE)

                ui.expansion_buttons.market["sell_" .. id] = {
                    type = "sell",
                    id = id,
                    x = mx + 285,
                    y = my - 2,
                    w = 40,
                    h = 12
                }
                rrectfill(mx + 285, my - 2, 40, 12, 2, COL_RUST)
                print("Sell", mx + 295, my, COL_WHITE)
            end

            my += 16
        else
            print(commodity.name, mx, my, COL_DARK_GRAY)
            print("(Locked)", mx + 100, my, COL_DARK_GRAY)
            my += 14
        end

        btn_idx += 1
    end

    -- Quantity selector
    my += 5
    print("Qty: " .. ui.market_quantity, mx, my, COL_WHITE)

    ui.expansion_buttons.market["qty_down"] = {type = "qty_down", x = mx + 50, y = my - 2, w = 20, h = 12}
    rrectfill(mx + 50, my - 2, 20, 12, 2, COL_DARK_GRAY)
    print("-", mx + 58, my, COL_WHITE)

    ui.expansion_buttons.market["qty_up"] = {type = "qty_up", x = mx + 75, y = my - 2, w = 20, h = 12}
    rrectfill(mx + 75, my - 2, 20, 12, 2, COL_DARK_GRAY)
    print("+", mx + 82, my, COL_WHITE)
end

-- Religion/Faith Panel
function ui_draw_religion_panel()
    local px, py = 140, 30
    local pw, ph = 200, 180

    -- Panel background
    rrectfill(px, py, pw, ph, 4, COL_DARK_PURPLE)
    rrect(px, py, pw, ph, 4, COL_PURPLE)

    -- Title
    local title = "FAITH"
    local tw = print(title, 0, -1000)
    print(title, px + (pw - tw) / 2, py + 8, COL_LILAC)

    local cx = px + 10
    local cy = py + 28

    -- Check if religion is enabled
    if not events or not events.religion_enabled then
        print("Build Temple District", cx, cy, COL_DARK_GRAY)
        print("to unlock Faith", cx, cy + 12, COL_DARK_GRAY)
        return
    end

    -- Religion stats
    print("Temple District Active", cx, cy, COL_LIME)
    cy += 16

    -- Stability bonus from religion
    local stab_bonus = 10  -- From temple_district tech
    print("Stability Bonus: +" .. stab_bonus, cx, cy, COL_WHITE)
    cy += 12

    -- Recent religion events
    print("Recent Events:", cx, cy, COL_YELLOW)
    cy += 12

    -- Show recent religion events from event history
    local religion_events = 0
    if events.history then
        for i = #events.history, max(1, #events.history - 5), -1 do
            local e = events.history[i]
            if e and e.category == "religion" then
                print("- " .. (e.name or "Religious event"), cx, cy, COL_LIGHT_GRAY)
                cy += 10
                religion_events += 1
                if religion_events >= 3 then break end
            end
        end
    end

    if religion_events == 0 then
        print("No recent events", cx, cy, COL_DARK_GRAY)
        cy += 10
    end

    cy += 8

    -- Faith effects description
    print("Faith provides:", cx, cy, COL_WHITE)
    cy += 12
    print("- Stability boosts", cx, cy, COL_LIGHT_GRAY)
    cy += 10
    print("- Random blessings", cx, cy, COL_LIGHT_GRAY)
    cy += 10
    print("- Pilgrim income", cx, cy, COL_LIGHT_GRAY)
end

-- ============================================
-- EXPANSION PANEL CLICK HANDLERS
-- ============================================

function ui_handle_colony_click(mx, my)
    if not ui.expansion_buttons.colony then return false end

    for _, btn in pairs(ui.expansion_buttons.colony) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            if colonization_start_building then
                colonization_start_building(btn.id)
                return true
            end
        end
    end
    return false
end

function ui_handle_terraform_click(mx, my)
    if not ui.expansion_buttons.terraform then return false end

    for _, btn in pairs(ui.expansion_buttons.terraform) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            if terraforming_start_project then
                terraforming_start_project(btn.id)
                return true
            end
        end
    end
    return false
end

function ui_handle_politics_click(mx, my)
    if not ui.expansion_buttons.politics then return false end

    for _, btn in pairs(ui.expansion_buttons.politics) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            if politics_toggle_policy then
                politics_toggle_policy(btn.id)
                return true
            end
        end
    end
    return false
end

function ui_handle_market_click(mx, my)
    if not ui.expansion_buttons.market then return false end

    for key, btn in pairs(ui.expansion_buttons.market) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            if btn.type == "select" then
                ui.market_selected = btn.idx
                return true
            elseif btn.type == "buy" then
                if market_buy then
                    market_buy(btn.id, ui.market_quantity)
                    return true
                end
            elseif btn.type == "sell" then
                if market_sell then
                    market_sell(btn.id, ui.market_quantity)
                    return true
                end
            elseif btn.type == "qty_up" then
                ui.market_quantity = min(100, ui.market_quantity + 1)
                return true
            elseif btn.type == "qty_down" then
                ui.market_quantity = max(1, ui.market_quantity - 1)
                return true
            end
        end
    end
    return false
end
