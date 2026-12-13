# bnet-proton-guard

A small helper that keeps **Battle.net running on Linux** with Steam and Proton.

When a Blizzard game crashes, Battle.net often won't start anymore: Steam shows
*Running* for a second and then nothing happens, with every Proton version.
bnet-proton-guard prevents this. It backs up Battle.net's Wine registry every
time you start it and repairs it automatically when a crash has broken it.

> **Note:** This is an unofficial community project. It is not affiliated
> with, endorsed or sponsored by Blizzard Entertainment or Valve Corporation.
> Battle.net, World of Warcraft and Blizzard are trademarks of Blizzard
> Entertainment, Inc. Steam and Proton are trademarks of Valve Corporation.

## How it works

Proton keeps Battle.net's Windows settings in a folder of its own, the
*prefix* (`…/steamapps/compatdata/<id>`). Its most important files are the
**Wine registry** files `system.reg`, `user.reg` and `userdef.reg`. If a game
crashes while Wine is writing them, they can end up broken (for example full
of null bytes), and Battle.net quits right away. With `PROTON_LOG=1` you see
lines like these:

```text
system.reg is not a valid registry file
wine: '…/pfx' is a 32-bit installation, it cannot support 64-bit applications.
```

bnet-proton-guard runs in front of Battle.net as its Steam launch option. On
every start it:

1. **checks** that all three registry files are complete, valid 64-bit Wine
   registry files,
2. **backs them up** if they are fine (the 5 newest copies are kept, unchanged
   states are skipped),
3. **repairs them** if one is broken: it puts back the newest good backup,
   keeps the broken files and shows a desktop notification,
4. **starts Battle.net** as usual.

