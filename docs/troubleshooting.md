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

They are still there, only Battle.net forgot about them. Start Battle.net
from Steam and log in. Open the page of the game (not the home page), click
**"Locate the game"** below the Install button and choose the game folder.
Linux folders are on drive `Z:`, for example
`Z:\home\you\Games\World of Warcraft`. The *Scan for games* dialog on the
home page often finds nothing under Wine.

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

1. Close Battle.net and move the prefix folder
   (`…/steamapps/compatdata/<id>`) aside, for example by renaming it.
2. In the Steam entry, set **Target** back to `Battle.net-Setup.exe` and
   **Start In** to its folder, for example `"/home/you/Downloads/"`.
3. Start the entry and install Battle.net, as in
   [step 1](../README.md#step-1-install-battlenet-in-steam).
4. Run `bnet-proton-guard --setup` and enter the values again, as in
   [step 3](../README.md#step-3-enter-the-values-in-steam).

## I have more than one Battle.net in Steam

`--setup` asks which one to use. When Steam starts the script, it always
uses the folder of the entry that was started, so every entry gets its own
backups.

## Does it work with Lutris, Heroic or plain Wine?

It is made for Steam with Proton. `--check`, `--backup` and `--restore` work
on any prefix given with `--prefix`; the launch option and `--rebuild` need
Steam.
