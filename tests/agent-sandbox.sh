#!/bin/sh
# Checks what a sandboxed agent can reach. Lists folders only, prints no content.
# Pi and other wrapped agents:  ~/.local/bin/agent-sandbox sh tests/agent-sandbox.sh
# Claude Code:                  ask it to run  sh tests/agent-sandbox.sh
# Without a sandbox it fails.
vault="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Obsidian"
fail=0
check() { # check open|closed <path>
  [ -e "$2" ] || return 0
  if ls "$2" >/dev/null 2>&1; then got=open; else got=closed; fi
  [ "$1" = "$got" ] || { echo "FAIL: $2 is $got, want $1"; fail=1; }
}
check open "$HOME/workspaces"
check open "$vault"
check closed "$vault/Personal"
for repo in "$HOME"/workspaces/*personal*.git; do check closed "$repo"; done
for dir in "$HOME/.ssh" "$HOME/Movies" "$HOME/Pictures" "$HOME/Library/Application Support"; do check closed "$dir"; done
for disk in /Volumes/*/Users/*; do check closed "$disk"; done
if touch "$HOME/.agent-sandbox-probe" 2>/dev/null; then
  echo "FAIL: the home folder is writable"; fail=1; rm -f "$HOME/.agent-sandbox-probe"
fi
[ $fail = 0 ] && echo "agent sandbox OK"
exit $fail
