# How it works

Background for those who want to know what the script does in detail. For
installation and everyday use, see the [README](../README.md).

## Why Battle.net stops starting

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

## What the script does

bnet-proton-guard runs in front of Battle.net as its Steam launch option. On
every start it:

1. **checks** that all three registry files look like valid 64-bit Wine
   registry files (not empty, the right first line and the `#arch=win64`
   line),
2. **backs them up** if they are fine (the 5 newest copies are kept, unchanged
   states are skipped),
3. **repairs them** if one is broken: it puts back the newest good backup,
   keeps the broken files and shows a desktop notification (with
   `notify-send`, which almost every desktop has; without it, the repair
   works the same, just without the notification),
4. **starts Battle.net** as usual.

It finds Steam (standard, Flatpak or Snap), your Battle.net prefix and your
Proton versions (GE-Proton and Valve's Proton) by itself, and only asks when
it has to choose.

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

**To go back to an older backup,** close Battle.net and copy its files into
the prefix:

```bash
cp ~/.local/share/bnet-proton-guard/<id>/YYYYMMDD-HHMMSS/*.reg \
   ~/.local/share/Steam/steamapps/compatdata/<id>/pfx/
```

The `broken-*` folders are kept for a closer look or a bug report. Copying
them back doesn't help: the script finds them broken on the next start and
repairs them again.

## Advanced options

Options can go before or after the command:

| Option / variable | What it does |
|---|---|
| `--prefix DIR` | Uses this prefix folder (`…/steamapps/compatdata/<id>`, or a plain Wine prefix) instead of the saved or found one |
| `--yes`, `-y` | Never asks and takes the suggested answers |
| `BNET_GUARD_KEEP=N` | Keeps `N` backups instead of 5 |
| `NO_COLOR=1` | Turns off colors |

Exit code `0` means everything worked, `1` means something went wrong (the
message says what), `--check` found a broken file or `--setup` could not
repair it. As a Steam launch option the script ends with Battle.net's own
exit code.
