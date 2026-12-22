#!/usr/bin/python3 -I
"""VPN name for the bar, every 30 seconds. Any VPN listed in macOS's Network settings works."""
import json, re, select, subprocess, sys


def connected(text):
    names = re.findall(r'^\*?\s*\(Connected\).*"([^"]+)"\s*\[', text, re.M)
    return ", ".join(names) or "off"


def main():
    while True:
        try:
            out = subprocess.run(["/usr/sbin/scutil", "--nc", "list"], capture_output=True, text=True, timeout=10)
            name = connected(out.stdout) if out.returncode == 0 else "unavailable"
        except (OSError, subprocess.TimeoutExpired):
            name = "unavailable"
        print(json.dumps(["state", "vpn", name]), flush=True)
        # OmniWM closes stdin to stop this program.
        if select.select([sys.stdin], [], [], 30)[0] and not sys.stdin.readline():
            return


def check():
    row = '* (%s)   7F08 VPN (x) "Home"   [VPN:x]\n'
    assert connected(row % "Connected") == "Home"
    assert connected(row % "Disconnected") == connected("") == "off"
    assert connected('* (Connected)   7F09 IPSec   "Office"   [IPSec]\n') == "Office"
    assert connected('* (Connected)   7F0A PPP --> L2TP "Lab"   [PPP:L2TP]\n') == "Lab"
    print("ok")


if __name__ == "__main__":
    check() if sys.argv[1:] == ["--check"] else main()
