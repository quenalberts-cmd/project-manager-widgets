-- Read the widget clock and manage recurring callbacks and stopwatches.
local function stopwatch(onChange)
    local elapsed = 0
    local startedAt
    local interval

    local function currentElapsed()
        if startedAt == nil then return elapsed end
        return elapsed + math.max(0, PM.time.now() - startedAt)
    end

    local function notify()
        onChange(currentElapsed(), startedAt ~= nil)
    end

    local function clearInterval()
        if interval == nil then return end
        PM.time.clearInterval(interval)
        interval = nil
    end

    return {
        elapsed = currentElapsed,
        isRunning = function() return startedAt ~= nil end,
        play = function()
            if startedAt ~= nil then return end
            startedAt = PM.time.now()
            interval = PM.time.setInterval(notify, 1000)
            notify()
        end,
        stop = function()
            if startedAt == nil then return end
            elapsed = currentElapsed()
            clearInterval()
            startedAt = nil
            notify()
        end,
        reset = function()
            clearInterval()
            startedAt = nil
            elapsed = 0
            notify()
        end
    }
end

return {
    now = PM.time.now,
    setInterval = PM.time.setInterval,
    clearInterval = PM.time.clearInterval,
    stopwatch = stopwatch
}
