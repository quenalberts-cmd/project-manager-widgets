# File storage

Use `-- @api file-storage@1 as files` at the top of a widget. The Windows app owns the folder picker and the file operations. A widget never gets the folder path.

```lua
permissions = { "files.text" },
files = { "notes.txt", "status.json" },
```

Use `files.read("notes.txt")` to read the widget's text snapshot, and `files.write("notes.txt", text)` to request a save. Both return `nil, message` if the widget has no granted folder, the name is undeclared, or the input is invalid. An accepted write is committed by the app when the callback returns. An I/O failure is shown by the app.

Choose a local folder in the widget's dashboard controls. Each placed widget has its own grant. The API accepts up to four declared UTF-8 text files, each up to 8 KiB. File names cannot contain folder components. Supported extensions are `.txt`, `.md`, `.csv`, `.tsv`, `.json`, `.log`, `.ini`, `.yaml`, `.yml`, and `.xml`. Reopening the dashboard refreshes file contents from disk. The widget sees its own writes immediately.

Requires an app build with the file-storage capability. Existing builds return an unavailable message. Standard widget variables remain available through `widget-storage`.
