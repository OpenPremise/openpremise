#!/usr/bin/env python3
"""Check, list and apply the input roads of the pack stacks.

An input road says, as data, how the files of a repository reach the program that makes a stack's facts: which
files form which units of which kind, under which role name, in which byte form, and which collector reads them.
A stack has at most one road, at kernel/roads/<stack>.json, schema openpremise.input-road/v1. A road is added in its
own change, after the stack's first pack; a stack without one is listed as having no road. tools/INPUT-ROAD.md
describes the format in plain words, and what a consumer still has to do.

Run by path: python3 -I -B tools/input_road.py VERB ...

  check --repo R [--out F]
      Every road names a pack stack, and no stack has two. A road's collector name and sha256 are the pin every pack
      of the stack carries for each of its inputs in KINDS.json built_makers; its fact kinds are the union of the
      packs' OPPACK.json inputs. A road whose collector has the kernel's identity (the name and sha256 that
      kernel/src/pqc_collect.rs gives its own collector) runs as the kernel's pqc-check subcommand, and then every kind
      is one the kernel's binding table names for the same profile, the kernel's whole kind list and fact kind list
      for the profile are declared, and the byte form, syntax-tool use, role names, size caps, role limit and argument
      templates are the kernel's. A road whose collector is a program in the tree pins that file's bytes. Every
      selector pattern passes the matching-work rule (see Selector patterns below). Stacks with no road are listed.
      Exit 0 when nothing is faulted, 1 when anything is, 2 when the tree cannot be read.
  catalog --repo R [--out F]
      Per pack stack: profile, packs, obligations and fact kinds read from its packs, a summary of its road, whether
      a consumer can bind it (yes or no, with one reason word), and the same per pack. Exit 0, or 2 when the tree
      cannot be read. check and catalog need a source checkout: a release kit carries the roads and this tool but
      not the packs or the kernel source.
  resolve --repo R --tree DIR [--out F] [--max-entries N] [--max-files N] [--max-depth N] [--max-total-bytes N]
          [--max-file-bytes N] [--max-formed-bytes N]
      The reference selection: which files of DIR form which units of which kind for which stack, and the sha256 of
      the exact bytes each unit hands its collector. Deterministic. Bounded: directory entries of every type, regular
      files, depth, bytes read, bytes of one file, and bytes hashed into units; passing a bound refuses the run. No
      symbolic link is followed. Files left unread are listed under `skipped`; a unit that would have carried one is
      marked `incomplete`; a file whose selection could not be decided is listed under `undecided`. Reads only
      kernel/roads under R, so it runs from a release kit. Exit 0, or 2 when a bound is passed, a road does not
      parse, or the tree cannot be read.
  kit-members --repo R
      Runs check; prints the JSON list of the files a release kit carries for the roads (the roads, this tool, and
      every program a road names). Exit as check.

Selector patterns. Matching work is bounded by the pattern's form. A pattern is a Python regular expression read
without regard to case, of at most 512 characters, built only from literals, character classes, groups, alternation
and repeats. No repeat holds another repeat; a bounded repeat repeats at most 64 times. An unbounded repeat repeats
one character class. It is atomic (inside (?>...)) and directly follows literal characters it cannot match, so the
runs it scans after different starts never overlap; or else it cannot match a line feed (a line-scanning repeat). A
pattern holds at most one line-scanning repeat, and no atomic repeat that can match a line feed comes after it. Every
other choice the matcher can make is counted: parts in sequence multiply their counts, an alternation adds the counts
of its alternatives, a bounded repeat from m to n times adds its part's count raised to each power from m to n (so
`?` on one character counts 2, and {m,n} on one character counts n-m+1), and an atomic group that is not one repeated
class counts as its contents. The count may not pass MAX_WAYS (64): from one place the matcher follows at most 64
ways, and each way scans at most one line with the line-scanning repeat. A pattern with a line-scanning repeat is
applied to a file only when the squares of the lengths of the file's lines longer than MAX_LINE (2048) characters add
up to at most LONG_LINE_BUDGET (2**28, one line of 16,384 characters); otherwise the selection is undecided and the
file is listed. So the work of one pattern on one file is at most a factor fixed by the pattern times the file's
length times MAX_LINE, plus the same factor times LONG_LINE_BUDGET.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass
import hashlib
import json
import os
from pathlib import Path
import posixpath
import re
import re._constants as sre
import re._parser as sre_parse
import stat
import struct
import sys

SCHEMA = "openpremise.input-road/v1"
CHECK_SCHEMA = "openpremise.input-road.check/v1"
CATALOG_SCHEMA = "openpremise.input-road.catalog/v1"
SELECTION_SCHEMA = "openpremise.input-road.selection/v1"
ROADS = "kernel/roads"
PACKS = "packs"
COLLECTOR_SOURCE = "kernel/src/pqc_collect.rs"
TOOL = "tools/input_road.py"

TOP_KEYS = ("schema", "stack", "profile", "fact_kinds", "collector", "units", "groups", "limits", "not_derivable")
COLLECTOR_KEYS = ("name", "sha256", "facts", "program", "argv", "stdin", "snapshot")
SNAPSHOT_KEYS = ("path", "sha256", "argv")
UNIT_KEYS = ("kind", "role", "select", "max_bytes", "companions", "snapshot")
SELECTOR_KEYS = ("names", "exclude_names", "name_prefixes", "suffixes", "all_of", "none_of")
COMPANION_KEYS = ("role", "sibling")
GROUP_KEYS = ("kind", "roles", "triggers", "max_bytes")
LIMIT_KEYS = ("max_roles",)

FACTS_MODES = ("kernel_subcommand", "facts_file")
STDIN_FORMS = ("raw", "framed-roles")
# Why a road cannot be stated from the tree's own data. A closed list: a new word is a change to this tool.
NOT_DERIVABLE = (
    # The stack's collector program is not written yet. The sha256 the packs pin is then the digest of the document
    # that binds the stack's fact kinds, not of a program; the road can name a program only after the packs pin that
    # program's bytes.
    "collector_not_written",
    "file_roles_not_stated_in_tree",           # the tree names no rule for which file fills which collector input
    "observed_service_not_repository_files",   # the inputs are observed from a running service, not read from files
)
KERNEL_PLACES = frozenset({"kind", "pinned", "out"})
SNAPSHOT_PLACES = frozenset({"python", "snapshot"})
PROGRAM_PLACES = frozenset({"program", "kind", "out"})
# The one argument form of the kernel's pqc-check subcommand and of its syntax tool (kernel/src/check.rs pqc_run).
KERNEL_ARGV = ("pqc-check", "--kind", "{kind}", "--pinned", "{pinned}", "--out", "{out}")
KERNEL_SNAPSHOT_ARGV = ("--python", "{python}", "--snapshot", "{snapshot}")

STACK = re.compile(r"[a-z][a-z0-9]*(?:-[a-z0-9]+)*")
PROFILE = re.compile(r"[a-z0-9][a-z0-9-]{0,63}(?:/[a-z0-9][a-z0-9-]{0,63})?")
KIND = re.compile(r"[a-z0-9][a-z0-9-]{0,63}")
FACT_KIND = re.compile(r"[a-z][a-z0-9]{0,7}\.[a-z][a-z0-9_]{0,63}")
SHA = re.compile(r"[0-9a-f]{64}")
FILE_NAME = re.compile(r"[A-Za-z0-9_][A-Za-z0-9._-]{0,127}")
FOLDED_NAME = re.compile(r"[a-z0-9_][a-z0-9._-]{0,127}")
SUFFIX = re.compile(r"\.[a-z0-9][a-z0-9.]{0,15}")
PLACE = re.compile(r"\{([a-z]+)\}")
REL_TOOL = re.compile(r"tools/[a-z0-9_]+\.py")
REL_PROGRAM = re.compile(r"[a-z0-9_][a-z0-9_.-]{0,63}(?:/[a-z0-9_][a-z0-9_.-]{0,63}){0,15}")
PRINTABLE = re.compile(r"[\x20-\x7e]*")

MAX_REGEX = 512
MAX_LIST = 64
MAX_BOUNDED_REPEAT = 64
MAX_WAYS = 64
MAX_LINE = 2048
LONG_LINE_BUDGET = 1 << 28
MAX_ROAD_BYTES = 262144
MAX_UNIT_BYTES = 16 * 1024 * 1024
MAX_ROLES = 64
MAX_KERNEL_SOURCE = 4 * 1024 * 1024
MAX_PROGRAM_BYTES = 32 * 1024 * 1024


class Fault(ValueError):
    """A road or tree fact that refuses, with its reason word."""

    def __init__(self, word: str, detail: str) -> None:
        super().__init__(word + ": " + detail)
        self.word = word
        self.detail = detail


class Setup(ValueError):
    """The tree or an argument cannot be read at all."""


# ---------------------------------------------------------------------------------------------------------------------
# Selector patterns and the matching-work rule

SINGLE = frozenset({sre.LITERAL, sre.NOT_LITERAL, sre.ANY, sre.IN})
REPEATS = frozenset({sre.MAX_REPEAT, sre.MIN_REPEAT, sre.POSSESSIVE_REPEAT})
CATEGORY_TEXT: dict[object, str] = {
    sre.CATEGORY_DIGIT: r"\d", sre.CATEGORY_NOT_DIGIT: r"\D", sre.CATEGORY_SPACE: r"\s",
    sre.CATEGORY_NOT_SPACE: r"\S", sre.CATEGORY_WORD: r"\w", sre.CATEGORY_NOT_WORD: r"\W",
}


def items_of(sub: object) -> list[tuple[object, object]]:
    data = getattr(sub, "data", None)
    if not isinstance(data, list):
        raise Fault("bad_regex", "a pattern part did not parse")
    out: list[tuple[object, object]] = []
    for item in data:
        if not (isinstance(item, tuple) and len(item) == 2):
            raise Fault("bad_regex", "a pattern part did not parse")
        out.append((item[0], item[1]))
    return out


def char_matches(op: object, av: object, ch: str) -> bool:
    """Whether one single-character pattern item can match ch, read without regard to case."""
    cases = {ch, ch.lower(), ch.upper()}
    if op is sre.LITERAL and isinstance(av, int):
        return chr(av) in cases or chr(av).lower() in cases
    if op is sre.NOT_LITERAL and isinstance(av, int):
        return not (chr(av) in cases or chr(av).lower() in cases)
    if op is sre.ANY:
        return ch != "\n"
    if op is sre.IN and isinstance(av, list):
        negate = False
        hit = False
        for member in av:
            if not (isinstance(member, tuple) and len(member) == 2):
                raise Fault("bad_regex", "a character class did not parse")
            mop, mav = member
            if mop is sre.NEGATE:
                negate = True
            elif mop is sre.LITERAL and isinstance(mav, int):
                hit = hit or chr(mav) in cases or chr(mav).lower() in cases
            elif mop is sre.RANGE and isinstance(mav, tuple) and len(mav) == 2:
                low, high = mav
                if isinstance(low, int) and isinstance(high, int):
                    hit = hit or any(low <= ord(c) <= high for c in cases)
            elif mop is sre.CATEGORY and mav in CATEGORY_TEXT:
                hit = hit or re.fullmatch(CATEGORY_TEXT[mav], ch) is not None
            else:
                raise Fault("bad_regex", "a character class holds a part this tool does not read")
        return hit != negate
    raise Fault("bad_regex", "a repeated part is not one character class")


def tail(items: list[tuple[object, object]], index: int) -> set[str] | None:
    """The characters that can come directly before items[index], or None when that is not fixed literal text."""
    out: set[str] = set()
    j = index - 1
    while j >= 0:
        op, av = items[j]
        if op is sre.AT:
            j -= 1
            continue
        if op is sre.LITERAL and isinstance(av, int):
            out.add(chr(av))
            return out
        if op in REPEATS and isinstance(av, tuple) and len(av) == 3 and av[0] == 0 and av[1] == 1:
            body = items_of(av[2])
            if len(body) == 1 and body[0][0] is sre.LITERAL and isinstance(body[0][1], int):
                out.add(chr(body[0][1]))
                j -= 1
                continue
            return None
        if op is sre.SUBPATTERN and isinstance(av, tuple) and len(av) == 4:
            inner = items_of(av[3])
            found = tail(inner, len(inner))
            if found is None:
                return None
            return out | found
        if op is sre.BRANCH and isinstance(av, tuple) and len(av) == 2 and isinstance(av[1], list):
            for alternative in av[1]:
                inner = items_of(alternative)
                found = tail(inner, len(inner))
                if found is None:
                    return None
                out |= found
            return out
        return None
    return None


def holds_repeat(items: list[tuple[object, object]]) -> bool:
    for op, av in items:
        if op in REPEATS:
            return True
        if op is sre.SUBPATTERN and isinstance(av, tuple) and len(av) == 4 and holds_repeat(items_of(av[3])):
            return True
        if op is sre.ATOMIC_GROUP and holds_repeat(items_of(av)):
            return True
        if op is sre.BRANCH and isinstance(av, tuple) and len(av) == 2 and isinstance(av[1], list):
            if any(holds_repeat(items_of(a)) for a in av[1]):
                return True
    return False


@dataclass(frozen=True)
class Measure:
    """What the matching-work rule counts in one part of a pattern."""
    ways: int        # the ways the part can match from one place, the line-scanning repeat aside (capped)
    scanning: int    # line-scanning repeats in the part
    scanned: bool    # whether a line-scanning repeat can have matched by the end of the part


def capped(n: int) -> int:
    return min(n, MAX_WAYS + 1)


def repeat_ways(ways: int, low: int, high: int) -> int:
    """The ways a part with `ways` ways matches when repeated from low to high times: ways**low + ... + ways**high."""
    total = 0
    power = 1
    for k in range(high + 1):
        if k >= low:
            total = capped(total + power)
        power = capped(power * ways)
    return total


def line_scanning_repeats(items: list[tuple[object, object]], where: str) -> int:
    """Walk one parsed pattern; refuse what the matching-work rule refuses; count its line-scanning repeats."""

    def repeat(context: list[tuple[object, object]], index: int, av: object, atomic: bool, after: bool) -> Measure:
        if not (isinstance(av, tuple) and len(av) == 3 and isinstance(av[0], int) and isinstance(av[1], int)):
            raise Fault("bad_regex", where + " has a repeat that did not parse")
        body = items_of(av[2])
        if holds_repeat(body):
            raise Fault("unbounded_pattern", where + " repeats a part that itself repeats")
        if av[1] != sre.MAXREPEAT:
            if av[1] > MAX_BOUNDED_REPEAT:
                raise Fault("unbounded_pattern", where + " repeats a part more than " + str(MAX_BOUNDED_REPEAT)
                            + " times")
            inner = walk(body, after)
            if atomic and len(body) == 1 and body[0][0] in SINGLE:
                return Measure(1, inner.scanning, inner.scanned)
            return Measure(repeat_ways(inner.ways, av[0], av[1]), inner.scanning, inner.scanned)
        if len(body) != 1 or body[0][0] not in SINGLE:
            raise Fault("unbounded_pattern", where + " repeats without bound a part that is not one character class")
        bop, bav = body[0]
        crosses = char_matches(bop, bav, "\n")
        before = tail(context, index)
        if atomic and before is not None and not any(char_matches(bop, bav, c) for c in before):
            if crosses and after:
                raise Fault("unbounded_pattern", where + " has an atomic repeat that crosses lines after its "
                            "line-scanning repeat")
            return Measure(1, 0, after)
        if crosses:
            raise Fault("unbounded_pattern", where + " repeats without bound a class that crosses lines, and the "
                        "repeat is not atomic or does not follow literal characters it cannot match")
        return Measure(1, 1, True)

    def walk(sequence: list[tuple[object, object]], after: bool) -> Measure:
        ways = 1
        scanning = 0
        for index, (op, av) in enumerate(sequence):
            if op in SINGLE or op is sre.AT:
                continue
            if op is sre.SUBPATTERN and isinstance(av, tuple) and len(av) == 4:
                if av[1] or av[2]:
                    raise Fault("bad_regex", where + " sets flags inside the pattern")
                part = walk(items_of(av[3]), after)
            elif op is sre.BRANCH and isinstance(av, tuple) and len(av) == 2 and isinstance(av[1], list):
                alternatives = [walk(items_of(a), after) for a in av[1]]
                part = Measure(capped(sum(m.ways for m in alternatives)), sum(m.scanning for m in alternatives),
                               any(m.scanned for m in alternatives))
            elif op is sre.ATOMIC_GROUP:
                inner = items_of(av)
                if len(inner) == 1 and inner[0][0] in (sre.MAX_REPEAT, sre.MIN_REPEAT):
                    part = repeat(sequence, index, inner[0][1], True, after)
                else:
                    part = walk(inner, after)
            elif op is sre.POSSESSIVE_REPEAT:
                part = repeat(sequence, index, av, True, after)
            elif op in (sre.MAX_REPEAT, sre.MIN_REPEAT):
                part = repeat(sequence, index, av, False, after)
            else:
                raise Fault("bad_regex", where + " uses a construct outside literals, classes, groups, alternation "
                            "and repeats")
            ways = capped(ways * part.ways)
            scanning += part.scanning
            after = part.scanned
        return Measure(ways, scanning, after)

    found = walk(items, False)
    if found.scanning > 1:
        raise Fault("unbounded_pattern", where + " holds " + str(found.scanning) + " line-scanning repeats; at most one")
    if found.ways > MAX_WAYS:
        raise Fault("unbounded_pattern", where + " can match from one place in more than " + str(MAX_WAYS)
                    + " ways")
    return found.scanning


@dataclass(frozen=True)
class Pattern:
    compiled: re.Pattern[str]
    line_scanning: bool


def pattern(value: object, where: str) -> Pattern:
    if not isinstance(value, str) or not value or len(value) > MAX_REGEX or PRINTABLE.fullmatch(value) is None:
        raise Fault("bad_regex", where + " is not printable text of 1 to " + str(MAX_REGEX) + " characters")
    try:
        compiled = re.compile(value, re.IGNORECASE)
        parsed = sre_parse.parse(value, re.IGNORECASE)
    except re.error as error:
        raise Fault("bad_regex", where + " does not compile: " + str(error)) from error
    flags = getattr(getattr(parsed, "state", None), "flags", None)
    if not isinstance(flags, int) or flags & ~(re.IGNORECASE | re.UNICODE):
        raise Fault("bad_regex", where + " sets flags inside the pattern")
    return Pattern(compiled, line_scanning_repeats(items_of(parsed), where) > 0)


def patterns(value: object, where: str) -> tuple[Pattern, ...]:
    if not isinstance(value, list) or not value or len(value) > MAX_LIST:
        raise Fault("bad_value", where + " is not a list of 1 to " + str(MAX_LIST) + " patterns")
    return tuple(pattern(v, where + "[" + str(i) + "]") for i, v in enumerate(value))


@dataclass(frozen=True)
class Text:
    """One file's text and the work its long lines would cost a line-scanning repeat, measured once."""
    text: str
    long_line_work: int    # the squares of the lengths of the lines longer than MAX_LINE, added together


