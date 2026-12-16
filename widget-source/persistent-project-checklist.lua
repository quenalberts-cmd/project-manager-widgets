-- @api widget-storage@1 as storage
-- @api widget-ui@1 as ui
-- @api widget-events@1 as events
-- Persistent per-copy checklist for Project Manager Next.
-- Edit the task names in Variables / Data > Widget data > tasks (one per line).
-- This layout displays up to eight tasks. Enable Lua for the placed widget.
local limit = 8
local function repaint()
    local tasks = storage.get("tasks")
    local completed = storage.get("completed")
    local count = 0
    local total = math.min(#tasks, limit)
    for index = 1, limit do
        local title = tasks[index]
        local checked = false
        if title and title ~= "" then
            local key = index .. ":" .. title
            for _, value in ipairs(completed) do
                if value == key then
                    checked = true
                    count = count + 1
                    break
                end
            end
        end
        ui.set("task" .. index, {
            text = title and ((checked and "☑ " or "☐ ") .. title) or "—",
            enabled = title ~= nil and title ~= ""
        })
    end
    ui.set("summary", { text = count .. " / " .. total .. " completed" })
    ui.set("progress", { value = total > 0 and count / total * 100 or 0 })
end

local function toggle(index)
    local tasks = storage.get("tasks")
    if not tasks[index] or tasks[index] == "" then return end
    local key = index .. ":" .. tasks[index]
    local old = storage.get("completed")
    local nextValues = {}
    local found = false
    for _, value in ipairs(old) do
        if value == key then
            found = true
        else
            -- Keep only entries still linked to one of the visible tasks.
            for i = 1, math.min(#tasks, limit) do
                if value == i .. ":" .. tasks[i] then
                    nextValues[#nextValues + 1] = value
                    break
                end
            end
        end
    end
    if not found then nextValues[#nextValues + 1] = key end
    storage.set("completed", nextValues)
    repaint()
end

events.on("widget.ready", repaint)

return Widget {
    id = "custom.persistent-checklist",
    name = "Persistent Project Checklist",
    version = "1.0.0",
    scope = "activeProject",
    size = { 5, 5 },
    permissions = {},
    variables = {
        tasks = { type = "list", default = {
            "Check client requirements", "Complete floor plans",
            "Complete elevations", "Prepare submission drawings",
            "Submit to municipality"
        } },
        completed = { type = "list", default = {} }
    },
    layout = Stack {
        gap = 6,
        Title "Project Checklist",
        Text { id = "summary", "0 / 5 completed" },
        { type = "ProgressBar", id = "progress", maximum = 100, value = 0 },
        Button { "—", id = "task1", action = "toggle1", enabled = false },
        Button { "—", id = "task2", action = "toggle2", enabled = false },
        Button { "—", id = "task3", action = "toggle3", enabled = false },
        Button { "—", id = "task4", action = "toggle4", enabled = false },
        Button { "—", id = "task5", action = "toggle5", enabled = false },
        Button { "—", id = "task6", action = "toggle6", enabled = false },
        Button { "—", id = "task7", action = "toggle7", enabled = false },
        Button { "—", id = "task8", action = "toggle8", enabled = false },
        Button { "Reset checklist", action = "reset" }
    },
    actions = {
        toggle1 = function() toggle(1) end,
        toggle2 = function() toggle(2) end,
        toggle3 = function() toggle(3) end,
        toggle4 = function() toggle(4) end,
        toggle5 = function() toggle(5) end,
        toggle6 = function() toggle(6) end,
        toggle7 = function() toggle(7) end,
        toggle8 = function() toggle(8) end,
        reset = function()
            storage.set("completed", {})
            repaint()
        end
    }
}
