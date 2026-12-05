"""declaration_rows_check: the well-formedness check of a declaration rows file of the form declaration-schema-rows/1.
Usage: python3 -I -B ci/tools/declaration_rows_check.py --rows ROWS.json --out REPORT.json [--source SOURCE]
Exit 0: no refusal; 1: one or more refusals; 2: setup. Its rows:
ci/spec/declaration_rows/ROWS.json; what it does not establish is in the requirement ci/tools/declaration-rows-check.
A line is the gate's when it begins with the gate's name.
"""

KEYWORDS = [  # name, the one JSON type it applies to (or any); its rank is its place here, from 1
    ("json_type", "any"),
    ("equals", "any"),
    ("member_of", "any"),
    ("has_key", "object"),
    ("keys_within", "object"),
    ("map_names", "object"),
    ("keys_by_value_of", "object"),
    ("null_only_when_equals", "object"),
    ("min_length", "string"),
    ("max_length", "string"),
    ("matches", "string"),
    ("min_items", "array"),
    ("max_items", "array"),
    ("unique_items", "array"),
    ("min_integer", "integer"),
    ("max_integer", "integer"),
    ("max_members", "object"),
    ("items_within_member", "object"),
    ("items_apart", "object"),
    ("nonempty_when_nonempty", "object"),
    ("one_key_of", "object"),
    ("fixed_or_one_list", "any"),
]
PATTERNS = frozenset([
    "digits",
    "dotted_name_16",
    "dotted_name_hyphen_head_16",
    "identifier_128",
    "identifier_64",
    "label_128",
    "label_64",
    "label_plus_64",
    "lower_identifier_32",
    "lower_pair_after_fixed_prefix",
    "name_colon_64",
    "name_dot_hyphen_1_64",
    "name_dot_hyphen_64",
    "python_file_line",
    "qualified_name_hyphen_head",
    "relative_path_256",
    "relative_path_256_line_7",
    "rooted_no_space_256",
    "starts_with_slash",
    "text_colon_line",
    "unrooted_no_backslash",
    "upper_identifier_64",
    "version_range_8",
    "version_text_64",
])

import hashlib
import json
import os
import re
import stat
import sys

NAME = "declaration_rows_check"
FORM = "declaration-schema-rows/1"
REPORT_SCHEMA = "assure-core.declaration-rows-check/v1"
MAX_ROWS = 10000
MAX_AT = 64
MAX_NEST = 256
MAX_NUMERAL = 4300
MAP_NAME_CAP = 64
TYPES = ("null", "boolean", "integer", "string", "array", "object")
MEMBERS = ("schema", "source", "source_sha256", "keywords", "rows", "naming", "awaiting_ruling",
           "ruled_drops", "differences_recorded", "annotations_not_rows")
ITEM, MEMBER = {"every": "item"}, {"every": "member"}
HEX64 = re.compile(r"[0-9a-f]{64}")
CLASS = re.compile(r"[A-Z]+(?:-[A-Z]+)*")

KW_NAMES = [n for n, _ in KEYWORDS]
APPLIES = dict(KEYWORDS)
RANK = {n: i + 1 for i, n in enumerate(KW_NAMES)}
(K_TYPE, K_EQ, K_ONEOF, K_HAS, K_WITHIN, K_MAP, K_TAGGED, K_NULLWHEN, K_MINLEN, K_MAXLEN, K_PAT,
 K_MINITEMS, K_MAXITEMS, K_UNIQUE, K_MININT, K_MAXINT, K_MAXMEM,
 K_ITEMSWITHIN, K_APART, K_NONEMPTYWHEN, K_ONEKEY, K_FIXEDORLIST) = KW_NAMES
# a rows file's own keywords list: the first seventeen names or all of them, in this order; a row's keyword is a
# name of the file's own list (of the first seventeen where the file's list is neither)
# (two lists and not one: the rows files that stood before the last five names were added list seventeen, and are
# read as they stand)
KW_LISTS = (KW_NAMES[:17], KW_NAMES)
NAME_CARRIERS = (K_WITHIN, K_MAP, K_TAGGED)
PAIRS = ((K_MINLEN, K_MAXLEN), (K_MININT, K_MAXINT), (K_MINITEMS, K_MAXITEMS))

