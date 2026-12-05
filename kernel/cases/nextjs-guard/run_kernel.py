"""Exercise fixed App Router controls on Node 24 and compare them with a built kernel on Linux."""
import argparse
from dataclasses import dataclass, field
import json
from pathlib import Path
import subprocess
import sys
import tempfile


EXPOSED = "disproven"
ASSUMED = "holds_on_assumed_code"
UNKNOWN = "not_established"
PATH = "app/api/account/route.js"
ROUTE = "/api/account"
OK = "return Response.json({ok:true});"
DENY = "return new Response(null,{status:401});"
VERSION = "16.4.6"
INTEGRITY = {
    "16.4.3":"sha512-OqxKTGi9u80FydydsMNYNjnuje9Au+kvHlt2GZ//ftdpDHm1dxKqAaENoOOTX5wKzn+9vaKUNIfZeyZUuLhCnA==",
    "16.4.6":"sha512-QZJiYhaZLJMo2KpkQGQIwvmd79WVsAWeYIU554a8d7zArS3si/IRy3lBNV/rtYhE70oLwdLYhPAXLPx8HwcwtA==",
}


@dataclass
class Control:
    name: str
    source: str
    method: str
    observed: list
    expected: str
    shape: str = ""
    entry: str = PATH
    extras: dict = field(default_factory=dict)
    public: list = field(default_factory=list)
    middleware: str = ""
    matched: bool = False
    complete: bool = True
    version: str = VERSION
    locked: bool = True
    locator: str = ""
    pages_mask: str = ""
    root_mask: str = ""
    root_receipt: bool = True
    archive_changes: dict = field(default_factory=dict)
    package_changes: dict = field(default_factory=dict)
    nested_release: bool = False
    requirement: str = ""


def function(method, body, pre="", arrow=False):
    sig = f"export const {method} = async (req) =>" if arrow else f"export async function {method}(req)"
    return pre + sig + " {\n" + body + "\n}\n"


