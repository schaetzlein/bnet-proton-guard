#!/usr/bin/env bats
# Command line handling and --setup

load test_helper

@test "--version prints the version" {
  run "$GUARD" --version
  [ "$status" -eq 0 ]
  [[ $output =~ ^bnet-proton-guard\ [0-9]+\.[0-9]+$ ]]
}

@test "--help and no arguments print the usage" {
  run "$GUARD" --help
  [ "$status" -eq 0 ]
  [[ $output == *"Steam launch option"* ]]
  run "$GUARD"
  [ "$status" -eq 0 ]
  [[ $output == *"--rebuild"* ]]
}

@test "--prefix without a value fails instead of hanging" {
  run timeout 5 "$GUARD" --prefix
  [ "$status" -eq 1 ]
  [[ $output == *"--prefix needs a directory"* ]]
}

@test "--prefix=DIR works as well" {
  run "$GUARD" --prefix="$COMPAT/" --check
  [ "$status" -eq 0 ]
  [[ $output == *"Prefix:  $COMPAT"$'\n'* ]]
}

@test "--setup saves the prefix, installs the script and makes a backup" {
  run "$GUARD" --yes --setup
  [ "$status" -eq 0 ]
  [ -x "$HOME/.local/bin/bnet-proton-guard" ]
  cmp "$GUARD" "$HOME/.local/bin/bnet-proton-guard"
  # shellcheck source=/dev/null
  (. "$CONF_DIR/config"; [ "$BNET_PREFIX" = "$COMPAT" ])
  [ "$(backup_count)" -eq 1 ]
  [[ $output == *"$HOME/.local/bin/bnet-proton-guard %command%"* ]]
  [[ $output == *"TARGET          \"$COMPAT/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe\""* ]]
  [[ $output == *"START IN        \"$COMPAT/pfx/drive_c/Program Files (x86)/Battle.net/\""* ]]
  [[ $output == *"Script    ~/.local/bin/bnet-proton-guard (installed)"* ]]
  [[ $output == *"Registry  OK  system.reg · user.reg · userdef.reg"* ]]
  [[ $output == *"(new backup created)"* ]]
  [[ $output == *"Use the entry you installed Battle.net with. Don't add a new one"* ]]
}

@test "--setup offers to restore a broken registry" {
  make_backup 20250101-000000 good
  nullbyte_reg "$PFX/system.reg"
  run "$GUARD" --yes --setup
  [ "$status" -eq 0 ]
  [[ $output == *"Registry restored"* ]]
  cmp "$BACKUP_DIR/20250101-000000/system.reg" "$PFX/system.reg"
}

@test "--setup can run again and does not reinstall an identical copy" {
  run "$GUARD" --yes --setup
  [ "$status" -eq 0 ]
  run "$GUARD" --yes --setup
  [ "$status" -eq 0 ]
  [[ $output == *"Script    ~/.local/bin/bnet-proton-guard (up to date)"* ]]
  [[ $output == *"(no changes since the last one)"* ]]
  [ "$(backup_count)" -eq 1 ]
  [[ $output == *"$HOME/.local/bin/bnet-proton-guard %command%"* ]]
}

@test "--setup updates an older installed copy" {
  mkdir -p "$HOME/.local/bin"
  printf '#!/bin/sh\n# old version\n' >"$HOME/.local/bin/bnet-proton-guard"
  chmod +x "$HOME/.local/bin/bnet-proton-guard"
  run "$GUARD" --yes --setup
  [ "$status" -eq 0 ]
  [[ $output == *"Script    ~/.local/bin/bnet-proton-guard (updated)"* ]]
  cmp "$GUARD" "$HOME/.local/bin/bnet-proton-guard"
}

@test "a log larger than 100 KB is cut to its last 1000 lines" {
  mkdir -p "$DATA_DIR"
  for i in $(seq 1 3000); do printf '2025-01-01 00:00:00 old line %s with some padding text\n' "$i"; done >"$DATA_DIR/bnet-proton-guard.log"
  run "$GUARD" --prefix "$COMPAT" --check
  [ "$status" -eq 0 ]
  [ "$(wc -l <"$DATA_DIR/bnet-proton-guard.log")" -eq 1000 ]
  grep -q "old line 3000 " "$DATA_DIR/bnet-proton-guard.log"
  [ "$(grep -c "old line 2000 " "$DATA_DIR/bnet-proton-guard.log")" -eq 0 ]
}

@test "a small log is left alone" {
  mkdir -p "$DATA_DIR"
  printf 'line 1\nline 2\n' >"$DATA_DIR/bnet-proton-guard.log"
  run "$GUARD" --prefix "$COMPAT" --check
  [ "$(head -n1 "$DATA_DIR/bnet-proton-guard.log")" = "line 1" ]
}

@test "an unknown option fails with a clear message" {
  run "$GUARD" --chek
  [ "$status" -eq 1 ]
  [[ $output == *"Unknown option: --chek"* ]]
}

@test "options work after the command too" {
  mv "$COMPAT" "$T/elsewhere"
  run "$GUARD" --check --prefix "$T/elsewhere"
  [ "$status" -eq 0 ]
  [[ $output == *"Prefix:  $T/elsewhere"$'\n'* ]]
}

@test "two commands at once are refused" {
  run "$GUARD" --check --backup
  [ "$status" -eq 1 ]
  [[ $output == *"Only one command at a time"* ]]
}

@test "--setup does not say Done when the registry stays broken" {
  nullbyte_reg "$PFX/system.reg"
  # no backup, and the rebuild is declined because there is no setup file
  run "$GUARD" --yes --setup
  [ "$status" -eq 1 ]
  [[ $output != *"Done."* ]]
}
