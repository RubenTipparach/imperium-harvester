-- Button class for easy UI creation

Button = {}
Button.__index = Button

-- Create a new button
-- opts: {x, y, w, h, text, color, hover_color, click_color, disabled_color, on_click, enabled}
function Button.new(opts)
    local self = setmetatable({}, Button)

    self.x = opts.x or 0
    self.y = opts.y or 0
    self.w = opts.w or 50
    self.h = opts.h or 16
    self.text = opts.text or ""
    self.color = opts.color or COL_DARK_GRAY
    self.hover_color = opts.hover_color or (self.color + 1)
    self.click_color = opts.click_color or (self.color + 2)
    self.disabled_color = opts.disabled_color or COL_DARK_GRAY
    self.text_color = opts.text_color or COL_WHITE
    self.disabled_text_color = opts.disabled_text_color or COL_LIGHT_GRAY
    self.on_click = opts.on_click or function() end
    self.enabled = opts.enabled ~= false  -- default true
    self.visible = opts.visible ~= false  -- default true
    self.corner_radius = opts.corner_radius or 1

    -- State
    self.hovered = false
    self.pressed = false

    return self
end

-- Check if point is inside button
function Button:contains(px, py)
    return px >= self.x and px <= self.x + self.w and
           py >= self.y and py <= self.y + self.h
end

-- Update button state (call each frame)
function Button:update()
    if not self.visible then
        self.hovered = false
        self.pressed = false
        return
    end

    local mx, my, mb = mouse()

    self.hovered = self.enabled and self:contains(mx, my)
    self.pressed = self.hovered and (mb & 1) > 0
end

-- Handle click (call when mouse released)
-- Returns true if click was consumed
function Button:handle_click(mx, my)
    if not self.visible or not self.enabled then
        return false
    end

    if self:contains(mx, my) then
        self.on_click()
        return true
    end

    return false
end

-- Draw the button
function Button:draw()
    if not self.visible then return end

    local x, y, w, h = self.x, self.y, self.w, self.h
    local r = self.corner_radius

    -- Determine colors based on state
    local bg_color, text_color

    if not self.enabled then
        bg_color = self.disabled_color
        text_color = self.disabled_text_color
    elseif self.pressed then
        bg_color = min(self.click_color, 15)
        text_color = self.text_color
    elseif self.hovered then
        bg_color = min(self.hover_color, 15)
        text_color = self.text_color
    else
        bg_color = self.color
        text_color = self.text_color
    end

    -- Draw shadow (rrectfill takes x, y, width, height, radius, color)
    rrectfill(x + 1, y + 1, w, h, r, COL_BLACK)

    -- Draw button body
    rrectfill(x, y, w, h, r, bg_color)

    -- Draw highlight on top edge
    if self.enabled and not self.pressed then
        line(x + r, y + 1, x + w - r - 1, y + 1, COL_LIGHT_GRAY)
    end

    -- Draw border when hovered
    if self.hovered then
        rrect(x, y, w, h, r, COL_WHITE)
    end

    -- Draw text centered (measure properly using print)
    local text_w = print(self.text, 0, -1000)
    local text_x = x + (w - text_w) / 2
    local text_y = y + (h - 5) / 2
    print(self.text, text_x, text_y, text_color)
end

-- Set button position
function Button:set_pos(x, y)
    self.x = x
    self.y = y
end

-- Set button text
function Button:set_text(text)
    self.text = text
end

-- Enable/disable button
function Button:set_enabled(enabled)
    self.enabled = enabled
end

-- Show/hide button
function Button:set_visible(visible)
    self.visible = visible
end


-- ButtonGroup: manages multiple buttons
ButtonGroup = {}
ButtonGroup.__index = ButtonGroup

function ButtonGroup.new()
    local self = setmetatable({}, ButtonGroup)
    self.buttons = {}
    return self
end

function ButtonGroup:add(button)
    add(self.buttons, button)
    return button
end

function ButtonGroup:remove(button)
    del(self.buttons, button)
end

function ButtonGroup:clear()
    self.buttons = {}
end

function ButtonGroup:update()
    for btn in all(self.buttons) do
        btn:update()
    end
end

function ButtonGroup:draw()
    for btn in all(self.buttons) do
        btn:draw()
    end
end

function ButtonGroup:handle_click(mx, my)
    for btn in all(self.buttons) do
        if btn:handle_click(mx, my) then
            return true
        end
    end
    return false
end