RULES = ["read-not-utf8", "read-not-json", "read-repeated-name", "read-float", "read-lone-surrogate",
         "read-too-deep", "read-integer-too-long", "form-malformed", "keywords-list", "row-malformed",
         "keyword-unknown", "pattern-unknown", "literal-malformed", "key-by-prefix", "key-named-at-unresolved",
         "name-holds-star", "awaiting-ruling", "place-without-type", "type-not-admitted", "rows-collide",
         "member-step-twice", "member-step-not-under-map", "member-name-twice", "map-names-not-64",
         "map-without-count", "map-count-open", "map-without-member-rows", "map-also-closed",
         "object-neither-closed-nor-map", "tag-values-not-held", "tag-not-required", "table-entry-unsatisfiable",
         "matches-beside-equals", "naming-under-member-step", "naming-not-an-array", "naming-member-not-written",
         "least-above-greatest"]
PLAIN_TEXT_RULE, NOT_PLAIN_TEXT = "name-not-plain-text", re.compile(r"[\x00-\x1f\x7f-\x9f\u2028\u2029\ud800-\udfff]")
RULES.append(PLAIN_TEXT_RULE)
RULE_NO = {r: i + 1 for i, r in enumerate(RULES)}


class Setup(Exception):
    pass


class ReadFault(Exception):
    def __init__(self, rule):
        super().__init__(rule)
        self.rule = rule


class Fault(Exception):
    def __init__(self, rule, path):
        super().__init__(rule)
        self.rule, self.path = rule, path


class Stream(Exception):
    pass


def esc(text):
    out = []
    for c in text:
        n = ord(c)
        if c == "\\":
            out.append("\\\\")
        elif 0x20 <= n < 0x7F:
            out.append(c)
        elif n < 0x100:
            out.append("\\x%02x" % n)
        elif n <= 0xFFFF:
            out.append("\\u%04x" % n)
        else:
            out.append("\\U%08x" % n)
    return "".join(out)


def esc_arg(arg):
    raw = os.fsencode(arg)
    text = raw.decode("utf-8", "surrogateescape")
    return "".join("\\x%02x" % (ord(c) - 0xDC00) if 0xDC80 <= ord(c) <= 0xDCFF else esc(c) for c in text)


def say(line):
    data = (NAME + ": " + line + "\n").encode("ascii")
    try:
        while data:
            n = os.write(1, data)
            if n <= 0:
                raise Stream()
            data = data[n:]
    except OSError:
        raise Stream() from None


def parse_args(argv):
    got = {}
    i = 0
    while i < len(argv):
        a = argv[i]
        if a not in ("--rows", "--out", "--source"):
            raise Setup("an argument other than --rows, --out and --source: " + esc_arg(a))
        if a in got:
            raise Setup(a + " given twice")
        if i + 1 >= len(argv):
            raise Setup(a + " without its value")
        got[a] = argv[i + 1]
        i += 2
    for a in ("--rows", "--out"):
        if a not in got:
            raise Setup("usage: --rows ROWS.json --out REPORT.json [--source SOURCE]; " + a + " missing")
    return got["--rows"], got["--out"], got.get("--source")


def read_file(path, flag):
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
    except OSError as e:
        raise Setup(flag + " is not a readable file: " + esc_arg(path) + " (" + (e.strerror or type(e).__name__) + ")")
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise Setup(flag + " is not a regular file: " + esc_arg(path))
        with os.fdopen(fd, "rb", closefd=False) as f:
            return f.read()
    except OSError as e:
        raise Setup(flag + " is not a readable file: " + esc_arg(path) + " (" + (e.strerror or type(e).__name__) + ")")
    finally:
        os.close(fd)


def same_file(a, b):
    if a == b or os.path.realpath(a) == os.path.realpath(b):
        return True
    try:
        return os.path.samefile(a, b)
    except OSError:
        return False


def _pairs(pairs):
    seen = set()
    for k, _ in pairs:
        if k in seen:
            raise ReadFault("read-repeated-name")
        seen.add(k)
    return dict(pairs)


def _float(_s):
    raise ReadFault("read-float")


