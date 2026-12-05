#!/usr/bin/env python3
"""render_read.py IN OUT: renders one strict hand's read file (a TSV or notes file) into the footing records' byte class
(printable ASCII 0x20-0x7e and the line feed), REVERSIBLY, in this order:
  (i)   each back-slash becomes \\u{005C};
  (ii)  each literal "|" becomes \\u{007C};
  (iii) each tab becomes " | ";
  (iv)  every other character outside 0x20-0x7e but the line feed (a carriage return or any control byte, or any character
        above 0x7e) becomes \\u{XXXX}, its code point in hex;
  (v)   (a COUNTED AND LISTED exception: each place is printed as a DOTSLASH line) a "/" directly after a "." or ".." that begins a token (no letter, digit, "_" or "." before it) becomes \\u{002F}, so no
        line holds a token starting with a dot and a slash or two dots and a slash (the open tree's boundary refuses those).
After (i) and (ii), every " | " in the output is a tab and every "\\u{" begins an escape, so the hand's bytes come back exactly:
" | " to a tab, then each \\u{XXXX} to its character. No row, word or verdict is dropped.
THE ESCAPE'S ONE SPELLING: \\u{ then the code point in upper-case hex, at least four digits, no leading
zeros beyond four (U+0009 is \\u{0009}, U+1F600 is \\u{1F600}), then }: one code point, one spelling.
STOPS (exit 1, no file written): (a) the input is not valid UTF-8; (b) the output does not decode back to the input byte for
byte; (c) the output is over 1,048,576 bytes. Prints: the input's sha256, the output's sha256, and the count of each change."""
import sys, hashlib, re
src, dst = sys.argv[1:3]
raw = open(src, "rb").read()
try: t = raw.decode("utf-8")
except UnicodeDecodeError as e: print("STOP (a): not valid UTF-8:", e); sys.exit(1)
c = {"backslash": t.count("\\"), "pipe": t.count("|"), "tab": t.count("\t")}
t = t.replace("\\", "\\u{005C}").replace("|", "\\u{007C}").replace("\t", " | ")
out, other = [], 0
for ch in t:
    if ch == "\n" or 0x20 <= ord(ch) <= 0x7e: out.append(ch)
    else: other += 1; out.append("\\u{%04X}" % ord(ch))
r = "".join(out)
dotslash = len(re.findall(r"(?<![\w.])\.{1,2}/", r))
# rule (v) is a COUNTED AND LISTED exception: print every place, with its line in the rendered text
places = []
for no, ln in enumerate(r.split("\n"), 1):
    for m in re.finditer(r"(?<![\w.])\.{1,2}/", ln):
        places.append((no, ln[max(0, m.start() - 50):m.end() + 30]))
assert len(places) == dotslash
r = re.sub(r"(?<![\w.])(\.{1,2})/", lambda m: m.group(1) + "\\u{002F}", r)
b = r.encode("ascii")
def back(s):
    s = s.replace(" | ", "\t")
    return re.sub(r"\\u\{([0-9A-F]{4,6})\}", lambda m: chr(int(m.group(1), 16)), s)
if back(b.decode("ascii")).encode("utf-8") != raw: print("STOP (b): the output does not decode back to the input"); sys.exit(1)
if len(b) > 1048576: print("STOP (c): output over 1,048,576 bytes:", len(b)); sys.exit(1)
assert all(0x20 <= x <= 0x7e or x == 0x0a for x in b)
open(dst, "wb").write(b)
for no, ctx in places: print("DOTSLASH %s line %d: %s" % (src, no, ctx))
print(hashlib.sha256(raw).hexdigest(), hashlib.sha256(b).hexdigest(), "backslash", c["backslash"], "pipe", c["pipe"], "tab", c["tab"], "other", other, "dotslash", dotslash)