def text_of(decoded: str) -> Text:
    work = 0
    for line in decoded.split("\n"):
        if len(line) > MAX_LINE:
            work += len(line) * len(line)
    return Text(decoded, work)


def conjunction(found: tuple[Pattern, ...], body: Text) -> bool | None:
    """True when every pattern is found, False when one is not, None when a line-scanning pattern would have to run
    over long lines whose work passes LONG_LINE_BUDGET."""
    for p in sorted(found, key=lambda q: q.line_scanning):
        if p.line_scanning and body.long_line_work > LONG_LINE_BUDGET:
            return None
        if p.compiled.search(body.text) is None:
            return False
    return True


@dataclass(frozen=True)
class Selector:
    names: tuple[str, ...]
    exclude_names: tuple[str, ...]
    name_prefixes: tuple[str, ...]
    suffixes: tuple[str, ...]
    all_of: tuple[Pattern, ...]
    none_of: tuple[tuple[Pattern, ...], ...]

    def takes_name(self, folded: str) -> bool:
        if self.names and folded not in self.names:
            return False
        if folded in self.exclude_names:
            return False
        if self.name_prefixes and not folded.startswith(self.name_prefixes):
            return False
        return not (self.suffixes and not folded.endswith(self.suffixes))

    def reads_text(self) -> bool:
        return bool(self.all_of or self.none_of)

    def matches(self, folded: str, body: Text) -> bool | None:
        if not self.takes_name(folded):
            return False
        decided: bool | None = True
        if self.all_of:
            found = conjunction(self.all_of, body)
            if found is False:
                return False
            if found is None:
                decided = None
        for group in self.none_of:
            found = conjunction(group, body)
            if found is True:
                return False
            if found is None:
                decided = None
        return decided


