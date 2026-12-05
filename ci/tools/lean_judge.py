#!/usr/bin/env python3
"""The data half of the judge of Lean exports: it reads an export's bytes, pins the library's records in it exactly,
applies the axiom rules, reads the listing against the export, groups the modules, and judges reach and statements.

    python3.14 -I -B ci/tools/lean_judge.py scan   --pins JUDGE.json --export E.ndjson [--listing L.ndjson] [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py pin    --pins JUDGE.json --reference B.ndjson --export E.ndjson [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py axioms --pins JUDGE.json --reference B.ndjson --export E.ndjson
                                                   --allowed ALLOWED.json [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py cross  --pins JUDGE.json --export E.ndjson --listing L.ndjson [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py groups --tree TREE --lakefile LAKEFILE.toml [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py reach  --pins JUDGE.json --reference B.ndjson --source-tree T.ndjson --export E.ndjson
                                                   --from-roots ROOTS.json --may-reach ADMITTED.json [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py statement --pins JUDGE.json --export E.ndjson --x-terms X.ndjson
                                                   --want-pairs PAIRS.json [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py same  --pins JUDGE.json --reference B.ndjson --source-tree T.ndjson
                                                  --initial-export A.ndjson --export E.ndjson [--out R.json]
    python3.14 -I -B ci/tools/lean_judge.py plain --pins JUDGE.json --reference B.ndjson --source-tree T.ndjson
                                                  --export E.ndjson --named-type TYPE.json --data-types DATA.json [--out R.json]

The tool reads its inputs and writes one file, its report (with --out). It opens the files named on its command line
and the tree it is given, and nothing else. It starts no process, opens no network connection, imports only the
standard library, and never runs or imports a file of the tree under judgement. An export is data: it is parsed as
JSON lines and never evaluated.

B is the reference export of the library: the release's exporter run on `Init` alone, in an empty directory, made fresh
in every run; it must equal the pins in JUDGE.json (sha256, byte count, constant count) and hold the anchor theorem.
E is the export under judgement. Every mode that reads an export runs the byte scan over it first, in the same pass
over the same bytes the later rules read.
T is a third export: of the tree's own Lean files that a caller names, and of nothing else of the tree.
A is the first export: of a tree in which the judged file stood with the tree's own files and nothing else.
THE FILE'S CONSTANTS are the constant records of A whose names neither B nor T holds (names compared by parts).
DATA TYPES is a JSON list of names, each the name of inductive data of T that a field of a plain type may name: an
inductive type record of T, held as a walked type's own head is (no parameter, no index, no universe parameter, and
its own type the sort of data).
ROOTS is a JSON list of one or more names, none twice: the constants of E whose reach among the tree's constants is
judged.
PAIRS is a JSON list of one or more objects, each the name of a theorem and the indices in X of the expressions that
are its expected type and its expected value (the value's index may be null: the type alone is then held).

Rules (each refusal is one line `REFUSED <rule> <what>`):

The byte scan.
  scan-too-large             the file is larger than the pins' max_export_bytes; refused before it is parsed.
  scan-empty                 the file holds no byte.
  scan-not-json              a line that is not one JSON object in UTF-8 ending in a newline (a NaN, an infinity,
                             an empty line or a last line with no newline included); the line number is named.
  scan-too-deep              a line nested deeper than 64 lists and objects. No record of the closed list is nested
                             more than 6 deep, so the line is no record whether the decoder reads it or gives up at
                             the machine's own limit, and the refusal is the same either way. Decided on the line.
  scan-unknown-kind          a line whose object is of no record kind on the closed list below.
  scan-repeated-key          a key repeated in one object, at any depth.
  scan-keys                  a record whose keys are not exactly the set its kind has, at every depth the kind
                             defines (a key missing or a key added).
  scan-value                 a field whose value is not of the form its kind gives it (an index that is not a
                             natural number, a flag that is not true or false, a word outside its closed list).
  scan-index-before-definition  a name, level or expression index used before the line that defines it.
  scan-index-defined-twice   a name, level or expression index defined a second time (name 0 and level 0 are
                             defined before the first line: the anonymous name and the level zero).
  scan-index-order           an index defined out of the exporter's order (each table numbers its records 0, 1, 2,
                             ... in the order of their lines).
  scan-not-written-form      a line that is not byte-equal to this tool's own writing of what it parsed from it:
                             keys sorted, no space, the exporter's number and string forms. Read first over the
                             whole library export and both small exports, where every line can be written back so.
  scan-lone-surrogate        a line holding a string (a value or a key) with a lone surrogate, written as its \\u
                             code form: it is no Unicode text, so no digest is taken of the record. Decided on the
                             line.
  scan-safety                a definition whose safety word is not `safe` (the word is on the closed list below, and
                             the record is read on). Over the library export and both small exports every
                             definition's word is `safe`. Decided on the line.
  scan-unsafe                a record whose unsafe flag (isUnsafe) is true, in any of the five places that carry it:
                             an axiom, an opaque constant, and an inductive record's types, constructors and
                             recursors. The flag is true or false, so the record is read on and the refusal is one
                             line for the record, naming each place. Over the library export and both small exports
                             every flag is false. Decided on the line.
  scan-meta                  the first line is not the exporter's meta record, a meta record appears on another
                             line, or it differs from the pinned meta record (exporter, format and Lean versions).
  scan-duplicate-constant    a second constant record for one name.
  scan-unknown-constant      a constant that names a constant no constant record of the file declares: in its
                             type, its value or its recursor rules' right-hand sides (a projection's structure name
                             included), an inductive type's all or ctors, a constructor's induct, or a recursor's
                             all or a rule's ctor. Only the all of a definition, a theorem or an opaque constant is
                             not held to this: the exporter leaves out unsafe constants, which a safe definition's
                             all can name (over the library export, 5 such names; over each small export, 2; none
                             in any other field). Decided from the file's records by name.
  scan-listing-count         given the listing program's output for the same file (--listing), its last line's
                             `count` or `map_size` is not this tool's own count of constant records.
The exact library pin.
  pin-reference              the reference export is not the pinned one: its sha256, byte count or constant count
                             differs from the pins, or it lacks the anchor theorem.
  pin-missing                a constant record of B has no record of the same name in E. Names are compared as
                             their full sequence of string and number parts, so `a.b` as one string part and `a`,
                             `b` as two parts are different names.
  pin-differs                a constant record of B and the record of the same name in E differ in a field: the
                             kind, the universe parameter names in order, the type, the value, or another field of
                             the kind (named). At most twenty records are named.
  In the pin mode both rules compare B with E; in the reach and the plain mode B with T, then T with E; in the same
  mode B with T, then T with A, then T with E; each refusal naming both (A as the first export).
  The pin mode prints exactly `of B's N records: M are in E equal, D differ, X are missing`; it holds only when M = N.
  The reach, same and plain modes run their pins before anything of their own, print no such line for them, and print
  `not made` when one does not hold, with the pin's own refusal lines and no rule of their own. Each pin's counts
  (records, equal, differ, missing) are in the report of the reach, same and plain modes, in its `pin`, a list in the
  order the pins ran (the one that did not hold last; a pin after it is not taken), whether or not each held. The
  reach mode's are also in its `reach` value's `pins`, which a report of a reach mode that was not made does not
  hold.
The axiom rules.
  axiom-not-in-reference     an axiom E declares that B does not declare.
  axiom-quot-not-in-reference  a quot record of E whose name B does not declare as a quot record. A quot record is
                             a type with no value, so a new one is an axiom by another kind; the pin holds the
                             fields of every record B has. Decided from the two files' records by name and kind.
  axiom-reached              a constant of E reaches an axiom outside the allowed list. The way runs through the
                             type and the value of every constant on it; for inductive data also through each
                             constructor, each recursor and the right-hand side of each recursor rule, and from any
                             member of a mutual block (type, constructor, recursor) to every other member of the
                             block. The refusal names the constant, the axiom and one path of constants between them.
                             The allowed list is read from a JSON list of names given by --allowed; it is not
                             written in this tool or its pins.
The cross-reading against the release's parser (the listing program's output, read as data).
  listing-form               a line of the listing that is not in the closed form below (or not in written form).
  listing-missing            a constant of the export that the listing lacks.
  listing-extra              a constant in the listing that the export lacks.
  listing-disagrees          a constant on which the listing and this tool's own reading differ: its kind, its
                             universe parameter names, or the names it refers to.
  listing-axioms             the listing's declared axioms are not the export's.
  listing-count              the listing's last line's counts are not the export's (count and map_size the number
                             of constants, axioms the number of axiom lines and of declared axioms).
The reach mode.
  reach-root-missing         a root that is the name of no constant record of the export.
  reach-root-in-tree         a root that is the name of a constant record of the tree.
  reach-outside-admitted     a root that reaches a constant of the tree that is under no admitted name.
The statement mode.
  statement-x-constant       a constant record in the terms file X, which holds none.
  statement-missing          a pair whose name is the name of no constant record of the export.
  statement-not-theorem      a pair whose name is a record of the export that is not a theorem.
  statement-universe-parameters  a pair whose theorem has universe parameters.
  statement-type-differs     a pair whose theorem's type is not the expression of X at the pair's type index.
  statement-value-differs    a pair whose theorem's value is not the expression of X at the pair's value index.
The same mode. Its three pins first: the reference in the tree, the tree in the first export, the tree in the export.
  same-no-file-constant      a first export every constant record of which is the reference's or the tree's.
  same-missing               the first of the file's constants, in the order of A, with no record of its name in E.
  same-differs               the first of the file's constants, in the order of A, whose record in E differs in a
                             field (the fields named, no value), or in its kind (the word kind alone).
The plain mode. Its two pins first: the reference in the tree, the tree in the export.
  A field's type is admitted when it is one of three kinds. (1) One of the library's seven admitted types, each with
  the count of type arguments it takes: String 0, Nat 0, Int 0, Bool 0, List 1, Option 1, Prod 2; each taken only as
  the reference's inductive type of that name (`String`, `Nat`, ... as one string part each) with every universe
  argument the level zero, standing alone when it takes 0 arguments and applied to exactly its count otherwise.
  (2) A name of DATA TYPES. (3) An inductive type of the file (named by an inductive type record of E that neither B
  nor T holds), walked in turn under the same rules.
  plain-data-type-not-in-tree  a name of DATA TYPES that is not the name of an inductive type record of T.
  plain-type-not-of-file     a TYPE that is not the name of an inductive type record of E that neither B nor T holds.
  plain-type-parameters      a walked type with a parameter, an index or a universe parameter.
  plain-type-sort            a walked type whose own type is not the sort of data, the sort of level one (a
                             proposition, or any other type).
  plain-type-no-constructor  a walked type with no constructor.
  plain-type-one-value       a walked type with exactly one constructor, which has no field.
  plain-constructor-form     a constructor whose type is not its fields then the walked type, or a constructor
                             name whose record is of another kind.
  The seven field rules below are applied to a field's type and to each argument of an admitted library type inside
  it, at any depth (a List of functions is refused as a function); "the term" in each line is that type or argument.
  plain-field-function       a field whose term is a function type.
  plain-field-sort           a field whose term is a sort.
  plain-field-bound-variable  a field whose term is a bound variable (one bound by an earlier field, or a loose one).
  plain-field-projection     a field whose term is a projection.
  plain-field-literal        a field whose term is a literal (a bound variable whose index is above the export's
                             count of terms is read as one; either is refused).
  plain-field-constant       a field whose term is a constant that is none of the admitted kinds above: not one of
                             the four library types of 0 arguments, not a name of DATA TYPES, not a type of the file.
  plain-field-other          a field whose term is an application or a term of any other form that is not admitted:
                             an application whose head is not List, Option or Prod as (1) admits them, with its count.
  plain-constructor-no-record  a constructor name of a walked type with no constant record in the export (the name
                             as the export gives it).
  plain-data-type-head       a name of DATA TYPES whose inductive type record of T has a parameter, an index or a
                             universe parameter, or whose own type is not the sort of data (a proposition, or any
                             other type); the mode is not made.
The module groups (refuse nothing).

Closed list of rule names (the only names this tool prints after REFUSED):
"""

import argparse
import array
import hashlib
import json
import os
import re
import sys
import tomllib
from pathlib import Path

