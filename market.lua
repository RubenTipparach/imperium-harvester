-- Market System
-- Stock trading with commodities

market = {
    unlocked = false,          -- Requires market_access tech
    commodities = {},          -- Unlocked commodity IDs
    portfolio = {},            -- Owned shares {[commodity_id] = shares}
    prices = {},               -- Current prices {[commodity_id] = price}
    price_history = {},        -- Price history for graphs {[commodity_id] = {prices}}
    news = {},                 -- Recent news affecting prices
}

-- Commodity definitions - unlocked by conquering planets
COMMODITIES = {
    spice_futures = {
        id = "spice_futures",
        name = "Spice Futures",
        desc = "Standard spice contracts",
        unlocked_by = 1,       -- Planet 1
        base_price = 100,
        volatility = 0.15,
        color = COL_ORANGE
    },
    water_rights = {
        id = "water_rights",
        name = "Water Rights",
        desc = "Precious moisture shares",
        unlocked_by = 3,       -- Planet 3 (Giedi Prime)
        base_price = 250,
        volatility = 0.10,
        color = COL_BLUE
    },
    weapons_tech = {
        id = "weapons_tech",
        name = "Weapons Tech",
        desc = "Military R&D shares",
        unlocked_by = 5,       -- Planet 5
        base_price = 500,
        volatility = 0.25,
        color = COL_RED
    },
    guild_tokens = {
        id = "guild_tokens",
        name = "Guild Tokens",
        desc = "Spacing Guild transit credits",
        unlocked_by = 7,       -- Planet 7
        base_price = 1000,
        volatility = 0.05,     -- Stable but expensive
        color = COL_PURPLE
    },
    imperial_bonds = {
        id = "imperial_bonds",
        name = "Imperial Bonds",
        desc = "Emperor's treasury bonds",
        unlocked_by = 10,      -- Final planet
        base_price = 2500,
        volatility = 0.02,     -- Very stable
        color = COL_YELLOW
    }
}

-- Maximum price history entries for graphs
MAX_PRICE_HISTORY = 60

function market_init()
    -- Initialize prices for all commodities
    for id, commodity in pairs(COMMODITIES) do
        market.prices[id] = commodity.base_price
        market.price_history[id] = {commodity.base_price}
        market.portfolio[id] = 0
    end

    -- Check which commodities are unlocked
    market_update_unlocked()
end

function market_update()
    if not market.unlocked then return end

    -- Update prices every second
    if game.tick % 60 == 0 then
        market_update_prices()
    end

    -- Random news events every 30 seconds
    if game.tick % 1800 == 0 then
        if rnd(1) < 0.3 then
            market_generate_news()
        end
    end

    -- Decay news effects
    for i = #market.news, 1, -1 do
        market.news[i].duration -= 1
        if market.news[i].duration <= 0 then
            deli(market.news, i)
        end
    end
end

function market_update_prices()
    for id, commodity in pairs(COMMODITIES) do
        if market.commodities[id] then
            local current = market.prices[id]

            -- Base random walk
            local change = (rnd(1) - 0.5) * commodity.volatility * current

            -- Mean reversion (pull toward base price)
            local mean_pull = (commodity.base_price - current) * 0.02

            -- Apply news effects
            local news_effect = 0
            for _, news in ipairs(market.news) do
                if news.commodity == id or news.commodity == "all" then
                    news_effect += news.price_effect * current
                end
            end

            -- Calculate new price
            local new_price = current + change + mean_pull + news_effect

            -- Ensure minimum price
            market.prices[id] = max(10, new_price)

            -- Track history
            add(market.price_history[id], market.prices[id])
            if #market.price_history[id] > MAX_PRICE_HISTORY then
                deli(market.price_history[id], 1)
            end
        end
    end
end

function market_update_unlocked()
    market.commodities = {}
    for id, commodity in pairs(COMMODITIES) do
        if campaign.planets_conquered[commodity.unlocked_by] then
            market.commodities[id] = true
        end
    end
end

function market_buy(commodity_id, shares)
    if not market.unlocked then
        notifications_spawn_alert("Research Market Access!", COL_RED)
        return false
    end

    if not market.commodities[commodity_id] then
        notifications_spawn_alert("Commodity locked!", COL_RED)
        return false
    end

    local price = market.prices[commodity_id]
    local cost = flr(price * shares)

    if resources.credits < cost then
        notifications_spawn_alert("Need " .. cost .. " credits", COL_RED)
        return false
    end

    resources.credits -= cost
    market.portfolio[commodity_id] = (market.portfolio[commodity_id] or 0) + shares

    local commodity = COMMODITIES[commodity_id]
    notifications_spawn_alert("Bought " .. shares .. " " .. commodity.name, COL_GREEN)
    return true
end