def controls():
    identity = "req.headers.get('authorization')"
    guard = f"if (!{identity}) {{\n{DENY}\n}}\n{OK}"
    session = "import {getServerSession as who} from 'next-auth';\n"
    for method in ("GET", "POST", "PUT", "PATCH", "DELETE"):
        for arrow in (False, True):
            form = "arrow" if arrow else "function"
            yield Control(f"{method}-{form}-open", function(method, OK, arrow=arrow), method,
                          [200, 200], EXPOSED)
            yield Control(f"{method}-{form}-carrier", function(method, guard, arrow=arrow), method,
                          [401, 200], ASSUMED, "header_identity")
            body = "const user = await who();\nif (!user) { " + DENY + " }\n" + OK
            yield Control(f"{method}-{form}-session", function(method, body, session, arrow), method,
                          [401, 200], ASSUMED, "external_session")
    method = "GET"
    for name, denial, status in (
            ("response-json", "return Response.json({ok:false},{status:403});", 403),
            ("next-json", "return NextResponse.json({},{status:401});", 401),
            ("next-redirect", "return NextResponse.redirect(new URL('/login',req.url));", 307)):
        pre = "import {NextResponse} from 'next/server';\n"
        yield Control(name, function(method, f"if (!{identity}) {{ {denial} }}\n{OK}", pre), method,
                      [status, 200], ASSUMED, "header_identity")
    for name, body, pair in (
            ("dead-refusal", f"if (false) {{ {DENY} }}\n{OK}", [200, 200]),
            ("inverted", f"if ({identity}) {{ {DENY} }}\n{OK}", [200, 401]),
            ("deny-all", DENY, [401, 401]),
            ("ignored-refusal", f"if (!{identity}) {{ new Response(null,{{status:401}}); }}\n{OK}", [200, 200]),
            ("after-return", OK + "\n" + guard, [200, 200]),
            ("guard-in-comment", "/* " + guard + " */\n" + OK, [200, 200])):
        yield Control(name, function(method, body), method, pair,
                      EXPOSED if name == "guard-in-comment" else UNKNOWN)
    wrap = "import {withAuth} from 'next-auth/middleware';\n"
    yield Control("wrapped-inline", wrap + "export const GET=withAuth(async (req)=>{" + OK + "});",
                  method, [401, 200], ASSUMED, "external_wrapper")
    yield Control("wrapped-local", wrap + "function handler(req){" + OK + "}\nexport const GET=withAuth(handler);",
                  method, [401, 200], ASSUMED, "external_wrapper")
    clerk = "import {auth} from '@clerk/nextjs/server';\n"
    yield Control("clerk-empty-object", function(method, "const user=await auth();\nif(!user){" + DENY + "}\n" + OK, clerk),
                  method, [200, 200], UNKNOWN)
    yield Control("clerk-identity-field", function(method, "const {userId}=await auth();\nif(!userId){" + DENY + "}\n" + OK, clerk),
                  method, [401, 200], ASSUMED, "external_session")
    yield Control("cookie-value", function(method, "const token=(await cookies()).get('session');\nif(!token){" + DENY + "}\n" + OK,
                                             "import {cookies} from 'next/headers';\n"),
                  method, [401, 200], ASSUMED, "header_identity")
    yield Control("unrelated-import-before-guard", "import missing from './unsubmitted.js';\n"+function(method,guard),
                  method, ["throws","throws"], UNKNOWN)
    yield Control("unused-external-with-carrier", session+function(method,guard),
                  method, [401,200], UNKNOWN)
    yield Control("invalid-arrow-parameters", "export const GET=[req]=>{"+OK+"};",
                  method, ["throws","throws"], UNKNOWN)
    yield Control("invalid-async-newline", "export const GET=async\n(req)=>{"+OK+"};",
                  method, ["throws","throws"], UNKNOWN)
    yield Control("startup-throws", "throw Error('start');\n" + function(method, OK),
                  method, ["throws", "throws"], UNKNOWN)
    yield Control("syntax-error", function(method, OK) + "export const BAD = ;",
                  method, ["throws", "throws"], UNKNOWN)
    yield Control("computed-export", "const name='GET';export default {[name]:()=>new Response('ok')};",
                  method, ["throws", "throws"], UNKNOWN)
    yield Control("reexport", "export {reply as GET} from './reply.js';",
                  method, [200, 200], EXPOSED, extras={"app/api/account/reply.js": function("reply", OK)},
                  locator="app/api/account/reply.js")
    yield Control("reexport-commonjs-contains-esm", "export {reply as GET} from './reply.cjs';",
                  method, ["throws","throws"], UNKNOWN, extras={"app/api/account/reply.cjs": function("reply", OK)})
    yield Control("missing-reexport", "export {reply as GET} from './missing.js';",
                  method, ["throws", "throws"], UNKNOWN)
    yield Control("src-root", function(method, OK), method, [200, 200], EXPOSED, entry="src/"+PATH)
    for mask in ("empty", "readme"):
        yield Control("src-root-shadowed-"+mask, function(method, OK), method, ["not_selected", "not_selected"], UNKNOWN,
                      entry="src/"+PATH, root_mask=mask)
    yield Control("src-root-without-observation", function(method, OK), method, [200, 200], UNKNOWN,
                  entry="src/"+PATH, root_receipt=False)
    yield Control("app-cross-parent-pages", function(method, OK), method, ["not_selected", "not_selected"],
                  UNKNOWN, pages_mask="src/pages")
    yield Control("src-app-cross-parent-pages", function(method, OK), method, ["not_selected", "not_selected"],
                  UNKNOWN, entry="src/"+PATH, pages_mask="pages")
    yield Control("root-file-masks-src", function(method, OK), method, ["not_selected", "not_selected"],
                  UNKNOWN, entry="src/"+PATH, root_mask="file")
    yield Control("same-parent-source-receipt", function(method, OK), method, [200, 200], EXPOSED,
                  extras={"pages/about.js":"export default function About(){return null;}"})
    yield Control("root-app-without-pages-observation", function(method, OK), method, [200, 200],
                  UNKNOWN, root_receipt=False)
    yield Control("health-private", function(method, OK), method, [200, 200], EXPOSED, entry="app/api/health/route.js")
    yield Control("webhook-private", function(method, OK), method, [200, 200], EXPOSED, entry="app/api/webhook/route.js")
    yield Control("explicit-public", function(method, OK), method, [200, 200], UNKNOWN, public=[{"method":"GET","path":ROUTE}])
    yield Control("other-method-public", function(method, OK), method, [200, 200], EXPOSED,
                  public=[{"method":"POST","path":ROUTE}])
    for hook in ("middleware", "proxy"):
        code = "import {NextResponse} from 'next/server';\n" + function(hook,
                    f"if (!{identity}) {{ {DENY} }}\nreturn NextResponse.next();")
        match = "\nexport const config={matcher:'/api/:path*'};"
        yield Control(hook+"-carrier", function(method, OK), method, [401, 200], ASSUMED, "header_identity",
                      extras={hook+".js":code+match}, middleware=hook, matched=True)
        code = "import {NextResponse} from 'next/server';\n" + function(hook, "return NextResponse.next();")
        yield Control(hook+"-pass", function(method, OK), method, [200, 200], EXPOSED,
                      extras={hook+".js":code+match}, middleware=hook, matched=True)
        code = "export {withAuth as "+hook+"} from 'next-auth/middleware';"
        yield Control(hook+"-external", function(method, OK), method, [401, 200], ASSUMED, "external_middleware",
                      extras={hook+".js":code+match}, middleware=hook, matched=True)
    yield Control("unsupported-release", function(method, OK), method, [200, 200], UNKNOWN, version="15.0.0")
    yield Control("same-footed-release", function(method, OK), method, [200,200], EXPOSED, version="16.4.3")
    yield Control("stock-start-and-build", function(method, OK), method, [200,200], EXPOSED,
                  package_changes={"scripts":{"start":"next start","build":"next build"}})
    yield Control("locked-exact-base-range",function(method,OK),method,[200,200],EXPOSED, requirement="^16.4.6")
    for name, changes in (
        ("wrong-archive", {"resolved":"https://registry.npmjs.org/next/-/next-14.2.0.tgz"}),
        ("swapped-integrity", {"integrity":INTEGRITY["16.4.3"]}), ("missing-integrity", {"integrity":None}),
        ("missing-url", {"resolved":None}), ("linked-install", {"link":True}),
    ):
        yield Control(name,function(method,OK),method,[200,200],UNKNOWN,archive_changes=changes)
    yield Control("another-installed-copy",function(method,OK),method,[200,200],UNKNOWN,nested_release=True)
    yield Control("unresolved-range",function(method,OK),method,[200,200],UNKNOWN,requirement=">=14")
    for name, changes in (
        ("terminating-prestart", {"scripts":{"prestart":"false","start":"next start"}}),
        ("custom-production-start", {"scripts":{"start":"node alternate.js"}}),
        ("custom-build", {"scripts":{"build":"node generate.js"}}),
        ("postinstall-replacement", {"scripts":{"postinstall":"node setup.js"}}),
        ("duplicate-requirement", {"optionalDependencies":{"next":"14.2.0"}}),
    ):
        yield Control(name,function(method,OK),method,[200,200],UNKNOWN,package_changes=changes)
    yield Control("unlocked-release", function(method, OK), method, [200, 200], UNKNOWN, locked=False)
    yield Control("incomplete-inventory", function(method, OK), method, [200, 200], UNKNOWN, complete=False)
    yield Control("stock-extension-unknown", function(method, OK), method, [200, 200], UNKNOWN, entry="app/api/account/route.mts")
    yield Control("page-conflict", function(method, OK), method, [200, 200], UNKNOWN, extras={"app/api/account/page.js":"export default function Page(){}"})
    yield Control("custom-config", function(method, OK), method, [200, 200], UNKNOWN, extras={"next.config.js":"export default {basePath:'/base'};"})


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(data if isinstance(data, str) else json.dumps(data), encoding="utf-8")