RULES = (
    "scan-too-large", "scan-empty", "scan-not-json", "scan-unknown-kind", "scan-repeated-key", "scan-keys",
    "scan-value", "scan-index-before-definition", "scan-index-defined-twice", "scan-index-order",
    "scan-not-written-form", "scan-too-deep", "scan-lone-surrogate", "scan-safety", "scan-unsafe", "scan-meta",
    "scan-duplicate-constant", "scan-unknown-constant", "scan-listing-count",
    "pin-reference", "pin-missing", "pin-differs",
    "axiom-not-in-reference", "axiom-quot-not-in-reference", "axiom-reached",
    "listing-form", "listing-missing", "listing-extra", "listing-disagrees", "listing-axioms", "listing-count",
    "reach-root-missing", "reach-root-in-tree", "reach-outside-admitted",
    "statement-x-constant", "statement-missing", "statement-not-theorem", "statement-universe-parameters",
    "statement-type-differs", "statement-value-differs",
    "same-no-file-constant", "same-missing", "same-differs",
    "plain-data-type-not-in-tree", "plain-type-not-of-file", "plain-type-parameters", "plain-type-sort",
    "plain-type-no-constructor", "plain-type-one-value", "plain-constructor-form",
    "plain-field-function", "plain-field-sort", "plain-field-bound-variable", "plain-field-projection",
    "plain-field-literal", "plain-field-constant", "plain-field-other", "plain-constructor-no-record",
    "plain-data-type-head",
)
__doc__ += "  " + "\n  ".join(RULES) + "\n" + """
Closed list of record kinds, each with its exact keys, as the pinned release's exporter writes them
(LeanExport/Basic.lean: dumpName, dumpLevel, dumpExprAux, dumpConstant, dumpRecRule, exportMetadata) and its parser
reads them (LeanExport/Parse.lean: parseItem and the parse* functions it calls). Index kinds: `in` a name index, `il`
a level index, `ie` an expression index; `[in]` a list of name indices; `[il]` a list of level indices.
  meta             {meta: {exporter: {name, version}, format: {version}, lean: {githash, version}}}  (line 1 only)
  name.str         {in, str: {pre: in, str: string}}
  name.num         {in, num: {pre: in, i: natural}}
  level.succ       {il, succ: il}
  level.max        {il, max: [il, il]}
  level.imax       {il, imax: [il, il]}
  level.param      {il, param: in}
  expr.bvar        {ie, bvar: natural}
  expr.sort        {ie, sort: il}
  expr.const       {ie, const: {name: in, us: [il]}}
  expr.app         {ie, app: {fn: ie, arg: ie}}
  expr.lam         {ie, lam: {name: in, type: ie, body: ie, binderInfo}}
  expr.forallE     {ie, forallE: {name: in, type: ie, body: ie, binderInfo}}
  expr.letE        {ie, letE: {name: in, type: ie, value: ie, body: ie, nondep: bool}}
  expr.proj        {ie, proj: {typeName: in, idx: natural, struct: ie}}
  expr.natVal      {ie, natVal: decimal string}
  expr.strVal      {ie, strVal: string}
  axiom            {axiom: {name: in, levelParams: [in], type: ie, isUnsafe: bool}}
  def              {def: {name: in, levelParams: [in], type: ie, value: ie, hints, safety, all: [in]}}
  thm              {thm: {name: in, levelParams: [in], type: ie, value: ie, all: [in]}}
  opaque           {opaque: {name: in, levelParams: [in], type: ie, value: ie, all: [in], isUnsafe: bool}}
  quot             {quot: {name: in, levelParams: [in], type: ie, kind}}
  inductive        {inductive: {types: [T], ctors: [C], recs: [R]}}
    T              {name: in, levelParams: [in], type: ie, numParams, numIndices, all: [in], ctors: [in],
                    numNested, isRec: bool, isReflexive: bool, isUnsafe: bool}
    C              {name: in, levelParams: [in], type: ie, induct: in, cidx, numParams, numFields, isUnsafe: bool}
    R              {name: in, levelParams: [in], type: ie, all: [in], numParams, numIndices, numMotives, numMinors,
                    rules: [{ctor: in, nfields, rhs: ie}], k: bool, isUnsafe: bool}
  binderInfo is one of default, implicit, strictImplicit, instImplicit; hints one of "opaque", "abbrev",
  {regular: natural}; safety one of safe, unsafe, partial; kind one of type, ctor, lift, ind. Numbers are naturals.
  The exporter can also write expr.mdata {ie, mdata: {data, expr}}, but only when run with --export-mdata, which the
  pinned run does not pass: it is not on the closed list, and a line of it is refused (scan-unknown-kind).

Digests (the pin compares these, never a printed form or a line of the file). Each is sha256 over a tag and the
record's fields in a fixed order per tag; a digest field is its 32 bytes, every other field is its length (8 bytes)
then its bytes, a list is its length then its items, so two different records never give the same input.
  name             anonymous: tag only; str: digest of pre, the string's UTF-8; num: digest of pre, the decimal.
  level            zero: tag only; succ: digest; max, imax: two digests; param: the name's digest.
  expression       bvar: the index; sort: the level's digest; const: the name's and each level's digest; app: fn,
                   arg; lam, forallE: type, body; letE: type, value, body, nondep;
                   proj: type name, idx, struct; natVal: the decimal; strVal: the UTF-8.
  constant         the tag is the kind; then the name, the universe parameter names in order and every other field
                   of the kind (for def: type, value, hints, safety, all; for an inductive type, constructor or
                   recursor every field of T, C or R above, each recursor rule's ctor, nfields and rhs).
  A binder's name and binderInfo are read and held to their form, and left out of the digest: the exporter shares
  terms by Lean's own equality, which ignores both, so one term keeps the binder name of the first place it was met
  and the same constant carries different binder names in two exports (Bool.not's type binds `x` in one export of
  the library's prelude and `y` in another). The kernel ignores them too.
  Each record is hashed once, from the digests of the records it points to, so a shared sub-term is hashed once and
  two exports give the same digest for the same name, level or term whatever numbering either used. Lean's own term
  hash is not used: it could only refuse early, never accept.

The written form (the scan's byte comparison, the listing's, and the order of a listing line's referred-to names).
Keys sorted, no space, numbers as naturals, and each string, a value or a key, written one character at a time by the
rule of the release's printer (src/lean/Lean/Data/Json/Printer.lean, lines 36 to 62, release 4.35.0): a double quote
and a backslash with a backslash before them, a line feed as backslash and n, a carriage return as backslash and r,
every other character below U+0020 as backslash, u and four lower-case hex digits, and every other character as itself
(U+007F and every character above it included, one above U+FFFF as one character, never as two \\u forms). Python's own
encoder is not used to write a string: it writes U+0008, U+0009 and U+000C as a backslash and b, t or f, which the
exporter never writes. The rule is applied to each character of the parsed string; no encoder's output is read a
second time. After this rule a line that scans equals its written form byte for byte, and that is what a digest over
the written form rests on; this tool takes no digest over the written form (its digests are over a record's parts).
Not established: that this rule is the pinned release's printer's rule beyond a reading of that file and of its output
on the 32 characters below U+0020 and U+007F, made outside the rows: no view of this tool's rows runs Lean, and the
rows may hold no Lean text. The work that would establish it: a standing row that runs the release's own JSON module
on each of those characters and holds this tool's writing to its output, so that a release whose rule moves turns a
row.

The listing program, ci/judge/ExportListing.lean.txt, is gate code written in Lean, kept under a name the Lean gate
does not walk (it does not end .lean). It is run only from the base's copy, by the pinned `lean`, with the release's
own library on its path, after it is copied to a name ending .lean in a scratch directory outside the tree:
    lean --run ExportListing.lean <export.ndjson> > <listing.ndjson>
It takes one argument, reads that file and nothing else, writes only to standard output and imports only the release's
own library. Its reviewers read it raw, like any gate tool. This tool never starts it: every mode takes its output as
a file. Its output is a closed form, one JSON object per line, in written form (keys sorted, no space):
  a constant       {kind, levels, name, refs}: name the constant's name as a list of parts (a string or a natural
                   each); kind one of axiom, def, theorem, opaque, quot, inductive, constructor, recursor; levels the
                   universe parameter names in order, each a list of parts; refs the names the constant's fields
                   refer to (every constant in its type, value and recursor rule right-hand sides, a projection's
                   structure name included, as Lean's getUsedConstants reads them, and the names in
                   its all, ctors, induct and rule ctor fields), each once, sorted by their written form.
  an axiom         {axiom: name} for each axiom the export declares, after every constant line.
  the last line    {axioms, count, map_size}.

The module groups. The walked modules are every .lean file under the Lean roots of the lakefile given (read as the
Lean gate reads them: a root or glob X.Y covers X/ and X.lean under srcDir; the directories .lake, build and .git and
paths matched by the NEVER rule are skipped).
  The lakefile's form, the only one read: `lean_lib` is present and is a list of one or more tables; each table holds
  `roots`, a list of one or more texts; `globs`, where a table holds it, is a list of texts; `srcDir`, where the file
  holds it, is a text. No other key is read and none is judged; what a root's text holds is not judged. A lakefile
  that parses and is not of that form is a setup error (exit 2, one line), and so is one its reader cannot read or
  parse, for any cause the reader gives (a value nested deeper than the interpreter's limit among them).
  The walk enters the tree's root and every folder beneath it but those of a skipped name, in name order, and never
  follows a link to a folder. Where the root or a folder it enters cannot be listed, or holds a name (of a file or a
  folder, a skipped name among them) that is not valid UTF-8, or holds a name whose kind cannot be read (whether it
  is a folder, or whether it is a link; such a name is never taken for a file), the mode ends there with exit 2 and
  one line naming that folder by its path under the root in the code form (the root as `.`), and none of such a
  name's own bytes: one line, for the first fault the walk meets. No group is printed and no report is written from a tree read in
  part. A module declares a top-level `main` when, in its text with
comments and string and character literals blanked, a command at the start of a line (after optional attributes
`@[...]` on the same line and the modifiers private, protected, public, noncomputable, partial, unsafe) is `def`,
`abbrev` or `opaque` followed by the name `main` or `«main»`, while no `namespace` is open (sections do not count);
`_root_.main` counts at any depth. A comment or a string that holds the words is not one; a `main` inside a namespace
is not top-level. One group holds every module that declares no top-level `main`; each module that declares one is a
group of its own, exported with its imports. The groups print as one JSON value: the large group first, then each
module alone, in module name order.
  Limits of that reading: a `main` made by a macro, by `export`, by an attribute or modifier on an earlier line than
  the `def`, by `set_option ... in` before it on the same line, by a `namespace` or `end` the blanking misreads, or
  written in any other form than above is not seen. The two ways to be wrong cost this: a `main` the reading misses
  puts its module in the large group, whose export then fails (two `main`s in one environment), which is a refusal and
  never a pass; a module sorted alone without need costs one more export.

Not established: that this tool's reading of a record is the release parser's reading beyond the checks above (the
byte scan, the written form, and the cross-reading of name, kind, universe parameters and referred-to names). The work
that would establish it: the comparison made inside Lean, in one process, of the reference and the export as the
release's parser reads them.

Not established: that a constructor, recursor or inductive-type record of the export is one Lean's kernel accepted; the
data half reads records and does not check them. Work that would establish it: a replay of the export's records
through the release's kernel. Today the guard is that the module was compiled with the kernel's check on.

Exit 0 when nothing is refused, 1 when something is, 2 for a file it cannot read, a tree that is no directory,
a command line it cannot use, a tree whose root or a folder the walk enters cannot be listed or holds a name that is
not valid UTF-8 or whose kind cannot be read, a lakefile that cannot be read or parsed or is not of the form above,
and a report that cannot be encoded or a report path that cannot be written.
With --out it writes a JSON report: the pin {records, equal, differ,
missing} in the pin mode, `pin` as a list of such objects in the reach, same and plain modes, the axioms declared, the
groups, `reach`, `statement`, `same` or `plain` in those modes, every refusal as {rule, what} (the `what` is the
text of the printed line), and for each export read an entry in `files`: for one refused before it is parsed (an
empty file, or one above the pins' limit) its role and its size in bytes under `bytes`, and no digest. The report is
encoded first, then written whole to a new file beside the path (the path with `.part` added, made by exclusive
creation; where that name stands already the report path cannot be written) and renamed onto the path, so the path
holds the whole report or what stood there before. Every name of a constant and every path under the tree that a
line prints is written in the code form of show_name (U+0085, U+2028 and U+2029 beside the characters below
U+0020); a path given on the command line is printed as given. A line that names a path under the tree gives, of an
error of the operating system, its short reason alone, and of a text that cannot be decoded, the tool's own words;
never the interpreter's own text of the error, which writes the path again in its own form.
"""

SCHEMA = "assure-core.lean-judge-report/v1"
PINS_SCHEMA = "assure-core.judge.pins/v1"
NAT = "nat"
IN, IL, IE, BOOL, STR, NATSTR = "in", "il", "ie", "bool", "str", "natstr"
LIST_IN, LIST_IL = "[in]", "[il]"
BINDER = ("enum", ("default", "implicit", "strictImplicit", "instImplicit"))
SAFETY = ("enum", ("safe", "unsafe", "partial"))
QKIND = ("enum", ("type", "ctor", "lift", "ind"))
HINTS = "hints"
PAIR_IL = "[il,il]"
RULE = {"ctor": IN, "nfields": NAT, "rhs": IE}
T_KEYS = {"name": IN, "levelParams": LIST_IN, "type": IE, "numParams": NAT, "numIndices": NAT, "all": LIST_IN,
          "ctors": LIST_IN, "numNested": NAT, "isRec": BOOL, "isReflexive": BOOL, "isUnsafe": BOOL}
