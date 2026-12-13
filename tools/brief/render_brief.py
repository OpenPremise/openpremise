#!/usr/bin/env python3
"""Render an offline Executive Proof Brief. The CLI always replays before writing."""
import argparse
import base64
from collections import Counter, defaultdict
import hashlib
from html import escape
from pathlib import Path
import re
import sys
import unicodedata

STATES = {
    "HOLDS": "holds",
    "HOLDS UNDER NAMED PREMISES": "conditional",
    "DISPROVEN": "disproven",
    "NOT ESTABLISHED": "gap",
}
ORDER = ("DISPROVEN", "NOT ESTABLISHED", "HOLDS UNDER NAMED PREMISES", "HOLDS")

CSS = """\
:root{
  color-scheme:light;
  --paper:#FAF9F6;--sheet:#FFFFFF;--well:#F4F1EB;--rule:#E5E5E0;--edge:#CACDC8;
  --ink:#111315;--body:#333A40;--muted:#4A5058;--caption:#59616A;--accent:#143F32;
  --holds:#0F6E4A;--disproven:#B42318;--gap:#9A5B13;
  --sans:Inter,-apple-system,BlinkMacSystemFont,"Segoe UI",system-ui,sans-serif;
  --serif:"Cormorant Garamond",Georgia,"Times New Roman",serif;
  --mono:ui-monospace,"SFMono-Regular",Menlo,Consolas,monospace;
}
*{box-sizing:border-box}
body{margin:0 auto;padding:0 clamp(20px,4vw,48px) 56px;max-width:1064px;background:var(--paper);
  font:16px/1.55 var(--sans);font-variant-numeric:tabular-nums;color:var(--body);overflow-wrap:anywhere}
p,h1,h2,h3,h4,dl,dd,ul{margin:0}
ul{padding-left:20px}
h1,h2,.brand{font-family:var(--serif);font-weight:400;color:var(--ink);line-height:1.08;letter-spacing:-.025em}
h1{font-size:clamp(38px,5.5vw,56px);margin-bottom:16px;text-wrap:balance}
h2{font-size:clamp(28px,3.4vw,34px);margin-bottom:12px}
h3,h4{font-size:16px;font-weight:600;line-height:1.45}
code,.number,.counts dd,.label{font-family:var(--mono);font-variant-numeric:tabular-nums}
code{display:block;font-size:13px;white-space:pre-wrap;unicode-bidi:isolate;color:var(--body)}
a,summary{color:var(--accent);cursor:pointer;text-underline-offset:.25em}
:focus-visible{outline:3px solid var(--accent);outline-offset:4px}
.skip{position:absolute;left:20px;top:-10em;background:var(--sheet);padding:12px}
.skip:focus{top:12px}
.mast,.heading,.section-head,.line{display:flex;flex-wrap:wrap;justify-content:space-between;align-items:baseline;gap:8px 24px}
.mast{padding:20px 0;border-bottom:1px solid var(--edge);font-size:14px}
.brand{font-size:24px}
.mast .brand{margin-right:12px;padding-right:12px;border-right:1px solid var(--edge)}
.heading{padding:40px 0 24px}
.label,.state,dt{font-size:12px;font-weight:560;line-height:1.5}
.label{letter-spacing:.065em;text-transform:uppercase;color:var(--muted)}
.name{font-size:20px;color:var(--ink);font-weight:560;letter-spacing:-.015em}
.revision{margin:4px 0 8px}
.revision,.roll,.note,.scope{font-size:14px;color:var(--muted)}
.note,.scope,.claim,.evidence{max-width:548px}
.scope{margin-top:8px}
.counts{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));border-top:2px solid var(--ink);
  background:var(--sheet);border-bottom:1px solid var(--edge)}
.counts div{padding:20px;display:flex;flex-direction:column;justify-content:space-between;gap:8px}
.counts div+div{border-left:1px solid var(--rule)}
.counts dd{font-size:32px;line-height:1.1;color:var(--ink);letter-spacing:-.045em}
.holds,.conditional{color:var(--holds)}
.disproven{color:var(--disproven)}
.gap{color:var(--gap)}
.roll{margin-top:12px}
.section-head{margin:44px 0 8px}
.stack{border-top:1px solid var(--edge)}
summary{padding:16px 0}
summary::marker{font-size:13px}
summary:hover .key{text-decoration:underline}
summary h3,summary h4{display:inline}
.key{color:var(--ink);font-weight:600}
.mix{display:flex;gap:4px 20px;flex-wrap:wrap;margin:4px 0 0 16px}
.mix b{font-family:var(--mono)}
.overview,article{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,548px);gap:16px 32px}
.overview{padding:16px 20px 20px;background:var(--well)}
.side{font-size:14px}
.side summary{padding:8px 0}
.side code{margin-top:4px}
.side dt{color:var(--muted);font-weight:500}
.side dd+dt{margin-top:12px}
.side code,.digests code{font-size:12px}
article{padding:20px 20px 24px;border-bottom:1px solid var(--rule);background:var(--sheet)}
article:last-child{border-bottom:none}
.citation{margin-top:8px}
.evidence{min-width:0;font-size:14px}
.evidence summary{padding:10px 0;font-size:14px}
.evidence h4{font-size:14px;font-weight:500}
.branch{margin-left:4px;padding-left:16px;border-left:1px solid var(--edge)}
.branch dt{margin:12px 0 4px;color:var(--muted)}
.branch dt:first-child{margin-top:0}
.branch dd{white-space:pre-wrap}
.branch dd+dd{margin-top:8px}
.checks{list-style:none;padding:0}
.checks li{display:flex;justify-content:space-between;gap:12px;border-bottom:1px solid var(--rule);padding:4px 0}
.checks strong{font:13px/1.55 var(--mono)}
.digests{margin-top:16px}
.stamp{margin-top:40px;border-top:2px solid var(--ink);padding:24px;background:var(--sheet)}
.stamp .note{margin:12px 0}
.command{padding:12px;background:var(--well)}
.stamp dl{display:grid;grid-template-columns:minmax(0,140px) minmax(0,1fr);gap:8px 20px}
.stamp dt{color:var(--muted)}
footer{margin-top:12px}
@media screen{
  main{display:flex;flex-direction:column}
  .stamp{order:1}
  details:not([open]) + .panel{display:none}
}
@media screen and (max-width:820px){
  .counts{grid-template-columns:repeat(2,minmax(0,1fr))}
  .counts div{padding:16px}
  .counts div:nth-child(odd){border-left:none}
  .counts div:nth-child(n+3){border-top:1px solid var(--rule)}
  .counts dd{font-size:28px}
  .heading{padding:28px 0 16px}
  .section-head{margin-top:32px}
  article,.overview,.stamp dl{grid-template-columns:minmax(0,1fr)}
  .stamp dl{gap:4px}
  .stamp dd+dt{margin-top:8px}
  .stamp,.overview,article{padding:16px}
  .side{order:1}
  .mast .brand{font-size:22px}
}
@media screen and (prefers-color-scheme:dark){
  :root{color-scheme:dark;
    --paper:#171B1A;--sheet:#202523;--well:#262C2A;--rule:#373F3B;--edge:#57605B;
    --ink:#FAF9F6;--body:#E3E6E2;--muted:#CAD2CF;--caption:#B6C0BD;--accent:#A2DDC1;
    --holds:#84DCB3;--disproven:#FFAAA2;--gap:#F1C383}
}
@page{margin:16mm;@bottom-right{content:counter(page) " / " counter(pages);font:9pt monospace}}
@media print{
  body{max-width:none;padding:0;background:white;font-size:10pt}
  .skip,.mast a,.section-head a{display:none}
  .mast,.heading,.section-head,.line{display:block}
  .mast,.heading{padding:10pt 0}
  .heading,.counts,.overview,.stamp,article,dd,li,.command{break-inside:avoid}
  .section-head,.stack>details,dt,.overview{break-after:avoid}
  .panel{display:block}
  #proofs{break-before:page}
  .overview,article,.stamp dl{display:block;padding:6pt 0;background:white}
  .counts div{padding:8pt}
  .counts dd,.brand{font-size:16pt}
  h1{font-size:26pt}
  h2{font-size:18pt}
  .stamp{padding:12pt 0;margin-top:16pt}
  .section-head{margin-top:20pt}
  .note,.scope,.claim,.evidence{max-width:none}
  summary{list-style:none;padding:6pt 0}
  summary::-webkit-details-marker{display:none}
  .evidence summary,.side,.scope,.note,.roll,.evidence{font-size:9pt}
  .side,.digests{margin-top:6pt}
  .side dd+dt,.branch dt,.stamp dd+dt{margin-top:5pt}
  code,.side code,.digests code,.state,.label,dt,.checks strong{font-size:8pt}
  .branch{border:none;margin:0;padding:0}
  .checks li{display:block}
  .checks code{display:inline;margin-right:8pt}
  article h4{display:none}
  article summary{padding:0}
  article .citation,article .branch dt,article .branch dd,article .branch code{display:inline}
  article .citation{margin-left:8pt}
  article .branch dt{margin-right:6pt}
  article .branch dt::before,article .branch dd+dd::before{content:"\\A";white-space:pre}
  article .branch{line-height:1.25}
  article .branch code+code,article .branch span+code{margin-left:6pt}
  article .branch.digests{margin-top:0}
  .abstention .digests>:nth-child(-n+6){display:none}
  .abstention .branch dd:first-of-type+dt::before{content:"  "}
  .abstention .evidence p{display:inline;margin-right:6pt}
  .abstention .branch{margin-top:0}
  .abstention .branch dt:first-child::before,.abstention .digests dt::before{content:""}
}
"""


