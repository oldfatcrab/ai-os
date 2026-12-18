"""Compare two Rex panes cell by cell (glyph, fg, bg, bold); fg of blank cells is ignored."""
import html, re, subprocess, sys
from html.parser import HTMLParser

class P(HTMLParser):
    def __init__(s): super().__init__(convert_charrefs=True); s.lines=[[]]; s.st=[]
    def handle_starttag(s, t, a): s.st.append(dict(a).get('style', ''))
    def handle_endtag(s, t): s.st and s.st.pop()
    def handle_data(s, d):
        st = s.st[-1] if s.st else ''
        fg = re.search(r'(?<!background-)color: ([^;]+)', st); bg = re.search(r'background-color: ([^;]+)', st)
        for ch in d:
            if ch == '\n': s.lines.append([]); continue
            s.lines[-1].append((ch, fg and fg.group(1), bg and bg.group(1), 'bold' in st))

def cells(block):
    p = P(); p.feed(subprocess.run(['rex', 'capture', '-b', block, '--format', 'html', '--trim'], capture_output=True, text=True).stdout)
    return [l for l in p.lines if l]

def norm(c): ch, fg, bg, b = c; return (ch, None if ch == ' ' else fg, bg, b and ch != ' ')

a, b = cells(sys.argv[1]), cells(sys.argv[2])
bad = 0
for i in range(max(len(a), len(b))):
    la, lb = (a[i] if i < len(a) else []), (b[i] if i < len(b) else [])
    for j in range(max(len(la), len(lb))):
        ca = norm(la[j]) if j < len(la) else None; cb = norm(lb[j]) if j < len(lb) else None
        if ca != cb:
            bad += 1
            if bad <= 15: print(f'line {i} col {j}: p10k={ca} star={cb}')
print('DIFF CELLS:', bad, '| lines', len(a), len(b))