C_KEYS = {"name": IN, "levelParams": LIST_IN, "type": IE, "induct": IN, "cidx": NAT, "numParams": NAT,
          "numFields": NAT, "isUnsafe": BOOL}
R_KEYS = {"name": IN, "levelParams": LIST_IN, "type": IE, "all": LIST_IN, "numParams": NAT, "numIndices": NAT,
          "numMotives": NAT, "numMinors": NAT, "rules": ("objs", RULE), "k": BOOL, "isUnsafe": BOOL}
# kind -> (index key or None, payload key, payload spec)
KINDS = {
    "name.str": ("in", "str", {"pre": IN, "str": STR}),
    "name.num": ("in", "num", {"pre": IN, "i": NAT}),
    "level.succ": ("il", "succ", IL),
    "level.max": ("il", "max", PAIR_IL),
    "level.imax": ("il", "imax", PAIR_IL),
    "level.param": ("il", "param", IN),
    "expr.bvar": ("ie", "bvar", NAT),
    "expr.sort": ("ie", "sort", IL),
    "expr.const": ("ie", "const", {"name": IN, "us": LIST_IL}),
    "expr.app": ("ie", "app", {"fn": IE, "arg": IE}),
    "expr.lam": ("ie", "lam", {"name": IN, "type": IE, "body": IE, "binderInfo": BINDER}),
    "expr.forallE": ("ie", "forallE", {"name": IN, "type": IE, "body": IE, "binderInfo": BINDER}),
    "expr.letE": ("ie", "letE", {"name": IN, "type": IE, "value": IE, "body": IE, "nondep": BOOL}),
    "expr.proj": ("ie", "proj", {"typeName": IN, "idx": NAT, "struct": IE}),
    "expr.natVal": ("ie", "natVal", NATSTR),
    "expr.strVal": ("ie", "strVal", STR),
    "axiom": (None, "axiom", {"name": IN, "levelParams": LIST_IN, "type": IE, "isUnsafe": BOOL}),
    "def": (None, "def", {"name": IN, "levelParams": LIST_IN, "type": IE, "value": IE, "hints": HINTS,
                          "safety": SAFETY, "all": LIST_IN}),
    "thm": (None, "thm", {"name": IN, "levelParams": LIST_IN, "type": IE, "value": IE, "all": LIST_IN}),
    "opaque": (None, "opaque", {"name": IN, "levelParams": LIST_IN, "type": IE, "value": IE, "all": LIST_IN,
                                "isUnsafe": BOOL}),
    "quot": (None, "quot", {"name": IN, "levelParams": LIST_IN, "type": IE, "kind": QKIND}),
    "inductive": (None, "inductive", {"types": ("objs", T_KEYS), "ctors": ("objs", C_KEYS),
                                      "recs": ("objs", R_KEYS)}),
}
META_KEYS = {"exporter": {"name": STR, "version": STR}, "format": {"version": STR},
             "lean": {"githash": STR, "version": STR}}
RECORD_KINDS = ["meta"] + list(KINDS)
BY_PAYLOAD = {}
for _k, (_ix, _p, _s) in KINDS.items():
    BY_PAYLOAD[(_ix, _p)] = _k
INDEX_KEYS = ("in", "il", "ie")
PAYLOADS = {p for (_, p) in BY_PAYLOAD}
CONST_KIND = {"axiom": "axiom", "def": "def", "thm": "theorem", "opaque": "opaque", "quot": "quot",
              "types": "inductive", "ctors": "constructor", "recs": "recursor"}
LISTING_KINDS = ("axiom", "def", "theorem", "opaque", "quot", "inductive", "constructor", "recursor")
NATSTR_RE = re.compile(r"(0|[1-9][0-9]*)\Z")
MAX_DEPTH = 64  # lists and objects one line may nest; a record of the closed list nests at most 6
TOO_DEEP = "nested deeper than %d lists and objects, which no record is" % MAX_DEPTH
STOP_AFTER = 1000  # a file's scan stops reading after this many refusals: it is refused either way
NAME_LIMIT = 20


class Usage(Exception):
    """A setup error (exit 2): a file this tool cannot read, a command line it cannot use, a tree it cannot read
    whole, a lakefile not of the form read."""


class Refusals:
    def __init__(self):
        self.items = []

    def add(self, rule, what):
        assert rule in RULES, rule
        self.items.append({"rule": rule, "what": what})
        print("REFUSED %s %s" % (rule, what))

    def __len__(self):
        return len(self.items)


# How the release's printer writes one character of a string (a value or a key): a double quote and a backslash with a
# backslash before them, a line feed as backslash and n, a carriage return as backslash and r, every other character
# below U+0020 as backslash, u and four lower-case hex digits, and every other character as itself. A character not in
# this table is written as itself. Python's own encoder writes U+0008, U+0009 and U+000C in short forms instead, so it
# is not used for strings.
_CHAR_FORM = {c: "\\u%04x" % c for c in range(0x20)}
_CHAR_FORM.update({0x22: '\\"', 0x5C: "\\\\", 0x0A: "\\n", 0x0D: "\\r"})


def _string(s):
    return '"' + s.translate(_CHAR_FORM) + '"'


def _write(obj, form=_CHAR_FORM):
    t = type(obj)
    if t is str:
        return '"' + obj.translate(form) + '"'
    if t is dict:
        for k in obj:
            if type(k) is not str:
                raise TypeError("a key that is not a string")
        return "{" + ",".join(['"' + k.translate(form) + '":' + _write(obj[k], form) for k in sorted(obj)]) + "}"
    if t is list or t is tuple:
        return "[" + ",".join([_write(x, form) for x in obj]) + "]"
    if obj is True:
        return "true"
    if obj is False:
        return "false"
    if obj is None:
        return "null"
    if t is int:
        return int.__repr__(obj)
    if t is float:
        if obj != obj or obj in (float("inf"), float("-inf")):
            raise ValueError("not a JSON number: %r" % obj)
        return float.__repr__(obj)
    raise TypeError("not a JSON value: %s" % t.__name__)


def written(obj):
    """The written form: keys sorted, no space, numbers as Python writes a natural, and each string written one
    character at a time by the table above."""
    return _write(obj)


def show(parts):
    """A name by its parts, unambiguous: its parts as a JSON list."""
    return written(list(parts))


_NAME_FORM = dict(_CHAR_FORM)
_NAME_FORM.update({c: "\\u%04x" % c for c in (0x85, 0x2028, 0x2029)})


def code_form(text):
    """A text as the printed lines write it: show's table, with U+0085, U+2028 and U+2029 also in the code form. The
    one function every printed name of a constant and path under a tree goes through."""
    return text.translate(_NAME_FORM)


def show_name(parts):
    """A name by its parts as show writes it, with U+0085, U+2028 and U+2029 also in the code form."""
    return "[" + ",".join('"' + code_form(x) + '"' if type(x) is str else int.__repr__(x)
                          for x in parts) + "]"


def _len(b):
    return len(b).to_bytes(8, "big") + b


def _nat(n):
    return _len(str(n).encode())


def _str(s):
    return _len(s.encode("utf-8"))


def _list(items):
    return len(items).to_bytes(8, "big") + b"".join(items)


def digest(tag, *fields):
    return hashlib.sha256(_len(tag.encode()) + b"".join(fields)).digest()


ANON = digest("name.anon")
ZERO = digest("level.zero")


class _Float:
    def __init__(self, s):
        self.s = s


def _no_constant(s):
    raise ValueError("not a JSON value of the exporter: %s" % s)


def _pairs_dup(pairs):
    seen = set()
    for k, _ in pairs:
        if k in seen:
            raise _Dup(k)
        seen.add(k)
    return dict(pairs)


class _Dup(Exception):
    pass


_DECODER = json.JSONDecoder(parse_constant=_no_constant, parse_float=_Float)


class Export:
    """One export, read once: the byte scan and the records' digests in the same pass over the same bytes."""

    def __init__(self, role):
        self.role = role
        self.sha256 = None
        self.size = 0
        self.lines = 0
        self.by_kind = {"expr.app": 0, "expr.lam": 0, "expr.forallE": 0}
        self.names = [()]          # index -> parts
        self.ndig = [ANON]         # index -> digest
        self.ldig = [ZERO]
        self.edig = bytearray()    # index i -> its digest at bytes 32 i to 32 i + 32
        self.ne = 0                # the number of expressions defined
        self.ech = array.array("q")  # the children of every expression, in order
        self.eoff = array.array("q")  # index -> where its children start in ech
        self.consts = {}           # name digest -> constant
        self.order = []            # name digests in file order
        self.axioms = []           # name digests of declared axioms, in file order
        self.quots = []            # name digests of quot records, in file order
        self.stopped = False


def _deeper(obj, limit):
    """Whether a decoded value nests lists and objects deeper than limit, by a walk with its own stack."""
    stack = [(obj, 1)]
    while stack:
        v, d = stack.pop()
        if d > limit:
            return True
        if type(v) is dict:
            stack.extend((x, d + 1) for x in v.values() if type(x) in (dict, list))
        elif type(v) is list:
            stack.extend((x, d + 1) for x in v if type(x) in (dict, list))
    return False


def _surrogate(obj):
    """Whether a decoded value holds a string (a key or a value) that is no Unicode text, by a walk with its own
    stack."""
    stack = [obj]
    while stack:
        v = stack.pop()
        if type(v) is dict:
            stack.extend(v)
            stack.extend(v.values())
        elif type(v) is list:
            stack.extend(v)
        elif type(v) is str:
            try:
                v.encode("utf-8")
            except UnicodeEncodeError:
                return True
    return False


def _is_nat(v):
    return type(v) is int and v >= 0


def read_export(path, role, pins, refusals):
    """The byte scan, and the digests. Returns the Export, or None when the file was refused before it was parsed."""
    ex = _read_export(path, role, pins, refusals)
    return ex if ex.parsed else None


def _read_export(path, role, pins, refusals):
    """read_export's body: the Export always, its `parsed` False when the file was refused before it was parsed (its
    `size` then the file's size in bytes, its digest not taken)."""
    ex = Export(role)
    ex.parsed = False
    ex.pinned_meta = pins["exporter_meta"]
    start = len(refusals)
    p = Path(path)
    try:
        fh = open(p, "rb")
    except OSError as e:
        raise Usage("%s: cannot read %s (%s)" % (role, path, e.strerror))
    with fh:
        size = os.fstat(fh.fileno()).st_size
        ex.size = size
        limit = pins["max_export_bytes"]
        if size > limit:
            refusals.add("scan-too-large", "%s: %d bytes, above the limit of %d" % (role, size, limit))
            return ex
        if size == 0:
            refusals.add("scan-empty", "%s: the file holds no byte" % role)
            return ex
        ex.parsed = True
        h = hashlib.sha256()
        read = 0
        n = 0

        def refuse(rule, what):
            refusals.add(rule, "%s line %d: %s" % (role, n, what))
            if len(refusals) - start >= STOP_AFTER:
                ex.stopped = True

        for raw in _lines(fh, role, path):
            h.update(raw)
            read += len(raw)
            n += 1
            if ex.stopped:
                continue
            if not raw.endswith(b"\n"):
                refuse("scan-not-json", "no newline at the end of the line (a cut file)")
                continue
            body = raw[:-1]
            try:
                text = body.decode("utf-8")
                obj = _DECODER.decode(text)
            except (UnicodeDecodeError, ValueError) as e:
                refuse("scan-not-json", "not one JSON object (%s)" % type(e).__name__)
                continue
            except RecursionError:
                # the decoder gave up at the machine's own limit, far above MAX_DEPTH
                refuse("scan-too-deep", TOO_DEEP)
                continue
            same = False
            if type(obj) is dict:
                try:
                    same = written(obj) == text
                except (TypeError, ValueError):
                    pass
                except RecursionError:
                    refuse("scan-too-deep", TOO_DEEP)
                    continue
                if same and _fast(ex, obj):
                    continue
            # the general way: the depth first, by a walk that keeps its own stack (no recursion), so a line nested
            # past MAX_DEPTH reads the same refusal whether the decoder or the write-back gave up or not
            if body.count(b"[") + body.count(b"{") > MAX_DEPTH and _deeper(obj, MAX_DEPTH):
                refuse("scan-too-deep", TOO_DEEP)
                continue
            if type(obj) is not dict:
                refuse("scan-not-json", "not one JSON object")
                continue
            if not same:
                if _surrogate(obj):
                    # only a \u code form can give a lone surrogate: the line's own bytes were read as UTF-8
                    refuse("scan-lone-surrogate", "a string holds a lone surrogate (written as its \\u code form), "
                                                  "which is no Unicode text")
                    continue
                try:
                    json.loads(text, object_pairs_hook=_pairs_dup, parse_constant=_no_constant, parse_float=_Float)
                    refuse("scan-not-written-form", "the line is not the exporter's writing of its own record")
                except _Dup as d:
                    refuse("scan-repeated-key", "the key %s appears twice in one object" % written(str(d.args[0])))
            _record(ex, obj, n, refuse)
        if read != size:
            raise Usage("%s: %s changed while it was read" % (role, path))
        ex.lines = n
        ex.sha256 = h.hexdigest()
    if not ex.stopped:
        # every name a constant's fields refer to is a constant of the file
        for nd in ex.order:
            c = ex.consts[nd]
            refs_of(ex, c)
            held = c["erefs"] | {ex.ndig[x] for x in c["held"]}
            # sorted by the written form: a name's parts mix strings and numbers, which do not compare
            for r in sorted(held, key=lambda d: show(c["refnames"][d])):
                if r not in ex.consts:
                    refusals.add("scan-unknown-constant", "%s: %s refers to %s, which no constant record declares"
                                 % (role, show_name(c["parts"]), show_name(c["refnames"].get(r, ("?",)))))
    return ex


