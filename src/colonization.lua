-- Colonization System
-- Build settlements on planets for passive income and bonuses

colonization = {
    unlocked = false,          -- Requires colonization_tech
    settlements = {},          -- List of built settlements on current planet
    building = nil,            -- Currently building settlement
    build_progress = 0,        -- Build progress (0-100)
    all_settlements = {},      -- Persistent settlements across all planets {[planet_id] = {settlements}}
}

-- Settlement type definitions
SETTLEMENT_TYPES = {
    outpost = {
        id = "outpost",
        name = "Mining Outpost",
        desc = "Basic spice extraction facility",
        cost = 5000,
        build_time = 1200,     -- 20 seconds at 60fps
        income = 10,           -- Credits per second
        spice_bonus = 0.1,     -- +10% spice collection
        max_per_planet = 2,
        requires = nil
    },
    colony = {
        id = "colony",
        name = "Full Colony",
        desc = "Large settlement with workers",
        cost = 15000,
        build_time = 3600,     -- 60 seconds
        income = 50,           -- Credits per second
        spice_bonus = 0.25,    -- +25% spice collection
        population_cap = 500,
        max_per_planet = 1,
        requires = "outpost"   -- Must have outpost first
    },
    trade_hub = {
        id = "trade_hub",
        name = "Trade Hub",
        desc = "Interplanetary trading post",
        cost = 25000,
        build_time = 2400,     -- 40 seconds
        income = 100,          -- Credits per second
        spice_bonus = 0,
        market_bonus = 0.15,   -- +15% market returns
        max_per_planet = 1,
        requires = "outpost"
    },
    refinery = {
        id = "refinery",
        name = "Spice Refinery",
        desc = "Advanced spice processing",
        cost = 20000,
        build_time = 3000,     -- 50 seconds
        income = 25,
        spice_bonus = 0.5,     -- +50% spice collection
        max_per_planet = 1,
        requires = "colony"
    }
}

function colonization_init()
    colonization.settlements = {}
    colonization.building = nil
    colonization.build_progress = 0

    -- Load settlements for current planet
    local planet_id = campaign.current_planet
    if colonization.all_settlements[planet_id] then
        colonization.settlements = colonization.all_settlements[planet_id]
    end
end

function colonization_update()
    if not colonization.unlocked then return end

    -- Update building progress
    if colonization.building then
        local settlement_type = SETTLEMENT_TYPES[colonization.building]
        colonization.build_progress += 1

        if colonization.build_progress >= settlement_type.build_time then
            -- Building complete!
            colonization_complete_building()
        end
    end

    -- Generate passive income from settlements
    if game.tick % 60 == 0 then  -- Every second
        local total_income = colonization_get_total_income()
        if total_income > 0 then
            resources.credits += total_income
        end
    end
end

function colonization_complete_building()
    local settlement_type = SETTLEMENT_TYPES[colonization.building]

    -- Add settlement to list
    add(colonization.settlements, {
        type = colonization.building,
        built_tick = game.tick
    })

    -- Save to persistent storage
    local planet_id = campaign.current_planet
    colonization.all_settlements[planet_id] = colonization.settlements

    notifications_spawn_alert(settlement_type.name .. " complete!", COL_GREEN)

    -- Apply immediate effects
    colonization_apply_effects()

    colonization.building = nil
    colonization.build_progress = 0
end

function colonization_start_building(settlement_id)
    if colonization.building then
        notifications_spawn_alert("Already building!", COL_RED)
        return false
    end

    local settlement_type = SETTLEMENT_TYPES[settlement_id]
    if not settlement_type then return false end

    -- Check if unlocked
    if not colonization.unlocked then
        notifications_spawn_alert("Research Colonization first!", COL_RED)
        return false
    end

    -- Check requirements
    if settlement_type.requires then
        local has_req = false
        for s in all(colonization.settlements) do
            if s.type == settlement_type.requires then
                has_req = true
                break
            end
        end
        if not has_req then
            local req_name = SETTLEMENT_TYPES[settlement_type.requires].name
            notifications_spawn_alert("Requires " .. req_name, COL_RED)
            return false
        end
    end

    -- Check max per planet
    local count = colonization_count_type(settlement_id)
    if count >= settlement_type.max_per_planet then
        notifications_spawn_alert("Max " .. settlement_type.name .. "s reached!", COL_RED)
        return false
    end

    -- Check cost
    if resources.credits < settlement_type.cost then
        notifications_spawn_alert("Need " .. settlement_type.cost .. " credits", COL_RED)
        return false
    end

    -- Start building
    resources.credits -= settlement_type.cost
    colonization.building = settlement_id
    colonization.build_progress = 0

    notifications_spawn_alert("Building " .. settlement_type.name .. "...", COL_YELLOW)
    return true
end

function colonization_count_type(settlement_id)
    local count = 0
    for s in all(colonization.settlements) do
        if s.type == settlement_id then
            count += 1
        end
    end
    return count
end

function colonization_get_total_income()
    local total = 0
    for s in all(colonization.settlements) do
        local st = SETTLEMENT_TYPES[s.type]
        if st then
            total += st.income
        end
    end
    return total
end

function colonization_get_spice_bonus()
    local bonus = 0
    for s in all(colonization.settlements) do
        local st = SETTLEMENT_TYPES[s.type]
        if st and st.spice_bonus then
            bonus += st.spice_bonus
        end
    end
    return bonus
end

function colonization_get_market_bonus()
    local bonus = 0
    for s in all(colonization.settlements) do
        local st = SETTLEMENT_TYPES[s.type]
        if st and st.market_bonus then
            bonus += st.market_bonus
        end
    end
    return bonus
end

function colonization_apply_effects()
    -- Apply spice bonus to resource multiplier
    local spice_bonus = colonization_get_spice_bonus()
    resources.colony_spice_mult = 1 + spice_bonus
end

function colonization_can_build(settlement_id)
    if not colonization.unlocked then return false end
    if colonization.building then return false end

    local settlement_type = SETTLEMENT_TYPES[settlement_id]
    if not settlement_type then return false end

    -- Check requirements
    if settlement_type.requires then
        local has_req = false
        for s in all(colonization.settlements) do
            if s.type == settlement_type.requires then
                has_req = true
                break
            end
        end
        if not has_req then return false end
    end

    -- Check max per planet
    local count = colonization_count_type(settlement_id)
    if count >= settlement_type.max_per_planet then return false end

    -- Check cost
    if resources.credits < settlement_type.cost then return false end

    return true
end

-- Save colonization data
function colonization_save()
    return {
        unlocked = colonization.unlocked,
        all_settlements = colonization.all_settlements
    }
end

-- Load colonization data
function colonization_load(data)
    if data then
        colonization.unlocked = data.unlocked or false
        colonization.all_settlements = data.all_settlements or {}
    end
end

-- Get total settlements across all planets
function colonization_get_total_count()
    local count = 0
    for planet_id, settlements in pairs(colonization.all_settlements) do
        count += #settlements
    end
    return count
end
