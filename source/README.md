# Menu Crafting source code

The code of version 1.0.1. The `ue4ss` folder is laid out as in the game's `Win64` folder.

| File | What it does |
| --- | --- |
| [`main.lua`](ue4ss/Mods/MenuCrafting/Scripts/main.lua) | The mod itself: the buttons, what a recipe needs, what is in your bag, and the crafting. The settings are at the top. |
| [`lotl.lua`](ue4ss/Mods/MenuCrafting/Scripts/lotl.lua) | Helper functions from the [Mod Kit](https://github.com/csdave420/LOTLModKit), version 1.1. Don't edit this one, because the Mod Kit replaces it. |
| [`modkit.json`](ue4ss/Mods/MenuCrafting/modkit.json) | The name, version and description that the Mod Kit shows. |
| [`enabled.txt`](ue4ss/Mods/MenuCrafting/enabled.txt) | An empty file that tells UE4SS to load the mod. |
| [`README.txt`](ue4ss/Mods/MenuCrafting/README.txt) | The instructions that come with the zip. |
| [`ProcessLocalScriptFunction.lua`](ue4ss/UE4SS_Signatures/ProcessLocalScriptFunction.lua) | Keeps UE4SS v4.0.0 from crashing this game at the main menu. |

## Build it
The mod is written in Lua, so there is nothing to compile. To try a change, copy the `ue4ss` folder into the game's `Win64` folder and restart the game.

To make the zip you need Python. Run this command in this folder:

```
python -m zipfile -c MenuCrafting.zip ue4ss
```

The files inside are identical to those in `builds/1.0.1`. The zip's own SHA-256 differs, because a zip also stores dates.

The code contains none of the game's own files. It uses the names of the game's own menus and items, so it may need changes after a game update.