def select(selectors: tuple[Selector, ...], folded: str, body: Text) -> bool | None:
    answer: bool | None = False
    for selector in selectors:
        found = selector.matches(folded, body)
        if found is True:
            return True
        if found is None:
            answer = None
    return answer


# ---------------------------------------------------------------------------------------------------------------------
# Road records


@dataclass(frozen=True)
class Companion:
    role: str
    sibling: str


@dataclass(frozen=True)
class Unit:
    kind: str
    role: str | None
    select: tuple[Selector, ...]
    max_bytes: int
    companions: tuple[Companion, ...]
    snapshot: bool

    def roles(self) -> tuple[str, ...]:
        return tuple(sorted(([self.role] if self.role is not None else []) + [c.role for c in self.companions]))


@dataclass(frozen=True)
class Group:
    kind: str
    roles: tuple[str, ...]
    triggers: tuple[str, ...]
    max_bytes: int


@dataclass(frozen=True)
class Snapshot:
    path: str
    sha256: str
    argv: tuple[str, ...]


@dataclass(frozen=True)
class Collector:
    name: str
    sha256: str
    facts: str
    program: str | None
    argv: tuple[str, ...] | None
    stdin: str | None
    snapshot: Snapshot | None


@dataclass(frozen=True)
class Road:
    path: str
    stack: str
    profile: str
    fact_kinds: tuple[str, ...]
    collector: Collector | None
    units: tuple[Unit, ...]
    groups: tuple[Group, ...]
    max_roles: int | None
    not_derivable: str | None

    def kinds(self) -> tuple[str, ...]:
        return tuple(sorted([u.kind for u in self.units] + [g.kind for g in self.groups]))

    def states_units(self) -> bool:
        return self.not_derivable is None and self.collector is not None


@dataclass(frozen=True)
class Maker:
    kind: str
    state: str
    collector: tuple[str, str] | None


@dataclass(frozen=True)
class Pack:
    rel: str
    profile: str
    obligation: str
    inputs: tuple[str, ...]
    makers: tuple[Maker, ...]


@dataclass(frozen=True)
class Stack:
    name: str
    packs: tuple[Pack, ...]


@dataclass(frozen=True)
class KernelTable:
    name: str
    binding: tuple[tuple[str, str, str], ...]
    framed: frozenset[str]
    uses_python: frozenset[str]
    collector_sha256: str
    ast_sha256: str
    roles: tuple[tuple[str, tuple[str, ...]], ...]
    framed_cap: int
    summary_prefix: str
    summary_cap: int
    other_cap: int
    max_framed_roles: int

    def lookup(self, kind: str) -> tuple[str, str] | None:
        for k, profile, fact in self.binding:
            if k == kind:
                return profile, fact
        return None

    def roles_of(self, kind: str) -> tuple[str, ...] | None:
        for k, names in self.roles:
            if k == kind:
                return names
        return None

    def cap(self, kind: str) -> int:
        bound = self.lookup(kind)
        if kind in self.framed:
            return self.framed_cap
        if bound is not None and bound[1].startswith(self.summary_prefix):
            return self.summary_cap
        return self.other_cap


@dataclass(frozen=True)
class Finding:
    where: str
    word: str
    detail: str

    def row(self) -> dict[str, str]:
        return {"where": self.where, "word": self.word, "detail": self.detail}


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def dump(doc: object) -> bytes:
    return (json.dumps(doc, indent=1, sort_keys=True, ensure_ascii=True, allow_nan=False) + "\n").encode("ascii")


def decode(raw: bytes, where: str) -> object:
    """Strict JSON: printable ASCII and line feeds only, no duplicate key, no non-finite number."""
    if any(b != 0x0A and not 0x20 <= b <= 0x7E for b in raw):
        raise Fault("road_unreadable", where + " holds a byte outside printable ASCII and the line feed")

    def unique(pairs: list[tuple[str, object]]) -> dict[str, object]:
        out: dict[str, object] = {}
        for key, value in pairs:
            if key in out:
                raise Fault("road_unreadable", where + " repeats the key " + key)
            out[key] = value
        return out

    def finite(number: str) -> object:
        raise Fault("road_unreadable", where + " holds the non-finite number " + number)

    try:
        return json.loads(raw.decode("ascii"), object_pairs_hook=unique, parse_constant=finite)
    except (ValueError, UnicodeError) as error:
        if isinstance(error, Fault):
            raise
        raise Fault("road_unreadable", where + " is not JSON: " + str(error)) from error


def plain_file(root: Path, rel: str, limit: int) -> bytes:
    """Read one regular file under root without following any symbolic link on the way."""
    path = root
    for part in rel.split("/"):
        if part in ("", ".", ".."):
            raise Setup("invalid relative path " + rel)
        path = path / part
        if path.is_symlink():
            raise Setup("symbolic link at " + rel)
    if not path.is_file():
        raise Setup("missing regular file " + rel)
    with path.open("rb") as stream:
        data = stream.read(limit + 1)
    if len(data) > limit:
        raise Setup("oversized " + rel)
    return data


def keys(obj: object, required: tuple[str, ...], where: str, optional: tuple[str, ...] = ()) -> dict[str, object]:
    if not isinstance(obj, dict):
        raise Fault("bad_value", where + " is not an object")
    extra = sorted(set(obj) - set(required) - set(optional))
    if extra:
        raise Fault("unknown_key", where + " holds " + ", ".join(extra))
    missing = sorted(set(required) - set(obj))
    if missing:
        raise Fault("missing_key", where + " lacks " + ", ".join(missing))
    return {str(k): v for k, v in obj.items()}


def text(value: object, form: re.Pattern[str], where: str) -> str:
    if not isinstance(value, str) or form.fullmatch(value) is None:
        raise Fault("bad_value", where + " is not of the form " + form.pattern)
    return value


def words(value: object, form: re.Pattern[str], where: str, *, empty: bool = True) -> tuple[str, ...]:
    if not isinstance(value, list):
        raise Fault("bad_value", where + " is not a list")
    if not empty and not value:
        raise Fault("bad_value", where + " is empty")
    if len(value) > MAX_LIST:
        raise Fault("bad_value", where + " holds more than " + str(MAX_LIST) + " entries")
    out = tuple(text(v, form, where) for v in value)
    if len(set(out)) != len(out) or list(out) != sorted(out):
        raise Fault("bad_value", where + " is not sorted without repeats")
    return out