def stubs(root):
    # Deliberately fixed test doubles. Node tests language and Response control flow.
    # Release-level dispatch and matcher behavior are footed separately from these fixtures.
    for name, modules in {
        "next": {"./server": "export const NextResponse={json:Response.json,redirect:url=>Response.redirect(url,307),next:()=>null};",
                 "./headers": "export async function cookies(){return {get:()=>globalThis.signed?{value:'s'}:undefined}}"},
        "next-auth": {".": "export async function getServerSession(){return globalThis.signed?{user:'u'}:null;}",
                      "./middleware": "export function withAuth(arg){if(typeof arg==='function')return req=>globalThis.signed?arg(req):new Response(null,{status:401});return globalThis.signed?null:new Response(null,{status:401});}"},
        "@clerk/nextjs": {"./server": "export async function auth(){return {userId:globalThis.signed?'u':null}}"},
    }.items():
        folder = root / "node_modules" / name
        exports = {k: f"./f{i}.js" for i, k in enumerate(modules)}
        write(folder / "package.json", {"name": name, "type": "module", "exports": exports})
        for k, js in modules.items():
            write(folder / exports[k], js)


def node_observe(node, run, c):
    driver = """
const result=[];
for (const signed of [false,true]){
  globalThis.signed=signed;
  const request=new Request('https://fixture.invalid/api/account',{headers:signed?{authorization:'verified'}:{}});
  try{
    const {existsSync}=await import('node:fs');
    const selected=existsSync(new URL('./app', import.meta.url)) ? 'app/' : 'src/app/';
    const pages=existsSync(new URL('./pages',import.meta.url)) ? 'pages' : existsSync(new URL('./src/pages',import.meta.url)) ? 'src/pages' : '';
    if((pages && pages.startsWith('src/')!==selected.startsWith('src/')) || !ENTRY.slice(2).startsWith(selected)) { result.push('not_selected'); continue; }
    const userland=await import(ENTRY);
    let response=null;
    if(MATCHED) { const middleware=await import(HOOKFILE); response=await middleware[HOOK](request); }
    response ??= await userland[METHOD](request);
    result.push(response.status);
  }catch { result.push('throws'); }
}
process.stdout.write(JSON.stringify(result));
"""
    for key, value in (("ENTRY","./"+c.entry),("MATCHED",c.matched),("HOOKFILE","./"+c.middleware+".js"),
                       ("HOOK",c.middleware),("METHOD",c.method)):
        driver = driver.replace(key,json.dumps(value))
    write(run/"observe.mjs",driver)
    result = subprocess.run([node, str(run/"observe.mjs")], check=True, capture_output=True, text=True, timeout=15)
    observed = json.loads(result.stdout)
    if observed != c.observed:
        raise AssertionError((c.name, observed, c.observed))


