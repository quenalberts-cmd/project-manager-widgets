-- @api file-storage@1 as files
-- @api widget-storage@1 as storage
-- @api widget-ui@1 as ui
local function show()
    local text, problem = files.read("notes.txt")
    ui.set("status", { text = text and ("Read " .. #text .. " bytes from notes.txt") or problem })
    ui.set("preview", { text = text or "" })
end

return Widget {
    id = "custom.file-storage-demo",
    name = "Folder Notes",
    size = { 4, 4 },
    permissions = { "files.text" },
    files = { "notes.txt" },
    variables = {
        note = { type = "text", default = "A note from Project Manager Next." }
    },
    layout = Stack {
        Title "Folder Notes",
        Text { id = "status", "Choose a file folder, then read or save notes.txt." },
        Text { id = "preview", "" },
        Button { "Read note", action = "read" },
        Button { "Save widget note", action = "save" }
    },
    actions = {
        read = function() show() end,
        save = function()
            local saved, problem = files.write("notes.txt", storage.get("note"))
            ui.set("status", { text = saved and "Saved notes.txt" or problem })
        end
    }
}