def _constant(_s):
    raise ReadFault("read-not-json")


def _int(s):
    if len(s) > MAX_NUMERAL:
        raise ReadFault("read-integer-too-long")
    try:
        return int(s)
    except ValueError:
        raise ReadFault("read-integer-too-long") from None


def _has_surrogate(s):
    return any(0xD800 <= ord(c) <= 0xDFFF for c in s)


def read_json(data):
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise ReadFault("read-not-utf8") from None
    try:
        doc = json.loads(text, object_pairs_hook=_pairs, parse_float=_float, parse_constant=_constant,
                         parse_int=_int)
    except RecursionError:
        raise ReadFault("read-too-deep") from None
    except json.JSONDecodeError:
        raise ReadFault("read-not-json") from None
    stack = [(doc, 0)]
    while stack:
        v, depth = stack.pop()
        if isinstance(v, (dict, list)):
            depth += 1
            if depth > MAX_NEST:
                raise ReadFault("read-too-deep")
            if isinstance(v, dict):
                for k, x in v.items():
                    if _has_surrogate(k):
                        raise ReadFault("read-lone-surrogate")
                    stack.append((x, depth))
            else:
                stack.extend((x, depth) for x in v)
        elif isinstance(v, str) and _has_surrogate(v):
            raise ReadFault("read-lone-surrogate")
    return doc


def is_int(v):
    return isinstance(v, int) and not isinstance(v, bool)


def is_nat(v):
    return is_int(v) and v >= 0


def canon(v):
    return json.dumps(v, sort_keys=True, ensure_ascii=False, separators=(",", ":"))


def distinct(xs):
    keys = [canon(x) for x in xs]
    return len(set(keys)) == len(keys)


def type_of(v):
    if v is None:
        return "null"
    if isinstance(v, bool):
        return "boolean"
    if is_int(v):
        return "integer"
    if isinstance(v, str):
        return "string"
    if isinstance(v, list):
        return "array"
    return "object"


def is_hex64(v):
    return isinstance(v, str) and HEX64.fullmatch(v) is not None


def nonempty_str(v):
    return isinstance(v, str) and v != ""


class Names:
    def __init__(self, doc, source_bytes):
        self.source = doc.get("source")
        self.lines = None
        if source_bytes is not None and hashlib.sha256(source_bytes).hexdigest() == doc.get("source_sha256"):
            try:
                self.lines = source_bytes.decode("utf-8").split("\n")
            except UnicodeDecodeError:
                self.lines = None

    def shape(self, v):
        if isinstance(v, str):
            return True
        if isinstance(v, dict) and len(v) == 1:
            (k, x), = v.items()
            return k in ("key_named_at", "prefix") and isinstance(x, str)
        return False

    def resolve(self, v, where):
        if isinstance(v, str):
            name = v
        elif "prefix" in v:
            raise Fault("key-by-prefix", where)
        else:
            name = self.named_at(v["key_named_at"])
            if name is None:
                raise Fault("key-named-at-unresolved", where)
        if "*" in name:
            raise Fault("name-holds-star", where)
        if NOT_PLAIN_TEXT.search(name):
            raise Fault(PLAIN_TEXT_RULE, where)
        return name

    def named_at(self, ref):
        src, sep, line = ref.rpartition(":")
        if not sep or src != self.source or self.lines is None or not re.fullmatch(r"[1-9][0-9]{0,8}", line):
            return None
        n = int(line)
        if n > len(self.lines):
            return None
        text = self.lines[n - 1].lstrip(" \t")
        if not text.startswith('"'):
            return None
        try:
            name, end = json.JSONDecoder().raw_decode(text)
        except ValueError:
            return None
        if not isinstance(name, str) or text[end:end + 1] != ":":
            return None
        return name


def at_shape(at, names):
    if not isinstance(at, list):
        return False
    return all(s == ITEM or s == MEMBER or names.shape(s) for s in at)


def names_list(v, names):
    return isinstance(v, list) and all(names.shape(x) for x in v)