def _lines(fh, role, path):
    """The file's lines; a fault of the read itself is a file it cannot read (exit 2)."""
    while True:
        try:
            raw = fh.readline()
        except OSError as e:
            raise Usage("%s: cannot read %s (%s)" % (role, path, e.strerror))
        if not raw:
            return
        yield raw


def _fast(ex, obj):
    """The common well-formed records, checked and defined at once; anything else (well-formed or not) goes the
    general way, which gives the same reading and names every refusal."""
    if len(obj) != 2:
        return False
    ie = obj.get("ie")
    ed = ex.edig
    if type(ie) is int:
        if ie != ex.ne:
            return False
        p = obj.get("app")
        if p is not None:
            if type(p) is not dict or len(p) != 2:
                return False
            fn, arg = p.get("fn"), p.get("arg")
            if type(fn) is not int or type(arg) is not int or not (0 <= fn < ie and 0 <= arg < ie):
                return False
            ed += hashlib.sha256(_T_APP + ed[32 * fn:32 * fn + 32] + ed[32 * arg:32 * arg + 32]).digest()
            ex.ne += 1
            ex.eoff.append(len(ex.ech))
            ex.ech.append(fn)
            ex.ech.append(arg)
            ex.by_kind["expr.app"] += 1
            return True
        for key, tag, kind in (("lam", _T_LAM, "expr.lam"), ("forallE", _T_PI, "expr.forallE")):
            p = obj.get(key)
            if p is None:
                continue
            if type(p) is not dict or len(p) != 4:
                return False
            nm, ty, bd, bi = p.get("name"), p.get("type"), p.get("body"), p.get("binderInfo")
            if type(nm) is not int or type(ty) is not int or type(bd) is not int \
                    or type(bi) is not str or bi not in _BINDERS \
                    or not (0 <= nm < len(ex.ndig) and 0 <= ty < ie and 0 <= bd < ie):
                return False
            ed += hashlib.sha256(tag + ed[32 * ty:32 * ty + 32] + ed[32 * bd:32 * bd + 32]).digest()
            ex.ne += 1
            ex.eoff.append(len(ex.ech))
            ex.ech.append(ty)
            ex.ech.append(bd)
            ex.by_kind[kind] += 1
            return True
        return False
    return False


_T_APP = _len(b"expr.app")
_T_LAM = _len(b"expr.lam")
_T_PI = _len(b"expr.forallE")
_BINDERS = frozenset(BINDER[1])


def _record(ex, obj, n, refuse):
    keys = set(obj)
    if n == 1 or "meta" in keys:
        if n != 1:
            refuse("scan-meta", "a meta record on a line other than the first")
            return
        if keys != {"meta"}:
            refuse("scan-meta", "the first line is not the exporter's meta record")
            # read on: the line may still be a record of another kind
        else:
            if _check(obj["meta"], META_KEYS, "meta", ex, refuse) and obj["meta"] != ex.pinned_meta:
                refuse("scan-meta", "the meta record is not the pinned one: %s" % written(obj["meta"]))
            ex.by_kind["meta"] = ex.by_kind.get("meta", 0) + 1
            return
    ix = [k for k in keys if k in INDEX_KEYS]
    pay = [k for k in keys if k in PAYLOADS]
    kind = None
    if len(ix) <= 1:
        for p in pay:
            kind = BY_PAYLOAD.get((ix[0] if ix else None, p))
            if kind:
                break
    if kind is None:
        refuse("scan-unknown-kind", "keys %s are of no record kind on the closed list" % written(sorted(keys)))
        return
    ixkey, pkey, spec = KINDS[kind]
    want = {pkey} | ({ixkey} if ixkey else set())
    if keys != want:
        refuse("scan-keys", "%s: %s" % (kind, _keydiff(keys, want)))
        return
    if not _check(obj[pkey], spec, kind, ex, refuse):
        return
    if kind == "def" and obj[pkey]["safety"] != "safe":
        # the word is on the closed list, so the record is read on
        refuse("scan-safety", "def: the safety word is %s, not safe" % obj[pkey]["safety"])
    if kind in ("axiom", "opaque", "inductive"):
        # the flag is a boolean by now, so the record is read on: one line for the record, naming each place
        if kind == "inductive":
            places = ["%s[%d]" % (g, i) for g in ("types", "ctors", "recs") for i, m in enumerate(obj[pkey][g])
                      if m["isUnsafe"] is True]
            if places:
                refuse("scan-unsafe", "inductive: the unsafe flag is true in %s" % ", ".join(places))
        elif obj[pkey]["isUnsafe"] is True:
            refuse("scan-unsafe", "%s: the unsafe flag is true" % kind)
    ex.by_kind[kind] = ex.by_kind.get(kind, 0) + 1
    if ixkey:
        idx = obj[ixkey]
        size = {"in": len(ex.ndig), "il": len(ex.ldig), "ie": ex.ne}[ixkey]
        if not _is_nat(idx):
            refuse("scan-value", "%s: %s is not a natural number" % (kind, ixkey))
            return
        if idx < size:
            refuse("scan-index-defined-twice", "%s %d is defined a second time" % (ixkey, idx))
            return
        if idx > size:
            refuse("scan-index-order", "%s %d is defined where %d is next" % (ixkey, idx, size))
            return
        _define(ex, kind, obj[pkey])
    else:
        _constant(ex, kind, obj[pkey], n, refuse)


def _keydiff(got, want):
    miss = sorted(want - got)
    extra = sorted(got - want)
    out = []
    if miss:
        out.append("missing key " + ", ".join(miss))
    if extra:
        out.append("added key " + ", ".join(extra))
    return "; ".join(out)


def _check(v, spec, where, ex, refuse):
    """Hold a value to its spec: exact keys at every depth, value forms, indices defined before this line."""
    if isinstance(spec, dict):
        if type(v) is not dict:
            refuse("scan-value", "%s: not an object" % where)
            return False
        if set(v) != set(spec):
            refuse("scan-keys", "%s: %s" % (where, _keydiff(set(v), set(spec))))
            return False
        return all(_check(v[k], s, "%s.%s" % (where, k), ex, refuse) for k, s in spec.items())
    if isinstance(spec, tuple) and spec[0] == "objs":
        if type(v) is not list:
            refuse("scan-value", "%s: not a list" % where)
            return False
        return all(_check(item, spec[1], "%s[%d]" % (where, i), ex, refuse) for i, item in enumerate(v))
    if isinstance(spec, tuple) and spec[0] == "enum":
        if type(v) is not str or v not in spec[1]:
            refuse("scan-value", "%s: not one of %s" % (where, ", ".join(spec[1])))
            return False
        return True
    if spec == STR:
        if type(v) is not str:
            refuse("scan-value", "%s: not a string" % where)
            return False
        return True
    if spec == NATSTR:
        if type(v) is not str or not NATSTR_RE.match(v):
            refuse("scan-value", "%s: not a natural number in decimal" % where)
            return False
        return True
    if spec == NAT:
        if not _is_nat(v):
            refuse("scan-value", "%s: not a natural number" % where)
            return False
        return True
    if spec == BOOL:
        if type(v) is not bool:
            refuse("scan-value", "%s: not true or false" % where)
            return False
        return True
    if spec == HINTS:
        if v in ("opaque", "abbrev") and type(v) is str:
            return True
        if type(v) is dict and set(v) == {"regular"} and _is_nat(v["regular"]):
            return True
        refuse("scan-value", "%s: not opaque, abbrev or {regular: natural}" % where)
        return False
    if spec in (IN, IL, IE):
        return _ref(v, spec, where, ex, refuse)
    if spec in (LIST_IN, LIST_IL):
        if type(v) is not list:
            refuse("scan-value", "%s: not a list" % where)
            return False
        return all(_ref(x, spec[1:3], "%s[%d]" % (where, i), ex, refuse) for i, x in enumerate(v))
    if spec == PAIR_IL:
        if type(v) is not list or len(v) != 2:
            refuse("scan-value", "%s: not a pair of levels" % where)
            return False
        return all(_ref(x, IL, "%s[%d]" % (where, i), ex, refuse) for i, x in enumerate(v))
    raise AssertionError(spec)


def _ref(v, kind, where, ex, refuse):
    if not _is_nat(v):
        refuse("scan-value", "%s: not an index" % where)
        return False
    size = {"in": len(ex.ndig), "il": len(ex.ldig), "ie": ex.ne}[kind]
    if v >= size:
        refuse("scan-index-before-definition", "%s: %s %d is used before the line that defines it" % (where, kind, v))
        return False
    return True


def _define(ex, kind, p):
    nd, ld, ed = ex.ndig, ex.ldig, ex.edig
    if kind == "name.str":
        ex.names.append(ex.names[p["pre"]] + (p["str"],))
        nd.append(digest(kind, nd[p["pre"]], _str(p["str"])))
    elif kind == "name.num":
        ex.names.append(ex.names[p["pre"]] + (p["i"],))
        nd.append(digest(kind, nd[p["pre"]], _nat(p["i"])))
    elif kind == "level.succ":
        ld.append(digest(kind, ld[p]))
    elif kind in ("level.max", "level.imax"):
        ld.append(digest(kind, ld[p[0]], ld[p[1]]))
    elif kind == "level.param":
        ld.append(digest(kind, nd[p]))
    elif kind.startswith("expr."):
        e = lambda i: ed[32 * i:32 * i + 32]
        if kind == "expr.bvar":
            d, ch = digest(kind, _nat(p)), ()
        elif kind == "expr.sort":
            d, ch = digest(kind, ld[p]), ()
        elif kind == "expr.const":
            d, ch = digest(kind, nd[p["name"]], _list([ld[u] for u in p["us"]])), (-1 - p["name"],)
        elif kind == "expr.app":
            d, ch = digest(kind, e(p["fn"]), e(p["arg"])), (p["fn"], p["arg"])
        elif kind in ("expr.lam", "expr.forallE"):
            d, ch = digest(kind, e(p["type"]), e(p["body"])), (p["type"], p["body"])
        elif kind == "expr.letE":
            d = digest(kind, e(p["type"]), e(p["value"]), e(p["body"]), b"T" if p["nondep"] else b"F")
            ch = (p["type"], p["value"], p["body"])
        elif kind == "expr.proj":
            d, ch = digest(kind, nd[p["typeName"]], _nat(p["idx"]), e(p["struct"])), (p["struct"], -1 - p["typeName"])
        elif kind in ("expr.natVal", "expr.strVal"):
            d, ch = digest(kind, _str(p)), ()
        else:
            raise AssertionError(kind)
        ed += d
        ex.ne += 1
        ex.eoff.append(len(ex.ech))
        ex.ech.extend(ch)
    else:
        raise AssertionError(kind)


def _field_digest(ex, spec, v):
    if spec == IN:
        return ex.ndig[v]
    if spec == IE:
        return bytes(ex.edig[32 * v:32 * v + 32])
    if spec == LIST_IN:
        return digest("names", _list([ex.ndig[x] for x in v]))
    if spec == NAT:
        return digest("nat", _nat(v))
    if spec == BOOL:
        return digest("bool", b"T" if v else b"F")
    if spec == HINTS:
        return digest("hints", _str(v) if type(v) is str else b"R" + _nat(v["regular"]))
    if isinstance(spec, tuple) and spec[0] == "enum":
        return digest("enum", _str(v))
    if isinstance(spec, tuple) and spec[0] == "objs":
        return digest("rules", _list([digest("rule", *[_field_digest(ex, s, r[k]) for k, s in sorted(spec[1].items())])
                                      for r in v]))
    raise AssertionError(spec)


