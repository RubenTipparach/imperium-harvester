-- Tech tree / research system

techtree = {
    researching = nil,
    research_progress = 0,
    unlocked = {},
    queue = {},  -- Research queue
    show_unlocked = false,  -- Toggle to show unlocked techs
    scroll_offset = 0,  -- Scroll position for tech list
    scroll_max = 0,  -- Maximum scroll value
    -- Drag scrolling state
    dragging = false,
    drag_start_y = 0,
    drag_start_scroll = 0,
    last_mouse_y = 0
}

-- All available technologies
TECHS = {
    -- ECONOMY - Click Power (5 levels)
    click_power_1 = {
        name = "Mining Tools I",
        desc = "+50% click power",
        cost = 30,
        time = 150,
        category = "economy",
        requires = {},
        effect = function()
            resources.click_multiplier *= 1.5
        end
    },
    click_power_2 = {
        name = "Mining Tools II",
        desc = "+50% click power",
        cost = 100,
        time = 250,
        category = "economy",
        requires = {"click_power_1"},
        effect = function()
            resources.click_multiplier *= 1.5
        end
    },
    click_power_3 = {
        name = "Mining Tools III",
        desc = "+50% click power",
        cost = 300,
        time = 350,
        category = "economy",
        requires = {"click_power_2"},
        effect = function()
            resources.click_multiplier *= 1.5
        end
    },
    click_power_4 = {
        name = "Power Drills I",
        desc = "+100% click power",
        cost = 800,
        time = 500,
        category = "economy",
        requires = {"click_power_3"},
        effect = function()
            resources.click_multiplier *= 2
        end
    },
    click_power_5 = {
        name = "Power Drills II",
        desc = "+100% click power",
        cost = 2000,
        time = 700,
        category = "economy",
        requires = {"click_power_4"},
        effect = function()
            resources.click_multiplier *= 2
        end
    },

    -- ECONOMY - Mining Drones (3 levels)
    auto_clicker_1 = {
        name = "Mining Drones I",
        desc = "Auto-click 1/sec",
        cost = 500,
        time = 600,
        category = "economy",
        requires = {"click_power_2"},
        effect = function()
            resources.auto_click_rate = 1
        end
    },
    auto_clicker_2 = {
        name = "Mining Drones II",
        desc = "Auto-click 2/sec",
        cost = 1500,
        time = 800,
        category = "economy",
        requires = {"auto_clicker_1"},
        effect = function()
            resources.auto_click_rate = 2
        end
    },
    auto_clicker_3 = {
        name = "Mining Drones III",
        desc = "Auto-click 4/sec",
        cost = 4000,
        time = 1000,
        category = "economy",
        requires = {"auto_clicker_2"},
        effect = function()
            resources.auto_click_rate = 4
        end
    },

    -- HARVESTERS - Speed (3 levels)
    harvester_speed_1 = {
        name = "Treads I",
        desc = "+25% harvester speed",
        cost = 100,
        time = 200,
        category = "harvesting",
        requires = {},
        effect = function()
            HARVESTER_SPEED *= 1.25
            for h in all(harvesters.list) do
                h.speed *= 1.25
            end
        end
    },
    harvester_speed_2 = {
        name = "Treads II",
        desc = "+25% harvester speed",
        cost = 400,
        time = 350,
        category = "harvesting",
        requires = {"harvester_speed_1"},
        effect = function()
            HARVESTER_SPEED *= 1.25
            for h in all(harvesters.list) do
                h.speed *= 1.25
            end
        end
    },
    harvester_speed_3 = {
        name = "Treads III",
        desc = "+50% harvester speed",
        cost = 1200,
        time = 500,
        category = "harvesting",
        requires = {"harvester_speed_2"},
        effect = function()
            HARVESTER_SPEED *= 1.5
            for h in all(harvesters.list) do
                h.speed *= 1.5
            end
        end
    },

    -- HARVESTERS - Capacity (3 levels)
    harvester_capacity_1 = {
        name = "Cargo I",
        desc = "+25% capacity",
        cost = 150,
        time = 250,
        category = "harvesting",
        requires = {},
        effect = function()
            HARVESTER_CAPACITY *= 1.25
            for h in all(harvesters.list) do
                h.capacity *= 1.25
            end
        end
    },
    harvester_capacity_2 = {
        name = "Cargo II",
        desc = "+25% capacity",
        cost = 500,
        time = 400,
        category = "harvesting",
        requires = {"harvester_capacity_1"},
        effect = function()
            HARVESTER_CAPACITY *= 1.25
            for h in all(harvesters.list) do
                h.capacity *= 1.25
            end
        end
    },
    harvester_capacity_3 = {
        name = "Cargo III",
        desc = "+50% capacity",
        cost = 1500,
        time = 600,
        category = "harvesting",
        requires = {"harvester_capacity_2"},
        effect = function()
            HARVESTER_CAPACITY *= 1.5
            for h in all(harvesters.list) do
                h.capacity *= 1.5
            end
        end
    },

    -- HARVESTERS - Slots (3 levels)
    harvester_slot_1 = {
        name = "Extra Bay I",
        desc = "+1 max harvester",
        cost = 300,
        time = 400,
        category = "harvesting",
        requires = {"harvester_speed_1"},
        effect = function()
            base.max_harvesters += 1
        end
    },
    harvester_slot_2 = {
        name = "Extra Bay II",
        desc = "+1 max harvester",
        cost = 800,
        time = 600,
        category = "harvesting",
        requires = {"harvester_slot_1"},
        effect = function()
            base.max_harvesters += 1
        end
    },
    harvester_slot_3 = {
        name = "Extra Bay III",
        desc = "+2 max harvesters",
        cost = 2000,
        time = 900,
        category = "harvesting",
        requires = {"harvester_slot_2"},
        effect = function()
            base.max_harvesters += 2
        end
    },

    -- HARVESTERS - Armor (3 levels)
    harvester_armor_1 = {
        name = "Armor I",
        desc = "+25% harvester HP",
        cost = 400,
        time = 350,
        category = "harvesting",
        requires = {"harvester_capacity_1"},
        effect = function()
            for h in all(harvesters.list) do
                h.max_health *= 1.25
                h.health *= 1.25
            end
        end
    },
    harvester_armor_2 = {
        name = "Armor II",
        desc = "+25% harvester HP",
        cost = 1000,
        time = 500,
        category = "harvesting",
        requires = {"harvester_armor_1"},
        effect = function()
            for h in all(harvesters.list) do
                h.max_health *= 1.25
                h.health *= 1.25
            end
        end
    },
    harvester_armor_3 = {
        name = "Armor III",
        desc = "+50% harvester HP",
        cost = 2500,
        time = 700,
        category = "harvesting",
        requires = {"harvester_armor_2"},
        effect = function()
            for h in all(harvesters.list) do
                h.max_health *= 1.5
                h.health *= 1.5
            end
        end
    },

    -- REFINING
    refinery = {
        name = "Spice Refinery",
        desc = "Convert spice to credits",
        cost = 200,
        time = 400,
        category = "refining",
        requires = {},
        effect = function()
            base.refineries = 1
            base.refine_rate = 1
        end
    },
    refinery_upgrade = {
        name = "Efficient Processing",
        desc = "+100% refine speed",
        cost = 500,
        time = 500,
        category = "refining",
        requires = {"refinery"},
        effect = function()
            base.refine_rate *= 2
        end
    },

    -- MILITARY
    barracks = {
        name = "Barracks",
        desc = "Train soldiers",
        cost = 400,
        time = 500,
        category = "military",
        requires = {},
        effect = function()
            military.soldiers_unlocked = true
        end
    },
    soldier_training = {
        name = "Combat Training",
        desc = "+50% soldier damage",
        cost = 600,
        time = 400,
        category = "military",
        requires = {"barracks"},
        effect = function()
            for s in all(military.soldiers) do
                s.damage *= 1.5
            end
        end
    },

    -- DEFENSE
    shields = {
        name = "Shield Generator",
        desc = "Base shields",
        cost = 800,
        time = 600,
        category = "defense",
        requires = {"barracks"},
        effect = function()
            base.shield_max = 100
            base.shields = 100
        end
    },

    -- ORBITAL
    hangar = {
        name = "Fighter Hangar",
        desc = "Build fighters",
        cost = 1000,
        time = 800,
        category = "orbital",
        requires = {"barracks"},
        effect = function()
            military.fighters_unlocked = true
        end
    },
    carryall = {
        name = "Carryall Bay",
        desc = "Rescue harvesters",
        cost = 1500,
        time = 900,
        category = "orbital",
        requires = {"harvester_slot_1"},
        effect = function()
            ships.carryall_unlocked = true
            ships_add_carryall()
        end
    },
    orbital_platform = {
        name = "Orbital Platform",
        desc = "Build satellites",
        cost = 3000,
        time = 1200,
        category = "orbital",
        requires = {"hangar", "shields"},
        effect = function()
            military.satellites_unlocked = true
        end
    },

    -- ==========================================
    -- ADVANCED HARVESTING (4 new techs)
    -- ==========================================
    spice_detection = {
        name = "Spice Detection",
        desc = "+50% harvest yield",
        cost = 600,
        time = 450,
        category = "harvesting",
        requires = {"harvester_capacity_2"},
        effect = function()
            resources.harvest_multiplier *= 1.5
        end
    },
    deep_mining = {
        name = "Deep Mining",
        desc = "+100% harvest rate",
        cost = 1200,
        time = 700,
        category = "harvesting",
        requires = {"spice_detection"},
        effect = function()
            HARVESTER_HARVEST_RATE *= 2
            for h in all(harvesters.list) do
                h.harvest_rate *= 2
            end
        end
    },
    harvester_ai = {
        name = "Harvester AI",
        desc = "Smarter pathfinding",
        cost = 800,
        time = 500,
        category = "harvesting",
        requires = {"harvester_speed_2", "harvester_capacity_2"},
        effect = function()
            -- Harvesters prioritize richest deposits
            harvesters.smart_targeting = true
        end
    },
    mega_harvester = {
        name = "Mega Harvester",
        desc = "+2 max harvesters",
        cost = 2000,
        time = 900,
        category = "harvesting",
        requires = {"harvester_slot_2", "deep_mining"},
        effect = function()
            base.max_harvesters += 2
        end
    },

    -- ==========================================
    -- ECONOMY / TRADE (4 new techs)
    -- ==========================================
    trade_routes = {
        name = "Trade Routes",
        desc = "+25% credit income",
        cost = 400,
        time = 400,
        category = "economy",
        requires = {"refinery"},
        effect = function()
            economy.trade_bonus = 1.25
        end
    },
    banking_system = {
        name = "Banking System",
        desc = "Interest on credits",
        cost = 1000,
        time = 600,
        category = "economy",
        requires = {"trade_routes"},
        effect = function()
            economy.interest_rate = 0.001
            economy.banking_unlocked = true
        end
    },
    market_access = {
        name = "Market Access",
        desc = "Unlocks stock market",
        cost = 2500,
        time = 800,
        category = "economy",
        requires = {"banking_system"},
        effect = function()
            economy.market_unlocked = true
            metrics.market_maturity = 1
            -- Unlock market system
            if market then
                market.unlocked = true
                market_init()
            end
            -- Track for campaign UI tabs
            campaign.unlocked_techs = campaign.unlocked_techs or {}
            campaign.unlocked_techs["market_access"] = true
        end
    },
    guild_membership = {
        name = "Guild Membership",
        desc = "-20% all costs",
        cost = 5000,
        time = 1000,
        category = "economy",
        requires = {"market_access"},
        effect = function()
            economy.cost_multiplier = 0.8
        end
    },

    -- ==========================================
    -- POPULATION / SOCIAL (4 new techs)
    -- ==========================================
    housing_complex = {
        name = "Housing Complex",
        desc = "Enables population",
        cost = 300,
        time = 350,
        category = "social",
        requires = {},
        effect = function()
            metrics.population_enabled = true
            metrics.population = 100
            metrics.max_population = 500
        end
    },
    education_center = {
        name = "Education Center",
        desc = "+50% research speed",
        cost = 800,
        time = 500,
        category = "social",
        requires = {"housing_complex"},
        effect = function()
            techtree.research_speed = 1.5
        end
    },
    temple_district = {
        name = "Temple District",
        desc = "Religion events, +10 stab",
        cost = 1500,
        time = 700,
        category = "social",
        requires = {"education_center"},
        effect = function()
            events.religion_enabled = true
            metrics.stability += 10
        end
    },
    entertainment_hub = {
        name = "Entertainment Hub",
        desc = "+20 stability, tourism",
        cost = 2000,
        time = 600,
        category = "social",
        requires = {"housing_complex"},
        effect = function()
            metrics.stability += 20
            events.tourism_enabled = true
        end
    },

    -- ==========================================
    -- ADVANCED MILITARY (4 new techs)
    -- ==========================================
    bomber_hangar = {
        name = "Bomber Hangar",
        desc = "Build bombers",
        cost = 2000,
        time = 900,
        category = "military",
        requires = {"hangar"},
        effect = function()
            military.bombers_unlocked = true
        end
    },
    defensive_turrets = {
        name = "Defensive Turrets",
        desc = "Auto-attack enemies",
        cost = 1500,
        time = 700,
        category = "defense",
        requires = {"shields"},
        effect = function()
            base.turrets_unlocked = true
            base.turrets = 2
        end
    },
    anti_air_tech = {
        name = "Anti-Air Defense",
        desc = "Shoots down missiles & aircraft",
        cost = 2500,
        time = 900,
        category = "defense",
        requires = {"defensive_turrets"},
        effect = function()
            military.anti_air_unlocked = true
        end
    },
    advanced_armor = {
        name = "Advanced Armor",
        desc = "+100% unit HP",
        cost = 1800,
        time = 800,
        category = "military",
        requires = {"soldier_training"},
        effect = function()
            military.armor_bonus = 2.0
            for s in all(military.soldiers) do
                s.max_health *= 2
                s.health *= 2
            end
        end
    },
    elite_training = {
        name = "Elite Training",
        desc = "+100% soldier dmg",
        cost = 2500,
        time = 900,
        category = "military",
        requires = {"advanced_armor"},
        effect = function()
            for s in all(military.soldiers) do
                s.damage *= 2
            end
        end
    },

    -- ==========================================
    -- ORBITAL EXPANSION (4 new techs)
    -- ==========================================
    space_station = {
        name = "Space Station",
        desc = "Orbital command",
        cost = 5000,
        time = 1200,
        category = "orbital",
        requires = {"orbital_platform"},
        effect = function()
            military.max_satellites = (military.max_satellites or 3) + 2
            military.max_fighters = (military.max_fighters or 5) + 5
        end
    },
    cargo_ships = {
        name = "Cargo Ships",
        desc = "Auto-export spice",
        cost = 3000,
        time = 800,
        category = "orbital",
        requires = {"carryall"},
        effect = function()
            ships.cargo_ships_unlocked = true
        end
    },
    space_laser = {
        name = "Orbital Laser",
        desc = "Devastating weapon",
        cost = 10000,
        time = 1500,
        category = "orbital",
        requires = {"space_station", "orbital_platform"},
        effect = function()
            military.space_laser_unlocked = true
        end
    },
    colonization_tech = {
        name = "Colonization",
        desc = "Build settlements on planets",
        cost = 8000,
        time = 1200,
        category = "orbital",
        requires = {"space_station"},
        effect = function()
            events.colonization_enabled = true
            metrics.territories = 1
            -- Unlock colonization system
            if colonization then
                colonization.unlocked = true
                colonization_init()
            end
            -- Track for campaign UI tabs
            campaign.unlocked_techs = campaign.unlocked_techs or {}
            campaign.unlocked_techs["colonization_tech"] = true
        end
    },

    -- ==========================================
    -- EXPANSION SYSTEMS (Terraforming, Politics)
    -- ==========================================
    terraforming_tech = {
        name = "Terraforming",
        desc = "Modify planet conditions",
        cost = 12000,
        time = 1500,
        category = "orbital",
        requires = {"colonization_tech"},
        effect = function()
            -- Unlock terraforming system
            if terraforming then
                terraforming.unlocked = true
                terraforming_init()
            end
            -- Track for campaign UI tabs
            campaign.unlocked_techs = campaign.unlocked_techs or {}
            campaign.unlocked_techs["terraforming_tech"] = true
        end
    },
    politics_tech = {
        name = "Imperial Politics",
        desc = "Enact policies, manage stability",
        cost = 6000,
        time = 900,
        category = "social",
        requires = {"housing_complex"},
        effect = function()
            -- Unlock politics system
            if politics then
                politics.unlocked = true
                politics_init()
            end
            -- Track for campaign UI tabs
            campaign.unlocked_techs = campaign.unlocked_techs or {}
            campaign.unlocked_techs["politics_tech"] = true
        end
    }
}

