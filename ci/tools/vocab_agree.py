#!/usr/bin/env python3
"""GATE-SPEC-001, row kind vocab-agree: the kernel vocabulary's JSON side agrees with its Lean side.

    python3 -I -B ci/tools/vocab_agree.py --root TREE --rows HEAD_ROWS.json [--base-rows BASE_ROWS.json]
                                          [--lakefile-base BASE_LAKEFILE.toml] [--out R.json]
    python3 -I -B ci/tools/vocab_agree.py --root GATE --meta ci/spec/vocab/META.json

Each row names a list in one JSON file and one declaration in a .lean file, and says they hold the same
names: an `inductive` declaration's constructors, or a `structure` declaration's fields. The .lean file is read as text;
no Lean runs. A row:

    {"id": "...", "json": "kernel/vocab/OPERATORS.json", "select": ["operators", "*", "lean"],
     "names": "same" | "snake_to_camel" | "pascal_to_camel",
     "lean": "grammar/Vocab.lean", "decl": "Op", "kind": "inductive" | "structure", "order": "exact" | "set"}

`select` walks the JSON: a string is a key, "*" maps over a list, an object {key: value} picks the one list element
whose key has that value, and ["keys"], only as the last step, gives an object's keys in the file's order; a row with
it refuses a key given twice in any one object of its file. `names` converts each JSON name to the Lean spelling.
`order: exact` compares the two lists in order; `set` compares them as sets. Either way a name listed twice on one
side is a mismatch.

Rows are add-only: with --base-rows (the base commit's rows), every base row must appear among the given rows
byte-identical after canonical JSON; a base row edited or removed is reported BASE-ROW-CHANGED and fails the run, so a
change can extend the pairings (a new vocabulary file with its row) but never re-pair or drop one.

Over the tree (not --meta, unless a case asks for it), a row may pair only a kernel/vocab/*.json file, or a
tools/footing/NAME.grammar.json file (NAME: [a-z0-9][a-z0-9_-]{0,63}), with a .lean file under one of the root
directories a lakefile.toml gives its AssureCore library — the base commit's
(--lakefile-base, as lean_check takes it), so a change cannot widen the roots it is judged against; without the flag,
the tree's own — so the Lean side is always compiled Lean that lean_check reads; any other path, or one that escapes
the root, is a setup error (exit 2).

Coverage: every kernel/vocab/*.json file in the tree must be named by at least one row; one that is not is reported
UNCOVERED and fails the run, so a new vocabulary file cannot land without its Lean side being checked.

The report holds, per row: ok, json_count, lean_count, missing_in_lean, missing_in_json (sorted), order_ok and
duplicates; and the uncovered files. Exit 0 when every row agrees and every file is covered, 1 otherwise, 2 on a setup
error.

--meta runs the tool over committed cases that prove it can fail: each case is a small tree of its own (a vocabulary
file, a .lean file and the rows over them) with the exit the tool must give over it and the sha256 of its files
(sorted `sha256  path` lines); a case whose files differ from its sha is a setup error (exit 2). A case may also
state `expect_setup`, beside an expected exit 2 only (a setup error of the meta run otherwise): the text the tool's
setup error over it must be, whole; such a case gives its stated exit only when its run ends in exactly that setup
error, and its printed line adds `; setup: ` and the text of the setup error the run gave, or `None` where the run
gave none, and, where that differs from the stated text, `, expected: ` and the stated text. A case may also state
`expect_count_tail`, a text: the count line its run gives (the `vocab_agree: N rows, ...` line, as the run over the
tree prints it) must END with exactly that text after `base rows changed` (`, N families not covered`, the cover
gap's `, cover: ...`, or the empty text); such a case is as stated only when its exit is and its tail is, and its
printed line adds `; count tail: ` and the tail the run gave in the one-line form below (`null` where the run gave no
count line, as a setup error gives none), and, where that differs, `, expected: ` and the stated text. A tail stated
beside an expected exit 2, or one that is no text, can never be as stated (ci/spec/vocab/META-CONTROL-TAIL.json holds
a case whose tail is wrong; over it the meta run exits 1). A case without the key is read exactly as before it. The
key pins the count line only: what a DISAGREE line names (a cover row's ids, say) is shown by prints and the cases
pin exits; the key is not widened to DISAGREE lines (one key, one use). A case holds no key but `id`, `dir`,
`expect_exit`, `files_sha256`, `strict_paths`, `expect_setup` and `expect_count_tail`: any other (a mistyped
`expect_setups`, whose pin would otherwise be lost without a word) is a setup error of the meta run, exit 2, that
names the case and the key (ci/spec/vocab/META-CONTROL-KEY.json holds one such case). The meta run exits 0 only
when every case is as stated, 1 when any is not. Stdlib only.

A row of the kind `numeral` holds the figure of each entry of a vocabulary file to the digits of one Lean
definition. It has exactly these keys, and a row that lacks one or holds another is a setup error:

    {"id": "...", "json": "kernel/vocab/CAPS.json", "select": ["caps"], "name": "name",
     "lean": "grammar/Caps.lean", "kind": "numeral"}

`select` is written as above and ends at one list itself, the entries (a selection that is not one list is a
setup error; nothing is joined); a list with no entry is a setup error. Each entry is an object
whose member named by `name` is a name of the tool's name form (IDENT, no full stop): the short name as written
after `def`; namespaces are not read. Its figure is given in exactly one of two ways: `value` a JSON integer of zero
or more and no member `value_text`; or `value` null and `value_text` a text of decimal digits with no leading zero
unless it is the one digit 0. Any other form (both, neither, `value` absent, a truth value, a fraction, an exponent,
a negative number, another text) is a setup error that names the row and the entry's place in the list, counted
from 0; so is an entry that is no object, lacks the member, or whose name is no text of the form, a name given by
two entries, and a key given twice in any one object of the file. `-0` reads as the JSON reader gives it, the
integer 0. No other member of an entry is read. In the .lean file with its comments taken out, the definition of
NAME is the one line `def NAME : Nat := DIGITS`: nothing before `def`, the words parted by one or more spaces or
tabs, DIGITS with no leading zero unless the one digit 0, and only spaces or tabs after it. A line that begins
`def NAME` and is not of that form, or two lines of the form for one name, is a setup error that names the name.
Figures are compared as texts of digits, so they agree as whole numbers of any size (a `value` the JSON reader
refuses for its length is a setup error, as for any file). A name with no line of the form is under
missing_in_lean. The row's report holds the standing members (json_count the entries, lean_count the definitions
found, missing_in_json empty, order_ok true, duplicates empty) and `figures_differ`, the names whose figures differ,
sorted; the line printed for a row that disagrees adds `; figures differ: ` and those names. No figure is printed
or reported. A row of the standing kinds is read as before and may not hold `name`. A numeral row's files pass the
same path rule, count for coverage and are held by the add-only rule as any row's.

What a numeral row does not hold: that the line it reads is a declaration Lean elaborates, or the only one of that
name (it reads lines of the text with its comments taken out, and knows no text literal and no word before `def`);
that the definition it reads is the one a theorem of the tree uses; that the
figure is the one the code applies (an entry's `constant` member, or any member but `name`, `value` and
`value_text`, is not read); and that a definition written in another form states the same number.

The footing interface's application data file. A row may name, as its JSON side, exactly the path
grammar/footing/APPLICATION.json beside the two forms above; no other path under grammar/ is admitted, and the
coverage rule does not ask a row for that file. `names` may also be `last_part`: the text after the name's last
full stop, or the whole text where it holds none; a text that ends in a full stop, or is empty, is a setup error
that names the row. Two more row kinds read entries, objects whose member named by `member` is a Lean name; an
entry that does not hold that member is passed over, and no other member of an entry is read. Each has exactly the
keys below (another key, or one missing, is a setup error; a row of the standing kinds or of the kind `numeral`
may not hold `member`), and a key given twice in any one object of its file is a setup error:

    {"id": "...", "json": "grammar/footing/APPLICATION.json", "select": ["fields", "Assure.Footing.Param"],
     "member": "lean_field", "names": "last_part", "lean": "grammar/footing/Application.lean", "decl": "Param",
     "kind": "fields" | "arguments"}

- `fields`: `select` ends at one list of entries; `names` converts each member text. The row agrees when the
  converted texts of the entries that hold the member are exactly the structure's fields, read as a `structure`
  row reads them, in the Lean file's order. A list with no entry, or none that holds the member, is a setup error.
- `arguments`: `select` ends at one object, each key naming a constructor and each value a list of entries;
  `names` converts the keys and no member text. In the text with its comments taken out, the type's head line is
  found as an `inductive` row finds it; its block is the lines after it, to the first line that is blank, that
  begins with no blank, or whose first word is `deriving`. A constructor is a line of the block that begins, after
  its blanks, with a bar and then a name; its arguments are the groups that follow on that line, each `(NAME : TYPE)`
  (NAME with no blank before it, one or more spaces or tabs on each side of the colon, then the type's text, its
  round brackets balanced, to the bracket that closes the group), one or more spaces or tabs before each group and
  only spaces or tabs after the last. A constructor line that holds anything else after its name (a group with two
  names, a group in braces or square brackets, a colon and a type outside the groups, a second bar, other text) is
  not of the form; so is one whose text goes on to a following line of the block that does not begin with a bar
  (such a line where no constructor stands before it is a setup error). A constructor not of the form disagrees and
  its arguments are not read another way; the constructors after it are read. The row agrees when the converted
  keys are exactly the constructors in the Lean file's order and, for each, the member texts of its entries that
  hold the member are exactly that constructor's arguments' names in order. Its report gains `constructors_differ`:
  the constructors that differ, by converted name, sorted, one on either side alone among them; json_count and
  lean_count count constructors, and the printed line of such a row that disagrees adds `; constructors differ: `
  and those names.
For both kinds a selection that ends elsewhere, a value that is no list, an entry that is no object, a member that
is no text, and a text (a converted key, a converted `fields` member text, an `arguments` member text as written)
that is not a name of the form IDENT, is a setup error that names the row and the place. Names alone are printed
and reported.

What a row of these two kinds does not hold: a field's or an argument's type; any member of an entry but the one
named; an entry that does not hold the member; a constructor or a field written after a blank line, or after a line
that holds only a comment, inside its declaration, which is not read (the standing kinds end a declaration the same
way); and that a program reads the data file and not a list of its own.

A row of the kind `constants` holds a list copied by hand into one Lean definition equal to the list its owner keeps,
the owner a JSON file or a Rust source file. It has exactly these keys, and may hold one more, `shape` (SHAPES below;
another key, or one missing, is a setup error; a row of the standing kinds may not hold `def`, `form` or `owner`,
and the kinds `numeral`, `fields` and `arguments` hold only their own keys):

    {"id": "...", "kind": "constants", "lean": "profiles/P.lean", "def": "serverFiles",
     "form": "json" | "rust", "owner": "kernel/profiles/P/ROSTER.json" | "kernel/src/M.rs",
     "select": ["majors", "14"] | "SERVER_FILES"}

A row without `shape` is read exactly as the paragraphs to SHAPES say, and only so.

THE LEAN SIDE. The .lean file is read as text with its comments taken out (`--` to the line's end and `/- -/`,
nested; a text or character literal is known, so a comment mark inside one is text). A line that defines the name,
one where `def`, `abbrev`, `theorem`, `lemma`, `instance`, `opaque`, `axiom`, `structure`, `inductive`, `class` or
`example` stands as a word followed by blanks and `def` as a whole name (a name joined to another by a full stop is
another name), must stand once in the file, and be the one line `def NAME : TYPE :=` with nothing before `def`, the
words parted by spaces or tabs, TYPE exactly `String`, `List String` or `List (String × String ...)` (two or more,
each `×` with blanks on both sides). Its value is the text after `:=` and the lines after it that begin with a space
or a tab or are empty, to the first line that begins with neither; that line must begin with a letter, `@` or `#`,
and not with `where`, `termination_by`, `decreasing_by` or `deriving` as a word (which go on this definition).
Before the definition, the text before its line (comments and the inner characters of literals taken out, blanks and
line ends at its end passed over) is read for three things only, and holds none of them: an end in one of the words
`private`, `protected`, `public`, `noncomputable`, `partial`, `unsafe`, `nonrec`, `meta` or `in` (a modifier on a
line of its own, or a command such as `set_option ... in` that applies to the definition); an end in a `]` whose
matching `[` (brackets counted over lines) follows `@`, or that has no matching `[`; an `@[` on its last line that
holds text (an attribute). No other text before the definition is read; a doc comment is a comment. The value is,
between tokens only spaces, tabs and line ends: for `String` one text literal; for `List String`
`[` literals parted by `,` `]`; for the tuple type `[` tuples parted by `,` `]`, each `(` as many literals parted
by `,` as the type names `)`; no comma before a closing bracket. A text literal is a quotation mark, characters
none of which is a quotation mark, a backslash or a line end, and a quotation mark: no escape is read. Anything
else under the name (no definition, two, a word before `def`, another type, a definition by pattern matching, an
attribute or a modifier before it, an append, a name or any other text in the value, a comma before a closing
bracket, a literal that holds a backslash or does not close on its line, a line that begins with no blank and goes
on the value, or one of the four words above after it) is a setup error that names the row and the name; nothing is
skipped and nothing is joined.

THE OWNER, by `form`. `json`: the file is read as JSON with no key given twice in any one object (a setup error
otherwise), and `select`, a list of steps written and walked as a standing row's, ending at exactly one value: a
text, a list of texts, or a list of lists of texts all of one length of two or more (a tuple each); anything else
is a setup error. `rust`: `select` is the constant's name and the file is read as text with its comments taken out
(`//` to the line's end and `/* */`, nested; text, raw text, byte text and character and byte character literals
known). A line's depth is the count of round, square and brace brackets opened and not closed before it, on the text
with comments and the inner characters of literals taken out. The item is the one line, at the file's top level
(depth 0), `const NAME: TYPE = ` with only `pub`, `pub(crate)`, `pub(super)` or `pub(self)` before `const`, TYPE
`&str` or `[ELEM; N]`, ELEM `&str` or a tuple `(&str, &str ...)` of two or more (`&'static str` reads as `&str`; a
slice `&[ELEM]`, whose value would be written `&[...]`, is not read: no constant this reader is for is one); its
value, to the first `;` outside a literal, is written as a Lean value of the matching type is, but a comma may stand
before a closing bracket, and only blanks follow the `;` on its line. A setup error that names the row and the name:
a line of the file that holds `const`, `static`, `fn`, `struct`, `enum`, `type`, `union`, `trait` or `mod` followed
by the name other than once (two items of the name, a module's included); the one such line not of the form or not
at depth 0 (inside a module, an `impl`, a `fn`, or a macro call or any bracket opened on an earlier line); an
attribute on the item (the line before it, blank lines and comments passed over, begins with `#` or ends with `]`);
a macro (a `!` in the value, or a line at depth 0 that invokes a macro, a name with `!` and a bracket, and holds the
name as a word); a length N written that is not the count of the items; no `;` after the value; text after the `;`
on its line; any text in the value not of the form (a raw text, a byte text, a name, a number, a `&`).
LINES. Both readers part a file's text into lines at the line feed alone, the text with its comments taken out and
the same text with the inner characters of its literals taken out alike (a form feed, a vertical tab, a carriage
return or any other character at which a reader of lines might break is text of its line); masking keeps each
character's place, a literal left open to the file's end included, so the two hold one count of lines and a line
of one is the same line of the other. Two counts that differ are a setup error that names the row.
Both sides' files, the .lean and the owner, must be regular files that the row's path reaches through no link, every
part of the path looked at (a setup error otherwise), over the tree and in --meta.
Of these refusals two have no committed meta case, as no committed tree can plant them: the link, for a meta case is
a committed tree, and this tree holds no link (the boundary gate refuses one); and a path that resolves outside the
repository (the tree's boundary check refuses such a file). The work that would show the link by a case: a link
planted when the meta run starts, in a scratch copy of the case; a unit of its own. An absolute path and a `..` part
of a path are refused by one condition, which a case shows (const-owner-parent-part: a `..` part whose path stays
inside the tree). A path that is no regular file has its case (a directory).

THE PATH RULE, over the tree. A `constants` row's owner is admitted only by named, closed patterns: for `json`
exactly kernel/profiles/NAME/ROSTER.json, a profile's pinned list (NAME: [a-z0-9][a-z0-9_-]{0,63}), and a profile's
own three files by their exact place, kernel/profiles/NAME/F or kernel/profiles/NAME/NAME/F, F exactly HEAD.json,
WORDS.json or CLAIMS-TABLE.json (the tree places each profile's HEAD.json at one of those two depths, as
kernel/profiles/pg-declared/ and kernel/profiles/python/django/; no other depth and no other file is admitted, and a
row of any shape may name them), and beside those three the kernel's own list of profile words by its exact place,
kernel/lists/PROFILE-WORDS.json (that one path, matched whole and by no pattern: no other file of kernel/lists/ is
admitted); for `rust` a path kernel/src/PARTS.rs, each part of [a-z0-9_]+. Its .lean file
passes the standing rule (a .lean file under the base's AssureCore roots). No other path is admitted for a
`constants` row, no standing kind is widened, and the coverage rule is what it was: these files are not vocabulary
files, none is ever UNCOVERED, and a `constants` row covers none (it names no `json`).

THE COMPARISON. The sides must be of one shape (a text, a list, or a list of tuples of one length; a setup error
otherwise, so a text and a list of one text do not agree, they are refused); a single text (a Lean `String` and a
Rust `&str`, or a JSON text) is one item. An empty list on both sides agrees. Items are compared as lists, in order;
a tuple is shown as its JSON text with no blanks (`["a","b"]`). The
row's report holds the standing members (json_count the owner's items whatever its form, lean_count the
definition's, missing_in_lean and missing_in_json sorted, order_ok, duplicates) and `owner_form`, `json` or `rust`;
it agrees when no item is missing on either side, the order is the same and no item stands twice on a side. Rows of
the kind are held by the add-only rule as any row's; the printed line of one that disagrees is the standing kinds'.

SHAPES. `shape` is exactly one of the texts `list`, `text` and `number` (any other value is a setup error that names
the row). A row that holds it is read as above with these changes, and no other:
- the Lean TYPE is the one of the shape: `text` exactly `String`, `number` exactly `Nat`, `list` `List String` or
  the tuple type; the definition is found, and every refusal above applies, as for a row without the key. The value
  of a `text` is one text literal as above; of a `number`, one natural numeral: decimal digits with no leading zero
  unless the one digit 0, only spaces, tabs and line ends around it, on the definition's line or the lines that go on
  it (`def cap : Nat := 64`, or `:=` and the numeral on the next line). A sign, a separator (`_`), a base prefix, a
  leading zero, a name, an expression or two numerals is a setup error that names the row and the name.
- `rust`: a `number` reads the item `const NAME: INT = DIGITS;`, INT exactly one of u8, u16, u32, u64, u128, usize,
  i8, i16, i32, i64, i128, isize, DIGITS one decimal numeral as the Lean one (an underscore, a type suffix such as
  `64usize`, a sign, a base prefix or a leading zero is refused), the visibility words, the depth, the attribute,
  the macro, the second item and the text after the `;` refused as for the array form; a `list` refuses an item of
  type `&str`; a `text` has no Rust form in this reader, and a row of the shape text with `form` rust is refused.
- `json`: a step of `select` may be, beside a key, "*" and ["keys"] as above, an object of exactly one key of a
  closed set (an object of two keys, another key, or a value of another type is a setup error that names the row
  and the step; the standing filter object {KEY: VALUE} is not read in such a row):
  {"where": {"M": "V"}} over a list of objects keeps, in order, the items whose member M is the text V;
  {"each": "M"} over a list of objects gives the list of each item's member M, each a text;
  {"distinct": true} over a list of texts gives the list with later repeats dropped;
  {"only": true} over a list gives its one item; over a list of none or of more than one item the row DISAGREES
  (the files disagree, not the row's form): its report adds `only_not_one`, the list (a text shown as itself, any
  other item as its JSON text with no blanks), and its printed line adds `; only over N items: ` and the list whole
  in the one-line form below, then `; lean ` and the Lean value whole.
  For `where` and `each` a value that is no list, an item that is no object, or one whose member is sent and is no
  text (a null among them), is a setup error that names the row, the step and the item's place counted from 0
  within the list as it stands AT THAT STEP (the list the earlier steps give, a `where` before it having kept some
  items and dropped others), not the item's place within the owner's file.
  Under `where` an object that does not hold the member is simply not kept (it is passed over, as an item whose
  member is another text is) while at least one item of the list holds it; where the list is not empty and NO item
  of it holds the member at all (a member's name written wrongly), the row is a setup error that names the row, the
  step and the member; a member every item holds with no item of the asked text keeps nothing and is no setup error;
  and an empty list gives the empty list, no setup error. Under `each` an object without the member is a setup
  error, as above: every item must be an object whose member is a text. `distinct` over anything
  but a list of texts, and `only` over anything but a list, are setup errors. The FORM of every step (a key, "*",
  ["keys"] last, or a step object as above) is checked before any step is walked, so a row whose `select` holds a
  step of a wrong form is a setup error whatever its earlier steps select (an `only` over none or two before it
  included). The selection ends at one value: for `list` a list of texts or a list of lists of texts of one length
  of two or more, for `text` one text, for `number` one JSON number WRITTEN in the owner's file as a natural
  numeral: decimal digits with no sign, no fraction and no exponent, judged on the number's own text in the file
  (the JSON reader gives it) and not on its parsed value, so `-0`, `0.0`, `64.0` and `1e2` are refused as a
  negative number is (JSON holds no `+1` and no leading zero: such a file is no JSON, a setup error); a truth value
  or a text is refused; anything else at the end is a setup error that names the row.
- comparison: a text with a text byte for byte, a number with a number as integers (both read as numerals with no
  leading zero, so as their digits), a list as above in order; the report and the printed line are a row's above,
  and the report adds `shape`, `owner_value` and `lean_value`, each side's value whole (a text, a numeral's digits as
  a text, or a list, a tuple as a list). A shaped row that disagrees shows BOTH SIDES WHOLE ON ITS ONE LINE: the
  line adds `; owner OWNER lean LEAN` (after an `only` over none or two or more, the `; lean LEAN` above), a
  number as its bare digits and any other value in the one-line form: its JSON text with no blanks and every
  character outside ASCII written as a `\\uXXXX` escape, so no character of a text (a line feed, a carriage return,
  U+2028 or any other at which a reader of lines might break) parts the line. A row without `shape` prints and
  reports what it did before.

What a `constants` row does not hold: that the constant it reads is the one the maker's code uses (the Rust text is
read and nothing is compiled: an item of the same name in another module, a `use` that brings one in, code under a
`cfg`, or a file the crate does not build are not seen); that the Lean definition it reads is the one the statements
use (no Lean runs: a namespace, a `section` variable, or a definition of the name in another file is not seen, and
the statements' theorems are not read); that a JSON list is the one a program reads; and any meaning of the items
beyond their texts. A shaped row holds no more: that a selected list (a `where`, an `each`, a `distinct`, an `only`)
is the list the kernel's code uses (the JSON is read and nothing is run); that a numeral is the figure the code
applies (a Rust integer is read as text: no cast, no overflow and no `cfg` is seen); and that the Lean definition
is the one an entry uses (no Lean runs). An owner file nested beyond the JSON reader's depth ends the run with a
failure (the reader's own error, exit 1) and not a named setup error, for a row of any kind, as it did before.

A row of the kind `cover` holds a COUNT: every built line of a profile's claims table has its answer-kind row, and
every such row has its line. It has exactly these keys, each a text (another key, one missing, or a value of another
type is a setup error that names the row):

    {"id": "profile-entry/WORD/answer-kind-cover", "kind": "cover",
     "owner": "kernel/profiles/WORD/CLAIMS-TABLE.json", "family": "profile-entry/WORD/answer-kind/"}

WORD is exactly [a-z0-9][a-z0-9_-]{0,63} or two such parts joined by one `/` (a profile's word may hold a slash, as
python/django does: the word is its folder's path under kernel/profiles, and an id carries it whole, so the rows of
that profile would be profile-entry/python/django/answer-kind/ID; no standing row's word holds one yet), and its last
part is neither `answer-kind` nor `answer-kind-cover`: a word a/answer-kind would make profile-entry/a/answer-kind/
answer-kind/X a row of two families (a's, ID answer-kind/X, and a/answer-kind's, ID X), so such a word is refused in
the id, the family and the owner (a setup error that names the row) and is no family's word (that id is a row of
a's family alone). The id must be of the form above, the family the id prefix above, and the owner a profile's
CLAIMS-TABLE.json at the place the path rule of a `constants` row admits that file (kernel/profiles/NAME/ or
kernel/profiles/NAME/NAME/, no new pattern), and the WORD of the id, of the family and of the owner's folder must be one word: any of these otherwise
is a setup error that names the row. The owner's form is held over the tree and in --meta alike (the row's word is
read from it); the owner passes the link rule above. A row of the family is a row of the file whose id is the family
followed by a text that is not empty (ID). A cover row with no row of the family in the file
covers nothing and is a setup error that names it; two cover rows of one word (one id: the word decides it) are a
setup error of the rows file that names both by their places, counted from 0.
WHAT IT HOLDS, BOTH WAYS. The owner is read as JSON with no key given twice in any one object; its `lines` is a list
of objects; a line is BUILT where its `answer_kind` is a text, and then its `obligation_id` must be a text (any of
these otherwise is a setup error that names the row). (a) Every built line's `obligation_id` is the ID of a row of
the family; (b) every row of the family has an ID that is the `obligation_id` of a built line. The row agrees when
both hold; else it DISAGREES, and its printed line names the profile and EVERY id each way: `DISAGREE ID: profile
WORD: N built ids, M family rows; built lines with no row [...]; family rows with no built line [...]` (the ids
sorted). Its report holds `kind`, `word`, `family`, `built_count` (built ids, each once), `family_rows`,
`built_without_row` and `rows_without_built_line`.
EACH FAMILY ROW IS HELD TO ITS OWN ID's LINE. The count is by id alone, so it holds that line X is held only where the
row with ID X reads line X: a row profile-entry/WORD/answer-kind/X whose select reads Y's answer kind agrees, and the
count would credit X with a row while nothing holds X's own answer kind (a row copied with its id changed in one place
of two is this slip). So every row of the family must be of the kind `constants`, its `form` `json`, its `owner` the
cover row's owner, and its `select` must hold exactly one step `{"where": {"obligation_id": V}}` (an object of the one
key `where` whose value is an object of the one key `obligation_id`), V equal to the row's own ID. A row of the family
that is not so makes the COVER ROW DISAGREE (the files are wrong, not the rows file's form: no setup error, and the
run goes on to judge and print every other row). Its printed line ends, after the two lists above, in a third:
`; family rows not on their own line [...]`, each such row as `ID: why` (the first of the five that fails, in the
order above), sorted, the list empty where every row reads its own line; its report holds `rows_not_on_own_line`,
the same texts. An agreeing cover row counts in the count line as an agreeing row, as every
row does, and it is held by the add-only rule as every row is.
THE TWO HALVES OF ONE RULE. Half (b) is held first by the family row itself: a family row whose ID's line is not
built is a setup error of THAT row (its step `each` meets a line whose `answer_kind` is no text), as it was before
this kind, word for word, and the run ends there; a family row whose ID has no line at all disagrees itself (its
`only` is over none). The cover row says (b) from its own side wherever the run reaches it (a family row whose
select picks another line's answer, so that the row itself agrees, is refused by the rule above): it never passes
one.
A FAMILY WITH NO COVER ROW IS REFUSED, so the count cannot be skipped by leaving the row out: where the rows file
holds at least one `cover` row, every word that has a row of its family in the file must have its cover row; each
word that has none is printed `FAMILY-NOT-COVERED WORD: ...` and fails the run (exit 1), the count line then adds `,
N families not covered` and the report `families_not_covered`. THE CONDITION, and its reason: the rule is on ONLY
where the rows file holds at least one cover row. The hosted job runs the BASE's copy of this tool over the head's
rows; while the base's tool knows the kind and the base's rows hold families and no cover row, the rule without the
condition would make every other change's round red until the cover rows land. With it, the first cover row turns
the rule on for every family, and taking the cover rows out again is a base row changed, which the add-only rule
refuses. A rows file that holds no cover row is read and judged exactly as before this kind (the same rows, the
same exit), and printed and reported as before but for ONE STATED GAP: where it holds a row of one family or more,
the rule is off over families that stand, so the count line ends `, cover: no cover row in this file; families not
held: N [...]` (N the words whose family has a row in the file, the words sorted) and the report adds
`families_not_held` (those words); this never changes the exit. A rows file with no family row and no cover row
prints and reports nothing of it (nothing is not held); where a cover row stands it is not printed either (the count
line's `, N families not covered` says the rule's state).
What a cover row does NOT hold: that a family row's Lean constant equals its line's answer kind, the VALUE (that is
the family row's own check, a `constants` row; the cover row holds only that the row reads its own id's line, by the
form of its select); that a line SHOULD be built, or that a profile with built lines has any row at all
(nobody's here: a profile with no family row in the file asks for no cover row); any member of a line but
`obligation_id` and `answer_kind`; and that the claims table is the one a program reads."""
import argparse
import hashlib
import json
import re
import stat
import sys
import tomllib
from pathlib import Path