def _constant(ex, kind, p, n, refuse):
    if kind == "inductive":
        members = [(g, m, {"types": T_KEYS, "ctors": C_KEYS, "recs": R_KEYS}[g]) for g in ("types", "ctors", "recs")
                   for m in p[g]]
    else:
        members = [(kind, p, KINDS[kind][2])]
    block = [ex.ndig[m["name"]] for _, m, _ in members]
    for group, m, spec in members:
        ck = CONST_KIND[group]
        nd = ex.ndig[m["name"]]
        parts = ex.names[m["name"]]
        if nd in ex.consts:
            refuse("scan-duplicate-constant", "a second constant record for %s" % show_name(parts))
            continue
        fields = {}
        for k, s in sorted(spec.items()):
            if k == "name":
                continue
            fields[k] = _field_digest(ex, s, m[k])
        cdig = digest("const." + ck, nd, *[_len(k.encode()) + fields[k] for k in sorted(fields)])
        exprs = [m["type"]] + ([m["value"]] if "value" in m else []) + [r["rhs"] for r in m.get("rules", [])]
        namerefs = list(m.get("all", [])) + list(m.get("ctors", []) if group == "types" else []) \
            + ([m["induct"]] if "induct" in m else []) + [r["ctor"] for r in m.get("rules", [])]
        # the names the unknown-constant rule holds beside the terms' constants: all but a definition's, a
        # theorem's or an opaque constant's all
        held = namerefs[len(m["all"]):] if group in ("def", "thm", "opaque") else namerefs
        ex.consts[nd] = {"parts": parts, "kind": ck, "digest": cdig, "fields": fields,
                         "levels": [ex.names[x] for x in m["levelParams"]], "exprs": exprs,
                         "namerefs": namerefs, "held": held, "block": block if kind == "inductive" else [],
                         "refs": None, "refnames": {}}
        ex.order.append(nd)
        ex.by_kind["const." + ck] = ex.by_kind.get("const." + ck, 0) + 1
        if ck == "axiom":
            ex.axioms.append(nd)
        elif ck == "quot":
            ex.quots.append(nd)


def refs_of(ex, c):
    """The name digests of the constants a constant's fields refer to (each once), with their parts kept."""
    if c["refs"] is not None:
        return c["refs"]
    out = set()
    rn = c["refnames"]
    seen = set()
    stack = list(c["exprs"])
    ech, eoff, ne, nch, ndig = ex.ech, ex.eoff, ex.ne, len(ex.ech), ex.ndig
    while stack:
        e = stack.pop()
        if e in seen:
            continue
        seen.add(e)
        for x in ech[eoff[e]:(eoff[e + 1] if e + 1 < ne else nch)]:
            if x < 0:
                d = ndig[-1 - x]
                if d not in out:
                    out.add(d)
                    rn[d] = ex.names[-1 - x]
            else:
                stack.append(x)
    c["erefs"] = frozenset(out)
    for x in c["namerefs"]:
        d = ex.ndig[x]
        out.add(d)
        rn[d] = ex.names[x]
    c["refs"] = out
    return out


def load_pins(path):
    try:
        pins = json.loads(Path(path).read_text(encoding="utf-8"), object_pairs_hook=_pairs_dup,
                          parse_constant=_pins_not_finite, parse_float=_pins_float)
        ref = pins["reference"]
        ok = (pins.get("schema") == PINS_SCHEMA and _is_nat(pins["max_export_bytes"])
              and isinstance(ref["sha256"], str) and _is_nat(ref["bytes"]) and _is_nat(ref["constants"])
              and isinstance(pins["anchor_theorem"], list) and isinstance(pins["exporter_meta"], dict))
    except _Dup as d:
        raise Usage("pins: %s names a key twice in one object (%s)" % (written(str(path)), written(str(d.args[0]))))
    except _NotFinite as n:
        raise Usage("pins: %s holds a number that is not finite (%s)" % (written(str(path)), n.args[0]))
    except (OSError, ValueError, KeyError, TypeError, RecursionError) as e:
        raise Usage("pins: cannot read %s (%s)" % (path, e))
    if not ok:
        raise Usage("pins: %s is not a pins file of this tool" % path)
    if pins.get("record_kinds") != {k: _spec_text(k) for k in RECORD_KINDS}:
        raise Usage("pins: the record kinds in %s are not this tool's closed list" % path)
    return pins


class _NotFinite(Exception):
    """A number of the pins file that the parser reads as not finite (not a ValueError: load_pins names it)."""


def _pins_not_finite(s):
    raise _NotFinite(s)


def _pins_float(s):
    v = float(s)
    if v != v or v in (float("inf"), float("-inf")):
        raise _NotFinite(s)
    return v


def _spec_text(kind):
    if kind == "meta":
        return _spec_json(META_KEYS)
    ix, p, s = KINDS[kind]
    out = {p: _spec_json(s)}
    if ix:
        out[ix] = ix
    return out


def _spec_json(s):
    if isinstance(s, dict):
        return {k: _spec_json(v) for k, v in s.items()}
    if isinstance(s, tuple) and s[0] == "objs":
        return [_spec_json(s[1])]
    if isinstance(s, tuple) and s[0] == "enum":
        return list(s[1])
    return s


def open_export(path, role, pins, refusals):
    """The export read, and its entry in the report's `files`: (the Export, file_entry) when it was parsed, else
    (None, its role and its size in bytes), the size under the key file_entry gives it and no digest."""
    ex = _read_export(path, role, pins, refusals)
    if not ex.parsed:
        return None, {"role": role, "bytes": ex.size}
    return ex, file_entry(ex)


def file_entry(ex):
    if ex is None:
        return None
    return {"role": ex.role, "sha256": ex.sha256, "bytes": ex.size, "lines": ex.lines,
            "constants": len(ex.order), "by_kind": dict(sorted(ex.by_kind.items())),
            "axioms": [list(ex.consts[a]["parts"]) for a in ex.axioms]}


def say_scan(ex):
    kinds = ", ".join("%s %d" % (k[6:], v) for k, v in sorted(ex.by_kind.items()) if k.startswith("const."))
    print("lean_judge scan: %s sha256 %s, %d bytes, %d lines, %d constants (%s)"
          % (ex.role, ex.sha256, ex.size, ex.lines, len(ex.order), kinds or "none"))


def check_reference(b, pins, refusals):
    ref = pins["reference"]
    for what, got, want in (("sha256", b.sha256, ref["sha256"]), ("byte count", b.size, ref["bytes"]),
                            ("constant count", len(b.order), ref["constants"])):
        if got != want:
            refusals.add("pin-reference", "reference: its %s is %s, the pins say %s" % (what, got, want))
    anchor = tuple(pins["anchor_theorem"])
    if not any(b.consts[d]["parts"] == anchor and b.consts[d]["kind"] == "theorem" for d in b.order):
        refusals.add("pin-reference", "reference: the anchor theorem %s is not in it" % _anchor_text(anchor))


def _anchor_text(anchor):
    """The pins' anchor theorem as a line writes it: a name in the code form; a value of the pins file that is no name
    as show writes it, or a setup error where it is no Unicode text."""
    if _name_ok(list(anchor)):
        return show_name(anchor)
    text = show(anchor)
    try:
        text.encode("utf-8")
    except UnicodeEncodeError:
        raise Usage("pins: the anchor theorem is not a name and is no Unicode text")
    return text


def compare_records(c1, c2):
    """The comparison of one pair of constant records of one name: None when they are equal, "kind" when their kinds
    differ, else the sorted names of the fields that differ."""
    if c1["digest"] == c2["digest"]:
        return None
    if c1["kind"] != c2["kind"]:
        return "kind"
    return sorted(k for k in set(c1["fields"]) | set(c2["fields"]) if c1["fields"].get(k) != c2["fields"].get(k))


def mode_pin(b, e, refusals, roles=None):
    left, right = roles or ("reference", "export")
    equal = differ = missing = 0
    named = 0
    for nd in b.order:
        cb = b.consts[nd]
        ce = e.consts.get(nd)
        if ce is None:
            missing += 1
            if named < NAME_LIMIT:
                named += 1
                if roles is None:
                    refusals.add("pin-missing", "%s (%s): not in the export" % (show_name(cb["parts"]), cb["kind"]))
                else:
                    refusals.add("pin-missing", "%s (%s): in the %s, not in the %s"
                                 % (show_name(cb["parts"]), cb["kind"], left, right))
            continue
        diffs = compare_records(cb, ce)
        if diffs is None:
            equal += 1
            continue
        differ += 1
        if named < NAME_LIMIT:
            named += 1
            if diffs == "kind":
                what = "kind (%s in the %s, %s in the %s)" % (cb["kind"], left, ce["kind"], right)
            else:
                what = ", ".join({"levelParams": "universe parameters"}.get(k, k) for k in diffs)
            if roles is None:
                refusals.add("pin-differs", "%s: %s" % (show_name(cb["parts"]), what))
            else:
                refusals.add("pin-differs", "%s: %s, between the %s and the %s"
                             % (show_name(cb["parts"]), what, left, right))
    n = len(b.order)
    if roles is None:
        print("of B's %d records: %d are in E equal, %d differ, %d are missing" % (n, equal, differ, missing))
    return {"records": n, "equal": equal, "differ": differ, "missing": missing}


def mode_axioms(b, e, allowed, refusals):
    for a in e.axioms:
        if a not in b.consts or b.consts[a]["kind"] != "axiom":
            refusals.add("axiom-not-in-reference", "%s: declared in the export, not in the reference"
                         % show_name(e.consts[a]["parts"]))
    for q in e.quots:
        if q not in b.consts or b.consts[q]["kind"] != "quot":
            refusals.add("axiom-quot-not-in-reference", "%s: a quot record in the export, not one the reference "
                         "declares" % show_name(e.consts[q]["parts"]))
    bad = [a for a in e.axioms if e.consts[a]["parts"] not in allowed]
    # reverse edges: for each constant, the constants it reaches in one step
    rev = {}
    for nd in e.order:
        c = e.consts[nd]
        for r in refs_of(e, c) | set(c["block"]):
            if r != nd:
                rev.setdefault(r, []).append(nd)
    nxt = {}
    found = {}
    for a in bad:
        frontier = [a]
        seen = {a}
        while frontier:
            new = []
            for x in frontier:
                for y in rev.get(x, ()):
                    if y not in seen:
                        seen.add(y)
                        nxt.setdefault(a, {})[y] = x
                        new.append(y)
            frontier = new
        found[a] = seen - {a}
    count = 0
    for a in bad:
        for nd in e.order:
            if nd not in found[a] or nd in bad:
                continue
            count += 1
            path = [nd]
            while path[-1] != a:
                path.append(nxt[a][path[-1]])
            refusals.add("axiom-reached", "%s reaches %s: %s" % (
                show_name(e.consts[nd]["parts"]), show_name(e.consts[a]["parts"]),
                " -> ".join(show_name(e.consts[x]["parts"]) for x in path)))
    return count, [list(e.consts[a]["parts"]) for a in bad]


def _parts_ok(v):
    return type(v) is list and all(type(x) is str or _is_nat(x) for x in v)


def read_listing(path, refusals, last_only=False):
    """The listing program's output, held to its closed form. Returns (constants, axioms, last) or raises Usage."""
    try:
        data = Path(path).read_bytes()
    except OSError as e:
        raise Usage("listing: cannot read %s (%s)" % (path, e.strerror))
    lines = data.split(b"\n")
    if not data.endswith(b"\n") or len(lines) < 2:
        refusals.add("listing-form", "listing: empty or not ended by a newline")
        return {}, [], None
    lines = lines[:-1]
    consts, axioms, last = {}, [], None
    phase = 0  # 0 constants, 1 axioms, 2 after the last line
    todo = lines[-1:] if last_only else lines
    base = len(lines) - len(todo)
    for i, raw in enumerate(todo, base + 1):
        try:
            text = raw.decode("utf-8")
            obj = json.loads(text, object_pairs_hook=_pairs_dup, parse_constant=_no_constant, parse_float=_Float)
            ok = type(obj) is dict and written(obj) == text
        except (UnicodeDecodeError, ValueError, TypeError, RecursionError, _Dup):
            ok = False
        if ok and set(obj) == {"kind", "levels", "name", "refs"} and phase == 0:
            ok = (obj["kind"] in LISTING_KINDS and _parts_ok(obj["name"]) and type(obj["levels"]) is list
                  and all(_parts_ok(x) for x in obj["levels"]) and type(obj["refs"]) is list
                  and all(_parts_ok(x) for x in obj["refs"]))
            if ok:
                keys = [written(x) for x in obj["refs"]]
                ok = all(keys[j] < keys[j + 1] for j in range(len(keys) - 1))
            if ok:
                name = tuple(obj["name"])
                if name in consts:
                    ok = False
                else:
                    consts[name] = (obj["kind"], [tuple(x) for x in obj["levels"]],
                                    frozenset(tuple(x) for x in obj["refs"]))
                    continue
        elif ok and set(obj) == {"axiom"} and phase in (0, 1) and _parts_ok(obj["axiom"]):
            phase = 1
            axioms.append(tuple(obj["axiom"]))
            continue
        elif ok and set(obj) == {"axioms", "count", "map_size"} and i == len(lines) \
                and all(_is_nat(obj[k]) for k in obj):
            last = obj
            continue
        refusals.add("listing-form", "listing line %d: not in the listing's closed form" % i)
    if last is None and not any(r["rule"] == "listing-form" and "line %d:" % len(lines) in r["what"]
                                for r in refusals.items):
        refusals.add("listing-form", "listing: no last line with axioms, count and map_size")
    return consts, axioms, last


