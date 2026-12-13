# bnet-proton-guard

Keeps **Battle.net running on Linux** with Steam and Proton.

When a Blizzard game crashes, Battle.net often won't start anymore: Steam
shows *Running* for a second and then nothing happens. The crash has broken
Battle.net's settings files. bnet-proton-guard makes a backup of these files
every time you start Battle.net and puts the backup back automatically when
they are broken.

> **Note:** This is an unofficial community project. It is not affiliated
> with, endorsed or sponsored by Blizzard Entertainment or Valve Corporation.
> Battle.net, World of Warcraft and Blizzard are trademarks of Blizzard
> Entertainment, Inc. Steam and Proton are trademarks of Valve Corporation.

## What you need

- **Linux** with **Steam** (from the Steam website, your package manager,
  Flatpak or Snap).

  > **Note:** Flatpak and Snap Steam have so far only been tested in the
  > automated tests, not with a real Flatpak or Snap Steam. If something
  > doesn't work there, please
  > [open an issue](https://github.com/schaetzlein/bnet-proton-guard/issues).
- Optional: `notify-send` for desktop notifications. Most desktops have it.

Everything else (Bash and the usual command line tools) is part of every
Linux system.

## Installation

### Step 1: Install Battle.net in Steam

Skip this step if Battle.net already runs from Steam.

1. Download `Battle.net-Setup.exe` from <https://www.blizzard.com/download>.
2. In Steam, click **Games → Add a Non-Steam Game to My Library…**, then
   **Browse…**, and select `Battle.net-Setup.exe`.
3. Right-click the new entry → **Properties… → Compatibility**. Under
   **Select compatibility tool**, pick a Proton version by name, for example
   GE-Proton or Proton Experimental. Don't leave it on *Default*: the
   default can change with Steam updates. (In older Steam versions, tick
   *Force the use of a specific Steam Play compatibility tool* instead.)
4. Click **Play** and install Battle.net. When the Battle.net login window
   appears, the installation is done. You can close it.

The entry still starts the installer. Step 3 changes that.

### Step 2: Run the setup

Open a terminal and run these two commands:

```bash
curl -LO https://raw.githubusercontent.com/schaetzlein/bnet-proton-guard/main/bnet-proton-guard
bash bnet-proton-guard --setup
```

(Instead of `curl`, you can also download the file from this page: click
`bnet-proton-guard`, then **Download raw file**.)

If the setup asks a question, press Enter to take the suggested answer.
It finds Battle.net and makes the first backup. If the files are already
broken, it offers a repair. It also copies itself to `~/.local/bin`,
so you can delete the downloaded file afterwards. At the end it shows what
to enter in Steam:

```text
In Steam: Battle.net entry → Properties… → Shortcut

  Use the entry you installed Battle.net with. Don't add a new one:
  it would get a new, empty prefix without Battle.net.

  TARGET          "/home/you/.local/share/Steam/steamapps/compatdata/2950000001/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
  START IN        "/home/you/.local/share/Steam/steamapps/compatdata/2950000001/pfx/drive_c/Program Files (x86)/Battle.net/"
  LAUNCH OPTIONS  /home/you/.local/bin/bnet-proton-guard %command%
```

### Step 3: Enter the values in Steam

Right-click the entry from step 1 → **Properties… → Shortcut**.

> **Important:** Change the entry you installed Battle.net with. Don't
> delete it and don't add a new one. A new entry gets a new, empty folder
> (the *prefix*) without Battle.net.

Copy the three values from the setup into the fields with the same names:

| Field | What to enter |
|---|---|
| **Target** | The `TARGET` value, with the quotes |
| **Start In** | The `START IN` value, with the quotes (the path contains spaces) |
| **Launch Options** | The `LAUNCH OPTIONS` value, without quotes, `%command%` at the end |

Also recommended in the same window: rename the entry to *Battle.net* and
turn off **Enable the Steam Overlay while in-game**.

### Step 4: Check that it works

Start Battle.net from Steam. Then run:

```bash
tail -3 ~/.local/share/bnet-proton-guard/bnet-proton-guard.log
```

If you see a line `Launch from Steam: registry OK`, everything is set up.
From now on the backup and the repair happen automatically. You don't need
to do anything else.

To see the values for Steam again, run `bnet-proton-guard --setup`. To
update the script, repeat [step 2](#step-2-run-the-setup): the setup
replaces the old version. Running the setup again never breaks anything
that already works.

## Battle.net doesn't start anymore – what now?

Usually the script has already repaired it: you get a desktop notification
and Battle.net starts. If not, open a terminal and go through these steps
in order:

1. **Check the files:**

   ```bash
   bnet-proton-guard --check
   ```

   If a file is broken, it looks like this:

   ```text
   Prefix:  /home/you/.local/share/Steam/steamapps/compatdata/2950000001
     BROKEN  system.reg
     OK      user.reg
     OK      userdef.reg
   Backups: 1 in /home/you/.local/share/bnet-proton-guard/2950000001
   ```

2. **If a file is `BROKEN`,** put back the last good backup:

   ```bash
   bnet-proton-guard --restore
   ```

3. **If `--restore` says "No valid backup available"** (for example because
   the crash happened before you installed this script), install Battle.net
   again:

   ```bash
   bnet-proton-guard --rebuild
   ```

   This needs `Battle.net-Setup.exe` in your Downloads folder. Your Steam
   entry stays as it is, and the old folder is kept as a backup. Your games
   are not deleted, but Battle.net has to find them again (see
   [My games are gone after `--rebuild`](#my-games-are-gone-after---rebuild)).
   With Flatpak or Snap Steam, see
   [`--rebuild` with Flatpak or Snap Steam](#--rebuild-with-flatpak-or-snap-steam)
   first.

4. **If everything is `OK`,** the files are not the cause. Change the
   launch options to
   `PROTON_LOG=1 /home/you/.local/bin/bnet-proton-guard %command%`, start
   Battle.net once and look at `~/steam-<id>.log` (`<id>` is the number at
   the end of the prefix path that `--check` shows). If you can't find the
   cause, please
   [open an issue](https://github.com/schaetzlein/bnet-proton-guard/issues).

If Battle.net or its installer hangs, `bnet-proton-guard --kill` stops it.
Other running games are left alone.

If the terminal says `bnet-proton-guard: command not found`, log out and in
again once, or type the full path instead: `~/.local/bin/bnet-proton-guard`.

## All commands

Normally Steam runs the script for you. These commands are for checks and
repairs by hand:

| Command | What it does |
|---|---|
| `bnet-proton-guard --setup` | Sets everything up, see [Installation](#installation) |
| `bnet-proton-guard --check` | Checks the files and shows how many backups there are |
| `bnet-proton-guard --backup` | Makes a backup now |
| `bnet-proton-guard --restore` | Puts back the newest good backup |
| `bnet-proton-guard --kill` | Stops a stuck Battle.net. Other games are left alone |
| `bnet-proton-guard --rebuild [Setup.exe]` | Installs Battle.net again when there is no backup. Keeps the Steam entry and the old folder |
| `bnet-proton-guard --version` | Shows the version |
| `bnet-proton-guard --help` | Shows a short help text |

## Questions and problems

### `--setup` says "No Battle.net prefix found"

Battle.net isn't installed in Steam yet. Do
[step 1](#step-1-install-battlenet-in-steam) first.

### How do I know the script runs when I start Battle.net?

Every start from Steam adds a line `Launch from Steam: …` to
`~/.local/share/bnet-proton-guard/bnet-proton-guard.log`. If there is none,
check **Launch Options** in the Steam entry.

### My games are gone after `--rebuild`

They are still there, only Battle.net forgot about them. Start Battle.net
from Steam and log in. Open the page of the game (not the home page), click
**"Locate the game"** below the Install button and choose the game folder.
Linux folders are on drive `Z:`, for example
`Z:\home\you\Games\World of Warcraft`. The *Scan for games* dialog on the
home page often finds nothing under Wine.

### `--rebuild` can't find Battle.net-Setup.exe

It looks for the newest `Battle.net-Setup*.exe` in your Downloads folder.
Download it from <https://www.blizzard.com/download>, or give the path:
`bnet-proton-guard --rebuild /path/to/Battle.net-Setup.exe`.

### Which Proton does `--rebuild` use?

GE-Proton first (newest first), then Valve's Proton. In a terminal you can
choose; with `--yes` the first one is used. Choose the same one that is set
for Battle.net in Steam.

### `--rebuild` with Flatpak or Snap Steam

`--rebuild` starts Proton directly, outside of Steam. This has not been
tested with a Flatpak or Snap Steam and probably fails there. Install
Battle.net again by hand instead:

1. Close Battle.net and move the prefix folder
   (`…/steamapps/compatdata/<id>`) aside, for example by renaming it.
2. In the Steam entry, set **Target** back to `Battle.net-Setup.exe` and
   **Start In** to its folder, for example `"/home/you/Downloads/"`.
3. Start the entry and install Battle.net, as in
   [step 1](#step-1-install-battlenet-in-steam).
4. Run `bnet-proton-guard --setup` and enter the values again, as in
   [step 3](#step-3-enter-the-values-in-steam).

### I have more than one Battle.net in Steam

`--setup` asks which one to use. When Steam starts the script, it always
uses the folder of the entry that was started, so every entry gets its own
backups.

### Does it work with Lutris, Heroic or plain Wine?

It is made for Steam with Proton. `--check`, `--backup` and `--restore` work
on any prefix given with `--prefix`; the launch option and `--rebuild` need
Steam.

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

### Which files it changes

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
