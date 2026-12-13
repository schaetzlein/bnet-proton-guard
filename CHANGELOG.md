# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

### Fixed

- Unknown options such as a mistyped `--chek` now fail with a clear message
  instead of being run as a program.
- Options also work after the command, e.g. `--check --prefix DIR`.
- `--check`, `--backup`, `--restore` and `--kill` work on plain Wine prefixes
  without a `pfx` folder, as the docs said.
- When the registry is still broken at the end, `--setup` now says
  "Not done" and exits with `1` instead of saying "Done".
- `--rebuild` explains that games installed inside the prefix stay in the old
  folder and have to be moved before deleting it.

### Changed

- README and docs corrected: `--kill` and `--restore` also stop games started
  from Battle.net, how to switch between several Battle.net entries, where to
  find the Proton log, and how to go back to an older backup.

## 1.1 - 2026-12-13

### Changed

- `--setup` now shows all three values for the Steam shortcut (Target,
  Start In and Launch Options) with the field names Steam uses, and
  recommends renaming the shortcut and turning off the Steam Overlay.
- `--setup` output is shorter and easier to read: one status block with
  short `~` paths, the registry on one line when it is OK, and a clear block
  for Steam.
- `--setup` can be run again safely: an identical installed copy is not
  reinstalled, an older one is updated after asking.
- README rewritten for beginners: installation in four steps (including
  adding Battle.net to Steam with Proton), then what to do when Battle.net
  doesn't start anymore and all commands. Questions and problems moved to
  `docs/troubleshooting.md`, background, changed files and advanced options
  to `docs/how-it-works.md`, developer notes to `CONTRIBUTING.md`.
  GE-Proton Pilot gets a tip box in step 1.

### Added

- Every launch from Steam writes a `Launch from Steam: …` line to the log, so
  you can see that the launch option works.
- The log is kept small: past 100 KB only the last 1000 lines are kept.

### Removed

- GitHub Actions CI and the status badges. Run `make lint test` locally instead.
- GitHub releases and tags. The script is downloaded from the `main` branch.

## 1.0 - 2026-11-10

First public release.

### Added

- Steam launch option mode (`bnet-proton-guard %command%`): checks the Wine registry of
  the Battle.net prefix on every launch, backs it up when it is healthy (the last 5
  states, unchanged states are skipped) and restores the newest good backup when it is
  broken, with a desktop notification.
- `--setup`: finds the Battle.net prefix, installs the script to `~/.local/bin`, makes
  the first backup or offers a repair, and prints the Steam launch option.
- `--check`, `--backup` and `--restore` for manual use.
- `--kill`: stops stuck processes of this prefix only (matched by `WINEPREFIX`).
- `--rebuild`: recreates the prefix and reinstalls Battle.net with Proton, waits for
  the self-restarting installer and explains how to add installed games again via
  "Locate the game" and drive `Z:`.
- Detection of native, Flatpak and Snap Steam, of Battle.net prefixes and of Proton
  builds (GE-Proton first, newest first).
- Automatic migration of settings and backups from the pre-release name `bnet-guard`.
- Test suite (bats-core) with a fake Steam library, Battle.net prefix and Proton builds.
- GitHub Actions CI running ShellCheck and the tests.
