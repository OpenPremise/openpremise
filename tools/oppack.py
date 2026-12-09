"""Check source packs and link a reproducible, native-format repository overlay."""
import argparse
from contextlib import contextmanager
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import resource
import shutil
import signal
import subprocess
import sys
import tempfile
import time

LIMIT = 4 * 1024 * 1024
NAME = re.compile(r"[a-z][a-z0-9]*(?:-[a-z0-9]+)*")
WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}", re.ASCII)
SHA = re.compile(r"[a-f0-9]{64}")
TERM = re.compile(r"profiles/[A-Za-z][A-Za-z0-9]*Rules\.lean")
BUILT = "kernel/src/trunk/BUILT-MAKERS.json"
TERMS = "kernel/profiles/TERMS.json"
MODULES = "profiles/OppackModules.lean"
# The words file each group's term of a pack's profile is printed over (tools/profile_rules_lean.py, OWNED WORDS): a
# pack's group its own words, a profile's other groups the profile's committed words file, carried beside the list.
OWNED = "profiles/RULE-TERMS-WORDS.json"
OWNED_SCHEMA = "rule-terms-words/v1"
OWNED_BASE = "profiles/RULE-TERMS-WORDS/"
SEAL = "OPPACK-LINK.json"
GROUP_FILES = ("RULES.json", "KINDS.maker.json", "KINDS.answers.json")
# The profile-wide claims policy: one value serves every line of a profile, so a pack may restate it, never set it.
POLICY_KEYS = ("authority_words", "reading_tool_premise_ids", "answer_words_carried", "answer_items")
# The kernel's own list of the profiles its check makes facts for; read from this tool's tree, never the judged one.
KERNEL_WORDS = "kernel/lists/PROFILE-WORDS.json"
# Closed list of profiles whose facts the kernel builds; checked equal to KERNEL_WORDS when present,
# and used directly when CI extracts pack_tools alone into a trimmed gate directory.
BUILT_PROFILE_WORDS = (
    "pg-declared",
    "python/fastapi",
    "python/django",
    "python/flask",
    "python/stdlib-http",
    "http-observed",
    "pg-observed",
    "mysql-declared",
    "javascript/express",
    "javascript/nextjs",
)
RULE_WORD = re.compile(r"[a-z0-9][a-z0-9-]{0,63}")
# The files the native lay runs or reads beside a profile, taken from this tool's tree and the judged ledger.
LAY_TOOLS = ("tools/cut_makers_table.py", "ci/tools/premise_footings.py", "ci/tools/tree_check.py")
LAY_LEDGER = ("premises/PREMISES.json", "premises/SHARED-LIMITS.json", "premises/FLOOR.json")
# The kernel's lines that take no snapshot and declaration pair (kernel/src/facts_lines.rs): their flags stand alone.
LOOP_LINES = ("http-observed", "pg-observed", "mysql-declared")
PROFILES_SCHEMA = "assure-core.oppack.profiles/v1"


class Refusal(ValueError):
    pass


class VocabularyDrift(Refusal):
    """A rule whose word operand is not the profile's served vocabulary, with the served words it does not read."""

    def __init__(self, why, rule, missing):
        super().__init__(why)
        self.rule, self.missing = rule, missing


def require(ok, why):
    if not ok:
        raise Refusal(why)


def native_tool(name, *args):
    script = Path(__file__).resolve().with_name(name + ".py")
    result = subprocess.run([sys.executable, "-I", "-B", str(script), *map(str, args)], capture_output=True)
    require(result.returncode == 0, name + ": " + result.stderr.decode(errors="replace").strip())
    return result.stdout


def sha(data):
    return hashlib.sha256(data).hexdigest()


def native(doc):
    return (json.dumps(doc, indent=1, allow_nan=False) + "\n").encode("ascii")


def literal_equal(a, b):
    return json.dumps(a, sort_keys=True, allow_nan=False) == json.dumps(b, sort_keys=True, allow_nan=False)


def decode(raw):
    def unique(pairs):
        result = {}
        for key, val in pairs:
            require(key not in result, "duplicate JSON field " + key)
            result[key] = val
        return result

    def bad(number):
        raise Refusal("non-finite JSON number " + number)

    return json.loads(raw.decode("utf-8"), object_pairs_hook=unique, parse_constant=bad)


def fields(obj, names):
    require(type(obj) is dict and set(obj) == set(names.split()), "missing or extra field, expected " + names)


def safe_rel(name):
    require(
        isinstance(name, str)
        and bool(name)
        and not any(p in ("", ".", "..", ".git") for p in name.split("/"))
        and "\\" not in name
        and "\x00" not in name,
        "invalid relative path",
    )
    return name


def at(root, rel):
    path = root
    for part in safe_rel(rel).split("/"):
        path = path / part
        require(not path.is_symlink(), "symbolic link at " + rel)
    return path


def read(root, rel, limit=LIMIT):
    path = at(root, rel)
    require(path.is_file(), "missing regular file " + rel)
    with path.open("rb") as f:
        data = f.read(limit + 1)
    require(len(data) <= limit, "oversized " + rel)
    return data


def put(root, rel, data):
    path = at(root, rel)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def sorted_unique(values, label):
    require(
        type(values) is list and all(type(v) is str for v in values) and values == sorted(set(values)),
        label + " must have unique entries in kind-ID order",
    )


def index(rows, key, label):
    require(type(rows) is list, label + " must be an array")
    out = {}
    for row in rows:
        require(
            type(row) is dict and type(row.get(key)) is str and row[key] not in out,
            label + " missing or duplicate " + key,
        )
        out[row[key]] = row
    return out


def optional_fields(obj, required, optional):
    require(
        type(obj) is dict and set(required.split()) <= set(obj) <= set((required + " " + optional).split()),
        "missing or unknown native members",
    )


def sentence(value):
    return (
        isinstance(value, str) and 0 < len(value) <= 1024 and value.strip() and all(32 <= ord(c) <= 126 for c in value)
    )


def claim_shape(header, row):
    optional_fields(
        header,
        "schema profile_id stack release under word_readings no_case stated",
        "reading_tool_premise_ids authority_words answer_words_carried answer_items",
    )
    optional_fields(
        row,
        "obligation_id answer_rule answer_kind premise_ids disproven_premise_ids "
        "disproven_rests_on_nothing release theorem unproved work",
        "limits authority",
    )
    require(sentence(row["work"]) and sentence(header["stack"]), "invalid claim description")
    readings = header["word_readings"]
    require(
        type(readings) is dict
        and all(word(w) and v in ("holds", "disproven", "not_established") for w, v in readings.items()),
        "invalid claim word readings",
    )
    for name in ("unproved", "limits"):
        if name in row:
            require(type(row[name]) is list and (name != "limits" or row[name]), "invalid claim limits or open items")
            for item in row[name]:
                fields(item, "what work")
                require(all(sentence(x) for x in item.values()), "invalid open claim item")
    require(row["theorem"] or row["unproved"], "claim has no theorem and no open footing")
    if row["theorem"] is not None:
        fields(row["theorem"], "file name statement_sha256")
        safe_rel(row["theorem"]["file"])
        require(
            sentence(row["theorem"]["name"]) and SHA.fullmatch(row["theorem"]["statement_sha256"]),
            "invalid theorem reference",
        )
    for key in ("premise_ids", "disproven_premise_ids"):
        require(type(row[key]) is list, "premise_ids must be an array")
    reason = row["disproven_rests_on_nothing"]
    require(
        reason is None if row["disproven_premise_ids"] else sentence(reason), "missing or conflicting negative footing"
    )
    if row.get("authority") is not None:
        fields(row["authority"], "source")
        require(row["authority"]["source"] in ("vendor", "assure"), "invalid claim authority")


def merge_header(target, fragment, owner, *, legacy=False):
    for k, v in fragment.items():
        if k in POLICY_KEYS:
            # One pack folder must never move a word every sibling's claim reads (authority, carried answers, items).
            require(
                k in target and literal_equal(target[k], v),
                "pack " + owner + " sets the profile-wide claims policy " + k
                + ": a pack may restate the profile's value exactly or leave it out, never add or change it",
            )
        elif k not in target:
            target[k] = decode(native(v))
        elif k == "word_readings":
            for name, reading in v.items():
                require(target[k].get(name, reading) == reading, "conflicting claim word reading")
                target[k][name] = reading
        elif legacy and k == "under" and isinstance(target[k], list) and isinstance(v, list):
            for fu in v:
                require(isinstance(fu, dict), "conflicting profile claims policy: under")
                fu_rest = {ek: ev for ek, ev in fu.items() if ek != "premises"}
                fu_prems = fu.get("premises", [])
                matched = False
                for tu in target[k]:
                    if not isinstance(tu, dict):
                        continue
                    tu_rest = {ek: ev for ek, ev in tu.items() if ek != "premises"}
                    tu_prems = tu.get("premises", [])
                    if (
                        literal_equal(fu_rest, tu_rest)
                        and isinstance(fu_prems, list)
                        and isinstance(tu_prems, list)
                        and all(p in tu_prems for p in fu_prems)
                    ):
                        matched = True
                        break
                require(matched, "conflicting profile claims policy: under")
        else:
            require(literal_equal(target[k], v), "conflicting profile claims policy: " + k)


def word(value):
    return isinstance(value, str) and bool(WORD.fullmatch(value))


def vocabulary(doc):
    if isinstance(doc, list):
        for item in doc:
            vocabulary(item)
    elif isinstance(doc, dict):
        for k, v in doc.items():
            if k in ("words", "literals") and v is not None:
                require(type(v) is list and all(word(x) for x in v), "invalid closed vocabulary word")
            else:
                vocabulary(v)


def plain_name(value):
    return isinstance(value, str) and len(value) <= 64 and NAME.fullmatch(value)


_RULE_WORDS = {}


def rule_word(repo, profile, stack):
    """The one spelling a profile's rule rows give their `profile` column, in the evaluator's form (one word of a-z,
    0-9 and the hyphen, at most 64). Where the profile's committed groups already spell it, that spelling stands
    (python/stdlib-http's rows read stdlib-http); a profile with no committed rows reads its stack word."""
    key = (str(repo), profile)
    if key not in _RULE_WORDS:
        spelled = set()
        folder = at(repo, "kernel/profiles/" + profile)
        if folder.is_dir():
            for group in sorted(folder.iterdir()):
                rel = "kernel/profiles/" + profile + "/" + group.name + "/RULES.json"
                if plain_name(group.name) and at(repo, rel).is_file():
                    rows = decode(read(repo, rel, 32 * LIMIT))
                    require(type(rows) is list and all(type(r) is dict for r in rows), "invalid native rules " + rel)
                    spelled.update(r.get("profile") for r in rows)
        require(len(spelled) <= 1, "the committed rules of " + profile + " spell their profile column two ways")
        word = spelled.pop() if spelled else stack
        require(isinstance(word, str) and RULE_WORD.fullmatch(word), "the rule word of " + profile + " is not of the "
                "evaluator's form ^[a-z0-9][a-z0-9-]{0,63}$")
        _RULE_WORDS[key] = word
    return _RULE_WORDS[key]


_KERNEL_WORDS = []


def kernel_profile_words():
    """The profiles whose facts the kernel's own check makes, from this tool's tree (the gate's copy)."""
    if not _KERNEL_WORDS:
        own = Path(__file__).resolve().parents[1]
        path = own / KERNEL_WORDS
        if path.exists() or path.is_symlink():
            doc = decode(read(own, KERNEL_WORDS))
            fields(doc, "schema words")
            require(doc["schema"] == "assure-core.facts.profile-words/v1", "wrong kernel profile words schema")
            words = frozenset(w["word"] for w in doc["words"] if type(w) is dict and w.get("state") == "built")
            require(words == frozenset(BUILT_PROFILE_WORDS), "BUILT_PROFILE_WORDS differs from " + KERNEL_WORDS)
            _KERNEL_WORDS.append(words)
        else:
            _KERNEL_WORDS.append(frozenset(BUILT_PROFILE_WORDS))
    return _KERNEL_WORDS[0]