def count(value: object, where: str, top: int) -> int:
    if type(value) is not int or not 1 <= value <= top:
        raise Fault("bad_value", where + " is not a whole number from 1 to " + str(top))
    return value


def argv(value: object, places: frozenset[str], where: str) -> tuple[str, ...]:
    if not isinstance(value, list) or not value or len(value) > MAX_LIST:
        raise Fault("bad_value", where + " is not a nonempty argument list")
    out: list[str] = []
    for item in value:
        if not isinstance(item, str) or not item or len(item) > 256 or PRINTABLE.fullmatch(item) is None:
            raise Fault("bad_value", where + " holds an argument that is not printable text")
        unknown = sorted(set(PLACE.findall(item)) - places)
        if unknown or PLACE.sub("", item).count("{") or PLACE.sub("", item).count("}"):
            raise Fault("bad_value", where + " holds a placeholder outside " + ", ".join(sorted(places)))
        out.append(item)
    return tuple(out)


def parse_selector(obj: object, where: str) -> Selector:
    doc = keys(obj, (), where, SELECTOR_KEYS)
    if not doc:
        raise Fault("bad_value", where + " states no condition")
    none_of: list[tuple[Pattern, ...]] = []
    raw_none = doc.get("none_of", [])
    if not isinstance(raw_none, list) or len(raw_none) > MAX_LIST:
        raise Fault("bad_value", where + ".none_of is not a list")
    for i, conj in enumerate(raw_none):
        none_of.append(patterns(conj, where + ".none_of[" + str(i) + "]"))
    selector = Selector(
        names=words(doc.get("names", []), FOLDED_NAME, where + ".names"),
        exclude_names=words(doc.get("exclude_names", []), FOLDED_NAME, where + ".exclude_names"),
        name_prefixes=words(doc.get("name_prefixes", []), FOLDED_NAME, where + ".name_prefixes"),
        suffixes=words(doc.get("suffixes", []), SUFFIX, where + ".suffixes"),
        all_of=patterns(doc["all_of"], where + ".all_of") if "all_of" in doc else (),
        none_of=tuple(none_of),
    )
    if not (selector.names or selector.name_prefixes or selector.suffixes or selector.all_of):
        raise Fault("bad_value", where + " selects every file: name it, or give all_of")
    return selector


def parse_collector(obj: object, rel: str, derivable: bool) -> Collector:
    where = rel + ".collector"
    c = keys(obj, COLLECTOR_KEYS, where)
    facts = c["facts"]
    if facts not in FACTS_MODES:
        raise Fault("bad_value", where + ".facts is not one of " + ", ".join(FACTS_MODES))
    name = text(c["name"], STACK, where + ".name")
    digest = text(c["sha256"], SHA, where + ".sha256")
    if not derivable:
        if facts != "facts_file" or any(c[k] is not None for k in ("program", "argv", "stdin", "snapshot")):
            raise Fault("bad_value", rel + " is not derivable, so its collector states only its name, sha256 and "
                        "facts: facts_file, with program, argv, stdin and snapshot null")
        return Collector(name, digest, "facts_file", None, None, None, None)
    stdin = c["stdin"]
    if stdin not in STDIN_FORMS:
        raise Fault("bad_value", where + ".stdin is not one of " + ", ".join(STDIN_FORMS))
    snapshot = None
    if c["snapshot"] is not None:
        s = keys(c["snapshot"], SNAPSHOT_KEYS, where + ".snapshot")
        snapshot = Snapshot(text(s["path"], REL_TOOL, where + ".snapshot.path"),
                            text(s["sha256"], SHA, where + ".snapshot.sha256"),
                            argv(s["argv"], SNAPSHOT_PLACES, where + ".snapshot.argv"))
    program = None
    if facts == "kernel_subcommand":
        if c["program"] is not None:
            raise Fault("bad_value", where + ".program is null: the kernel runs the subcommand")
        command: tuple[str, ...] | None = argv(c["argv"], KERNEL_PLACES, where + ".argv")
    else:
        if snapshot is not None:
            raise Fault("bad_value", where + ".snapshot is null for facts_file: the collector program reads the files")
        if c["program"] is None:
            if c["argv"] is not None:
                raise Fault("bad_value", where + ".argv is null when no program is named")
            command = None
        else:
            program = text(c["program"], REL_PROGRAM, where + ".program")
            command = argv(c["argv"], PROGRAM_PLACES, where + ".argv")
            if not {"program", "out"} <= set(PLACE.findall(" ".join(command))):
                raise Fault("bad_value", where + ".argv does not place {program} and {out}")
    return Collector(name, digest, str(facts), program, command, str(stdin), snapshot)


def parse_road(raw: bytes, rel: str) -> Road:
    doc = keys(decode(raw, rel), TOP_KEYS, rel)
    if doc["schema"] != SCHEMA:
        raise Fault("wrong_schema", rel + " is not " + SCHEMA)
    stack = text(doc["stack"], STACK, rel + ".stack")
    profile = text(doc["profile"], PROFILE, rel + ".profile")
    fact_kinds = words(doc["fact_kinds"], FACT_KIND, rel + ".fact_kinds", empty=False)
    not_derivable = doc["not_derivable"]
    if not_derivable is not None and not_derivable not in NOT_DERIVABLE:
        raise Fault("bad_value", rel + ".not_derivable is null or one of " + ", ".join(NOT_DERIVABLE))
    limits = keys(doc["limits"], LIMIT_KEYS, rel + ".limits")
    max_roles = None if limits["max_roles"] is None else count(limits["max_roles"], rel + ".limits.max_roles",
                                                               MAX_ROLES)
    collector = None if doc["collector"] is None else parse_collector(doc["collector"], rel, not_derivable is None)
    units: list[Unit] = []
    raw_units = doc["units"]
    if not isinstance(raw_units, list) or len(raw_units) > MAX_LIST:
        raise Fault("bad_value", rel + ".units is not a list")
    for i, obj in enumerate(raw_units):
        where = rel + ".units[" + str(i) + "]"
        u = keys(obj, UNIT_KEYS, where)
        raw_select = u["select"]
        if not isinstance(raw_select, list) or len(raw_select) > MAX_LIST:
            raise Fault("bad_value", where + ".select is not a list")
        companions: list[Companion] = []
        raw_comp = u["companions"]
        if not isinstance(raw_comp, list) or len(raw_comp) > MAX_ROLES:
            raise Fault("bad_value", where + ".companions is not a list")
        for j, cobj in enumerate(raw_comp):
            cw = where + ".companions[" + str(j) + "]"
            cd = keys(cobj, COMPANION_KEYS, cw)
            companions.append(Companion(text(cd["role"], FILE_NAME, cw + ".role"),
                                        text(cd["sibling"], FILE_NAME, cw + ".sibling")))
        if type(u["snapshot"]) is not bool:
            raise Fault("bad_value", where + ".snapshot is not true or false")
        units.append(Unit(
            kind=text(u["kind"], KIND, where + ".kind"),
            role=None if u["role"] is None else text(u["role"], FILE_NAME, where + ".role"),
            select=tuple(parse_selector(s, where + ".select[" + str(j) + "]") for j, s in enumerate(raw_select)),
            max_bytes=count(u["max_bytes"], where + ".max_bytes", MAX_UNIT_BYTES),
            companions=tuple(companions),
            snapshot=bool(u["snapshot"]),
        ))
    groups: list[Group] = []
    raw_groups = doc["groups"]
    if not isinstance(raw_groups, list) or len(raw_groups) > MAX_LIST:
        raise Fault("bad_value", rel + ".groups is not a list")
    for i, obj in enumerate(raw_groups):
        where = rel + ".groups[" + str(i) + "]"
        g = keys(obj, GROUP_KEYS, where)
        roles = g["roles"]
        if not isinstance(roles, list) or not roles or len(roles) > MAX_ROLES:
            raise Fault("bad_value", where + ".roles is not a nonempty list")
        role_names = tuple(text(r, FILE_NAME, where + ".roles") for r in roles)
        triggers = words(g["triggers"], FILE_NAME, where + ".triggers", empty=False)
        if len(set(role_names)) != len(role_names) or not set(triggers) <= set(role_names):
            raise Fault("bad_value", where + " repeats a role or names a trigger that is not a role")
        groups.append(Group(text(g["kind"], KIND, where + ".kind"), role_names, triggers,
                            count(g["max_bytes"], where + ".max_bytes", MAX_UNIT_BYTES)))
    road = Road(rel, stack, profile, fact_kinds, collector, tuple(units), tuple(groups), max_roles,
                str(not_derivable) if not_derivable is not None else None)
    shape(road)
    return road