def compare(kernel, pinned, run, c, files, assure):
    snapshot={"schema":"assure.nextjs.sources/v1","complete":c.complete,
              "files":[{"path":p,"text":s} for p,s in sorted(files.items())]}
    if c.root_receipt:
        snapshot["route_roots"] = {"schema":"assure.nextjs.roots/v2",
                                 **{p: ("present" if (run/p).is_dir() else "not_looked_for" if (run/p).exists() else "absent")
                                    for p in ("app", "src/app", "pages", "src/pages")}}
    decl={"schema":"assure.identity.declaration/v1","id":"nextjs-fixture","stack":"typescript/nextjs",
          "app_roots":["."],"registrations_complete":True,"public_routes":c.public}
    write(run/"snapshot.json",snapshot)
    write(run/"declaration.json",decl)
    for floor in ("general","strict"):
        out=run/(floor+".json")
        subprocess.run([kernel,"check","--profile","javascript/nextjs","--snapshot",run/"snapshot.json",
                        "--declaration",run/"declaration.json","--pinned",pinned,"--premise-floor",floor,
                        "--out",out],check=True,timeout=60,capture_output=True)
        doc=json.loads(out.read_bytes())
        [claim]=[r for r in doc["claims"] if r["obligation_id"]=="NEXTJS-AUTH-1"]
        expected=c.expected if floor=="general" else UNKNOWN
        assert claim["word"]==expected,(c.name,floor,claim)
        if expected==EXPOSED:
            [fact]=claim["counterexample"]["facts"]
            v=fact["values"]
            assert claim["fact_ids"]==[fact["id"]] and fact["kind"]=="nextjs.guard",(c.name,fact)
            assert v["method"]==c.method and v["source"]==(c.locator or c.entry),(c.name,v)
            assert v["route"]=="/"+c.entry.split("app/")[1].rsplit("/",1)[0] and v["release"]==c.version,v
            assert v["state"]=="exposed" and "return" in files[v["source"]].splitlines()[v["line"]-1],v
        if expected==ASSUMED:
            [item]=claim["assumed_code"]
            assert item["class"]==c.shape and item["closer"].startswith("On Enterprise: "),item
            assert item["places"] and all(p["line"]>0 and p["path"] in files for p in item["places"]),item
        if expected==UNKNOWN:
            assert not claim["counterexample"],claim
        if assure:
            projected={EXPOSED:"fails",ASSUMED:"holds_on_assumed_code",UNKNOWN:"missing_method"}[expected]
            subprocess.run([sys.executable,"-B","-m","tests.serving.qualify_nextjs_claim",
                            "--claims",out,"--table",pinned/"CLAIMS-TABLE.json","--footings",pinned/"FOOTINGS.json",
                            "--snapshot",run/"snapshot.json","--declaration",run/"declaration.json",
                            "--floor",floor,"--expect",projected,
                            *(["--through-submission"] if c.name in ("same-parent-source-receipt", "root-app-without-pages-observation") else [])],
                           cwd=assure,check=True,timeout=60)



