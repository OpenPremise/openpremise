#!/usr/bin/env python3
"""Rank open Blueprint work from explicit corpus files. All output is local and deterministic.

Run with --feed findings.jsonl, --summary pareto_579.json, --verdict corpus-result.json
and/or --replay replay.json. A corpus result binds native Assure verdicts to a repository.
--paired accepts JSONL replay certificates. Each line names schema blueprint-proof-pair/v1,
the exact blueprint_sha256, repo, profile, obligation, floor, and changed_targets.
before and after each require input_sha256, app_commit, engine_commit, claim_sha256,
usable=true and a word. All other gates and input bytes must match in the two arms:
the operator records this as an identical controls_sha256 over those controls. Only
a single changed target and a matched stronger positive count as a measured marginal.
These are producer assertions; retain both original receipts for independent review.
--feed also accepts blueprint-blockers/v1 lines with blueprint_sha256, input_sha256,
claim_sha256, repo, profile, obligation, floor, word, target_word="holds", complete
and blocker_sets. Each inner list is conjunctive, the outer list gives alternatives.
Only a declared complete singleton contributes conditional, unmeasured reach.
"""
import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import stat
import sys

HEX = re.compile(r"[0-9a-f]{64}")
COMMIT = re.compile(r"[0-9a-f]{40}")
FLOORS = ("general", "strict")
PREMISED_HOLDS = ("holds_on_assumed_code", "holds_on_assumed_interpreter")
FILES = ("BLUEPRINT-PARETO-QUEUE.json", "BLUEPRINT-PARETO-QUEUE.md", "BLUEPRINT-WORK-UNITS.md")


def blocked(path):
    parts = str(path).replace(chr(92), "/").split("/")
    return ".." in parts or ".git" in parts or any(part in {".env", "id_rsa"} or
        part.endswith((".pem", ".key")) or part.startswith((".env.", "secrets.")) for part in parts)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def object_pairs(items):
    result = {}
    for k, v in items:
        if k in result:
            raise ValueError("duplicate JSON key")
        result[k] = v
    return result


def directory(path, create=False):
    if blocked(path) or ".." in path.parts:
        raise ValueError("excluded directory")
    path = path.absolute()
    fd = os.open(path.anchor, os.O_RDONLY | os.O_DIRECTORY)
    try:
        for part in path.parts[1:]:
            if create:
                try:
                    os.mkdir(part, dir_fd=fd)
                except FileExistsError:
                    pass
            nxt = os.open(part, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=fd)
            os.close(fd)
            fd = nxt
        return fd
    except BaseException:
        os.close(fd)
        raise


def read_file(path):
    path = Path(path)
    if blocked(path) or ".." in path.parts:
        raise ValueError("excluded input path")
    path = path.absolute()
    fd = directory(path.parent)
    try:
        raw = os.open(path.name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=fd)
        with os.fdopen(raw, "rb") as stream:
            if not stat.S_ISREG(os.fstat(raw).st_mode):
                raise ValueError("input must be a regular file")
            return stream.read()
    finally:
        os.close(fd)


def parse(data):
    return json.loads(data, object_pairs_hook=object_pairs)


def add(jobs, key, kind, title, pointer):
    if key not in jobs:
        jobs[key] = dict(id=key, kind=kind, title=title, sources=set(), profiles=set(), repos=set(),
                         general=set(), strict=set(), observed=set(), indirect=set(),
                         projected_general=set(), projected_strict=set(), historical=set())
    job = jobs[key]
    if pointer:
        job["sources"].add(pointer)
    return job