def _names_text(names):
    """A list of names as a line writes it: written's form of the list, each name in the code form."""
    return "[" + ",".join(show_name(x) for x in names) + "]"


def mode_cross(e, listing_path, refusals):
    consts, axioms, last = read_listing(listing_path, refusals)
    mine = {}
    for nd in e.order:
        c = e.consts[nd]
        refs_of(e, c)
        mine[c["parts"]] = (c["kind"], c["levels"], frozenset(c["refnames"][r] for r in c["refs"]))
    agree = 0
    for name in [e.consts[nd]["parts"] for nd in e.order]:
        if name not in consts:
            refusals.add("listing-missing", "%s: in the export, not in the listing" % show_name(name))
            continue
        mk, ml, mr = mine[name]
        lk, ll, lr = consts[name]
        diffs = [w for w, a, b in (("kind", mk, lk), ("universe parameters", ml, ll), ("refers to", mr, lr)) if a != b]
        if diffs:
            refusals.add("listing-disagrees", "%s: %s" % (show_name(name), ", ".join(diffs)))
        else:
            agree += 1
    for name in consts:
        if name not in mine:
            refusals.add("listing-extra", "%s: in the listing, not in the export" % show_name(name))
    # sorted by the written form: a name's parts mix strings and numbers, which do not compare
    mine_ax = sorted((e.consts[a]["parts"] for a in e.axioms), key=show)
    if sorted(axioms, key=show) != mine_ax:
        refusals.add("listing-axioms", "the listing declares %s, the export %s"
                     % (_names_text(sorted(axioms, key=show)), _names_text(mine_ax)))
    if last is not None:
        n = len(e.order)
        if last["count"] != n or last["map_size"] != n or last["axioms"] != len(axioms) \
                or last["axioms"] != len(e.axioms):
            refusals.add("listing-count", "the listing's last line %s; the export has %d constants and %d axioms"
                         % (written(last), n, len(e.axioms)))
    print("lean_judge cross: %d constants of the export agree with the listing, %d in the listing"
          % (agree, len(consts)))
    return agree


# ---- module groups ----
SKIP_DIRS = {".lake", "build", ".git"}
NEVER = re.compile(r"(?i)(heldout|held_out|sealed)")
MAIN_RE = re.compile(r"^[ \t]*(?:@\[[^\]\n]*\][ \t]*)*(?:(?:private|protected|public|noncomputable|partial|unsafe)"
                     r"[ \t]+)*(?:def|abbrev|opaque)[ \t]+(_root_\.)?(?:main|«main»)(?![\w'.!?«])", re.M)
SCOPE_RE = re.compile(r"^[ \t]*(namespace|section|end)\b[ \t]*([^\s]*)", re.M)


