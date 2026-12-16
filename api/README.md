# Project Manager Next widget API library

The Lua modules in this folder are for Project Manager Next widgets. Each API has its own folder. The numbered Lua files are the versions widgets can select.

| Folder | API | Functions |
| --- | --- | --- |
| [`file-storage/`](file-storage/) | `file-storage@1` | `read(name)`, `write(name, text)` |
| [`widget-actions/`](widget-actions/) | `widget-actions@1` | `register(name, callback)` |
| [`widget-events/`](widget-events/) | `widget-events@1` | `on(name, callback)` |
| [`widget-storage/`](widget-storage/) | `widget-storage@1` | `get(key)`, `set(key, value)`, `id()` |
| [`widget-timers/`](widget-timers/) | `widget-timers@1` | `now()`, `setInterval(callback, milliseconds)`, `clearInterval(id)`, `stopwatch(onChange)` |
| [`widget-ui/`](widget-ui/) | `widget-ui@1` | `set(elementId, patch)` |

These modules use the app's existing widget runtime. The app handles script consent, Professional access, and storage permissions. Declare storage keys in the widget's `variables` table. Each widget copy gets its own stored values. `id()` returns the current widget copy's ID. File paths in variables are text values.

`stopwatch(onChange)` returns `play()`, `stop()`, `reset()`, `elapsed()`, and `isRunning()`. The callback receives elapsed milliseconds and the running state on changes and once per second while running. Stop holds the current elapsed time. Reset stops the stopwatch and clears the elapsed time. See [Project Timer](../widget-source/project-timer.lua).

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

See the [persistent checklist](../widget-source/persistent-project-checklist.lua) for a widget that uses storage, UI updates, and events together.