def index_jobs(bp):
    if bp.get("schema") != "premise-blueprint/v1":
        raise ValueError("expected premise-blueprint/v1")
    jobs = {}
    profiles = {p["profile"] for p in bp["profiles"]}
    for n, target in enumerate(bp["targets"]):
        if target["grade"] != "genesis":
            continue
        pid = target["id"]
        if not HEX.fullmatch(pid) or "premise:" + pid in jobs:
            raise ValueError("invalid or repeated genesis ID")
        point = f"blueprint#/targets/{n}"
        job = add(jobs, "premise:" + pid, "genesis", target["alias"], point)
        job["scope"] = target["scope"]
        used = {u.split(" · ", 1)[0] for u in target["used_by"]} & profiles
        job["profiles"].update(used)
        for i, limit in enumerate(target["not_established"]):
            key = "gap:footing:" + pid + ":" + digest(canonical(limit).encode())
            child = add(jobs, key, "footing_gap", limit["what"], f"{point}/not_established/{i}")
            child["profiles"].update(used)
            child["work"] = limit["work"]
            child["premise"] = job["id"]
    for n, profile in enumerate(bp["profiles"]):
        name = profile["profile"]
        for rule, variants in profile["rules"].items():
            for i, variant in enumerate(variants):
                if variant["theorem"] is not None:
                    continue
                obligation = variant["obligation"]
                key = f"rule:{name}:{obligation}:{rule}"
                ptr = rule.replace("~", "~0").replace("/", "~1")
                item = add(jobs, key, "rule", f"{name} {obligation} {rule}", f"blueprint#/profiles/{n}/rules/{ptr}/{i}")
                item["profiles"].add(name)
                item["obligation"] = obligation
                item["table"] = profile["table"]
                item.setdefault("lines", []).append(variant["line"])
    return jobs


def repository(value):
    if not isinstance(value, str) or not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", value):
        raise ValueError("expected a repository owner/name")
    return value.casefold()


def open_word(word):
    return word == "not_established" or word in PREMISED_HOLDS


def floor_blocked(word, floor):
    return word == "not_established" or (floor == "strict" and open_word(word))


def diagnostic(jobs, family, reason, profile, repo, pointer, floor=None):
    if not reason:
        reason = "cause unspecified"
    key = f"gap:{family}:" + digest(reason.encode())
    job = add(jobs, key, "reader_gap", reason, pointer)
    job["profiles"].add(profile)
    job["repos"].add(repo)
    job["observed"].add((repo, floor or "unspecified"))


def record_exposure(jobs, profile, obligation, repo):
    # An earlier reader meeting the same obligation is a demand signal only.
    for job in jobs.values():
        if job["kind"] == "rule" and profile in job["profiles"] and job.get("obligation") == obligation:
            job["historical"].add(repo)


def field_hash(value):
    return isinstance(value, str) and HEX.fullmatch(value) is not None


def conditional(row, jobs, bp_sha, pointer):
    """Record declared complete alternative blocker sets separately from measured gains."""
    if row["blueprint_sha256"] != bp_sha or not field_hash(row.get("claim_sha256")) or not field_hash(row.get("input_sha256")):
        raise ValueError("unbound blocker observation")
    repo, floor = repository(row["repo"]), row["floor"]
    if floor not in FLOORS or not open_word(row["word"]) or row["target_word"] != "holds":
        raise ValueError("invalid blocker observation")
    groups = row["blocker_sets"]
    if (not isinstance(groups, list) or not groups or any(not isinstance(g, list) or not g for g in groups)
            or type(row["complete"]) is not bool):
        raise ValueError("invalid blocker sets")
    for group in groups:
        if any(not isinstance(k, str) or k not in jobs for k in group) or len(group) != len(set(group)):
            raise ValueError("unknown or repeated blocker")
        for key in group:
            j = jobs[key]
            validate_subject(j, row)
            j["repos"].add(repo)
            j["observed"].add((repo, floor))
            j["sources"].add(pointer)
            if row["complete"] and len(group) == 1 and floor_blocked(row["word"], floor):
                j["projected_" + floor].add(repo)


def validate_subject(job, row):
    if not isinstance(row.get("profile"), str) or not row["profile"] or not isinstance(row.get("obligation"), str) or not row["obligation"]:
        raise ValueError("missing claim subject")
    if job["profiles"] and row["profile"] not in job["profiles"]:
        raise ValueError("target and comparison profile differ")
    if job.get("obligation", row["obligation"]) != row["obligation"]:
        raise ValueError("target and comparison obligation differ")


