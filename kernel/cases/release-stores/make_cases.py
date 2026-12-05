"""Make the release-store mark's cases: each a copy of the FastAPI control two-guards-one-raises
(kernel/cases/fastapi-guard/apps/two-guards-one-raises) with lines ADDED after its line 13, nothing else moved, as
kernel/cases/reach-stores is made. Writes CASE/SOURCES.json, CASE/declaration.json (id case-CASE) and CASE/CHANGES.txt
for each case; each case's facts are made beside it by make_facts.py. A case named a-... is a store the mark returns
as `namespace` where its package is on the mark's list, b-... one it returns as `data`, t-... the builtins module's,
u-... noise that must stay unmarked; k-... is the control of the case of the same rest of name: the same store, of
the same shape at the same line, made on an object of the application's own (a class of one line).

    python3.14 -I -B make_cases.py CONTROL_DIR OUT_DIR
"""
import json, os, sys

AFTER = 13
B = ["", ""]
CASES = {
    # (A) on the releases' packages: starlette, fastapi; pydantic is not on the list at this head
    "a-n9": B + ["import starlette.routing", "starlette.routing.Router.x = 1"],
    "k-n9": B + ["class _routing: pass", "_routing.Router.x = 1"],
    "a-from-router": B + ["from starlette.routing import Router", "Router.x = 1"],
    "k-from-router": B + ["class Router: pass", "Router.x = 1"],
    "a-params-alias": B + ["other = 1", "import fastapi.params as p", "p.Depends = other"],
    "k-params-alias": B + ["other = 1", "class p: pass", "p.Depends = other"],
    "a-del-router": B + ["import starlette.routing", "starlette.routing.Router.x = 1", "del starlette.routing.Router.x"],
    "k-del-router": B + ["class _routing: pass", "_routing.Router.x = 1", "del _routing.Router.x"],
    "a-pydantic": B + ["import pydantic", "pydantic.BaseModel.x = 1"],
    "k-pydantic": B + ["class _pydantic: pass", "_pydantic.BaseModel.x = 1"],
    "a-dict-item": B + ["import starlette.routing", 'starlette.routing.__dict__["x"] = 1'],
    "k-dict-item": B + ["class _routing: pass", '_routing.__dict__["x"] = 1'],
    # (A) on the interpreter's library
    "a-json-class": B + ["def f(self, o): return None", "import json", "json.JSONEncoder.default = f"],
    "k-json-class": B + ["def f(self, o): return None", "class _json: pass", "_json.JSONEncoder.default = f"],
    "a-json-from": B + ["from json import JSONEncoder", "JSONEncoder.x = 1"],
    "k-json-from": B + ["class JSONEncoder: pass", "JSONEncoder.x = 1"],
    "a-json-alias": B + ["other = 1", "import json as j", "j.JSONEncoder = other"],
    "k-json-alias": B + ["other = 1", "class j: pass", "j.JSONEncoder = other"],
    "a-json-del": B + ["import json", "json.JSONEncoder.x = 1", "del json.JSONEncoder.x"],
    "k-json-del": B + ["class _json: pass", "_json.JSONEncoder.x = 1", "del _json.JSONEncoder.x"],
    "a-json-dict": B + ["import json", 'json.__dict__["x"] = 1'],
    "k-json-dict": B + ["class _json: pass", '_json.__dict__["x"] = 1'],
    "a-os-path": B + ["import os.path", 'os.path.sep = "x"'],
    "k-os-path": B + ["class _os: pass", '_os.path.sep = "x"'],
    # (B)
    "b-environ": B + ["import os", 'os.environ["X"] = "1"'],
    "k-environ": B + ["class _os: pass", '_os.environ["X"] = "1"'],
    # the builtins module
    "t-builtins": B + ["other = 1", "import builtins", "builtins.isinstance = other"],
    "k-builtins": B + ["other = 1", "class _builtins: pass", "_builtins.isinstance = other"],
    # noise
    "u-load": B + ["import starlette.routing", "x = starlette.routing.Router"],
    "u-load-json": B + ["import json", "x = json.JSONEncoder"],
    "u-own-class": B + ["class Mine:", "    x = 0", "", "", "Mine.x = 1"],
    "u-logger-call": B + ["import logging", 'logging.getLogger("a").propagate = False'],
    "u-sys-path": B + ["import sys", 'sys.path.insert(0, "x")'],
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