def blank(text):
    """Lean source with `--` comments, nested `/- -/` comments, string literals and character literals blanked
    (each blanked character a space, each newline kept, so line starts stay where they are)."""
    out, i, n, depth = [], 0, len(text), 0
    while i < n:
        c = text[i]
        if depth:
            if text.startswith("/-", i):
                depth += 1
                out.append("  ")
                i += 2
            elif text.startswith("-/", i):
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if c == "\n" else " ")
                i += 1
        elif text.startswith("/-", i):
            depth = 1
            out.append("  ")
            i += 2
        elif text.startswith("--", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            j = min(j + 1, n)
            out.append("".join("\n" if ch == "\n" else " " for ch in text[i:j]))
            i = j
        elif c == "'" and re.match(r"'(\\.[^']*|[^\\'\n])'", text[i:i + 12]) and (i == 0 or not
                                                                                  (text[i - 1].isalnum() or text[i - 1] in "_'.")):
            m = re.match(r"'(\\.[^']*|[^\\'\n])'", text[i:i + 12])
            out.append(" " * m.end())
            i += m.end()
        else:
            out.append(c)
            i += 1
    return "".join(out)


def declares_main(text):
    t = blank(text)
    # namespace depth at each offset: walk scope commands in order
    events = [(m.start(), m.group(1)) for m in SCOPE_RE.finditer(t)]
    for m in MAIN_RE.finditer(t):
        if m.group(1):
            return True
        stack = []
        for pos, word in events:
            if pos >= m.start():
                break
            if word in ("namespace", "section"):
                stack.append(word)
            elif stack:
                stack.pop()
        if "namespace" not in stack:
            return True
    return False


def lake_form(doc):
    """The lakefile's form, closed (the opening text's paragraph on it): None when the parsed file is of it, else the
    first way it is not."""
    libs = doc.get("lean_lib")
    if "lean_lib" not in doc:
        return "no lean_lib"
    if type(libs) is not list or not libs:
        return "lean_lib is not a list of one or more tables"
    for i, lib in enumerate(libs, 1):
        if type(lib) is not dict:
            return "lean_lib %d is not a table" % i
        if "roots" not in lib:
            return "lean_lib %d holds no roots" % i
        roots = lib["roots"]
        if type(roots) is not list or not roots or not all(type(x) is str for x in roots):
            return "the roots of lean_lib %d are not a list of one or more texts" % i
        if "globs" in lib and (type(lib["globs"]) is not list or not all(type(x) is str for x in lib["globs"])):
            return "the globs of lean_lib %d are not a list of texts" % i
    if "srcDir" in doc and type(doc["srcDir"]) is not str:
        return "srcDir is not a text"
    return None


def lake_roots(lakefile):
    doc = tomllib.loads(Path(lakefile).read_text(encoding="utf-8"))
    why = lake_form(doc)
    if why is not None:
        raise Usage("lakefile: %s is not of the form read (%s)" % (lakefile, why))
    src = str(doc.get("srcDir") or ".").strip("/")
    dirs = set()
    for lib in doc.get("lean_lib") or []:
        for m in list(lib.get("roots") or []) + list(lib.get("globs") or []):
            top = str(m).split(".")[0]
            dirs.add(top if src in ("", ".") else "%s/%s" % (src, top))
    return dirs


def walk_tree(root):
    """The walk of the groups mode: (folder path, its file names) for the root and every folder beneath it but those of
    a skipped name, entered in name order and never through a link to a folder, as os.walk gives them. A folder that
    cannot be listed, or that holds a name that is not valid UTF-8 (a skipped name among them) or a name whose kind
    (whether it is a folder, whether it is a link) cannot be read, is a setup error naming the folder by its path
    under the root in the code form (the root as `.`), and none of the name's bytes: the first the walk meets ends
    it. A name whose kind cannot be read is never taken for a file."""
    out = []
    todo = [(root, ".")]
    while todo:
        folder, rel = todo.pop()
        try:
            with os.scandir(folder) as it:
                entries = list(it)
        except OSError as e:
            raise Usage("tree: the folder %s cannot be listed (%s)" % (code_form(rel), e.strerror))
        dirs, files = [], []
        for en in entries:
            try:
                en.name.encode("utf-8")
            except UnicodeEncodeError:
                raise Usage("tree: the folder %s holds a name that is not valid UTF-8" % code_form(rel))
            try:
                is_dir = en.is_dir()
            except OSError as e:   # such a name is never taken for a file
                raise Usage("tree: the folder %s holds a name whose kind cannot be read (%s)"
                            % (code_form(rel), e.strerror))
            (dirs if is_dir else files).append(en)
        out.append((folder, sorted(en.name for en in files)))
        enter = []
        for en in sorted(dirs, key=lambda x: x.name):
            if en.name in SKIP_DIRS or NEVER.search(en.name):
                continue
            try:
                link = en.is_symlink()
            except OSError as e:
                raise Usage("tree: the folder %s holds a name whose kind cannot be read (%s)"
                            % (code_form(rel), e.strerror))
            if not link:   # a link to a folder is not followed, as os.walk does not
                enter.append((Path(en.path), en.name if rel == "." else rel + "/" + en.name))
        todo.extend(reversed(enter))
    return out


def mode_groups(tree, lakefile):
    try:
        dirs = lake_roots(lakefile)
    except OSError as e:
        raise Usage("lakefile: cannot read %s (%s)" % (lakefile, e.strerror))
    except UnicodeDecodeError:
        raise Usage("lakefile: cannot read %s (not a text in UTF-8)" % lakefile)
    except ValueError as e:   # tomllib.TOMLDecodeError among them: its reason and place, which hold no path
        raise Usage("lakefile: cannot read %s (%s)" % (lakefile, e))
    except RecursionError:
        raise Usage("lakefile: cannot read %s (nested deeper than the interpreter's limit)" % lakefile)
    root = Path(tree)
    if not root.is_dir():
        raise Usage("tree: %s is not a directory" % tree)
    walked, outside = [], []
    for dirpath, filenames in walk_tree(root):
        for fn in filenames:
            if not fn.endswith(".lean") or NEVER.search(fn):
                continue
            rel = (Path(dirpath) / fn).relative_to(root).as_posix()
            if any(rel == d + ".lean" or rel.startswith(d + "/") for d in dirs):
                walked.append(rel)
            else:
                outside.append(rel)
    large, alone = [], []
    for rel in sorted(walked):
        try:
            text = (root / rel).read_text(encoding="utf-8")
        except OSError as e:
            raise Usage("tree: cannot read %s (%s)" % (code_form(rel), e.strerror))
        except UnicodeDecodeError:
            raise Usage("tree: cannot read %s (not a text in UTF-8)" % code_form(rel))
        mod = rel[:-5].replace("/", ".")
        (alone if declares_main(text) else large).append(mod)
    groups = [{"group": "large", "modules": sorted(large)}] + [{"group": "main", "modules": [m]}
                                                               for m in sorted(alone)]
    for rel in sorted(outside):
        print("NOT WALKED %s: a .lean file outside the lakefile's Lean roots" % code_form(rel))
    print("GROUPS " + _write(groups, _NAME_FORM))   # the modules' names are paths under the tree: the code form
    print("lean_judge groups: %d walked, %d groups (%d in the large group, %d alone), %d outside the roots not walked"
          % (len(walked), len(groups), len(large), len(alone), len(outside)))
    return groups, sorted(outside), len(walked)


def _name_ok(v):
    """A NAME: a JSON list of one or more parts, each a string with no lone surrogate or a natural number."""
    if type(v) is not list or not v:
        return False
    for x in v:
        if type(x) is str:
            try:
                x.encode("utf-8")
            except UnicodeEncodeError:
                return False
        elif not _is_nat(x):
            return False
    return True


def read_list(path, role, form):
    """One of the lists (roots, admitted, pairs, data types) or the one name (type), read whole as UTF-8 by the tool's
    own hooks and held to its closed form. Returns the value; any fault is a Usage (exit 2)."""
    try:
        data = Path(path).read_bytes()
    except OSError as e:
        raise Usage("%s: cannot read %s (%s)" % (role, written(str(path)), e.strerror))
    bad = Usage("%s: %s is not JSON of the stated form" % (role, written(str(path))))
    try:
        v = json.loads(data.decode("utf-8"), object_pairs_hook=_pairs_dup, parse_constant=_no_constant,
                       parse_float=_Float)
    except (UnicodeDecodeError, ValueError, RecursionError, _Dup):
        raise bad
    if type(v) is not list:
        raise bad
    if form == "name":
        if not _name_ok(v):
            raise bad
    elif form == "roots":
        if not v or not all(_name_ok(x) for x in v) or len({tuple(x) for x in v}) != len(v):
            raise bad
    elif form in ("admitted", "names"):
        if not all(_name_ok(x) for x in v):
            raise bad
    else:
        if not v:
            raise bad
        for x in v:
            if (type(x) is not dict or set(x) != {"name", "type", "value"} or not _name_ok(x["name"])
                    or not _is_nat(x["type"]) or not (x["value"] is None or _is_nat(x["value"]))):
                raise bad
    return v


def _under(name, prefix):
    """Whether a name is under another: its parts begin with all the other's parts, in order, each equal in kind and
    value. A name is under itself."""
    return len(name) >= len(prefix) and all(type(a) is type(b) and a == b for a, b in zip(name, prefix))


def run_pins(mode, pairs, refusals, pinned):
    """The pins a mode runs before anything of its own, in order: each pair (left, right, left's role, right's role)
    by mode_pin, its counts appended to pinned. False, after the mode's `not made` line, at the first that does not
    hold (its refusals are the pin's own lines), else True."""
    for left, right, lrole, rrole in pairs:
        n0 = len(refusals)
        pinned.append(mode_pin(left, right, refusals, roles=(lrole, rrole)))
        if len(refusals) > n0:
            print("lean_judge %s: not made (the %s is not in the %s)" % (mode, lrole, rrole))
            return False
    return True


def mode_reach(b, t, e, roots, admitted, refusals, pinned):
    """The reach mode after the files are read: the two pins by run_pins (their counts appended to pinned), the roots'
    checks, then each root's walk. Returns the report's `reach` value, or None when the mode was not made."""
    n0 = len(refusals)

    def pairs():
        yield b, t, "reference", "tree"
        t.edig = t.ech = t.eoff = None   # only T's constants are read from here on
        yield t, e, "tree", "export"

    if not run_pins("reach", pairs(), refusals, pinned):
        return None
    pin1, pin2 = pinned
    by_parts = {e.consts[nd]["parts"]: nd for nd in e.order}
    tree_by_parts = {t.consts[nd]["parts"]: nd for nd in t.order}
    rs = [tuple(r) for r in roots]
    for r in rs:
        if r not in by_parts:
            refusals.add("reach-root-missing", "%s: no constant record of the export has this name" % show_name(r))
    if len(refusals) > n0:
        print("lean_judge reach: not made (a root is not a constant of the export)")
        return None
    for r in rs:
        if r in tree_by_parts:
            refusals.add("reach-root-in-tree", "%s: a constant record of the tree, not of the file under judgement"
                         % show_name(r))
    if len(refusals) > n0:
        print("lean_judge reach: not made (a root is a constant of the tree)")
        return None
    tree = {nd for nd in t.order if nd not in b.consts}
    adm = [tuple(x) for x in admitted]

    def parts_of(c, d):
        return e.consts[d]["parts"] if d in e.consts else c["refnames"][d]

    out = []
    held = 0
    for r in rs:
        root = by_parts[r]
        parent = {root: None}
        queue = [root]
        i = 0
        while i < len(queue):
            x = queue[i]
            i += 1
            c = e.consts.get(x)
            if c is None:
                continue
            nxt = {y for y in refs_of(e, c) | set(c["block"]) if y != x}
            for y in sorted(nxt, key=lambda d: show(parts_of(c, d))):
                if y not in parent:
                    parent[y] = x
                    queue.append(y)
        reached = sorted((d for d in parent if d in tree), key=lambda d: show(e.consts[d]["parts"]))
        bad = 0
        for d in reached:
            parts = e.consts[d]["parts"]
            if any(_under(parts, a) for a in adm):
                continue
            bad += 1
            path = [d]
            while parent[path[-1]] is not None:
                path.append(parent[path[-1]])
            refusals.add("reach-outside-admitted", "%s reaches %s: %s" % (
                show_name(r), show_name(parts), " -> ".join(show_name(e.consts[x]["parts"]) for x in reversed(path))))
        if not bad:
            held += 1
        out.append({"root": list(r), "reaches": [list(e.consts[d]["parts"]) for d in reached]})
    print("lean_judge reach: of the %d roots, %d reach no constant of the tree outside the admitted names"
          % (len(rs), held))
    return {"pins": [pin1, pin2], "roots": out}


def mode_statement(e, x, pairs, refusals):
    """The statement mode after the files are read. Returns the report's `statement` value, or None when the mode was
    not made."""
    bad = [x.consts[nd] for nd in x.order]
    for c in bad:
        refusals.add("statement-x-constant", "terms: %s (%s) is a constant record; this file holds none"
                     % (show_name(c["parts"]), c["kind"]))
    if bad:
        print("lean_judge statement: not made (the terms hold a constant record)")
        return None
    for p in pairs:
        for i in (p["type"], p["value"]):
            if i is not None and not 0 <= i < x.ne:
                raise Usage("pairs: %s: index %d is not an expression the terms define" % (show_name(p["name"]), i))
    by_parts = {e.consts[nd]["parts"]: nd for nd in e.order}
    xe = lambda i: bytes(x.edig[32 * i:32 * i + 32])
    out = []
    for p in pairs:
        name = show_name(p["name"])
        nd = by_parts.get(tuple(p["name"]))
        c = e.consts[nd] if nd is not None else None
        if c is None:
            refusals.add("statement-missing", "%s: no constant record of the export has this name" % name)
        elif c["kind"] != "theorem":
            refusals.add("statement-not-theorem", "%s: a %s record, not a theorem" % (name, c["kind"]))
        elif c["levels"]:
            refusals.add("statement-universe-parameters", "%s: the theorem has universe parameters %s"
                         % (name, written([list(u) for u in c["levels"]])))
        elif c["fields"]["type"] != xe(p["type"]):
            refusals.add("statement-type-differs", "%s: its type is not the expression at index %d of the terms"
                         % (name, p["type"]))
        elif p["value"] is not None and c["fields"]["value"] != xe(p["value"]):
            refusals.add("statement-value-differs", "%s: its value is not the expression at index %d of the terms"
                         % (name, p["value"]))
        else:
            out.append({"name": p["name"], "type": p["type"], "value": p["value"], "holds": True})
            continue
        out.append({"name": p["name"], "type": p["type"], "value": p["value"], "holds": False})
    print("lean_judge statement: of the %d pairs, %d are theorems of the export with the expected type, and the "
          "expected value where one was given" % (len(pairs), sum(1 for o in out if o["holds"])))
    return out


def mode_same(b, t, a, e, refusals, pinned):
    """The same mode after the files are read: its three pins (the reference in the tree, the tree in the first
    export, the tree in the export; their counts appended to pinned), THE FILE'S CONSTANTS, then each, in the order of
    A, against the record of its name in E, by the pin's own comparison of a pair. Returns the report's `same` value,
    or None when the mode was not made."""
    if not run_pins("same", ((b, t, "reference", "tree"), (t, a, "tree", "first export"), (t, e, "tree", "export")),
                    refusals, pinned):
        return None
    mine = [nd for nd in a.order if nd not in b.consts and nd not in t.consts]
    if not mine:
        refusals.add("same-no-file-constant", "first export: every constant record is the reference's or the tree's")
        print("lean_judge same: not made (the first export holds none of the file's constants)")
        return None
    equal = 0
    for nd in mine:
        ca = a.consts[nd]
        ce = e.consts.get(nd)
        if ce is None:
            refusals.add("same-missing", "%s: in the first export, not in the later" % show_name(ca["parts"]))
            break
        diffs = compare_records(ca, ce)
        if diffs is not None:
            what = "kind" if diffs == "kind" else \
                ", ".join({"levelParams": "universe parameters"}.get(k, k) for k in diffs)
            refusals.add("same-differs", "%s: %s" % (show_name(ca["parts"]), what))
            break
        equal += 1
    print("lean_judge same: of the %d constants of the file, %d stand equal in the later export" % (len(mine), equal))
    return {"constants": len(mine), "equal": equal}


def mode_plain(b, t, e, name, data, refusals, pinned):
    """The plain mode after the files are read: its two pins (the reference in the tree, the tree in the export; their
    counts appended to pinned), the DATA TYPES, the TYPE, then the walk from the TYPE over each type of the file a
    field names, each walked once. Returns the report's `plain` value, or None when the mode was not made."""
    if not run_pins("plain", ((b, t, "reference", "tree"), (t, e, "tree", "export")), refusals, pinned):
        return None
    # the library's types the mode admits, each by its one name in B, with the number of type arguments it takes; the
    # opening text's sentence "the library's seven admitted types" names the same seven with the same counts
    library = {("String",): 0, ("Nat",): 0, ("Int",): 0, ("Bool",): 0, ("List",): 1, ("Option",): 1, ("Prod",): 2}
    ed = lambda i: bytes(e.edig[32 * i:32 * i + 32])
    nch = len(e.ech)

    def children(i):
        return e.ech[e.eoff[i]:(e.eoff[i + 1] if i + 1 < e.ne else nch)]

    def is_inductive(ex, nd):
        return nd in ex.consts and ex.consts[nd]["kind"] == "inductive"

    sort_data = digest("expr.sort", digest("level.succ", ZERO))
    sort_prop = digest("expr.sort", ZERO)

    def nat_is(d, k):
        return d == digest("nat", _nat(k))

    def head(c):
        """What an inductive type record's own head lacks, as (the walked type's rule, the words), or None: no
        parameter, no index, no universe parameter, and its own type the sort of data."""
        if not nat_is(c["fields"]["numParams"], 0):
            return "plain-type-parameters", "a parameter"
        if not nat_is(c["fields"]["numIndices"], 0):
            return "plain-type-parameters", "an index"
        if c["levels"]:
            return "plain-type-parameters", "a universe parameter"
        if c["fields"]["type"] != sort_data:
            return "plain-type-sort", "a proposition" if c["fields"]["type"] == sort_prop else "not the sort of data"
        return None

    t_by_parts = {t.consts[nd]["parts"]: nd for nd in t.order}
    for x in data:
        nd = t_by_parts.get(tuple(x))
        if nd is None or t.consts[nd]["kind"] != "inductive":
            refusals.add("plain-data-type-not-in-tree", "%s: not inductive data of the tree" % show_name(x))
            print("lean_judge plain: not made (a name of the data types is not inductive data of the tree)")
            return None
        h = head(t.consts[nd])
        if h is not None:
            refusals.add("plain-data-type-head", "%s: %s" % (show_name(x), h[1]))
            print("lean_judge plain: not made (a name of the data types is not data with no parameter, index or "
                  "universe parameter)")
            return None
    data_set = {tuple(x) for x in data}
    e_by_parts = {e.consts[nd]["parts"]: nd for nd in e.order}
    top = tuple(name)
    nd = e_by_parts.get(top)
    why = None
    if nd is None:
        why = "no constant record of the export has this name"
    elif e.consts[nd]["kind"] != "inductive":
        why = "a %s record, not inductive data" % e.consts[nd]["kind"]
    elif nd in b.consts:
        why = "a record the reference holds"
    elif nd in t.consts:
        why = "a record the tree holds"
    if why is not None:
        refusals.add("plain-type-not-of-file", "%s: %s" % (show_name(top), why))
        print("lean_judge plain: not made (the type is not inductive data of the file)")
        return None

    sorts = None
    bvars = {}

    def const_with(i, nd_, nlevels):
        # an expression that is the constant nd_ with nlevels universe arguments, each the level zero
        return ed(i) == digest("expr.const", nd_, _list([ZERO] * nlevels))

    def form(i):
        """The form of expression i, read from its digest and its children: const, proj, app, forallE, lam, letE,
        sort, bvar, literal, or other for a term of two children that is none of app, forallE and lam."""
        nonlocal sorts
        ch = children(i)
        if len(ch) == 1 and ch[0] < 0:
            return "const"
        if len(ch) == 2 and ch[1] < 0:
            return "proj"
        if len(ch) == 2:
            for tag in ("expr.app", "expr.forallE", "expr.lam"):
                if ed(i) == digest(tag, ed(ch[0]), ed(ch[1])):
                    return tag[5:]
            return "other"
        if len(ch) == 3:
            return "letE"
        if sorts is None:
            sorts = {digest("expr.sort", x) for x in e.ldig}
        if ed(i) in sorts:
            return "sort"
        k = 0
        while k <= e.ne:
            if k not in bvars:
                bvars[k] = digest("expr.bvar", _nat(k))
            if ed(i) == bvars[k]:
                return "bvar"
            k += 1
        return "literal"

    def ctor_list(c):
        # an inductive type record's ctors: its name references are its all, then its ctors
        refs = c["namerefs"]
        for s in range(len(refs) + 1):
            if digest("names", _list([e.ndig[x] for x in refs[:s]])) == c["fields"]["all"] \
                    and digest("names", _list([e.ndig[x] for x in refs[s:]])) == c["fields"]["ctors"]:
                return [e.ndig[x] for x in refs[s:]]
        return None

    walked = [nd]
    met = {nd}
    holds = True
    w = 0
    while w < len(walked) and holds:
        tnd = walked[w]
        w += 1
        c = e.consts[tnd]
        tname = show_name(c["parts"])
        h = head(c)
        if h is not None:
            refusals.add(h[0], "%s: %s" % (tname, h[1]))
            holds = False
            break
        ctors = ctor_list(c)
        if not ctors:
            refusals.add("plain-type-no-constructor", "%s: no constructor" % tname)
            holds = False
            break
        if len(ctors) == 1 and ctors[0] in e.consts and e.consts[ctors[0]]["kind"] == "constructor" \
                and nat_is(e.consts[ctors[0]]["fields"]["numFields"], 0):
            refusals.add("plain-type-one-value", "%s: one constructor with no field" % tname)
            holds = False
            break
        fields_of = []
        for cnd in ctors:
            cc = e.consts.get(cnd)
            if cc is None:
                refusals.add("plain-constructor-no-record", "%s: no constant record of the export has this name"
                             % show_name(next(e.names[x] for x in c["namerefs"] if e.ndig[x] == cnd)))
                holds = False
                break
            cname = show_name(cc["parts"])
            ok = cc["kind"] == "constructor"
            tys = []
            if ok:
                i = cc["exprs"][0]
                binders = []
                j = i
                while form(j) == "forallE":
                    binders.append(children(j)[0])
                    j = children(j)[1]
                k = next((k for k in range(len(binders) + 1) if nat_is(cc["fields"]["numFields"], k)), None)
                if k is None:
                    ok = False
                else:
                    tys = binders[:k]
                    j = i
                    for _ in range(k):
                        j = children(j)[1]
                    ok = form(j) == "const" and e.ndig[-1 - children(j)[0]] == tnd and const_with(j, tnd, 0)
            if not ok:
                refusals.add("plain-constructor-form", "%s: its type is not its fields then the type" % cname)
                holds = False
                break
            fields_of.append((cname, tys))
        if not holds:
            break
        for cname, tys in fields_of:
            for place, ty in enumerate(tys, 1):
                rule = None
                stack = [ty]
                while stack and rule is None:
                    x = stack.pop()
                    f = form(x)
                    if f == "forallE":
                        rule = "plain-field-function"
                    elif f == "sort":
                        rule = "plain-field-sort"
                    elif f == "bvar":
                        rule = "plain-field-bound-variable"
                    elif f == "proj":
                        rule = "plain-field-projection"
                    elif f == "literal":
                        rule = "plain-field-literal"
                    elif f == "const":
                        cn = e.ndig[-1 - children(x)[0]]
                        parts = e.names[-1 - children(x)[0]]
                        lib = library.get(parts) == 0 and is_inductive(b, cn) \
                            and const_with(x, cn, len(b.consts[cn]["levels"]))
                        named = parts in data_set and const_with(x, cn, 0)
                        mine = is_inductive(e, cn) and cn not in b.consts and cn not in t.consts \
                            and const_with(x, cn, 0)
                        if not (lib or named or mine):
                            rule = "plain-field-constant"
                        elif mine and not lib and not named and cn not in met:
                            met.add(cn)
                            walked.append(cn)
                    elif f == "app":
                        args = []
                        h = x
                        while form(h) == "app":
                            args.append(children(h)[1])
                            h = children(h)[0]
                        args.reverse()
                        ok = False
                        if form(h) == "const":
                            cn = e.ndig[-1 - children(h)[0]]
                            parts = e.names[-1 - children(h)[0]]
                            ar = library.get(parts)
                            ok = bool(ar) and ar == len(args) and is_inductive(b, cn) \
                                and const_with(h, cn, len(b.consts[cn]["levels"]))
                        if ok:
                            stack.extend(reversed(args))
                        else:
                            rule = "plain-field-other"
                    else:
                        rule = "plain-field-other"
                if rule is not None:
                    refusals.add(rule, "%s field %d" % (cname, place))
                    holds = False
                    break
            if not holds:
                break
    names = sorted((list(e.consts[x]["parts"]) for x in walked[:w]), key=show)
    if holds:
        print("lean_judge plain: %s is plain data over %d types of the file walked" % (show_name(top), w))
    else:
        print("lean_judge plain: %s is not plain data; the reading ended after %d types of the file walked"
              % (show_name(top), w))
    return {"types": names, "holds": holds}


def write_report(out, report):
    """The report written whole or not at all: encoded first, then written to a new file beside the path (the path
    with `.part` added, made by exclusive creation) and renamed onto the path. None when written, else the line (exit
    2), with nothing left at the path or beside it that was not there before."""
    try:
        data = (json.dumps(report, indent=1, sort_keys=True, ensure_ascii=False) + "\n").encode("utf-8")
    except (UnicodeEncodeError, ValueError, TypeError, RecursionError) as e:
        return "cannot encode the report for %s (%s)" % (out, type(e).__name__)
    part = out + ".part"
    try:
        fd = os.open(part, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o666)
    except OSError as e:
        return "cannot write %s (%s)" % (out, e.strerror)
    try:
        with os.fdopen(fd, "wb") as fh:
            fh.write(data)
        os.replace(part, out)
    except OSError as e:
        try:
            os.unlink(part)
        except OSError:
            pass
        return "cannot write %s (%s)" % (out, e.strerror)
    return None


def main(argv=None):
    ap = argparse.ArgumentParser(prog="lean_judge.py")
    ap.add_argument("mode", choices=("scan", "pin", "axioms", "cross", "groups", "reach", "statement", "same",
                                     "plain"))
    ap.add_argument("--pins")
    ap.add_argument("--export")
    ap.add_argument("--reference")
    ap.add_argument("--listing")
    ap.add_argument("--allowed")
    ap.add_argument("--tree")
    ap.add_argument("--lakefile")
    ap.add_argument("--source-tree")
    ap.add_argument("--from-roots")
    ap.add_argument("--may-reach")
    ap.add_argument("--x-terms")
    ap.add_argument("--want-pairs")
    ap.add_argument("--initial-export")
    ap.add_argument("--named-type")
    ap.add_argument("--data-types")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    need = {"scan": ("pins", "export"), "pin": ("pins", "reference", "export"),
            "axioms": ("pins", "reference", "export", "allowed"), "cross": ("pins", "export", "listing"),
            "groups": ("tree", "lakefile"),
            "reach": ("pins", "reference", "source_tree", "export", "from_roots", "may_reach"),
            "statement": ("pins", "export", "x_terms", "want_pairs"),
            "same": ("pins", "reference", "source_tree", "initial_export", "export"),
            "plain": ("pins", "reference", "source_tree", "export", "named_type", "data_types")}[a.mode]
    allowed_flags = set(need) | {"out"} | ({"listing"} if a.mode == "scan" else set())
    for f in ("pins", "export", "reference", "listing", "allowed", "tree", "lakefile", "source_tree", "from_roots",
              "may_reach", "x_terms", "want_pairs", "initial_export", "named_type", "data_types"):
        if getattr(a, f) is None and f in need:
            print("lean_judge %s: %s is required" % (a.mode, "--" + f.replace("_", "-")), file=sys.stderr)
            return 2
        if getattr(a, f) is not None and f not in allowed_flags:
            print("lean_judge %s: %s is not read by this mode" % (a.mode, "--" + f.replace("_", "-")), file=sys.stderr)
            return 2
    refusals = Refusals()
    report = {"schema": SCHEMA, "mode": a.mode, "files": [], "pin": None, "axioms_declared": None, "groups": None}
    if a.mode in ("reach", "statement", "same", "plain"):
        report[a.mode] = None
    try:
        if a.mode == "groups":
            groups, outside, nwalked = mode_groups(a.tree, a.lakefile)
            report["groups"] = groups
            report["not_walked"] = outside
            report["walked"] = nwalked
        elif a.mode == "reach":
            pins = load_pins(a.pins)
            roots = read_list(a.from_roots, "roots", "roots")
            admitted = read_list(a.may_reach, "admitted", "admitted")
            b, b_entry = open_export(a.reference, "reference", pins, refusals)
            if b is not None:
                say_scan(b)
                check_reference(b, pins, refusals)
                b.edig = b.ech = b.eoff = None
            report["files"].append(b_entry)
            t, t_entry = open_export(a.source_tree, "tree", pins, refusals)
            if t is not None:
                say_scan(t)
            report["files"].append(t_entry)
            e, e_entry = open_export(a.export, "export", pins, refusals)
            if e is not None:
                say_scan(e)
                report["axioms_declared"] = [list(e.consts[x]["parts"]) for x in e.axioms]
            report["files"].append(e_entry)
            if b is None or t is None or e is None:
                print("lean_judge reach: not made (a file was refused before it was parsed)")
            else:
                report["pin"] = []
                report["reach"] = mode_reach(b, t, e, roots, admitted, refusals, report["pin"])
        elif a.mode == "same":
            pins = load_pins(a.pins)
            got = {}
            for key, path, role in (("b", a.reference, "reference"), ("t", a.source_tree, "tree"),
                                    ("a", a.initial_export, "first"), ("e", a.export, "export")):
                ex, ex_entry = open_export(path, role, pins, refusals)
                if ex is not None:
                    say_scan(ex)
                    if key == "b":
                        check_reference(ex, pins, refusals)
                    if key == "e":
                        report["axioms_declared"] = [list(ex.consts[x]["parts"]) for x in ex.axioms]
                    ex.edig = ex.ech = ex.eoff = None
                report["files"].append(ex_entry)
                got[key] = ex
            if any(got[k] is None for k in "btae"):
                print("lean_judge same: not made (a file was refused before it was parsed)")
            else:
                report["pin"] = []
                report["same"] = mode_same(got["b"], got["t"], got["a"], got["e"], refusals, report["pin"])
        elif a.mode == "plain":
            pins = load_pins(a.pins)
            name = read_list(a.named_type, "type", "name")
            data = read_list(a.data_types, "data types", "names")
            got = {}
            for key, path, role in (("b", a.reference, "reference"), ("t", a.source_tree, "tree"),
                                    ("e", a.export, "export")):
                ex, ex_entry = open_export(path, role, pins, refusals)
                if ex is not None:
                    say_scan(ex)
                    if key == "b":
                        check_reference(ex, pins, refusals)
                    if key == "e":
                        report["axioms_declared"] = [list(ex.consts[x]["parts"]) for x in ex.axioms]
                    else:
                        ex.edig = ex.ech = ex.eoff = None
                report["files"].append(ex_entry)
                got[key] = ex
            if any(got[k] is None for k in "bte"):
                print("lean_judge plain: not made (a file was refused before it was parsed)")
            else:
                report["pin"] = []
                report["plain"] = mode_plain(got["b"], got["t"], got["e"], name, data, refusals, report["pin"])
        elif a.mode == "statement":
            pins = load_pins(a.pins)
            pairs = read_list(a.want_pairs, "pairs", "pairs")
            e, e_entry = open_export(a.export, "export", pins, refusals)
            if e is not None:
                say_scan(e)
                report["axioms_declared"] = [list(e.consts[x]["parts"]) for x in e.axioms]
            report["files"].append(e_entry)
            x, x_entry = open_export(a.x_terms, "terms", pins, refusals)
            if x is not None:
                say_scan(x)
            report["files"].append(x_entry)
            if e is None or x is None:
                print("lean_judge statement: not made (a file was refused before it was parsed)")
            else:
                report["statement"] = mode_statement(e, x, pairs, refusals)
        else:
            pins = load_pins(a.pins)
            allowed = None
            if a.mode == "axioms":
                try:
                    al = json.loads(Path(a.allowed).read_text(encoding="utf-8"))
                except (OSError, ValueError, RecursionError) as e:
                    raise Usage("allowed: cannot read %s (%s)" % (a.allowed, e))
                if type(al) is not list or not all(type(x) is str and x for x in al):
                    raise Usage("allowed: %s is not a JSON list of names" % a.allowed)
                # an allowed name is written as Lean prints it (Quot.sound): its parts are its dot-separated strings
                allowed = {tuple(x.split(".")) for x in al}
            b = None
            if a.mode in ("pin", "axioms"):
                b, b_entry = open_export(a.reference, "reference", pins, refusals)
                if b is not None:
                    say_scan(b)
                    check_reference(b, pins, refusals)
                    # only B's constants are read from here on: its term tables are let go before E is read
                    b.edig = b.ech = b.eoff = None
                report["files"].append(b_entry)
            e, e_entry = open_export(a.export, "export", pins, refusals)
            if e is not None:
                say_scan(e)
            report["files"].append(e_entry)
            if e is not None:
                report["axioms_declared"] = [list(e.consts[x]["parts"]) for x in e.axioms]
            if a.mode == "scan" and a.listing and e is not None:
                _, _, last = read_listing(a.listing, refusals, last_only=True)
                if last is not None and (last["count"] != len(e.order) or last["map_size"] != len(e.order)):
                    refusals.add("scan-listing-count", "the listing's last line %s; this tool counts %d constant "
                                 "records" % (written(last), len(e.order)))
            if a.mode == "pin":
                if b is not None and e is not None:
                    report["pin"] = mode_pin(b, e, refusals)
                else:
                    print("lean_judge pin: not made (a file was refused before it was parsed)")
            if a.mode == "axioms" and b is not None and e is not None:
                n, bad = mode_axioms(b, e, allowed, refusals)
                print("lean_judge axioms: the export declares %d axioms (%s); %d outside the allowed list; %d "
                      "constants reach one" % (len(e.axioms), ", ".join(show_name(e.consts[x]["parts"]) for x in e.axioms),
                                               len(bad), n))
            if a.mode == "cross" and e is not None:
                mode_cross(e, a.listing, refusals)
    except Usage as u:
        print("lean_judge %s: %s" % (a.mode, u), file=sys.stderr)
        return 2
    report["refused"] = refusals.items
    report["count"] = len(refusals)
    print("lean_judge %s: %d refused" % (a.mode, len(refusals)))
    if a.out:
        why = write_report(a.out, report)
        if why is not None:
            print("lean_judge: %s" % why, file=sys.stderr)
            return 2
    return 1 if len(refusals) else 0


if __name__ == "__main__":
    sys.exit(main())