def literal_shape(kw, lit, names):
    if kw == K_TYPE:
        return isinstance(lit, list) and lit != [] and all(t in TYPES for t in lit if isinstance(t, str)) \
            and all(isinstance(t, str) for t in lit) and distinct(lit)
    if kw == K_EQ:
        return True
    if kw == K_ONEOF:
        return isinstance(lit, list) and lit != [] and distinct(lit)
    if kw == K_HAS:
        return names.shape(lit)
    if kw == K_WITHIN:
        return names_list(lit, names)
    if kw in (K_MAP, K_MINLEN, K_MAXLEN, K_MINITEMS, K_MAXITEMS):
        return is_nat(lit)
    if kw in (K_MININT, K_MAXINT):
        return is_int(lit)
    if kw == K_UNIQUE:
        return lit is True
    if kw == K_PAT:
        return isinstance(lit, str)
    if kw == K_TAGGED:
        if not (isinstance(lit, dict) and set(lit) == {"tag", "table"} and names.shape(lit["tag"])):
            return False
        t = lit["table"]
        if not (isinstance(t, dict) and t):
            return False
        return all(isinstance(e, dict) and set(e) == {"required", "admitted"}
                   and names_list(e["required"], names) and names_list(e["admitted"], names) for e in t.values())
    if kw == K_NULLWHEN:
        return isinstance(lit, dict) and set(lit) == {"member", "when", "equals"} \
            and names.shape(lit["member"]) and names.shape(lit["when"])
    if kw == K_MAXMEM:
        return is_nat(lit) or lit == "OPEN"
    if kw == K_ITEMSWITHIN:
        return isinstance(lit, list) and all(isinstance(e, dict) and "list" in e and "of" in e
                                             and names.shape(e["list"]) and names.shape(e["of"]) for e in lit)
    if kw == K_APART:
        return isinstance(lit, dict) and "list" in lit and "within" in lit and "apart" in lit \
            and names.shape(lit["list"]) and names.shape(lit["within"]) and names_list(lit["apart"], names)
    if kw == K_NONEMPTYWHEN:
        return isinstance(lit, dict) and "member" in lit and "when" in lit \
            and names.shape(lit["member"]) and names.shape(lit["when"])
    if kw == K_ONEKEY:
        return names_list(lit, names) and len(lit) >= 2
    if kw == K_FIXEDORLIST:
        return isinstance(lit, dict) and set(lit) == {"fixed", "member", "min", "max"} \
            and isinstance(lit["fixed"], str) and names.shape(lit["member"]) and is_nat(lit["min"]) \
            and is_nat(lit["max"]) and lit["min"] <= lit["max"]
    return False


def resolve_list(xs, names, where):
    out = [names.resolve(x, where) for x in xs]
    if len(set(out)) != len(out):
        raise Fault("literal-malformed", where)
    return out


def resolve_literal(kw, lit, names, where):
    if kw in (K_HAS,):
        return names.resolve(lit, where)
    if kw == K_WITHIN:
        return resolve_list(lit, names, where)
    if kw == K_TAGGED:
        tag = names.resolve(lit["tag"], where)
        table = {}
        for v, e in lit["table"].items():
            table[v] = (resolve_list(e["required"], names, where), resolve_list(e["admitted"], names, where))
        return {"tag": tag, "table": table}
    if kw == K_NULLWHEN:
        return {"member": names.resolve(lit["member"], where), "when": names.resolve(lit["when"], where),
                "equals": lit["equals"]}
    if kw == K_ITEMSWITHIN:
        lists = resolve_list([e["list"] for e in lit], names, where)
        return [{"list": a, "of": names.resolve(e["of"], where)} for a, e in zip(lists, lit)]
    if kw == K_APART:
        return {"list": names.resolve(lit["list"], where), "within": names.resolve(lit["within"], where),
                "apart": [names.resolve(b, where) for b in lit["apart"]]}
    if kw == K_NONEMPTYWHEN:
        return {"member": names.resolve(lit["member"], where), "when": names.resolve(lit["when"], where)}
    if kw == K_ONEKEY:
        return resolve_list(lit, names, where)
    if kw == K_FIXEDORLIST:
        return {"fixed": lit["fixed"], "member": names.resolve(lit["member"], where), "min": lit["min"],
                "max": lit["max"]}
    return lit