def owner_check(repo, base, selected):
    def git(*args):
        return subprocess.check_output(["git", "-C", str(repo), *args])

    require(re.fullmatch(r"[0-9a-fA-F]{7,64}", base), "--base requires a commit object ID")
    rev = git("rev-parse", "--verify", base + "^{commit}").decode().strip()
    # Compare both working and staged changes: a staged edit can be masked by its inverse in the worktree.
    changes = set()
    for args in [
        ("diff", "--name-only", "--no-renames", "-z", rev, "HEAD", "--"),
        ("diff", "--name-only", "--no-renames", "-z", "--cached", "HEAD", "--"),
        ("diff", "--name-only", "--no-renames", "-z", "--"),
        ("ls-files", "--others", "--exclude-standard", "-z"),
    ]:
        changes.update(os.fsdecode(p) for p in git(*args).split(b"\0") if p)
    owners = set()
    for change in changes:
        parts = safe_rel(change).split("/")
        require(
            len(parts) >= 4
            and parts[0] == "packs"
            and plain_name(parts[1])
            and parts[2].endswith(".oppack")
            and plain_name(parts[2][:-7]),
            "shared or foreign edit: " + change,
        )
        owners.add(parts[1] + "/" + parts[2][:-7])
    require(len(owners) <= 1 and (not selected or owners <= {selected}), "contribution edits another pack")


def case_rows(root, manifest, collected=False):
    owner = "oppack/" + manifest["stack"] + "/" + manifest["pack_id"] + "/"
    check = manifest["obligation"]
    views = decode(read(Path(__file__).resolve().parents[1], "ci/spec/TOOLS.json"))
    kernel_flags = views["tools"]["kernel_oppack"]["kernel_flags"]
    rows = []
    for label, grade in (("positive", "holds"), ("negative", "disproven")):
        row = decode(read(root, "cases/" + label + ".json"))
        fields(row, "id plant tool fixture args expect formal fixture_sha256")
        require(
            row["id"] == row["plant"] == owner + label and len(row["id"].replace("/", "--")) <= 64,
            "case has a foreign or oversized id",
        )
        require(row["tool"] == "kernel_oppack" and row["formal"] == "none yet", "wrong case tool or formal")
        fx, args, ex = row["fixture"], row["args"], row["expect"]
        fields(fx, "kind overlay")
        fields(ex, "exit state_count claim_words")
        require(fx["kind"] == "git-tree" and type(fx["overlay"]) is dict and fx["overlay"], "empty fixture")
        require(
            type(ex["exit"]) is int
            and ex["exit"] == 0
            and type(ex["state_count"]) is int
            and ex["state_count"] > 0
            and ex["claim_words"] == {check: grade},
            "wrong case outcome",
        )
        require(
            type(args) is list and all(type(x) is str for x in args) and args[:1] == ["check"] and len(args) % 2 == 1,
            "bad kernel check arguments",
        )
        arguments = iter(args[1:])
        flags = dict(zip(arguments, arguments, strict=True))
        require(
            len(flags) == (len(args) - 1) // 2
            and flags.pop("--profile", None) == manifest["profile"]
            and flags.pop("--pinned", None) == "{{laid}}/" + manifest["profile"]
            and flags.pop("--out", None) == "{{state}}/claims.json",
            "case is not bound to the profile and claims output",
        )
        if "--premise-floor" in flags:
            require(flags.pop("--premise-floor") in ("general", "strict"), "unknown witness premise floor")
        # A profile of collected makers is read by the kernel from one facts document and from nothing else.
        require(not collected or set(flags) == {"--facts-file"}, "a collected profile's case hands --facts-file alone")
        require(
            all(kernel_flags.get(f) == ["tree"] and v.startswith("{{tree}}/") for f, v in flags.items()),
            "case names an unrecognized or non-fixture argument",
        )
        names = {safe_rel(v.removeprefix("{{tree}}/")) for v in flags.values()}
        require(names == set(fx["overlay"]), "every fixture file must be a kernel input")
        records = []
        for name, value in fx["overlay"].items():
            require(
                all(word(x) for x in name.split("/")) and type(value) is str and "{{" not in value,
                "invalid fixture path or template",
            )
            records.append(f"tree 100644 {sha(value.encode('utf-8'))} {name}")
        require(row["fixture_sha256"] == sha(("\n".join(sorted(records)) + "\n").encode()), "fixture digest mismatch")
        rows.append(row)
    a, b = rows
    require(
        a["args"] == b["args"] and a["expect"]["state_count"] == b["expect"]["state_count"],
        "twin must keep the same check and evidence contract",
    )
    x, y = a["fixture"]["overlay"], b["fixture"]["overlay"]
    require(x.keys() == y.keys(), "twin changes fixture inventory")

    def meaning(name, value):
        return decode(value.encode()) if name.endswith(".json") else value

    require(any(not literal_equal(meaning(k, x[k]), meaning(k, y[k])) for k in x), "vacuous twin")
    return rows


class Pack:
    def __init__(self, repo, stack, name, known):
        root = at(repo, "packs/" + stack + "/" + name + ".oppack")
        require(
            {f.name for f in root.iterdir()}
            == {"OPPACK.json", "KINDS.json", "CLAIMS.json", "WORDS.json", "Proof.lean", "cases"},
            "unexpected pack layout",
        )
        case_dir = at(root, "cases")
        require({f.name for f in case_dir.iterdir()} == {"positive.json", "negative.json"}, "incomplete witness pair")
        m = self.m = decode(read(root, "OPPACK.json"))
        fields(m, "schema stack pack_id group profile obligation inputs premises head term proof_module")
        require(
            m["schema"] == "assure-core.oppack/v1" and m["stack"] == stack and m["pack_id"] == m["group"] == name,
            "manifest ownership differs from directory",
        )
        profile = safe_rel(m["profile"])
        require(
            all(plain_name(x) for x in profile.split("/")) and stack == profile.replace("/", "-"),
            "profile outside owned stack",
        )
        require(word(m["obligation"]) and m["head"]["profile"] == profile, "invalid profile or obligation")
        self.folder = f"kernel/profiles/{profile}/{name}"
        stem = "".join(p[:1].upper() + p[1:] for p in re.split(r"[-/]", profile + "/" + name)) + "Rules"
        require(m["term"] == f"profiles/{stem}.lean" and TERM.fullmatch(m["term"]), "term owned by another group")
        self.module = "profiles." + stem
        scheduled = "profiles.ModelWordEntry" + stem.removesuffix("Rules") + "Scheduled"
        # Historical module names may abbreviate the profile (HttpObserved -> Http and PgDeclared -> Pg).
        scheduled_stem = stem.removesuffix("Rules")
        for before, after in (
            ("HttpObserved", "Http"),
            ("PgDeclared", "Pg"),
            ("MysqlDeclared", "Mysql"),
            ("Python", ""),
        ):
            scheduled_stem = (
                scheduled_stem.removeprefix(before)
                if not after and scheduled_stem.startswith(before)
                else (after + scheduled_stem[len(before) :] if scheduled_stem.startswith(before) else scheduled_stem)
            )
        require(
            m["proof_module"] in (self.module, scheduled, "profiles.ModelWordEntry" + scheduled_stem + "Scheduled"),
            "unrelated proof module",
        )
        kinds = decode(read(root, "KINDS.json"))
        fields(kinds, "makers answers built_makers")
        claims = decode(read(root, "CLAIMS.json"))
        fields(claims, "profile line rules")
        self.words_bytes = read(root, "WORDS.json")
        self.words = decode(self.words_bytes)
        self.words_rel = "packs/" + stack + "/" + name + ".oppack/WORDS.json"
        self.claim_header, self.line, self.rules = claims["profile"], claims["line"], claims["rules"]
        require(
            type(self.claim_header) is dict
            and "lines" not in self.claim_header
            and self.claim_header.get("schema") == "assure-core.claims.answer-table/v1"
            and self.claim_header.get("profile_id") == profile,
            "wrong claims profile",
        )
        claim_shape(self.claim_header, self.line)
        self.docs = dict(zip(GROUP_FILES, [self.rules, kinds["makers"], kinds["answers"]]))
        self.proof = read(root, "Proof.lean")
        for sub in (kinds["makers"], kinds["answers"]):
            require(sub["schema"] == "assure-core.vocab.kind-file/v1", "wrong kind-file schema")
            vocabulary(sub)
        vocabulary(self.words)
        require(self.words["schema"] == "assure-core.vocab.words-file/v1", "wrong words schema")
        grades = index(self.words["readings"], "word", "word readings")
        for label, grade in self.claim_header["word_readings"].items():
            require(label in grades and grades[label]["reading"] == grade, "claim disagrees with vocabulary reading")
        makers = index(kinds["makers"]["kinds"], "id", "maker kinds")
        answers = index(kinds["answers"]["kinds"], "id", "answer kinds")
        require(
            all(re.fullmatch(r"[a-z][a-z0-9]{0,7}\.[a-z][a-z0-9_]{0,63}", k) for k in (*makers, *answers)),
            "bad native kind id",
        )
        require(not makers.keys() & answers.keys(), "one kind has two writers")
        require(
            all(r["writer"] == "fact_maker" for r in makers.values())
            and all(r["writer"] == "evaluator" for r in answers.values()),
            "wrong kind writer",
        )
        self.built = index(kinds["built_makers"], "kind", "maker table")
        sorted_unique(list(self.built), "maker table")
        require(m["inputs"] == sorted(makers) == list(self.built), "incomplete canonical input or maker inventory")
        for row in self.built.values():
            fields(row, "kind state maker" if "maker" in row else "kind state")
            if row["state"] == "collected":
                # Facts of this kind come from outside the kernel, by a named program pinned by its bytes: the
                # kernel's check reads them with --facts-file and records the collector beside the claims.
                fields(row["maker"], "collector")
                fields(row["maker"]["collector"], "name sha256")
                require(
                    plain_name(row["maker"]["collector"]["name"]) and SHA.fullmatch(row["maker"]["collector"]["sha256"]),
                    "invalid collector: a plain name and the sha256 of the collector program",
                )
            elif row["state"] == "built":
                if type(row["maker"]) is dict and "entry" in row["maker"]:
                    fields(row["maker"], "entry")
                    require(re.fullmatch(r"[a-z][a-z0-9-]*", row["maker"]["entry"]), "invalid maker entry")
                else:
                    fields(row["maker"], "module")
                    source = safe_rel(row["maker"]["module"])
                    require(
                        re.fullmatch(r"(?:[a-z][a-z0-9_]*/)*[a-z][a-z0-9_]*\.rs", source)
                        and at(repo, "kernel/src/" + source).is_file(),
                        "unknown native maker",
                    )
            else:
                require(row["state"] == "not_built" and "maker" not in row, "unknown maker state")
        require(
            self.line.get("obligation_id") == m["obligation"] and self.line.get("answer_kind") in answers,
            "claim not owned by this pack",
        )
        rules = index(self.rules, "rule_id", "rules")
        self.rule_word = rule_word(repo, profile, stack)
        require(
            all(r["profile"] == self.rule_word for r in self.rules),
            "foreign rule profile: every rule row of " + profile + " spells its profile column " + self.rule_word,
        )
        target = rules.get(self.line["answer_rule"])
        require(target and target["emit"] == self.line["answer_kind"], "claim answer rule missing or wrong output")
        for r in self.rules:
            require(
                all(k in makers or k in answers for k in r["input_kind"]) and r["emit"] in answers,
                "undeclared rule input or output",
            )
        ids = set()
        for key in ("premise_ids", "disproven_premise_ids"):
            refs = self.line.get(key) or []
            require(
                type(refs) is list
                and all(type(x) is str and SHA.fullmatch(x) for x in refs)
                and len(refs) == len(set(refs)),
                "invalid claim premise references",
            )
            ids.update(refs)
        require(m["premises"] == sorted(ids) and ids <= known.keys(), "premise references not grounded")
        self.collected = any(r["state"] == "collected" for r in self.built.values())
        runnable(self, kernel_profile_words())
        self.rows = case_rows(root, m, self.collected)


