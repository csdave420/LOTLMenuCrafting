Menu Crafting 1.0.1, a mod for Lay of the Land

Newest version: https://github.com/csdave420/LOTLMenuCrafting

Every recipe in the Crafting menu gets a Craft button. It makes the item from
what is in your bag, so you no longer have to drop the ingredients on the ground.

HOW IT WORKS
- Click Craft to make one. Hold the button to keep making more.
- The button is grey when something is missing. The missing amounts turn red.
- Clicking the picture of an ingredient still jumps to its own recipe.
- Building materials change a whole stack at once, as in the game itself.
  Make planks from a stack of 500 wood and all 500 are used.
- A recipe that takes turns with others in the same place stands still while
  your mouse is on it.
- Recipes that need a campfire, kiln, stove, smeltery or composter get no
  button. Those still need their station.

WHAT IT USES
- First the bag, then the hotbar, then your off hand.
- Never what you are wearing, and never items with an upgrade on them.
- If your bag is full, nothing is used and a message says so.

INSTALL
1. You need UE4SS v4.0.0, the mod loader. If you play with the multiplayer mod
   or set up the LOTL Mod Kit, you already have it. If not, get
   UE4SS_v4.0.0.zip from github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0 and
   extract it into ...\Lay of the Land\LayOfTheLand\Binaries\Win64
2. Extract this zip into the same Win64 folder and let Windows merge the ue4ss
   folders. You get ...\Win64\ue4ss\Mods\MenuCrafting. Or choose
   "Install a zip" in the LOTL Mod Kit.
3. Restart the game.

The file in ue4ss\UE4SS_Signatures keeps UE4SS from crashing this game at the
main menu. The multiplayer mod brings the same file.

In multiplayer, everyone who wants the buttons needs the mod.

GOOD TO KNOW
Crafting in the menu doesn't count for the crafting step of the tutorial or for
crafting achievements. The game only counts items made on the ground.

SETTINGS
At the top of Scripts\main.lua: how long to hold (HOLD) and how fast it goes on
(AGAIN), both in seconds.

REMOVE
Delete the MenuCrafting folder.
