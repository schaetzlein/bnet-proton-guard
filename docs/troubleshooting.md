# Questions and problems

Answers for special cases. For the usual steps, see the
[README](../README.md): [installation](../README.md#installation) and
[what to do when Battle.net doesn't start anymore](../README.md#battlenet-doesnt-start-anymore--what-now).

## `--setup` says "No Battle.net prefix found"

Battle.net isn't installed in Steam yet. Do
[step 1](../README.md#step-1-install-battlenet-in-steam) first.

## How do I know the script runs when I start Battle.net?

Every start from Steam adds a line `Launch from Steam: …` to
`~/.local/share/bnet-proton-guard/bnet-proton-guard.log`. If there is none,
check **Launch Options** in the Steam entry.

## My games are gone after `--rebuild`

They are still there, only Battle.net forgot about them.

1. Games that Battle.net installed into its default folder
   (`C:\Program Files (x86)`) are in the old prefix, which `--rebuild` kept
   as `…/compatdata/<id>.bak-YYYYMMDD-HHMMSS`. Move each game folder from
   `<id>.bak-…/pfx/drive_c/Program Files (x86)/` to the same place in the new
   `…/compatdata/<id>/pfx/drive_c/Program Files (x86)/`. Games in a Linux
   folder outside the prefix stay where they are.
2. Start Battle.net from Steam and log in. Open the page of the game (not the
   home page), click **"Locate the game"** below the Install button and
   choose the game folder. Linux folders are on drive `Z:`, for example
   `Z:\home\you\Games\World of Warcraft`. The *Scan for games* dialog on
   the home page often finds nothing under Wine.

Delete the old `<id>.bak-…` folder only when all games work again.

## `--rebuild` can't find Battle.net-Setup.exe

It looks for the newest `Battle.net-Setup*.exe` in your Downloads folder.
Download it from <https://www.blizzard.com/download>, or give the path:
`bnet-proton-guard --rebuild /path/to/Battle.net-Setup.exe`.

## Which Proton does `--rebuild` use?

GE-Proton first (newest first), then Valve's Proton. In a terminal you can
choose; with `--yes` the first one is used. Choose the same one that is set
for Battle.net in Steam.

## `--rebuild` with Flatpak or Snap Steam

`--rebuild` starts Proton directly, outside of Steam. This has not been
tested with a Flatpak or Snap Steam and probably fails there. Install
Battle.net again by hand instead:

1. Close Battle.net and rename the prefix folder
   (`…/steamapps/compatdata/<id>`) to `<id>.bak`. Keep `.bak` in the name,
   otherwise the setup finds the old folder as a second Battle.net. Games
   inside it need to be moved over afterwards, see
   [My games are gone after `--rebuild`](#my-games-are-gone-after---rebuild).
2. In the Steam entry, set **Target** back to `Battle.net-Setup.exe` and
   **Start In** to its folder, for example `"/home/you/Downloads/"`.
3. Start the entry and install Battle.net, as in
   [step 1](../README.md#step-1-install-battlenet-in-steam).
4. Run `bnet-proton-guard --setup` and enter the values again, as in
   [step 3](../README.md#step-3-enter-the-values-in-steam).

## I have more than one Battle.net in Steam

The first `--setup` asks which one to use and saves it. After that, the
setup and the commands you type in a terminal always use the saved one. To
switch, give the folder: `bnet-proton-guard --setup --prefix
…/steamapps/compatdata/<id>`. When Steam starts the script, it always uses
the folder of the entry that was started, so every entry gets its own
backups.

## Does it work with Lutris, Heroic or plain Wine?

It is made for Steam with Proton. `--check`, `--backup`, `--restore` and
`--kill` also work on a plain Wine prefix (the folder that contains
`drive_c`) given with `--prefix`; the launch option and `--rebuild` need
Steam.