def merge_keyed(existing, addition, key, label):
    entries = index(existing, key, label)
    for k, row in index(addition, key, label).items():
        if k in entries:
            require(literal_equal(entries[k], row), "conflicting " + label + " " + k)
        else:
            existing.append(row)
            entries[k] = row


def merged_words(docs):
    """Merge native word fragments. Preserve published precedence, refuse contradictory order."""
    result = decode(native(docs[0]))
    edges = {}
    for doc in docs:
        fields(doc, "schema answer_kinds count_kinds words readings order")
        require(doc["schema"] == "assure-core.vocab.words-file/v1", "wrong native words schema")
        for k in ("words", "order"):
            require(
                type(doc[k]) is list and all(word(x) for x in doc[k]) and len(set(doc[k])) == len(doc[k]),
                "invalid or duplicate word",
            )
        require(set(doc["order"]) == set(doc["words"]), "word precedence incomplete")
        for k, key in (("answer_kinds", "kind"), ("count_kinds", "kind"), ("readings", "word")):
            merge_keyed(result[k], doc[k], key, k)
        for x in doc["words"]:
            if x not in result["words"]:
                result["words"].append(x)
        for x in doc["order"]:
            edges.setdefault(x, set())
        for before, after in zip(doc["order"], doc["order"][1:]):
            edges[after].add(before)
    # Topological merge with lexical ties. Every input order remains a subsequence.
    order = []
    while edges:
        sources = sorted(w for w, parents in edges.items() if not parents)
        require(sources, "conflicting native word precedence")
        selected = sources[0]
        order.append(selected)
        del edges[selected]
        for parents in edges.values():
            parents.discard(selected)
    result["order"] = order
    return result


def validate_emitted_operands(rule, relation, operands):
    # O14 emits grouping keys, literal stamps and two result fields, in this order.
    # Match copied_keys and the emit declaration check in kernel/src/eval/admit.rs.
    params = rule["parameters"]
    fixed = {"id", "kind", "status", "reason", "certificate", "producer", "evidence"}
    expected_stamps = {entry["out"]["name"] for producer in params["expects"]
                       for entry in producer["stamp"]["entries"]}
    keys = [item["field"]["name"] for item in params["keys"]]
    copied = [key for key in keys if key not in fixed and key not in expected_stamps]
    stamps = [(entry["out"]["name"], entry["literal"]) for entry in params["stamp"]["entries"]]
    name = rule["rule_id"]
    require(list(operands) == copied + [field for field, _ in stamps] + ["word", "missing"],
            name + ": emitted operand layout differs from the grouped relation")
    annotations = ("copy_of", "names", "kind_operand", "construct_kind_operand", "construct_extent_operand",
                   "construct_ground_operand")
    require(all(op.get(k) is None for op in operands.values() for k in annotations),
            name + ": emitted operand carries a source or reference")
    inputs = index(relation["operands"], "name", "relation operands")
    for key in copied:
        out = operands[key]
        source = inputs.get(key)
        require(source is not None and out["sort"] == "identity" and out["nullable"] is True
                and out["type"] == source["type"] and out["type"] != "reference"
                and out.get("words") == source.get("words"), name + ": invalid copied operand " + key)
    for field, literal in stamps:
        out = operands[field]
        require(out["sort"] == "identity" and out["type"] == "string"
                and (out.get("words") is None or literal in out["words"]), name + ": invalid emitted stamp operand " + field)
    missing = operands["missing"]
    require(missing["sort"] == "note" and missing["type"] == "string" and missing["nullable"] is True
            and missing.get("words") is None, name + ": invalid missing operand")


def validate_served_rules(root, prefix, manifest, words):
    """Check O14 group interfaces against the precise files the generated manifest joins."""
    answers, makers, rules = {}, {}, []
    for member in manifest["files"]:
        filename = member["file"]
        rel = prefix + "/" + member["group"] + "/" + filename
        raw = read(root, rel, 32 * LIMIT)
        require(sha(raw) == member["sha256"] and len(raw) == member["bytes"], "profile member digest mismatch")
        doc = decode(raw)
        if filename == "RULES.json":
            rules.extend(doc)
        elif filename in ("KINDS.answers.json", "KINDS.maker.json"):
            target = answers if filename == "KINDS.answers.json" else makers
            # Native profile_folder has already checked shared declarations for exact equality.
            target.update(index(doc["kinds"], "id", "group kinds"))

    require(not makers.keys() & answers.keys(), "one kind has two writers")
    listed = index(words["answer_kinds"], "kind", "served answer kinds")
    require(listed.keys() <= answers.keys(), "unknown served answer kind")
    grades = index(words["readings"], "word", "served readings")
    require(list(grades) == words["words"] and "no_case" in grades, "readings differ from served words")
    for name, item in grades.items():
        require(item["reading"] in ("holds", "disproven", "not_established", "none")
                and (item["reading"] == "none") == (name == "no_case"), "invalid served reading")
    order = words["order"]
    require(grades[order[0]]["reading"] in ("disproven", "not_established"), "invalid first served reading")
    saw_holds = False
    for name in order:
        reading = grades[name]["reading"]
        require(not saw_holds or reading in ("holds", "none"), "invalid served reading precedence")
        saw_holds |= reading == "holds"

    emitters, stamps = {}, set()
    for rule in rules:
        if rule["operation"] == "O14":
            target = rule["emit"]
            require(target in listed, rule["rule_id"] + ": emitted kind missing from served words")
            entries = rule["parameters"]["stamp"]["entries"]
            stamp = [(e["out"]["name"], e["literal"]) for e in entries]
            declaration = listed[target]["stamp"]
            require(all(e.get("from_field") is None and isinstance(e["literal"], str) for e in entries)
                    and [name for name, _ in stamp] == [d["field"] for d in declaration]
                    and all(value in d["literals"] for (_, value), d in zip(stamp, declaration)),
                    rule["rule_id"] + ": stamp differs from served declaration")
            identity = target, tuple(stamp)
            require(identity not in stamps, "two rules produce the same answer stamp: " + target)
            stamps.add(identity)
            emitters.setdefault(rule["emit"], []).append(
                {"rule_id": rule["rule_id"], "stamp": rule["parameters"]["stamp"]})
    fold = [{"when": [{"kind": "literal", "field": {"name": "word"}, "value": w}],
             "outcome": "selection", "reason_ref": w} for w in [w for w in order if w != "no_case"] + ["no_case"]]
    for rule in rules:
        if rule["operation"] != "O14":
            continue
        name = rule["rule_id"]
        emit = rule["emit"]
        operands = index(answers[emit]["operands"], "name", "answer operands")
        output = operands.get("word", {})
        require(output.get("sort") == "value" and output.get("type") == "string"
                and output.get("nullable") is True, name + ": word operand differs from served vocabulary")
        if output.get("words") != words["words"]:
            carried = output.get("words") if type(output.get("words")) is list else []
            raise VocabularyDrift(name + ": word operand differs from served vocabulary", name,
                                  [w for w in words["words"] if w not in carried])
        params = rule["parameters"]
        bindings = rule["bindings"]
        require(len(bindings) == 1 and rule["input_kind"] == [bindings[0]["fact_kind"]]
                and params["relation"]["facts"] == bindings[0]["name"], name + ": invalid relation")
        source = bindings[0]["fact_kind"]
        require(source in makers or source in answers, name + ": unknown relation")
        expected = emitters.get(source, []) if source in answers else []
        require(params["expects"] == expected, name + ": expected producers differ from the linked relation")
        validate_emitted_operands(rule, answers[source] if source in answers else makers[source], operands)
        table = params["table"]["rows"]
        require(all(row["outcome"] == "selection" and row["reason_ref"] in grades for row in table),
                name + ": unknown selected word")
        if expected:
            # The evaluator compares row position, predicates, selection and reason. Rank is informational.
            rows = [{key: row[key] for key in ("when", "outcome", "reason_ref")} for row in table]
            require(rows == fold, name + ": fold table differs from served order")


def owned_list(owned):
    """The OWNED list's bytes: each group folder with the words file its term is printed over, sorted by folder."""
    return native({"schema": OWNED_SCHEMA, "groups": [{"folder": f, "words": owned[f]} for f in sorted(owned)]})


def vocabulary_of(doc):
    """What a term prints of a words file beside its stamps: the words in order, each word's reading, and the order."""
    return doc["words"], {r["word"]: r["reading"] for r in doc["readings"]}, doc["order"]


def canonical_terms(groups, vocabulary):
    # The native rule-term reader regenerates this exact UTF-8 representation.
    def array(records, key):
        entries = [{key: value, "term": records[value]["term"]} for value in sorted(records)]
        return (
            ("[\n" + ",\n".join("    " + json.dumps(row, ensure_ascii=False) for row in entries) + "\n  ]")
            if entries
            else "[]"
        )

    return (
        '{\n  "schema": "profile.terms/v1",\n  "groups": '
        + array(groups, "folder")
        + ',\n  "vocabulary": '
        + array(vocabulary, "file")
        + "\n}\n"
    ).encode("utf-8")


def known_native_maker(repo, stack, row):
    # Native entry fixtures pin the producer for these stacks independently of the trunk registry.
    # A package's filename or Rust source alone cannot establish a new producer binding.
    if stack not in ("http-observed", "pg-observed", "mysql-declared"):
        return False
    cut = f"kernel/cases/{stack}-entry/BUILT-MAKERS.json"
    if not at(repo, cut).is_file():
        return False
    table = decode(read(repo, cut))
    require(table["schema"] == "assure-core.trunk.built-makers/v1", "wrong native entry maker schema")
    expected = index(table["lines"], "kind", "native entry maker table").get(row["kind"])
    return literal_equal(expected, row)


def partial_table(doc, rows):
    # The production cut tool reads exactly one JSON object per maker line.
    return (
        '{\n "schema": '
        + json.dumps(doc["schema"])
        + ',\n "note": '
        + json.dumps(doc["note"])
        + ',\n "lines": [\n'
        + ",\n".join("  " + json.dumps(r) for r in rows)
        + "\n ]\n}\n"
    ).encode()


def proof_dependency(repo, module, subject):
    """Only native profile imports can connect a scheduled module to the owned term."""
    todo, seen = [module], set()
    while todo:
        current = todo.pop()
        if current == subject:
            return True
        if current in seen:
            continue
        seen.add(current)
        data = read(repo, current.replace(".", "/") + ".lean").decode()
        todo.extend(re.findall(r"^import (profiles\.[A-Za-z][A-Za-z0-9]*)\s*$", data, re.M))
    return False


def production_bytes(repo, rel, value):
    path = at(repo, rel)
    if path.exists():
        old = read(repo, rel, 32 * LIMIT)
        if literal_equal(decode(old), value):
            return old
    return native(value)


def copy_profile(repo, work, prefix):
    """Copy only the touched profile's bounded source layout. No arbitrary recursive copy."""
    root = at(repo, prefix)
    if not root.exists():
        return
    require(root.is_dir() and at(root, "HEAD.json").is_file(), "profile collides with a foreign directory")
    allowed = {"HEAD.json", "PROFILE.json", "CLAIMS-TABLE.json", "WORDS.json", "ROSTER.json", "PINS.json"}
    for path in sorted(root.iterdir()):
        rel = prefix + "/" + path.name
        path = at(repo, rel)
        if path.is_dir():
            require(plain_name(path.name), "invalid native group directory")
            require({f.name for f in path.iterdir()} == set(GROUP_FILES), "unexpected native group files")
            for f in GROUP_FILES:
                put(work, rel + "/" + f, read(repo, rel + "/" + f, 32 * LIMIT))
        else:
            require(path.name in allowed, "unexpected native profile file " + rel)
            put(work, rel, read(repo, rel, 32 * LIMIT))


