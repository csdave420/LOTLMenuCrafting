# Menu Crafting

A mod for the game [Lay of the Land](https://store.steampowered.com/app/2776090) that lets you craft in the Crafting menu. Every recipe gets a **Craft** button that uses what is in your bag, so you no longer have to drop the ingredients on the ground. This is an unofficial fan mod, not made or supported by the game's developer.

**[Download MenuCrafting-1.0.1.zip](https://github.com/csdave420/LOTLMenuCrafting/raw/main/builds/1.0.1/MenuCrafting-1.0.1.zip)** · [Patch notes](CHANGELOG.md) · [Source code](source)

![The Crafting menu with a Craft button on every recipe. Missing ingredients are red](images/crafting-menu.png)

Version 1.0.1 was tried in the real game on 28 December 2026: the menu looks right and crafting with the button works. A full bag, building materials and playing with a gamepad were only tested with a stand-in for the game. Back up your saves before you use it: copy the folder `%LOCALAPPDATA%\LayOfTheLand\Saved\SaveGames`.

## What it does
- **Craft:** click the button to make one, or hold it to keep making more.
- **See what's missing:** the button turns grey and the missing amounts turn red.
- **Building materials change a whole stack at once,** as in the game itself. Make planks from a stack of 500 wood and all 500 are used.
- **Clicking the picture of an ingredient** still takes you to its own recipe.
- **Recipes that take turns in one place** stand still while your mouse is on them.

It uses your bag first, then the hotbar, then your off hand. It never uses what you are wearing, or items with an upgrade on them. If your bag is full, nothing is used and a message says so.

## What it doesn't do
- The 75 recipes that need a campfire, kiln, stove, smeltery or composter get no button. The other 248 do.
- Crafting in the menu doesn't count for the crafting step of the tutorial or for crafting achievements. The game only counts items made on the ground.

## Install
You need Windows and your own copy of the game.

1. Open the game's folder: `steamapps\common\Lay of the Land\LayOfTheLand\Binaries\Win64`.
2. You need the mod loader UE4SS v4.0.0. If you already use the [multiplayer mod](https://github.com/csdave420/Lay-OF-Land-SERVER) or set up the [LOTL Mod Kit](https://github.com/csdave420/LOTLModKit), you have it. If not, extract [UE4SS_v4.0.0.zip](https://github.com/UE4SS-RE/RE-UE4SS/releases/download/v4.0.0/UE4SS_v4.0.0.zip) into that folder. `dwmapi.dll` must end up next to `LayOfTheLand-Win64-Shipping.exe`.
3. Extract `MenuCrafting-1.0.1.zip` into the same folder and let Windows merge the `ue4ss` folders. With the Mod Kit you can choose **Install a zip** instead.
4. Restart the game and open the Crafting menu.

To update, close the game and extract the new zip over the old files. To remove the mod, delete the folder `ue4ss\Mods\MenuCrafting`.

## Good to know
- In multiplayer, everyone who wants the buttons needs the mod.
- The mod was made for the game version of 22 December 2026.
- How long to hold the button and how fast it goes on are at the top of `Scripts\main.lua`.
- The zip also holds a small file in `ue4ss\UE4SS_Signatures`. It keeps UE4SS from crashing this game at the main menu. The multiplayer mod brings the same file.
