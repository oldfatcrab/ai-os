#!/bin/sh
# For each command: clear both panes, run it in both, then diff the panes.
. /tmp/pl/ids.sh
for c in "$@"; do
  /tmp/pl/both.sh "clear"; sleep 1
  /tmp/pl/both.sh "$c"; sleep "${WAIT:-2}"
  echo "=== $c"; python3 /tmp/pl/cmp.py $A $B | grep -v "col 85: p10k=None" | tail -6
done