function techtree_init()
    techtree.researching = nil
    techtree.research_progress = 0
    techtree.unlocked = {}
    techtree.queue = {}
    techtree.show_unlocked = false
    techtree.scroll_offset = 0
    techtree.scroll_max = 0
    resources.auto_click_rate = 0
end

function techtree_update()
    -- Progress research
    if techtree.researching then
        local tech = TECHS[techtree.researching]
        techtree.research_progress += 1

        if techtree.research_progress >= tech.time then
            -- Research complete!
            techtree.unlocked[techtree.researching] = true

            -- Apply effect
            if tech.effect then
                tech.effect()
            end

            notifications_spawn_alert(tech.name .. " complete!", COL_GREEN)
            techtree.researching = nil
            techtree.research_progress = 0

            -- Start next research from queue
            if #techtree.queue > 0 then
                local next_id = techtree.queue[1]
                del(techtree.queue, next_id)
                techtree_start_research_immediate(next_id)
            end
        end
    end

    -- Auto-clicker now handled by mining drones in resources.lua
end

function techtree_can_research(tech_id)
    -- Already unlocked?
    if techtree.unlocked[tech_id] then
        return false, "Already researched"
    end

    -- Already in queue?
    for queued in all(techtree.queue) do
        if queued == tech_id then
            return false, "Already queued"
        end
    end

    -- Currently researching this?
    if techtree.researching == tech_id then
        return false, "Already researching"
    end

    local tech = TECHS[tech_id]
    if not tech then
        return false, "Unknown tech"
    end

    -- Check requirements (must be unlocked OR in queue OR being researched)
    for req in all(tech.requires) do
        local req_satisfied = techtree.unlocked[req] or techtree.researching == req
        if not req_satisfied then
            for queued in all(techtree.queue) do
                if queued == req then req_satisfied = true break end
            end
        end
        if not req_satisfied then
            return false, "Requires " .. TECHS[req].name
        end
    end

    -- Check cost
    if resources.spice < tech.cost then
        return false, "Need " .. tech.cost .. " spice"
    end

    return true
