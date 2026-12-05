# Notes on the FastAPI guard cases: how they are run, and what is not shown

A reference: how the two halves of this folder are run, what has been run and what has not, the test of the
tree, the module's closed form and its names table, and where the files go. Start at this folder's `README.md`.

## The two halves of this folder, and how each is run

**The rule set, over facts written first.** `INPUTS.json` names 334 documents, 328 of them a case's and 6 written by hand: the rule set, the
words file, five kinds files (three of the tree's vocabulary by their paths from the tree's top, then this folder's
two) and `documents/<case>.json`, the case's facts written first as a document of the form the eval word reads.
TWO CASES EXPECT THE STOP (guard-nested-def-default-yield, handler-nested-def-default-yield): the code stage
refuses their file, the kernel's facts word stops on it (kernel/src/trunk/facts.rs, FIRST_STAGE_REFUSED), and
that stop is the tree's rule, so `make_cases.py` writes no expected facts and no document for them, and their
answers' entries say `stop`.
`EXPECTED.txt` holds what a printer over the eval word must print for them: one line an answer the evaluator gives.
`make_cases.py --eval` writes all three from `apps/` and calls no kernel: every word on a line of `EXPECTED.txt` is
one written by hand in the program's list; the ids, the evidence and the order of the lines are the evaluator's own
form. A FastAPI fact names syntax facts (a call, a definition); a document holds a stand-in for each, which no rule
reads. This half says what the rule set answers over those facts. IT SAYS NOTHING OF WHETHER THE MAKERS MAKE THOSE
FACTS FROM SOURCE.

**The gaps of a field are in the expected facts, and a gap of one field withholds that field alone.** Where a
maker writes null in an operand that has a gap construct, it writes the gap beside the fact. The reference reader
states that table a second time (`FIELD_GAPS` in `make_cases.py`), each case's `EXPECTED-FACTS.json` holds the
gaps, and each document carries them as a maker writes them, naming the fact and the field. So a document of this
half and a maker's document of the same case hold the same gaps.

HOW THE EVALUATOR READS A FACT WITH A FIELD UNDER A GAP, and how `EXPECTED.txt` is made. The fact stands known
and its row is run. A test over an operand that is null is UNKNOWN, never yes and never no. A row is NO where one
of its tests is no, and YES where every test is yes. The first row of the table that is not NO is the firing
row, and the answer is KNOWN only where the firing row is YES. So the withheld field decides nothing: a known
answer says that every row before the firing one was answered no, and the firing row yes, on operands that were
told. `make_cases.py --eval` walks the rule set's own table of the routes so (`walk`), for every route of every
document, with the two memberships the table reads and a route's fact does not hold. IT STOPS where a route's
walked word is not the word written by hand in the program's list, and where the walk leaves a route not known:
no case of the folder has one. Every route of the folder with a field under a gap reads `open`: the fields are
ones no line of the table reads (the owner, the module's closed form, the handler, the method, the path, the count of
parameters), and the last line, which tests nothing, fires. OPEN IS NO CREDIT: it is the word of a route
the rules decide nothing for. A route among them whose guard's form 2 test misses a value reads
`absence_test_misses_a_value` instead, by the line ranked ahead of the first line's open, which reads none of those
fields; that word is no credit either.

THE TEST TURNED ROUND (`absence-test-turned-round`, the bare carrier's name as the test) is true for neither absent
value and reads `open`, not `absence_test_misses_a_value`, only because the bare name is outside the closed list of
written forms: `first_test` (absence.rs) reads it `outside_list`, not `absent_false`.

A gap WIDER than one fact that withholds the route kind (a file's, the input's) leaves the routes' row and the
two rows above it not run: no route is answered and the requirement is not established. Each fold reads the
first word of its order that a known member carries; beside a member that is not known only the order's first
word, fails, decides. Each of the rule set's two fold tables (`guard1_part`,
`guard1_obligation`) opens with the line that tests `fails`, and `make_cases.py --eval` stops if one does not.

`apps/EXPECTED-ANSWERS.json` says for each case whether its routes' row is not run.

**NO ROW READS THE TRUNK's PAIR.** The rows over it are cut, so a document made from source, which holds no pair
and one gap in its place where the snapshot tool tells no walk, reads what its other facts say: that gap withholds
nothing a row reads. `apps/EXPECTED-ANSWERS.json` no longer carries a reading from source beside the reading over
the facts written first.

