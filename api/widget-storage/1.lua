-- Access variables declared by the widget through Project Manager Next.
local storage = {}

function storage.get(key)
    return PM.data.get(key)
end

function storage.set(key, value)
    return PM.data.set(key, value)
end

function storage.id()
    return PM.data.id()
end

return storage