def shape(road: Road) -> None:
    """Rules that tie the parts of one road together."""
    rel = road.path
    kinds = road.kinds()
    if len(set(kinds)) != len(kinds):
        raise Fault("duplicate_kind", rel + " declares a kind twice")
    if road.not_derivable is not None:
        if road.units or road.groups or road.max_roles is not None:
            raise Fault("bad_value", rel + " is not derivable, so it states no unit, no group and no role limit")
        return
    if road.collector is None or not kinds or road.max_roles is None:
        raise Fault("bad_value", rel + " states a road: it needs a collector, a kind and limits.max_roles")
    framed = road.collector.stdin == "framed-roles"
    if not framed and (road.groups or road.max_roles != 1):
        raise Fault("bad_value", rel + " hands raw bytes: one role, no group")
    for unit in road.units:
        if framed != (unit.role is not None) or (unit.companions and not framed):
            raise Fault("bad_value", rel + " kind " + unit.kind + ": a framed road names a role for each unit, "
                        "a raw road none")
        if unit.snapshot and road.collector.snapshot is None:
            raise Fault("bad_value", rel + " kind " + unit.kind + " asks for a syntax tool the collector lacks")
        roles = [unit.role] + [c.role for c in unit.companions]
        if len(set(roles)) != len(roles) or len(roles) > road.max_roles:
            raise Fault("bad_value", rel + " kind " + unit.kind + " repeats a role or passes limits.max_roles")
    for group in road.groups:
        if len(group.roles) > road.max_roles:
            raise Fault("bad_value", rel + " group " + group.kind + " passes limits.max_roles")


# ---------------------------------------------------------------------------------------------------------------------
# The kernel's own table, read from its source


def kernel_table(repo: Path) -> KernelTable:
    """The kernel's own kind table, read from the collector's Rust source (never from a copy of it)."""
    source = plain_file(repo, COLLECTOR_SOURCE, MAX_KERNEL_SOURCE).decode("utf-8")

    def unreadable(what: str) -> Fault:
        return Fault("kernel_table_unreadable", COLLECTOR_SOURCE + " " + what + " did not read")

    def body(signature: str) -> str:
        start = source.find(signature)
        end = source.find("\n}\n", start)
        if start < 0 or end < 0 or source.find(signature, start + 1) >= 0:
            raise Fault("kernel_table_unreadable", COLLECTOR_SOURCE + " has no single " + signature)
        return source[start + len(signature):end]

    def module(name: str) -> str:
        start = source.find("\nmod " + name + " {\n")
        end = source.find("\n}\n", start)
        if start < 0 or end < 0:
            raise unreadable("mod " + name)
        return source[start:end]

    def section(text_in: str, signature: str) -> str:
        start = text_in.find(signature)
        end = text_in.find("\n    }\n", start)
        if start < 0 or end < 0:
            raise unreadable(signature)
        return text_in[start + len(signature):end]

    binding = body("pub fn binding(kind: &str) -> Option<(&'static str, &'static str)> {")
    rows: list[tuple[str, str, str]] = []
    for arm in re.finditer(r'((?:"[a-z0-9-]+"\s*\|\s*)*"[a-z0-9-]+")\s*=>\s*\{?\s*\("([^"]+)",\s*"([^"]+)"\)', binding):
        rows.extend((k, arm.group(2), arm.group(3)) for k in re.findall(r'"([a-z0-9-]+)"', arm.group(1)))
    if not rows or "_ => return None" not in binding or len({r[0] for r in rows}) != len(rows):
        raise unreadable("binding table")

    def listed(signature: str) -> frozenset[str]:
        found = re.fullmatch(r'\s*matches!\(\s*kind,\s*((?:"[a-z0-9-]+"\s*\|?\s*)+)\)\s*', body(signature))
        if found is None:
            raise unreadable(signature)
        return frozenset(re.findall(r'"([a-z0-9-]+)"', found.group(1)))

    included = re.findall(r'include_bytes!\("([a-z0-9_/]+\.rs)"\)', body("pub fn collector_sha256() -> String {"))
    if not included:
        raise unreadable("collector_sha256")
    digests = b"".join(hashlib.sha256(plain_file(repo, "kernel/src/" + name, MAX_KERNEL_SOURCE)).digest()
                       for name in included)
    ast = re.findall(r'const AST_SHA256: &str = "([0-9a-f]{64})";', source)
    if len(ast) != 1:
        raise unreadable("AST_SHA256")
    bound = body("pub fn bound_facts(")
    names = re.findall(r'row\.name != "([a-z0-9-]+)"', bound)
    caps = re.search(r'let limit = if framed\(kind\) \{\s*([0-9_]+)\s*\} else if expected\.starts_with\("([a-z.]+)"\)'
                     r' \{\s*([0-9_]+)\s*\} else \{\s*([0-9_]+)\s*\};', bound)
    if len(names) != 1 or caps is None:
        raise unreadable("bound_facts")
    most = re.findall(r'if files\.len\(\) >= ([0-9]+) \{', body("fn framed_state(kind: &str, raw: &[u8]) -> "
                                                                "Option<&'static str> {"))
    if len(most) != 1:
        raise unreadable("framed_state")
    roles: dict[str, set[str]] = {}
    tls = section(module("tls"), "pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {")
    for arm in re.finditer(r'\("([a-z0-9-]+)", [0-9]+\) => ([^\n]*(?:\n\s+\.[^\n]*)*)', tls):
        roles.setdefault(arm.group(1), set()).update(re.findall(r'(?<![.\w])get\("([^"]+)"\)', arm.group(2)))
    db = module("db")
    dispatch = section(db, "pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {")
    for kind, function in re.findall(r'"([a-z0-9-]+)" => ([a-z_]+)\(&fields\)', dispatch):
        roles.setdefault(kind, set()).update(re.findall(r'\bf\.get\("([^"]+)"\)',
                                                        section(db, "fn " + function + "(f: &Fields<'_>) -> "
                                                                "Option<State> {")))
    node = section(module("node"), "pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {")
    for kind, name in re.findall(r'\("([a-z0-9-]+)", "([^"]+)", "[a-z]+"\)', node):
        roles.setdefault(kind, set()).add(name)
    framed = listed("pub fn framed(kind: &str) -> bool {")
    if set(roles) != set(framed) or any(not r for r in roles.values()):
        raise unreadable("role names of the framed kinds")
    return KernelTable(names[0], tuple(sorted(rows)), framed, listed("pub fn uses_python(kind: &str) -> bool {"),
                       sha(digests), ast[0], tuple(sorted((k, tuple(sorted(v))) for k, v in roles.items())),
                       int(caps.group(1).replace("_", "")), caps.group(2), int(caps.group(3).replace("_", "")),
                       int(caps.group(4).replace("_", "")), int(most[0]))


# ---------------------------------------------------------------------------------------------------------------------
# The tree: packs and roads


def read_stacks(repo: Path) -> tuple[Stack, ...]:
    """Every folder under packs/ that holds at least one .oppack folder, with the fields this tool reads."""
    root = repo / PACKS
    if root.is_symlink() or (root.exists() and not root.is_dir()):
        raise Setup(PACKS + " is not a plain folder")
    if not root.exists():
        return ()
    stacks: list[Stack] = []
    for entry in sorted(root.iterdir(), key=lambda p: p.name):
        if entry.is_symlink() or not entry.is_dir():
            continue
        packs: list[Pack] = []
        for folder in sorted(entry.iterdir(), key=lambda p: p.name):
            if folder.is_symlink() or not folder.is_dir() or not folder.name.endswith(".oppack"):
                continue
            rel = PACKS + "/" + entry.name + "/" + folder.name
            try:
                oppack = decode(plain_file(repo, rel + "/OPPACK.json", 1048576), rel + "/OPPACK.json")
                kinds = decode(plain_file(repo, rel + "/KINDS.json", 4194304), rel + "/KINDS.json")
            except Fault as fault:
                raise Setup(fault.detail) from fault
            if not (isinstance(oppack, dict) and isinstance(kinds, dict)):
                raise Setup(rel + " OPPACK.json or KINDS.json is not an object")
            profile, obligation, inputs = oppack.get("profile"), oppack.get("obligation"), oppack.get("inputs")
            rows = kinds.get("built_makers")
            if not (isinstance(profile, str) and isinstance(obligation, str) and isinstance(inputs, list)
                    and all(isinstance(i, str) for i in inputs) and isinstance(rows, list)):
                raise Setup(rel + " lacks profile, obligation, inputs or built_makers")
            makers: list[Maker] = []
            for row in rows:
                kind = row.get("kind") if isinstance(row, dict) else None
                state = row.get("state") if isinstance(row, dict) else None
                if not (isinstance(kind, str) and isinstance(state, str)):
                    raise Setup(rel + " has a built_makers row without a kind and a state")
                pin: tuple[str, str] | None = None
                if state == "collected" and isinstance(row, dict):
                    maker = row.get("maker")
                    named = maker.get("collector") if isinstance(maker, dict) else None
                    name = named.get("name") if isinstance(named, dict) else None
                    digest = named.get("sha256") if isinstance(named, dict) else None
                    if not (isinstance(name, str) and isinstance(digest, str)):
                        raise Setup(rel + " has a collected maker without a collector name and sha256")
                    pin = (name, digest)
                makers.append(Maker(kind, state, pin))
            packs.append(Pack(rel, profile, obligation, tuple(sorted(str(i) for i in inputs)),
                              tuple(sorted(makers, key=lambda m: (m.kind, m.state, m.collector or ("", ""))))))
        if packs:
            stacks.append(Stack(entry.name, tuple(packs)))
    return tuple(stacks)