def raw_feed(rows, jobs, audits, source, bp_sha):
    counts = Counter()
    for i, row in rows:
        counts["rows"] += 1
        if blocked(row.get("evidence", "")):
            counts["excluded_evidence_rows"] += 1
            continue
        if row.get("schema") == "blueprint-blockers/v1":
            conditional(row, jobs, bp_sha, f"{source}:L{i}")
            counts["explicit_blocker_rows"] += 1
            continue
        repo = repository(row["repo"])
        if not open_word(row.get("reading")):
            continue
        counts["open_rows"] += 1
        annotation = audits.get((source, i), {})
        if annotation and any(row[k] != annotation[k] for k in ("repo", "commit", "reading", "item", "reason", "evidence")):
            raise ValueError("audited occurrence does not match its pinned feed")
        profile = annotation.get("envelope_stack") or row["stack"]
        record_exposure(jobs, profile, row["item"].rsplit(":", 1)[-1], repo)
        tags = annotation.get("reported_shape_tags") or []
        reasons = tags or [annotation.get("mechanism") or row.get("reason") or "unspecified"]
        for reason in reasons:
            diagnostic(jobs, "assure", reason, profile, repo, f"{source}:L{i}", row.get("floor"))
    return dict(counts)


def panel(summary, jobs, source):
    corpus = summary["corpus"]
    audits = {(corpus["sha256"], row["line"]): row for row in corpus["rows"]}
    roster = {}
    stats = Counter()
    for i, app in enumerate(summary["held"]["apps"]):
        repo = repository(app["repo"])
        if app["alias"] in roster:
            raise ValueError("duplicate panel alias")
        roster[app["alias"]] = repo
        floor_observations = [(name, row) for name, row in app["observations"].items()
                             if isinstance(row, dict) and "general_main_to_head" in row
                             and all("head_" + floor in row for floor in FLOORS)]
        if len(floor_observations) != 1:
            raise ValueError("panel app requires one paired head-floor observation")
        observation, case = floor_observations[0]
        pointer_key = observation.replace("~", "~0").replace("/", "~1")
        for floor in FLOORS:
            stats["floor_slots"] += 1
            words = case["head_" + floor]
            point = f"{source}#/held/apps/{i}/observations/{pointer_key}/head_{floor}"
            if "NO DOCUMENT" in words:
                stats["no_document"] += 1
                diagnostic(jobs, "panel", "missing claim document", app["stack"], repo, point, floor)
                continue
            match = re.fullmatch(r"exit 0 \| plain (\d+) assumed (\d+) not_established (\d+) \| (.+)", words)
            if not match:
                raise ValueError("unrecognized historical panel summary")
            stats["not_established_rows"] += int(match[3])
            if int(match[3]) or int(match[2]):
                for shape in match[4].split(", "):
                    reason, number = shape.rsplit(" ", 1)
                    if int(number) > 0:
                        diagnostic(jobs, "panel", reason, app["stack"], repo, point, floor)
    return audits, roster, dict(stats)


def replay(doc, jobs, roster, source):
    counts = Counter()
    for i, row in enumerate(doc["rows"]):
        counts["rows"] += 1
        if blocked(row.get("artifacts", "")):
            counts["excluded_evidence_rows"] += 1
            continue
        if row["floor"] not in FLOORS:
            raise ValueError("unknown replay floor")
        repo = repository(row["repo"]) if "repo" in row else roster.get(row["app"])
        if not repo:
            raise ValueError("replay alias needs an explicit matching panel roster")
        if row["status"] != "claim":
            counts["unreturned_rows"] += 1
            continue
        if not open_word(row["word"]):
            continue
        profile = "python/" + row["stack"]
        record_exposure(jobs, profile, row["obligation"], repo)
        reasons = [k for k, count in (row.get("gaps") or {}).items() if type(count) is int and count > 0]
        if row.get("reason"):
            reasons.append(row["reason"])
        for cause in reasons or [row["word"]]:
            diagnostic(jobs, "replay", cause, profile, repo, f"{source}#/rows/{i}", row["floor"])
        counts["open_rows"] += 1
    return dict(counts)


