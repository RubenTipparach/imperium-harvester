-- Base structure at top of planet

base = {
    x = 0,
    y = 0,
    level = 1,
    max_harvesters = 3,
    max_mercenaries = 5,
    max_soldiers = 3,
    refineries = 0,
    refine_rate = 0,
    shields = 0,
    shield_max = 0,
    turrets = 0
}

function base_init()
    -- Position base at top center of planet (angle 0.5)
    base.x, base.y = planet_angle_to_screen(0.5, -5)
    base.level = 1
    base.max_harvesters = MAX_HARVESTERS_BASE
    base.max_mercenaries = 5
    base.max_soldiers = 3
    base.refineries = 0
    base.refine_rate = 0
    base.shields = 0
    base.shield_max = 0
end

function base_update()
    -- Refine spice if we have refineries
    if base.refineries > 0 and resources.spice > 0 then
        local refine_amount = base.refine_rate / 60  -- Per frame
        refine_amount = min(refine_amount, resources.spice)
        resources.spice -= refine_amount
        resources.spice_refined += refine_amount
        resources.credits += refine_amount * 2  -- Refined spice worth 2x
    end

    -- Regenerate shields
    if base.shield_max > 0 and base.shields < base.shield_max then
        base.shields = min(base.shield_max, base.shields + 0.01)
    end
end

function base_draw()
    local x, y = base.x, base.y

    -- Draw base building based on level
    -- Level 1: Small outpost
    -- Level 2+: Larger structures

    -- Foundation
    rectfill(x - 12, y, x + 12, y + 8, COL_DARK_GRAY)

    -- Main building
    rectfill(x - 10, y - 12, x + 10, y, COL_LIGHT_GRAY)
    rectfill(x - 8, y - 10, x + 8, y - 2, COL_DARK_GRAY)

    -- Roof
    line(x - 12, y - 12, x, y - 20, COL_LIGHT_GRAY)
    line(x, y - 20, x + 12, y - 12, COL_LIGHT_GRAY)
    line(x - 11, y - 12, x, y - 18, COL_WHITE)

    -- Flag pole
    line(x, y - 20, x, y - 30, COL_BROWN)
    -- Flag
    rectfill(x + 1, y - 30, x + 8, y - 25, COL_RED)

    -- Windows (if upgraded)
    if base.level >= 2 then
        rectfill(x - 6, y - 8, x - 3, y - 4, COL_YELLOW)
        rectfill(x + 3, y - 8, x + 6, y - 4, COL_YELLOW)
    end

    -- Antenna (if has refineries)
    if base.refineries > 0 then
        line(x + 10, y - 12, x + 15, y - 22, COL_LIGHT_GRAY)
        pset(x + 15, y - 23, COL_RED)
    end

    -- Shield bubble (if shields active)
    if base.shields > 0 then
        local shield_alpha = base.shields / base.shield_max
        circ(x, y - 10, 25, COL_BLUE)
    end

    -- Draw "BASE" label with drop shadow
    print("BASE", x - 9, y + 13, COL_BLACK)
    print("BASE", x - 10, y + 12, COL_WHITE)
end

function base_take_damage(amount)
    if base.shields > 0 then
        local absorbed = min(base.shields, amount)
        base.shields -= absorbed
        amount -= absorbed
    end
    -- Base is indestructible but could add health later
end