def runnable(pack, kernel_words):
    """Fail fast: the kernel's check runs the pack's profile by its own makers, or by the facts-in line where every
    maker of the pack is collected; a pack that neither can is refused here, before the stager, lay and Lean gate."""
    profile, owner = pack.m["profile"], pack.m["stack"] + "/" + pack.m["pack_id"]
    states = {r["state"] for r in pack.built.values()}
    if profile in kernel_words:
        require("collected" not in states, "pack " + owner + " declares a collected maker on " + profile
                + ", a profile whose facts the kernel's own makers make")
    else:
        require(states == {"collected"}, "pack " + owner + ": the kernel's check runs no profile " + profile + " ("
                + KERNEL_WORDS + "); a pack on a new profile declares every maker collected and its cases hand the "
                "facts with --facts-file")


def link_tree(source, target):
    """Copy a folder of regular files, each hard-linked where the file system allows; a link or other entry refused."""
    for here, dirs, files in os.walk(source, followlinks=False):
        rel = Path(here).relative_to(source)
        (target / rel).mkdir(parents=True, exist_ok=True)
        for d in dirs:
            require(not (Path(here) / d).is_symlink(), "symbolic link in " + str(source.name))
        for f in files:
            src = Path(here) / f
            require(not src.is_symlink() and src.is_file(), "symbolic link or special file in " + str(source.name))
            try:
                os.link(src, target / rel / f)
            except OSError:
                shutil.copy2(src, target / rel / f)


def lay_profiles(repo, root, profiles, out=None):
    """Fail fast: lay each touched profile's pinned folder, as the spec gate's kernel rows lay it, over the staged
    products, with this tool's own lay programs and the judged tree's ledger and footings. With out, each folder is
    kept at out/PROFILE (served), for a case of the kernel's own; else it is laid in a scratch folder and removed."""
    own = Path(__file__).resolve().parents[1]
    for rel in LAY_TOOLS:
        put(root, rel, read(own, rel, 32 * LIMIT))
    for rel in LAY_LEDGER:
        if at(repo, rel).is_file():
            put(root, rel, read(repo, rel, 32 * LIMIT))
    if at(repo, "premises/footings").is_dir():
        link_tree(at(repo, "premises/footings"), root / "premises" / "footings")
    for profile in sorted(profiles):
        if out is not None:
            (out / profile).parent.mkdir(parents=True, exist_ok=True)
            native_tool("profile_folder", "lay", "--repo", root, "--profile", profile, "--served", "yes",
                        "--out", out / profile)
            continue
        with tempfile.TemporaryDirectory(prefix="oppack-lay-") as td:
            native_tool("profile_folder", "lay", "--repo", root, "--profile", profile, "--served", "yes",
                        "--out", Path(td) / "laid")


def collect(repo, root, lay=False):
    pdir = at(repo, "packs")
    require(pdir.is_dir(), "packs directory absent")
    known = index(decode(read(repo, "premises/PREMISES.json", 32 * LIMIT))["premises"], "id", "premises")
    packs = []
    for stack in sorted(pdir.iterdir()):
        stack = at(pdir, stack.name)
        if stack.is_file():
            continue
        flat = at(stack, "pack.json")
        if flat.is_file():
            require(re.fullmatch(r"[a-z0-9][a-z0-9_-]{0,95}", stack.name)
                    and decode(read(stack, "pack.json")).get("id") == stack.name,
                    "flat pack identity disagrees with its directory")
        require(
            stack.is_dir() and (flat.is_file() or plain_name(stack.name)) and stack.name != "legacy",
            "invalid stack directory",
        )
        for folder in sorted(stack.iterdir()):
            if flat.is_file() and folder.suffix != ".oppack":
                continue
            require(plain_name(stack.name), "invalid native stack")
            n = folder.name.removesuffix(".oppack")
            require(n != folder.name and plain_name(n) and at(stack, folder.name).is_dir(), "invalid pack directory")
            packs.append(Pack(repo, stack.name, n, known))
    require(packs, "no packs discovered")
    wide = "profiles/RULE-TERMS-WIDE.json"
    if at(repo, wide).exists():
        options = decode(read(repo, wide))
        # The native printer verifies every listed group has a real RULES.json.
        for folder in options["groups"]:
            require(folder.startswith("kernel/profiles/"), "invalid native wide group path")
            put(root, folder + "/RULES.json", read(repo, folder + "/RULES.json", 32 * LIMIT))
        put(root, wide, native(options))
    output, modules, by_profile = set(), set(), {}
    owned, pack_terms = {}, {}

    def emit(rel, data):
        require(rel not in output, "two packs claim " + rel)
        output.add(rel)
        put(root, rel, data)

    maker_doc = decode(read(repo, BUILT))
    fields(maker_doc, "schema note lines")
    require(maker_doc["schema"] == "assure-core.trunk.built-makers/v1", "wrong maker table schema")
    built = index(maker_doc["lines"], "kind", "existing maker table")
    sorted_unique(list(built), "existing maker table")
    terms = decode(read(repo, TERMS))
    fields(terms, "schema groups vocabulary")
    require(terms["schema"] == "profile.terms/v1", "wrong terms schema")
    groups = index(terms["groups"], "folder", "terms")
    vocab = index(terms["vocabulary"], "file", "native vocabulary terms")
    for file, row in vocab.items():
        fields(row, "file term")
        safe_rel(file)
        require(
            row["term"] is None or re.fullmatch(r"profiles/Vocabulary[A-Za-z][A-Za-z0-9]*\.lean", row["term"]),
            "invalid native vocabulary term",
        )
    owners, checked_vocabulary = set(), set()
    for pack in packs:
        m = pack.m
        require((m["profile"], m["obligation"]) not in owners, "duplicate pack obligation")
        owners.add((m["profile"], m["obligation"]))
        by_profile.setdefault(m["profile"], []).append(pack)
        for ref in m["head"]["tree_vocabulary"]:
            file = safe_rel(ref["path"])
            require(
                file.startswith("kernel/") and not file.startswith("kernel/profiles/"),
                "tree vocabulary must come from the common kernel",
            )
            if file in checked_vocabulary:
                continue
            source = decode(read(repo, file))
            require(
                isinstance(source, dict)
                and source.get("schema") == "assure-core.vocab.kind-file/v1"
                and isinstance(source.get("kinds"), list),
                "unknown native tree vocabulary",
            )
            # A new head reference cannot claim an existing discharge solely by naming its source.
            binding = vocab.setdefault(file, {"file": file, "term": None})["term"]
            if binding is not None:
                require(binding == "profiles/Vocabulary" + source["lean"] + ".lean", "wrong vocabulary term namespace")
                expected = native_tool("profile_rules_lean", "--vocabulary", at(repo, file))
                require(read(repo, binding, 32 * LIMIT) == expected, "native vocabulary term differs")
            checked_vocabulary.add(file)
        for kind, row in pack.built.items():
            if kind in built:
                require(literal_equal(built[kind], row), "conflicting maker for " + kind)
            else:
                require(
                    row["state"] != "built" or known_native_maker(repo, m["stack"], row),
                    "new producer has no matching native entry binding",
                )
                built[kind] = row
        projection = {"folder": pack.folder, "term": m["term"]}
        require(groups.get(pack.folder, projection) == projection, "conflicting term target")
        require(pack.folder in groups or not at(repo, m["term"]).exists(), "term path collides with unmanaged source")
        require(
            not any(g["folder"] != pack.folder and g["term"] == m["term"] for g in groups.values()),
            "two groups claim one term",
        )
        groups[pack.folder] = projection
        shard = f"ci/spec/shards/{m['stack']}/{m['pack_id']}/"
        row_bytes = native(pack.rows)
        require(len(row_bytes) + len(native([])) < LIMIT, "shard must be smaller than 4 MiB")
        for name, data in (("ROWS.json", row_bytes), ("REPLACED.json", native([]))):
            rel = shard + name
            if at(repo, rel).exists():
                require(read(repo, rel) == data, "shard collides with existing ledger " + rel)
            emit(rel, data)
        require(proof_dependency(repo, m["proof_module"], pack.module), "scheduled module does not depend on the term")
        modules.update((m["proof_module"], pack.module))
    sorted_built = [built[k] for k in sorted(built)]
    emit(
        BUILT,
        read(repo, BUILT)
        if literal_equal(maker_doc["lines"], sorted_built)
        else partial_table(maker_doc, sorted_built),
    )
    emit(TERMS, canonical_terms(groups, vocab))
    emit(MODULES, "".join("import " + module + "\n" for module in sorted(modules)).encode())
    for profile, local in by_profile.items():
        prefix = "kernel/profiles/" + profile
        copy_profile(repo, root, prefix)
        head_rel, claims_rel, words_rel = (
            prefix + "/" + name for name in ("HEAD.json", "CLAIMS-TABLE.json", "WORDS.json")
        )
        legacy = at(root, head_rel).exists()
        head = decode(read(root, head_rel)) if legacy else local[0].m["head"]
        claim_doc = decode(read(root, claims_rel)) if legacy else {"lines": [], **local[0].claim_header}
        if not legacy:
            # No committed table owns a new stack's profile-wide policy: every pack states each key alike or none
            # does, so no pack's name (packs are read in name order) decides what a sibling's claims read.
            for k in POLICY_KEYS:
                require(
                    len({native(p.claim_header[k]) if k in p.claim_header else None for p in local}) == 1,
                    "packs of " + profile + " disagree on the profile-wide claims policy " + k
                    + ": where no claims table is committed, every pack states it alike or none does",
                )
        lines = claim_doc["lines"]
        header = {k: v for k, v in claim_doc.items() if k != "lines"}
        base_words = read(root, words_rel) if at(root, words_rel).exists() else None
        words = [decode(base_words)] if base_words is not None else []
        for pack in local:
            m = pack.m
            if legacy:
                pack_head = {k: v for k, v in m["head"].items() if k != "tables"}
                repo_head = {k: v for k, v in head.items() if k != "tables"}
                pack_tables = m["head"].get("tables", [])
                repo_tables = head.get("tables", [])
                require(
                    literal_equal(pack_head, repo_head)
                    and isinstance(pack_tables, list)
                    and isinstance(repo_tables, list)
                    and all(any(literal_equal(pt, rt) for rt in repo_tables) for pt in pack_tables),
                    "conflicting HEAD for " + profile,
                )
            else:
                require(literal_equal(m["head"], head), "conflicting HEAD for " + profile)
            merge_header(header, pack.claim_header, m["stack"] + "/" + m["pack_id"], legacy=legacy)
            exists = at(repo, pack.folder).exists()
            if exists:
                require(
                    all(
                        literal_equal(pack.docs[f], decode(read(repo, pack.folder + "/" + f, 32 * LIMIT)))
                        for f in GROUP_FILES
                    ),
                    "pack would overwrite an existing native group",
                )
            existing = [line for line in lines if line["obligation_id"] == m["obligation"]]
            if existing:
                ok_existing = (
                    any(literal_equal(line, pack.line) for line in existing)
                    if legacy
                    else (len(existing) == 1 and literal_equal(existing[0], pack.line))
                )
                require(
                    exists and ok_existing,
                    "claim collides with existing obligation",
                )
            else:
                require(pack.line["theorem"] is None, "a new semantic theorem requires a qualified basis")
                lines.append(pack.line)
            for f in GROUP_FILES:
                rel = pack.folder + "/" + f
                emit(rel, production_bytes(repo, rel, pack.docs[f]))
            # The pack's term is printed over the pack's own words file (OWNED), so it carries its own stamps and no
            # sibling's, and is the checked-in Proof.lean byte for byte whatever else the profile holds.
            put(root, pack.words_rel, pack.words_bytes)
            owned[pack.folder] = pack.words_rel
            put(root, OWNED, owned_list(owned))
            expected = native_tool("profile_rules_lean", root / pack.folder)
            require(pack.proof == expected, "Proof.lean differs from the native generated rule term")
            pack_terms[pack.folder] = expected
            copy = "claims/OppackSources/" + Path(m["term"]).name
            require(
                not at(repo, copy).exists() or read(repo, copy) == expected, "proof module collides with native source"
            )
            emit(copy, expected)
            words.append(pack.words)
        emit(head_rel, production_bytes(repo, head_rel, head))
        served_words = merged_words(words)
        emit(words_rel, production_bytes(repo, words_rel, served_words))
        claim_doc.update(header)
        emit(claims_rel, production_bytes(repo, claims_rel, claim_doc))
        refs = [e["path"] for e in head["tree_vocabulary"] + head["tables"]]
        refs += head["caps"] + [head[k] for k in ("declaration_rows", "declaration_listing") if head[k]]
        if head["interpreter"]:
            refs += [e["path"] for e in head["interpreter"]["tables"]]
        for rel in refs:
            safe_rel(rel)
            require(
                rel.startswith("kernel/") and not rel.startswith("kernel/profiles/"),
                "head tree input must belong to the common kernel vocabulary or tables",
            )
            put(root, rel, read(repo, rel, 32 * LIMIT))
        # The genuine profile join checks all siblings, shared kind declarations and row IDs.
        manifest_file = root / "generated-profile.json"
        native_tool("profile_folder", "manifest", "--repo", root, "--profile", profile, "--out", manifest_file)
        manifest = manifest_file.read_bytes()
        manifest_file.unlink()
        try:
            validate_served_rules(root, prefix, decode(manifest), served_words)
        except VocabularyDrift as drift:
            # Name the pack that moved the shared vocabulary, never the sibling whose rule it left behind.
            owners = sorted(p.m["stack"] + "/" + p.m["pack_id"] for p in local
                            if set(drift.missing) & set(p.words["words"])
                            and drift.rule not in {r["rule_id"] for r in p.rules})
            if not owners:
                raise
            raise Refusal(
                "pack " + ", ".join(owners) + " adds the word " + ", ".join(drift.missing) + " to the served "
                "vocabulary of " + profile + ", which " + drift.rule + " (another reader of the profile) does not read: "
                "one vocabulary serves every pack and group of a profile, so a word is added to all of them together ("
                + str(drift) + ")"
            ) from drift
        emit(prefix + "/PROFILE.json", manifest)
        for pack in local:
            # A pack's term prints its own words: they must be the served vocabulary, as its stamps are served ones.
            require(vocabulary_of(pack.words) == vocabulary_of(served_words),
                    "pack " + pack.m["stack"] + "/" + pack.m["pack_id"] + ": its words file's words, readings and order "
                    "differ from the served vocabulary of " + profile + " (its term would print another vocabulary)")
        if base_words is not None:
            # The profile's other groups keep the terms the tree holds, printed over its committed words file, which is
            # carried beside the list: a pack added to the profile moves none of them.
            emit(OWNED_BASE + profile + "/WORDS.json", base_words)
        for folder, group in groups.items():
            if folder.rpartition("/")[0] == prefix:
                path = group["term"]
                require(TERM.fullmatch(path), "untrusted native term target")
                if folder in pack_terms:
                    emit(path, pack_terms[folder])
                elif base_words is not None:
                    owned[folder] = OWNED_BASE + profile + "/WORDS.json"
                else:
                    emit(path, native_tool("profile_rules_lean", at(root, folder)))
    if owned:
        emit(OWNED, owned_list(owned))
    products = {p: read(root, p, 64 * LIMIT) for p in sorted(output)}
    if lay:
        lay_profiles(repo, root, by_profile)
    # Only public products are exported; the native readers' staging inputs stay private.
    return products