def assure_verdict(doc, jobs, source):
    """Summarize native envelopes without treating displayed words as machine observations."""
    if doc.get("schema") != "symbolia.experiment.corpus-scale-result/v1" or not COMMIT.fullmatch(doc.get("commit", "")):
        raise ValueError("expected a revision-bound Assure corpus result")
    repo = repository(doc["repo"])
    stats = Counter()
    for name, leg in sorted(doc["legs"].items()):
        envelope = leg.get("envelope")
        if envelope is None:
            stats["missing_envelopes"] += 1
            continue
        if envelope["schema"] != "assure.serve.verdict/v1":
            raise ValueError("unrecognized Assure verdict")
        read, refused = envelope["machines"]["read"], envelope["machines"]["refused"]
        if not isinstance(read, list) or not isinstance(refused, list):
            raise ValueError("unrecognized machine accounting")
        def machine_ids(rows):
            ids = {r["machine"] if isinstance(r, dict) else r for r in rows}
            if any(not isinstance(r, str) or not r for r in ids):
                raise ValueError("invalid machine ID")
            return ids
        seen, stopped = machine_ids(read), machine_ids(refused)
        if seen & stopped:
            raise ValueError("conflicting machine accounting")
        stats["envelopes"] += 1
        profile, floor = envelope["stack"], envelope.get("floor")
        if floor is not None and floor not in FLOORS:
            raise ValueError("unknown verdict floor")
        ptr = name.replace("~", "~0").replace("/", "~1")
        for i, row in enumerate(envelope["rows"]):
            stats["display_rows"] += 1
            machine, status = row.get("machine"), row["status"]
            if machine not in seen:
                cause = "machine refused" if machine in stopped else "machine reading unavailable"
                stats["rows_without_machine_read"] += 1
            elif status in ("missing_method", "not_evaluated", "representation") or open_word(status):
                cause = status
                stats["observed_unresolved_rows"] += 1
            else:
                stats["other_machine_rows"] += 1
                continue
            point = f"{source}#/legs/{ptr}/envelope/rows/{i}"
            diagnostic(jobs, "verdict", cause, profile, repo, point, floor)
            record_exposure(jobs, profile, row["id"], repo)
    return dict(stats)


def verified_pair(row, bp_sha, jobs):
    if row.get("schema") != "blueprint-proof-pair/v1" or row.get("blueprint_sha256") != bp_sha:
        raise ValueError("unbound proof comparison")
    repo = repository(row["repo"])
    floor = row["floor"]
    if floor not in FLOORS or not isinstance(row["profile"], str) or not isinstance(row["obligation"], str):
        raise ValueError("invalid comparison subject")
    changed = row["changed_targets"]
    if not isinstance(changed, list) or not changed or len(set(changed)) != len(changed) or any(k not in jobs for k in changed):
        raise ValueError("unknown, repeated or missing changed target")
    for key in changed:
        validate_subject(jobs[key], row)
    before, after = row["before"], row["after"]
    for arm in (before, after):
        if not all(HEX.fullmatch(arm.get(k, "")) for k in ("controls_sha256", "input_sha256", "claim_sha256")):
            raise ValueError("missing replay digest")
        if not all(COMMIT.fullmatch(arm.get(k, "")) for k in ("app_commit", "engine_commit")):
            raise ValueError("missing replay revision")
        if not isinstance(arm.get("word"), str):
            raise ValueError("missing decision word")
    if any(before[k] != after[k] for k in ("controls_sha256", "input_sha256", "app_commit")):
        raise ValueError("mismatched comparison inputs")
    if before["engine_commit"] == after["engine_commit"] or (before["word"] != after["word"] and before["claim_sha256"] == after["claim_sha256"]):
        raise ValueError("comparison does not distinguish interventions or outputs")
    eligible = (before.get("usable") is True and after.get("usable") is True
                and floor_blocked(before["word"], floor) and before["word"] != after["word"]
                and (after["word"] == "holds" or (floor == "general" and before["word"] == "not_established"
                    and after["word"] in PREMISED_HOLDS and isinstance(after.get("premise_ids"), list) and after["premise_ids"]
                    and all(isinstance(v, str) and HEX.fullmatch(v) for v in after["premise_ids"]))))
    return repo, floor, changed, bool(eligible)


