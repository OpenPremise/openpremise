"""Check EXPRESS-AUTH-1 using a built kernel and its laid Express profile."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile


PRELUDE = "import express from 'express';\nimport passport from 'passport';\n"
APP = "const app = express();\n"
INIT = "app.use(passport.initialize());\n"
GUARD = "(req,res,next)=>{if(req.isAuthenticated()) return next(); return res.sendStatus(401);}"
HANDLER = "(req,res)=>res.send('ok')"
EXTERNAL = "import requireAuth from 'guard-package';\n"
DECLARED_GUARD = {"name": "requireAuth", "form": "middleware", "requires": "identity_present"}


def route(*handlers, path="/account"):
    return "app.get('" + path + "'," + ",".join(handlers) + ");\n"


def arrow_layout_cases():
    for label, end in (("lf", "\n"), ("cr", "\r"), ("crlf", "\r\n"),
                       ("line-separator", "\u2028"), ("paragraph-separator", "\u2029")):
        for kind, gap in (("bare", end), ("line-comment", "// note" + end),
                          ("block-comment", "/* note" + end + "*/")):
            yield (f"before-arrow-{label}-{kind}",
                   route(HANDLER.replace("=>", gap + "=>")), "not_established")
            yield (f"after-arrow-{label}-{kind}",
                   route(HANDLER.replace("=>", "=>" + gap)), "disproven")
    yield "inline-arrow-comment", route(HANDLER.replace("=>", "/* note */=>")), "disproven"
    yield ("named-multiline-arrow", "const reply = (req,res)=>\nres.send('ok');\n" + route("reply"),
           "disproven")
    yield ("later-invalid-arrow", route(HANDLER) + "const unused = (req,res)\n=>res.end();\n",
           "not_established")
    yield "invalid-concise-statement", route(HANDLER + ";"), "not_established"
    yield "valid-block-statement", route("(req,res)=>{res.send('ok');}"), "disproven"
    yield ("invalid-guard-arrow", route(GUARD.replace("=>", "\n=>"), HANDLER), "not_established")


def check(kernel, pinned, folder, name, js, expected, floor="general", guards=(), public=(),
          complete=True, entry="src/app.ts", files=(), witness_method="GET"):
    case = folder / name
    case.mkdir()
    src = {"schema": "assure.express.sources/v1", "complete": complete,
           "files": [{"path": entry, "text": js}, *files]}
    decl = {"schema": "assure.identity.declaration/v1", "id": "express-witness",
            "stack": "typescript/express", "app_roots": ["."], "registrations_complete": True,
            "app_objects": [{"file": entry, "var": "app", "kind": "app"}],
            "guards": list(guards), "public_routes": list(public)}
    for file, value in (("snapshot.json", src), ("declaration.json", decl)):
        (case / file).write_text(json.dumps(value) + "\n", encoding="utf-8")
    out = case / "claims.json"
    proc = subprocess.run([str(kernel), "check", "--profile", "javascript/express",
                           "--snapshot", str(case / "snapshot.json"), "--declaration",
                           str(case / "declaration.json"), "--pinned", str(pinned),
                           "--premise-floor", floor, "--out", str(out)], capture_output=True,
                          text=True, timeout=60)
    if proc.returncode:
        raise RuntimeError(f"{name} exited {proc.returncode}: {proc.stderr}")
    doc = json.loads(out.read_text(encoding="utf-8"))
    assert doc["premise_floor"] == floor, (name, doc)
    matches = [c for c in doc["claims"] if c["obligation_id"] == "EXPRESS-AUTH-1"]
    assert len(matches) == 1, (name, doc)
    claim = matches[0]
    assert claim["word"] == expected, (name, claim)
    if expected == "holds_on_assumed_code":
        assert "requireAuth" in claim["premise"] and "/account" in claim["premise"], claim
        assert claim["act"].startswith("On Enterprise: ") and "requireAuth" in claim["act"], claim
    else:
        assert "premise" not in claim and "act" not in claim, (name, claim)
    if expected == "disproven":
        counter = claim["counterexample"]
        assert counter["count"] == 1 and counter["cut"] is False, (name, claim)
        [fact] = counter["facts"]
        assert claim["fact_ids"] == [fact["id"]] and fact["kind"] == "express.guard", (name, claim)
        v = fact["values"]
        assert v["state"] == "exposed" and v["dispatch"] == "unsigned_reaches", (name, claim)
        assert (v["method"], v["route"], v["source"]) == (witness_method, "/account", entry), (name, v)
        assert type(v["line"]) is int and v["line"] > 0, v
        rows = [row.split("\t") for row in v["chains"].splitlines()]
        assert any((m, path, src, int(line)) == (v["method"], v["route"], v["source"], v["line"])
                   and effects.endswith("h") and set(effects) <= {"p", "h"}
                   for m, path, src, line, effects in rows), (name, v)
        assert js.splitlines()[v["line"] - 1].startswith("app.get("), (name, v)
    print(name, floor, expected)


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--kernel", type=Path, required=True)
    args.add_argument("--pinned", type=Path, required=True)
    opts = args.parse_args()
    kernel, pinned = opts.kernel.resolve(strict=True), opts.pinned.resolve(strict=True)
    prefix = PRELUDE + APP + INIT
    custom = PRELUDE + EXTERNAL + APP + route("requireAuth", HANDLER)
    with tempfile.TemporaryDirectory(prefix="express-guard-") as work:
        def run(name, source, word, **options):
            check(kernel, pinned, Path(work), name, source, word, **options)

        run("guarded", prefix + route(GUARD, HANDLER), "holds")
        run("removed-guard", prefix + route(HANDLER), "disproven")
        for name, source, expected in arrow_layout_cases():
            run(name, prefix + source, expected)
        run("strict-invalid-arrow", prefix + route(HANDLER.replace("=>", "\n=>")),
            "not_established", floor="strict")
        run("global-before", prefix + "app.use(" + GUARD + ");\n" + route(HANDLER), "holds")
        run("global-after", prefix + route(HANDLER) + "app.use(" + GUARD + ");\n", "disproven")
        run("deny-all", prefix + route("(req,res,next)=>res.sendStatus(403)", HANDLER), "not_established")
        run("pass", prefix + route("(req,res,next)=>next()", HANDLER), "disproven")
        run("unread-implementation", custom, "holds_on_assumed_code", guards=[DECLARED_GUARD])
        run("strict-unread-implementation", custom, "not_established", floor="strict", guards=[DECLARED_GUARD])
        run("implementation-supplied", prefix + "const requireAuth = " + GUARD + ";\n"
            + route("requireAuth", HANDLER), "holds", guards=[DECLARED_GUARD])
        run("unread-import-precedes-other-route", custom + route(HANDLER, path="/other"),
            "not_established", guards=[DECLARED_GUARD])
        run("public-get", prefix + route(HANDLER), "disproven", witness_method="HEAD",
            public=[{"method": "GET", "path": "/account"}])
        run("public-get-and-head", prefix + route(HANDLER), "not_established",
            public=[{"method": method, "path": "/account"} for method in ("GET", "HEAD")])
        run("private-method", prefix + route(HANDLER), "disproven",
            public=[{"method": "POST", "path": "/account"}])
        common = "const express = require('express');\n" + APP
        run("startup-completes", common + route(HANDLER), "disproven", entry="src/app.cjs")
        for name, barrier in (("throw", "throw Error('startup');"), ("exit", "process.exit(1);"),
                              ("return", "return;"), ("await", "await setup();"),
                              ("branch", "if (flag) return;")):
            run("startup-" + name, common + barrier + "\n" + route(HANDLER),
                "not_established", entry="src/app.cjs")
        run("esm-require-throws", common + route(HANDLER), "not_established", entry="src/app.mjs")
        run("manifest-esm-require-throws", common + route(HANDLER), "not_established",
            entry="src/app.js", files=[{"path": "package.json", "text": '{"type":"module"}'}])
        run("missing-import-before-registration", prefix + "import f from './missing.js';\n" + route(HANDLER),
            "not_established")
        run("hoisted-missing-import", prefix + route(HANDLER) + "import f from './missing.js';\n",
            "not_established")
        run("cjs-import-before-registration", prefix + route(HANDLER), "not_established",
            entry="src/app.cjs")
        run("strict-startup-throw", common + "throw Error();\n" + route(HANDLER),
            "not_established", entry="src/app.cjs", floor="strict")
        run("incomplete-files", prefix + route(HANDLER), "not_established", complete=False)


if __name__ == "__main__":
    main()
