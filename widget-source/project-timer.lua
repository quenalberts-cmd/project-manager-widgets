-- @api widget-timers@1 as timers
-- @api widget-ui@1 as ui
-- @api widget-formatting@1 as format
-- @api widget-events@1 as events

local function repaint(elapsed, running)
    local total = math.floor(elapsed / 1000)
    local hours = math.floor(total / 3600)
    local minutes = math.floor(total / 60) % 60
    local seconds = total % 60
    ui.set("timer", { text = string.format("%02d:%02d:%02d", hours, minutes, seconds) })
    ui.set("toggle", { text = running and "Stop" or "Play" })
end

local timer = timers.stopwatch(repaint)

events.on("widget.ready", function()
    format.set("layout", { alignment = "center" })
    format.set("timer", { alignment = "center", fontSize = 70, fontFamily = "Segoe UI" })
end)

return Widget {
    id = "custom.timer",
    name = "Project Timer",
    version = "1.3.0",
    scope = "activeProject",
    size = { 3, 5 },
    permissions = {},
    formatting = {
        layout = { alignment = "center" },
        timer = { alignment = "center", fontSize = 70, fontFamily = "Segoe UI" }
    },
    layout = Stack { gap = 24,
        Text { id = "timer", "00:00:00" },
        Row { gap = 8,
            Button { id = "toggle", action = "toggle", "Play" },
            Button { action = "reset", "Reset" }
        }
    },
    actions = {
        toggle = function()
            if timer.isRunning() then
                timer.stop()
            else
                timer.play()
            end
        end,
        reset = function()
            timer.reset()
        end
    }
}
