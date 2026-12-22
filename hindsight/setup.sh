#!/bin/zsh
# Starts the Hindsight memory server at login, on this Mac only. Run it again after changing server.env.
set -eu
umask 077
here=${0:A:h}
dir="$HOME/.hindsight/server"
label=com.golsonxie.hindsight
plist="$HOME/Library/LaunchAgents/$label.plist"
mkdir -p "$dir"

key=$(plutil -extract auth.api_key raw -o - "$HOME/.omlx/settings.json")
{ cat "$here/server.env"; print -r -- "HINDSIGHT_API_EMBEDDINGS_OPENAI_API_KEY='$key'"; } > "$dir/.env"

plutil -create xml1 "$plist"
plutil -insert Label -string "$label" "$plist"
plutil -insert ProgramArguments -array "$plist"
plutil -insert ProgramArguments -string "$HOME/.local/bin/hindsight-api" -append "$plist"
plutil -insert WorkingDirectory -string "$dir" "$plist"  # it reads .env from here
plutil -insert RunAtLoad -bool true "$plist"
plutil -insert KeepAlive -bool true "$plist"  # also covers a login where oMLX is not up yet
plutil -insert ThrottleInterval -integer 30 "$plist"
plutil -insert StandardOutPath -string "$HOME/Library/Logs/$label.log" "$plist"
plutil -insert StandardErrorPath -string "$HOME/Library/Logs/$label.log" "$plist"
launchctl bootout --wait "gui/$UID/$label" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$plist"

for _ in {1..30}; do
  curl -sf -m 5 http://127.0.0.1:8888/health && { echo; exit 0; }
  sleep 2
done
echo "Hindsight did not start; see ~/Library/Logs/$label.log" >&2
exit 1
