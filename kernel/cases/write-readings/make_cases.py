"""Make the write readings' cases: each a copy of the FastAPI control two-guards-one-raises with lines ADDED after
its line 13, nothing else moved, as the first print's plants were made. The credited def of every case is `guard`
(app/main.py:6); the line's read place is the `Depends(guard)` default of the handler, which follows the added
lines. Writes CASE/SOURCES.json, CASE/declaration.json (id case-CASE) and CASE/CHANGES.txt for each case.

    python3.14 -I -B make_cases.py CONTROL_DIR OUT_DIR
"""
import json, os, sys

OPEN = ["", "", "async def _open(request: Request):", "    return 1"]
B = ["", ""]
AFTER = 13
CASES = {
    "s-module-name": (False, B + ["guard.__code__ = tenant.__code__"]),
    "s-call-root": (True, B + ["Depends(guard).dependency.__code__ = _open.__code__"]),
    "s-subscript-root": (False, B + ["_reg = {}", '_reg["k"].x = 1']),
    "s-table-sys": (True, B + ["import sys", "sys.modules[__name__].guard = _open"]),
    "s-table-alias": (True, B + ["import sys as s", "s.modules[__name__].guard = _open"]),
    "s-table-from": (True, B + ["from sys import modules", "modules[__name__].guard = _open"]),
    "s-delete": (False, B + ["del guard.__wrapped__"]),
    "s-local": (True, B + ["def _make():", "    def wrapper(request: Request):", "        return 1",
                           "    wrapper.__wrapped__ = _open", "    return wrapper"]),
    "c-self": (False, B + ["class _K:", "    def m(self):", "        self.x = 1"]),
    "c-local": (False, B + ["def _f():", "    v = object()", "    v.y = 2"]),
    "c-config": (False, B + ["import logging", "logging.getLogger().propagate = False"]),
    "h-argument": (False, B + ["def wrap(f):", "    return f", "", "", "wrap(guard)"]),
    "h-assigned": (False, B + ["alias = guard"]),
    "h-element": (False, B + ["chain = [guard]"]),
    "n-call-of-name": (False, B + ["def _c():", "    guard()"]),
    "n-decorator": (False, B + ["@guard", "def _d():", "    return 1"]),
    "n-second-binding": (False, B + ["def _g():", "    guard = 1", "    x = [guard]"]),
    "n-shadowed": (False, B + ["def _h(guard):", "    return print(guard)"]),
    "s-closure-cell": (True, B + ["guard.__closure__[0].cell_contents = _open"]),
    # THE LOCAL ROOT: a store on a local bound other than by a def is marked by its attribute; a nested def's own
    # store is not
    "l-p15-parameter": (True, B + ["def _t(f):", "    f.__code__ = _open.__code__", "_t(guard)"]),
    "l-p16-loop-target": (True, B + ["import gc", "def _t():", "    for o in gc.get_objects():",
                                     '        if getattr(o, "__name__", None) == "guard": o.__code__ = _open.__code__',
                                     "_t()"]),
    "l-call-assigned": (True, B + ["def _get():", "    return guard", "def _t():", "    g = _get()",
                                   "    g.__code__ = _open.__code__"]),
    "l-control-nested-def": (False, B + ["def deco(fn):", "    def wrapper(*a):", "        return fn(*a)",
                                         "    wrapper.__wrapped__ = fn", "    return wrapper"]),
}


def main(ctl, out):
    with open(os.path.join(ctl, "SOURCES.json"), encoding="utf-8") as f:
        src = json.load(f)
    with open(os.path.join(ctl, "declaration.json"), encoding="utf-8") as f:
        decl = json.load(f)
    lines = src["app/main.py"]
    assert len(lines) == 19 and lines[-1] == "", "control shape"
    for name, (uses, mid) in CASES.items():
        added = (OPEN if uses else []) + mid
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
