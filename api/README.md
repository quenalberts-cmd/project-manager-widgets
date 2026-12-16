# Project Manager Next widget APIs

This library is for Lua widgets in the Microsoft Store edition of Project Manager Next. It uses the widget runtime and the existing Professional and script consent checks.

1. Add a Lua module at `api/<name>/<version>.lua`. Return a table with the functions widgets can call. Keep existing versions compatible.
2. Put a widget source file in `widget-source/`. Put a line such as `-- @api widget-storage@1 as storage` at the top, before the widget code.
3. Commit your changes on GitHub. Open the **Build widget packages** run in **Actions** and download the `project-manager-widgets` artifact. Unzip it and import the `.pmwidget` via **Layout Editor → Import widget**. Enable Lua for the placed copy when needed.

For a local build, run `python tools/build_widgets.py` and get the packages from `dist/`.

The builder includes the selected module in the importable package. Rebuild and reimport a widget to pick up a changed module. Add new versions alongside older versions and select them explicitly. This build process does not update the public widget catalog.

## Widget storage

`widget-storage@1` uses the Store candidate's existing widget variable API. Declare each key in the widget's `variables` table. Use `storage.get(key)` to read it and `storage.set(key, value)` to write it. The app handles persistence, declared types and widget scope. Direct Windows file access would require a separate app capability.

See [the checklist source](../widget-source/persistent-project-checklist.lua) for a complete example.
