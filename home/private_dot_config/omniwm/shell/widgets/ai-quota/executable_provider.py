#!/usr/bin/python3 -I
"""Quota source for the bar: asks `codexbar` every 5 minutes, prints OmniWM provider lines.

Only percentages and reset times leave this script (no account email). To replace CodexBar,
print the same ["state", "quotas", [...]] line from another tool.
"""
import json, select, subprocess, sys
from datetime import datetime

CODEXBAR = "/opt/homebrew/bin/codexbar"
PROVIDERS = {"claude": "Claude", "codex": "Codex"}
EVERY = 300


def window(label, minutes, w):
    """Percent left, reset time (Unix seconds or None) and window length for one limit."""
    reset = w.get("resetsAt")
    if reset:
        reset = int(datetime.fromisoformat(reset.replace("Z", "+00:00")).timestamp())
    return {"label": label, "left": round(min(100, max(0, 100 - w["usedPercent"]))),
            "reset": reset or None, "length": 60 * (w.get("windowMinutes") or minutes)}


def quota(name, text):
    """One provider's JSON from codexbar -> bar data, or None when it has no quota."""
    try:
        usage = json.loads(text)[0]["usage"]
        windows = [
            window(label, minutes, w)
            for label, minutes, w in (("5h", 300, usage.get("primary")), ("7d", 10080, usage.get("secondary")))
            if w
        ]
    except (ValueError, LookupError, TypeError):
        return None
    return {"name": name, "windows": windows, "stale": False} if windows else None


def fetch(provider):
    cmd = [CODEXBAR, "usage", "--provider", provider, "--format", "json", "--source", "cli"]
    try:
        return subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def main():
    last = {}
    while True:
        for provider, name in PROVIDERS.items():
            new = quota(name, fetch(provider))
            if new:
                last[provider] = new
            elif provider in last:
                last[provider]["stale"] = True  # keep the old numbers, dimmed
        print(json.dumps(["state", "quotas", [last[p] for p in PROVIDERS if p in last]]), flush=True)
        # OmniWM closes stdin to stop this program.
        if select.select([sys.stdin], [], [], EVERY)[0] and not sys.stdin.readline():
            return


def check():
    ok = '[{"usage":{"primary":{"usedPercent":31,"resetsAt":"1970-01-01T01:00:00Z"},"secondary":{"usedPercent":4}}}]'
    assert [(w["left"], w["reset"], w["length"]) for w in quota("C", ok)["windows"]] == [
        (69, 3600, 18000), (96, None, 604800)]
    for bad in ("", '[{"error":{}}]', '[{"usage":{"primary":null}}]'):
        assert quota("C", bad) is None
    print("ok")


if __name__ == "__main__":
    check() if sys.argv[1:] == ["--check"] else main()
