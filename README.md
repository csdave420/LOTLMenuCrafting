# Lay of the Land Menu Crafting

A mod for the game Lay of the Land that lets you craft in the Crafting menu. Every recipe gets a **Craft** button that uses what is in your bag, so you no longer have to drop the ingredients on the ground. This is an unofficial fan project, not made or supported by the game's developer.

**Version 1.0.1 works in the real game.** Back up your saves before you use it: copy the folder `%LOCALAPPDATA%\LayOfTheLand\Saved\SaveGames`.

[Patch notes](PATCH_NOTES.md) · [All builds](builds) · [Source code](source)

**Want to play with friends?** Get the [multiplayer mod and dedicated server](https://github.com/csdave420/Lay-OF-Land-SERVER). **Want to make your own mods?** Get the [Mod Kit](https://github.com/csdave420/LOTLModKit).

![The Crafting menu with a Craft button on every recipe. Missing ingredients are red](images/crafting-menu.png)

## Where to get everything

| What | Who needs it | Where to get it |
| --- | --- | --- |
| Menu Crafting 1.0.1 | Every player who wants the buttons | [MenuCrafting-1.0.1.zip](https://github.com/csdave420/LOTLMenuCrafting/raw/main/builds/1.0.1/MenuCrafting-1.0.1.zip) |
| UE4SS v4.0.0, which loads the mod | The same players, unless they already have it from the multiplayer mod or the Mod Kit | [UE4SS_v4.0.0.zip](https://github.com/UE4SS-RE/RE-UE4SS/releases/download/v4.0.0/UE4SS_v4.0.0.zip) from its [official release page](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) |
| Lay of the Land | Every player | Your own copy from [Steam](https://store.steampowered.com/app/2776090) |

Menu Crafting 1.0.1 is made for the game version built on 22 December 2026.

## Set up your PC
You need Windows.

1. Open the game's folder: `steamapps\common\Lay of the Land\LayOfTheLand\Binaries\Win64`.
2. Extract `UE4SS_v4.0.0.zip` into it. `dwmapi.dll` must end up next to `LayOfTheLand-Win64-Shipping.exe`. Skip this step if you already use the multiplayer mod or set up the Mod Kit.
3. Extract `MenuCrafting-1.0.1.zip` into the same folder and let Windows merge the `ue4ss` folders. With the Mod Kit you can choose **Install a zip** instead.
4. Restart the game and open the Crafting menu.

### Update the mod
1. Close the game.
2. Extract the new zip into the same folder and let Windows replace the old files.

### Remove the mod
Close the game and delete the folder `ue4ss\Mods\MenuCrafting`.

## Craft in the menu
- **Craft:** click the button to make one, or hold it to keep making more.
- **See what's missing:** the button turns grey and the missing amounts turn red.
- **Look up an ingredient:** clicking its picture still takes you to its own recipe.
- **Recipes that take turns in one place** stand still while your mouse is on them.

**What it uses:** your bag first, then the hotbar, then your off hand. It never uses what you are wearing, or items with an upgrade on them. If your bag is full, nothing is used and a message says so.

**Building materials change a whole stack at once,** as in the game itself. Make planks from a stack of 500 wood and all 500 are used.

**Settings:** how long to hold the button and how fast it goes on are at the top of `ue4ss\Mods\MenuCrafting\Scripts\main.lua`.

## Play with others
Everyone who wants the buttons installs the mod on their own PC. The [dedicated server](https://github.com/csdave420/Lay-OF-Land-SERVER) needs nothing.

## Good to know
- The 75 recipes that need a campfire, kiln, stove, smeltery or composter get no button. The other 248 do.
- Crafting in the menu doesn't count for the crafting step of the tutorial or for crafting achievements. The game only counts items made on the ground.
- A full bag, building materials and playing with a gamepad were only tested with a stand-in for the game, not in the real game yet.
- The zip also holds a small file in `ue4ss\UE4SS_Signatures`. It keeps UE4SS from crashing this game at the main menu. The multiplayer mod brings the same file.