def check_output(out, expected):
    require(out.is_dir() and not out.is_symlink(), "output must be a plain directory")
    actual = set()
    for root, ds, fs in os.walk(out, followlinks=False):
        for d in ds:
            require(not (Path(root) / d).is_symlink(), "symbolic link in output")
        for f in fs:
            actual.add((Path(root) / f).relative_to(out).as_posix())
    require(actual == set(expected), "output inventory differs")
    for name, data in expected.items():
        require(read(out, name, 64 * LIMIT) == data, "derived output differs: " + name)


def publish(out, products, check):
    require(out.is_absolute() and not out.is_symlink(), "output must be a plain directory")
    out.parent.mkdir(parents=True, exist_ok=True)
    require(out.parent.resolve() == out.parent, "output parent must be a real directory")
    with directory_lock(out.parent):
        if check:
            check_output(out, products)
            return
        if out.exists() and any(out.iterdir()):
            # Output is immutable: never remove arbitrary user files or silently bless stale artifacts.
            check_output(out, products)
            return
        with tempfile.TemporaryDirectory(prefix=".oppack-link-", dir=out.parent) as tmp:
            stage = Path(tmp) / "overlay"
            for name, data in products.items():
                put(stage, name, data)
            os.replace(stage, out)


@contextmanager
def directory_lock(parent):
    fd = os.open(parent, os.O_RDONLY)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        yield
    finally:
        os.close(fd)


def enumerate_profiles(repo):
    """The profiles a pack can be written for, each with what a pack copies or must keep fresh, and the new-stack route:
    one JSON document made from the tree alone (.github/skills/build-a-pack/PROFILES.json is its print)."""
    lines = decode(read(repo, "kernel/lists/CHECK-LISTS.json", 32 * LIMIT))["lines"]
    table = index(decode(read(repo, BUILT, 32 * LIMIT))["lines"], "kind", "maker table")
    kernel_flags = decode(read(repo, "ci/spec/TOOLS.json", 32 * LIMIT))["tools"]["kernel_oppack"]["kernel_flags"]
    tree_flags = sorted(f for f, kinds in kernel_flags.items() if kinds == ["tree"])
    profiles = []
    for entry in decode(read(repo, KERNEL_WORDS))["words"]:
        word = entry["word"]
        stack, prefix = word.replace("/", "-"), "kernel/profiles/" + word
        claims = decode(read(repo, prefix + "/CLAIMS-TABLE.json", 32 * LIMIT))
        words = decode(read(repo, prefix + "/WORDS.json", 32 * LIMIT)) if at(repo, prefix + "/WORDS.json").is_file() else None
        groups = sorted(g.name for g in at(repo, prefix).iterdir() if g.is_dir() and plain_name(g.name))
        makers, answers = {}, set()
        for group in groups:
            for kind in decode(read(repo, prefix + "/" + group + "/KINDS.maker.json", 32 * LIMIT))["kinds"]:
                if kind.get("writer") == "fact_maker" and kind["id"] not in makers:
                    makers[kind["id"]] = {"kind": kind["id"], "declared_in": prefix + "/" + group + "/KINDS.maker.json",
                                          "line": table.get(kind["id"])}
            answers.update(k["id"] for k in decode(read(repo, prefix + "/" + group + "/KINDS.answers.json", 32 * LIMIT))["kinds"])
        packs_dir = at(repo, "packs/" + stack)
        packs = sorted(stack + "/" + f.name.removesuffix(".oppack") for f in packs_dir.iterdir()
                       if f.is_dir() and f.name.endswith(".oppack")) if packs_dir.is_dir() else []
        pair = [] if word in LOOP_LINES else ["--snapshot", "--declaration"]
        profiles.append({
            "profile": word,
            "kernel_state": entry["state"],
            "packs_dir": "packs/" + stack,
            "rule_word": rule_word(repo, word, stack),
            "head": prefix + "/HEAD.json",
            "stack": claims["stack"],
            "packs": packs,
            "groups": groups,
            "maker_kinds": [makers[k] for k in sorted(makers)],
            "answer_kinds": sorted(answers),
            "obligations": sorted({line["obligation_id"] for line in claims["lines"] if "obligation_id" in line}),
            "served_words": words["words"] if words else None,
            "policy": {k: claims[k] for k in POLICY_KEYS if k in claims},
            "witness_flags": [f for f in pair + lines.get(word, {}).get("flags", []) if f in tree_flags],
        })
    return {
        "schema": PROFILES_SCHEMA,
        "note": "Made by tools/oppack.py profiles from the tree; regenerate it when a profile moves. A pack copies its "
                "profile's HEAD.json as its head, spells every rule row's profile column rule_word, restates each "
                "policy value exactly or leaves it out, reads its maker kinds' lines as the maker table has them, picks "
                "answer kinds and an obligation not listed, and writes witnesses with witness_flags alone.",
        "profiles": profiles,
        "new_stack": {
            "kernel_state": "collected",
            "profile": "a word outside the list above: parts of a-z, 0-9 and the hyphen joined by /",
            "rule_word": "the profile word with / made -",
            "maker_line": {"kind": "KIND", "state": "collected",
                           "maker": {"collector": {"name": "a plain name", "sha256": "the sha256 of the collector program"}}},
            "witness_flags": ["--facts-file"],
            "example_pack": "tools/tests/collected/go-nethttp/route-guard.oppack",
            "kernel_case": "kernel/cases/check-collected",
        },
        "witness_kernel_flags": tree_flags,
    }


KIT_SEAL = "RELEASE-KIT.json"
KIT_SCHEMA = "assure-core.release-kit/v1"
LAY_SEAL_SCHEMA = "assure-core.oppack-lay/v1"
KIT_MAX_PACKS = 64
KIT_FILE_LIMIT = 1024 * 1024
KIT_TOTAL_PACK_LIMIT = 16 * 1024 * 1024
KIT_TOOLS = (
    "tools/profile_folder.py",
    "tools/cut_makers_table.py",
    "tools/profile_rules_lean.py",
    "ci/tools/premise_footings.py",
    "ci/tools/tree_check.py",
)


def _paths_overlap(a: Path, b: Path) -> bool:
    ra, rb = a.resolve(), b.resolve()
    return ra == rb or ra.is_relative_to(rb) or rb.is_relative_to(ra)


def _read_regular_bytes(path: Path, limit: int) -> bytes:
    require(not path.is_symlink() and path.is_file(), f"expected plain regular file: {path.name}")
    data = path.read_bytes()
    require(len(data) <= limit, f"file exceeds size limit: {path.name}")
    return data


def _walk_plain_files(root: Path, *, per_file_limit: int) -> dict:
    require(root.exists() and root.is_dir() and not root.is_symlink(), "directory must be a plain folder")
    files = {}
    for cur, dirs, names in os.walk(root, followlinks=False):
        cur_p = Path(cur)
        dirs.sort()
        names.sort()
        for d in dirs:
            dp = cur_p / d
            require(not dp.is_symlink() and dp.is_dir(), "symlink or invalid directory rejected")
        for n in names:
            fp = cur_p / n
            require(not fp.is_symlink() and fp.is_file(), "symlink or non-regular file rejected")
            rel = fp.relative_to(root).as_posix()
            safe_rel(rel)
            files[rel] = _read_regular_bytes(fp, per_file_limit)
    return files


def _kit_tool(root: Path, rel_tool: str, *args):
    script = root / rel_tool
    result = subprocess.run([sys.executable, "-I", "-B", str(script), *map(str, args)], capture_output=True)
    require(result.returncode == 0, rel_tool + ": " + result.stderr.decode(errors="replace").strip())
    return result.stdout


def _check_native_reserved_namespaces(profile: str, native_claims: dict, native_groups: set,
                                      native_answer_kinds: set, native_rule_ids: set):
    for line in list(native_claims.get("lines", [])) + list(native_claims.get("alternative_lines", [])):
        oid = line.get("obligation_id", "")
        require(
            not (isinstance(oid, str) and oid.startswith("PACK.")),
            f"native profile {profile} uses reserved PACK. obligation prefix: {oid}",
        )
        require(
            "pack" not in line,
            f"native profile {profile} must not carry reserved pack provenance: {oid}",
        )
    for grp in sorted(native_groups):
        require(
            not grp.startswith("pack-"),
            f"native profile {profile} uses reserved pack- group prefix: {grp}",
        )
    for rid in sorted(native_rule_ids):
        require(
            not rid.startswith("pack."),
            f"native profile {profile} uses reserved pack. rule_id prefix: {rid}",
        )
    for ak in sorted(native_answer_kinds):
        suffix = ak.split(".", 1)[1] if "." in ak else ""
        require(
            not suffix.startswith("pack_"),
            f"native profile {profile} uses reserved .pack_ answer_kind prefix: {ak}",
        )


