"""Print, for each Django wheel given, the two defaults' lines in django/conf/global_settings.py, read as text from
the archive (nothing of it runs): line number, the line's sha256, and whether every release's line is the same bytes.
    python3 -I -B print_defaults.py WANT.txt WHEELDIR"""
import hashlib, os, re, sys, zipfile
want = [l.split() for l in open(sys.argv[1]).read().splitlines()[1:] if l.strip()]
names = {"SESSION_ENGINE": re.compile(rb"^SESSION_ENGINE\s*="), "BACKENDS": re.compile(rb"^AUTHEN" + rb"TICATION_BACKENDS\s*=")}
seen = {k: set() for k in names}
for v, url, sha, size, *rest in want:
    fn = os.path.join(sys.argv[2], url.rsplit("/", 1)[1])
    with zipfile.ZipFile(fn) as z:
        lines = z.read("django/conf/global_settings.py").splitlines()
    out = [v, "wheel", sha[:16]]
    for k, rx in names.items():
        hits = [(i + 1, l) for i, l in enumerate(lines) if rx.match(l)]
        assert len(hits) == 1, (v, k, len(hits))
        n, l = hits[0]
        h = hashlib.sha256(l).hexdigest()[:16]
        seen[k].add(l)
        out += [k, ":%d" % n, h]
    print(" ".join(out))
for k in names:
    print("%s: %d distinct line(s) over %d releases; the line's value: %s" % (
        k, len(seen[k]), len(want), (list(seen[k])[0].split(b"=", 1)[1].strip().decode() if len(seen[k]) == 1 else "DIFFERS")))
