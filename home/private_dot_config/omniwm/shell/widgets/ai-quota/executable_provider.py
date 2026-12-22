#!/usr/bin/python3 -I
"""Quota source for the bar: asks `codexbar` every 5 minutes (sooner after a failure), prints OmniWM provider lines.

Only percentages and reset times leave this script (no account email). To replace CodexBar,
print the same ["state", "quotas", [...]] line from another tool.
"""
import json, select, subprocess, sys
from datetime import datetime
from pathlib import Path

CODEXBAR = "/opt/homebrew/bin/codexbar"
PROVIDERS = {"claude": "Claude", "codex": "Codex"}
EVERY = 300
RETRY = 30  # first retry after a failure (right after login the VPN is not up yet); doubles up to EVERY
CACHE = Path.home() / ".cache/ai-quota.json"  # last good numbers, so a restart does not hide them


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
    except (ValueError, LookupError, TypeError, AttributeError):
        return None
    return {"name": name, "windows": windows, "stale": False} if windows else None


def fetch(provider):
    cmd = [CODEXBAR, "usage", "--provider", provider, "--format", "json", "--source", "cli"]
    try:
        return subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def load():
    try:
        return {p: dict(q, stale=True) for p, q in json.loads(CACHE.read_text()).items() if p in PROVIDERS}
    except (OSError, ValueError, AttributeError, TypeError):
        return {}


def show(last):
    print(json.dumps(["state", "quotas", [last[p] for p in PROVIDERS if p in last]]), flush=True)


def next_wait(failures):
    """Seconds until the next reading, after this many failed readings in a row."""
    return min(EVERY, RETRY * 2 ** min(failures - 1, 9)) if failures else EVERY


def main():
    last = load()
    failures = 0
    if last:
        show(last)
    while True:
        failed = False
        for provider, name in PROVIDERS.items():
            new = quota(name, fetch(provider))
            if new:
                last[provider] = new
            else:
                failed = True
                if provider in last:
                    last[provider]["stale"] = True  # keep the old numbers, dimmed
        show(last)
        try:
            CACHE.parent.mkdir(exist_ok=True)
            CACHE.write_text(json.dumps(last))
        except OSError:
            pass
        # OmniWM closes stdin to stop this program.
        failures = failures + 1 if failed else 0
        if select.select([sys.stdin], [], [], next_wait(failures))[0] and not sys.stdin.readline():
            return


def check():
    ok = '[{"usage":{"primary":{"usedPercent":31,"resetsAt":"1970-01-01T01:00:00Z"},"secondary":{"usedPercent":4}}}]'
    assert [(w["left"], w["reset"], w["length"]) for w in quota("C", ok)["windows"]] == [
        (69, 3600, 18000), (96, None, 604800)]
    for bad in ("", '[{"error":{}}]', '[{"usage":{"primary":null}}]', '[{"usage":null}]'):
        assert quota("C", bad) is None
    assert [next_wait(n) for n in (0, 1, 2, 3, 4, 5, 5000)] == [300, 30, 60, 120, 240, 300, 300]
    print("ok")


if __name__ == "__main__":
    check() if sys.argv[1:] == ["--check"] else main()