**The makers, from source.** The kernel's own facts word and check word reach the trunk's driver with this
profile's steps (the word `python/fastapi` is built): each case can be driven from its source, its folder laid from
`SOURCES.json` and its declaration handed beside, through the tree's snapshot tool and the check word over the
profile's pinned folder. `run_kernel.py` does that over every case of the folder by the facts word, handed the
profile's group files, the tree's vocabulary, the cut of the table of built makers, the caps files and the pinned
tables the profile's `HEAD.json` names, and holds every FastAPI fact the makers write to the expected facts by kind
and place, operand by operand, then the eval word's words over the makers' document to the words over the case's
document. A case of handed facts is no source: from source it reads what its base case's source makes, and the
program does not run the makers on it. Where the interpreter's code stage refuses a file the facts word stops
whole (the Python line draws no outcome for a file its first stage refused): that stop is the tree's rule, the
case has no document and expects the stop, and the program holds the facts word's line to it. Its counts sum to
the cases twice: the eval word's (EQUAL, DIFFERS, and NOT RUN where a case has no document) and the makers'
(EQUAL, DIFFERS, the stop as expected, NOT RUN on handed facts, NOT RUN on a document written by hand).

## What has been run, and what has not

Run by programs outside the tree, each over every case:

- the kernel's eval word and claims word over the expected facts, made a document with stand-ins for the syntax
  facts a FastAPI fact names (no rule reads them);
- the makers, from source: the tree's snapshot tool under the interpreter release it pins (a source is parsed, never
  imported or run), the Python half's steps and this profile's steps through a caller of the trunk's driver, and
  the facts they wrote held to the expected facts by place; then the eval word and the claims word over those
  facts.

A maker writes `unread` under a gap of `fastapi.python_fact_absent`, never a decided word, where a form word asks a
thing the Python half writes no fact of at the tree the run is made on: a literal's sign, a definition's return
annotation, which literal a statement's value is, which comparison an `if`'s test is, whether the input holds a
dynamic site. A case that asks one of these at a tree whose Python half does not tell it reads no decided word; at a
tree that tells them all, every case reads the answer written first.

WHERE THE PYTHON HALF WRITES A FACT NOT KNOWN, a maker of this folder decides nothing on it. Four cases try that
from source, and before them no case made the half write one fact not known (a file that does not parse aside):
a module that holds its own lookup hook (module-with-its-own-lookup-hook), one that computes its export list
(module-with-a-computed-export-list), one with a star import at its top
(star-import-in-the-application-module) and one that writes its own namespace by a computed key
(module-namespace-written-by-a-computed-key). In the first two the half writes every link of the module's own
scope not known, under its gaps `pysyn.module_getattr` and `pysyn.dunder_all_computed`; in the other two it
writes one gap on the bindings of the module's scope (`pysyn.star_import`, `pysyn.namespace_write_dynamic`) and
the site of each read through that scope not known. No name then resolves to the framework's, the makers write
no application fact and no dependency fact, the route's owner is not read, and the requirement is not
established. The reference reader of `make_cases.py` knows those four by name and no other of the half's. A
third case (module-attribute-stored-from-another-file) is of a shape the half
tells nothing of at this tree: another file takes the application's module by a from-import and stores on it;
the half writes the stored name's link known and no gap. The route is open all the same, by this folder's own
line: a from-import that takes the application's module reads the surface `other`.

AN IMPORT NAME THE INPUT ITSELF MAY ANSWER. Where an absolute import names a module that meets no read file
from the top, and some folder below the top makes it meet one (a file `app/jwt.py` beside `import jwt`, a file
`app/fastapi.py` or a folder `app/fastapi/` beside `from fastapi import ...`), the import target's maker writes
the target not known (pysyn/imports.rs, `module_below_top`): which module the name reaches turns on the import
path, which the files do not say. The reference reader takes that rule as the makers do: only the names that
import binds are not told, and every other name of the module is read. So beside `app/jwt.py` the application,
the dependency and the route's owner are written; the guard's body, which reads `jwt`, is not read (its gap
`name_not_told` on body_form); and the file holds a call whose callee is not told, so its surface, its
statements and the route's closed-module word are not read (mod.rs `callees_not_told`). Beside a file or a
folder named `fastapi` no name of the framework is told: no application is written and no route reads holds or
fails. Cases decode-library-file-beside-application, shadow-beside-an-unguarded-route,
framework-named-file-beside-an-unguarded-route and framework-named-folder-beside-a-guarded-route; each reads open.