def rank(jobs):
    def score(j):
        return (len(j["general"] | j["projected_general"]), len(j["strict"] | j["projected_strict"]), len(j["profiles"]))
    vectors = {score(j) for j in jobs.values()}
    levels = {}
    while vectors:
        front = {v for v in vectors if not any(v != u and all(a >= b for a, b in zip(u, v)) for u in vectors)}
        level = 1 + max(levels.values(), default=0)
        levels.update(dict.fromkeys(front, level))
        vectors -= front
    records = []
    for j in jobs.values():
        rec = {k: v for k, v in j.items() if k not in ("general", "strict", "profiles", "sources", "repos", "observed", "indirect", "projected_general", "projected_strict", "historical")}
        vector = score(j)
        rec.update(pareto_front=levels[vector], priority_vector=list(vector), marginal_general_repos=len(j["general"]),
                   marginal_strict_repos=len(j["strict"]), conditional_general_repos=sorted(j["projected_general"]),
                   conditional_strict_repos=sorted(j["projected_strict"]), historical_obligation_repos=sorted(j["historical"]),
                   profile_fanout=vector[2], profiles=sorted(j["profiles"]), evidence=sorted(j["sources"]),
                   general_repos=sorted(j["general"]), strict_repos=sorted(j["strict"]), demand_repos=sorted(j["repos"]),
                   joint_intervention_repos=sorted(j["indirect"]),
                   demand_by_floor={f: sorted(r for r, floor in j["observed"] if floor == f)
                                    for f in (*FLOORS, "unspecified") if any(floor == f for _, floor in j["observed"])})
        if "lines" in rec:
            rec["lines"] = sorted(set(rec["lines"]))
        records.append(rec)
    return sorted(records, key=lambda r: (r["pareto_front"], -r["priority_vector"][1], -r["priority_vector"][0],
                                          -len(r["demand_repos"]), -len(r["historical_obligation_repos"]), -r["profile_fanout"], r["id"]))


def build(blueprint, feeds=(), summaries=(), replays=(), comparisons=(), verdicts=()):
    data = read_file(blueprint)
    bp = parse(data)
    bp_sha = digest(data)
    jobs = index_jobs(bp)
    receipts, audits, roster, seen = [], {}, {}, set()

    def sources(paths, kind):
        records = {}
        for path in paths:
            raw = read_file(path)
            sha = digest(raw)
            if (kind, sha) not in seen:
                records[sha] = raw
                seen.add((kind, sha))
        for sha, raw in sorted(records.items()):
            receipt = {"role": kind, "sha256": sha}
            receipts.append(receipt)
            yield sha, raw, receipt

    for sha, data, receipt in sources(summaries, "public-panel-audit"):
        a, b, counts = panel(parse(data), jobs, sha)
        if any(k in roster and roster[k] != v for k, v in b.items()) or any(k in audits and v != audits[k] for k, v in a.items()):
            raise ValueError("conflicting panel or audit input")
        audits.update(a)
        roster.update(b)
        receipt.update(counts)
    for sha, data, receipt in sources(feeds, "assure-jsonl"):
        receipt.update(raw_feed(((i, parse(l)) for i, l in enumerate(data.splitlines(), 1) if l.strip()), jobs, audits, sha, bp_sha))
    for sha, data, receipt in sources(replays, "real19-replay"):
        receipt.update(replay(parse(data), jobs, roster, sha))
    for sha, data, receipt in sources(verdicts, "assure-verdicts"):
        receipt.update(assure_verdict(parse(data), jobs, sha))
    for sha, data, receipt in sources(comparisons, "paired-proof-replay"):
        receipts_count = 0
        for i, line in enumerate(data.splitlines(), 1):
            if not line.strip():
                continue
            row = parse(line)
            if blocked(row.get("evidence", "")):
                continue
            repo, floor, changed, eligible = verified_pair(row, bp_sha, jobs)
            for key in changed:
                j = jobs[key]
                j["repos"].add(repo)
                j["observed"].add((repo, floor))
                j["sources"].add(f"{sha}:L{i}")
                if eligible and len(changed) == 1:
                    j[floor].add(repo)
                elif eligible:
                    j["indirect"].add(repo)
            receipts_count += 1
        receipt["rows"] = receipts_count
    return {"schema": "blueprint-proof-queue/v1", "blueprint_sha256": bp_sha, "ledger_rows": bp["ledger_rows"],
            "inputs": receipts, "jobs": rank(jobs)}