def escaped(value):
    # Keep control characters and bidi overrides visible in untrusted path names.
    plain = "".join(c if unicodedata.category(c) not in ("Cc", "Cf", "Cs")
                    else ascii(c)[1:-1] for c in str(value))
    return escape(plain)


def field(tag, name, value, cls=""):
    return f'<{tag} data-field="{name}" class="{cls}">{escaped(value)}</{tag}>'


def digest_fields(pairs):
    return "".join(f'<dt>{label}</dt><dd>{field("code", key, value)}</dd>'
                   for label, key, value in pairs)


def disclosure(panel_id, label, content, opened=False, accessible_name=None):
    # Native keyboard and screen-reader state. Keep the controlled region
    # adjacent, outside the browser's closed-details box, even when printing.
    flag = " open" if opened else ""
    name = f' aria-label="{escaped(accessible_name)}"' if accessible_name else ""
    return (f'<details{flag}><summary id="s-{panel_id}" aria-controls="{panel_id}"{name}>'
            f'{label}</summary></details><div class="panel" id="{panel_id}">{content}</div>')


def row(entry, opened):
    e = entry
    word = e["verdict"]
    verdict = field("span", "verdict", word, "state " + STATES[word])
    span = f'{e["path"]}:{e["line"]}'
    if e["end_line"] != e["line"]:
        span += f'–{e["end_line"]}'
    citation = field("code", "citation", span, "citation")
    if (word == "NOT ESTABLISHED") != bool(e["gap"]):
        raise ValueError("inconsistent stopping gap")
    if word == "HOLDS UNDER NAMED PREMISES" and not e["premises"]:
        raise ValueError("missing premise")
    lead = ""
    if e["gap"]:
        lead = f'<p><strong>Stopping gap</strong></p>{field("p", "gap", e["gap"])}'
    if e["checks"]:
        parts = []
        for key, value in sorted(e["checks"].items()):
            if not isinstance(value, bool):
                raise ValueError("non-Boolean observation")
            parts.append(f'<li>{field("code", "check", key)}'
                         f'{field("strong", "value", str(value).lower())}</li>')
        lead += '<ul class="checks">' + "".join(parts) + '</ul>'
    if "reader_mode" in e:
        detail = [e.get("input_kind", e["profile"]), e["reader_mode"]]
        if "native_word" in e:
            detail.append("native " + e["native_word"].replace("_", " "))
            detail.append("state " + e["facts"][0]["values"].get("state", "summary"))
        lead = '<p class="label">' + escaped(" · ".join(detail)) + '</p>' + lead
    basis = '<dl class="branch"><dt>Named premises</dt>'
    for p in e["premises"]:
        basis += (f'<dd>{field("span", "statement", p["statement"])}'
                  f'<code>Grade · {field("span", "grade", p["grade"])}</code>'
                  f'{field("code", "premise", p["id"])}</dd>')
    if not e["premises"]:
        basis += '<dd>No premise cited by this result.</dd>'
    basis += '<dt>Lean model references</dt>'
    for theorem in e["theorems"]:
        basis += f'<dd>{field("code", "theorem", theorem)}</dd>'
    if not e["theorems"]:
        basis += '<dd>No model theorem cited.</dd>'
    basis += '</dl><dl class="branch digests">' + digest_fields([
        ("Source · SHA-256", "source_sha256", e["source_sha256"]),
        ("Observation · SHA-256", "fact_sha256", e["fact_sha256"]),
        ("Kernel claim · SHA-256", "claim_sha256", e["claim_sha256"]),
        ("Bundle entry", "id", e["id"]),
    ]) + '</dl>'
    entry_id = e["id"]
    if not re.fullmatch("[0-9a-f]+", entry_id):
        raise ValueError("invalid entry ID")
    evidence = disclosure("proof-" + entry_id, '<h4><span class="key">Inspect evidence</span></h4>',
                          basis, opened, f'Inspect evidence for {e["stack"]} at {span}')
    cls = "abstention" if e["gap"] else "judgment"
    return (f'<article data-entry="{entry_id}" class="{cls}"><div>{verdict}{citation}</div>'
            f'<div class="evidence">{lead}{evidence}</div></article>')