A FILE THAT IS NOT TOLD. A maker gathers a node's children (a from-import's bindings, the statements an `if`
owns, the nodes under a node at a role, a call's arguments) by an operand that a fact not known holds null.
Such a child would be passed over and the short list read as whole. So a file in which the half writes not
known one fact of a kind the makers gather from is read as a file the half did not accept: no fact of this
folder is made for it, and each maker writes one gap of `fastapi.python_fact_not_known` that withholds its
kind for the file. A link of the application's name that is not known, or that a gap names, has no file to
say: the surface word reads `unread` by its own line, and the route's form is then outside the rows'.

CASES OF HANDED FACTS. 69 cases are of facts that no source of the Python half's makes today, and each
says so in its note: `apps/<case>/HANDED.json` names the base case whose source it shares and what
of the base's document is changed (a fact set not known; an operand withheld under a gap, or written null with
none; a gap added that names no fact; facts taken out), or the bytes the steps are handed as the declaration.
The half's own facts of the base, so changed, are handed to this
folder's steps through the trunk's driver in place of the half's steps, by a run program kept outside the
tree; no word of the kernel does this, and such a case is a try of one line of a maker and no run of an
application. Its expected facts were written first, BY HAND as the base's with the
changes the case names (`make_cases.py`, `apply_delta`), for 54 of the 69. Six try the lines above: the
application's link not known; that link named by a gap; a from-import's binding, a statement of an `if`, an
assignment's target and a call's argument not known. Two hand the steps a declaration the entry would refuse.
Ten try the rule of a name not told, below; six the count that is not told, beneath it; eighteen the rule
of a gap that names no fact, beneath that; and eight a binding site that stands known and is named by a gap,
three of them on the first rung's own document. Twelve try THE ONE READING OF A CALL's ARGUMENTS AS WHOLE
(mod.rs `arguments_whole`): eleven hand a base's document with one argument fact absent and a gap of one fact
that withholds it, each at one place that reads a call's arguments, its base beside it where the list is
whole; one hands the absence reading's own statement list short by a gap (absence.rs `read`). Two more hand a
list not whole at the two places that read a call's star flags before its list, the bearer parameter's marker and
the scheme's construction (body.rs `bearer_parameter`, `scheme_construction`): there no source gives a list not
whole, and the maker's answer rests on reading. At three more places a source gives it, and those are cases from
source (list-sites-registration-star-argument, handler-told-registration-star-argument,
router-construction-star-argument, include-star-argument): a star argument's fact stands beyond the call's two
counts, so the list reads not whole.