def kit_build(repo: Path, out: Path) -> dict:
    require(not out.is_symlink(), "kit output must not be a symlink")
    out_resolved = out.parent.resolve() / out.name
    require(not _paths_overlap(out_resolved, repo), "choose a kit output directory outside the source checkout")
    kit_files = {}

    def add_bytes(rel: str, data: bytes):
        safe_rel(rel)
        if rel in kit_files:
            require(kit_files[rel] == data, "conflicting kit file " + rel)
            return
        kit_files[rel] = data

    def add_repo_file(rel: str, limit: int = 32 * LIMIT):
        add_bytes(rel, read(repo, rel, limit))

    add_bytes("PROFILES.json", native(enumerate_profiles(repo)))
    built_bytes = read(repo, BUILT, 32 * LIMIT)
    add_bytes("BUILT-MAKERS.json", built_bytes)
    add_bytes(BUILT, built_bytes)
    for rel in (KERNEL_WORDS, "kernel/lists/CHECK-LISTS.json", TERMS, *LAY_LEDGER, *KIT_TOOLS):
        add_repo_file(rel)

    footings_dir = at(repo, "premises/footings")
    require(footings_dir.is_dir(), "premises/footings directory absent")
    for rel, data in sorted(_walk_plain_files(footings_dir, per_file_limit=32 * LIMIT).items()):
        add_bytes("premises/footings/" + rel, data)

    for profile in BUILT_PROFILE_WORDS:
        prefix = "kernel/profiles/" + profile
        pdir = at(repo, prefix)
        require(pdir.is_dir(), "profile directory absent: " + profile)
        for rel, data in sorted(_walk_plain_files(pdir, per_file_limit=32 * LIMIT).items()):
            add_bytes(prefix + "/" + rel, data)
        prof_claims = decode(kit_files[prefix + "/CLAIMS-TABLE.json"])
        prof_groups, prof_answers, prof_rules = set(), set(), set()
        for rel, data in kit_files.items():
            if not rel.startswith(prefix + "/"):
                continue
            parts = rel.removeprefix(prefix + "/").split("/")
            if len(parts) == 2:
                prof_groups.add(parts[0])
                if parts[1] == "KINDS.answers.json":
                    prof_answers.update(k["id"] for k in decode(data)["kinds"])
                elif parts[1] == "RULES.json":
                    prof_rules.update(r["rule_id"] for r in decode(data))
        _check_native_reserved_namespaces(profile, prof_claims, prof_groups, prof_answers, prof_rules)
        head = decode(kit_files[prefix + "/HEAD.json"])
        refs = [e["path"] for e in head["tree_vocabulary"] + head["tables"]]
        refs += head["caps"] + [head[k] for k in ("declaration_rows", "declaration_listing") if head[k]]
        if head["interpreter"]:
            refs += [e["path"] for e in head["interpreter"]["tables"]]
        for rel in refs:
            add_repo_file(rel)

    # The input roads that exist (kernel/roads/<stack>.json), the tool that reads them and every program a road
    # names, so a consumer verifies them like any member. A stack with no road is listed by the tool and refuses
    # nothing; a road that exists and does not hold refuses the kit.
    require(Path(__file__).resolve().with_name("input_road.py").is_file(),
            "kit-build needs tools/input_road.py beside tools/oppack.py to list the input roads")
    members = decode(native_tool("input_road", "kit-members", "--repo", repo))
    require(type(members) is list and all(isinstance(m, str) for m in members), "invalid input road member list")
    for rel in members:
        add_repo_file(rel)

    seal_doc = {
        "schema": KIT_SCHEMA,
        "profile_count": len(BUILT_PROFILE_WORDS),
        "files": {rel: {"sha256": sha(data), "bytes": len(data)} for rel, data in sorted(kit_files.items())},
    }
    kit_files[KIT_SEAL] = native(seal_doc)
    publish(out_resolved, kit_files, check=False)
    return seal_doc


def _verify_and_load_kit(kit_dir: Path):
    require(kit_dir.exists() and kit_dir.is_dir() and not kit_dir.is_symlink(), "kit directory must be a plain folder")
    on_disk = _walk_plain_files(kit_dir, per_file_limit=32 * LIMIT)
    require(KIT_SEAL in on_disk, "kit seal RELEASE-KIT.json absent")
    seal_bytes = on_disk.pop(KIT_SEAL)
    seal = decode(seal_bytes)
    fields(seal, "schema profile_count files")
    require(seal["schema"] == KIT_SCHEMA, "wrong release-kit schema")
    require(seal["profile_count"] == len(BUILT_PROFILE_WORDS), "wrong release-kit profile count")
    listed = seal["files"]
    require(type(listed) is dict, "release-kit files must be an object")
    require(set(on_disk.keys()) == set(listed.keys()), "release-kit inventory differs from files on disk")
    for rel, meta in sorted(listed.items()):
        safe_rel(rel)
        fields(meta, "sha256 bytes")
        require(type(meta["sha256"]) is str and SHA.fullmatch(meta["sha256"]), "bad kit file sha256: " + rel)
        require(type(meta["bytes"]) is int and meta["bytes"] >= 0, "bad kit file bytes: " + rel)
        data = on_disk[rel]
        require(len(data) == meta["bytes"] and sha(data) == meta["sha256"], "kit file digest mismatch: " + rel)
    return on_disk, sha(seal_bytes)


def _discover_external_packs(packs_dir, pack_dirs, max_packs: int):
    require(type(max_packs) is int and 1 <= max_packs <= KIT_MAX_PACKS, "max-packs must be between 1 and 64")
    found = []
    if packs_dir is not None:
        require(packs_dir.exists() and packs_dir.is_dir() and not packs_dir.is_symlink(), "packs-dir must be a plain folder")
        for entry in sorted(packs_dir.iterdir(), key=lambda p: p.name):
            require(not entry.is_symlink() and entry.is_dir(), "packs-dir must hold plain .oppack folders only")
            require(entry.name.endswith(".oppack"), "packs-dir entry must end with .oppack")
            found.append(entry)
    for pd in pack_dirs or []:
        require(pd.exists() and pd.is_dir() and not pd.is_symlink(), "pack-dir must be a plain folder")
        require(pd.name.endswith(".oppack"), "pack-dir must end with .oppack")
        found.append(pd)
    require(len(found) <= max_packs, f"pack count {len(found)} exceeds max-packs {max_packs}")
    return found


def _load_external_pack(pack_dir: Path, profile: str, known_premises: dict, footed_ids: set,
                        kit_built: dict, expected_rule_word: str, expected_answer_prefix, total_budget: list):
    raw_files = _walk_plain_files(pack_dir, per_file_limit=KIT_FILE_LIMIT)
    pack_bytes = sum(len(v) for v in raw_files.values())
    total_budget[0] += pack_bytes
    require(total_budget[0] <= KIT_TOTAL_PACK_LIMIT, "total private pack bytes exceed 16 MiB limit")
    expected_files = {
        "OPPACK.json",
        "KINDS.json",
        "CLAIMS.json",
        "WORDS.json",
        "Proof.lean",
        "cases/positive.json",
        "cases/negative.json",
    }
    require(set(raw_files.keys()) == expected_files, "unexpected private pack file layout")
    dir_slug = pack_dir.name.removesuffix(".oppack")
    require(plain_name(dir_slug), "invalid private pack directory name")

    m = decode(raw_files["OPPACK.json"])
    fields(m, "schema stack pack_id group profile obligation inputs premises head term proof_module")
    expected_stack = profile.replace("/", "-")
    require(
        m["schema"] == "assure-core.oppack/v1"
        and m["profile"] == profile
        and m["stack"] == expected_stack
        and m["pack_id"] == dir_slug
        and m["group"] == f"pack-{dir_slug}",
        "private pack manifest ownership or group namespace mismatch",
    )
    require(word(m["obligation"]) and m["head"].get("profile") == profile, "invalid private pack profile or obligation")
    ob_prefix = f"PACK.{dir_slug}."
    require(
        m["obligation"].startswith(ob_prefix) and len(m["obligation"]) > len(ob_prefix),
        "private pack obligation must use PACK.<pack_id>.* namespace",
    )

    kinds = decode(raw_files["KINDS.json"])
    fields(kinds, "makers answers built_makers")
    claims = decode(raw_files["CLAIMS.json"])
    fields(claims, "profile line rules")
    words_doc = decode(raw_files["WORDS.json"])
    claim_header, line, rules = claims["profile"], claims["line"], claims["rules"]
    require(
        type(claim_header) is dict
        and "lines" not in claim_header
        and claim_header.get("schema") == "assure-core.claims.answer-table/v1"
        and claim_header.get("profile_id") == profile,
        "wrong private pack claims profile",
    )
    claim_shape(claim_header, line)
    require(line.get("theorem") is None, "private pack line must not name a theorem")
    require(bool(line.get("unproved")), "private pack line must carry non-empty unproved items")
    require(line.get("authority") is None, "private pack line must not declare authority")

    for sub in (kinds["makers"], kinds["answers"]):
        require(sub["schema"] == "assure-core.vocab.kind-file/v1", "wrong kind-file schema")
        vocabulary(sub)
    vocabulary(words_doc)
    require(words_doc["schema"] == "assure-core.vocab.words-file/v1", "wrong words schema")
    grades = index(words_doc["readings"], "word", "word readings")
    for label, grade in claim_header["word_readings"].items():
        require(label in grades and grades[label]["reading"] == grade, "claim disagrees with vocabulary reading")

    makers = index(kinds["makers"]["kinds"], "id", "maker kinds")
    answers = index(kinds["answers"]["kinds"], "id", "answer kinds")
    require(
        all(re.fullmatch(r"[a-z][a-z0-9]{0,7}\.[a-z][a-z0-9_]{0,63}", k) for k in (*makers, *answers)),
        "bad kind id in private pack",
    )
    ans_prefix = kinds["answers"].get("prefix")
    require(
        type(ans_prefix) is str and (expected_answer_prefix is None or ans_prefix == expected_answer_prefix),
        "private pack answer_kind prefix mismatch",
    )
    ak_prefix = f"{ans_prefix}.pack_{dir_slug.replace('-', '_')}_"
    require(
        all(ak.startswith(ak_prefix) and len(ak) > len(ak_prefix) for ak in answers),
        "private pack answer_kind must use <prefix>.pack_<slug>_* namespace",
    )
    require(not makers.keys() & answers.keys(), "one kind has two writers")
    require(
        all(r["writer"] == "fact_maker" for r in makers.values())
        and all(r["writer"] == "evaluator" for r in answers.values()),
        "wrong kind writer in private pack",
    )
    pack_built = index(kinds["built_makers"], "kind", "maker table")
    sorted_unique(list(pack_built), "maker table")
    require(m["inputs"] == sorted(makers) == list(pack_built), "incomplete private pack input or maker inventory")
    for kind, row in pack_built.items():
        require(kind in kit_built and literal_equal(kit_built[kind], row), "private pack maker differs from kit: " + kind)

    require(
        line.get("obligation_id") == m["obligation"] and line.get("answer_kind") in answers,
        "claim not owned by private pack",
    )
    rule_idx = index(rules, "rule_id", "rules")
    rule_prefix = f"pack.{dir_slug}."
    require(
        all(rid.startswith(rule_prefix) and len(rid) > len(rule_prefix) for rid in rule_idx),
        "private pack rule_id must use pack.<pack_id>.* namespace",
    )
    require(all(r["profile"] == expected_rule_word for r in rules), "foreign rule profile in private pack")
    target = rule_idx.get(line["answer_rule"])
    require(target and target["emit"] == line["answer_kind"], "private pack answer rule missing or wrong output")
    for r in rules:
        require(
            all(k in makers or k in answers for k in r["input_kind"]) and r["emit"] in answers,
            "undeclared private pack rule input or output",
        )

    ids = set()
    for key in ("premise_ids", "disproven_premise_ids"):
        refs = line.get(key) or []
        require(
            type(refs) is list
            and all(type(x) is str and SHA.fullmatch(x) for x in refs)
            and len(refs) == len(set(refs)),
            "invalid private pack premise references",
        )
        ids.update(refs)
    require(m["premises"] == sorted(ids) and ids <= known_premises.keys(), "private pack premise not in kit ledger")
    require(ids <= footed_ids, "private pack premise lacks footing in kit")

    canon_lines = sorted(f"{sha(data)}  {rel}\n" for rel, data in raw_files.items())
    return {
        "pack_id": m["pack_id"],
        "group": m["group"],
        "obligation": m["obligation"],
        "pack_sha256": sha("".join(canon_lines).encode("ascii")),
        "head": m["head"],
        "claim_header": claim_header,
        "line": line,
        "rules": rules,
        "makers": kinds["makers"],
        "answers": kinds["answers"],
        "words": words_doc,
        "answer_kinds": set(answers.keys()),
        "rule_ids": set(rule_idx.keys()),
    }