end

function techtree_start_research(tech_id)
    local can, reason = techtree_can_research(tech_id)
    if not can then
        notifications_spawn_alert(reason, COL_RED)
        return false
    end

    local tech = TECHS[tech_id]
    resources_spend(tech.cost)

    -- If already researching, add to queue
    if techtree.researching then
        add(techtree.queue, tech_id)
        notifications_spawn_alert("Queued: " .. tech.name, COL_BLUE)
    else
        techtree.researching = tech_id
        techtree.research_progress = 0
        notifications_spawn_alert("Researching " .. tech.name, COL_BLUE)
    end
    return true
end

-- Start research immediately (used when processing queue)
function techtree_start_research_immediate(tech_id)
    local tech = TECHS[tech_id]
    if not tech then return false end

    -- Check requirements are actually met now
    for req in all(tech.requires) do
        if not techtree.unlocked[req] then
            -- Requirement not met, refund and skip
            notifications_spawn_alert("Skipped " .. tech.name .. " - requirements not met", COL_RED)
            resources.spice += tech.cost  -- Refund
            return false
        end
    end

    techtree.researching = tech_id
    techtree.research_progress = 0
    notifications_spawn_alert("Researching " .. tech.name, COL_BLUE)
    return true
end

function techtree_get_available()
    local available = {}

    for id, tech in pairs(TECHS) do
        if not techtree.unlocked[id] and techtree.researching ~= id then
            -- Check requirements
            local reqs_met = true
            for req in all(tech.requires) do
                if not techtree.unlocked[req] then
                    reqs_met = false
                    break
                end
            end

            if reqs_met then
                add(available, {id = id, tech = tech})
            end
        end
    end

    return available
