-- Politics System
-- Policies, stability, factions

politics = {
    unlocked = false,          -- Requires politics_tech
    stability = 50,            -- 0-100
    active_policies = {},      -- Currently active policy IDs (max 3)
    faction_standing = {
        house_atreides = 50,
        house_harkonnen = -50,
        fremen = 0,
        spacing_guild = 25,
        emperor = 0
    },
    -- Modifiers from policies
    income_multiplier = 1.0,
    wave_delay_mult = 1.0,
    soldier_cost_mult = 1.0,
    subsidy_timer = 0,
}

-- Maximum active policies
MAX_ACTIVE_POLICIES = 3

-- Policy definitions
POLICIES = {
    high_taxes = {
        id = "high_taxes",
        name = "High Taxation",
        desc = "+50% income, -15 stability",
        icon_col = COL_YELLOW,
        effect = function()
            politics.income_multiplier *= 1.5
        end,
        on_activate = function()
            politics.stability -= 15
        end,
        on_deactivate = function()
            politics.income_multiplier /= 1.5
            politics.stability += 15
        end
    },
    martial_law = {
        id = "martial_law",
        name = "Martial Law",
        desc = "+30 stability, -30% income, waves 2x slower",
        icon_col = COL_RED,
        effect = function()
            politics.income_multiplier *= 0.7
            politics.wave_delay_mult *= 2.0
        end,
        on_activate = function()
            politics.stability += 30
        end,
        on_deactivate = function()
            politics.income_multiplier /= 0.7
            politics.wave_delay_mult /= 2.0
            politics.stability -= 30
        end
    },
    open_borders = {
        id = "open_borders",
        name = "Open Borders",
        desc = "+25% trade income, waves 25% faster",
        icon_col = COL_GREEN,
        effect = function()
            economy.trade_bonus *= 1.25
            politics.wave_delay_mult *= 0.75
        end,
        on_activate = function() end,
        on_deactivate = function()
            economy.trade_bonus /= 1.25
            politics.wave_delay_mult /= 0.75
        end
    },
    conscription = {
        id = "conscription",
        name = "Conscription",
        desc = "Soldiers cost 50% less, -10 stability",
        icon_col = COL_BLUE,
        effect = function()
            politics.soldier_cost_mult *= 0.5
        end,
        on_activate = function()
            politics.stability -= 10
        end,
        on_deactivate = function()
            politics.soldier_cost_mult /= 0.5
            politics.stability += 10
        end
    },
    free_market = {
        id = "free_market",
        name = "Free Market",
        desc = "+20% market returns, -5 stability",
        icon_col = COL_LIME,
        effect = function()
            -- Market bonus applied in market system
        end,
        on_activate = function()
            politics.stability -= 5
        end,
        on_deactivate = function()
            politics.stability += 5
        end
    },
    isolationism = {
        id = "isolationism",
        name = "Isolationism",
        desc = "+20 stability, -25% all income",
        icon_col = COL_PURPLE,
        effect = function()
            politics.income_multiplier *= 0.75
        end,
        on_activate = function()
            politics.stability += 20
        end,
        on_deactivate = function()
            politics.income_multiplier /= 0.75
            politics.stability -= 20
        end
    }
}

-- Stability effect thresholds
STABILITY_EFFECTS = {
    {threshold = 0, name = "Civil Unrest", production_mult = 0.5, rebel_mult = 2.0, color = COL_RED},
    {threshold = 20, name = "Tense", production_mult = 0.8, rebel_mult = 1.5, color = COL_ORANGE},
    {threshold = 40, name = "Normal", production_mult = 1.0, rebel_mult = 1.0, color = COL_YELLOW},
    {threshold = 60, name = "Prosperous", production_mult = 1.1, rebel_mult = 0.8, color = COL_GREEN},
    {threshold = 80, name = "Golden Age", production_mult = 1.25, rebel_mult = 0.5, color = COL_LIME}
}

function politics_init()
    politics.stability = 50
    politics.active_policies = {}
    politics.income_multiplier = 1.0
    politics.wave_delay_mult = 1.0
    politics.soldier_cost_mult = 1.0
    politics.subsidy_timer = 0

    -- Re-apply active policies
    for _, policy_id in ipairs(politics.active_policies) do
        local policy = POLICIES[policy_id]
        if policy and policy.effect then
            policy.effect()
        end
    end