def lay_kit(kit_dir: Path, profile: str, served: str, out: Path, *, packs_dir=None, pack_dirs=None,
            max_packs: int = KIT_MAX_PACKS, seal_out=None):
    require(profile in BUILT_PROFILE_WORDS, "unknown built-in profile: " + profile)
    require(served in ("yes", "no"), "served must be yes or no")
    require(not out.is_symlink(), "output path must not be a symlink")
    out_resolved = out.parent.resolve() / out.name
    require(not _paths_overlap(out_resolved, kit_dir), "output must not overlap kit directory")
    if packs_dir is not None:
        require(not _paths_overlap(out_resolved, packs_dir), "output must not overlap packs-dir")
    for pd in pack_dirs or []:
        require(not _paths_overlap(out_resolved, pd), "output must not overlap pack-dir")
    seal_resolved = None
    if seal_out is not None:
        require(not seal_out.is_symlink(), "seal path must not be a symlink")
        seal_resolved = seal_out.parent.resolve() / seal_out.name
        require(not _paths_overlap(seal_resolved, out_resolved), "seal must not overlap output directory")
        require(not _paths_overlap(seal_resolved, kit_dir), "seal must not overlap kit directory")
        if packs_dir is not None:
            require(not _paths_overlap(seal_resolved, packs_dir), "seal must not overlap packs-dir")
        for pd in pack_dirs or []:
            require(not _paths_overlap(seal_resolved, pd), "seal must not overlap pack-dir")

    kit_bytes, kit_seal_sha = _verify_and_load_kit(kit_dir)
    pack_paths = _discover_external_packs(packs_dir, pack_dirs, max_packs)

    known_premises = index(decode(kit_bytes["premises/PREMISES.json"])["premises"], "id", "premises")
    footed_ids = set()
    for rel, data in kit_bytes.items():
        if rel.startswith("premises/footings/") and rel.endswith(".json"):
            tail = rel.removeprefix("premises/footings/")
            if "/" not in tail:
                stem = tail.removesuffix(".json")
                if SHA.fullmatch(stem):
                    fdoc = decode(data)
                    if fdoc.get("premise") == stem:
                        footed_ids.add(stem)
    kit_built = index(decode(kit_bytes["BUILT-MAKERS.json"])["lines"], "kind", "kit built makers")
    profiles_doc = decode(kit_bytes["PROFILES.json"])
    profile_meta = next((p for p in profiles_doc["profiles"] if p["profile"] == profile), None)
    require(profile_meta is not None, "profile absent from kit PROFILES.json")
    expected_rule_word = profile_meta["rule_word"]

    prefix = "kernel/profiles/" + profile
    head_rel, claims_rel, words_rel = (prefix + "/" + n for n in ("HEAD.json", "CLAIMS-TABLE.json", "WORDS.json"))
    native_head = decode(kit_bytes[head_rel])
    native_claims = decode(kit_bytes[claims_rel])
    native_header = {k: v for k, v in native_claims.items() if k != "lines"}
    native_words = decode(kit_bytes[words_rel]) if words_rel in kit_bytes else None

    native_groups = set()
    native_answer_kinds = set()
    native_answer_prefixes = set()
    native_rule_ids = set()
    for rel, data in kit_bytes.items():
        if not rel.startswith(prefix + "/"):
            continue
        parts = rel.removeprefix(prefix + "/").split("/")
        if len(parts) == 2:
            native_groups.add(parts[0])
            if parts[1] == "KINDS.answers.json":
                adoc = decode(data)
                native_answer_kinds.update(k["id"] for k in adoc["kinds"])
                if isinstance(adoc.get("prefix"), str):
                    native_answer_prefixes.add(adoc["prefix"])
            elif parts[1] == "RULES.json":
                native_rule_ids.update(r["rule_id"] for r in decode(data))
    _check_native_reserved_namespaces(profile, native_claims, native_groups, native_answer_kinds, native_rule_ids)
    require(len(native_answer_prefixes) <= 1, "inconsistent native answer kind prefixes")
    expected_answer_prefix = next(iter(native_answer_prefixes), None)
    native_obligations = {line["obligation_id"] for line in native_claims["lines"] if "obligation_id" in line}
    for alt in native_claims.get("alternative_lines", []):
        if "obligation_id" in alt:
            native_obligations.add(alt["obligation_id"])

    total_budget = [0]
    loaded = [
        _load_external_pack(
            p, profile, known_premises, footed_ids, kit_built, expected_rule_word, expected_answer_prefix, total_budget
        )
        for p in pack_paths
    ]
    loaded.sort(key=lambda p: p["pack_id"])

    seen_groups = set(native_groups)
    seen_obligations = set(native_obligations)
    seen_answers = set(native_answer_kinds)
    seen_rules = set(native_rule_ids)
    for pk in loaded:
        require(pk["group"] not in seen_groups, "private pack group collides: " + pk["group"])
        seen_groups.add(pk["group"])
        require(pk["obligation"] not in seen_obligations, "private pack obligation collides: " + pk["obligation"])
        seen_obligations.add(pk["obligation"])
        require(not (pk["answer_kinds"] & seen_answers), "private pack answer_kind collides")
        seen_answers.update(pk["answer_kinds"])
        require(not (pk["rule_ids"] & seen_rules), "private pack rule_id collides")
        seen_rules.update(pk["rule_ids"])

        # Strict HEAD, header, policy, and WORDS invariance against kit native profile
        pack_head = {k: v for k, v in pk["head"].items() if k != "tables"}
        repo_head = {k: v for k, v in native_head.items() if k != "tables"}
        pack_tables = pk["head"].get("tables", [])
        repo_tables = native_head.get("tables", [])
        require(
            literal_equal(pack_head, repo_head)
            and isinstance(pack_tables, list)
            and isinstance(repo_tables, list)
            and all(any(literal_equal(pt, rt) for rt in repo_tables) for pt in pack_tables),
            "private pack HEAD differs from kit profile",
        )
        for k in POLICY_KEYS:
            if k in pk["claim_header"]:
                require(k in native_header and literal_equal(pk["claim_header"][k], native_header[k]),
                        "private pack alters profile-wide policy " + k)
        for k in ("schema", "profile_id", "stack", "release", "no_case", "word_readings", "stated", "under"):
            if k in pk["claim_header"] or k in native_header:
                require(k in pk["claim_header"] and k in native_header and literal_equal(pk["claim_header"][k], native_header[k]),
                        "private pack alters profile claims header " + k)
        if native_words is not None:
            require(vocabulary_of(pk["words"]) == vocabulary_of(native_words),
                    "private pack WORDS.json differs from kit served vocabulary")
            require(
                {entry["kind"] for entry in pk["words"].get("answer_kinds", [])} <= pk["answer_kinds"],
                "private pack WORDS.json declares answer_kind not owned by pack",
            )
            require(
                pk["words"].get("count_kinds", []) == [],
                "private pack WORDS.json must not declare count_kinds",
            )

    with tempfile.TemporaryDirectory(prefix="oppack-lay-kit-") as td:
        root = Path(td) / "root"
        for rel, data in sorted(kit_bytes.items()):
            put(root, rel, data)
        if loaded:
            merged_claims = dict(native_claims)
            laid_private_lines = []
            for pk in loaded:
                laid_line = dict(pk["line"])
                laid_line["pack"] = {
                    "origin": "private_pack",
                    "pack_id": pk["pack_id"],
                    "pack_sha256": pk["pack_sha256"],
                }
                laid_private_lines.append(laid_line)
            merged_claims["lines"] = list(native_claims["lines"]) + laid_private_lines
            put(root, claims_rel, native(merged_claims))
            served_words = merged_words([native_words] + [pk["words"] for pk in loaded]) if native_words is not None else None
            if served_words is not None:
                put(root, words_rel, native(served_words))
            for pk in loaded:
                gdir = prefix + "/" + pk["group"]
                put(root, gdir + "/RULES.json", native(pk["rules"]))
                put(root, gdir + "/KINDS.maker.json", native(pk["makers"]))
                put(root, gdir + "/KINDS.answers.json", native(pk["answers"]))
            manifest_file = root / "generated-profile.json"
            _kit_tool(root, "tools/profile_folder.py", "manifest", "--repo", root, "--profile", profile, "--out", manifest_file)
            manifest_bytes = manifest_file.read_bytes()
            manifest_file.unlink()
            if served_words is not None:
                validate_served_rules(root, prefix, decode(manifest_bytes), served_words)
            put(root, prefix + "/PROFILE.json", manifest_bytes)

        laid_tmp = Path(td) / "laid"
        _kit_tool(root, "tools/profile_folder.py", "lay", "--repo", root, "--profile", profile,
                  "--served", served, "--out", laid_tmp)
        laid_products = _walk_plain_files(laid_tmp, per_file_limit=64 * LIMIT)
        pinned_manifest_sha = sha(laid_products["MANIFEST.json"])

    publish(out_resolved, laid_products, check=False)
    seal_doc = {
        "schema": LAY_SEAL_SCHEMA,
        "profile": profile,
        "served": served == "yes",
        "kit_manifest_sha256": kit_seal_sha,
        "pinned_manifest_sha256": pinned_manifest_sha,
        "packs": [
            {
                "pack_id": pk["pack_id"],
                "group": pk["group"],
                "obligation": pk["obligation"],
                "pack_sha256": pk["pack_sha256"],
            }
            for pk in loaded
        ],
    }
    if seal_resolved is not None:
        seal_resolved.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=seal_resolved.parent, delete=False) as tf:
            tmp_seal = Path(tf.name)
            tf.write(native(seal_doc))
        try:
            tmp_seal.chmod(0o644)
            os.replace(tmp_seal, seal_resolved)
        finally:
            tmp_seal.unlink(missing_ok=True)
    return seal_doc


LEAN_CHECK_SCHEMA = "assure-core.oppack-lean-check/v1"
LEAN_ALLOWED_AXIOMS = frozenset({"propext", "Classical.choice", "Quot.sound"})
LEAN_DECL_RE = re.compile(r"^(?:def|theorem)\s+([A-Za-z_][A-Za-z0-9_']*)\b")
LEAN_NS_RE = re.compile(r"^namespace\s+([A-Za-z_][A-Za-z0-9_.']*)\s*$")
LEAN_END_RE = re.compile(r"^end\s+([A-Za-z_][A-Za-z0-9_.']*)\s*$")
LEAN_AXIOMS_NONE_RE = re.compile(r"^'([^']+)'\s+does not depend on any axioms\s*$")
LEAN_AXIOMS_LIST_RE = re.compile(r"^'([^']+)'\s+depends on axioms:\s*\[([^\]]*)\]\s*$")


def _extract_lean_declarations(proof_text: str) -> list:
    ns_stack = []
    decls = []
    for raw in proof_text.splitlines():
        line = raw.strip()
        m_ns = LEAN_NS_RE.match(line)
        if m_ns:
            ns_stack.append(m_ns.group(1))
            continue
        m_end = LEAN_END_RE.match(line)
        if m_end and ns_stack and ns_stack[-1] == m_end.group(1):
            ns_stack.pop()
            continue
        m_decl = LEAN_DECL_RE.match(line)
        if m_decl:
            prefix = ".".join(ns_stack)
            name = f"{prefix}.{m_decl.group(1)}" if prefix else m_decl.group(1)
            decls.append(name)
    return decls


def _write_json_atomic(path: Path, doc: dict):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tf:
        tmp = Path(tf.name)
        tf.write(native(doc))
    try:
        tmp.chmod(0o644)
        os.replace(tmp, path)
    finally:
        tmp.unlink(missing_ok=True)


