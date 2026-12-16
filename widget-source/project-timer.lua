-- @api widget-timers@1 as timers
-- @api widget-ui@1 as ui

-- The built-in Title size is fixed. Three rows of Braille cells make a larger readout.
local digits = {
    ["0"] = { "⡟⡇", "⡇⡇", "⠛⠃" },
    ["1"] = { "⣼⠀", "⢸⠀", "⠛⠃" },
    ["2"] = { "⠛⡇", "⡟⠃", "⠛⠃" },
    ["3"] = { "⠛⡇", "⠛⡇", "⠛⠃" },
    ["4"] = { "⡇⡇", "⠛⡇", "⠀⠃" },
    ["5"] = { "⡟⠃", "⠛⡇", "⠛⠃" },
    ["6"] = { "⡟⠃", "⡟⡇", "⠛⠃" },
    ["7"] = { "⠛⡇", "⠀⡇", "⠀⠃" },
    ["8"] = { "⡟⡇", "⡟⡇", "⠛⠃" },
    ["9"] = { "⡟⡇", "⠛⡇", "⠛⠃" },
    [":"] = { "⡄", "⡄", "⠀" },
}

local function displayTime(time)
    local rows = { {}, {}, {} }
    for digit in time:gmatch(".") do
        for row, pixels in ipairs(digits[digit]) do
            rows[row][#rows[row] + 1] = pixels
        end
    end
    for row, pixels in ipairs(rows) do rows[row] = table.concat(pixels, "⠀") end
    return table.concat(rows, "\n")
end

local function repaint(elapsed, running)
    local total = math.floor(elapsed / 1000)
    local hours = math.floor(total / 3600)
    local minutes = math.floor(total / 60) % 60
    local seconds = total % 60
    ui.set("timer", { text = displayTime(string.format("%02d:%02d:%02d", hours, minutes, seconds)) })
    ui.set("toggle", { text = running and "Stop" or "Play" })
end

local timer = timers.stopwatch(repaint)

return Widget {
    id = "custom.timer",
    name = "Project Timer",
    version = "1.2.0",
    scope = "activeProject",
    size = { 3, 5 },
    permissions = {},
    layout = Stack { gap = 18,
        Title { id = "timer", "⡟⡇⠀⡟⡇⠀⡄⠀⡟⡇⠀⡟⡇⠀⡄⠀⡟⡇⠀⡟⡇\n⡇⡇⠀⡇⡇⠀⡄⠀⡇⡇⠀⡇⡇⠀⡄⠀⡇⡇⠀⡇⡇\n⠛⠃⠀⠛⠃⠀⠀⠀⠛⠃⠀⠛⠃⠀⠀⠀⠛⠃⠀⠛⠃" },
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
