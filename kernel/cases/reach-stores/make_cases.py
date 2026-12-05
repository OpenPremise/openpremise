"""Make the reach reading's cases: each a copy of the FastAPI control two-guards-one-raises
(kernel/cases/fastapi-guard/apps/two-guards-one-raises) with lines ADDED after its line 13, nothing else moved, as
kernel/cases/write-readings is made. Writes CASE/SOURCES.json, CASE/declaration.json (id case-CASE) and
CASE/CHANGES.txt for each case. A case named m-... is marked by `reach`, n-... is returned as `namespace_name`, u-...
is noise that must stay unmarked, and r-... is a store the reading cannot tell (it returns unread). The m-f...
cases are the flow's seven forms.

    python3.14 -I -B make_cases.py CONTROL_DIR OUT_DIR
"""
import json, os, sys

AFTER = 13
B = ["", ""]
# a function and a value of the module for the cases that hand one on
H = B + ["def helper():", "    return 1", "", "", "other = 1"]
LOOP = ["for o in gc.get_objects():", "    if callable(o):", "        o.__signature__ = None"]
# the flow's forms: each stores `__code__` on the module object inspect.getmodule hands back
I = H + ["import inspect"]
CODE = "m.__code__ = other.__code__"
CASES = {
    "m-p1-gc-loop": B + ["import gc"] + LOOP,
    "m-p4b-getmodule": H + ["import inspect", "inspect.getmodule(helper).guard = other"],
    "m-p4b-local": H + ["import inspect", "", "", "def _f():", "    m = inspect.getmodule(helper)",
                        "    m.guard = other"],
    "m-p7-linecache": B + ["import linecache", "linecache.cache[__file__] = (1, None, [], __file__)"],
    "m-p8-attrgetter": H + ["import operator", 'operator.attrgetter("__globals__")(helper)["x"] = None'],
    "m-p9-class": H + ["import inspect", 'inspect.getmodule(helper).__class__ = type("M", (type(inspect),), {})'],
    "m-p16-def-loop": B + ["import gc", "", "", "def _t():"] + ["    " + x for x in LOOP] + ["", "", "_t()"],
    "m-globals-item": B + ['globals()["x"] = 1'],
    "n-p6-loader": B + ["class L:", "    def load_module(self, name):", "        return None", "", "",
                        "__loader__ = L()"],
    "n-spec-top": B + ["__spec__ = None"],
    "n-spec-attr": B + ["import inspect as m", "m.__spec__ = None"],
    "u-super-context": B + ["class V:", "    def get(self):", "        context = super().get_context_data()",
                            '        context["x"] = 1', "        return context"],
    "u-logger": B + ["import logging", 'logger = logging.getLogger("a")', "logger.propagate = False"],
    "u-environ": B + ["import os", 'os.environ["X"] = "1"'],
    "u-signature": H + ["import inspect", "s = inspect.signature(helper)"],
    "u-local-dict": B + ["def _d():", "    d = {}", '    d["k"] = 1', "    return d"],
    "m-fa-callee-name": I + ["g = inspect.getmodule", "g(helper).__code__ = other.__code__"],
    "m-fb-unpack": I + ["m, _n = inspect.getmodule(helper), 0", CODE],
    "m-fc-conditional": I + ["flag = True", "m = inspect.getmodule(helper) if flag else None", CODE],
    "m-fd-for-display": I + ["for m in [inspect.getmodule(helper)]:", "    " + CODE],
    "m-fe-parameter": I + ["def f(m):", "    " + CODE, "f(inspect.getmodule(helper).guard)"],
    "m-ff-return": I + ["def g():", "    return inspect.getmodule(helper)", "g().__code__ = other.__code__"],
    "m-fg-holder": I + ["class H:", "    def __init__(self):", "        self.m = inspect.getmodule(helper)",
                        "        self.m.__code__ = other.__code__", "H()"],
    "r-fe-handed-on": I + ["def f(m):", "    " + CODE, "list(map(f, [inspect.getmodule(helper)]))"],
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
