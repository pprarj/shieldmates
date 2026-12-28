# Shieldmates

Shieldmates adds a small party board to your screen and lets you pick one ally as your target: by hotkey, by aiming at them, by cycling through the group, or by jumping to whoever is most hurt. Other mods can read your choice, so a healing or command mod can act on the ally you picked.

**Status: in development.** Nothing here is released yet.

## Features

- A board in the top left corner with up to eight allies: name, health, magicka and stamina (the last two for the first four), and whether they are down, bleeding out, fighting or far away.
- The selected ally is highlighted on the board, outlined in the world and, with TrueHUD, has its health bar colored.
- The effects active on each ally, as small pictures beside the health bar: up to four good ones above and four bad ones below, told apart by shape as well as color.
- Keys, held with Shift unless you change them: 1 to 4 select a position (press again on the same ally to clear), 5 the next ally, 6 the most hurt, 7 the ally you aim at, 8 shows or hides the board, 0 clears the selection. Each one can use Shift, Ctrl, Alt, two of them together, or nothing.
- A mouse mode: press H to get a pointer over the board without pausing the game, click an ally to select them, and press H again to put it away.
- The board is drawn by Magelight UI, Prisma UI or SKSE Menu Framework, whichever you have, and looks the same.
- A settings menu: keys and what is held with each, who draws the board, board position and size, active effects, combat only, outline, TrueHUD color, summons, target lock follow, and the order of the group.
- With PapyrusUtil SE, two buttons in that menu save your settings, keys included, to a file and load them in another character. New games start with the saved ones; the order of the group is not part of it.

## Requirements

SKSE, Address Library for SKSE Plugins, SkyUI, Lodestone 1.16.0 or newer, and one of these to draw the board: Magelight UI, Prisma UI or SKSE Menu Framework. Without any of the three there is no board and the keys, the outline and the selection still work.

Optional: True Directional Movement (locking the camera on an ally selects them; its "hostile only" lock setting has to be off), TrueHUD (colors the selected ally's health bar; with True Directional Movement installed, allies only have that bar during combat), and Live Portraits (shows the face of each of the first four allies in place of the number, and hides the portraits Live Portraits keeps on the screen so each face shows once, while the large one of a conversation shows while you talk, and Live Portraits has its own option to hide the player's and the followers' there; both can be turned off in the mod menu, and neither is available when the board is drawn by Prisma UI). PapyrusUtil SE is what saves and loads the settings; without it the two buttons are grayed out.

## Language

The mod menu follows the language of the game in English, Chinese, Czech, French, German, Italian, Japanese, Polish, Portuguese, Russian and Spanish. Its text lives in `Interface/translations/Shieldmates_<LANGUAGE>.txt`, one file per language, and a correction is welcome: change the text in that file.

## For mod authors

The selection lives in Lodestone, not in this mod. Read it with `Lodestone.GroupGetSelected()`, change it with `GroupSetSelected()`, and follow it with `RegisterForGroupSelection()`.

## License

No license has been chosen yet. One will be added before the first outside contribution is accepted.

## What is in this repository, and what is not

```
Scripts/Source/          Papyrus source (.psc)
ui/                      the group board page
ui/smf/                  the same board as a SKSE Menu Framework layout
Interface/translations/  menu texts
```

**This repository holds source only.** The plugin file is not built from here. The development records - design notes, phase logs, decision history - and the development tools live in a separate private repository, on purpose.

## Building

See [DEVELOPMENT.md](DEVELOPMENT.md).

## Contributing

Issues and patches are welcome. Because the development history lives elsewhere, a pull request is judged on the code alone - explain the why in the description rather than assuming shared context.