def brief(j, audience):
    key = j["id"]
    source = next((s for s in j["evidence"] if s.startswith("blueprint#")), None)
    title = j["title"] if audience == "internal" or source else "Request a public evidence target for this reader gap"
    lines = [f"### {title}", "", f"Work ID `{key}`", ""]
    if audience == "internal":
        lines += [f"Profiles: {', '.join(j['profiles']) or 'no linked profile'}.",
                  f"Inspect {', '.join(j['evidence'][:3])}.",
                  "Retain the source and input digests, reproduce the baseline on both floors, and change one binding or reader at a time.",
                  "Run `python3 -I -B tools/premise_blueprint.py --check` and `python3 -I -B ci/tools/premise_footings.py check --repo .` against the candidate checkout."]
    else:
        lines += [f"Public Blueprint pointer: {source or 'public enrollment needed before external work'}.",
                  "The protected public entry accepts ROW.json, RECORD.json, CITES.json and READ.txt under "
                  "`contributed/<id>/`, plus SECOND.txt only where its contract permits. "
                  "Existing ledger IDs and new theorem families require a registered model or protected review. "
                  "Inspect the public submissions interface with `python3 -I -B ci/tools/contributed_admit.py --help`. Confirm eligibility before preparing these four files. Keep private repository names and replay data internal."]
    if j["kind"] == "genesis":
        lines += ["Reconstruct the exact scoped statement at the recorded release. Separate source behavior and input provenance from the finite model. Preserve each outstanding review limit."]
    elif j["kind"] == "rule":
        lines += [f"Bind the decision predicate for every listed release variant in `{j['table']}` at rows {', '.join(map(str,j['lines']))} (Blueprint row ordinals). "
                  "Derive its word from the registered rule and preserve the unmet-input and contradiction branches."]
    else:
        lines += ["Collect an observable input that resolves this specific stop; reproduce the stop on a minimal negative twin. "
                  "A reader or evidence gap may require implementation work before a proof is applicable."]
    lines += ["Replay a positive and a minimally changed negative witness. Record the named remaining blockers, the actual floor and before/after claim digests."]
    return "\n".join(lines)