IDENT = r"[A-Za-z_][A-Za-z0-9_']*"
NAME_MAPS = ("same", "snake_to_camel", "pascal_to_camel", "last_part")
KEYS_STEP = ["keys"]
STANDING_KEYS = ("id", "json", "select", "names", "lean", "decl", "kind", "order")
NUMERAL_KEYS = ("id", "json", "select", "name", "lean", "kind")
DIGITS = r"0|[1-9][0-9]*"
ENTRY_KEYS = ("id", "json", "select", "member", "names", "lean", "decl", "kind")
APP_DATA = "grammar/footing/APPLICATION.json"
META_CASE_KEYS = ("id", "dir", "expect_exit", "files_sha256", "strict_paths", "expect_setup", "expect_count_tail")


class SetupError(Exception):
    pass


def convert(name: str, how: str, where: str = "") -> str:
    if how == "last_part":
        if not name or name.endswith("."):
            raise SetupError(f"{where}: the name {name!r} is empty or ends in a full stop (names last_part)")
        return name.rsplit(".", 1)[-1]
    if how == "same":
        return name
    if how == "snake_to_camel":
        head, *rest = name.split("_")
        return head + "".join(p[:1].upper() + p[1:] for p in rest)
    if how == "pascal_to_camel":
        return name[:1].lower() + name[1:]
    raise SetupError(f"unknown names map {how!r}")


