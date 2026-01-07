-- Floating text and alert notifications

notifications = {
    floating_texts = {},
    alerts = {}
}

function notifications_init()
    notifications.floating_texts = {}
    notifications.alerts = {}
end

function notifications_update()
    -- Update floating texts
    for i = #notifications.floating_texts, 1, -1 do
        local ft = notifications.floating_texts[i]
        ft.y += ft.vy
        ft.life -= 1

        -- Slow down as it rises
        ft.vy *= 0.95

        if ft.life <= 0 then
            deli(notifications.floating_texts, i)
        end
    end

    -- Update alerts
    for i = #notifications.alerts, 1, -1 do
        local alert = notifications.alerts[i]
        alert.life -= 1

        if alert.life <= 0 then
            deli(notifications.alerts, i)
        end
    end
end

function notifications_draw()
    -- Draw floating texts
    for ft in all(notifications.floating_texts) do
        -- Fade out effect based on remaining life
        local alpha = ft.life / ft.max_life
        local col = ft.color

        -- Draw with slight shadow for visibility
        print(ft.text, ft.x + 1, ft.y + 1, COL_BLACK)
        print(ft.text, ft.x, ft.y, col)
    end

    -- Draw alerts (center top of screen)
    local alert_y = UI_TOP_BAR_HEIGHT + 5
    for alert in all(notifications.alerts) do
        -- Measure text width by printing off-screen
        local text_w = print(alert.text, 0, -1000)
        local x = (SW - text_w) / 2

        -- Background box
        rectfill(x - 5, alert_y - 2, x + text_w + 5, alert_y + 8, COL_BLACK)
        rect(x - 5, alert_y - 2, x + text_w + 5, alert_y + 8, alert.color)

        -- Text
        print(alert.text, x, alert_y, alert.color)

        alert_y += 14
    end
end

-- Spawn a floating text that rises and fades
function notifications_spawn_float(x, y, text, color)
    -- Measure text width properly using print's return value
    local text_w = print(text, 0, -1000)
    add(notifications.floating_texts, {
        x = x - text_w / 2,  -- Center the text properly
        y = y,
        text = text,
        color = color or COL_WHITE,
        vy = -1.5,           -- Initial upward velocity
        life = 45,
        max_life = 45
    })
end

-- Spawn a centered alert message
function notifications_spawn_alert(text, color, duration)
    add(notifications.alerts, {
        text = text,
        color = color or COL_WHITE,
        life = duration or 180
    })
end