def markdown(report):
    jobs = report["jobs"]
    jobs_by_kind = Counter(j["kind"] for j in jobs)
    rows = ["# Blueprint proof priority", "", f"The Blueprint inventories {report['ledger_rows']} ledger records. "
            f"This queue contains {jobs_by_kind['genesis']} open genesis records, {jobs_by_kind['rule']} unbound rule/obligation pairs, "
            f"{jobs_by_kind['footing_gap']} outstanding footing items and {jobs_by_kind['reader_gap']} observed diagnostic categories.", "",
            "The score is the non-dominated front of three counts: marginal general repositories, marginal strict repositories and linked profiles. "
            "A declared complete alternative containing just one blocker contributes conditional reach. A matched single-intervention replay contributes measured reach. "
            "Each axis uses the union of those repository sets. Within a front, strict reach, general reach, direct demand, historical obligation exposure, fanout and stable ID break ties. "
            "A repository counts once per item and floor when a previously blocked claim becomes served. A premised general result already serves that claim. Only an exact single-intervention paired replay contributes a measured gain. "
            "Zero means no qualifying pair supplied. Historical observations and shared bindings guide investigation.", "",
            "| Front | Work | General | Strict | Profiles | Demand repos |",
            "|---:|---|---:|---:|---:|---:|"]
    for j in jobs[:25]:
        title = " ".join(j["title"].split()).replace("|", "\\|")
        rows.append(f"| {j['pareto_front']} | {title} | {j['priority_vector'][0]} | {j['priority_vector'][1]} | {j['profile_fanout']} | {len(j['demand_repos'])} |")
    rows += ["", "The JSON contains every job, its score components, exact input digests, and evidence pointers. "
             "Diagnostic reach counts repositories in the original reader, independently of proof gain.", "",
             "## Largest observed stops", ""]
    for j in sorted((j for j in jobs if j["demand_repos"]), key=lambda j: (-len(j["demand_repos"]), j["id"]))[:10]:
        rows.append(f"- {j['title']} — {len(j['demand_repos'])} repositories.")
    rows += ["", "## Unbound rules with historical demand", "",
             "These repository counts share the profile and obligation label across reader versions. They establish neither causality nor a positive result.", ""]
    for j in sorted((j for j in jobs if j["historical_obligation_repos"]),
                    key=lambda j: (-len(j["historical_obligation_repos"]), j["id"]))[:12]:
        rows.append(f"- `{j['id']}` — {len(j['historical_obligation_repos'])} repositories.")
    return "\n".join(rows) + "\n"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    bpdir = Path(__file__).absolute().parents[1] / "premises/blueprint"
    ap.add_argument("--blueprint", type=Path, help="premise-blueprint/v1 inventory in INDEX.json or PREMISE-BLUEPRINT.json")
    for name in ("feed", "summary", "replay", "paired", "verdict"):
        ap.add_argument("--" + name, type=Path, action="append", default=[])
    ap.add_argument("--out", type=Path)
    ap.add_argument("--brief", help="render one work ID from the same input selection")
    ap.add_argument("--audience", choices=("internal", "external"), default="internal")
    args = ap.parse_args(argv)
    path = args.blueprint or (bpdir / "INDEX.json")
    if args.blueprint is None and not os.path.lexists(path):
        path = bpdir / "PREMISE-BLUEPRINT.json"
    result = build(path, args.feed, args.summary, args.replay, args.paired, args.verdict)
    if args.brief:
        match = [j for j in result["jobs"] if j["id"] == args.brief]
        if not match:
            raise ValueError("unknown work ID")
        print(brief(match[0], args.audience))
    elif args.out:
        if blocked(args.out) or ".." in args.out.parts:
            raise ValueError("excluded output path")
        text = json.dumps(result, indent=2, sort_keys=True, ensure_ascii=False) + "\n"
        jobs = result["jobs"]
        units = ["# Proof work units", "", "Render any work ID with the same inputs and `--brief ID --audience internal` or `--audience external`."]
        for kind in ("rule", "genesis", "footing_gap", "reader_gap"):
            for j in [r for r in jobs if r["kind"] == kind][:2]:
                for who in ("internal", "external"):
                    units.extend(["", f"## {who.title()}", "", brief(j, who)])
        out = directory(args.out, create=True)
        try:
            for name, value in zip(FILES, (text, markdown(result), "\n".join(units) + "\n")):
                temp = "." + name + "." + secrets.token_hex(8)
                try:
                    fd = os.open(temp, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644, dir_fd=out)
                    with os.fdopen(fd, "w", encoding="utf-8") as stream:
                        stream.write(value)
                    os.replace(temp, name, src_dir_fd=out, dst_dir_fd=out)
                finally:
                    try:
                        os.unlink(temp, dir_fd=out)
                    except FileNotFoundError:
                        pass
        finally:
            os.close(out)
    else:
        ap.error("supply --out or --brief")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError) as error:
        sys.exit(str(error))