A NAME A MAKER ASKS AND IS NOT TOLD. A maker resolves a name through the half's fact of its binding site, and
asks whether a name is bound once of the half's count. Where that fact is not known, or a gap names it, the
answer is NOT TOLD, a third answer beside yes and no (`mod.rs`, `told`, `count_not_told`). An operand that
asked and was not told reads its not-read word, or null under its gap, never its word of place: a guard's
body is not read where a name of its definition, or a name its reading follows to the module's top, is not
told (one gap of `fastapi.name_not_told` at the dependency's fact); a registration whose default's callee
is not told says `unread` of its parameters and guards; a module one of whose counts is not told has its
statements not read. And a call whose callee is not told may make an application, a router or a marker:
the makers of those kinds each write one gap of
`fastapi.callee_not_told` that withholds its own kind for the file, so that none of them is absent in
silence; the file's other facts stand. A reading over the whole input answers not told while any file is a
file not told. An import statement's own fact is the sixteenth kind of the rule of a file. The four source
cases of a module whose names the half does not tell carry those gaps and not-read words too. NOT of the
rule, each by its own sentence: `guard_form`, `route_form`, `guards_form` where it copies a guard's form,
and `marker_form`.

A COUNT THAT IS NOT TOLD IS ASKED BEFORE IT IS READ. A count is not told in two states: its fact is not known
(its `count` is null), or its fact is known and a gap names it (its `count` may stand). The helper that
gives a count gives none in both, by a test of its own, and each maker that would read a count as bound
once or not once asks first (`mod.rs`, `count_untold`). Where the count is not told the name is not followed,
and the gap on the operand that is null says so: `fastapi.name_not_told`, its ground the count's fact, IN
PLACE of the gap that says the thing is not of the form, on a dependency's `callee`, a route's `handler`
and an application's or a router's `binding_count`. Five cases of handed facts, one a caller of the count
and one of a count a gap names: the guard's name in its own module; the guard's name in the module a
from-import leads to; the application's own name; the endpoint's name of a registration made by a call;
and the guard's name with its count known, reading 1, and named by a gap. As the makers stood, the first
four wrote the gap of the form, and the fifth read the count, followed the name and wrote the guard row's
words. The row of the imported guard's count reads `open` on a KNOWN answer, as its base case does:
the route's form is outside the rows' either way and nothing is decided from the count. That row's weight
is in its FACTS (the callee null under the gap of a name not told), held by the comparison of the makers'
facts and not by its answer lines. A binding SITE of such a name that is not told is NOT TOLD the same way,
since the unit of the takes of
a binding: the operand is null under the gap of a name not told (the rows of those sites). The surface's loop
over links of another scope
asks each link's status before its site; no document can hold such a link and no row tries it.

DEPENDENCIES THAT ARE NOT SEEN. The dependency maker reads the parameters of a registration's handler. Where
the handler is not read (a registration made by a call whose endpoint is a lambda, an attribute, a name an
import binds, or a name whose binding site or count is not told), or is found and is no function (a
registering decorator on a class), those parameters are not seen and a dependency they hold is made no fact.
The maker then writes one gap of `fastapi.dependencies_unseen` that withholds the dependency kind for the
file; and the route of a handler that is no function says `unread` of its parameters and guards, with
`parameters` null under a gap of `fastapi.parameters_unread` that names it, where it said none. Four cases: a lambda endpoint; a class under a decorator; and, of
handed facts, the endpoint's name with its site and with its count not known. `header_name_form` reads
`none` beside a body that is not read: it is read only with `body_form`, no line of the rule set names it,
and `make_rules.py` stops if one does.

THE DECLARED PUBLIC LIST IS READ WHOLE OR NOT AT ALL. A `public_routes` that is present and is no list, or
holds one item that is no object with a text `method` and a text `path`, is not read: no declared fact is
written, never a shorter list, and every route's `public_list` is null under a gap of
`fastapi.public_list_not_of_type`; three cases (the member an object; an item that is a text; an item whose
method is a number). Bytes that the tree's reader of a declaration does not read as one JSON object (no JSON,
no object, a key twice, containers nested deeper than 256, an integer of more than 4300 digits) are not read at
all, under `fastapi.declaration_not_one_object`; two cases of handed bytes, since the entry refuses such bytes before any
step. An absent member is the customer stating none. Counted
before the cut over the folder's 133 declarations of that day: 126 with no member, 7 lists of the form, none
of another shape; no document moved.

THE DECLARED KIND CARRIES A GAP OF ITS OWN where the member is not read: one gap of the same construct at the
input's extent, written by the declared list's maker whether the input holds a route or none (one case of the
member not read and no registration). A list a gap withholds is not whole: a route a fact of it names still
reads listed, and of a route no fact names, whether it is listed is not known. This maker writes the gap only
where it writes no fact, so in its documents every route is of the second sort. WHERE THE ROUTES' ROW RUNS, the
routes' table answers a route whose own form is outside the rows' by its first line, and every other route of
such an input is NOT KNOWN, since the second line asks the list and a line that is not known lets no later line
answer. Where a wider gap leaves the routes' row not run, no route is asked and none is counted not known. The
requirement reads not established, as it did. The kinds file lists a construct's kinds and its extents apart: its
form admits the declared kind at one fact and the route kind at the input's extent, pairs no maker writes; the
reference program stops on the first, and the makers' run holds every gap written to the expected facts. The routes of the five cases above carry
no word under the test of the tree (`routes_under_the_test` null), written by hand a case at a time in
`make_cases.py` and derived there from the expected facts. Until this was cut the gap stood on the routes alone
and each of those routes read open: when that was written the evaluator refused a document in which a gap
withholds a kind that declares its listing.

