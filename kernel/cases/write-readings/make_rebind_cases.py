"""Make the rebind mark's cases beside the write readings' cases, as make_cases.py makes those: each a copy of the
FastAPI control two-guards-one-raises with lines ADDED after its line 13, nothing else moved. The credited def of
every case is `guard` (app/main.py:6); the form's names they are read with are in EXPECTED-REBIND.txt. Writes
CASE/SOURCES.json, CASE/declaration.json (id case-CASE) and CASE/CHANGES.txt for each case.

    python3.14 -I -B make_rebind_cases.py CONTROL_DIR OUT_DIR
"""
import json, os, sys

B = ["", ""]
AFTER = 13
CASES = {
    "r-call-request": B + ["import inspect", "inspect.getmodule(helper).Request = str"],
    "r-call-guard": B + ["def other(request: Request): return None", "import inspect",
                         "inspect.getmodule(helper).guard = other"],
    "r-local-guard": B + ["import inspect", "def f():", "    m = inspect.getmodule(helper)", "    m.guard = None",
                          "f()"],
    "r-call-extra": B + ["import inspect", "inspect.getmodule(helper).extra = 1"],
    "r-load-guard": B + ["import inspect", "x = inspect.getmodule(helper).guard"],
    "r-self-guard": B + ["class _K:", "    def __init__(self):", "        self.guard = 1"],
}


def main(ctl, out):
    with open(os.path.join(ctl, "SOURCES.json"), encoding="utf-8") as f:
        src = json.load(f)
    with open(os.path.join(ctl, "declaration.json"), encoding="utf-8") as f:
        decl = json.load(f)
    lines = src["app/main.py"]
    assert len(lines) == 19 and lines[-1] == "", "control shape"
    for name, added in CASES.items():
        d = os.path.join(out, name)
        os.makedirs(d)
        s2 = dict(src)
        s2["app/main.py"] = lines[:AFTER] + added + lines[AFTER:]
        d2 = dict(decl)
        d2["id"] = "case-" + name
        ch = ["+app/main.py:%d %s" % (AFTER + 1 + i, t) for i, t in enumerate(added)]
        ch.append("app/main.py: control lines 1-%d at 1-%d; control %d-%d at %d-%d"
                  % (AFTER, AFTER, AFTER + 1, len(lines), AFTER + 1 + len(added), len(lines) + len(added)))
        for p, v in (("SOURCES.json", s2), ("declaration.json", d2)):
            with open(os.path.join(d, p), "w", encoding="utf-8") as f:
                json.dump(v, f, indent=1)
                f.write("\n")
        with open(os.path.join(d, "CHANGES.txt"), "w", encoding="utf-8") as f:
            f.write("\n".join(ch) + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:3])