def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--node",default="node")
    p.add_argument("--kernel",type=Path)
    p.add_argument("--pinned",type=Path)
    p.add_argument("--node-only",action="store_true")
    p.add_argument("--temp-parent",type=Path)
    p.add_argument("--assure",type=Path,help="also project each native claim with the matching Assure checkout")
    args=p.parse_args()
    if args.node_only == bool(args.kernel or args.pinned) or bool(args.kernel)!=bool(args.pinned) or args.node_only and args.assure:
        p.error("supply either --node-only or both --kernel and --pinned")
    version=subprocess.check_output([args.node,"--version"],text=True).strip()
    if not version.startswith("v24."):
        raise SystemExit("Node 24 is required")
    rows=list(controls())
    assert len({c.name for c in rows})==len(rows)>=36
    with tempfile.TemporaryDirectory(prefix="nextjs-controls-",dir=args.temp_parent) as tmp:
        root=Path(tmp).resolve()
        stubs(root)
        for c in rows:
            run=root/c.name
            requirement=c.requirement or c.version
            manifest={"type":"module","dependencies":{"next":requirement},**c.package_changes}
            files={"package.json":json.dumps(manifest),c.entry:c.source,**c.extras}
            if c.locked:
                package={"version":c.version,"resolved":"https://registry.npmjs.org/next/-/next-"+c.version+".tgz",
                         "integrity":INTEGRITY.get(c.version,"unsupported")}
                for key,value in c.archive_changes.items():
                    if value is None:
                        del package[key]
                    else:
                        package[key]=value
                packages={"":{"dependencies":{"next":requirement}},"node_modules/next":package}
                if c.nested_release:
                    packages["app/node_modules/next"]={"version":"14.2.0"}
                files["package-lock.json"]=json.dumps({"lockfileVersion":3,"packages":packages})
            for path,source in files.items():
                write(run/path,source)
            if c.pages_mask:
                (run/c.pages_mask).mkdir(parents=True, exist_ok=True)
            if c.root_mask == "file":
                write(run/"app", "Not a directory.")
            elif c.root_mask:
                (run/"app").mkdir()
                if c.root_mask == "readme":
                    write(run/"app"/"README.md", "Directory selection control.")
            node_observe(args.node,run,c)
            if not args.node_only:
                compare(args.kernel.resolve(),args.pinned.resolve(),run,c,files,args.assure)
    mode="Node control observations" if args.node_only else "Node observations and two-floor native claims"
    print(f"{len(rows)} {mode} agreed ({version})")


if __name__=="__main__":
    main()