Not shown:

- **A run by the kernel's own entry kept in the tree.** Its facts word and its check word run the profile's line,
  and a facts entry now reaches the driver; `run_kernel.py` runs the facts word and the eval word over this
  folder's cases, and the check word and the claims word over them are not run by a program of this tree.
- **A releasable holds.** The rule set holds a route of the guard form to the values the cited rows' modules were
  run with wherever a difference has values (`KINDS.md`, the tried values). Two differences have none and are not
  closed here: how many registrations an application has, and in what order (`PREMISES-CITED.md`). The draft table, since removed, had one line, where the two forms need a line each as
  alternatives, and no item that holds the checked folder to the tried ones. The first rung's row and its control's
  row are in this tree's ledger, and the draft's one line did not cite them: a `holds` on the rung reads through
  rows that do not speak of it. The words of the draft's unproved item are a customer's to read and have not had
  their owner's read.

A GAP OF THE PYTHON HALF THAT NAMES NO FACT. The half writes gaps that withhold a kind for more than one fact: for
a file, a scope, one name of a scope, the whole input. Where the kind is one these makers take, the accessor
reads such a gap once, by its construct, its extent and the kind (`mod.rs`, `WIDE`, `AT_THEIR_EXTENT`; the table
is on the kinds page, "Wide gaps of the Python half"). A pair the table does not hold makes every file within
the gap's extent a file not told: the careful side. A gap on the bindings of a scope, or of one name of a
scope, under a construct of a closed list is read at its own extent: the count of a name it covers is not
told, whether that count's fact stands or the half made none. A MAKER COMES TO A BINDING ONLY THROUGH ONE
FAMILY OF FUNCTIONS, each answering three ways: the binding, NOT TOLD, or none. The kinds program stops where a
line of the makers takes a binding otherwise, where a call does not handle NOT TOLD, and where a function turns
the three answers into yes or no (the kinds page, "The takes of a binding", which also says what that test
does not see). A count that stands known with no number is not told. A registration that holds a dependency
with a not-read word in an operand its form word is made from is not read, and its route reads outside the
rows' form. Five cases raise such a gap FROM SOURCE: a star import at the module's top; the module's namespace
written by a key that is a str literal, and by a key that is a name; a router in a package with an initialiser;
and a guard named as its own submodule, imported by another file by its full name. Eighteen are of handed
facts. THREE OF THE EIGHTEEN TAKE ONE BINDING FACT OUT AND LEAVE STANDING THE FACTS THAT NAME IT: the kernel's
eval word refuses such a document, so those three hold the makers' facts alone and no reading; the true state
of a finished document beneath such a gap is the source case of the key that is a name. THOSE THREE ARE
DOCUMENTS NO FINISHED RUN OF THE PYTHON HALF WRITES.

A BINDING SITE IS TOLD WHERE IT STANDS KNOWN AND NO GAP NAMES IT, and every reader of a site asks that one
question (`mod.rs`, `site_is_told`). There are six: the reader of one reference's site, which tells a site not
told from no site (`told`); the reader of a site by its place, which gives a site only where it is told (`site`:
through it a name resolves to the framework's, so through it a call is known for a construction or a marker);
and the four readings that go over every binding site of the input for the uses of one name (the application's
surface; whether a name of the module is taken as a guard; the uses of a guard's name; whether a list of the
module is written only). A site a gap names is not trusted, whatever it holds: the half writes such a site not
known, and a known one is a state of handed facts. It was reached in two units. First three of the four
readings, which asked a site's status alone while one loop of the surface was all that kept a route's row form
from standing beside a site not told. Then the reader by a place, which wrote a construction's fact beside the
gap that withholds its kind. EIGHT ROWS OF HANDED FACTS HOLD IT. Three are on the first rung's own document, a
tried application, where a holds reads holds: a site no maker follows; the site of the guard's name in the
marker; and the site of the name the application's assignment calls. On the first of them the guard's own form
still reads the rung row's: that form does not ask the uses of the guard's name, by its kind's sentence;
neither route's form is a row form. One is on a module where all four readings are reached. Three are the twins
of the standing rows of a callee's site NOT KNOWN (an application's, a marker's, a router's) and expect those
rows' facts, operand for operand. One is of a middleware's class. The kinds program stops where a reader of a
binding site does not ask the question; its page says the limits of that test.