def stack_section(index, slug, records):
    records.sort(key=lambda r: ORDER.index(r["verdict"]))
    first = records[0]
    common = ("claim", "scope", "lean_sha256", "lean_source", "rule_pack_sha256", "collector_sha256")
    if any(r[k] != first[k] for r in records for k in common):
        raise ValueError("inconsistent stack metadata")
    counts = Counter(r["verdict"] for r in records)
    summary = "".join(f'<span class="state {STATES[word]}"><b>{counts[word]}</b> {word}</span>'
                      for word in ORDER if counts[word])
    label = (f'<h3>{field("span", "stack", slug, "key")}'
             f'<span class="mix">{summary}</span></h3>')
    info = digest_fields([("Model", "lean_sha256", first["lean_sha256"]),
                          ("Rule pack", "rule_pack_sha256", first["rule_pack_sha256"]),
                          ("Collector", "collector_sha256", first["collector_sha256"])])
    hashes = disclosure("hashes-" + str(index), '<span class="key">SHA-256 digests</span>',
                        f"<dl>{info}</dl>", accessible_name="SHA-256 digests for " + slug)
    overview = (f'<div class="overview"><div class="side"><p class="label">Lean model</p>'
                f'{field("code", "lean_source", first["lean_source"])}{hashes}</div>'
                f'<div>{field("p", "claim", first["claim"], "claim")}'
                f'{field("p", "scope", first["scope"], "scope")}</div></div>')
    items = "".join(row(r, i == 0 and index == 0) for i, r in enumerate(records))
    tree = disclosure("stack-" + str(index), label, overview + items, index == 0)
    return f'<section class="stack">{tree}</section>'


