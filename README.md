# Forever Handheld

A lightweight HUD preset for World of Warcraft: Forever on Steam Deck. The first build uses Forever’s Gamepad controls and Edit Mode for the core HUD, with a small settings drawer for handheld options.

## Install the test build

1. Close WoW and copy the `ForeverHandheld` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Start Forever and enable **Forever Handheld** in the AddOns list.
3. Enable **Gamepad** under WoW’s Gameplay options. Log in and choose **Apply Deck Layout**, or open the drawer from the add-on compartment or with `/fh`.

`/fh mode` switches between Questing and Gathering. Optional **Open Handheld Settings** and **Switch Questing / Gathering** keybinds are in WoW’s Key Bindings under **Forever Handheld**. You can map them to a Steam Deck rear grip through Steam Input.

Use **Restore Previous Layout** before disabling the add-on if you want to return to your old layout. The layouts can also be selected through WoW’s Edit Mode.

## Project files

- `Core.lua` handles setup, preferences, slash commands, and mode changes.
- `Layout.lua` builds and restores the separate native Gamepad layout.
- `HUD.lua` handles the minimap and stock gryphon decoration.
- `Settings.lua` contains the welcome panel and settings drawer.

See the [UI guide](UI-GUIDE.md) for the visual design and [task list](TASKS.md) for the remaining work. On the first Deck run, check apply and restore, reapplying after changing HUD Scale, controller focus, minimap tracking, and an unexpected pull while Gathering.