def road_files(repo: Path) -> tuple[tuple[str, ...], list[Finding]]:
    """The road files under kernel/roads; a dot-file is passed over, any other entry that is not a plain .json file
    is a fault."""
    root = repo / ROADS
    if root.is_symlink() or (root.exists() and not root.is_dir()):
        raise Setup(ROADS + " is not a plain folder")
    if not root.exists():
        return (), []
    out: list[str] = []
    stray: list[Finding] = []
    for entry in sorted(root.iterdir(), key=lambda p: p.name):
        if entry.name.startswith("."):
            continue
        rel = ROADS + "/" + entry.name
        if entry.is_symlink() or not entry.is_file() or not entry.name.endswith(".json"):
            stray.append(Finding(rel, "stray_entry", rel + " is not a plain .json file"))
            continue
        out.append(rel)
    return tuple(out), stray


def load_roads(repo: Path) -> tuple[list[Road], list[Finding], set[str]]:
    """The roads that parse, the faults of those that do not, and the stack names of road files that failed."""
    roads: list[Road] = []
    rels, findings = road_files(repo)
    failed: set[str] = set()
    for rel in rels:
        try:
            road = parse_road(plain_file(repo, rel, MAX_ROAD_BYTES), rel)
        except Fault as fault:
            findings.append(Finding(rel, fault.word, fault.detail))
            failed.add(posixpath.basename(rel).removesuffix(".json"))
            continue
        if posixpath.basename(rel) != road.stack + ".json":
            findings.append(Finding(rel, "road_file_name_differs", rel + " declares the stack " + road.stack))
            failed.add(posixpath.basename(rel).removesuffix(".json"))
        roads.append(road)
    return roads, findings, failed


def is_kernel_collector(collector: Collector, table: KernelTable) -> bool:
    return collector.name == table.name or collector.sha256 == table.collector_sha256


def identity(road: Road, table: KernelTable) -> None:
    """The kernel tie is decided by the collector's identity, never by the road's own facts word."""
    collector = road.collector
    if collector is None or not is_kernel_collector(collector, table):
        if collector is not None and collector.facts == "kernel_subcommand":
            raise Fault("collector_differs", road.path + " runs the kernel's pqc-check under a collector that is not "
                        "the kernel's own, " + table.name + " " + table.collector_sha256)
        return
    if road.not_derivable is not None or collector.facts != "kernel_subcommand":
        raise Fault("collector_is_the_kernels", road.path + " names the kernel's collector (" + table.name + "), so "
                    "it runs as the kernel's pqc-check subcommand and states its units")


def against_kernel(road: Road, table: KernelTable, repo: Path) -> None:
    """A road whose collector has the kernel's identity runs as the kernel's pqc-check and says what the kernel says."""
    collector = road.collector
    if collector is None or not is_kernel_collector(collector, table):
        return
    where = road.path
    if collector.name != table.name or collector.sha256 != table.collector_sha256:
        raise Fault("collector_differs", where + " collector is not the kernel's own, " + table.name + " "
                    + table.collector_sha256)
    if collector.argv != KERNEL_ARGV:
        raise Fault("argv_differs", where + " collector argv is not the kernel's one form: " + " ".join(KERNEL_ARGV))
    framed = collector.stdin == "framed-roles"
    for kind in road.kinds():
        bound = table.lookup(kind)
        if bound is None:
            raise Fault("unknown_kind", where + " kind " + kind + " is not one the kernel's collector classifies")
        if bound[0] != road.profile or bound[1] not in road.fact_kinds:
            raise Fault("kind_profile_differs", where + " kind " + kind + " is the kernel's for " + bound[0]
                        + " making " + bound[1])
        if (kind in table.framed) != framed:
            raise Fault("framing_differs", where + " kind " + kind + " byte form is not the kernel's")
    made = tuple(sorted({fact for _, profile, fact in table.binding if profile == road.profile}))
    if made != road.fact_kinds:
        raise Fault("fact_kinds_differ", where + " fact kinds are not the ones the kernel makes for " + road.profile
                    + ": " + ", ".join(made))
    for kind, snapshot in [(u.kind, u.snapshot) for u in road.units] + [(g.kind, False) for g in road.groups]:
        if snapshot != (kind in table.uses_python):
            raise Fault("snapshot_differs", where + " kind " + kind + " syntax tool use is not the kernel's")
    missing = sorted(k for k, profile, _ in table.binding if profile == road.profile and k not in road.kinds())
    if missing:
        raise Fault("kinds_incomplete", where + " leaves out the kernel's kinds " + ", ".join(missing))
    limit = table.max_framed_roles if framed else 1
    if road.max_roles != limit:
        raise Fault("limit_differs", where + " limits.max_roles is not the kernel's " + str(limit))
    for unit in road.units:
        if unit.max_bytes != table.cap(unit.kind):
            raise Fault("cap_differs", where + " kind " + unit.kind + " max_bytes is not the kernel's "
                        + str(table.cap(unit.kind)))
        if framed and unit.roles() != table.roles_of(unit.kind):
            raise Fault("role_differs", where + " kind " + unit.kind + " roles are not the kernel's: "
                        + ", ".join(table.roles_of(unit.kind) or ()))
    for group in road.groups:
        if group.max_bytes != table.cap(group.kind):
            raise Fault("cap_differs", where + " group " + group.kind + " max_bytes is not the kernel's "
                        + str(table.cap(group.kind)))
        if tuple(sorted(group.roles)) != table.roles_of(group.kind):
            raise Fault("role_differs", where + " group " + group.kind + " roles are not the kernel's: "
                        + ", ".join(table.roles_of(group.kind) or ()))
    if collector.snapshot is not None:
        tool = collector.snapshot
        if tool.argv != KERNEL_SNAPSHOT_ARGV:
            raise Fault("argv_differs", where + " syntax tool argv is not the kernel's one form: "
                        + " ".join(KERNEL_SNAPSHOT_ARGV))
        try:
            data = plain_file(repo, tool.path, MAX_KERNEL_SOURCE)
        except Setup as error:
            raise Fault("tool_missing", where + " names " + tool.path + ": " + str(error)) from error
        if sha(data) != tool.sha256 or tool.sha256 != table.ast_sha256:
            raise Fault("tool_pin_differs", where + " pins " + tool.path + " to bytes it does not hold, or to "
                        "a syntax tool the kernel does not run")


def against_program(road: Road, repo: Path) -> None:
    """A collector program named by path is the file whose bytes the collector pin names."""
    collector = road.collector
    if collector is None or collector.program is None:
        return
    try:
        data = plain_file(repo, collector.program, MAX_PROGRAM_BYTES)
    except Setup as error:
        raise Fault("collector_program_missing", road.path + " names " + collector.program + ": " + str(error)) \
            from error
    if sha(data) != collector.sha256:
        raise Fault("collector_program_differs", road.path + " names " + collector.program + ", whose bytes are not "
                    "the pinned collector " + collector.sha256)


def against_packs(road: Road, stack: Stack) -> None:
    profiles = {p.profile for p in stack.packs}
    if profiles != {road.profile}:
        raise Fault("profile_differs", road.path + " profile " + road.profile + " is not its packs' "
                    + ", ".join(sorted(profiles)))
    union = tuple(sorted({i for p in stack.packs for i in p.inputs}))
    if union != road.fact_kinds:
        raise Fault("fact_kinds_differ", road.path + " fact kinds are not the union of its packs' inputs: "
                    + ", ".join(union))
    pin = None if road.collector is None else (road.collector.name, road.collector.sha256)
    for pack in stack.packs:
        for maker in pack.makers:
            if maker.collector is not None and maker.collector != pin:
                raise Fault("collector_differs", road.path + " collector is not the one " + pack.rel + " pins for "
                            + maker.kind)
        if pin is None:
            continue
        for kind in pack.inputs:
            if not any(m.kind == kind and m.collector == pin for m in pack.makers):
                raise Fault("collector_differs", road.path + " collector is not pinned by " + pack.rel + " for its "
                            "input " + kind)


@dataclass(frozen=True)
class Checked:
    good: tuple[Road, ...]
    stacks: tuple[Stack, ...]
    findings: tuple[Finding, ...]
    no_road: tuple[str, ...]
    table: KernelTable | None


def check(repo: Path) -> Checked:
    stacks = read_stacks(repo)
    roads, findings, failed = load_roads(repo)
    if not stacks and (roads or failed) and not (repo / PACKS).exists():
        raise Setup("the tree holds roads and no " + PACKS + " folder: check and catalog need a source checkout")
    by_stack: dict[str, list[Road]] = {}
    for road in roads:
        by_stack.setdefault(road.stack, []).append(road)
    table: KernelTable | None = None
    table_fault: Fault | None = None
    if any(r.collector is not None for r in roads):
        try:
            table = kernel_table(repo)
        except (Fault, Setup, UnicodeError) as error:
            table_fault = error if isinstance(error, Fault) else Fault("kernel_table_unreadable", str(error))
    good: list[Road] = []
    names = {s.name for s in stacks}
    no_road = tuple(s.name for s in stacks if s.name not in by_stack and s.name not in failed)
    for name, group in sorted(by_stack.items()):
        if len(group) > 1:
            findings.extend(Finding(r.path, "two_roads", "two roads name the stack " + name) for r in group)
            continue
        road = group[0]
        if posixpath.basename(road.path) != name + ".json":
            continue
        if name not in names:
            findings.append(Finding(road.path, "orphan_road", "no pack stack is named " + name))
            continue
        try:
            if road.collector is not None:
                if table is None:
                    raise table_fault or Fault("kernel_table_unreadable", COLLECTOR_SOURCE)
                identity(road, table)
            against_packs(road, next(s for s in stacks if s.name == name))
            if road.collector is not None and table is not None:
                against_kernel(road, table, repo)
                against_program(road, repo)
        except Fault as fault:
            findings.append(Finding(road.path, fault.word, fault.detail))
            continue
        good.append(road)
    return Checked(tuple(good), stacks, tuple(sorted(findings, key=lambda f: (f.where, f.word, f.detail))), no_road,
                   table)


