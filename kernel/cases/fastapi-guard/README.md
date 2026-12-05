# Cases: the FastAPI guard group

330 applications with their expected facts and answers, the kinds those facts are written in, and the rule set,
for one requirement, `IDENT-1`: every route not declared public is guarded by a dependency, taken as a
parameter's default, that raises. 322 of the applications are made up; 4 are the modules that premise rows were
run on, byte for byte; 4 more are the first rung's own folder with facts of its document changed.

NO ROW READS WHETHER A FOLDER IS A TRIED APPLICATION: the values the tried modules were run at are lifted by a read
premise, and every folder reads its routes' word on the form (`NOTES.md`).

ONE PROGRAM OF THIS TREE RUNS THE KERNEL OVER THESE CASES, `run_kernel.py`: the built kernel's eval word over
every case's document, and its facts word, the makers of `kernel/src/fastapi/`, over every case's source (a case
of handed facts aside: no word of the kernel takes them; and two cases whose file the code stage refuses expect
the facts word's stop and have no document), each held to the reference reader's words. The claims
word is run over them by programs kept outside the tree. What has been run and what has not, how each
half of the folder is run, the test of the tree and the width's form are in `NOTES.md`. Where every operand of a
kind is read from is in `KINDS.md`. What the cited premises do not establish is in `PREMISES-CITED.md`.

## The files

| file | what it is | written by |
|---|---|---|
| `KINDS.maker.json` | the facts a FastAPI requirement is decided from: 9 kinds, 169 operands, 25 gap constructs | `make_kinds.py` |
| `KINDS.md` | for each operand: where it is read from, what is written when absent, what when of another shape; the two written forms, the closed lists of a guard's body and the values the cited rows' modules were run with | `make_kinds.py` |
| `tried/CASE-RUNG.txt`, `tried/CASE-CONTROL.txt` | the first rung's folder and its control, as they were run, in the block form; held to their sha256 by `make_cases.py` | the premise rows' cases |
| `apps/<case>/` | one application: `SOURCES.json` (its files as lines), `declaration.json`, `EXPECTED-FACTS.json`; a case named `tried-…` is a tried module. Two cases pin that a route registered on a router, before or after the include, is outside the form this line reads: it reads `open`. | `make_cases.py` |
| `apps/EXPECTED-ANSWERS.json` | each case's expected reading and each route's word on the form, written by hand in the program's list, and each route's word under the test of the tree | `make_cases.py` |
| `documents/by-hand-….json`, `documents/BY-HAND.json` | six documents written by hand, which no source of this folder makes and no maker is run on: the first rung's control's facts with one further route fact and every route's release stated, under its own pair and under a pair that is no tried application's, with and without a gap that withholds that route, and two with the application's middleware word added or unread; and their words, written by hand in the program's list | `make_cases.py --eval` |
| `KINDS.answers.json`, `RULES.json`, `WORDS.json` | the answer kinds, the three rows (the routes' word, its part, the requirement's fold) and the words file | `make_rules.py` |
| `PREMISES-CITED.md` | every line of the three guard-form rows' not-established lists against the rule's operands, and the limit the removed draft table carried that the served line does not | by hand |
| `run_kernel.py` | the kernel's eval word over every case's document and its facts word over every case's source, each held to the reference reader's words, printing per case `EQUAL` or the words that differ | by hand |
| `NOTES.md` | how the two halves of the folder are run, what has been run and what has not, the test of the tree, the width's form, where the files go | by hand; its counts held by the two programs |

The served claims table for this requirement is `kernel/profiles/python/fastapi/CLAIMS-TABLE.json`, line `IDENT-1`.
An earlier unserved draft of it, under the old id `ROUTE-GUARD-1`, has been removed; `PREMISES-CITED.md` keeps its
reading of the three rows that draft cited, under the old id.

The public `INPUTS.json` lists 331 runnable evaluation documents. The counts in `NOTES.md` describe the full fixture generation run before the public exclusions. Run the kernel against the checked-in manifest to exercise the public cases.

## To make the full fixture set again

    python3.14 -I -B kernel/cases/fastapi-guard/make_cases.py kernel/cases/fastapi-guard/apps
    python3.14 -I -B kernel/cases/fastapi-guard/make_kinds.py kernel/cases/fastapi-guard
    python3.14 -I -B kernel/cases/fastapi-guard/make_rules.py kernel/cases/fastapi-guard
    python3.14 -I -B kernel/cases/fastapi-guard/make_cases.py --eval kernel/cases/fastapi-guard

and to run the built kernel over them, with no model and no network (DIR a folder that does not exist):

    python3.14 -I -B kernel/cases/fastapi-guard/run_kernel.py --kernel target/release/assure-kernel --work DIR

The generator also creates three cases omitted from the public manifest. `NOTES.md` records the full-set output under "What the programs print".
