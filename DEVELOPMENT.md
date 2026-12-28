# Building Shieldmates

This repository holds source only. Building it produces the files a release
archive carries; it does not produce an installed mod on its own.

## Papyrus

`Scripts/Source/*.psc` compiles with the Papyrus compiler that ships with the
Creation Kit. Besides this repository's source folder, the compiler needs the
script sources of everything these scripts extend or call, and none of them are
redistributable here:

| Import | Why |
|---|---|
| `<this repo>\Scripts\Source` | this project's scripts |
| `<Skyrim>\Data\Scripts\Source` or `<Skyrim>\Data\Source\Scripts` | vanilla and SKSE script sources |
| the SkyUI SDK `Scripts\Source` | `SKI_ConfigBase`, extended by the settings menu |
| Lodestone's `Scripts\Source` | group, key and web view functions |
| PapyrusUtil SE's `Source\Scripts` | `JsonUtil`, used only by `SHM_Settings` to save and load the settings |

```
PapyrusCompiler.exe <script or folder> ^
  -f="TESV_Papyrus_Flags.flg" ^
  -i="<import 1>;<import 2>;..." ^
  -o="<where you want the .pex>"
```

**The game paths differ between installs**, which is why they are written as
placeholders rather than committed as a script. The Creation Kit puts the
vanilla sources in one of the two game folders above depending on how it was
installed - check which one exists. The list is order-independent and the
separator is `;`.

If the mod depends on another framework's scripts, that framework's
`Scripts\Source` joins the `-i=` list, and a row joins the table above.

## The board page

`ui/index.html` is the group board: one static page, no build step. It is copied
unchanged to `Magelight/Shieldmates/` and `PrismaUI/views/Shieldmates/`, which
is where Lodestone's web view bridge looks for it under each backend. The
script sends it data through the functions named at the top of its script block.

The font is Alegreya Sans Bold, embedded in the page as WOFF. WOFF2 is smaller,
but Prisma UI's web engine does not load it. The font's license, the SIL Open
Font License 1.1, is `ui/FONT-LICENSE.txt` and is copied next to each page.

`LodestoneCursor("x,y,state")` moves the pointer the page draws; the state is
`on`, `move`, `click` or `off`. A click on a row calls `SHM_RowClick("index")`,
which exists once the host registers it.

## The board without a page

`ui/smf/` is the same board for SKSE Menu Framework: `board.json` is a layout
for Lodestone's HudDraw functions, and the pictures next to it are the ones it
names. The folder is copied unchanged to `SKSE/Plugins/Shieldmates/`. The font
is the same one, as a TTF with a small JSON file in `SKSE/Plugins/Fonts/`; take
both from a release archive.

`effect-<n>.svg` is the picture of one active effect, and `<n>` is the type that
`Lodestone.GroupGetEffects()` returns. The page carries the same drawings inside
`index.html`. A type without a picture is not drawn.

`SHM_Main` picks one of the two boards in `ChooseEngine()` and sends either one
the same facts. The layout holds measures, colors and motion; which row is up,
whose health is low and which icon wins is worked out in `SendDrawnStatus()`,
with the rules the page has in its own script. Change one, change the other.

## Menu texts

`Interface/translations/Shieldmates_ENGLISH.txt` is UTF-16 LE with BOM, one
`key<TAB>text` per line. It is copied unchanged next to the plugin.

## The plugin

`Shieldmates.esp` (light-flagged) is not built from this repository. It only
holds the quests the scripts attach to and the outline effect shader; take it
from a release archive.

## Output folder

Point `-o=` wherever you want the `.pex`. If that is the mod folder of a mod
manager, the game loads a build immediately; nothing in the source depends on
it.