def resolve_at(at, names, where):
    out = []
    for s in at:
        if s == ITEM:
            out.append(("i",))
        elif s == MEMBER:
            out.append(("m",))
        else:
            out.append(("n", names.resolve(s, where)))
    return tuple(out)


def ptr(place):
    if not place:
        return "/"
    return "".join("/" + (s[1] if s[0] == "n" else "[]" if s[0] == "i" else "*") for s in place)


def judge_form(doc, names):
    faults = []
    if not isinstance(doc, dict):
        raise Fault("form-malformed", "/")
    if set(doc) != set(MEMBERS):
        raise Fault("form-malformed", "/")
    ok = (doc["schema"] == FORM and nonempty_str(doc["source"]) and is_hex64(doc["source_sha256"])
          and isinstance(doc["keywords"], list) and isinstance(doc["rows"], list)
          and isinstance(doc["naming"], list) and isinstance(doc["awaiting_ruling"], list)
          and all(isinstance(x, dict) for x in doc["awaiting_ruling"])
          and isinstance(doc["ruled_drops"], list) and isinstance(doc["differences_recorded"], list)
          and isinstance(doc["annotations_not_rows"], list)
          and all(nonempty_str(x) for x in doc["annotations_not_rows"]))
    if not ok or len(doc["rows"]) > MAX_ROWS:
        raise Fault("form-malformed", "/")
    for d in doc["ruled_drops"]:
        if not (isinstance(d, dict) and set(d) == {"at", "dropped", "ruling_sha256", "class"}
                and at_shape(d["at"], names) and len(d["at"]) <= MAX_AT and nonempty_str(d["dropped"])
                and is_hex64(d["ruling_sha256"]) and isinstance(d["class"], str) and CLASS.fullmatch(d["class"])):
            raise Fault("form-malformed", "/")
    for d in doc["differences_recorded"]:
        if not (isinstance(d, dict) and set(d) == {"class", "at", "what"} and isinstance(d["class"], str)
                and CLASS.fullmatch(d["class"]) and at_shape(d["at"], names) and len(d["at"]) <= MAX_AT
                and nonempty_str(d["what"])):
            raise Fault("form-malformed", "/")
    for d in doc["naming"]:
        if not (isinstance(d, dict) and set(d) == {"naming_at", "members"} and at_shape(d["naming_at"], names)
                and len(d["naming_at"]) <= MAX_AT and isinstance(d["members"], list) and d["members"] != []
                and names_list(d["members"], names)):
            raise Fault("form-malformed", "/")
    for r in doc["rows"]:
        if isinstance(r, dict) and isinstance(r.get("at"), list) and len(r["at"]) > MAX_AT:
            raise Fault("form-malformed", "/")
    own = next((k for k in KW_LISTS if doc["keywords"] == k), None)
    if own is None:
        faults.append(("keywords-list", "keywords"))
        own = KW_LISTS[0]
    rows = []
    for i, r in enumerate(doc["rows"]):
        where = f"rows[{i}]"
        try:
            if not (isinstance(r, dict) and set(r) == {"at", "keyword", "literal", "from"}
                    and at_shape(r["at"], names) and isinstance(r["keyword"], str) and nonempty_str(r["from"])):
                raise Fault("row-malformed", where)
            kw = r["keyword"]
            if kw not in own:
                raise Fault("keyword-unknown", where)
            if not literal_shape(kw, r["literal"], names):
                raise Fault("literal-malformed", where)
            if kw == K_PAT and r["literal"] not in PATTERNS:
                raise Fault("pattern-unknown", where)
            at = resolve_at(r["at"], names, where)
            lit = resolve_literal(kw, r["literal"], names, where)
            rows.append((i, at, kw, lit))
        except Fault as f:
            faults.append((f.rule, f.path))
    naming = []
    seen = set()
    for i, d in enumerate(doc["naming"]):
        where = f"naming[{i}]"
        try:
            at = resolve_at(d["naming_at"], names, where)
            members = resolve_list(d["members"], names, where)
            if at in seen:
                raise Fault("form-malformed", "/")
            seen.add(at)
            naming.append((i, at, members))
        except Fault as f:
            faults.append((f.rule, f.path))
    for part in ("ruled_drops", "differences_recorded"):
        for i, d in enumerate(doc[part]):
            try:
                resolve_at(d["at"], names, f"{part}[{i}]")
            except Fault as f:
                faults.append((f.rule, f.path))
    return faults, rows, naming