It finds Steam (standard, Flatpak or Snap), your Battle.net prefix and your
Proton versions (GE-Proton and Valve's Proton) by itself, and only asks when
it has to choose.

## Requirements

- **Linux** with **Steam** (from the Steam website or your package manager,
  as a Flatpak or as a Snap).

  > **Note:** Flatpak and Snap support has so far only been tested in the
  > automated tests, not with a real Flatpak or Snap Steam. If something
  > doesn't work there, please
  > [open an issue](https://github.com/schaetzlein/bnet-proton-guard/issues).
- **Battle.net installed in Steam** as a non-Steam game with Proton
  (see [step 1](#1-add-battlenet-to-steam)).
- **Bash** and the usual command line tools, which every Linux system has.
- Optional: `notify-send` for desktop notifications (preinstalled on most
  desktops).

## Install

### 1. Add Battle.net to Steam

Skip this step if Battle.net already runs from Steam.

1. Download `Battle.net-Setup.exe` from <https://www.blizzard.com/download>.
2. In Steam, choose **Games → Add a Non-Steam Game to My Library…**, click
   **Browse…** and select `Battle.net-Setup.exe`.
3. Right-click the new entry → **Properties… → Compatibility** and pick a
   Proton version under **Select compatibility tool**, for example GE-Proton
   or Proton Experimental. Pick one by name rather than *Default*, so it
   doesn't change when Steam's default changes. (Older Steam versions have a
   checkbox *Force the use of a specific Steam Play compatibility tool*
   here instead.)
4. Start the entry and install Battle.net. Steam creates the prefix for it.
   When the Battle.net login window appears, the installation is done and
   you can close it.

The entry still points to the installer. `--setup` in the next step shows
what to change.

### 2. Install bnet-proton-guard

1. Download `bnet-proton-guard` from this page (click the file, then
   **Download raw file**), or run:

   ```bash
   curl -LO https://raw.githubusercontent.com/schaetzlein/bnet-proton-guard/main/bnet-proton-guard
   ```

2. Run the setup:

   ```bash
   bash bnet-proton-guard --setup
   ```

   It finds your Battle.net prefix, copies the script to `~/.local/bin`, makes
   the first backup (or offers a repair if the registry is already broken)
   and shows what to enter in Steam:

   ```text
   Prefix    ~/.local/share/Steam/steamapps/compatdata/2950000001
   Settings  ~/.config/bnet-proton-guard/config
   Script    ~/.local/bin/bnet-proton-guard (installed)
   Registry  OK  system.reg · user.reg · userdef.reg
   Backups   1 in ~/.local/share/bnet-proton-guard/2950000001 (new backup created)

   In Steam: Battle.net entry → Properties… → Shortcut

     Use the entry you installed Battle.net with. Don't add a new one:
     it would get a new, empty prefix without Battle.net.

     TARGET          "/home/you/.local/share/Steam/steamapps/compatdata/2950000001/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
     START IN        "/home/you/.local/share/Steam/steamapps/compatdata/2950000001/pfx/drive_c/Program Files (x86)/Battle.net/"
     LAUNCH OPTIONS  /home/you/.local/bin/bnet-proton-guard %command%

     Recommended: rename it to "Battle.net" and turn off
     "Enable the Steam Overlay while in-game".

   Done. The registry is now backed up on every launch and repaired after a crash.
   ```

3. In Steam, right-click the Battle.net entry → **Properties… → Shortcut**.
   **Use the entry you installed Battle.net with.** Don't delete it and add
   a new one: a new entry gets a new, empty prefix without Battle.net.

   Copy the three values into the fields with the same names. Keep the
   quotes in **Target** and **Start In** (the paths contain spaces) and
   `%command%` at the end of **Launch Options**. Rename the entry to
   *Battle.net* (it is still called after the installer) and turn off
   **Enable the Steam Overlay while in-game**.

That's it. From now on the registry is backed up every time you start
Battle.net from Steam and repaired automatically after a crash.

You can run `--setup` again at any time, for example to install a newer
version of the script or to see the values for Steam again. It keeps the
chosen prefix and doesn't make a backup when nothing has changed.

## Usage

Normally you don't need to do anything: Steam runs the script for you.
For manual checks and repairs, open a terminal:

| Command | What it does |
|---|---|
| `bnet-proton-guard --setup` | Sets everything up (see [Install](#2-install-bnet-proton-guard)) |
| `bnet-proton-guard --check` | Checks the registry and shows how many backups there are |
| `bnet-proton-guard --backup` | Backs up the registry now |
| `bnet-proton-guard --restore` | Puts back the newest good backup |
| `bnet-proton-guard --kill` | Stops a stuck Battle.net. Only processes of this prefix are stopped, other games are left alone |
| `bnet-proton-guard --rebuild [Setup.exe]` | Last resort when the registry is broken and there is no backup, for example after a crash before you installed this script. Sets up the prefix from scratch and installs Battle.net again with Proton. The Steam shortcut and games installed outside the prefix are not touched |
| `bnet-proton-guard --version` | Shows the version |
| `bnet-proton-guard --help` | Shows a short help text |

A check and repair after a crash:

```text
$ bnet-proton-guard --check
Prefix:  /home/you/.local/share/Steam/steamapps/compatdata/2950000001
  BROKEN  system.reg
  OK      user.reg
  OK      userdef.reg
Backups: 1 in /home/you/.local/share/bnet-proton-guard/2950000001

$ bnet-proton-guard --restore
Stopped 0 process(es) of this prefix.
Registry restored from /home/you/.local/share/bnet-proton-guard/2950000001/20261110-115721 (broken files kept in /home/you/.local/share/bnet-proton-guard/2950000001/broken-20261110-115721).
```

### Advanced options

Options go **before** the command:

| Option / variable | What it does |
|---|---|
| `--prefix DIR` | Uses this prefix folder (`…/steamapps/compatdata/<id>`) instead of finding it |
| `--yes`, `-y` | Never asks and takes the suggested answers |
| `BNET_GUARD_KEEP=N` | Keeps `N` backups instead of 5 |
| `NO_COLOR=1` | Turns off colors |

Exit code `0` means everything worked, `1` means something went wrong (the
message says what) or `--check` found a broken file. As a Steam launch option
the script ends with Battle.net's own exit code.

## Which files it changes

To repair Battle.net, the script **replaces the registry files** in the
prefix (`…/compatdata/<id>/pfx/*.reg`). To keep this safe, it only does so
when they are broken and only with a backup that was checked to be valid. It
keeps the broken files in a `broken-YYYYMMDD-HHMMSS` folder next to the
backups. `--rebuild` never deletes the old prefix, but moves it aside to
`…/compatdata/<id>.bak-YYYYMMDD-HHMMSS`.

| Path | Content |
|---|---|
| `~/.config/bnet-proton-guard/config` | The chosen prefix |
| `~/.local/share/bnet-proton-guard/<id>/` | Registry backups and `broken-*` folders |
| `~/.local/share/bnet-proton-guard/bnet-proton-guard.log` | Log of everything the script did (past 100 KB only the last 1000 lines are kept) |

`XDG_CONFIG_HOME` and `XDG_DATA_HOME` are respected. Settings and backups from
the old name `bnet-guard` are moved over automatically.

**To undo a repair,** close Battle.net and copy the files back from the
`broken-*` folder (or any other backup) into the prefix:

```bash
cp ~/.local/share/bnet-proton-guard/<id>/broken-YYYYMMDD-HHMMSS/*.reg \
   ~/.local/share/Steam/steamapps/compatdata/<id>/pfx/
```

## Troubleshooting

- **`--setup` says "No Battle.net prefix found".** Battle.net isn't installed
  in a Steam prefix yet. Do [step 1](#1-add-battlenet-to-steam) first.
- **Does the script run when I start Battle.net?** Every start from Steam
  adds a line `Launch from Steam: …` to
  `~/.local/share/bnet-proton-guard/bnet-proton-guard.log`. If there is none,
  check **Launch Options** in the shortcut.
- **Battle.net still quits right away.** Run `bnet-proton-guard --check`. If
  a file is `BROKEN`, run `--restore`. If there is no valid backup, run
  `--rebuild`. If everything is `OK`, the registry is not the cause: set the
  launch option to `PROTON_LOG=1 /home/you/.local/bin/bnet-proton-guard %command%`,
  start Battle.net once and look at `~/steam-<id>.log`.
- **My games are gone after `--rebuild`.** They are still there, only
  Battle.net forgot about them. Start Battle.net from Steam and log in. Open
  the page of the game (not the home page), click **"Locate the game"** below
  the Install button and choose the game folder. Linux folders are on drive
  `Z:`, for example `Z:\home\you\Games\World of Warcraft`. The *Scan for
  games* dialog on the home page often finds nothing under Wine.
- **`--rebuild` can't find Battle.net-Setup.exe.** It looks for the newest
  `Battle.net-Setup*.exe` in your Downloads folder. Download it from
  <https://www.blizzard.com/download>, or give the path:
  `bnet-proton-guard --rebuild /path/to/Battle.net-Setup.exe`.
- **Which Proton does `--rebuild` use?** GE-Proton first (newest first), then
  Valve's Proton. In a terminal you can choose; with `--yes` the first one is
  used. Choose the same one that is set for Battle.net in Steam.
- **Battle.net or its installer hangs.** Run `bnet-proton-guard --kill`.
- **I have more than one Battle.net prefix.** `--setup` asks which one to use.
  As a launch option, the script always uses the prefix Steam starts, so
  every shortcut gets its own backups.
- **Does it work with Lutris, Heroic or plain Wine?** It is made for Steam
  with Proton. `--check`, `--backup` and `--restore` work on any prefix given
  with `--prefix`; the launch option and `--rebuild` need Steam.
- **`--rebuild` with Flatpak or Snap Steam.** `--rebuild` starts Proton
  directly, outside of Steam. This has not been tested with a Flatpak or Snap
  Steam and probably fails there. Reinstall Battle.net by hand instead: move
  the prefix folder aside, set **Target** back to `Battle.net-Setup.exe`,
  start the entry and install, then run `--setup` again.

## See also

- [GE-Proton Pilot](https://github.com/schaetzlein/ge-proton-pilot) keeps
  GE-Proton up to date for Steam on Linux.

## For developers

The tests run the script in a fake environment (a temporary home folder, a
made-up Steam library with a Battle.net prefix, broken registry files and
stand-ins for Proton) and never touch your real Steam or Battle.net.

```bash
make lint   # shellcheck
make test   # bats tests in tests/
```

You need [ShellCheck](https://www.shellcheck.net/) and
[bats-core](https://github.com/bats-core/bats-core), for example
`sudo apt install shellcheck bats`. To use copies that aren't on your PATH,
set `SHELLCHECK=/path/to/shellcheck` or `BATS=/path/to/bats`. Please run both
before you open a pull request. See [CONTRIBUTING.md](CONTRIBUTING.md) for
more.

## License

[MIT](LICENSE)
