-- File access is granted by the app for this placed widget.
local files = {}

function files.read(name)
    if not PM.files then return nil, "File storage requires an updated Project Manager Next build." end
    return PM.files.read(name)
end

function files.write(name, text)
    if not PM.files then return nil, "File storage requires an updated Project Manager Next build." end
    return PM.files.write(name, text)
end

return files