def render(bundle: dict, bundle_sha256: str) -> str:
    """Format only the verified object returned by the kernel runner or verifier."""
    b = bundle
    entries = b["entries"]
    counts = Counter(e["verdict"] for e in entries)
    if ({key: counts[key] for key in STATES} != b["counts"] or set(counts) - set(STATES)
            or len({e["id"] for e in entries}) != len(entries)):
        raise ValueError("inconsistent result set")
    if not re.fullmatch("[0-9a-f]{64}", bundle_sha256):
        raise ValueError("invalid bundle digest")
    if not re.fullmatch("[A-Za-z0-9_.-]+", b["name"]):
        raise ValueError("invalid repository label")
    grouped = defaultdict(list)
    for e in entries:
        grouped[e["stack"]].append(e)
    stacks = sorted(grouped, key=lambda s: (min(ORDER.index(e["verdict"]) for e in grouped[s]), s))
    trees = "\n".join(stack_section(i, slug, grouped[slug]) for i, slug in enumerate(stacks))
    if not trees:
        trees = '<p>No observations matched the configured collectors. No result was established.</p>'
    breakdown = "".join(
        f'<div class="{cls}"><dt>{word}</dt><dd data-count="{cls}">{counts[word]}</dd></div>'
        for word, cls in STATES.items())
    style_hash = base64.b64encode(hashlib.sha256(CSS.encode()).digest()).decode()
    csp = (f"default-src 'none'; style-src 'sha256-{style_hash}'; script-src 'none'; "
           "connect-src 'none'; base-uri 'none'; form-action 'none'; object-src 'none'")
    stamps = digest_fields([
        ("Bundle SHA-256", "bundle_sha256", bundle_sha256),
        ("Kit SHA-256", "kit_sha256", b["kit_sha256"]),
        ("Kernel SHA-256", "kernel_sha256", b["kernel_sha256"]),
        ("Tree SHA-256", "tree_sha256", b["tree_sha256"]),
    ])
    name = escaped(b["name"])
    revision = escaped(b["revision"]) or "No revision supplied"
    command = f'python3.14 -IBS verify_opbundle.py ./{name}.opbundle.json --expected-sha256 {bundle_sha256}'
    def quantity(key, noun):
        n = len(b[key])
        return f"{n} {noun}" + ("" if n == 1 else "s")
    overview = ""
    if "excluded" in b:
        def tally(family, pqc):
            rows = [r for r in entries if r["stack"].startswith("pqc-") == pqc]
            c = Counter(r["verdict"] for r in rows)
            return (f'<p class="roll"><strong>{family}</strong> · {len(rows)} checks · '
                    f'{c["HOLDS UNDER NAMED PREMISES"]} conditional holds · '
                    f'{c["DISPROVEN"]} counterexamples · {c["NOT ESTABLISHED"]} unresolved</p>')
        overview = (tally("Enterprise policy", False) + tally("Post-quantum cryptography", True)
                    + '<p class="scope">Only native PQC evidence can support a conditional hold. '
                    'Structured PQC checks identify written counterexamples. Conformity with NIST '
                    'FIPS 203, 204 and 205 remains unestablished.</p>')
        if b["excluded"]:
            overview += (f'<p class="scope">{len(b["excluded"])} PQC inputs exceeded their size limits. '
                         'These received no verdict. The JSON report lists them under excluded.</p>')
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="{csp}">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{name} · Executive Proof Brief</title>
<style>{CSS}</style>
</head>
<body>
<a class="skip" href="#proofs">Skip to proof trees</a>
<header class="mast">
<p><span class="brand">OpenPremise</span>Assure</p>
<a href="#verify">Verify offline</a>
</header>
<main>
<div class="heading">
<div>
<h1>Executive Proof Brief</h1>
{field("p", "name", b["name"], "name")}
<code class="revision" data-field="revision">{revision}</code>
</div>
<p class="label">{len(entries)} {"result" if len(entries) == 1 else "results"}</p>
</div>
<dl class="counts">{breakdown}</dl>{overview}
<p class="roll">{quantity("sources", "selected file")} · {quantity("inventory", "file")} in inventory · {quantity("skipped", "skipped path")}</p>
<p class="scope">Each result covers one claim on the cited source. Other files and runtime behaviour remain outside that result.</p>
<section class="stamp" id="verify" tabindex="-1">
<h2>Offline verification</h2>
<p class="note">assure-kernel checked the recorded observations. To repeat the check, compare the bundle digest with a trusted copy and run the verifier beside the bundle and its checksum.</p>
<code class="command">{command}</code>
<dl class="digests">{stamps}</dl>
<p class="note">The digest identifies the bundle. Check the source independently to confirm the supplied repository and revision.</p>
</section>
<section id="proofs" tabindex="-1">
<div class="section-head"><h2>Proof trees</h2><p class="label">Lean {escaped(b["lean_version"])} models</p></div>
<p class="note">Each stack gives the claim and source lines. The model theorems describe rules over extracted facts. Source interpretation remains a separate assumption.</p>
{trees}
</section>
</main>
<footer>
<p class="note">Use each bundle entry ID to locate its full record. The HTML and JSON include the individual digests for unresolved claims.</p>
</footer>
</body>
</html>
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path)
    args = parser.parse_args()
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from verify_opbundle import verify
    try:
        bundle, digest = verify(args.bundle)
        sys.stdout.buffer.write(render(bundle, digest).encode())
    except Exception as exc:
        parser.exit(1, f"Brief refused. {exc}\n")


if __name__ == "__main__":
    main()