def walk(doc, steps, where):
    if isinstance(steps, list) and KEYS_STEP in steps[:-1]:
        raise SetupError(f"{where}: the keys step {KEYS_STEP!r} stands before another step")
    cur = [doc]
    for st in steps:
        nxt = []
        for v in cur:
            if st == "*":
                if not isinstance(v, list):
                    raise SetupError(f"{where}: '*' over a non-list")
                nxt.extend(v)
            elif isinstance(st, dict):
                if not isinstance(v, list) or len(st) != 1:
                    raise SetupError(f"{where}: a filter {st!r} needs a list and one key")
                (k, want), = st.items()
                hits = [x for x in v if isinstance(x, dict) and x.get(k) == want]
                if len(hits) != 1:
                    raise SetupError(f"{where}: filter {st!r} matched {len(hits)} elements")
                nxt.append(hits[0])
            elif isinstance(st, str):
                if not isinstance(v, dict) or st not in v:
                    raise SetupError(f"{where}: no key {st!r}")
                nxt.append(v[st])
            elif st == KEYS_STEP:
                if not isinstance(v, dict):
                    raise SetupError(f"{where}: the keys step {KEYS_STEP!r} over a non-object")
                nxt.append(list(v))
            else:
                raise SetupError(f"{where}: bad step {st!r}")
        cur = nxt
    return cur


def select(doc, steps, where):
    cur = walk(doc, steps, where)
    if len(cur) == 1 and isinstance(cur[0], list):
        cur = cur[0]
    if not all(isinstance(x, str) for x in cur):
        raise SetupError(f"{where}: the selection is not a list of strings")
    return list(cur)


def strip_comments(text: str) -> str:
    out, i, depth = [], 0, 0
    while i < len(text):
        if text.startswith("/-", i):
            depth, i = depth + 1, i + 2
            continue
        if depth and text.startswith("-/", i):
            depth, i = depth - 1, i + 2
            continue
        if depth:
            out.append("\n" if text[i] == "\n" else " ")
            i += 1
            continue
        if text.startswith("--", i):
            j = text.find("\n", i)
            i = len(text) if j < 0 else j
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def lean_names(text: str, decl: str, kind: str, where: str):
    lines = strip_comments(text).splitlines()
    head = re.compile(r"^(?:private\s+|protected\s+)?" + kind + r"\s+" + re.escape(decl) + r"\b.*\bwhere\s*$")
    at = [i for i, ln in enumerate(lines) if head.match(ln)]
    if len(at) != 1:
        raise SetupError(f"{where}: `{kind} {decl} ... where` found {len(at)} times")
    names = []
    for ln in lines[at[0] + 1:]:
        if kind == "inductive":
            if not re.match(r"^\s+\|", ln):
                break
            for seg in ln.split("|")[1:]:
                m = re.match(r"\s*(" + IDENT + ")", seg)
                if not m:
                    raise SetupError(f"{where}: unreadable constructor in {ln.strip()!r}")
                names.append(m.group(1))
        else:
            m = re.match(r"^\s+(" + IDENT + r")\s*:", ln)
            if not m:
                break
            names.append(m.group(1))
    if not names:
        raise SetupError(f"{where}: {kind} {decl} has no {'constructors' if kind == 'inductive' else 'fields'}")
    return names