OF THE OTHER KINDS, A QUESTION ANSWERED BY A PRINT AND NOT MENDED. The makers read the status alone, and not
whether a gap names the fact, of a definition, a statement, an enclosure, an import, an import's target, a
module's name, a file's outcome, and in two of three places a link; they ask both of a count and, in the
surface, of a link. Whether the half ever writes a fact of those kinds KNOWN and named by a gap: over the
documents the 148 source cases of this folder make, 50 gaps name a fact of the half, and every one of the 50
facts stands NOT known (binding sites, links, definition edges); none stands known. That says what these
documents hold, not what the half can write. The print's program is kept outside the tree.

## The test of the tree, cut, and the three lists before a word is released

The rule set no longer reads whether a folder is a tried application (`KINDS.md`, The test of the tree, cut): the
rows over the trunk's pair are cut, no line of the routes' table asks a membership over it, and the obligation
folds the routes' part alone, in the one order fails, open, `carrier_not_declared`, holds, the no-case word. The
values the cited rows' modules were run at are lifted by the read premise P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0
or, the application's name, with no premise (`KINDS.md`, The tried values); the header names stay the declared
carrier's. So every folder reads its routes' word on the form: `routes_under_the_test` in
`apps/EXPECTED-ANSWERS.json` is each route's word on the form, and a case's `reading` its routes' reading.
THE RUNG ROWS AND THE DECODE ROWS ARE NOT OF THE RULE SET: no premise the claims line cites speaks of the first
rung's form (a guard reached by a relative import, a plain def, an annotated parameter, a package's init) or of
list D's verifying decode (the bearer scheme's conduct, a signed-credential library refusing a bad credential), so
every line whose route form or guards' form is either left the table, with its twins, and such a shape reads the
last line's open; the claims line's `limits` item for the decode lines left with them. Of the 330 cases, the first
rung's folder reads not established (tried-first-rung, its route open), its control reads open (its route no longer reaches a line that answers fails, nor
the release's twin before one), and no case of the rung or the decode form reads holds or fails. A tried
application's folder is still exactly the file blocks of its row's case, held so by `make_cases.py`
(`declaration_is_an_entry_of_the_folder`); `make_cases.py` still computes the two literals to check each case's
pair, and no longer writes them to a file, which no row read. THE ONE SET OF PORT LINES and the absence test's lines stand ranked after the tried lines
and before the last; the names table's rows for list D's line stand, read by no line. THE ABSENCE TEST's LINES
answer `absence_guard_not_premised`, not holds: no premise sentence the claims line cites says what such a guard
is handed where a request carries no header, cookie or query value of that name. The word reads not established
and ranks in both folds below every word that reads disproven and above holds, so a route that reads fails beside
it still decides the requirement disproven (absence-second-route-unguarded).
OUTSIDE THE FORM ONLY FOR A MIDDLEWARE. Where an application is outside the form only because it adds a middleware
(an add_middleware call, a middleware decorator or a `middleware=` argument of its construction), the route maker
writes the route's `middleware_alone` guard_row_form (route.rs, `middleware_alone`: the surface read again with the
middleware's receivers taken as registrations', the construction's `middleware` keywords set aside, every other
test of the form asked). For each line that answers fails, one line ranked before the first asks that word, the
route's form outside_form, the release stated and the fails line's other tests, and answers
`middleware_not_read`: the route would read fails were the middleware not there. Every other route of such an
application keeps the word it reads (the first line's open): no holds and no disproven moves. The cases
middleware-call-route-unguarded, middleware-decorator-route-unguarded and middleware-argument-route-unguarded
reach it from source; middleware-call-guarded-beside-unguarded shows a guarded route beside it keeping its open,
and middleware-call-and-another-argument-route-unguarded a route outside for another cause too. Where a
middleware's own statement or import changes another operand a fails line asks (the module's closed form of a
port line), the route keeps its open. A fails line itself asks the route's `middleware` none; the twin that asked
`middleware` added before each fails line of the guard form and of the port has left the table (`unreached` in
`make_rules.py`). A row no input can reach cannot be shown by a case, and what it guarded is now true by the
maker's own definition. The release's twin of each of those eight stays as it was made. Ten cases are named changes of a case of the
list, made by the program from that case's text (`changed`). A GAP THAT WITHHOLDS THE ROUTE KIND, even at one fact,
covers the routes' row whole: the row is not run, no route is answered and the requirement is not known. Eight
cases try a nested definition: what the interpreter evaluates in the enclosing scope (a nested def's or lambda's
default values, a class's keywords) is counted in that scope, a yield and an assignment expression among it. The
case handler-reads-a-list-of-texts is where a handler reading a list a guard appends texts to is tried (its routes
hold); guard-list-annotated-assignment where a list bound by an annotated assignment is (outside the list).

THE RELEASE FACTS. A made-up case whose routes' form reads holds or fails, or a route the declared carrier's word, carries in its declaration the pins the
lock locator reads for fastapi 0.162.0 and starlette 1.10.0, and `interpreter_release` "3.14.8", and in its folder
the file `requirements.txt` that pins them; its document carries the facts of `pysyn.pinned_package` and
`pysyn.declared_interpreter_release` the makers write for them (`release_facts`, the exact pin line form alone). A
tried case carries what its own folder pins and its declaration states, and states no interpreter release. Three
cases are applications that are no tried application at once in name, path, method, status and count of guards:
untried-application-holds, untried-application-fails and untried-application-open.

## The module's closed form, and its names table

The cited rows' statements say what an application MAY hold, and nothing else: one module, and in its top level
from-imports, the application's binding, an empty list bound to a name, a guard's def and a registration's def.
Two operands of `fastapi.application` tell it: `module_statements` (`closed_list` where every statement of the
module's own body is one of that list, every name such a statement binds is bound once in the module's scope, and
an import binds each name under the name imported; read over the file's statements AS A WHOLE LIST, `unread` where
that list is not whole, not told, or short by a gap of any extent) and `input_files` (`one` where the input holds
one Python file). The route's `module_closed` is the one operand of the closed form: it observes those two, an
import anywhere but in the module's own body, and the names the module's from-imports take, as they stand. WHICH
NAMES ARE ADMITTED IS DATA: `ADMITTED-NAMES.tsv`, one row a name (the module it is imported from, the name, the
port lines that need it), read by `make_rules.py`, which writes each port line's test as the sets of names the
table admits for it, and by `make_cases.py`, which states the same reading a second time. A name no line needs is
not in the table. THE FOLDER A DOCUMENT SHOWS IS THE FILES THAT WERE SENT: the operands close a folder of what
arrived, and say nothing of what stood beside it and was not sent; that is the printed item's under a decided
word, until the client records what it leaves out.

## What the programs print

Each program stops where a count on `README.md` or on this page is not its own. `make_cases.py` prints
`cases 330 (made up 322, tried 4, of handed facts on a tried application's document 4); hand-written and derived
answers agree on 330; disproven 30, first_stage_refused 2, holds 29, none 3, not_established 266`,
`cases of handed facts (a base case's source, and facts of its document changed before the FastAPI steps are
handed them): 69`,
`module_closed on the routes, cases by word (a case of two words counts twice; `imports` for a set of names):
None 60, imports 163, more_files 22, other_import 1, other_statement 69`,
`cases whose routes' row is not run (the route kind withheld wider than one fact): 15` and
`routes the routes' table leaves not known (the declared list withheld, the route's form of the rows'; or the
module's closed form null where a port line asks it): 10, in 5 cases, each written by hand`;
with `--eval`,
`documents 334 (written by hand 6); EXPECTED.txt lines 1391; cases with answers 310, with the route kind
withheld wider than one fact 15, with no route 3`,
`routes with a field under a gap: 82; by the word the routes' table gives each: fails 2, not known 10,
open 70` and
`fold tables of the rule set 2 (guard1_part, guard1_obligation); the first line of each tests the
word fails`.

## The two tried modules of the route-form and guard-form rows

`tried/CASE-ROUTE-FORM.txt` and `tried/CASE-GUARD-FORM.txt` are the CASE.txt files of those two rows' runs, moved here from their records' folders under premises/footings when the FastAPI rows were restated, their bytes unchanged (sha256 e728ca6274b2130e184be9dc9a1c2d16543b4fd953d72688468d256a8dec6983 and 2b0295a5359f545546f177a5c868d2ac28e1df778989ef665e691675d7e6c45f, the sums `make_cases.py` holds them to).
