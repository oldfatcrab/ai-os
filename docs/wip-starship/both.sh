#!/bin/sh
# Type the same command line into both lab panes.
. /tmp/pl/ids.sh
for b in $A $B; do rex send -b $b "$1" && rex send-key -b $b enter; done
