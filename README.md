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

Everything else the script needs is part of every Linux system.

## Installation

### Step 1: Install Battle.net in Steam

Skip this step if Battle.net already runs from Steam.

1. Download `Battle.net-Setup.exe` from <https://www.blizzard.com/download>.
2. In Steam, click **Games → Add a Non-Steam Game to My Library…**, then
   **Browse…**, and select `Battle.net-Setup.exe`.
3. Right-click the new entry → **Properties… → Compatibility**. Under
   **Select compatibility tool**, pick a Proton version by name, for example
   GE-Proton or Proton Experimental. Don't leave it on *Default*: the
   default can change with Steam updates.
4. Click **Play** and install Battle.net. When the Battle.net login window
   appears, the installation is done. You can close it.

> [!TIP]
> **No GE-Proton yet?** [GE-Proton Pilot](https://github.com/schaetzlein/ge-proton-pilot)
> installs it for you and keeps it up to date. It never removes a version
> that Steam still uses, so Battle.net keeps working.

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
broken, it offers a repair. It also copies itself to `~/.local/bin` (if you
answer *Yes*, the default), so you can delete the downloaded file
afterwards. At the end it shows what to enter in Steam:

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

That's it. From now on the backup and the repair happen automatically every
time you start Battle.net from Steam.

To see the values for Steam again, run `bnet-proton-guard --setup`. To
update the script, repeat [step 2](#step-2-run-the-setup). Running the setup
again never breaks anything that already works.

### Step 4 (optional): Check that it works

Start Battle.net from Steam, then run:

```bash
tail -3 ~/.local/share/bnet-proton-guard/bnet-proton-guard.log
```

A line `Launch from Steam: registry OK` means the launch option works. If
there is none, check **Launch Options** in the Steam entry.

## Battle.net doesn't start anymore – what now?

Usually the script has already repaired it: you get a desktop notification
and Battle.net starts. If not, open a terminal and go through these steps
in order:

1. **Check the files:**

   ```bash
   bnet-proton-guard --check
   ```

   It shows `OK` or `BROKEN` for each of the three files.

2. **If a file is `BROKEN`,** put back the last good backup:

   ```bash
   bnet-proton-guard --restore
   ```

   This closes Battle.net and any game started from it first.

3. **If `--restore` says "No valid backup available"** (for example because
   the crash happened before you installed this script), install Battle.net
   again:

   ```bash
   bnet-proton-guard --rebuild
   ```

   This needs `Battle.net-Setup.exe` in your Downloads folder. Your Steam
   entry stays as it is, and the old folder is kept as a backup. Games that
   Battle.net installed into its default folder (`C:\Program Files (x86)`)
   stay in that old folder, and Battle.net has to find all games again (see
   [My games are gone after `--rebuild`](docs/troubleshooting.md#my-games-are-gone-after---rebuild)).
   With Flatpak or Snap Steam, see
   [`--rebuild` with Flatpak or Snap Steam](docs/troubleshooting.md#--rebuild-with-flatpak-or-snap-steam)
   first.

4. **If everything is `OK`,** the files are not the cause. Put
   `PROTON_LOG=1` and a space in front of the launch options, so they read
   for example
   `PROTON_LOG=1 /home/you/.local/bin/bnet-proton-guard %command%` (with
   your own path from the setup). Start Battle.net once and look at the
   newest `steam-*.log` file in your home folder. If you can't find the
   cause, look at [Questions and problems](docs/troubleshooting.md) or
   [open an issue](https://github.com/schaetzlein/bnet-proton-guard/issues).

If Battle.net or its installer hangs, `bnet-proton-guard --kill` stops it,
together with any game started from it. Steam games outside Battle.net are
left alone.

If the terminal says `bnet-proton-guard: command not found`, log out and in
again once, or type the full path instead: `~/.local/bin/bnet-proton-guard`.

## All commands

Normally Steam runs the script for you. These commands are for checks and
repairs by hand:

| Command | What it does |
|---|---|
| `bnet-proton-guard --setup` | Sets everything up, see [Installation](#installation) |
| `bnet-proton-guard --check` | Checks the files and shows how many backups there are |
| `bnet-proton-guard --backup` | Makes a backup now, unless nothing changed since the last one |
| `bnet-proton-guard --restore` | Closes Battle.net and puts back the newest good backup |
| `bnet-proton-guard --kill` | Stops a stuck Battle.net and the games started from it |
| `bnet-proton-guard --rebuild [Setup.exe]` | Installs Battle.net again when there is no backup. Keeps the Steam entry and the old folder |
| `bnet-proton-guard --version` | Shows the version |
| `bnet-proton-guard --help` | Shows a short help text |

## More

- [Questions and problems](docs/troubleshooting.md): special cases, such as
  several Battle.net entries, Flatpak or Snap Steam, Lutris and Heroic
- [How it works](docs/how-it-works.md): what the script checks and changes,
  where it keeps its files, how to undo a repair, and advanced options
- [Contributing](CONTRIBUTING.md): reporting problems, running the tests
- [GE-Proton Pilot](https://github.com/schaetzlein/ge-proton-pilot): keeps
  GE-Proton up to date for Steam on Linux

## License

[MIT](LICENSE)