def kit_members(roads: tuple[Road, ...]) -> list[str]:
    members = {TOOL} | {r.path for r in roads}
    for road in roads:
        if road.collector is not None and road.collector.snapshot is not None:
            members.add(road.collector.snapshot.path)
        if road.collector is not None and road.collector.program is not None:
            members.add(road.collector.program)
    return sorted(members)


def bindable(road: Road, table: KernelTable | None) -> tuple[str, str, frozenset[str]]:
    """Whether a consumer can bind the stack, the reason word, and the fact kinds a selectable kind makes."""
    if road.not_derivable is not None:
        return "no", road.not_derivable, frozenset()
    collector = road.collector
    assert collector is not None
    selectable = [u.kind for u in road.units if u.select] + [g.kind for g in road.groups]
    if not selectable:
        return "no", "no_selector", frozenset()
    if collector.facts == "kernel_subcommand":
        made: set[str] = set()
        for kind in selectable:
            found = table.lookup(kind) if table is not None else None
            if found is not None:
                made.add(found[1])
        return "yes", "kernel_collects", frozenset(made)
    if collector.program is None:
        return "no", "collector_not_in_tree", frozenset()
    return "yes", "collector_in_tree", frozenset(road.fact_kinds)


def catalog(repo: Path) -> dict[str, object]:
    checked = check(repo)
    by_stack = {r.stack: r for r in checked.good}
    faults: dict[str, str] = {}
    for f in checked.findings:
        name = posixpath.basename(f.where).removesuffix(".json") if f.where.startswith(ROADS + "/") else f.where
        faults.setdefault(name, f.word)
    rows: list[dict[str, object]] = []
    for stack in checked.stacks:
        road = by_stack.get(stack.name)
        profiles = {p.profile for p in stack.packs}
        entry: dict[str, object] = {
            "stack": stack.name,
            "profile": sorted(profiles)[0] if len(profiles) == 1 else None,
            "packs": [p.rel for p in stack.packs],
            "obligations": sorted({p.obligation for p in stack.packs}),
            "fact_kinds": sorted({i for p in stack.packs for i in p.inputs}),
            "road": None,
        }
        made: frozenset[str] = frozenset()
        if road is None:
            entry["bindable"], entry["reason"] = "no", faults.get(stack.name, "no_road")
        else:
            collector = road.collector
            entry["road"] = {
                "path": road.path,
                "facts": collector.facts if collector else None,
                "collector": collector.name if collector else None,
                "program": collector.program if collector else None,
                "stdin": collector.stdin if collector else None,
                "selected_kinds": sorted([u.kind for u in road.units if u.select] + [g.kind for g in road.groups]),
                "named_only_kinds": sorted(u.kind for u in road.units if not u.select),
                "syntax_tool": collector.snapshot.path if collector and collector.snapshot else None,
            }
            entry["bindable"], entry["reason"], made = bindable(road, checked.table)
        per_pack: list[dict[str, object]] = []
        for pack in stack.packs:
            word, why = str(entry["bindable"]), str(entry["reason"])
            if word == "yes" and not set(pack.inputs) <= made:
                word, why = "no", "no_selector_for_input"
            per_pack.append({"pack": pack.rel, "obligation": pack.obligation, "fact_kinds": list(pack.inputs),
                             "bindable": word, "reason": why})
        entry["pack_rows"] = per_pack
        rows.append(entry)
    return {"schema": CATALOG_SCHEMA, "stacks": rows, "no_road": list(checked.no_road),
            "faults": [f.row() for f in checked.findings]}


# ---------------------------------------------------------------------------------------------------------------------
# resolve


@dataclass(frozen=True)
class Bounds:
    max_entries: int
    max_files: int
    max_depth: int
    max_total_bytes: int
    max_file_bytes: int
    max_formed_bytes: int


@dataclass(frozen=True)
class Read:
    data: bytes
    body: Text


@dataclass(frozen=True)
class Tree:
    files: dict[str, Read]
    skipped: dict[str, tuple[str, int | None]]
    entries: int


def walk(tree: Path, bounds: Bounds) -> Tree:
    """Read every regular file of the tree as UTF-8 text, keyed by its slash path; nothing is followed. Every directory
    entry of any type counts against max_entries; regular files also against max_files."""
    files: dict[str, Read] = {}
    skipped: dict[str, tuple[str, int | None]] = {}
    total = 0
    seen = 0
    entries = 0
    pending: list[tuple[Path, str, int]] = [(tree, "", 0)]
    while pending:
        folder, prefix, depth = pending.pop()
        try:
            with os.scandir(folder) as listing:
                found = []
                for entry in listing:
                    entries += 1
                    if entries > bounds.max_entries:
                        raise Setup("tree_over_bound: more than " + str(bounds.max_entries) + " directory entries")
                    found.append(entry)
        except OSError as error:
            raise Setup("cannot list " + (prefix or ".") + ": " + str(error.strerror)) from error
        below: list[tuple[Path, str, int]] = []
        for entry in sorted(found, key=lambda e: e.name):
            rel = prefix + entry.name
            info = entry.stat(follow_symlinks=False)
            if stat.S_ISLNK(info.st_mode):
                skipped[rel] = ("symbolic_link", None)
                continue
            if stat.S_ISDIR(info.st_mode):
                if entry.name == ".git":
                    skipped[rel] = ("git_folder", None)
                    continue
                if depth + 1 > bounds.max_depth:
                    raise Setup("tree_over_bound: deeper than " + str(bounds.max_depth) + " at " + rel)
                below.append((Path(entry.path), rel + "/", depth + 1))
                continue
            if not stat.S_ISREG(info.st_mode):
                skipped[rel] = ("not_regular", None)
                continue
            seen += 1
            if seen > bounds.max_files:
                raise Setup("tree_over_bound: more than " + str(bounds.max_files) + " files")
            if info.st_size > bounds.max_file_bytes:
                skipped[rel] = ("file_over_bound", info.st_size)
                continue
            fd = os.open(entry.path, os.O_RDONLY | os.O_NOFOLLOW)
            with os.fdopen(fd, "rb") as stream:
                data = stream.read(bounds.max_file_bytes + 1)
            if len(data) > bounds.max_file_bytes:
                skipped[rel] = ("file_over_bound", len(data))
                continue
            total += len(data)
            if total > bounds.max_total_bytes:
                raise Setup("tree_over_bound: more than " + str(bounds.max_total_bytes) + " bytes")
            try:
                decoded = data.decode("utf-8")
            except UnicodeDecodeError:
                skipped[rel] = ("not_utf8", len(data))
                continue
            files[rel] = Read(data, text_of(decoded))
        pending.extend(reversed(below))
    return Tree(files, skipped, entries)


@dataclass(frozen=True)
class FormedUnit:
    stack: str
    profile: str
    kind: str
    path: str
    files: tuple[tuple[str | None, str], ...]
    stdin: str
    input_bytes: int
    input_sha256: str | None
    snapshot: bool
    over_cap: bool
    incomplete: tuple[tuple[str, str], ...]

    def row(self) -> dict[str, object]:
        return {"stack": self.stack, "profile": self.profile, "kind": self.kind, "path": self.path,
                "files": [[role, path] for role, path in self.files], "stdin": self.stdin,
                "input_bytes": self.input_bytes, "input_sha256": self.input_sha256, "snapshot": self.snapshot,
                "over_cap": self.over_cap, "incomplete": [[path, why] for path, why in self.incomplete]}


