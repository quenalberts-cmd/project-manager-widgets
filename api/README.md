# Project Manager Next widget API library

The Lua modules in this folder are for Project Manager Next widgets. Each API has its own folder. The numbered Lua files are the versions widgets can select.

| Folder | API | Functions |
| --- | --- | --- |
| [`file-storage/`](file-storage/) | `file-storage@1` | `read(name)`, `write(name, text)` |
| [`widget-actions/`](widget-actions/) | `widget-actions@1` | `register(name, callback)` |
| [`widget-events/`](widget-events/) | `widget-events@1` | `on(name, callback)` |
| [`widget-formatting/`](widget-formatting/) | `widget-formatting@1` | `set(elementId, options)` |
| [`widget-storage/`](widget-storage/) | `widget-storage@1` | `get(key)`, `set(key, value)`, `id()` |
| [`widget-timers/`](widget-timers/) | `widget-timers@1` | `now()`, `setInterval(callback, milliseconds)`, `clearInterval(id)`, `stopwatch(onChange)` |
| [`widget-ui/`](widget-ui/) | `widget-ui@1` | `set(elementId, patch)` |

These modules use the app's existing widget runtime. The app handles script consent, Professional access, and storage permissions. Declare storage keys in the widget's `variables` table. Each widget copy gets its own stored values. `id()` returns the current widget copy's ID. File paths in variables are text values.

`stopwatch(onChange)` returns `play()`, `stop()`, `reset()`, `elapsed()`, and `isRunning()`. The callback receives elapsed milliseconds and the running state on changes and once per second while running. Stop holds the current elapsed time. Reset stops the stopwatch and clears the elapsed time. See [Project Timer](../widget-source/project-timer.lua).

### Format a widget

Import `widget-formatting@1` and call `format.set(elementId, options)` in an event or action. Use a text element's ID for text formatting and `"layout"` for the widget's root alignment.

```lua
-- @api widget-formatting@1 as format
-- @api widget-events@1 as events

events.on("widget.ready", function()
    format.set("layout", { alignment = "center" })
    format.set("timer", {
        alignment = "center",
        fontSize = 70,
        fontFamily = "Consolas",
        color = "#E8F0F2"
    })
end)
```

Alignment accepts `left`, `center`, `right`, or `stretch`. Font size accepts 8–120 device-independent pixels. Font family names refer to installed fonts, and colors use `#RRGGBB`. Omit color to use the board theme. To style the catalogue preview before Lua runs, put the same options in the widget's `formatting` table, keyed by element ID or `layout`. The API requires a renderer with formatting support and returns `false` in older runtimes.

## Build a widget

1. Add your widget to `widget-source/`. Reference each API you need at the top, before the Lua code.

   ```lua
   -- @api widget-storage@1 as storage
   -- @api widget-ui@1 as ui
   ```

2. Commit your changes in GitHub. Open the **Build widget packages** run in **Actions** and download the `project-manager-widgets` artifact. For a local build, run `python tools/build_widgets.py` and use the packages in `dist/`.
3. Import the `.pmwidget` through **Layout Editor → Import widget**. Enable Lua for the placed copy when needed.

The builder includes the selected modules in the package. Current app builds use imported packages. For those builds, rebuild and reimport to pick up API changes.

## Test update feed

GitHub Actions publishes rebuilt packages and an index to `widget-api-feed-test/feed/` when the `widget-api-library` branch builds. The regular widget catalog on `main` is separate.

The index lists each widget's source fingerprint and a SHA-256 for its package. Packages are named by checksum. Changes limited to API files leave the widget's source fingerprint intact. A future updater can use that fingerprint to apply API changes to a widget that already opted in and keep widget source changes on the normal import path.

## Add an API

Create `api/<name>/1.lua` and return a table of functions. Add breaking changes as a new numbered file so existing widgets can keep using the version they select.

Add the version to `api/completion.json` in the same change. Include its default Lua alias, a short description, and the public function names and parameters. The package build checks that every versioned Lua API has a matching Smart Select entry. Project Manager Next refreshes this catalog from the `widget-api-library` branch.

See the [persistent checklist](../widget-source/persistent-project-checklist.lua) for a widget that uses storage, UI updates, and events together.
