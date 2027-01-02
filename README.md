# Shieldmates

Shieldmates adds a small party board to your screen and lets you pick one ally as your target: by hotkey, by aiming at them, by cycling through the group, or by jumping to whoever is most hurt. Other mods can read your choice, so a healing or command mod can act on the ally you picked.

## Features

- Follow up to eight allies. See their health and who is down, bleeding out, fighting or far away.
- Pick a style in the Board menu. **Classic** keeps the original bars. **Banner** puts a larger portrait above the name on a shield. Both show magicka and stamina for the first four allies. **Watch** uses small badges and shows the selected ally's name below their badge. Without a portrait, Banner and Watch show an initial or a diamond.
- With live portraits enabled and available, a gold spider marks a Frostbite Spider while its portrait loads. A smaller mark stays behind the picture so a transparent portrait still shows the spider. A blank, opaque picture hides the mark.
- The number on each card is the ally's level. With Beastmaster and PapyrusUtil installed, each pet shows its Beastmaster level when available. A **?** means the level is unknown. To see positions instead, turn on **Show positions** under **Board**. Hotkeys keep selecting by position either way.
- The board starts in a column at the top left. Turn on **Side by side** in the Board menu to put up to four allies in a row near the bottom of the screen. The next four appear above them. Each layout remembers its own position. If the rows cover subtitles, set **Vertical offset** back to **0** or lower the rows with a smaller value.
- The selected ally is highlighted on the board, outlined in the world and, with TrueHUD, has its health bar colored.
- Icons show each ally's four most recent helpful effects and four most recent harmful effects. Classic puts them beside the health bar in a column or above it in rows. Banner and Watch center them above each ally. If there are more than four icons, the helpful ones move to a second line at the top.
- Adopted children and household pets stay out of the shared group. Your spouse can join when recruited and stays in the group while waiting. Animal companions on adventures can still join. Lodestone checks recruitment automatically. Some follower mods use their own recruitment rules.
- To free a spot without dismissing anyone, open **Group** and choose **Ignore** beside a name. This works for all 16 positions, including the eight outside the board. It also affects other mods using Lodestone's group. Choose **Restore** on the **Ignored** page to allow an ally back. They still need to meet the group rules and have a free spot.
- Keys, held with Shift unless you change them: 1 to 4 select a position (press again on the same ally to clear), 5 the next ally, 6 the most hurt, 7 the ally you aim at, 8 shows or hides the board, 0 clears the selection. Each one can use Shift, Ctrl, Alt, two of them together, or nothing.
- A mouse mode: press H to get a pointer over the board without pausing the game, click an ally to select them, and press H again to put it away.
- Magelight UI, Prisma UI and SKSE Menu Framework can each draw all three styles.
- A settings menu: keys and what is held with each, who draws the board, board position and size, active effects, combat only, outline, TrueHUD color, summons, target lock follow, and the order of the group.
- With PapyrusUtil SE, two buttons in that menu save your settings, keys included, to a file and load them in another character. New games start with the saved ones; the order of the group and the list of ignored allies stay with the save. You can ignore up to 128 allies per save.

## Requirements

SKSE, Address Library for SKSE Plugins, SkyUI, Lodestone 1.16.0 or newer, and one of these to draw the board: Magelight UI, Prisma UI or SKSE Menu Framework. Without any of the three there is no board and the keys, the outline and the selection still work.

Household filtering and the ignored list need a Lodestone build with group filtering, introduced in DLL 1.86.0. Without that feature, the menu still lets you reorder the first eight allies.

Optional: True Directional Movement (locking the camera on an ally selects them; its "hostile only" lock setting has to be off), TrueHUD (colors the selected ally's health bar; with True Directional Movement installed, allies only have that bar during combat), and Live Portraits (shows the face of each of the first four allies and hides the portraits Live Portraits keeps on the screen so each face shows once, while the large one of a conversation shows while you talk, and Live Portraits has its own option to hide the player's and the followers' there; both can be turned off in the mod menu, and neither is available when the board is drawn by Prisma UI). PapyrusUtil SE is what saves and loads the settings; without it the two buttons are grayed out.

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