end

function techtree_get_unlocked()
    local unlocked_list = {}
    for id, tech in pairs(TECHS) do
        if techtree.unlocked[id] then
            add(unlocked_list, {id = id, tech = tech})
        end
    end
    return unlocked_list
end

function techtree_draw_panel()
    -- Semi-transparent overlay (dithered pattern for transparency effect)
    for y = 0, SH - 1, 2 do
        for x = (y / 2) % 2, SW - 1, 2 do
            pset(x, y, COL_BLACK)
        end
    end

    -- Panel (rrectfill takes x, y, width, height, radius, color)
    local px, py = 40, 20
    local pw, ph = 400, 230

    rrectfill(px, py, pw, ph, 4, UI_COL_RESEARCH_BG)
    rrect(px, py, pw, ph, 4, UI_COL_RESEARCH_BORDER)

    -- Title
    local title = "RESEARCH"
    local title_w = print(title, 0, -1000)
    print(title, px + (pw - title_w) / 2, py + 8, UI_COL_TEXT)

    -- Current research progress
    local content_start_y = py + 60
    if techtree.researching then
        local tech = TECHS[techtree.researching]
        local progress = techtree.research_progress / tech.time

        print("Researching: " .. tech.name, px + 10, py + 25, UI_COL_WARNING)

        -- Progress bar
        rectfill(px + 10, py + 38, px + pw - 20, py + 48, UI_COL_BG_DARK)
        rectfill(px + 10, py + 38, px + 10 + (pw - 30) * progress, py + 48, UI_COL_RESEARCH_COMPLETE)
        rect(px + 10, py + 38, px + pw - 20, py + 48, UI_COL_TEXT_DIM)

        local pct = flr(progress * 100)
        print(pct .. "%", px + pw / 2 - 8, py + 40, UI_COL_TEXT)

        -- Show queue
        if #techtree.queue > 0 then
            local queue_txt = "Queue: "
            for i, qid in ipairs(techtree.queue) do
                if i > 1 then queue_txt = queue_txt .. ", " end
                queue_txt = queue_txt .. TECHS[qid].name
                if i >= 3 then queue_txt = queue_txt .. "..." break end
            end
            print(queue_txt, px + 10, py + 52, UI_COL_TEXT_DIM)
        end
    else
        print("Select research:", px + 10, py + 25, UI_COL_TEXT_DIM)
    end

    -- Toggle button for Available/Unlocked view
    local toggle_txt = techtree.show_unlocked and "Available" or "Unlocked"
    ui_draw_button(
        toggle_txt,
        px + pw - 105, py + 5, 75, 16,
        function()
            techtree.show_unlocked = not techtree.show_unlocked
            techtree.scroll_offset = 0  -- Reset scroll when switching views
        end,
        COL_DARK_GRAY,
        true
    )

    -- Get techs to display
    local items = techtree.show_unlocked and techtree_get_unlocked() or techtree_get_available()

    -- Calculate layout
    local cols = 3
    local btn_w = 120
    local row_height = techtree.show_unlocked and 40 or 50
    local rows_needed = ceil(#items / cols)
    local content_height = rows_needed * row_height
    local visible_height = ph - 70  -- Area for tech items

    -- Calculate max scroll
    techtree.scroll_max = max(0, content_height - visible_height)

    -- Clamp scroll offset
    techtree.scroll_offset = mid(0, techtree.scroll_offset, techtree.scroll_max)

    -- Set up clipping region (draw only within panel)
    local clip_y1 = content_start_y
    local clip_y2 = py + ph - 10

    -- Draw items with scroll offset
    local base_ty = content_start_y - techtree.scroll_offset
    local item_idx = 0

    if #items == 0 then
        local msg = techtree.show_unlocked and "No technologies unlocked yet" or "No research available"
        print(msg, px + 10, content_start_y, UI_COL_TEXT_DIM)
    else
        for item in all(items) do
            local row = flr(item_idx / cols)
            local col = item_idx % cols

            local tx = px + 10 + col * (btn_w + 10)
            local ty = base_ty + row * row_height

            -- Only draw if visible (within clipping area)
            if ty + row_height > clip_y1 and ty < clip_y2 then
                local tech = item.tech

                if techtree.show_unlocked then
                    -- Show as completed (green) - only if visible
                    if ty >= clip_y1 - 18 and ty <= clip_y2 then
                        rrectfill(tx, max(ty, clip_y1), btn_w, 18, 2, COL_DARK_GREEN)
                        rrect(tx, max(ty, clip_y1), btn_w, 18, 2, COL_GREEN)

                        if ty >= clip_y1 then
                            local text_w = print(tech.name, 0, -1000)
                            print(tech.name, tx + (btn_w - text_w) / 2, ty + 6, COL_WHITE)
                        end
                    end

                    -- Description below
                    if ty + 22 >= clip_y1 and ty + 22 <= clip_y2 then
                        print(tech.desc, tx + 2, ty + 22, UI_COL_TEXT_DIM)
                    end
                else
                    -- Show available techs
                    local can_afford = resources.spice >= tech.cost
                    local btn_col = can_afford and UI_COL_RESEARCH_AVAILABLE or UI_COL_RESEARCH_LOCKED

                    if ty >= clip_y1 - 18 and ty <= clip_y2 then
                        ui_draw_button(
                            tech.name,
                            tx, ty, btn_w, 18,
                            function()
                                techtree_start_research(item.id)
                            end,
                            btn_col,
                            can_afford
                        )
                    end

                    -- Cost and desc below button
                    if ty + 22 >= clip_y1 and ty + 22 <= clip_y2 then
                        print(tech.cost .. " spice", tx + 2, ty + 22, can_afford and UI_COL_SPICE or UI_COL_TEXT_DISABLED)
                    end
                    if ty + 30 >= clip_y1 and ty + 30 <= clip_y2 then
                        print(tech.desc, tx + 2, ty + 30, UI_COL_TEXT_DIM)
                    end
                end
            end

            item_idx += 1
        end
    end

    -- Draw scrollbar if needed
    if techtree.scroll_max > 0 then
        local sb_x = px + pw - 12
        local sb_y = content_start_y
        local sb_h = visible_height

        -- Scrollbar track
        rectfill(sb_x, sb_y, sb_x + 8, sb_y + sb_h, COL_DARK_GRAY)

        -- Scrollbar thumb
        local thumb_h = max(20, sb_h * (visible_height / content_height))
        local thumb_y = sb_y + (techtree.scroll_offset / techtree.scroll_max) * (sb_h - thumb_h)

        rectfill(sb_x + 1, thumb_y, sb_x + 7, thumb_y + thumb_h, COL_LIGHT_GRAY)

        -- Scroll hint
        if techtree.scroll_offset < techtree.scroll_max then
            print("v", sb_x + 2, sb_y + sb_h - 8, COL_WHITE)
        end
        if techtree.scroll_offset > 0 then
            print("^", sb_x + 2, sb_y + 2, COL_WHITE)
        end
    end

    -- Close button
    ui_draw_button(
        "X",
        px + pw - 25, py + 5, 20, 16,
        function()
            game.show_research = false
        end,
        UI_BTN_DANGER,
        true
    )
end

-- Handle scroll input for research panel
function techtree_handle_scroll(wheel_delta)
    if techtree.scroll_max > 0 then
        techtree.scroll_offset += wheel_delta * 20
        techtree.scroll_offset = mid(0, techtree.scroll_offset, techtree.scroll_max)
    end
end

-- Handle drag scrolling for research panel
function techtree_handle_drag(mx, my, mouse_down)
    -- Panel bounds
    local px, py = 40, 20
    local pw, ph = 400, 230

    if mouse_down then
        if not techtree.dragging then
            -- Start dragging if mouse is within panel area
            if mx >= px and mx <= px + pw and my >= py and my <= py + ph then
                techtree.dragging = true
                techtree.drag_start_y = my
                techtree.drag_start_scroll = techtree.scroll_offset
            end
        else
            -- Continue dragging - update scroll based on drag distance
            local drag_delta = techtree.drag_start_y - my
            techtree.scroll_offset = techtree.drag_start_scroll + drag_delta
            techtree.scroll_offset = mid(0, techtree.scroll_offset, techtree.scroll_max)
        end
        techtree.last_mouse_y = my
    else
        -- Mouse released - stop dragging
        techtree.dragging = false
    end
end