def judge_steps(rows):
    faults = []
    maps = {at for _, at, kw, _ in rows if kw == K_MAP}
    for i, at, kw, _ in rows:
        where = f"rows[{i}]"
        ms = [k for k, s in enumerate(at) if s[0] == "m"]
        if len(ms) > 1:
            faults.append(("member-step-twice", where))
        elif ms and at[:ms[0]] not in maps:
            faults.append(("member-step-not-under-map", where))
        elif ms and kw in NAME_CARRIERS:
            faults.append(("member-name-twice", where))
    return faults


def judge_together(doc, rows, naming):
    faults = []
    add = faults.append
    at_place = {}
    for i, at, kw, lit in rows:
        at_place.setdefault(at, []).append((i, kw, lit))

    def first(place, kw):
        for _, k, lit in at_place.get(place, []):
            if k == kw:
                return lit
        return None

    def has(place, kw):
        return any(k == kw for _, k, _ in at_place.get(place, []))

    places = set(at_place)
    for at in list(at_place):
        for n in range(len(at)):
            places.add(at[:n])
    for p in sorted(places, key=ptr):
        types = first(p, K_TYPE)
        if types is None:
            add(("place-without-type", ptr(p)))
            continue
        need = set()
        for _, kw, lit in at_place.get(p, []):
            if APPLIES[kw] in TYPES:
                need.add(APPLIES[kw])
            if kw == K_EQ:
                need.add(type_of(lit))
            if kw == K_ONEOF:
                ts = {type_of(x) for x in lit}
                if len(ts) == 1:
                    need |= ts
        for q in places:
            if len(q) == len(p) + 1 and q[:len(p)] == p:
                need.add("array" if q[-1][0] == "i" else "object")
        if not need <= set(types):
            add(("type-not-admitted", ptr(p)))
        if "object" in types and not has(p, K_WITHIN) and not has(p, K_MAP):
            add(("object-neither-closed-nor-map", ptr(p)))
    seen = set()
    for i, at, kw, lit in rows:
        key = (at, kw, lit if kw == K_HAS else None)
        if key in seen:
            add(("rows-collide", f"rows[{i}]"))
        seen.add(key)
        if kw == K_MAP and lit != MAP_NAME_CAP:
            add(("map-names-not-64", f"rows[{i}]"))
        if kw == K_MAXMEM and lit == "OPEN":
            add(("map-count-open", f"rows[{i}]"))
        if kw == K_PAT and has(at, K_EQ):
            add(("matches-beside-equals", f"rows[{i}]"))
        if kw == K_TAGGED:
            tag, table = lit["tag"], lit["table"]
            held = first(at + (("n", tag),), K_ONEOF)
            if held is None or sorted(canon(x) for x in held) != sorted(canon(v) for v in table):
                add(("tag-values-not-held", ptr(at)))
            if not any(k == K_HAS and x == tag for _, k, x in at_place.get(at, [])):
                add(("tag-not-required", ptr(at)))
            for v, (req, adm) in table.items():
                if tag not in adm or not set(req) <= set(adm):
                    add(("table-entry-unsatisfiable", f"rows[{i}].table.{v}"))
    for p in at_place:
        if not has(p, K_MAP):
            continue
        if not has(p, K_MAXMEM):
            add(("map-without-count", ptr(p)))
        under = [q for q in at_place if len(q) > len(p) and q[:len(p)] == p]
        if not any(q[len(p)][0] == "m" for q in under):
            add(("map-without-member-rows", ptr(p)))
        if has(p, K_HAS) or has(p, K_WITHIN) or any(q[len(p)][0] in ("n", "i") for q in under):
            add(("map-also-closed", ptr(p)))
    for i, at, members in naming:
        where = f"naming[{i}]"
        types = first(at, K_TYPE)
        item = at + (("i",),)
        if any(s[0] == "m" for s in at):
            add(("naming-under-member-step", where))
        elif types is None or "array" not in types or not set(types) <= {"array", "null"}:
            add(("naming-not-an-array", where))
        elif not all(any(k == K_HAS and x == m for _, k, x in at_place.get(item, [])) for m in members):
            add(("naming-member-not-written", where))
    for p in at_place:
        for lo, hi in PAIRS:
            a, b = first(p, lo), first(p, hi)
            if a is not None and b is not None and a > b:
                add(("least-above-greatest", ptr(p)))
    return faults


