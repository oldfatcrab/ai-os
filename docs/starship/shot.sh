#!/bin/zsh
# shot.sh NAME: render both panes' rex captures side by side to shots/NAME.png
. /tmp/pl/ids.sh
out=/tmp/pl/shots/$1.png; h=/tmp/pl/shot.html
{
print '<html><head><meta charset="utf-8"><style>
body{margin:0;background:#11111b;color:#cdd6f4;font:14px "MesloLGS Nerd Font"}
:root{--vt-palette-246:#949494;--vt-palette-248:#a8a8a8;--vt-palette-76:#5fd700;--vt-palette-178:#d7af00;--vt-palette-39:#00afff;--vt-palette-196:#ff0000}
.w{display:flex;gap:8px;padding:8px}.p{background:#1e1e2e;padding:10px 14px;width:780px;overflow:hidden}
.p>div{font-family:"MesloLGS Nerd Font"!important;line-height:1.25}h4{margin:0 0 6px;color:#a6adc8;font:12px sans-serif}
</style></head><body><div class="w"><div class="p"><h4>powerlevel10k</h4>'
rex capture -b $A --format html
print '</div><div class="p"><h4>starship</h4>'
rex capture -b $B --format html
print '</div></div></body></html>'
} > $h
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --window-size=1600,${2:-160} --screenshot=$out file://$h >/dev/null 2>&1
ls -la $out