function market_sell(commodity_id, shares)
    if not market.unlocked then
        notifications_spawn_alert("Research Market Access!", COL_RED)
        return false
    end

    local owned = market.portfolio[commodity_id] or 0
    if owned < shares then
        notifications_spawn_alert("Not enough shares!", COL_RED)
        return false
    end

    local price = market.prices[commodity_id]
    local revenue = flr(price * shares)

    -- Apply market bonus from colonization
    local market_bonus = colonization_get_market_bonus and colonization_get_market_bonus() or 0
    revenue = flr(revenue * (1 + market_bonus))

    -- Apply free market policy bonus
    if politics_is_policy_active and politics_is_policy_active("free_market") then
        revenue = flr(revenue * 1.2)
    end

    resources.credits += revenue
    market.portfolio[commodity_id] = owned - shares

    local commodity = COMMODITIES[commodity_id]
    notifications_spawn_alert("Sold " .. shares .. " for " .. revenue, COL_LIME)
    return true
end

function market_get_portfolio_value()
    local total = 0
    for id, shares in pairs(market.portfolio) do
        if shares > 0 then
            total += shares * (market.prices[id] or 0)
        end
    end
    return flr(total)
end

function market_get_shares(commodity_id)
    return market.portfolio[commodity_id] or 0
end

function market_get_price(commodity_id)
    return market.prices[commodity_id] or 0
end

function market_get_price_change(commodity_id)
    local history = market.price_history[commodity_id]
    if not history or #history < 2 then return 0 end

    local current = history[#history]
    local previous = history[#history - 1]
    return current - previous
end

function market_get_price_trend(commodity_id)
    local history = market.price_history[commodity_id]
    if not history or #history < 5 then return 0 end

    local recent_avg = 0
    local old_avg = 0
    local half = flr(#history / 2)

    for i = half + 1, #history do
        recent_avg += history[i]
    end
    recent_avg /= (#history - half)

    for i = 1, half do
        old_avg += history[i]
    end
    old_avg /= half

    return recent_avg - old_avg
end

function market_generate_news()
    local news_templates = {
        {text = "Spice shortage!", commodity = "spice_futures", effect = 0.1, duration = 300},
        {text = "Spice glut!", commodity = "spice_futures", effect = -0.1, duration = 300},
        {text = "Water crisis!", commodity = "water_rights", effect = 0.15, duration = 240},
        {text = "Weapons demand up!", commodity = "weapons_tech", effect = 0.2, duration = 180},
        {text = "Guild strike!", commodity = "guild_tokens", effect = -0.05, duration = 360},
        {text = "Imperial expansion!", commodity = "imperial_bonds", effect = 0.03, duration = 420},
        {text = "Market boom!", commodity = "all", effect = 0.05, duration = 180},
        {text = "Market crash!", commodity = "all", effect = -0.08, duration = 180}
    }

    local template = news_templates[flr(rnd(#news_templates)) + 1]

    -- Only add if commodity is unlocked or affects all
    if template.commodity == "all" or market.commodities[template.commodity] then
        add(market.news, {
            text = template.text,
            commodity = template.commodity,
            price_effect = template.effect,
            duration = template.duration
        })

        notifications_spawn_alert("NEWS: " .. template.text, COL_YELLOW)
    end
end

-- Draw sparkline graph for a commodity
function market_draw_sparkline(commodity_id, x, y, w, h)
    local history = market.price_history[commodity_id]
    if not history or #history < 2 then return end

    local commodity = COMMODITIES[commodity_id]
    local col = commodity and commodity.color or COL_WHITE

    -- Find min/max
    local min_val = 999999
    local max_val = 0
    for _, price in ipairs(history) do
        min_val = min(min_val, price)
        max_val = max(max_val, price)
    end

    -- Avoid division by zero
    local range = max_val - min_val
    if range < 1 then range = 1 end

    -- Draw line
    local step_x = w / (#history - 1)
    local prev_px, prev_py = nil, nil

    for i, price in ipairs(history) do
        local px = x + (i - 1) * step_x
        local py = y + h - ((price - min_val) / range) * h

        if prev_px then
            line(prev_px, prev_py, px, py, col)
        end

        prev_px = px
        prev_py = py
    end

    -- Draw current price indicator
    if prev_px and prev_py then
        circfill(prev_px, prev_py, 2, col)
    end
end

-- Save market data
function market_save()
    return {
        unlocked = market.unlocked,
        portfolio = market.portfolio,
        prices = market.prices,
        price_history = market.price_history
    }
end

-- Load market data
function market_load(data)
    if data then
        market.unlocked = data.unlocked or false
        market.portfolio = data.portfolio or {}
        market.prices = data.prices or {}
        market.price_history = data.price_history or {}
    end

    -- Ensure all commodities have entries
    for id, commodity in pairs(COMMODITIES) do
        if not market.prices[id] then
            market.prices[id] = commodity.base_price
        end
        if not market.price_history[id] then
            market.price_history[id] = {commodity.base_price}
        end
        if not market.portfolio[id] then
            market.portfolio[id] = 0
        end
    end
end