def _regenerate_pack_proof(raw_files: dict, profile: str, group: str) -> bytes:
    kinds = decode(raw_files["KINDS.json"])
    fields(kinds, "makers answers built_makers")
    claims = decode(raw_files["CLAIMS.json"])
    fields(claims, "profile line rules")
    words_bytes = raw_files["WORDS.json"]
    with tempfile.TemporaryDirectory(prefix="oppack-lean-regen-") as td:
        root = Path(td)
        folder = f"kernel/profiles/{profile}/{group}"
        put(root, folder + "/RULES.json", native(claims["rules"]))
        put(root, folder + "/KINDS.maker.json", native(kinds["makers"]))
        put(root, folder + "/KINDS.answers.json", native(kinds["answers"]))
        put(root, folder + "/WORDS.json", words_bytes)
        return native_tool("profile_rules_lean", root / folder)


def _parse_print_axioms(stdout: str, expected_decls: list):
    seen = {}
    for raw in stdout.splitlines():
        line = raw.strip()
        if not line:
            continue
        m_none = LEAN_AXIOMS_NONE_RE.match(line)
        if m_none:
            seen[m_none.group(1)] = []
            continue
        m_list = LEAN_AXIOMS_LIST_RE.match(line)
        if m_list:
            items = [x.strip() for x in m_list.group(2).split(",") if x.strip()]
            seen[m_list.group(1)] = items
    all_axioms = set()
    for d, axs in seen.items():
        for ax in axs:
            if ax not in LEAN_ALLOWED_AXIOMS:
                return sorted(all_axioms | {ax}), "disallowed_axiom"
            all_axioms.add(ax)
    if not expected_decls or any(d not in seen for d in expected_decls):
        return None, "missing_axiom_output"
    return sorted(all_axioms), None


def lean_check(pack_dir: Path, lean_lib: Path, out: Path, *, timeout_secs: int = 60, max_mb: int = 4096,
               lean_bin: str = "lean"):
    t0 = time.monotonic()
    require(type(timeout_secs) is int and timeout_secs > 0, "timeout-secs must be a positive integer")
    require(type(max_mb) is int and max_mb > 0, "max-mb must be a positive integer")
    require(not out.is_symlink(), "report output must not be a symlink")
    out_resolved = out.parent.resolve() / out.name
    require(not _paths_overlap(out_resolved, pack_dir), "report output must not overlap pack directory")
    require(not _paths_overlap(out_resolved, lean_lib), "report output must not overlap lean-lib directory")
    require(lean_lib.exists() and lean_lib.is_dir() and not lean_lib.is_symlink(), "lean-lib must be a plain folder")
    # Walk lean_lib strictly for symlink rejection (without loading large .olean files into RAM)
    for cur, dirs, names in os.walk(lean_lib, followlinks=False):
        cur_p = Path(cur)
        for d in dirs:
            require(not (cur_p / d).is_symlink(), "symlink rejected inside lean-lib")
        for n in names:
            fp = cur_p / n
            require(not fp.is_symlink() and fp.is_file(), "symlink or non-regular file rejected inside lean-lib")

    raw_files = _walk_plain_files(pack_dir, per_file_limit=KIT_FILE_LIMIT)
    expected_files = {
        "OPPACK.json",
        "KINDS.json",
        "CLAIMS.json",
        "WORDS.json",
        "Proof.lean",
        "cases/positive.json",
        "cases/negative.json",
    }
    require(set(raw_files.keys()) == expected_files, "unexpected pack file layout")
    m = decode(raw_files["OPPACK.json"])
    fields(m, "schema stack pack_id group profile obligation inputs premises head term proof_module")
    profile = safe_rel(m["profile"])
    group = m["group"]
    require(plain_name(group), "invalid pack group name")

    canon_lines = sorted(f"{sha(data)}  {rel}\n" for rel, data in raw_files.items())
    pack_sha = sha("".join(canon_lines).encode("ascii"))
    proof_bytes = raw_files["Proof.lean"]
    proof_sha = sha(proof_bytes)

    def finish(ok: bool, refusal_code, term_matches: bool, decls: list, axioms: list):
        elapsed_ms = int((time.monotonic() - t0) * 1000)
        report = {
            "schema": LEAN_CHECK_SCHEMA,
            "ok": ok,
            "refusal_code": refusal_code,
            "pack_sha256": pack_sha,
            "proof_sha256": proof_sha,
            "term_matches_rules": term_matches,
            "declarations": decls,
            "axioms": axioms,
            "elapsed_ms": elapsed_ms,
        }
        _write_json_atomic(out_resolved, report)
        return report

    # CRITICAL RCE GUARD: byte-equality against regenerated rule term BEFORE spawning lean
    expected_proof = _regenerate_pack_proof(raw_files, profile, group)
    if proof_bytes != expected_proof:
        return finish(False, "proof_term_mismatch", False, [], [])

    proof_text = proof_bytes.decode("utf-8")
    decls = _extract_lean_declarations(proof_text)
    if not decls:
        return finish(False, "no_declarations", True, [], [])

    lean_lib_resolved = lean_lib.resolve()
    lean_path_parts = [str(lean_lib_resolved)]
    lean_bin_str = str(lean_bin)
    resolved_bin = lean_bin_str if Path(lean_bin_str).is_absolute() else shutil.which(lean_bin_str)
    if resolved_bin and Path(resolved_bin).exists():
        stdlib_dir = Path(resolved_bin).resolve().parent.parent / "lib" / "lean"
        if stdlib_dir.is_dir() and not stdlib_dir.is_symlink():
            lean_path_parts.append(str(stdlib_dir))
    env = {
        "LEAN_PATH": os.pathsep.join(lean_path_parts),
        "PATH": os.environ.get("PATH", "/usr/bin:/bin"),
    }

    def _limit_mem():
        if sys.platform.startswith("linux"):
            lim = max_mb * 1024 * 1024
            resource.setrlimit(resource.RLIMIT_AS, (lim, lim))

    with tempfile.TemporaryDirectory(prefix="oppack-lean-run-") as td:
        wrapper = Path(td) / "CheckPack.lean"
        suffix = "\n" + "\n".join(f"#print axioms {d}" for d in decls) + "\n"
        wrapper.write_text(proof_text + suffix, encoding="utf-8")
        proc = subprocess.Popen(
            [
                lean_bin_str,
                "-j1",
                "-s8192",
                "-DautoImplicit=false",
                "-DrelaxedAutoImplicit=false",
                "-DwarningAsError=true",
                str(wrapper),
            ],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            env=env,
            cwd=td,
            start_new_session=True,
            preexec_fn=_limit_mem,
        )
        try:
            stdout, stderr = proc.communicate(timeout=timeout_secs)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.communicate()
            return finish(False, "lean_timeout", True, decls, [])

    if proc.returncode != 0:
        diag = (stderr or stdout or "").strip()
        if diag:
            sys.stderr.write(f"oppack lean-check diagnostic: {diag[:1024]}\n")
        return finish(False, "lean_failed", True, decls, [])

    axioms, err_code = _parse_print_axioms(stdout, decls)
    if err_code is not None:
        return finish(False, err_code, True, decls, axioms or [])
    return finish(True, None, True, decls, axioms)


def main(args=None):
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    listing = commands.add_parser("profiles", help="print the profiles a pack can be written for, as JSON")
    listing.add_argument("--repo", type=Path, default=Path.cwd())
    listing.add_argument("--out", type=Path)
    kb = commands.add_parser("kit-build", help="assemble a SHA-256-sealed release kit directory")
    kb.add_argument("--repo", type=Path, default=Path.cwd())
    kb.add_argument("--out", type=Path, required=True)
    lk = commands.add_parser("lay-kit", help="lay a pinned profile from a sealed release kit and external packs")
    lk.add_argument("--kit", type=Path, required=True)
    lk.add_argument("--profile", required=True)
    lk.add_argument("--served", choices=("yes", "no"), default="yes")
    lk.add_argument("--packs-dir", type=Path)
    lk.add_argument("--pack-dir", type=Path, action="append", default=[])
    lk.add_argument("--max-packs", type=int, default=KIT_MAX_PACKS)
    lk.add_argument("--out", type=Path, required=True)
    lk.add_argument("--seal", type=Path)
    lc = commands.add_parser("lean-check", help="validate one pack Proof.lean against prebuilt oleans")
    lc.add_argument("--pack", type=Path, required=True)
    lc.add_argument("--lean-lib", type=Path, required=True)
    lc.add_argument("--out", type=Path, required=True)
    lc.add_argument("--timeout-secs", type=int, default=60)
    lc.add_argument("--max-mb", type=int, default=4096)
    lc.add_argument("--lean-bin", default="lean")
    for name in ("check", "link"):
        sub = commands.add_parser(name)
        sub.add_argument("--repo", type=Path, default=Path.cwd())
        if name == "check":
            sub.add_argument("--base")
            sub.add_argument("--pack", help="contribution owner stack/pack")
            sub.add_argument("--no-lay", action="store_true", help="skip laying touched profiles")
        else:
            sub.add_argument("--out", type=Path, required=True)
            sub.add_argument("--check", action="store_true", help="verify a previously materialized overlay")
    args = parser.parse_args(args)
    if args.command == "kit-build":
        repo = args.repo.resolve(strict=True)
        seal_doc = kit_build(repo, args.out)
        print(f"oppack kit-build: {len(seal_doc['files'])} files, {seal_doc['profile_count']} profiles")
        return 0
    if args.command == "lay-kit":
        seal_doc = lay_kit(
            args.kit,
            args.profile,
            args.served,
            args.out,
            packs_dir=args.packs_dir,
            pack_dirs=args.pack_dir,
            max_packs=args.max_packs,
            seal_out=args.seal,
        )
        print(
            f"oppack lay-kit: profile={seal_doc['profile']} packs={len(seal_doc['packs'])} "
            f"manifest_sha256={seal_doc['pinned_manifest_sha256']}"
        )
        return 0
    if args.command == "lean-check":
        report = lean_check(
            args.pack,
            args.lean_lib,
            args.out,
            timeout_secs=args.timeout_secs,
            max_mb=args.max_mb,
            lean_bin=args.lean_bin,
        )
        if not report["ok"]:
            sys.stderr.write(f"oppack lean-check refused: {report['refusal_code']}\n")
            return 1
        print(
            f"oppack lean-check: ok declarations={len(report['declarations'])} "
            f"axioms={len(report['axioms'])} elapsed_ms={report['elapsed_ms']}"
        )
        return 0
    repo = args.repo.resolve(strict=True)
    if args.command == "profiles":
        doc = native(enumerate_profiles(repo))
        if args.out is None:
            sys.stdout.write(doc.decode("ascii"))
        else:
            args.out.write_bytes(doc)
        return 0
    if args.command == "check":
        if args.base:
            owner_check(repo, args.base, args.pack)
        if args.pack:
            parts = args.pack.split("/")
            require(
                len(parts) == 2
                and all(plain_name(x) for x in parts)
                and at(repo, "packs/" + parts[0] + "/" + parts[1] + ".oppack").is_dir(),
                "unknown contribution owner",
            )
    with tempfile.TemporaryDirectory(prefix="oppack-validate-") as td:
        products = collect(repo, Path(td), lay=args.command == "check" and not args.no_lay)
    if args.command == "link":
        out = args.out.parent.resolve() / args.out.name
        require(
            out != repo and not out.is_relative_to(repo) and not repo.is_relative_to(out),
            "choose a generated output directory outside the source checkout",
        )
        products[SEAL] = native(
            {"schema": "assure-core.oppack-link/v1", "files": {k: sha(v) for k, v in sorted(products.items())}}
        )
        publish(out, products, args.check)
    print(f"oppack {args.command}: {len(products)} verified derived files (native qualification pending)")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (
        ValueError,
        OSError,
        TypeError,
        KeyError,
        AttributeError,
        IndexError,
        RecursionError,
        subprocess.CalledProcessError,
    ) as error:
        sys.exit("oppack refused: " + str(error))
