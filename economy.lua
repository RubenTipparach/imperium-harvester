-- Economy System
-- Banking, trade routes, market access, cost multipliers

economy = {
    -- Trade bonuses
    trade_bonus = 1.0,  -- Multiplier for credit income

    -- Banking
    banking_unlocked = false,
    interest_rate = 0,  -- Interest earned on credits per second

    -- Market
    market_unlocked = false,

    -- Guild membership
    cost_multiplier = 1.0  -- Affects all purchase costs
}

function economy_init()
    economy.trade_bonus = 1.0
    economy.banking_unlocked = false
    economy.interest_rate = 0
    economy.market_unlocked = false
    economy.cost_multiplier = 1.0
end

function economy_update()
    -- Apply banking interest
    if economy.banking_unlocked and economy.interest_rate > 0 then
        if game.tick % 60 == 0 then  -- Every second
            local interest = resources.credits * economy.interest_rate
            if interest >= 1 then
                resources.credits += flr(interest)
            end
        end
    end
end

-- Apply cost multiplier to a base cost
function economy_apply_cost(base_cost)
    return flr(base_cost * economy.cost_multiplier)
end

-- Apply trade bonus to credit income
function economy_apply_trade_bonus(credits)
    return flr(credits * economy.trade_bonus)
end