class Former:
    """Forms units, hashing each unit's bytes as they are framed and keeping only the length and the digest."""

    def __init__(self, tree: Tree, limit: int) -> None:
        self.tree = tree
        self.limit = limit
        self.formed = 0

    def size(self, path: str) -> int | None:
        if path in self.tree.files:
            return len(self.tree.files[path].data)
        return self.tree.skipped[path][1] if path in self.tree.skipped else None

    def form(self, road: Road, kind: str, path: str, parts: dict[str, str] | None, snapshot: bool, cap: int,
             missing: list[tuple[str, str]]) -> FormedUnit:
        collector = road.collector
        if collector is None or collector.stdin is None or road.max_roles is None:
            raise Setup(road.path + " states no road to form units on")
        if parts is None:
            named: tuple[tuple[str | None, str], ...] = ((None, path),)
            sizes = [self.size(path)]
            roles = 1
        else:
            named = tuple((role, p) for role, p in sorted(parts.items()))
            sizes = [None if self.size(p) is None else 8 + len(role.encode("utf-8")) + (self.size(p) or 0)
                     for role, p in sorted(parts.items())]
            roles = len(parts)
        known = sum(s for s in sizes if s is not None)
        over = known > cap or roles > road.max_roles
        digest: str | None = None
        if not over and not missing:
            self.formed += known
            if self.formed > self.limit:
                raise Setup("tree_over_bound: more than " + str(self.limit) + " bytes formed into units")
            h = hashlib.sha256()
            if parts is None:
                h.update(self.tree.files[path].data)
            else:
                for role, p in sorted(parts.items()):
                    for field in (role.encode("utf-8"), self.tree.files[p].data):
                        h.update(struct.pack(">I", len(field)))
                        h.update(field)
            digest = h.hexdigest()
        return FormedUnit(road.stack, road.profile, kind, path, named, collector.stdin, known, digest, snapshot, over,
                          tuple(sorted(missing)))


def resolve(roads: list[Road], tree: Tree, limit: int) -> tuple[list[FormedUnit], list[dict[str, str]]]:
    live = [r for r in sorted(roads, key=lambda r: r.stack) if r.states_units()]
    former = Former(tree, limit)
    units: list[FormedUnit] = []
    undecided: list[dict[str, str]] = []
    groups: dict[tuple[str, str, str], str] = {}
    names = sorted(set(tree.files) | set(tree.skipped))
    for path in names:
        parent, name = posixpath.split(path)
        folded = name.lower()
        read = tree.files.get(path)
        why = None if read is not None else tree.skipped[path][0]
        if why == "git_folder":
            continue
        for road in live:
            for group in road.groups:
                if name in group.triggers:
                    groups.setdefault((road.stack, group.kind, parent), path)
            for unit in road.units:
                if read is not None:
                    found = select(unit.select, folded, read.body)
                    if found is None:
                        undecided.append({"stack": road.stack, "kind": unit.kind, "path": path,
                                          "reason": "line_over_bound"})
                        continue
                    if not found:
                        continue
                    missing: list[tuple[str, str]] = []
                else:
                    taken = [s for s in unit.select if s.takes_name(folded)]
                    if not taken:
                        continue
                    if all(s.reads_text() for s in taken):
                        undecided.append({"stack": road.stack, "kind": unit.kind, "path": path,
                                          "reason": str(why)})
                        continue
                    missing = [(path, str(why))]
                if unit.role is None:
                    units.append(former.form(road, unit.kind, path, None, unit.snapshot, unit.max_bytes, missing))
                    continue
                parts = {unit.role: path}
                for companion in unit.companions:
                    sibling = posixpath.join(parent, companion.sibling)
                    if sibling in tree.files:
                        parts[companion.role] = sibling
                    elif sibling in tree.skipped:
                        parts[companion.role] = sibling
                        missing.append((sibling, tree.skipped[sibling][0]))
                units.append(former.form(road, unit.kind, path, parts, unit.snapshot, unit.max_bytes, missing))
    for (stack, kind, parent), path in sorted(groups.items()):
        road = next(r for r in live if r.stack == stack)
        group = next(g for g in road.groups if g.kind == kind)
        parts: dict[str, str] = {}
        missing = []
        for role in group.roles:
            member = posixpath.join(parent, role)
            if member in tree.files:
                parts[role] = member
            elif member in tree.skipped:
                parts[role] = member
                missing.append((member, tree.skipped[member][0]))
        units.append(former.form(road, kind, path, parts, False, group.max_bytes, missing))
    return (sorted(units, key=lambda u: (u.path, u.stack, u.kind)),
            sorted(undecided, key=lambda r: (r["path"], r["stack"], r["kind"])))


def write_out(doc: object, out: Path | None) -> None:
    data = dump(doc)
    if out is None:
        sys.stdout.write(data.decode("ascii"))
        return
    if out.is_symlink():
        raise Setup("the out path is a symbolic link")
    out.write_bytes(data)


def plural(n: int, word: str) -> str:
    return str(n) + " " + word + ("" if n == 1 else "s")


def main(argv_in: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0],
                                     epilog="tools/INPUT-ROAD.md describes the road format.")
    verbs = parser.add_subparsers(dest="verb", required=True)
    helps = {
        "check": "check every road against the packs and, for the kernel's collector, against the kernel source",
        "catalog": "per pack stack and per pack: obligations, fact kinds, road summary and whether it can be bound",
        "kit-members": "print the files a release kit carries for the roads, once check holds",
        "resolve": "form the units the roads select from a repository tree",
    }
    for name in ("check", "catalog", "kit-members", "resolve"):
        sub = verbs.add_parser(name, help=helps[name], description=helps[name])
        sub.add_argument("--repo", type=Path, required=True,
                         help="the source checkout (for resolve: a checkout or a release kit) holding kernel/roads")
        if name != "kit-members":
            sub.add_argument("--out", type=Path, help="write the JSON report here instead of standard output")
        if name == "resolve":
            sub.add_argument("--tree", type=Path, required=True, help="the repository tree to select files from")
            sub.add_argument("--max-entries", type=int, default=16384,
                             help="most directory entries of any type (files, folders, links, others)")
            sub.add_argument("--max-files", type=int, default=4096, help="most regular files")
            sub.add_argument("--max-depth", type=int, default=32, help="most folder levels below the tree")
            sub.add_argument("--max-total-bytes", type=int, default=64 * 1024 * 1024,
                             help="most bytes read in all; text built to slow the line-scanning patterns was measured "
                             "at about 3 seconds of processor time a MiB, so the default allows minutes")
            sub.add_argument("--max-file-bytes", type=int, default=4 * 1024 * 1024,
                             help="most bytes of one file; a larger file is listed under skipped")
            sub.add_argument("--max-formed-bytes", type=int, default=256 * 1024 * 1024,
                             help="most bytes hashed into units in all")
    args = parser.parse_args(argv_in)
    repo = Path(args.repo).resolve()
    try:
        if args.verb in ("check", "kit-members"):
            checked = check(repo)
            for finding in checked.findings:
                print("input_road check: " + finding.where + ": " + finding.word + ": " + finding.detail,
                      file=sys.stderr)
            for name in checked.no_road:
                print("input_road check: " + name + ": no_road: the pack stack " + name + " has no road (listed, "
                      "not a fault)", file=sys.stderr)
            if args.verb == "kit-members":
                if not checked.findings:
                    sys.stdout.write(dump(kit_members(checked.good)).decode("ascii"))
                return 1 if checked.findings else 0
            report = {"schema": CHECK_SCHEMA, "roads": sorted(r.path for r in checked.good),
                      "stacks": [s.name for s in checked.stacks], "no_road": list(checked.no_road),
                      "faults": [f.row() for f in checked.findings]}
            if args.out is not None:
                write_out(report, args.out)
            print("input_road check: " + plural(len(checked.good), "road") + " hold, "
                  + plural(len(checked.stacks), "pack stack") + ", " + str(len(checked.no_road)) + " without a road, "
                  + plural(len(checked.findings), "fault"))
            return 1 if checked.findings else 0
        if args.verb == "catalog":
            doc = catalog(repo)
            write_out(doc, args.out)
            if args.out is not None:
                rows = doc["stacks"]
                rows = rows if isinstance(rows, list) else []
                yes = sum(1 for r in rows if isinstance(r, dict) and r.get("bindable") == "yes")
                print("input_road catalog: " + plural(len(rows), "pack stack") + ", " + str(yes) + " bindable")
            return 0
        roads, findings, _ = load_roads(repo)
        if findings:
            for finding in findings:
                print("input_road resolve: " + finding.where + ": " + finding.word + ": " + finding.detail,
                      file=sys.stderr)
            raise Setup("roads_invalid: a road does not parse")
        bounds = Bounds(args.max_entries, args.max_files, args.max_depth, args.max_total_bytes, args.max_file_bytes,
                        args.max_formed_bytes)
        if min(bounds.max_entries, bounds.max_files, bounds.max_depth, bounds.max_total_bytes, bounds.max_file_bytes,
               bounds.max_formed_bytes) < 1:
            raise Setup("every bound is at least 1")
        tree_path = Path(args.tree)
        if tree_path.is_symlink() or not tree_path.is_dir():
            raise Setup("the tree is not a plain folder")
        tree = walk(tree_path.resolve(), bounds)
        units, undecided = resolve(roads, tree, bounds.max_formed_bytes)
        write_out({"schema": SELECTION_SCHEMA, "roads": sorted(r.path for r in roads), "tree_files": len(tree.files),
                   "tree_entries": tree.entries,
                   "skipped": [[path, why] for path, (why, _) in sorted(tree.skipped.items())],
                   "undecided": undecided, "units": [u.row() for u in units]}, args.out)
        if args.out is not None:
            print("input_road resolve: " + str(len(tree.files)) + " files read, " + plural(len(units), "unit") + ", "
                  + str(len(tree.skipped)) + " skipped, " + str(len(undecided)) + " undecided")
        return 0
    except (Setup, OSError) as error:
        print("input_road " + args.verb + ": " + str(error), file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