end

function politics_update()
    if not politics.unlocked then return end

    -- Clamp stability
    politics.stability = mid(0, politics.stability, 100)

    -- Apply stability effects to game systems
    local effect = politics_get_stability_effect()

    -- Civil unrest can spawn random rebels
    if effect.rebel_mult > 1.0 and game.tick % 600 == 0 then
        if rnd(1) < 0.1 * (effect.rebel_mult - 1.0) then
            -- Spawn a random rebel (handled by enemies system)
            if enemies_spawn_rebel then
                enemies_spawn_rebel()
            end
        end
    end

    -- Very low stability can cause harvester sabotage
    if politics.stability < 20 and game.tick % 900 == 0 then
        if rnd(1) < 0.05 then
            -- Damage a random harvester
            if #harvesters.list > 0 then
                local h = harvesters.list[flr(rnd(#harvesters.list)) + 1]
                h.health -= 20
                notifications_spawn_alert("Sabotage! Harvester damaged!", COL_RED)
            end
        end
    end
end

function politics_get_stability_effect()
    for i = #STABILITY_EFFECTS, 1, -1 do
        if politics.stability >= STABILITY_EFFECTS[i].threshold then
            return STABILITY_EFFECTS[i]
        end
    end
    return STABILITY_EFFECTS[1]
end

function politics_toggle_policy(policy_id)
    local policy = POLICIES[policy_id]
    if not policy then return false end

    if not politics.unlocked then
        notifications_spawn_alert("Research Politics first!", COL_RED)
        return false
    end

    -- Check if already active
    local active_index = nil
    for i, id in ipairs(politics.active_policies) do
        if id == policy_id then
            active_index = i
            break
        end
    end

    if active_index then
        -- Deactivate
        if policy.on_deactivate then
            policy.on_deactivate()
        end
        deli(politics.active_policies, active_index)
        notifications_spawn_alert(policy.name .. " disabled", COL_LIGHT_GRAY)
        return true
    else
        -- Activate
        if #politics.active_policies >= MAX_ACTIVE_POLICIES then
            notifications_spawn_alert("Max " .. MAX_ACTIVE_POLICIES .. " policies!", COL_RED)
            return false
        end

        add(politics.active_policies, policy_id)
        if policy.on_activate then
            policy.on_activate()
        end
        if policy.effect then
            policy.effect()
        end
        notifications_spawn_alert(policy.name .. " enabled", COL_GREEN)
        return true
    end
end

function politics_is_policy_active(policy_id)
    for _, id in ipairs(politics.active_policies) do
        if id == policy_id then
            return true
        end
    end
    return false
end

function politics_get_production_mult()
    local effect = politics_get_stability_effect()
    return effect.production_mult * politics.income_multiplier
end

function politics_get_rebel_spawn_mult()
    local effect = politics_get_stability_effect()
    return effect.rebel_mult
end

function politics_change_stability(amount)
    politics.stability = mid(0, politics.stability + amount, 100)

    if amount > 0 then
        notifications_spawn_float(SW / 2, 50, "+" .. amount .. " Stability", COL_GREEN)
    else
        notifications_spawn_float(SW / 2, 50, amount .. " Stability", COL_RED)
    end
end

function politics_change_faction_standing(faction, amount)
    if politics.faction_standing[faction] then
        politics.faction_standing[faction] = mid(-100, politics.faction_standing[faction] + amount, 100)
    end
end

function politics_get_faction_standing(faction)
    return politics.faction_standing[faction] or 0
end

-- Save politics data
function politics_save()
    return {
        unlocked = politics.unlocked,
        stability = politics.stability,
        active_policies = politics.active_policies,
        faction_standing = politics.faction_standing
    }
end

-- Load politics data
function politics_load(data)
    if data then
        politics.unlocked = data.unlocked or false
        politics.stability = data.stability or 50
        politics.active_policies = data.active_policies or {}
        politics.faction_standing = data.faction_standing or politics.faction_standing
    end
end