def lean_root_dirs(lakefile: Path):
    try:
        doc = tomllib.loads(lakefile.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        raise SetupError(f"lakefile.toml: {e}") from None
    libs = [l for l in doc.get("lean_lib") or [] if l.get("name") == "AssureCore"]
    if len(libs) != 1 or not libs[0].get("roots"):
        raise SetupError("lakefile.toml declares no AssureCore library roots")
    return sorted({str(r).split(".")[0] + "/" for r in libs[0]["roots"]})


def check_paths(root: Path, row: dict, where: str, lean_dirs):
    for k in ("json", "lean"):
        p = row[k]
        inside = (root / p).resolve()
        try:
            inside.relative_to(root.resolve())
        except ValueError:
            raise SetupError(f"{where}: row path outside the vocab or Lean roots: {p!r}") from None
    j, l = row["json"], row["lean"]
    if not (j.startswith("kernel/vocab/") and j.endswith(".json") and "/" not in j[len("kernel/vocab/"):]
            or re.fullmatch(r"tools/footing/[a-z0-9][a-z0-9_-]{0,63}\.grammar\.json", j) or j == APP_DATA):
        raise SetupError(f"{where}: row path outside the vocab or Lean roots: {j!r}")
    if not (l.endswith(".lean") and l.startswith(tuple(lean_dirs))):
        raise SetupError(f"{where}: row path outside the vocab or Lean roots: {l!r}")


def exact_keys(row: dict, keys, where):
    extra, missing = [k for k in row if k not in keys], [k for k in keys if k not in row]
    if extra or missing:
        raise SetupError(f"{where}: a row of the kind {row['kind']!r} has exactly the keys {list(keys)}; "
                         f"other keys {extra}, missing {missing}")


def entries_of(doc, steps, where):
    """The one list the steps end at, its entries each an object; a selection of several lists is not joined."""
    cur = walk(doc, steps, where)
    if len(cur) != 1 or not isinstance(cur[0], list):
        raise SetupError(f"{where}: the selection is not one list of entries (the steps end at the list itself)")
    if not cur[0]:
        raise SetupError(f"{where}: the selected list has no entry")
    for i, e in enumerate(cur[0]):
        if not isinstance(e, dict):
            raise SetupError(f"{where}: entry {i} (counted from 0) is no object")
    return cur[0]


def figure(e: dict, where: str):
    """An entry's figure as a text of digits, by the two forms; any other form is a setup error."""
    v = e.get("value", ...)
    if v is ...:
        raise SetupError(f"{where}: no 'value'")
    if isinstance(v, int) and not isinstance(v, bool):
        if "value_text" in e:
            raise SetupError(f"{where}: 'value' and 'value_text' both given")
        if v < 0:
            raise SetupError(f"{where}: 'value' is a negative number")
        return str(v)
    if v is None:
        t = e.get("value_text")
        if not isinstance(t, str) or not re.fullmatch(DIGITS, t):
            raise SetupError(f"{where}: 'value' null and 'value_text' not a text of digits without a leading zero")
        return t
    raise SetupError(f"{where}: 'value' is neither a JSON integer of zero or more nor null")


def numeral_defs(text: str, names, where: str):
    """name -> the digits of its one line `def NAME : Nat := DIGITS`; a name with no line of the form is left out."""
    lines = strip_comments(text).splitlines()
    form = re.compile(r"def[ \t]+(" + IDENT + r")[ \t]+:[ \t]+Nat[ \t]+:=[ \t]+(" + DIGITS + r")[ \t]*")
    found = {}
    for n in names:
        begins = re.compile(r"def[ \t]+" + re.escape(n) + r"(?![A-Za-z0-9_'])")
        hits = []
        for ln in lines:
            if begins.match(ln):
                m = form.fullmatch(ln)
                if not m or m.group(1) != n:
                    raise SetupError(f"{where}: a line begins `def {n}` and is not `def {n} : Nat := DIGITS`")
                hits.append(m.group(2))
        if len(hits) > 1:
            raise SetupError(f"{where}: {len(hits)} lines `def {n} : Nat := DIGITS`")
        if hits:
            found[n] = hits[0]
    return found


def check_numeral(root: Path, row: dict, lean_dirs, where: str):
    exact_keys(row, NUMERAL_KEYS, where)
    for k in ("json", "lean"):
        p = Path(row[k])
        if p.is_absolute() or ".." in p.parts:
            raise SetupError(f"{where}: {k} must be a path inside the tree")
    if lean_dirs is not None:
        check_paths(root, row, where, lean_dirs)

    def once(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                raise SetupError(f"{where}: the key {k!r} is given twice in one object of {row['json']!r}")
            seen.add(k)
        return dict(pairs)
    try:
        doc = json.loads((root / row["json"]).read_text(encoding="utf-8"), object_pairs_hook=once)
        lean = (root / row["lean"]).read_text(encoding="utf-8")
    except (OSError, ValueError) as e:
        raise SetupError(f"{where}: {e}") from None
    member = row["name"]
    if not isinstance(member, str):
        raise SetupError(f"{where}: 'name' is no text")
    names, figs = [], {}
    for i, e in enumerate(entries_of(doc, row["select"], where)):
        at = f"{where}: entry {i} (counted from 0)"
        n = e.get(member)
        if not isinstance(n, str) or not re.fullmatch(IDENT, n):
            raise SetupError(f"{at}: its {member!r} is not a name of the form {IDENT}")
        if n in figs:
            raise SetupError(f"{where}: the name {n!r} stands twice among the entries")
        names.append(n)
        figs[n] = figure(e, at)
    defs = numeral_defs(lean, names, where)

    def plain(d):
        return d.lstrip("0") or "0"
    differ = sorted(n for n in names if n in defs and plain(defs[n]) != plain(figs[n]))
    miss_lean = sorted(n for n in names if n not in defs)
    return {"id": row.get("id"), "ok": not differ and not miss_lean, "json_count": len(names),
            "lean_count": len(defs), "missing_in_lean": miss_lean, "missing_in_json": [], "order_ok": True,
            "duplicates": [], "figures_differ": differ}


def lean_constructors(text: str, decl: str, where: str):
    """[(name, argument names or None)] of an inductive type's block; None marks a constructor not of the form."""
    lines = strip_comments(text).splitlines()
    head = re.compile(r"^(?:private\s+|protected\s+)?inductive\s+" + re.escape(decl) + r"\b.*\bwhere\s*$")
    at = [i for i, ln in enumerate(lines) if head.match(ln)]
    if len(at) != 1:
        raise SetupError(f"{where}: `inductive {decl} ... where` found {len(at)} times")
    ctors = []
    for ln in lines[at[0] + 1:]:
        if not ln.strip() or ln[0] not in " \t" or ln.split()[0] == "deriving":
            break
        s = ln.lstrip(" \t")
        if s.startswith("|"):
            m = re.match(r"\|[ \t]*(" + IDENT + ")", s)
            if not m:
                raise SetupError(f"{where}: unreadable constructor in {ln.strip()!r}")
            ctors.append([m.group(1), groups(s[m.end():])])
        elif not ctors:
            raise SetupError(f"{where}: a line of the block of {decl} goes on no constructor: {ln.strip()!r}")
        else:
            ctors[-1][1] = None
    if not ctors:
        raise SetupError(f"{where}: inductive {decl} has no constructors")
    return [tuple(c) for c in ctors]


def groups(rest: str):
    """The argument names of the text after a constructor's name, or None where it is not of the form."""
    if "|" in rest:
        return None
    group = re.compile(r"\((" + IDENT + r")[ \t]+:[ \t]+")
    args, i = [], 0
    while True:
        j = i
        while j < len(rest) and rest[j] in " \t":
            j += 1
        if j == len(rest):
            return args
        if j == i or rest[j] != "(":
            return None
        m = group.match(rest, j)
        if not m:
            return None
        k, depth = m.end(), 1
        while k < len(rest) and depth:
            depth += {"(": 1, ")": -1}.get(rest[k], 0)
            k += 1
        if depth or not rest[m.end():k - 1].strip():
            return None
        args.append(m.group(1))
        i = k


def check_entries(root: Path, row: dict, lean_dirs, where: str):
    """A `fields` or an `arguments` row."""
    exact_keys(row, ENTRY_KEYS, where)
    if row["names"] not in NAME_MAPS:
        raise SetupError(f"{where}: bad names")
    if not all(isinstance(row[k], str) for k in ("member", "decl")):
        raise SetupError(f"{where}: 'member' and 'decl' must be texts")
    for k in ("json", "lean"):
        p = Path(row[k])
        if p.is_absolute() or ".." in p.parts:
            raise SetupError(f"{where}: {k} must be a path inside the tree")
    if lean_dirs is not None:
        check_paths(root, row, where, lean_dirs)

    def once(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                raise SetupError(f"{where}: the key {k!r} is given twice in one object of {row['json']!r}")
            seen.add(k)
        return dict(pairs)
    try:
        doc = json.loads((root / row["json"]).read_text(encoding="utf-8"), object_pairs_hook=once)
        lean = (root / row["lean"]).read_text(encoding="utf-8")
    except (OSError, ValueError) as e:
        raise SetupError(f"{where}: {e}") from None
    member, how = row["member"], row["names"]

    def texts(entries, at, conv):
        out = []
        for i, e in enumerate(entries):
            pl = f"{at}entry {i} (counted from 0)"
            if not isinstance(e, dict):
                raise SetupError(f"{pl} is no object")
            if member not in e:
                continue
            n = e[member]
            if not isinstance(n, str):
                raise SetupError(f"{pl}: its {member!r} is no text")
            c = convert(n, how, pl) if conv else n
            if not re.fullmatch(IDENT, c):
                raise SetupError(f"{pl}: its {member!r} {n!r} is not a name of the form {IDENT}"
                                 + (f" once converted ({c!r})" if conv else ""))
            out.append(c)
        return out

    if row["kind"] == "fields":
        j = texts(entries_of(doc, row["select"], where), f"{where}: ", True)
        if not j:
            raise SetupError(f"{where}: no entry holds {member!r}")
        lv = lean_names(lean, row["decl"], "structure", where)
        jargs = largs = {}
    else:
        cur = walk(doc, row["select"], where)
        if len(cur) != 1 or not isinstance(cur[0], dict):
            raise SetupError(f"{where}: the selection is not one object (the steps end at the object itself)")
        if not cur[0]:
            raise SetupError(f"{where}: the selected object has no key")
        j, jargs = [], {}
        for k, v in cur[0].items():
            at = f"{where}: key {k!r}"
            c = convert(k, how, at)
            if not re.fullmatch(IDENT, c):
                raise SetupError(f"{at}: converted to {c!r}, not a name of the form {IDENT}")
            if not isinstance(v, list):
                raise SetupError(f"{at}: its value is no list")
            jargs.setdefault(c, texts(v, f"{at}, ", False))
            j.append(c)
        ctors = lean_constructors(lean, row["decl"], where)
        lv, largs = [n for n, _ in ctors], {}
        for n, a in ctors:
            largs.setdefault(n, a)
    dups = sorted({n for n in j if j.count(n) > 1} | {n for n in lv if lv.count(n) > 1})
    miss_lean, miss_json = sorted(set(j) - set(lv)), sorted(set(lv) - set(j))
    order_ok = j == lv
    rep = {"id": row.get("id"), "ok": not dups and not miss_lean and not miss_json and order_ok,
           "json_count": len(j), "lean_count": len(lv), "missing_in_lean": miss_lean, "missing_in_json": miss_json,
           "order_ok": order_ok, "duplicates": dups}
    if row["kind"] == "arguments":
        differ = sorted(set(miss_lean) | set(miss_json)
                        | {n for n in set(j) & set(lv) if largs[n] is None or largs[n] != jargs[n]})
        rep["constructors_differ"] = differ
        rep["ok"] = rep["ok"] and not differ
    return rep


CONST_KEYS = ("id", "kind", "lean", "def", "form", "owner", "select")
CONST_LEAN_TYPE = (r"(String|List[ \t]+String|List[ \t]+\(String(?:[ \t]+×[ \t]+String)+\))")
LEAN_MODIFIERS = ("private", "protected", "public", "noncomputable", "partial", "unsafe", "nonrec", "meta", "in")
LEAN_GOES_ON = ("where", "termination_by", "decreasing_by", "deriving")
ROSTER_PATH = r"kernel/profiles/[a-z0-9][a-z0-9_-]{0,63}/ROSTER\.json"
PROFILE_FILE_PATH = (r"kernel/profiles/[a-z0-9][a-z0-9_-]{0,63}(?:/[a-z0-9][a-z0-9_-]{0,63})?"
                     r"/(?:HEAD|WORDS|CLAIMS-TABLE)\.json")
KERNEL_PROFILE_WORDS = "kernel/lists/PROFILE-WORDS.json"
RUST_PATH = r"kernel/src/(?:[a-z0-9_]+/)*[a-z0-9_]+\.rs"
CONST_SHAPES = ("list", "text", "number")
SHAPE_LEAN_TYPE = {"text": r"(String)", "number": r"(Nat)",
                   "list": r"(List[ \t]+String|List[ \t]+\(String(?:[ \t]+×[ \t]+String)+\))"}
RUST_INT = r"(?:u8|u16|u32|u64|u128|usize|i8|i16|i32|i64|i128|isize)"
STEP_KEYS = ("where", "each", "distinct", "only")
NATURAL_TEXT = r"0|[1-9][0-9]*"


class WrittenInt(int):
    """A JSON integer as the reader gives it to a row of the shape number, holding its own text in the file."""
    def __new__(cls, text):
        o = super().__new__(cls, text)
        o.text = text
        return o


class WrittenFloat(float):
    """A JSON number with a fraction or an exponent, holding its own text in the file."""
    def __new__(cls, text):
        o = super().__new__(cls, text)
        o.text = text
        return o


class OnlyNotOne(Exception):
    """An `only` step met a list of none or of more than one item: a disagreement of the files."""
    def __init__(self, items):
        super().__init__(items)
        self.items = items
RUST_STR = r"&(?:'static[ \t]+)?str"
RUST_TUPLE = r"\(" + RUST_STR + r"(?:[ \t]*,[ \t]*" + RUST_STR + r")+\)"


def code_text(text: str, lang: str):
    """(text, masked): the text with its comments made blanks (line ends kept), and the same with each text and
    character literal's inner characters made blanks too. Literals are known, so a comment mark inside one is text."""
    line, opn, cls = ("--", "/-", "-/") if lang == "lean" else ("//", "/*", "*/")
    out, mask, i, n, prefix = [], [], 0, len(text), False

    def put(s, m=None):
        out.append(s)
        mask.append(s if m is None else m)
    while i < n:
        if text.startswith(opn, i):
            depth, j = 1, i + 2
            while j < n and depth:
                if text.startswith(opn, j):
                    depth, j = depth + 1, j + 2
                elif text.startswith(cls, j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            put("".join("\n" if c == "\n" else " " for c in text[i:j]))
            i = j
            continue
        if text.startswith(line, i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            put(" " * (j - i))
            i = j
            continue
        prev = text[i - 1] if i else " "
        ident_before = (prev.isalnum() or prev in "_'") and not prefix
        prefix = False
        if lang == "rust" and text[i] == "b" and not ident_before and text[i + 1:i + 2] in ("'", '"', "r"):
            put("b")
            i, prefix = i + 1, True
            continue
        if lang == "rust" and text[i] == "r" and not ident_before:
            m = re.match(r'r(#*)"', text[i:])
            if m:
                end = text.find('"' + m.group(1), i + m.end())
                j = n if end < 0 else end + 1 + len(m.group(1))
                seg = text[i:j]
                put(seg, "".join("\n" if c == "\n" else " " for c in seg))
                i = j
                continue
        if text[i] == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            closed = j < n
            j = min(j + 1, n)
            seg = text[i:j]
            inner = "".join("\n" if c == "\n" else " " for c in (seg[1:-1] if closed else seg[1:]))
            put(seg, '"' + inner + ('"' if closed else ""))
            i = j
            continue
        if text[i] == "'" and not ident_before:
            m = re.match(r"'(?:\\(?:u\{[0-9A-Fa-f]{1,6}\}|x[0-9A-Fa-f]{2}|.)|[^\\\n'])'", text[i:])
            if m:
                put(m.group(0), "'" + " " * (len(m.group(0)) - 2) + "'")
                i += m.end()
                continue
        put(text[i])
        i += 1
    return "".join(out), "".join(mask)


def value_items(text: str, shape: str, arity: int, lang: str, where: str):
    """The items of a value written as text: shape `text` one literal, `list` a list of literals, `tuples` a list of
    tuples of `arity` literals. Between tokens only spaces, tabs and line ends; a literal is a pair of quotation marks
    around characters none of which is a backslash or a line end. Any other text is a setup error."""
    toks, i = [], 0
    while i < len(text):
        c = text[i]
        if c in " \t\r\n":
            i += 1
        elif c in "[](),":
            toks.append(c)
            i += 1
        elif c == '"':
            j = i + 1
            while j < len(text) and text[j] not in '"\n':
                j += 1
            lit = text[i + 1:j]
            if "\\" in lit:
                raise SetupError(f"{where}: a text literal holds a backslash, a form this reader does not read")
            if j >= len(text) or text[j] != '"':
                raise SetupError(f"{where}: a text literal that does not close on its line")
            toks.append(("lit", lit))
            i = j + 1
        else:
            m = re.match(r"[^\s\[\](),\"]+", text[i:])
            raise SetupError(f"{where}: the value holds text that is no literal: {m.group(0)[:40]!r}")
    pos = [0]

    def take(want=None):
        if pos[0] >= len(toks):
            raise SetupError(f"{where}: the value ends early")
        t = toks[pos[0]]
        if want is not None and t != want:
            raise SetupError(f"{where}: the value is not of the form (at token {pos[0]})")
        pos[0] += 1
        return t

    def lit():
        t = take()
        if not isinstance(t, tuple):
            raise SetupError(f"{where}: the value is not of the form (a literal is wanted at token {pos[0] - 1})")
        return t[1]

    def trailing_comma(close):
        if lang == "rust" and pos[0] + 1 < len(toks) and toks[pos[0]] == "," and toks[pos[0] + 1] == close:
            take(",")
            return True
        return False
    if shape == "text":
        items = [lit()]
    else:
        take("[")
        items = []
        if pos[0] < len(toks) and toks[pos[0]] == "]":
            take("]")
        else:
            while True:
                if shape == "list":
                    items.append(lit())
                else:
                    take("(")
                    tup = [lit()]
                    for _ in range(arity - 1):
                        take(",")
                        tup.append(lit())
                    trailing_comma(")")
                    take(")")
                    items.append(tuple(tup))
                if trailing_comma("]"):
                    take("]")
                    break
                t = take()
                if t == "]":
                    break
                if t != ",":
                    raise SetupError(f"{where}: the value is not of the form (at token {pos[0] - 1})")
    if pos[0] != len(toks):
        raise SetupError(f"{where}: text after the value")
    return items


def lean_constant(text: str, name: str, where: str, shape=None):
    """(shape, arity, items) of the one definition `def NAME : TYPE :=` in the text with its comments taken out. A
    row's `shape`, where it holds one, decides the one TYPE read: text `String`, number `Nat`, list a list type."""
    clean, masked = code_text(text, "lean")
    lines, mlines = clean.split("\n"), masked.split("\n")
    if len(lines) != len(mlines):
        raise SetupError(f"{where}: the Lean file's text and its masked text part into {len(lines)} and {len(mlines)} "
                         "lines (the counts must be one)")
    word = re.compile(r"(?<![A-Za-z0-9_'.])(?:def|abbrev|theorem|lemma|instance|opaque|axiom|structure|inductive"
                      r"|class|example)[ \t]+" + re.escape(name) + r"(?![A-Za-z0-9_'.])")
    ltype = CONST_LEAN_TYPE if shape is None else SHAPE_LEAN_TYPE[shape]
    head = re.compile(r"def[ \t]+" + re.escape(name) + r"[ \t]+:[ \t]+" + ltype + r"[ \t]+:=(.*)")
    at = [i for i, ln in enumerate(lines) if word.search(ln)]
    if len(at) != 1:
        raise SetupError(f"{where}: {len(at)} definitions of the Lean name {name!r} (exactly one is read)")
    m = head.fullmatch(lines[at[0]])
    if not m and shape is None:
        raise SetupError(f"{where}: the definition of {name!r} is not of the form `def {name} : TYPE :=` "
                         "(TYPE String, List String or List (String × String ...))")
    if not m:
        types = {"text": "String", "number": "Nat", "list": "List String or List (String × String ...)"}[shape]
        raise SetupError(f"{where}: the definition of {name!r} is not of the form `def {name} : TYPE :=` "
                         f"(TYPE {types}, for the shape {shape})")
    before = "\n".join(mlines[:at[0]]).rstrip()
    if re.search(r"(?<![A-Za-z0-9_'.])(?:" + "|".join(LEAN_MODIFIERS) + r")$", before):
        raise SetupError(f"{where}: a modifier word stands before the definition of {name!r}")
    if before.endswith("]"):
        depth, p = 0, len(before) - 1
        while p >= 0:
            depth += {"]": 1, "[": -1}.get(before[p], 0)
            if depth == 0:
                break
            p -= 1
        if p < 0 or (p > 0 and before[p - 1] == "@"):
            raise SetupError(f"{where}: an attribute stands before the definition of {name!r}")
    if "@[" in before.rsplit("\n", 1)[-1]:
        raise SetupError(f"{where}: an attribute stands before the definition of {name!r}")
    ty = m.group(1)
    arity = 1 + ty.count("×")
    asked = shape
    shape = "number" if ty == "Nat" else "text" if ty == "String" else ("list" if arity == 1 else "tuples")
    body = [m.group(2)]
    for ln in lines[at[0] + 1:]:
        if ln and ln[0] not in " \t":
            if not re.match(r"[A-Za-z@#]", ln):
                raise SetupError(f"{where}: a line that begins with no blank goes on the definition of {name!r}")
            goes_on = re.match(r"(" + "|".join(LEAN_GOES_ON) + r")(?![A-Za-z0-9_'.])", ln)
            if goes_on:
                raise SetupError(f"{where}: a line that begins `{goes_on.group(1)}` goes on the definition of {name!r}")
            break
        body.append(ln)
    if asked == "number":
        return shape, 1, [numeral_value("\n".join(body), f"{where}: the Lean {name!r}")]
    return shape, arity, value_items("\n".join(body), shape, arity, "lean", f"{where}: the Lean {name!r}")


def numeral_value(text: str, where: str) -> str:
    """The one natural numeral a value is: decimal digits with no leading zero unless the one digit 0, with only
    spaces, tabs and line ends around it; anything else (a sign, a separator, a base prefix, a suffix, a name, an
    expression, two numerals) is a setup error."""
    v = text.strip(" \t\r\n")
    if not re.fullmatch(DIGITS, v):
        raise SetupError(f"{where}: the value is not one natural numeral in decimal digits (no sign, separator, "
                         "base prefix, suffix or leading zero is read)")
    return v


def rust_constant(text: str, name: str, where: str, shape=None):
    """(shape, arity, items) of the one top-level `const NAME: TYPE = VALUE;` in the text with its comments taken
    out. A row of the shape number reads TYPE an integer type and VALUE one decimal numeral."""
    clean, masked = code_text(text, "rust")
    lines, mlines = clean.split("\n"), masked.split("\n")
    if len(lines) != len(mlines):
        raise SetupError(f"{where}: the owner's text and its masked text part into {len(lines)} and {len(mlines)} "
                         "lines (the counts must be one)")
    word = re.compile(r"(?<![A-Za-z0-9_])(?:const|static|fn|struct|enum|type|union|trait|mod)[ \t]+(?:mut[ \t]+)?"
                      + re.escape(name) + r"(?![A-Za-z0-9_])")
    bare = re.compile(r"(?<![A-Za-z0-9_])" + re.escape(name) + r"(?![A-Za-z0-9_])")
    depth, depths = 0, []
    for ml in mlines:
        depths.append(depth)
        depth += sum(ml.count(c) for c in "([{") - sum(ml.count(c) for c in ")]}")
    for i, ml in enumerate(mlines):
        if depths[i] == 0 and re.search(r"[A-Za-z_][A-Za-z0-9_]*![ \t]*[(\[{]", ml) and bare.search(ml):
            raise SetupError(f"{where}: a macro at the file's top level names {name!r}")
    at = [i for i, ml in enumerate(mlines) if word.search(ml)]
    if len(at) != 1:
        raise SetupError(f"{where}: {len(at)} items of the Rust name {name!r} in the file (exactly one is read)")
    k = at[0]
    if shape == "number":
        ty = r"(" + RUST_INT + r")()()"
    else:
        ty = (r"(" + RUST_STR + r"|\[(" + RUST_STR + r"|" + RUST_TUPLE + r")[ \t]*;[ \t]*(" + DIGITS + r")\])")
    head = re.compile(r"(?:pub(?:\((?:crate|super|self)\))?[ \t]+)?const[ \t]+" + re.escape(name) + r"[ \t]*:[ \t]*"
                      + ty + r"[ \t]*=(.*)")
    m = head.fullmatch(lines[k])
    if (not m or depths[k] != 0) and shape == "number":
        raise SetupError(f"{where}: the item {name!r} is not a top-level `const {name}: INT = ...` of the form "
                         "(INT an integer type, for the shape number)")
    if not m or depths[k] != 0:
        raise SetupError(f"{where}: the item {name!r} is not a top-level `const {name}: TYPE = ...` of the form")
    j = k - 1
    while j >= 0 and not lines[j].strip():
        j -= 1
    if j >= 0 and (lines[j].lstrip().startswith("#") or lines[j].rstrip().endswith("]")):
        raise SetupError(f"{where}: an attribute stands on the item {name!r}")
    elem, asked = m.group(2), shape
    shape = "text" if elem is None else ("tuples" if elem.startswith("(") else "list")
    arity = 1 if shape != "tuples" else elem.count(",") + 1
    body, rest = [m.group(4)], lines[k + 1:]
    while True:
        joined = "\n".join(body)
        semi = [p for p, c in enumerate(code_text(joined, "rust")[1]) if c == ";"]
        if semi:
            break
        if not rest:
            raise SetupError(f"{where}: the item {name!r} has no closing `;`")
        body.append(rest.pop(0))
    value, after = joined[:semi[0]], joined[semi[0] + 1:]
    if after.strip():
        raise SetupError(f"{where}: text after the item {name!r} on its last line")
    if "!" in code_text(value, "rust")[1]:
        raise SetupError(f"{where}: a macro in the value of {name!r}")
    if asked == "number":
        return "number", 1, [numeral_value(value, f"{where}: the Rust {name!r}")]
    items = value_items(value, shape, arity, "rust", f"{where}: the Rust {name!r}")
    if m.group(3) is not None and int(m.group(3)) != len(items):
        raise SetupError(f"{where}: the length written for {name!r} is {m.group(3)}, the items are {len(items)}")
    return shape, arity, items


def plain_file(root: Path, rel: str, where: str) -> Path:
    """root/rel where no part of rel is a link and the last is a regular file; else a setup error."""
    p = Path(rel)
    if p.is_absolute() or ".." in p.parts or not p.parts:
        raise SetupError(f"{where}: {rel!r} must be a path inside the tree")
    cur = root
    for part in p.parts:
        cur = cur / part
        try:
            st = cur.lstat()
        except OSError:
            raise SetupError(f"{where}: no file {rel!r}") from None
        if stat.S_ISLNK(st.st_mode):
            raise SetupError(f"{where}: {rel!r} is reached through a link")
    if not stat.S_ISREG(st.st_mode):
        raise SetupError(f"{where}: {rel!r} is no regular file")
    return cur


def json_constant(doc, steps, where):
    """(shape, arity, items) of the one value the steps end at: a text, a list of texts, or a list of lists of texts
    of one length of two or more."""
    cur = walk(doc, steps, where)
    if len(cur) != 1:
        raise SetupError(f"{where}: the selection is not one value (nothing is joined)")
    v = cur[0]
    if isinstance(v, str):
        return "text", 1, [v]
    if isinstance(v, list) and all(isinstance(x, str) for x in v):
        return "list", 1, list(v)
    if isinstance(v, list) and all(isinstance(x, list) and all(isinstance(y, str) for y in x) for x in v):
        ar = {len(x) for x in v}
        if len(ar) == 1 and min(ar) >= 2:
            return "tuples", min(ar), [tuple(x) for x in v]
    raise SetupError(f"{where}: the selection is not a text, a list of texts or a list of lists of texts of one "
                     "length of two or more")


def step_object(st, where):
    """(key, value) of a step object of a shaped row, one key of the closed set and a value of its type."""
    if len(st) != 1:
        raise SetupError(f"{where}: the step {st!r} is not an object of one key ({', '.join(STEP_KEYS)})")
    (k, v), = st.items()
    if k not in STEP_KEYS:
        raise SetupError(f"{where}: the step {st!r}: the key {k!r} is not one of {', '.join(STEP_KEYS)}")
    good = {"where": isinstance(v, dict) and len(v) == 1 and all(isinstance(x, str) for x in v.values()),
            "each": isinstance(v, str), "distinct": v is True, "only": v is True}[k]
    if not good:
        want = {"where": "an object of one member whose value is a text", "each": "a text (the member's name)",
                "distinct": "true", "only": "true"}[k]
        raise SetupError(f"{where}: the step {st!r}: the value of {k!r} is {want}")
    return k, v


def objects_member(v, st, member, where, absent_kept_out=False):
    """For `where` and `each`: the value is a list of objects each holding `member` as a text. With
    absent_kept_out (`where`), an object without the member is left out of the list given back, not refused; one
    whose member is sent and is no text (a null among them) is still refused; and a list that is not empty where no
    item holds the member at all is refused (an empty list is not)."""
    if not isinstance(v, list):
        raise SetupError(f"{where}: the step {st!r} needs a list of objects")
    out = []
    for i, x in enumerate(v):
        if not isinstance(x, dict):
            raise SetupError(f"{where}: the step {st!r}: item {i} (counted from 0) is no object")
        if absent_kept_out and member not in x:
            continue
        if not isinstance(x.get(member), str):
            raise SetupError(f"{where}: the step {st!r}: item {i} (counted from 0) holds no member {member!r} "
                             "that is a text")
        out.append(x)
    if absent_kept_out and v and not out:
        raise SetupError(f"{where}: the step {st!r}: no item of the list ({len(v)} "
                         f"{'item' if len(v) == 1 else 'items'}) holds the member {member!r}")
    return out


def walk_shaped(doc, steps, where):
    """A shaped row's selection: a text key, '*', ["keys"] last, as a standing row walks them, and the four step
    objects; a selection that is not one value is a setup error. An `only` over a list of none or of more than one
    item raises OnlyNotOne."""
    if KEYS_STEP in steps[:-1]:
        raise SetupError(f"{where}: the keys step {KEYS_STEP!r} stands before another step")
    for st in steps:
        if isinstance(st, dict):
            step_object(st, where)
        elif not (isinstance(st, str) or st == KEYS_STEP):
            raise SetupError(f"{where}: bad step {st!r}")
    cur = [doc]
    for st in steps:
        if not isinstance(st, dict):
            cur = [y for v in cur for y in walk(v, [st], where)]
            continue
        k, arg = step_object(st, where)
        nxt = []
        for v in cur:
            if k == "where":
                (m, want), = arg.items()
                nxt.append([x for x in objects_member(v, st, m, where, absent_kept_out=True) if x[m] == want])
            elif k == "each":
                nxt.append([x[arg] for x in objects_member(v, st, arg, where)])
            elif k == "distinct":
                if not isinstance(v, list) or not all(isinstance(x, str) for x in v):
                    raise SetupError(f"{where}: the step {st!r} needs a list of texts")
                seen, out = set(), []
                for x in v:
                    if x not in seen:
                        seen.add(x)
                        out.append(x)
                nxt.append(out)
            else:
                if not isinstance(v, list):
                    raise SetupError(f"{where}: the step {st!r} needs a list")
                if len(v) != 1:
                    raise OnlyNotOne(v)
                nxt.append(v[0])
        cur = nxt
    if len(cur) != 1:
        raise SetupError(f"{where}: the selection is not one value (nothing is joined)")
    return cur[0]


def shaped_owner(v, shape, where):
    """(shape, arity, items) of the value a shaped row's selection ends at, which must be of the row's shape."""
    if shape == "text" and isinstance(v, str):
        return "text", 1, [v]
    if shape == "number" and isinstance(v, WrittenInt) and re.fullmatch(NATURAL_TEXT, v.text):
        return "number", 1, [v.text]
    if shape == "number" and isinstance(v, WrittenInt) and v >= 0:
        raise SetupError(f"{where}: the selection of a row of the shape number ends at a number written "
                         f"{v.text[:60]}, not as a natural numeral (no sign, no fraction, no exponent is read)")
    if shape == "list":
        if isinstance(v, list) and all(isinstance(x, str) for x in v):
            return "list", 1, list(v)
        if isinstance(v, list) and v and all(isinstance(x, list) and all(isinstance(y, str) for y in x) for x in v):
            ar = {len(x) for x in v}
            if len(ar) == 1 and min(ar) >= 2:
                return "tuples", min(ar), [tuple(x) for x in v]
    want = {"text": "one text", "number": "one integer of zero or more (no truth value, no fraction)",
            "list": "a list of texts or a list of lists of texts of one length of two or more"}[shape]
    seen = v.text if isinstance(v, (WrittenInt, WrittenFloat)) else json.dumps(v, ensure_ascii=False)
    raise SetupError(f"{where}: the selection of a row of the shape {shape} ends at {want}; it ends at {seen[:60]}")


def check_constants(root: Path, row: dict, lean_dirs, where: str):
    """A `constants` row: a hand-copied Lean list held to its owner, in order."""
    exact_keys(row, CONST_KEYS + ("shape",) if "shape" in row else CONST_KEYS, where)
    form, owner, sel, name = row["form"], row["owner"], row["select"], row["def"]
    shape = row.get("shape")
    if "shape" in row and shape not in CONST_SHAPES:
        raise SetupError(f"{where}: 'shape' is one of {', '.join(CONST_SHAPES)}, not {shape!r}")
    if form not in ("json", "rust"):
        raise SetupError(f"{where}: 'form' is 'json' or 'rust'")
    if shape == "text" and form == "rust":
        raise SetupError(f"{where}: a row of the shape text has no Rust form (its owner is a JSON file)")
    if not all(isinstance(row[k], str) for k in ("lean", "owner", "def")) or not re.fullmatch(IDENT, name):
        raise SetupError(f"{where}: 'lean' and 'owner' must be texts and 'def' a name of the form {IDENT}")
    if form == "rust" and not (isinstance(sel, str) and re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", sel)):
        raise SetupError(f"{where}: a rust row's 'select' is the constant's name")
    if form == "json" and not (isinstance(sel, list) and sel):
        raise SetupError(f"{where}: a json row's 'select' is a list of steps")
    if lean_dirs is not None and not (re.fullmatch(RUST_PATH, owner) if form == "rust" else
                                      re.fullmatch(ROSTER_PATH, owner) or re.fullmatch(PROFILE_FILE_PATH, owner)
                                      or owner == KERNEL_PROFILE_WORDS):
        raise SetupError(f"{where}: row path outside the owner patterns of a constants row: {owner!r}")
    op = plain_file(root, owner, where)
    lp = plain_file(root, row["lean"], where)
    if lean_dirs is not None:
        lean_path = row["lean"]
        if not (lean_path.endswith(".lean") and lean_path.startswith(tuple(lean_dirs))):
            raise SetupError(f"{where}: row path outside the vocab or Lean roots: {lean_path!r}")

    def once(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                raise SetupError(f"{where}: the key {k!r} is given twice in one object of {owner!r}")
            seen.add(k)
        return dict(pairs)
    try:
        otext = op.read_text(encoding="utf-8")
        lean = lp.read_text(encoding="utf-8")
        written = {"parse_int": WrittenInt, "parse_float": WrittenFloat} if shape == "number" else {}
        doc = json.loads(otext, object_pairs_hook=once, **written) if form == "json" else None
    except (OSError, ValueError) as e:
        raise SetupError(f"{where}: {e}") from None
    only = None
    if shape is None and form == "json":
        oshape, oar, oitems = json_constant(doc, sel, where)
    elif shape is None:
        oshape, oar, oitems = rust_constant(otext, sel, where)
    elif form == "json":
        try:
            oshape, oar, oitems = shaped_owner(walk_shaped(doc, sel, where), shape, where)
        except OnlyNotOne as e:
            only = e.items
    else:
        oshape, oar, oitems = rust_constant(otext, sel, where, shape)
        if shape == "list" and oshape not in ("list", "tuples"):
            raise SetupError(f"{where}: the owner holds {oshape}, not a list (the row's shape is list)")
    lshape, lar, litems = lean_constant(lean, name, where, shape)

    def show(x):
        return x if isinstance(x, str) else json.dumps(list(x), ensure_ascii=False, separators=(",", ":"))

    def whole(sh, items):
        """A side's value whole: a text, a numeral's digits (a text of decimal digits, printed bare), or a list."""
        if sh in ("text", "number"):
            return items[0]
        return [x if isinstance(x, str) else list(x) for x in items]
    if only is not None:
        shown = [x if isinstance(x, str) else json.dumps(x, ensure_ascii=False, separators=(",", ":")) for x in only]
        lv = [show(x) for x in litems]
        return {"id": row.get("id"), "ok": False, "json_count": len(only), "lean_count": len(lv),
                "missing_in_lean": sorted(set(shown) - set(lv)), "missing_in_json": sorted(set(lv) - set(shown)),
                "order_ok": False,
                "duplicates": [], "owner_form": form, "shape": shape, "only_not_one": shown,
                "owner_value": list(only), "lean_value": whole(lshape, litems)}
    if (oshape, oar) != (lshape, lar):
        raise SetupError(f"{where}: the owner holds {oshape} of {oar}, the Lean {name!r} {lshape} of {lar}")

    j, lv = [show(x) for x in oitems], [show(x) for x in litems]
    dups = sorted({n for n in j if j.count(n) > 1} | {n for n in lv if lv.count(n) > 1})
    miss_lean, miss_json = sorted(set(j) - set(lv)), sorted(set(lv) - set(j))
    order_ok = j == lv
    rep = {"id": row.get("id"), "ok": not dups and not miss_lean and not miss_json and order_ok,
           "json_count": len(j), "lean_count": len(lv), "missing_in_lean": miss_lean, "missing_in_json": miss_json,
           "order_ok": order_ok, "duplicates": dups, "owner_form": form}
    if shape is not None:
        rep["shape"] = shape
        rep["owner_value"], rep["lean_value"] = whole(oshape, oitems), whole(lshape, litems)
    return rep


def one_line(v) -> str:
    """A value of the tree in one line: its JSON text with no blanks, every character outside ASCII written as an
    escape, so no character of a text (a line feed, a carriage return, U+2028 or any other) can break the line."""
    return json.dumps(v, ensure_ascii=True, separators=(",", ":"))


COVER_KEYS = ("id", "kind", "owner", "family")
PROFILE_WORD = r"[a-z0-9][a-z0-9_-]{0,63}(?:/[a-z0-9][a-z0-9_-]{0,63})?"
COVER_ID = r"profile-entry/(" + PROFILE_WORD + r")/answer-kind-cover"
COVER_FAMILY = r"profile-entry/(" + PROFILE_WORD + r")/answer-kind/"
COVER_OWNER = r"kernel/profiles/(" + PROFILE_WORD + r")/CLAIMS-TABLE\.json"
# a word whose last part is one of these could not be parted from an id of its family (profile-entry/a/answer-kind/
# answer-kind/X would be a row of the words a and a/answer-kind): refused (the opening text)
COVER_WORD_LAST_REFUSED = ("answer-kind", "answer-kind-cover")


def cover_word(w) -> bool:
    """A word a cover row and a family may have: the profile word form, its last part not refused."""
    return bool(re.fullmatch(PROFILE_WORD, w)) and w.split("/")[-1] not in COVER_WORD_LAST_REFUSED


def own_line_faults(r: dict, family: str, owner: str):
    """Why a row of the family does not read its own id's line from the cover's owner; None where it does."""
    own = r["id"][len(family):]
    if r.get("kind") != "constants":
        return f"{own}: of the kind {r.get('kind')!r}, not 'constants'"
    if r.get("form") != "json":
        return f"{own}: its form is {r.get('form')!r}, not 'json'"
    if r.get("owner") != owner:
        return f"{own}: its owner is {r.get('owner')!r}, not the cover's {owner!r}"
    sel = r.get("select")
    steps = [st["where"]["obligation_id"] for st in (sel if isinstance(sel, list) else [])
             if isinstance(st, dict) and list(st) == ["where"] and isinstance(st["where"], dict)
             and list(st["where"]) == ["obligation_id"]]
    if len(steps) != 1:
        return f"{own}: its select holds {len(steps)} steps {{'where': {{'obligation_id': ...}}}}, not one"
    if steps[0] != own:
        return f"{own}: its select reads the line {steps[0]!r}, not its own"
    return None


def family_words(rid) -> list:
    """The words W for which the id is `profile-entry/W/answer-kind/REST`, W of the profile word form and REST not
    empty: the families the id is a row of."""
    if not isinstance(rid, str) or not rid.startswith("profile-entry/"):
        return []
    parts = rid[len("profile-entry/"):].split("/")
    out = []
    for n in (1, 2):
        w = "/".join(parts[:n])
        if len(parts) > n + 1 and parts[n] == "answer-kind" and "/".join(parts[n + 1:]) and cover_word(w):
            out.append(w)
    return out


def check_cover(root: Path, row: dict, rows, where: str):
    """A `cover` row: every built claims line of its owner has its family row, and every family row its line."""
    exact_keys(row, COVER_KEYS, where)
    if not all(isinstance(row[k], str) for k in COVER_KEYS):
        raise SetupError(f"{where}: a row of the kind 'cover' holds texts only ('id', 'kind', 'owner', 'family')")
    mi, mf, mo = (re.fullmatch(COVER_ID, row["id"]), re.fullmatch(COVER_FAMILY, row["family"]),
                  re.fullmatch(COVER_OWNER, row["owner"]))
    if not mi:
        raise SetupError(f"{where}: a cover row's id is profile-entry/WORD/answer-kind-cover")
    if not mf:
        raise SetupError(f"{where}: a cover row's family is the id prefix profile-entry/WORD/answer-kind/")
    if not mo:
        raise SetupError(f"{where}: row path outside the owner patterns of a cover row (a profile's "
                         f"CLAIMS-TABLE.json): {row['owner']!r}")
    word = mi.group(1)
    if mf.group(1) != word or mo.group(1) != word:
        raise SetupError(f"{where}: the words of its id, family and owner are not one: {word!r}, "
                         f"{mf.group(1)!r}, {mo.group(1)!r}")
    if not cover_word(word):
        raise SetupError(f"{where}: the word {word!r} ends in a part 'answer-kind' or 'answer-kind-cover', which an "
                         "id of its family could not be parted from")
    family = row["family"]
    fam_rows = [r for r in rows if word in family_words(r.get("id"))]
    members = [r.get("id")[len(family):] for r in fam_rows]
    # each row of the family reads its own id's line, or the count by id would hold nothing (the opening text)
    not_own = sorted(f for f in (own_line_faults(r, family, row["owner"]) for r in fam_rows) if f is not None)
    if not members:
        raise SetupError(f"{where}: no row of the family {family!r} stands in the rows file (it covers nothing)")
    op = plain_file(root, row["owner"], where)

    def once(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                raise SetupError(f"{where}: the key {k!r} is given twice in one object of {row['owner']!r}")
            seen.add(k)
        return dict(pairs)
    try:
        doc = json.loads(op.read_text(encoding="utf-8"), object_pairs_hook=once)
    except (OSError, ValueError) as e:
        raise SetupError(f"{where}: {e}") from None
    lines = doc.get("lines") if isinstance(doc, dict) else None
    if not isinstance(lines, list):
        raise SetupError(f"{where}: the owner holds no list 'lines'")
    built = set()
    for i, ln in enumerate(lines):
        if not isinstance(ln, dict):
            raise SetupError(f"{where}: line {i} (counted from 0) of the owner is no object")
        if isinstance(ln.get("answer_kind"), str):
            if not isinstance(ln.get("obligation_id"), str):
                raise SetupError(f"{where}: line {i} (counted from 0) of the owner is built and holds no "
                                 "'obligation_id' that is a text")
            built.add(ln["obligation_id"])
    unrowed = sorted(built - set(members))
    unlined = sorted(set(members) - built)
    return {"id": row["id"], "ok": not unrowed and not unlined and not not_own, "kind": "cover", "word": word,
            "family": family, "built_count": len(built), "family_rows": len(members), "built_without_row": unrowed,
            "rows_without_built_line": unlined, "rows_not_on_own_line": not_own}


def check_row(root: Path, row: dict, lean_dirs=None, rows=()):
    rid = row.get("id")
    where = f"row {rid!r}"
    if row.get("kind") == "cover":
        return check_cover(root, row, rows, where)
    if row.get("kind") == "numeral":
        return check_numeral(root, row, lean_dirs, where)
    if row.get("kind") in ("fields", "arguments"):
        return check_entries(root, row, lean_dirs, where)
    if row.get("kind") == "constants":
        return check_constants(root, row, lean_dirs, where)
    for k in STANDING_KEYS:
        if k not in row:
            raise SetupError(f"{where}: no {k!r}")
    if row["kind"] not in ("inductive", "structure") or row["order"] not in ("exact", "set") or row["names"] not in NAME_MAPS:
        raise SetupError(f"{where}: bad kind, order or names")
    for k in ("name", "member", "def", "form", "owner"):
        if k in row:
            raise SetupError(f"{where}: a row of the kind {row['kind']!r} may not hold {k!r}")
    for k in ("json", "lean"):
        p = Path(row[k])
        if p.is_absolute() or ".." in p.parts:
            raise SetupError(f"{where}: {k} must be a path inside the tree")
    if lean_dirs is not None:
        check_paths(root, row, where, lean_dirs)

    def once(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                raise SetupError(f"{where}: the key {k!r} is given twice in one object of {row['json']!r}")
            seen.add(k)
        return dict(pairs)
    keys_last = isinstance(row["select"], list) and row["select"][-1:] == [KEYS_STEP]
    try:
        doc = json.loads((root / row["json"]).read_text(encoding="utf-8"),
                         object_pairs_hook=once if keys_last else None)
        lean = (root / row["lean"]).read_text(encoding="utf-8")
    except (OSError, ValueError) as e:
        raise SetupError(f"{where}: {e}") from None
    j = [convert(n, row["names"], where) for n in select(doc, row["select"], where)]
    lv = lean_names(lean, row["decl"], row["kind"], where)
    dups = sorted({n for n in j if j.count(n) > 1} | {n for n in lv if lv.count(n) > 1})
    miss_lean, miss_json = sorted(set(j) - set(lv)), sorted(set(lv) - set(j))
    order_ok = j == lv
    ok = not dups and not miss_lean and not miss_json and (order_ok or row["order"] == "set")
    return {"id": rid, "ok": ok, "json_count": len(j), "lean_count": len(lv), "missing_in_lean": miss_lean,
            "missing_in_json": miss_json, "order_ok": order_ok, "duplicates": dups}


def load_rows(path: Path):
    rows = json.loads(path.read_text(encoding="utf-8")).get("rows")
    if not isinstance(rows, list) or not rows or not all(isinstance(r, dict) for r in rows):
        raise SetupError(f"{path.name}: no rows")
    covers = {}
    for i, r in enumerate(rows):
        if r.get("kind") == "cover" and isinstance(r.get("id"), str):
            covers.setdefault(r["id"], []).append(i)
    for cid, at in covers.items():
        if len(at) > 1:
            raise SetupError(f"{path.name}: {len(at)} cover rows of one word, rows "
                             f"{' and '.join(map(str, at))} (counted from 0), each {cid!r}")
    if len({r.get("id") for r in rows}) != len(rows):
        raise SetupError(f"{path.name}: row ids are not unique")
    return rows


def canon(row: dict) -> str:
    return json.dumps(row, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def run_rows(root: Path, rows_path: Path, base_rows_path=None, quiet=False, strict=True, lakefile=None, errors=None,
             count_lines=None):
    """(exit, report) for one tree, its rows and, optionally, the base rows they must keep. strict: the row paths must
    be a kernel/vocab JSON and a .lean under the tree's AssureCore roots."""
    try:
        rows = load_rows(rows_path)
        base = load_rows(base_rows_path) if base_rows_path is not None else []
        dirs = lean_root_dirs(lakefile if lakefile is not None else root / "lakefile.toml") if strict else None
        results = [check_row(root, r, dirs, rows) for r in rows]
    except (OSError, ValueError, SetupError) as e:
        if errors is not None:
            errors.append(str(e))
        if not quiet:
            print(f"vocab_agree: setup error: {e}")
        return 2, None
    have = {canon(r) for r in rows}
    changed = sorted(str(b.get("id")) for b in base if canon(b) not in have)
    named = {Path(r["json"]).as_posix() for r in rows if "json" in r}
    vocab = sorted(p.relative_to(root).as_posix() for p in (root / "kernel/vocab").glob("*.json")) \
        if (root / "kernel/vocab").is_dir() else []
    uncovered = [v for v in vocab if v not in named]
    bad = sum(1 for r in results if not r["ok"])
    # the refusal of a family with no cover row is on only where the rows file holds a cover row (the opening text)
    cover_on = any(r.get("kind") == "cover" for r in rows)
    covered = {r["word"] for r in results if r.get("kind") == "cover"}
    not_covered = sorted({w for r in rows for w in family_words(r.get("id"))} - covered) if cover_on else []
    # while the rule is off, the families it does not hold are stated, so the gap reads as a gap (the opening text)
    not_held = [] if cover_on else sorted({w for r in rows for w in family_words(r.get("id"))})
    count_line = (f"vocab_agree: {len(results)} rows, {len(results) - bad} agree, {bad} disagree, "
                  f"{len(uncovered)} uncovered, {len(changed)} base rows changed"
                  + (f", {len(not_covered)} families not covered" if cover_on else "")
                  + (f", cover: no cover row in this file; families not held: {len(not_held)} {not_held}"
                     if not_held else ""))
    if count_lines is not None:
        count_lines.append(count_line)
    if not quiet:
        for c in changed:
            print(f"BASE-ROW-CHANGED {c}: a base row was edited or removed (rows are add-only)")
        for r in results:
            if not r["ok"] and r.get("kind") == "cover":
                print(f"DISAGREE {r['id']}: profile {r['word']}: {r['built_count']} built ids, {r['family_rows']} "
                      f"family rows; built lines with no row {r['built_without_row']}; family rows with no built "
                      f"line {r['rows_without_built_line']}; family rows not on their own line "
                      f"{r['rows_not_on_own_line']}")
            elif not r["ok"]:
                more = f"; figures differ: {', '.join(r['figures_differ'])}" if "figures_differ" in r else ""
                if "constructors_differ" in r:
                    more = f"; constructors differ: {', '.join(r['constructors_differ'])}"
                if "owner_value" in r:
                    num = r["shape"] == "number"
                    lv = r["lean_value"] if num else one_line(r["lean_value"])
                    if "only_not_one" in r:
                        more = f"; only over {len(r['only_not_one'])} items: {one_line(r['owner_value'])}; lean {lv}"
                    else:
                        more = f"; owner {r['owner_value'] if num else one_line(r['owner_value'])} lean {lv}"
                print(f"DISAGREE {r['id']}: json {r['json_count']} lean {r['lean_count']} missing_in_lean "
                      f"{r['missing_in_lean']} missing_in_json {r['missing_in_json']} order_ok {r['order_ok']} "
                      f"duplicates {r['duplicates']}{more}")
        for v in uncovered:
            print(f"UNCOVERED {v}: no row names it")
        for w in not_covered:
            print(f"FAMILY-NOT-COVERED {w}: rows of the family profile-entry/{w}/answer-kind/ stand and no cover row "
                  f"profile-entry/{w}/answer-kind-cover")
        print(count_line)
    report = {"schema": "assure-core.vocab-agree/v1", "rows": results, "uncovered": uncovered,
              "base_rows_changed": changed}
    if cover_on:
        report["families_not_covered"] = not_covered
    if not_held:
        report["families_not_held"] = not_held
    return (1 if bad or uncovered or changed or not_covered else 0), report


def files_sha(d: Path) -> str:
    lines = sorted("%s  %s" % (hashlib.sha256(p.read_bytes()).hexdigest(), p.relative_to(d).as_posix())
                   for p in d.rglob("*") if p.is_file())
    return hashlib.sha256(("\n".join(lines) + "\n").encode()).hexdigest()


def run_meta(root: Path, meta_path: Path):
    try:
        cases = json.loads(meta_path.read_text(encoding="utf-8")).get("cases")
        if not isinstance(cases, list) or not cases:
            raise SetupError("the meta file has no cases")
        for c in cases:
            if not isinstance(c, dict):
                raise SetupError("a case is no object")
            for k in c:
                if k not in META_CASE_KEYS:
                    raise SetupError(f"case {c.get('id')!r}: the key {k!r} is not a key of a meta case "
                                     f"({', '.join(META_CASE_KEYS)})")
            d = root / c["dir"]
            if Path(c["dir"]).is_absolute() or ".." in Path(c["dir"]).parts or not d.is_dir():
                raise SetupError(f"case {c.get('id')!r}: no directory {c['dir']!r} inside the root")
            if files_sha(d) != c["files_sha256"]:
                raise SetupError(f"case {c['id']!r}: its files differ from the pinned sha256")
            if "expect_setup" in c and not (isinstance(c["expect_setup"], str) and c["expect_exit"] == 2):
                raise SetupError(f"case {c['id']!r}: 'expect_setup' is a text, beside an expected exit 2")
    except (OSError, ValueError, KeyError, SetupError) as e:
        print(f"vocab_agree --meta: setup error: {e}")
        return 2
    wrong = 0
    for c in cases:
        d = root / c["dir"]
        base, lake = d / "BASE-ROWS.json", d / "BASE-LAKEFILE.toml"
        errs, counts = [], []
        got, _ = run_rows(d, d / "ROWS.json", base if base.is_file() else None, quiet=True,
                          strict=bool(c.get("strict_paths")), lakefile=lake if lake.is_file() else None, errors=errs,
                          count_lines=counts)
        good = got == c["expect_exit"]
        more = ""
        if "expect_setup" in c:
            seen = errs[0] if errs else None
            good = good and seen == c["expect_setup"]
            more = f"; setup: {seen}"
            if seen != c["expect_setup"]:
                more += f", expected: {c['expect_setup']}"
        if "expect_count_tail" in c:
            # the count line's text after `base rows changed`; None where the run printed no count line (exit 2)
            tail = counts[0].split(" base rows changed", 1)[1] if counts else None
            good = good and tail == c["expect_count_tail"]
            more += f"; count tail: {one_line(tail)}"
            if tail != c["expect_count_tail"]:
                more += f", expected: {one_line(c['expect_count_tail'])}"
        wrong += not good
        print(("META-OK " if good else "META-WRONG ") + f"{c['id']}: exit {got}, expected {c['expect_exit']}{more}")
    print(f"vocab_agree --meta: {len(cases)} cases, {len(cases) - wrong} as stated, {wrong} not")
    return 1 if wrong else 0


def main(argv=None):
    ap = argparse.ArgumentParser(description="vocab-agree: kernel/vocab JSON lists agree with their Lean declarations")
    ap.add_argument("--root", default=".")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--rows")
    g.add_argument("--meta")
    ap.add_argument("--base-rows", help="the base commit's rows: each must be kept byte-identical (add-only)")
    ap.add_argument("--lakefile-base", help="the base commit's lakefile.toml: the Lean roots rows may point into")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    root = Path(a.root)
    if a.meta:
        return run_meta(root, Path(a.meta))
    rc, report = run_rows(root, Path(a.rows), Path(a.base_rows) if a.base_rows else None,
                          lakefile=Path(a.lakefile_base) if a.lakefile_base else None)
    if a.out and report is not None:
        Path(a.out).write_text(json.dumps(report, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    return rc


if __name__ == "__main__":
    sys.exit(main())
