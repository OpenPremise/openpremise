"""Make the release-store mark's three plants and their controls, as make_cases.py makes its cases: each a copy of
the FastAPI control two-guards-one-raises (kernel/cases/fastapi-guard/apps/two-guards-one-raises) with lines ADDED
after its line 13, nothing else moved. h1-... is a release's class reached by an alias made by assignment, h2-... one
handed to a parameter, h3-... an item store on a release module's own table; k-... is the control of the case of the
same rest of name, made on an object of the application's own. Writes CASE/SOURCES.json, CASE/declaration.json (id
case-CASE) and CASE/CHANGES.txt for each; a folder that exists stops it. Each case's facts are made by make_facts.py.

    python3.14 -I -B make_plants.py CONTROL_DIR OUT_DIR
"""
import json, os, sys

AFTER = 13
B = ["", ""]
CASES = {
    "h1-import": B + ["other = 1", "import starlette.routing", "R = starlette.routing.Router", "R.handle = other"],
    "k-h1-import": B + ["other = 1", "class _routing: pass", "R = _routing.Router", "R.handle = other"],
    "h1-from": B + ["other = 1", "from starlette.routing import Router", "R = Router", "R.handle = other"],
    "k-h1-from": B + ["other = 1", "class Router: pass", "R = Router", "R.handle = other"],
    "h2-param": B + ["other = 1", "from starlette.routing import Router", "def patch(cls): cls.handle = other",
                     "patch(Router)"],
    "k-h2-param": B + ["other = 1", "class Router: pass", "def patch(cls): cls.handle = other", "patch(Router)"],
    "h3-item": B + ["class Mine: pass", "import starlette.convertors",
                    'starlette.convertors.CONVERTOR_TYPES["int"] = Mine'],
    "k-h3-item": B + ["class Mine: pass", "class _convertors: pass", '_convertors.CONVERTOR_TYPES["int"] = Mine'],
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
        print("WROTE", name)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: make_plants.py CONTROL_DIR OUT_DIR")
    main(sys.argv[1], sys.argv[2])