def judge(data, source_bytes):
    try:
        doc = read_json(data)
    except ReadFault as f:
        return 0, [(f.rule, "/")]
    nrows = len(doc["rows"]) if isinstance(doc, dict) and isinstance(doc.get("rows"), list) else 0
    if isinstance(doc, dict) and isinstance(doc.get("awaiting_ruling"), list) and doc["awaiting_ruling"]:
        return nrows, [("awaiting-ruling", f"awaiting_ruling[{i}]") for i in range(len(doc["awaiting_ruling"]))]
    names = Names(doc if isinstance(doc, dict) else {}, source_bytes)
    try:
        faults, rows, naming = judge_form(doc, names)
    except Fault as f:
        return nrows, [(f.rule, f.path)]
    if faults:
        return nrows, faults
    faults = judge_steps(rows)
    if faults:
        return nrows, faults
    return nrows, judge_together(doc, rows, naming)


PLACED = []


def write_report(out_path, text):
    folder = os.path.dirname(out_path) or "."
    tmp = os.path.join(folder, "." + os.path.basename(out_path) + ".%d.tmp" % os.getpid())
    made = False
    try:
        fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
        made = True
        with os.fdopen(fd, "wb") as f:
            f.write(text.encode("utf-8"))
        st = os.stat(tmp)
        os.replace(tmp, out_path)
        made = False
        PLACED.append((out_path, st.st_dev, st.st_ino))
    except (OSError, UnicodeError) as e:
        if made:
            try:
                os.unlink(tmp)
            except OSError:
                pass
        raise Setup("the report cannot be written: " + esc_arg(out_path) + " ("
                    + (getattr(e, "strerror", None) or type(e).__name__) + ")") from None


def unplace():
    for path, dev, ino in PLACED:
        try:
            st = os.stat(path)
            if (st.st_dev, st.st_ino) == (dev, ino):
                os.unlink(path)
        except OSError:
            pass
    PLACED.clear()


def main(argv):
    rows_path, out_path, source_path = parse_args(argv)
    for flag, given in (("--rows", rows_path), ("--source", source_path)):
        if given is not None and same_file(out_path, given):
            raise Setup("--out names the file given with " + flag + ": " + esc_arg(out_path))
    try:
        if not stat.S_ISREG(os.lstat(out_path).st_mode):
            raise Setup("--out is not a regular file: " + esc_arg(out_path))
    except OSError:
        pass
    data = read_file(rows_path, "--rows")
    source_bytes = read_file(source_path, "--source") if source_path is not None else None
    nrows, faults = judge(data, source_bytes)
    pairs = sorted(set(faults), key=lambda p: (RULE_NO[p[0]], p[1]))
    shown = esc_arg(rows_path)
    report = {"schema": REPORT_SCHEMA, "rows_sha256": hashlib.sha256(data).hexdigest(), "rows": nrows,
              "count": len(pairs),
              "refused": [{"tool": NAME, "file": shown if _has_surrogate(rows_path) else rows_path, "rule": r, "path": p} for r, p in pairs]}
    write_report(out_path, json.dumps(report, indent=1, sort_keys=True, ensure_ascii=False) + "\n")
    for r, p in pairs:
        say(f"{shown}: REFUSED {r} {esc(p)}")
    say(f"{shown}: {nrows} rows, {len(pairs)} refused")
    return 1 if pairs else 0


def run(argv):
    try:
        os.fstat(1)
    except OSError:
        return 2
    try:
        return main(argv)
    except Stream:
        unplace()
        return 2
    except Setup as e:
        line = "setup: " + str(e)
    except BaseException as e:
        line = "setup: an internal fault of the tool: " + type(e).__name__
    unplace()
    try:
        say(line)
    except Stream:
        pass
    return 2


if __name__ == "__main__":
    os._exit(run(sys.argv[1:]))
